#!/usr/bin/env python3
"""Replay four historical Hong Kong corrections or check selected, aligned excerpts."""

from __future__ import annotations

import argparse
import json
import re
import sys
import zipfile
import zlib
from datetime import datetime
from pathlib import Path

if __package__:
    from . import current, hkel
else:
    import current
    import hkel

# Fold typographical variants only. A superscript footnote must not become a digit.
_WIDTH = str.maketrans("０１２３４５６７８９（），", "0123456789(),")
_PATH = re.compile(
    r"([1-9][0-9]*[A-Z]*)(?:\s*\(\s*([1-9][0-9]*[A-Z]*)\s*\))?"
    r"(?:\s*\(\s*([a-z]+)\s*\))?"
)


def _text(value):
    return " ".join(value.translate(_WIDTH).split()) if isinstance(value, str) else ""


def _point(value, *, chinese=False):
    """One section, optional subsection and paragraph. Reject ranges and fragments."""
    text = _text(value)
    if chinese:
        match = re.fullmatch(r"第\s*(.*?)\s*條", text)
        if not match:
            return None
        text = match[1]
    else:
        text = re.sub(r"^(?:[Ss]ection |[Ss]\.\s*)", "", text)
    match = _PATH.fullmatch(text)
    return match.groups() if match else None


def _result(status, reason, **detail):
    return {"status": status, "reason": reason, **detail}


def numbers(en, tc, aligned=None):
    """Caller certifies matching source, version and target instrument."""
    left, right = _point(en), _point(tc, chinese=True)
    if aligned is not True or left is None or right is None:
        return _result("unassessed", "need_aligned_single_citations")
    if left == right:
        return _result("no_match", "same_path")
    return _result("flag", "different_paths")


def acts(en, tc, aligned=None):
    """Compare two ordered, individually aligned occurrences, preserving repetition."""
    if aligned is not True or not all(isinstance(v, list) and len(v) == 2 for v in (en, tc)):
        return _result("unassessed", "need_two_aligned_occurrences")
    english, chinese = ACT_TERMS["en"], ACT_TERMS["zh-Hant"]
    positions = []
    for i, (a, b) in enumerate(zip(en, tc), 1):
        left = english.get(_text(a).lower().removesuffix(","))
        right = chinese.get(_text(b).removesuffix(","))
        if left is None or right is None:
            return _result("unassessed", "unknown_expression")
        if left != right:
            positions.append(i)
    if positions:
        return _result("flag", "different_scope", positions=positions)
    return _result("no_match", "same_scopes")


def level(reference, paths, layout_checked=None):
    """A reviewed branch must establish whether a direct paragraph exists."""
    point = _point(reference)
    if layout_checked is not True or point is None or not isinstance(paths, list):
        return _result("unassessed", "need_checked_branch")
    known = [_point(p) for p in paths]
    if None in known or not known or any(p[0] != point[0] for p in known):
        return _result("unassessed", "incompatible_branch")
    if point in known:
        return _result("no_match", "exact_path_exists")
    section, subsection, paragraph = point
    if subsection is None and paragraph is not None:
        leads = sorted({f"{s}({n})({p})" for s, n, p in known if n and p == paragraph})
        if leads:
            return _result("flag", "possible_skipped_subsection", candidates=leads)
    return _result("unassessed", "no_supported_path")


def label(parenthesis, is_subsidiary=None):
    """The label belongs to one named document. Classification is external evidence."""
    if parenthesis == "":
        return _result("no_match", "label_absent")
    if not re.fullmatch(r"\(\s*(?:Cap\. [1-9][0-9]* sub\. leg\.|第\s*[1-9][0-9]*\s*章,\s*附屬法例)\s*\)",
                        _text(parenthesis)):
        return _result("unassessed", "unknown_label")
    if type(is_subsidiary) is not bool:
        return _result("unassessed", "need_document_classification")
    if is_subsidiary:
        return _result("no_match", "compatible_document_type")
    return _result("flag", "incompatible_document_type")


CHECKS = {"numbers": numbers, "acts": acts, "level": level, "label": label}


