#!/usr/bin/env python3
"""Tally explicit textual cues in the two HKLM editions. See docs/ROLE-SCAN.md."""
from __future__ import annotations

import argparse
import csv
import hashlib
import json
import re
import zipfile
from collections import Counter, defaultdict
from contextlib import ExitStack
from pathlib import Path
from typing import NamedTuple

if __package__:
    from . import hkel, scan
else:
    import hkel
    import scan

EN, TC = hkel.LANGUAGES
ROLES = ("history", "definition", "conditions", "consequence", "quantity", "procedure", "mixed", "unresolved")
CHANNELS = ("tagged", "plain")
COLUMNS = (*CHANNELS, *ROLES)
HEADER = ("chapter", "language", *COLUMNS)
# Both sentinels are forbidden in XML 1.0. The first stands for exactly one
# tagged ref. The second prevents readings through a skipped element.
REF, STOP = "\uffff", "\ufffe"
HISTORY = {"sourceNote", "commencementNote"}
BLOCK = {"content", "leadIn", "def", "continued", "proviso", "text"}
OMIT = scan.OMIT | {"referenceNote", "term", "table", "num", "footnote", "marker"}
POINT = scan.NUMBER + scan.TAIL
SUFFIX = scan.SUB + scan.TAIL
LABEL = {
    EN: re.compile(r"(?<![\w-])(?:(?:[Ss]ection|[Rr]ule|[Rr]egulation)\s+" + POINT +
                   r"|[Ss]ub-?(?:section|rule|regulation)\s*" + SUFFIX + r")(?![\w(-])"),
    TC: re.compile(r"第(?:" + POINT + r"條(?!例)|" + SUFFIX + r"款)(?![0-9A-Za-z(])"),
}
# This veto deliberately withholds even some references to "this Ordinance".
OTHER = re.compile(r"\b(?:ordinances?|schedules?|chapters?|acts?|conventions?|codes?|cap\.)"
                   r"|《|附表|條例|法例|第[0-9]+[A-Z]{0,2}章", re.I)
BOUNDARY = re.compile(r"[.;!?。；！？" + REF + STOP + r"]")
RULES = {
    "apply": "conditions", "requirements": "conditions",
    "hypothetical_amount": "consequence", "specified_quantity": "quantity",
    "filing": "procedure", "manner": "procedure",
    "meaning": "definition", "definition_context": "definition",
}
PINNED = {("57", "s39_2A", "s39_2"): ("conditions", "apply"),
          ("57", "s8A_1", "s7"): ("consequence", "hypothetical_amount")}


class Hit(NamedTuple):
    source: str
    target: str
    role: str
    rule: str
    channel: str
    block: int
    offset: int
    digest: str


def cues(left: str, right: str, lang: str, in_definition: bool) -> tuple[str, str]:
    """Apply narrow, local tests. Generic 'under' and 'subject to' alone do not suffice."""
    found = {"definition_context"} if in_definition else set()
    a, b = left.lower().rstrip(), right.lower().lstrip()
    if lang == EN:
        if (re.match(r"(?:(?:shall|must|is to) apply|applies) (?:to|in relation to)\b", b)
                and not re.search(r"\b(?:whether|unless|if|except (?:that|where))$", a)):
            found.add("apply")
        if re.search(r"\b(?:conditions?|requirements?) (?:of|(?:set out|specified|prescribed|imposed) "
                     r"(?:in|by|under))$", a):
            found.add("requirements")
        if (re.search(r"\b(?:sum|amount) equal to .{0,65}would have been payable had "
                      r".{0,65}in accordance with$", a) and re.match(r"(?:shall|must|is to) be payable\b", b)):
            found.add("hypothetical_amount")
        if re.search(r"\b(?:amount|rate|sum|penalty|fine) (?:set out|specified|prescribed|provided) "
                     r"(?:in|by|under)$", a):
            found.add("specified_quantity")
        if re.search(r"\b(?:application|appeal|notice)(?: (?:made|given|brought|lodged|served))? under$", a):
            found.add("filing")
        if re.search(r"\b(?:form|manner|procedure) (?:set out|specified|prescribed|provided) "
                     r"(?:in|by|under)$", a):
            found.add("manner")
        if re.search(r"\b(?:defined in|within the meaning of|meaning (?:given|assigned) "
                     r"(?:to it )?(?:in|by|under))$", a):
            found.add("meaning")
    else:
        if re.match(r"(?:亦|也|須)?適用於", b) and not re.search(r"(?:是否|除非|如|若)$", a):
            found.add("apply")
        if (re.match(r"(?:所(?:列|訂|規定|指明|訂明))?的(?:條件|要求)", b)
                or (re.search(r"(?:符合|遵從|遵守)$", a) and b.startswith("的規定"))):
            found.add("requirements")
        if (re.search(r"款額相等於假若.{0,32}按照$", a)
                and re.match(r".{0,12}則本須支付", b)):
            found.add("hypothetical_amount")
        if re.match(r"所(?:列|訂|規定|指明|訂明)的(?:款額|金額|比率|罰則|罰款|刑罰)", b):
            found.add("specified_quantity")
        if re.match(r"(?:提出|作出|發出|送達|提交)的(?:申請|上訴|通知)", b):
            found.add("filing")
        if re.match(r"所(?:列|訂|規定|指明|訂明)的(?:格式|方式|程序)", b):
            found.add("manner")
        if re.match(r"(?:所界定的|所給予的涵義|所賦予的涵義|中.{0,12}的定義)", b):
            found.add("meaning")
    if not found:
        return "unresolved", ""
    roles = {RULES[key] for key in found}
    return (next(iter(roles)) if len(roles) == 1 else "mixed"), "+".join(sorted(found))


