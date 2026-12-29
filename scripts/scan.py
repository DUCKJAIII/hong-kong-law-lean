#!/usr/bin/env python3
"""Cross-check bilingual HKLM metadata, linked chapters and explicit provision labels in context."""

from __future__ import annotations

import argparse
from collections import Counter, defaultdict
import contextlib
import csv
import gzip
import hashlib
import io
import json
from pathlib import Path
import re
import sys
import tempfile
import unicodedata
import zipfile

if __package__:
    from . import current, hkel
else:
    import current
    import hkel

LANGS = hkel.LANGUAGES
XML = hkel.XML
# Include hk/cap... and the instrument convention /hk/capA.... A relative path
# is a textual candidate. No attempt is made to discover a URL's live redirect.
CHAPTER = re.compile(
    r"^(?:(?:https?://www\.elegislation\.gov\.hk)?/)?hk/"
    r"(?:cap([0-9]+[A-Z]{0,2})|(?:cap)?(A[0-9]+[A-Z]{0,2}))(?P<tail>[!/@?#].*|$)",
    re.ASCII | re.I)
CHAPTER_LABEL = re.compile(r"(?:Cap\.?([0-9]+[A-Z]{0,2})|Chapter([0-9]+[A-Z]{0,2})"
                           r"|第([0-9]+[A-Z]{0,2})章|(?:Instrument|文件)(A[0-9]+[A-Z]{0,2}))", re.I | re.ASCII)
SECTION = re.compile(r"^s([0-9]+[A-Z]{0,5})$")
ADDRESS = re.compile(r"s[0-9]+[A-Z]{0,5}(?:_[A-Za-z0-9]{1,12})*")
SCHEDULE = re.compile(r"^sch[0-9]+[A-Z]{0,5}$")
SCHEDULE_SECTION = re.compile(r"^sch[0-9]+[A-Z]{0,5}(?:_[A-Za-z0-9]{1,12})*_s[0-9]+[A-Z]{0,5}$")
SCHEDULE_ADDRESS = re.compile(r"sch[0-9]+[A-Z]{0,5}(?:_[A-Za-z0-9]{1,12})*")
NUMBER = r"[0-9]+[A-Z]{0,5}"
SUB = r"\([0-9]+[A-Z]{0,5}\)"
TAIL = r"(?:\([A-Za-z0-9]{1,10}\)){0,5}"
POINT = re.compile(r"(" + NUMBER + r")(" + TAIL + r")")
SUFFIX = re.compile(r"(" + SUB + r")(" + TAIL + r")")
SECTION_LABEL = re.compile(r"(?:[Ss]ections?|[Rr]egulations?|[Rr]ules?|[Aa]rticles?)\s+(.+)")
SUB_LABEL = re.compile(r"(?:[Ss]ubsections?|[Ss]ubrules?|[Ss]ubregulations?|[Ss]ub-"
                       r"(?:sections?|regulations?|rules?))\s*(\(.+)")
BARE = re.compile(r"(?:[0-9]+[A-Z]{0,5}(?:\([A-Za-z0-9]{1,10}\)){0,5}"
                  r"|(?:\([A-Za-z0-9]{1,10}\)){1,6})")
# These exclusions define the default plain-number pass only. The independent
# URI audit still sees notes, schedules and legislative histories.
OMIT = hkel.EXCLUDED_FROM_MAIN | {"sourceNote", "note", "referenceNote", "commencementNote",
                                  "schedule", "annex", "heading", "longTitle", "preamble"}
LEVELS = {"section", "subsection", "paragraph", "subparagraph", "subsubparagraph"}
CONTEXT = {"content", "def", "leadIn", "text", "continued", "proviso", "td"}
# Keep capitalized "Act" / "ACT" for external enactments without treating the
# lowercase English verb or common noun "act" as an external-instrument cue.
CROSS = re.compile(r"(?:\b(?:Ordinance|Regulation|Rules|(?-i:Act|ACT)|Order|Chapter|Code|Convention|"
                   r"Schedule|Ordinances?|Cap\.)\b|《|附表|條例|規例|法例|規則|第[0-9]+[A-Z]{0,2}章)", re.I)