def review(row):
    """Check one explicit excerpt. Missing evidence differs from a negative finding."""
    if not isinstance(row, dict) or set(row) != {"source", "version", "check", "facts"}:
        raise ValueError("each row needs source, version, check and facts")
    if any(not isinstance(row[k], str) or not row[k].strip() for k in ("source", "version", "check")):
        raise ValueError("source, version and check must be non-empty strings")
    check, facts = CHECKS.get(row["check"]), row["facts"]
    if check is None or not isinstance(facts, dict):
        raise ValueError("expected a known check and a facts object")
    for key in ("aligned", "layout_checked", "is_subsidiary"):
        if facts.get(key) is not None and type(facts[key]) is not bool:
            raise ValueError(f"{key} must be true, false or null")
    try:
        return {**row, **check(**facts)}
    except TypeError as exc:
        raise ValueError(f"invalid facts for {row['check']}: {exc}") from exc


def examples():
    """Minimal inputs derived from the amendments and explanations in docs/CORRECTIONS.md."""
    for source, check, prior, amended, control in (
        ("Cap. 522A s.20(2)", "numbers",
         dict(en="section 33", tc="第34條", aligned=True),
         dict(en="section 33", tc="第33條", aligned=True),
         dict(en="section 34", tc="第34條", aligned=True)),
        ("Cap. 480 s.46(3)", "acts",
         dict(en=["that act", "acts of that description"], tc=["該作為", "該作為"], aligned=True),
         dict(en=["that act", "acts of that description"], tc=["該作為", "該類別的作為"], aligned=True),
         dict(en=["that act", "that act"], tc=["該作為", "該作為"], aligned=True)),
        ("Cap. 192 s.10(1)(a)", "level",
         dict(reference="6(a)", paths=["6(1)(a)"], layout_checked=True),
         dict(reference="6(1)(a)", paths=["6(1)(a)"], layout_checked=True),
         dict(reference="6(a)", paths=["6(a)", "6(1)(a)"], layout_checked=True)),
        ("Cap. 520A s.8(2)(b)", "label",
         dict(parenthesis="(Cap. 358 sub. leg.)", is_subsidiary=False),
         dict(parenthesis="", is_subsidiary=False),
         dict(parenthesis="(Cap. 358 sub. leg.)", is_subsidiary=True)),
    ):
        for version, facts in (("before", prior), ("amended", amended), ("control", control)):
            yield {"source": source if version != "control" else "synthetic",
                   "version": version, "check": check, "facts": facts}


# These selectors are tied to the four passages above. No fallbacks to nearby text.
TARGETS = {"522A": ("s20_2", "numbers"), "480": ("s46_3", "acts"),
           "192": ("s10_1_a", "level"), "520A": ("s8_2_b", "label")}
SKIP = hkel.EXCLUDED_FROM_MAIN | {"sourceNote"}
ACT_TERMS = {
    "en": {"that act": "act", "acts of that description": "kind"},
    "zh-Hant": {"該作為": "act", "該類別的作為": "kind"},
}
TITLE = {
    "en": (r"\bTechnical Memorandum Standards for Effluents Discharged into Drainage and "
           r"Sewerage Systems, Inland and Coastal Waters\b"),
    "zh-Hant": r"《技術備忘錄[：:]排放入排水及排污系統、內陸及海岸水域的流出物的標準》",
}


def _unique(items):
    found = list(items)
    return found[0] if len(found) == 1 else None


def _main_node(root, temporal_id):
    """Require one live main-body node, excluding editorial material and quotations."""
    found, stack = [], [(root, False)]
    while stack:
        node, main = stack.pop()
        tag = hkel.local(node.tag)
        if tag in SKIP:
            continue
        main = main or tag == "main"
        if main and node.get("temporalId") == temporal_id:
            found.append(node)
        stack.extend((child, main) for child in node)
    return _unique(found)


def _visible(node):
    """Read text, including inline markup, but preserve the boundary of skipped notes."""
    yield node.text or ""
    for child in node:
        if hkel.local(child.tag) in SKIP:
            yield " "
        else:
            yield from _visible(child)
        yield child.tail or ""


def _references(node):
    for child in node:
        tag = hkel.local(child.tag)
        if tag == "ref":
            if not any(child.get(k) for k in ("href", hkel.XLINK + "href", "idref")):
                yield _text("".join(_visible(child)))
        elif tag not in SKIP:
            yield from _references(child)


