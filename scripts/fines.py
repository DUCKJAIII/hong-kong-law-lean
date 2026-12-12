#!/usr/bin/env python3
"""Pair explicit fine levels in the two Hong Kong texts. See docs/FINES.md."""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
import csv
from datetime import datetime
import io
import json
from pathlib import Path
import re
from typing import NamedTuple

if __package__:
    from . import current, findings, hkel, role_scan, scan
else:
    import current
    import findings
    import hkel
    import role_scan
    import scan

RELEASE = "a06088fd2679d2bf48262ac6"
EN, TC = hkel.LANGUAGES
TABLE = current.ROOT / "data/fines_20261207.tsv"
REPORT = current.ROOT / "results/fines.json"
LEAN = current.ROOT / "HKLaw/FineData.lean"
AMOUNTS = (2000, 5000, 10000, 25000, 50000, 100000)
BANK_TIERS = (4000, 10000, 20000, 50000, 100000, 200000, 400000, 1000000, 2000000)
SPELLINGS = (
    ("228", "s14", "level l", 1),
    ("228", "s15", "level l", 1),
    ("228", "s22_1", "level l", 1),
    ("602", "s42_5", "leve1 4", 4),
)
HEADER = ("chapter", "version", "source", "ordinal", "level", "hkd", "cue", "section_flags")
FINE = {
    EN: re.compile(r"\bfine\s+(?:at|not exceeding)\s+level\s+([1-6])(?!\w|\.\d)", re.I),
    TC: re.compile(r"第([1-6])級(?:的)?罰款|罰款(?:不|不得)超[過逾]第([1-6])級"),
}
PARTIAL = re.compile(r"not yet in (?:operation|force)|partially commenced|suspended|尚未(?:實施|生效)|部分(?:實施|生效)|暫時中止", re.I)
OMIT = role_scan.OMIT | {"amendingFormula", "action", "definition", "def"}
BLOCK = {"content", "leadIn", "continued", "proviso", "text"}
DELEGATION = re.compile(r"\b(?:regulations?|by-laws?|rules?|subsidiary legislation)\b", re.I)
LIABILITY = re.compile(r"\bliable(?: on (?:summary )?conviction(?: on indictment)?)? to a $", re.I)
FLAGS = {
    "continuing": r"continuing (?:offence|penalty)|daily fine|for (?:each|every) day|每日罰款|持續的?罪行|持續的?犯罪",
    "custody": r"imprisonment|監禁",
    "mode": r"summary conviction|on indictment|簡易程序|循公訴",
    "repeat": r"(?:first|second|subsequent) conviction|初犯|再犯|其後定罪|首次定罪",
    "qualification": r"without (?:lawful authority|reasonable excuse)|unless|except|defen[cs]e|免責|辯解|除非",
    "rulemaking": r"may (?:by|make) (?:regulations?|rules?|by-laws?)|訂立規例|訂立規則|訂立附例",
}
CONTEXT = {name: re.compile(pattern, re.I) for name, pattern in FLAGS.items()}


class Mention(NamedTuple):
    level: int
    direct: bool
    power: bool
    flags: frozenset[str]


def schedule(root, lang, banking=False):
    """Check the ordinary scale in Cap. 221 or the distinct nine tiers in Cap. 155."""
    section, table, prefix, expected = (("s132B", "sch13", "Tier", BANK_TIERS) if banking
                                        else ("s113B", "sch8", "Level", AMOUNTS))
    sections = root.findall(f"{{*}}main//{{*}}section[@temporalId='{section}']")
    schedules = root.findall(f"{{*}}main/{{*}}schedule[@temporalId='{table}']")
    if any(len(xs) != 1 or xs[0].get("status") != "operational" for xs in (sections, schedules)):
        raise ValueError(f"Expected one operational {section} and {table}")
    amounts = []
    for row in schedules[0].iterfind(".//{*}tr"):
        cells = [scan.inner(c).replace(" ", "") for c in row.findall("{*}td") if scan.inner(c)]
        if not cells and banking:
            continue
        i = len(amounts) + 1
        level = f"{prefix}{i}" if lang == EN else f"第{i}級"
        if len(cells) != 2 or cells[0] != level or not re.fullmatch(r"\$[0-9]{1,3}(?:,[0-9]{3})+", cells[1]):
            raise ValueError(f"Unexpected {table} row")
        amounts.append(int(cells[1][1:].replace(",", "")))
    if tuple(amounts) != expected:
        raise ValueError(f"{table} changed. Revisit the dated scale.")
    return tuple(amounts)