LEGACY_CROSS = re.compile(r"(?:\b(?:Ordinance|Regulation|Rules|Act|Order|Chapter|Code|Convention|Schedule|"
                          r"Ordinances?|Cap\.)\b|《|附表|條例|規例|法例|規則|第[0-9]+[A-Z]{0,2}章)", re.I)
CONTEXT_LANG = {"en": {"en"}, "zh-Hant": {"zh-hant", "zh-hant-hk"}}


def normal(text):
    return " ".join(unicodedata.normalize("NFKC", text).split())


def inner(node):
    return normal("".join(node.itertext()))


def chapter_link(href):
    match = CHAPTER.fullmatch(href)
    if not match:
        return None
    return (match[1] or match[2]).upper(), match["tail"]


def label_chapter(text):
    text = normal(text).replace(" ", "").strip("()")
    match = CHAPTER_LABEL.fullmatch(text)
    return next(v for v in match.groups() if v).upper() if match else None


def point(text):
    """Return an explicit path, or a bare numeric signature usable only for alignment."""
    spaced = normal(text)
    s = spaced.replace(" ", "")
    if not s or len(s) > 90:
        return None
    if m := SECTION_LABEL.fullmatch(spaced):
        value, kind = m[1].replace(" ", ""), "section"
    elif m := SUB_LABEL.fullmatch(spaced):
        value, kind = m[1].replace(" ", ""), "subsection"
    elif s.startswith("第") and s.endswith("條"):
        value, kind = s[1:-1], "section"
    elif s.startswith("第") and s.endswith("款"):
        value, kind = s[1:-1], "subsection"
    else:
        value, kind = s.removeprefix("第").removesuffix("條").removesuffix("款"), "bare"
    if kind == "section" and POINT.fullmatch(value):
        return kind, value
    if kind == "subsection" and SUFFIX.fullmatch(value):
        return kind, value
    if kind == "bare" and BARE.fullmatch(value):
        return kind, value
    return None


def target_path(parsed, section_id):
    kind, value = parsed
    if kind == "bare":
        return None
    start = "s" + value.split("(")[0] if kind == "section" else section_id
    return start + "".join("_" + s for s in re.findall(r"\(([^)]+)\)", value))


def document_fields(root):
    main, meta = root.find("{*}main"), root.find("{*}meta")
    defined = {}
    if meta is not None:
        for key in ("docNumber", "identifier", "date", "docStatus"):
            item = meta.find("{*}" + key)
            defined[key] = (item.text or "").strip() if item is not None else None
    return {"root_language": root.get(XML + "lang"),
            "main_language": main.get(XML + "lang") if main is not None else None, **defined}


def context_external(container, *, legacy_act_veto=False):
    """A conservative veto for cues to another instrument or to a different level."""
    pattern = LEGACY_CROSS if legacy_act_veto else CROSS
    return (any(hkel.local(el.tag) == "ref" and (el.get("href") or el.get(hkel.XLINK + "href"))
                for el in container.iter()) or bool(pattern.search(inner(container))))


def printed_path(tag, node, parent, schedule_prefix=""):
    """Use printed tokens in order. An XML key ending in _3 can display (iii)."""
    number = node.find("{*}num")
    if number is None:
        return ""
    label = inner(number).replace(" ", "")
    if tag == "section":
        head = label.removesuffix(".")
        if not re.fullmatch(NUMBER, head):
            return ""
        return f"{schedule_prefix}_s{head}" if schedule_prefix else "s" + head
    mark = re.fullmatch(r"\(([0-9A-Za-z]{1,12})\)", label)
    if parent and mark:
        return parent + "_" + mark[1]
    if schedule_prefix and parent == schedule_prefix:
        head = label.removesuffix(".")
        if re.fullmatch(NUMBER, head):
            return parent + "_" + head
    return ""