def render(node, lang):
    """Flatten one block, omitting nested blocks and preserving their individual tails."""
    text, refs = [], []

    def visit(parent):
        text.append(parent.text or "")
        for child in parent:
            kind = hkel.local(child.tag)
            if (kind in BLOCK or kind in OMIT or child.get("status", "operational") != "operational"
                    or child.get(hkel.XML + "lang", lang).lower() not in scan.CONTEXT_LANG[lang]):
                text.append(STOP)
            elif kind == "ref":
                refs.append(child)
                text.append(REF)
            else:
                visit(child)
            text.append(child.tail or "")

    visit(node)
    projected = scan.normal("".join(text))
    return (projected if lang == EN else projected.replace(" ", "")), refs


def links(ref):
    return bool(ref.get("href") or ref.get(hkel.XLINK + "href") or ref.get("idref"))


def contexts(root, lang):
    """Count every XML ref and index eligible numbered blocks by the printed hierarchy."""
    addresses, active, blocks = Counter(), set(), []
    stack = [(root, False, False, False, False, True, "", "")]
    tagged = historic = 0
    while stack:
        node, main, omitted, in_def, history, live, source, section = stack.pop()
        tag = hkel.local(node.tag)
        history = history or tag in HISTORY
        if tag == "ref":
            tagged += 1
            historic += int(history)
        main = main or tag == "main"
        omitted = (omitted or tag in OMIT or tag == "ref"
                   or node.get(hkel.XML + "lang", lang).lower() not in scan.CONTEXT_LANG[lang])
        in_def = in_def or tag == "def"
        live = live and node.get("status", "operational") == "operational"
        if main and not omitted:
            if tag in scan.LEVELS:
                source = scan.printed_path(tag, node, source)
                if tag == "section":
                    section = source
                    live = live and node.get("status") == "operational"
                if source:
                    addresses[source] += 1
                    if live:
                        active.add(source)
            if tag in BLOCK and source and section and live:
                blocks.append((node, source, section, in_def))
        stack.extend((child, main, omitted, in_def, history, live, source, section)
                     for child in reversed(node))
    return tagged, historic, {key for key in active if addresses[key] == 1}, blocks