def _branch6(root):
    """Check the direct and one-subsection-deep paragraphs against their HKLM labels."""
    section = _main_node(root, "s6")
    if section is None or hkel.local(section.tag) != "section":
        return None
    paths, seen = [], set()
    for parent in [section, *(n for n in section if hkel.local(n.tag) == "subsection")]:
        name = parent.get("name", "")
        if parent is not section and (not re.fullmatch(r"[1-9][0-9]*", name)
                                      or parent.get("temporalId") != f"s6_{name}"):
            return None
        for child in parent:
            if hkel.local(child.tag) != "paragraph":
                continue
            letter = child.get("name", "")
            if (not re.fullmatch(r"[a-z]+", letter)
                    or child.get("temporalId") != f"{parent.get('temporalId')}_{letter}"):
                return None
            seen.add(child)
            paths.append(("6" if parent is section else f"6({name})") + f"({letter})")
    if any(hkel.local(e.tag) == "paragraph" and e not in seen for e in section.iter()):
        return None
    return paths if len(paths) == len(set(paths)) else None


def _extract(root, number, lang):
    tid, check = TARGETS[number]
    node = _main_node(root, tid)
    expected = "subsection" if check in ("numbers", "acts") else "paragraph"
    if node is None or hkel.local(node.tag) != expected:
        return None
    body = _unique(e for e in node if hkel.local(e.tag) == "content")
    if body is None:
        return None
    text = _text("".join(_visible(body)))
    if check == "numbers":
        # The opening s.33(2) to (4) range is separate from the final single reference.
        return _unique(t for t in _references(body)
                       if (p := _point(t, chinese=lang != "en")) and p[1:] == (None, None))
    if check == "acts":
        pattern = (r"\b(?:that act|acts of that description)\b" if lang == "en"
                   else r"該類別的作為|該作為")
        hits = re.findall(pattern, text.lower())
        return hits if len(hits) == 2 else None
    if check == "level":
        ref = _unique(t for t in _references(body)
                      if (p := _point(t)) and p[0] == "6" and p[2] == "a")
        branch = _branch6(root)
        return (ref, branch) if ref and branch else None
    # External classification applies only to the named effluent memorandum.
    title = _unique(re.finditer(TITLE[lang], text, re.I))
    if not title:
        return None
    after = text[title.end():].lstrip()
    if after.startswith("." if lang == "en" else "內"):
        return ""  # Positive evidence of absence requires the expected continuation.
    match = re.match(r"\([^()]*\)", after)
    return match[0] if match else None


def _read_selected(directory, lang, metadata, catalogue):
    """Validate the four relevant documents in two archives for this language."""
    grouped, observations = {}, {}
    for number in TARGETS:
        row = catalogue.get(number)
        if row is None:
            continue
        filename = row["filename"]
        if not hkel.MEMBER_NAME.fullmatch(filename) or hkel.filename_issues(row, number, lang):
            raise ValueError(f"Unexpected member name for {number} {lang}")
        if row["version"]:
            datetime.fromisoformat(row["version"].replace("Z", "+00:00"))
        grouped.setdefault(row["archive"], []).append(number)
    for archive, numbers_in_zip in grouped.items():
        with (directory / archive).open("rb") as stream:
            if hkel.digest_stream(stream, hkel.MAX_ZIP) != metadata["archives"][archive]:
                raise ValueError(f"{archive}: SHA-256 mismatch")
            size = metadata.get("file_size", {}).get(archive)
            if size is not None and stream.tell() != size:
                raise ValueError(f"{archive}: unexpected size")
            stream.seek(0)
            with zipfile.ZipFile(stream) as zipped:
                members = hkel.xml_members(zipped)
                for number in numbers_in_zip:
                    row = catalogue[number]
                    filename = row["filename"]
                    info = members.get(filename)
                    if info is None or info.filename.replace("\\", "/") != f"{row['location']}/{filename}":
                        raise ValueError(f"{archive}: unexpected or missing member {filename}")
                    with zipped.open(info) as member:
                        raw = member.read(hkel.MAX_XML + 1)
                    if len(raw) != info.file_size:
                        raise ValueError(f"{archive}: unexpected size for {filename}")
                    root = hkel.parse_xml(raw, filename)
                    kind = "S" if number.endswith("A") else "O"
                    languages = {"en"} if lang == "en" else {"zh-Hant", "zh-Hant-HK"}
                    if (root.get(hkel.XML + "lang") not in languages
                            or row["type"] != kind
                            or hkel.local(root.tag) != {"S": "subLeg", "O": "ordinance"}[kind]):
                        raise ValueError(f"{filename}: unexpected document type or language")
                    if (row["version"] and row["current"] in {"true", "1"} and
                            row["status"] == "InEffect" and row["status_code"] == "1"):
                        observations[number] = _extract(root, number, lang)
    return observations, len(grouped)