def inspect(raw, row, lang, *, include_schedules=False, legacy_act_veto=False):
    root = hkel.parse_xml(raw, row["filename"])
    fields = document_fields(root)
    omit = OMIT - {"schedule"} if include_schedules else OMIT
    numbered, elements, sections, refs, hyperlinks = {}, Counter(), {}, [], []
    contexts, mismatches, printed_nodes = {}, [], defaultdict(list)
    # Each tuple carries the nearest structured location. Restore parent scope on return.
    stack = [(root, False, False, False, "", "", "", "", None, "", "")]
    while stack:
        (n, inside, excluded, in_schedule, sch_prefix,
         source, section, status, context, anchor, printed_parent) = stack.pop()
        tag = hkel.local(n.tag)
        inside = inside or tag == "main"
        excluded = excluded or tag in omit
        temporal = n.get("temporalId") or ""
        anchor = temporal or anchor
        if inside and not excluded:
            if include_schedules and tag == "schedule":
                in_schedule = True
                sch_prefix = temporal if SCHEDULE.fullmatch(temporal) else ""
                section = sch_prefix
                status = n.get("status") or ""
                printed_parent = sch_prefix
                context = None
                source = ""
            elif include_schedules and in_schedule and tag in {"part", "division", "subdivision"}:
                status = n.get("status") or status
                if SCHEDULE_ADDRESS.fullmatch(temporal):
                    sch_prefix = temporal
                    section = temporal
                    printed_parent = temporal
            elif tag in LEVELS:
                source = temporal
                printed_parent = printed_path(tag, n, printed_parent, sch_prefix if in_schedule else "")
                if tag == "section":
                    if in_schedule:
                        valid_sec = SECTION.fullmatch(temporal) or SCHEDULE_SECTION.fullmatch(temporal)
                        section = temporal if valid_sec else ""
                        status = n.get("status") or status
                    else:
                        section = temporal if SECTION.fullmatch(temporal) else ""
                        status = n.get("status") or ""
                        if section:
                            sections[section] = status
                elif in_schedule:
                    status = n.get("status") or status
                context = n
                if printed_parent and printed_parent != source:
                    printed_nodes[printed_parent].append([source, n.get("status") or status])
                valid_node = bool(section) and (
                    (ADDRESS.fullmatch(source) and source.split("_")[0] == section)
                    or (in_schedule and SCHEDULE_ADDRESS.fullmatch(source)
                        and (source == section or source.startswith(section + "_")))
                )
                if valid_node:
                    elements[source] += 1
                    numbered[source] = (tag, n.get("status") or status)
                    num = n.find("{*}num")
                    if num is not None and (printed := num.get("value")):
                        end = (source.rsplit("_s", 1)[-1] if tag == "section" and "_s" in source else
                               source[1:] if tag == "section" else source.rsplit("_", 1)[-1])
                        if end != printed:
                            mismatches.append([source, tag, printed, n.get("name")])
            elif tag in CONTEXT:
                context = n
        if tag == "ref":
            link = (n.get("href") or n.get(hkel.XLINK + "href") or "").strip()
            if link:
                found = chapter_link(link)
                if found:
                    cap, tail = found
                    label = label_chapter(inner(n))
                    hyperlinks.append([anchor, cap, tail, label, link, bool(inside and not excluded)])
            elif (inside and not excluded and section and source and context is not None
                  and status == "operational" and not n.get("idref")):
                label = inner(n)
                parsed = point(label)
                if parsed:
                    if context not in contexts:
                        contexts[context] = context_external(context, legacy_act_veto=legacy_act_veto)
                    # Inside a schedule, a section-level label without explicit scope
                    # may refer to a section of the schedule rather than the main body.
                    other = (contexts[context] or
                             (in_schedule and parsed[0] == "section") or
                             bool(re.match(r"^\s*(?:of\b|under\b|in\s+(?:Part|Schedule))",
                                           n.tail or "", re.I)))
                    refs.append([source, parsed[0], parsed[1], target_path(parsed, section), other])
        for child in reversed(n):
            stack.append((child, inside, excluded, in_schedule, sch_prefix,
                          source, section, status, context, anchor, printed_parent))
    duplicate = sorted(k for k, v in elements.items() if v > 1)
    return dict(fields=fields, nodes=numbered, duplicate=duplicate, labels=mismatches,
                sections=sections, plain=refs, href=hyperlinks, aliases=dict(printed_nodes))