def inspect(root, lang, eligible=True):
    """Count every tagged ref, plus disjoint, explicit untagged labels in eligible blocks."""
    tagged, history, active, blocks = contexts(root, lang)
    counts = {ch: Counter() for ch in CHANNELS}
    counts["tagged"].update({"history": history, "unresolved": tagged - history})
    hits, reasons = [], Counter()
    if not eligible:
        reasons["edition_withheld"] = tagged - history
        return counts, hits, reasons
    visited = set()
    for ordinal, (node, source, section, in_def) in enumerate(blocks, 1):
        text, refs = render(node, lang)
        plain = list(LABEL[lang].finditer(text))
        if not refs and not plain:
            continue
        veto = bool(OTHER.search(text)) or any(links(ref) for ref in refs)
        events = [(m.start(), m.end(), m.group(), "plain") for m in plain]
        for m, ref in zip(re.finditer(REF, text), refs, strict=True):
            if ref in visited:
                raise ValueError("tagged reference visited twice")
            visited.add(ref)
            label = scan.inner(ref)
            if lang == TC:
                label = label.replace(" ", "")
            if links(ref) or not LABEL[lang].fullmatch(label):
                reasons["linked_or_not_single_label"] += 1
                continue
            events.append((m.start(), m.end(), label, "tagged"))
        digest = None
        events.sort()
        for i, (start, end, label, channel) in enumerate(events):
            if channel == "plain":
                counts["plain"]["unresolved"] += 1
            parsed = scan.point(label)
            target = scan.target_path(parsed, section) if parsed else None
            if veto or re.match(r"\s*of\b", text[end:], re.I):
                reasons["external_or_link_context"] += 1
                continue
            if source not in active or target not in active:
                reasons["no_unique_active_address"] += 1
                continue
            before = events[i - 1][1] if i else 0
            after = events[i + 1][0] if i + 1 < len(events) else len(text)
            left = BOUNDARY.split(text[max(before, start - 200):start])[-1]
            right = BOUNDARY.split(text[end:min(after, end + 90)])[0]
            role, rule = cues(left, right, lang, in_def)
            if role == "unresolved":
                reasons["no_local_cue"] += 1
                continue
            counts[channel]["unresolved"] -= 1
            counts[channel][role] += 1
            if digest is None:
                projection = "\0".join([text, *(scan.inner(ref) for ref in refs)])
                digest = hashlib.sha256(projection.encode()).hexdigest()
            hits.append(Hit(source, target, role, rule, channel, ordinal, start, digest))
    reasons["outside_numbered_blocks"] = tagged - history - len(visited)
    unresolved = sum(group["unresolved"] for group in counts.values())
    if min(reasons.values(), default=0) < 0 or sum(reasons.values()) != unresolved:
        raise ValueError("unaccounted references")
    return counts, hits, reasons


def active_pair(chapter, versions, docs):
    left, right = (versions[lang] for lang in hkel.LANGUAGES)
    if (left["type"] != right["type"] or left["type"] not in {"O", "S"}
            or not left["version"] or not hkel.same_version(left["version"], right["version"])):
        return False
    for lang in hkel.LANGUAGES:
        row = versions[lang]
        fields = scan.document_fields(docs[lang])
        if (row["status"] != "InEffect" or row["status_code"] != "1"
                or row["current"] not in {"1", "true"} or row["pencil_marked"] not in {"false", "0"}
                or fields["docNumber"] != chapter or fields["docStatus"] != "In effect"
                or (fields["root_language"] or "").lower() not in scan.CONTEXT_LANG[lang]):
            return False
    return True


def align(pair):
    """Only identical unique source-target cues are paired across editions."""
    grouped = defaultdict(lambda: {EN: [], TC: []})
    for lang in hkel.LANGUAGES:
        for hit in pair[lang]:
            grouped[hit.source, hit.target][lang].append(hit)
    for key, sides in sorted(grouped.items()):
        left, right = sides[EN], sides[TC]
        if not left or not right:
            yield "one_language_only", None
        elif len(left) != 1 or len(right) != 1:
            yield "repeated", None
        elif (left[0].role, left[0].rule) != (right[0].role, right[0].rule):
            yield "different_cues", None
        else:
            yield "same_cue", (left[0], right[0])