def _joint(check, en, tc):
    """Expose abbreviated signals only, never the underlying XML paragraphs."""
    if en is None or tc is None:
        return _result("unassessed", "missing_or_ambiguous_evidence")
    if check == "numbers":
        return {**numbers(en, tc, aligned=True),
                "signals": {"en": _point(en)[0], "zh-Hant": _point(tc, chinese=True)[0]}}
    pair = {"en": en, "zh-Hant": tc}
    if check == "acts":
        return {**acts(en, tc, aligned=True),
                "signals": {lang: [ACT_TERMS[lang][x] for x in data] for lang, data in pair.items()}}
    if check == "level":
        results = {lang: level(*data, layout_checked=True) for lang, data in pair.items()}
        signals = {lang: data[0] for lang, data in pair.items()}
    else:
        results = {lang: label(text, is_subsidiary=False) for lang, text in pair.items()}
        signals = {lang: None if results[lang]["status"] == "unassessed" else text != ""
                   for lang, text in pair.items()}
    rank = {"no_match": 0, "unassessed": 1, "flag": 2}
    outcome = max(results.values(), key=lambda item: rank[item["status"]])
    return {**outcome, "signals": signals, "by_language": {k: v["status"] for k, v in results.items()}}


def audit_current(directory: Path):
    """Use two full catalogues, verifying the ZIPs that hold the eight selected nodes."""
    sources, observed, versions, verified = {}, {}, {}, 0
    for lang in hkel.LANGUAGES:
        meta, catalogue = hkel.read_catalogue(directory, lang, "all")
        sources[lang] = meta
        observed[lang], count = _read_selected(directory, lang, meta, catalogue)
        verified += count
        versions[lang] = {n: catalogue.get(n, {}).get("version") for n in TARGETS}
    rows = []
    for number, (tid, check) in TARGETS.items():
        dates = {lang: versions[lang][number] for lang in hkel.LANGUAGES}
        if not all(dates.values()) or not hkel.same_version(*dates.values()):
            result = _result("unassessed", "unaligned_versions")
        else:
            result = _joint(check, *(observed[lang].get(number) for lang in hkel.LANGUAGES))
        rows.append({"chapter": number, "temporalId": tid, "check": check, "versions": dates, **result})
    return {"scope": "selected_current_nodes", "credit": hkel.CREDIT,
            "release": current.release_id(sources), "verified_archives": verified,
            "catalogue_sha256": {k: v["sha256"] for k, v in sources.items()},
            "extracted_nodes": sum(value is not None for lang in observed.values() for value in lang.values()),
            "legal_assessment": "not_performed", "results": rows}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    source = parser.add_mutually_exclusive_group()
    source.add_argument("--input", metavar="FILE", help="JSON array of excerpts, or - for standard input")
    source.add_argument("--current", type=Path, metavar="DIRECTORY", help="HKeL raw release directory")
    args = parser.parse_args()
    try:
        if args.current:
            print(json.dumps(audit_current(args.current), ensure_ascii=False, indent=2))
            return
        if args.input is None:
            rows = list(examples())
        elif args.input == "-":
            rows = json.load(sys.stdin)
        else:
            rows = json.loads(Path(args.input).read_text(encoding="utf-8"))
        if not isinstance(rows, list) or not rows:
            raise ValueError("expected a non-empty array of excerpts")
        results = [review(row) for row in rows]
    except (OSError, ValueError, zipfile.BadZipFile, zlib.error) as exc:
        parser.error(str(exc))
    print(json.dumps({"scope": "selected_excerpts" if args.input else "historical_regressions",
                      "legal_assessment": "not_performed", "results": results},
                     ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