def source_pairs(directory: Path, audit, *, include_schedules=False, legacy_act_veto=False):
    """Use the already-audited file mapping. Validate every ZIP, member and document hash."""
    raw = directory / "raw"
    with contextlib.ExitStack() as stack:
        files = {}
        for lang in LANGS:
            meta, catalogue = hkel.read_catalogue(raw, lang, "all")
            if meta != audit["sources"][lang] or set(catalogue) != set(audit["chapters"]):
                raise ValueError(f"Require matching complete lists for {lang}")
            for name, digest in meta["archives"].items():
                if current.file_hash(raw / name) != digest:
                    raise ValueError(f"{name}: archive digest mismatch")
                archive = files[name] = stack.enter_context(zipfile.ZipFile(raw / name))
                hkel.xml_members(archive)
        for number, versions in sorted(audit["chapters"].items()):
            pair = {}
            for lang in LANGS:
                entry = versions[lang]
                with files[entry["archive"]].open(entry["member"]) as stream:
                    data = stream.read(hkel.MAX_XML + 1)
                if len(data) > hkel.MAX_XML or hashlib.sha256(data).hexdigest() != entry["sha256"]:
                    raise ValueError(f"{number} {lang}: XML digest mismatch")
                pair[lang] = inspect(data, entry, lang,
                                     include_schedules=include_schedules,
                                     legacy_act_veto=legacy_act_veto)
            yield number, pair


def scan(directory, audit, refresh=False, *, include_schedules=False, legacy_act_veto=False):
    suffix = ("-schedules" if include_schedules else "") + ("-legacy-act" if legacy_act_veto else "")
    cache = directory / f"scan{suffix}.jsonl.gz"
    mode_tag = f":schedules={int(bool(include_schedules))}:legacy_act={int(bool(legacy_act_veto))}"
    key = current.text_hash(current.file_hash(directory / "complete/audit.json") +
                            current.file_hash(Path(__file__)) + current.file_hash(Path(hkel.__file__)) +
                            mode_tag)
    if not refresh and cache.exists():
        with gzip.open(cache, "rt", encoding="utf-8") as f:
            if f.readline().strip() == key:
                yield from (json.loads(line) for line in f)
                return
    with tempfile.TemporaryDirectory(dir=directory) as tmp:
        temp = Path(tmp) / "scan.gz"
        with gzip.open(temp, "wt", encoding="utf-8", compresslevel=3) as f:
            f.write(key + "\n")
            for i, (number, pair) in enumerate(
                source_pairs(directory, audit,
                             include_schedules=include_schedules,
                             legacy_act_veto=legacy_act_veto),
                1,
            ):
                if i % 300 == 0:
                    current.say(f"Inspected {i} pairs")
                f.write(json.dumps([number, pair], ensure_ascii=False, separators=(",", ":")) + "\n")
                yield number, pair
        temp.replace(cache)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("release", type=Path, help="release directory containing raw/ and complete/")
    parser.add_argument("--refresh", action="store_true")
    parser.add_argument("--include-schedules", action="store_true",
                        help="also scan numbered provisions and plain references inside schedules")
    parser.add_argument("--legacy-act-veto", action="store_true",
                        help="reproduce the historical case-insensitive 'Act' external-cue filter")
    args = parser.parse_args(argv)
    audit = json.loads((args.release / "complete/audit.json").read_text(encoding="utf-8"))
    count = sum(1 for _ in scan(args.release, audit, args.refresh,
                                include_schedules=args.include_schedules,
                                legacy_act_veto=args.legacy_act_veto))
    print(json.dumps({"chapters": count, "include_schedules": args.include_schedules,
                      "legacy_act_veto": args.legacy_act_veto}, sort_keys=True))
    return 0


if __name__ == "__main__":
    sys.exit(main())