def projected(block, lang):
    """Keep inline formatting, break at excluded content and subordinate sources."""
    parts = []

    def walk(node):
        parts.append(node.text or "")
        for child in node:
            tag = hkel.local(child.tag)
            if (tag in OMIT or tag in scan.LEVELS or tag in BLOCK or tag == "ref"
                    or child.get("status", "operational") != "operational"
                    or child.get(hkel.XML + "lang", lang).lower() not in scan.CONTEXT_LANG[lang]):
                parts.append("\uffff")
            else:
                walk(child)
            parts.append(child.tail or "")

    walk(block)
    text = scan.normal("".join(parts))
    return text if lang == EN else text.replace(" ", "")


def inspect(root, lang):
    """Return ordered mentions at unique printed locations in operational sections."""
    main = root.find("{*}main")
    if main is None:
        raise ValueError("Expected HKLM main text")
    addresses, nodes, mentions = Counter(), {}, defaultdict(list)
    stack = [(main, "", None, True)]
    while stack:
        n, source, section, live = stack.pop()
        tag = hkel.local(n.tag)
        if (tag in OMIT or tag == "ref"
                or n.get(hkel.XML + "lang", lang).lower() not in scan.CONTEXT_LANG[lang]):
            continue
        live = live and n.get("status", "operational") == "operational"
        if tag in scan.LEVELS:
            source = scan.printed_path(tag, n, source)
            if tag == "section":
                section = n
                live = live and n.get("status") == "operational"
            if source:
                addresses[source] += 1
        if live and section is not None and source and tag in BLOCK:
            text = projected(n, lang)
            for match in FINE[lang].finditer(text):
                if section not in nodes:
                    # Withhold the whole section where the XML itself warns of partial commencement.
                    if any(PARTIAL.search(scan.inner(note)) for note in section.iterfind(".//{*}editorialNote")):
                        nodes[section] = None
                    else:
                        context = scan.inner(section)
                        nodes[section] = frozenset(k for k, p in CONTEXT.items() if p.search(context))
                flags = nodes[section]
                if flags is None:
                    continue
                left = text[max(0, match.start() - 120):match.start()]
                if lang == EN:
                    direct = bool(LIABILITY.search(left))
                    power = bool(re.search(r"\bprescrib\w*\b", left, re.I) or DELEGATION.search(left)) and bool(
                        re.search(r"\b(?:not exceeding|shall (?:not )?exceed|exceed)\b", left + match[0], re.I))
                else:
                    direct = bool(re.search(r"可各?處$", left))
                    power = bool(re.search(r"訂明|訂立", left) and re.search(r"超[過逾]", left + match[0]))
                index = next(x for x in match.groups() if x is not None)
                mentions[source].append(Mention(int(index), direct, power, flags))
        stack.extend((child, source, section, live) for child in reversed(n))
    # A duplicate parent also makes its descendants unsuitable for an automatic join.
    return {source: values for source, values in mentions.items()
            if all(addresses[k] == 1 for k in ancestors(source))}


def ancestors(source):
    while source:
        yield source
        source = source.rpartition("_")[0]


def align(chapter, version, en, tc):
    """Preserve all occurrences only when both ordered level sequences agree."""
    matches, issues = [], []
    for key in sorted(set(en) | set(tc)):
        a, b = en.get(key, []), tc.get(key, [])
        x, y = [item.level for item in a], [item.level for item in b]
        if x != y:
            issues.append({"chapter": chapter, "source": key, "en": x, "tc": y})
            continue
        for i, (left, right) in enumerate(zip(a, b), 1):
            flags = left.flags | right.flags
            if left.power and right.power:
                cue = "prescription"
            elif left.direct and right.direct and not (left.power or right.power or "rulemaking" in flags):
                cue = "liability"
            else:
                cue = "context"
            matches.append((chapter, version, key, i, left.level, AMOUNTS[left.level - 1],
                            cue, ",".join(sorted(flags)) or "-"))
    return matches, issues