def pairs(directory, audit):
    raw = directory / "raw"
    with ExitStack() as stack:
        files = {}
        for lang in hkel.LANGUAGES:
            meta, catalogue = hkel.read_catalogue(raw, lang, "all")
            if meta != audit["sources"][lang] or set(catalogue) != set(audit["chapters"]):
                raise ValueError(f"Require a matching complete listing for {lang}")
            for number, listed in catalogue.items():
                audited = audit["chapters"][number].get(lang, {})
                if (not re.fullmatch(r"A?[0-9]+[A-Z]{0,2}", number)
                        or any(audited.get(k) != v for k, v in listed.items())):
                    raise ValueError(f"{number} {lang}: edition metadata differs from list")
            for name, digest in meta["archives"].items():
                source = stack.enter_context((raw / name).open("rb"))
                if hkel.digest_stream(source, hkel.MAX_ZIP) != digest:
                    raise ValueError(f"{name}: SHA-256 mismatch")
                source.seek(0)
                files[name] = stack.enter_context(zipfile.ZipFile(source))
                hkel.xml_members(files[name])
        for chapter, versions in sorted(audit["chapters"].items()):
            docs = {}
            for lang in hkel.LANGUAGES:
                row = versions[lang]
                with files[row["archive"]].open(row["member"]) as stream:
                    data = stream.read(hkel.MAX_XML + 1)
                if len(data) > hkel.MAX_XML or hashlib.sha256(data).hexdigest() != row["sha256"]:
                    raise ValueError(f"{chapter} {lang}: XML digest mismatch")
                docs[lang] = hkel.parse_xml(data, row["filename"])
            yield chapter, versions, docs


def analyze(directory):
    audit_path = directory / "complete/audit.json"
    source = audit_path.read_bytes()
    audit = json.loads(source)
    rows, evidence = [], []
    totals = {lang: {channel: Counter() for channel in CHANNELS} for lang in hkel.LANGUAGES}
    reasons, rules = ({lang: Counter() for lang in hkel.LANGUAGES} for _ in range(2))
    alignment, matching, eligible = Counter(), Counter(), 0
    for chapter, versions, docs in pairs(directory, audit):
        permitted = active_pair(chapter, versions, docs)
        eligible += int(permitted)
        pair = {}
        for lang, root in docs.items():
            counts, hits, withheld = inspect(root, lang, permitted)
            pair[lang] = hits
            totals[lang]["tagged"].update(counts["tagged"])
            totals[lang]["plain"].update(counts["plain"])
            rules[lang].update(hit.rule for hit in hits)
            reasons[lang].update(withheld)
            tagged, plain = (sum(counts[channel].values()) for channel in CHANNELS)
            if tagged != sum(versions[lang]["links"].values()):
                raise ValueError(f"{chapter} {lang}: tagged totals disagree with edition audit")
            combined = counts["tagged"] + counts["plain"]
            rows.append([chapter, lang, tagged, plain, *(combined[role] for role in ROLES)])
        for state, result in align(pair):
            alignment[state] += 1
            if result:
                left, right = result
                matching[left.role] += 1
                evidence.append([chapter, versions[EN]["version"], *left[:4], *left[4:], *right[4:]])
    report = {"format": 1, "credit": hkel.CREDIT, "sources": audit["sources"],
              "audit_sha256": hashlib.sha256(source).hexdigest(), "editions": len(rows),
              "zero_tagged": sum(not row[2] for row in rows), "eligible_chapters": eligible,
              "totals": totals, "rules": rules, "unresolved_reasons": reasons,
              "alignment": alignment, "bilingual_cues": matching, "legal_assessment": "not_performed"}
    return report, rows, evidence


EVIDENCE = ("chapter", "version", "source", "target", "role", "rule",
            "en_channel", "en_block", "en_offset", "en_projection_sha256",
            "tc_channel", "tc_block", "tc_offset", "tc_projection_sha256")


def write_tsv(path, header, rows):
    with path.open("w", encoding="utf-8", newline="") as stream:
        writer = csv.writer(stream, delimiter="\t", lineterminator="\n")
        writer.writerow(header)
        writer.writerows(rows)


def values(numbers):
    if len(numbers) != len(COLUMNS) or any(type(n) is not int or n < 0 for n in numbers):
        raise ValueError("expected nonnegative counts")
    if sum(numbers[2:]) != numbers[0] + numbers[1] or numbers[2] > numbers[0]:
        raise ValueError("unbalanced cue counts")
    return "⟨" + ", ".join(map(str, numbers)) + "⟩"


def locator(role, channel, block, offset, digest):
    if (role not in ROLES or channel not in CHANNELS or not re.fullmatch("[0-9a-f]{64}", digest)
            or type(block) is not int or block < 1 or type(offset) is not int or offset < 0):
        raise ValueError("invalid evidence locator")
    return f'⟨.{role}, .{channel}, {block}, {offset}, "{digest}"⟩'