def extract(directory):
    audit = json.loads((directory / "complete/audit.json").read_text(encoding="utf-8"))
    if current.release_id(audit["sources"]) != RELEASE:
        raise ValueError("This projection is pinned to the 7 December 2026 XML release")
    rows, issues = [], []
    verified = set()
    for chapter, versions, docs in role_scan.pairs(directory, audit):
        if (not role_scan.active_pair(chapter, versions, docs)
                or any(cue in (versions[TC]["title"] or "") for cue in findings.CUES)):
            continue
        if chapter in {"221", "155"}:
            for lang in hkel.LANGUAGES:
                schedule(docs[lang], lang, banking=chapter == "155")
            verified.add(chapter)
        for cap, source, observed, level in SPELLINGS:
            if chapter == cap:
                for lang, token in ((EN, "fine at " + observed), (TC, f"第{level}級罰款")):
                    hits = docs[lang].findall(f"{{*}}main//*[@temporalId='{source}']")
                    if len(hits) != 1 or token not in scan.inner(hits[0]):
                        raise ValueError(f"Revisit spelling observation in {cap} {source}")
                verified.add(chapter)
        version = datetime.fromisoformat(versions[EN]["version"]).date().isoformat()
        matches, unmatched = align(chapter, version, inspect(docs[EN], EN), inspect(docs[TC], TC))
        rows.extend(matches)
        issues.extend(unmatched)
    if verified != {"221", "155", "228", "602"} or not rows:
        raise ValueError("Missing scale or empty release")
    return rows, issues


def tabulate(rows):
    output = io.StringIO()
    writer = csv.writer(output, delimiter="\t", lineterminator="\n")
    writer.writerow(HEADER)
    writer.writerows(rows)
    return output.getvalue()


def valid_key(chapter, source):
    return bool(re.fullmatch(r"[0-9]+[A-Z]{0,2}", chapter) and scan.ADDRESS.fullmatch(source))


def read_rows(text):
    """Validate the exact projection before emitting any Lean expression."""
    reader = csv.reader(io.StringIO(text), delimiter="\t", strict=True)
    if next(reader, None) != list(HEADER):
        raise ValueError("Unexpected fine header")
    rows, versions = [], {}
    previous, expected = ("", ""), 0
    for cap, version, source, ordinal, level, hkd, cue, flags in reader:
        if (not valid_key(cap, source) or not re.fullmatch(r"[0-9]{4}-[0-9]{2}-[0-9]{2}", version)
                or datetime.fromisoformat(version).date().isoformat() != version
                or versions.setdefault(cap, version) != version):
            raise ValueError(f"Invalid location or edition at line {reader.line_num}")
        if not all(re.fullmatch("[1-9][0-9]{0,5}", n) for n in (ordinal, level, hkd)):
            raise ValueError("Expected positive whole numbers")
        key = (cap, source)
        expected = expected + 1 if key == previous else 1
        if (key < previous or int(ordinal) != expected or not 1 <= int(level) <= 6
                or AMOUNTS[int(level) - 1] != int(hkd)):
            raise ValueError("Invalid order, index or scale value")
        previous = key
        names = flags.split(",")
        if (cue not in {"liability", "prescription", "context"}
                or flags != "-" and (names != sorted(set(names)) or set(names) - FLAGS.keys())):
            raise ValueError("Unexpected cue or flags")
        rows.append((cap, version, source, int(ordinal), int(level), int(hkd), cue, flags))
    if not rows or tabulate(rows) != text:
        raise ValueError("Empty or non-canonical fine data")
    return rows