def lean_source(rows, evidence):
    lines = ["import HKLaw.RoleScan", "import HKLaw.EditionData", "",
             "-- Generated by scripts/role_scan.py. Department of Justice via DATA.GOV.HK.",
             "-- The HKSAR Government and relevant organisations retain rights in the data.",
             "namespace HKLaw.RoleScan.Snapshot", "",
             "set_option maxRecDepth 8192", "set_option maxHeartbeats 12000000", ""]
    for name, key in zip(("alternativeHoliday", "terminationAmount"), PINNED, strict=True):
        matches = [r for r in evidence if (r[0], r[2], r[3]) == key]
        if len(matches) != 1 or tuple(matches[0][4:6]) != PINNED[key]:
            raise ValueError(f"Review the corroborated statutory example at {key}")
        chapter, _, source, target, role, _, *rest = matches[0]
        lines.extend([f"def {name} : Example :=",
                      f'  ⟨"{chapter}", "{source}", "{target}",',
                      f"   {locator(role, *rest[:4])},",
                      f"   {locator(role, *rest[4:])}⟩", ""])
    lines.extend([
        "theorem readings_need_review :",
        "    alternativeHoliday.reading false = none ∧ terminationAmount.reading false = none := by decide",
        "",
        "theorem section39_model :",
        "    alternativeHoliday.reading true = some .ground ∧",
        "    Incorporation.alternative39_2A .ground ⟨true, 60, false, true, 47⟩ = false ∧",
        "    Incorporation.alternative39_2A .consequence ⟨true, 60, false, true, 47⟩ = true := by decide",
        "",
        "theorem section8A_model :",
        "    terminationAmount.reading true = some .consequence ∧",
        "    Incorporation.amount8A1 .consequence ⟨false, false, true⟩ 123 = some 123 ∧",
        "    Incorporation.amount8A1 .ground ⟨false, false, true⟩ 123 = none := by decide",
        "",
    ])
    batch_names = []
    total = [0] * len(COLUMNS)
    language = {EN: ".english", TC: ".traditionalChinese"}
    for start in range(0, len(rows), 32):
        index = f"{len(batch_names) + 1:04}"
        batch_names.append("batch" + index)
        lines.extend([f"def batch{index} : Batch where",
                      f"  inventory := HKLaw.Current.Snapshot.block{index}", "  rows := ["])
        items, subtotal = [], [0] * len(COLUMNS)
        for chapter, lang, *numbers in rows[start:start + 32]:
            if not re.fullmatch(r"A?[0-9]+[A-Z]{0,2}", chapter) or lang not in language:
                raise ValueError("invalid chapter or language")
            items.append(f'    ⟨"{chapter}", {language[lang]}, {values(numbers)}⟩')
            subtotal = [x + y for x, y in zip(subtotal, numbers, strict=True)]
        total = [x + y for x, y in zip(total, subtotal, strict=True)]
        lines.extend([",\n".join(items) + "]", "  totals := " + values(subtotal),
                      "  checked := by decide +kernel", ""])
    lines.extend(["def batches : List Batch := [" + ", ".join(batch_names) + "]", "",
                  "theorem same_inventory :",
                  "    batches.map Batch.inventory = HKLaw.Current.Snapshot.blocks := by rfl", "",
                  "theorem combined_counts :",
                  "    sum (batches.map Batch.totals) = " + values(total) + " := by decide +kernel",
                  "", "end HKLaw.RoleScan.Snapshot", ""])
    return "\n".join(lines)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path, help="snapshot containing raw/ and complete/audit.json")
    parser.add_argument("--counts", type=Path, required=True)
    parser.add_argument("--evidence", type=Path, required=True)
    parser.add_argument("--lean", type=Path, help="generate checks against HKLaw.EditionData")
    parser.add_argument("-o", "--output", type=Path, required=True)
    args = parser.parse_args(argv)
    try:
        report, rows, evidence = analyze(args.directory)
        module = lean_source(rows, evidence) if args.lean else None
        write_tsv(args.counts, HEADER, rows)
        write_tsv(args.evidence, EVIDENCE, evidence)
        if module is not None:
            args.lean.write_text(module, encoding="utf-8")
        args.output.write_text(json.dumps(report, sort_keys=True, indent=2, ensure_ascii=False) + "\n",
                               encoding="utf-8")
    except (OSError, ValueError, zipfile.BadZipFile) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    main()