def report(rows, issues):
    keys = Counter((r[0], r[2]) for r in rows)
    previous = ("", "")
    for issue in issues:
        key = (issue["chapter"], issue["source"])
        if (not valid_key(*key) or key <= previous or key in keys or issue["en"] == issue["tc"]
                or set(issue) != {"chapter", "source", "en", "tc"}
                or any(type(items) is not list or any(type(i) is not int or not 1 <= i <= 6 for i in items)
                       for items in (issue["en"], issue["tc"]))):
            raise ValueError("Invalid withheld location")
        previous = key
    return {
        "credit": hkel.CREDIT,
        "release": RELEASE,
        "basis": "Cap. 221 s. 113B and Schedule 8",
        "unit": "Paired explicit level occurrences, not offences or sentences",
        "tsv_sha256": current.text_hash(tabulate(rows)),
        "paired_mentions": len(rows),
        "chapters": len({r[0] for r in rows}),
        "distinct_locations": len(keys),
        "multi_locations": sum(n > 1 for n in keys.values()),
        "by_level": dict(Counter(str(r[4]) for r in rows)),
        "by_cue": dict(Counter(r[6] for r in rows)),
        "section_flags_by_mention": dict(Counter(s for r in rows for s in r[7].split(",") if s != "-")),
        "withheld_locations": len(issues),
        "withheld_both_nonempty": sum(bool(i["en"] and i["tc"]) for i in issues),
        "spelling_controls": [{"chapter": c, "source": k, "observed_en": x, "tc_level": n}
                              for c, k, x, n in SPELLINGS],
        "withheld": issues,
    }


def emit(rows):
    output = [
        "import HKLaw.Fines", "",
        "-- Generated by scripts/fines.py. Department of Justice via DATA.GOV.HK.",
        "-- The HKSAR Government and the providers retain rights in the source data.",
        "namespace HKLaw.Fines.Snapshot", "",
        "set_option maxRecDepth 8192",
        "set_option maxHeartbeats 12000000", "",
    ]
    names = []
    for start in range(0, len(rows), 80):
        batch = rows[start:start + 80]
        name = f"batch{len(names)+1:03d}"
        names.append(name)
        values = [f'    ⟨"{cap}", "{version}", "{source}", {i}, {level}, {hkd}, .{cue}, "{flags}"⟩'
                  for cap, version, source, i, level, hkd, cue, flags in batch]
        output.extend([f"def {name} : Block where", "  rows := [",
                       ",\n".join(values) + "]", f"  count := {len(values)}",
                       "  checked := by decide +kernel", ""])
    output.extend(["def blocks : List Block := [", "  " + ",\n  ".join(names) + "]", "",
                   f"theorem total : (blocks.map Block.count).sum = {len(rows)} := by decide +kernel",
                   "", "def lookup (chapter source : String) : List Occurrence :=",
                   "  (blocks.flatMap Block.rows).filter fun r => r.chapter == chapter && r.source == source",
                   "", "end HKLaw.Fines.Snapshot", ""])
    return "\n".join(output)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--from-release", type=Path, help="Complete local HKeL release directory")
    parser.add_argument("--check", action="store_true", help="Compare instead of writing")
    args = parser.parse_args()
    if args.from_release:
        rows, issues = extract(args.from_release)
        table = tabulate(rows)
    else:
        table = TABLE.read_bytes().decode("utf-8")
        issues = json.loads(REPORT.read_text(encoding="utf-8"))["withheld"]
    rows = read_rows(table)
    summary = report(rows, issues)
    payload = json.dumps(summary, ensure_ascii=False, indent=2, sort_keys=True) + "\n"
    for path, data in ((TABLE, table), (REPORT, payload), (LEAN, emit(rows))):
        if args.check:
            if not path.exists() or path.read_bytes() != data.encode("utf-8"):
                raise SystemExit(f"Stale fine projection: {path.name}")
        else:
            current.save(path, data)
    print(f"{len(rows)} paired fine mentions in {summary['chapters']} chapters, "
          f"{len(issues)} withheld locations")


if __name__ == "__main__":
    main()
