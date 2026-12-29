#!/usr/bin/env python3
"""Summarise the independent pass over actual HKLM nodes and reference labels.

Use a release directory containing raw and complete/audit.json. A candidate is
a field-level observation to investigate. It is never auto-promoted to a defect.
"""

from __future__ import annotations

import argparse
from collections import Counter, defaultdict
import csv
import io
import json
from pathlib import Path
import re
import sys

if __package__:
    from . import current, hkel, scan
else:
    import current
    import hkel
    import scan

LANGS = hkel.LANGUAGES
CUES = ("只有英文文本", "只有英文本")
REVIEW_FIELDS = ["chapter", "language", "where", "check", "observed", "comparison", "count", "action"]
ACTION = {
    "root_language": "Check the XML language declaration against the listed edition and body.",
    "main_language": "Check the main language declaration and the contents of this edition.",
    "docNumber": "Compare the embedded chapter number with the list, filename and body.",
    "identifier": "Repair the internal identifier only after confirming the authoritative chapter.",
    "date": "Compare publisher dates and time zones. Preserve non-midnight commencement information.",
    "unlisted_uri": "Read both notes and the enacted text. Check a wrong link separately from the wording.",
    "uri_label": "Compare the displayed chapter with the URI and check amendment and savings history.",
    "temporal_label": "Compare temporalId and printed num value with the correct level and both texts.",
    "different_main_sections": "Align the numbered sections, including omission markers and official language availability.",
    "paired_label": "Read the entire pair. Check enumeration, anaphora, source order, and the document being cited.",
    "local_missing": "Check context, neighbouring text, an external instrument, renumbering and saving provisions.",
    "local_inactive": "Check the provision status, commencement, event date and savings before proposing any amendment.",
    "different_local": "Check both editions for differing structure, markup or a misaligned address.",
    "chapter_pair": "Check target chapter codes in both texts. Distinguish the label from the URI.",
}


def human(value):
    if value is None:
        return ""
    return str(value)


def ordered(values):
    return sorted(values, key=lambda x: tuple(str(y or "") for y in x))


def output_table(rows):
    out = io.StringIO(newline="")
    writer = csv.writer(out, delimiter="\t", lineterminator="\n")
    writer.writerow(REVIEW_FIELDS)
    for row, n in sorted(rows.items()):
        writer.writerow([*(current.tsv_cell(cell) for cell in row), n, ACTION[row[3]]])
    return out.getvalue()


def status_of(doc, path):
    if path in doc["duplicate"]:
        return "ambiguous"
    found = doc["nodes"].get(path)
    if found is None:
        return "missing"
    return found[1] or "no_status"


def same_signal(left, right):
    """Drop perfectly paired occurrences. Return two single unmatched signatures if present."""
    l, r = Counter(left), Counter(right)
    a, b = l - r, r - l
    if a.total() == b.total() == 1:
        return next(iter(a)), next(iter(b))
    return None


def analysis(pairs, audit):
    checks, warnings, identity = Counter(), Counter(), Counter()
    by_language = {lang: Counter() for lang in LANGS}
    sections = {lang: Counter() for lang in LANGS}
    details = {}
    rollup = {}
    chapters = audit["chapters"]
    seen = set()
    for number, pair in pairs:
        if number in seen:
            raise ValueError("Duplicate scan pair")
        seen.add(number)
        editions = chapters[number]
        placeholder = any(cue in (editions["zh-Hant"]["title"] or "") for cue in CUES)
        same = hkel.same_version(*(editions[lang]["version"] for lang in LANGS))
        eligible = not placeholder and same and all(e["status_code"] == "1" for e in editions.values())
        plain, mentions, explicit = {}, {}, {}
        checks["chapter_pairs"] += 1
        checks["english_only_title"] += int(placeholder)
        checks["code1_pairs_without_english_only_title"] += int(eligible)
        def warn(lang, path, code, left, right):
            warnings[(number, lang, path, code, human(left), human(right))] += 1
        for lang in LANGS:
            edition, doc = editions[lang], pair[lang]
            f, counts = doc["fields"], by_language[lang]
            counts["documents"] += 1
            diff = set()
            for key in ("root_language", "main_language"):
                if f.get(key) and f[key].lower() not in scan.CONTEXT_LANG[lang]:
                    warn(lang, "xml", key, f[key], lang)
                    diff.add(key)
                if not f.get(key):
                    counts["absent_" + key] += 1
            if f.get("docNumber") and f["docNumber"] != number:
                warn(lang, "meta", "docNumber", f["docNumber"], number)
                diff.add("docNumber")
            if not f.get("docNumber"):
                counts["absent_docNumber"] += 1
            if f.get("identifier"):
                ident = scan.chapter_link(f["identifier"])
                if ident:
                    counts["checked_identifier"] += 1
                    if ident[0] != number:
                        warn(lang, "meta", "identifier", f["identifier"], number)
                        diff.add("identifier")
                else:
                    counts["unparsed_identifier"] += 1
            else:
                counts["absent_identifier"] += 1
            if f.get("date") and edition["version"] and not hkel.same_version(f["date"], edition["version"]):
                warn(lang, "meta", "date", f["date"], edition["version"])
                diff.add("date")
            if diff:
                identity[(number, lang)] += 1
                counts["editions_with_metadata_contrast"] += 1
                for k in diff:
                    counts[k + "_contrast"] += 1
            counts["main_numbered_paths"] += len(doc["nodes"])
            counts["duplicate_paths"] += len(doc["duplicate"])
            counts["temporal_label_contrasts"] += len(doc["labels"])
            for where, tag, printed, name in doc["labels"]:
                warn(lang, where, "temporal_label", printed, name)
            sections[lang].update(doc["sections"].values())
            plain[lang], mentions[lang] = defaultdict(list), defaultdict(list)
            explicit[lang] = Counter()
            for where, cap, tail, label, href, main in doc["href"]:
                counts["chapter_uris"] += 1
                if href.lower().startswith("hk/"):
                    counts["relative_chapter_uri"] += 1
                if cap not in chapters:
                    counts["unlisted_uri"] += 1
                    warn(lang, where, "unlisted_uri", href, "no matching chapter in the list")
                if label:
                    counts["visible_chapter_compared"] += 1
                    if label != cap:
                        counts["uri_label_contrast"] += 1
                        warn(lang, where, "uri_label", href, label)
                if eligible and main and where and where not in doc["duplicate"]:
                    mentions[lang][where].append(cap)
            if eligible:
                for where, kind, sig, target, veto in doc["plain"]:
                    if where not in doc["nodes"] or where in doc["duplicate"]:
                        continue
                    counts["numeric_signatures"] += 1
                    plain[lang][where].append(sig)
                    if not veto and target and kind != "bare":
                        explicit[lang][where, target] += 1
                        counts["explicit_without_scope_cue"] += 1
        en, tc = (pair[lang] for lang in LANGS)
        left, right = (set(doc["sections"]) for doc in (en, tc))
        if not placeholder and same and (left != right):
            checks["main_section_label_differences"] += 1
            warn("both", "main", "different_main_sections",
                 " ".join(sorted(left - right)), " ".join(sorted(right - left)))
        if not eligible:
            continue
        for traces, code in ((plain, "paired_label"), (mentions, "chapter_pair")):
            a, b = (traces[l] for l in LANGS)
            for where in sorted(set(a) & set(b)):
                if (where not in en["nodes"] or where not in tc["nodes"]
                        or en["nodes"][where][0] != tc["nodes"][where][0]):
                    continue
                checks[code + "_shared_sources"] += 1
                if Counter(a[where]) == Counter(b[where]):
                    checks[code + "_equal_multisets"] += 1
                elif change := same_signal(a[where], b[where]):
                    checks[code + "_single_exchange"] += 1
                    warn("both", where, code, change[0], change[1])
                else:
                    checks[code + "_other_difference"] += 1
        common = explicit["en"] & explicit["zh-Hant"]
        stats = Counter()
        for (where, dest), n in sorted(common.items()):
            if en["nodes"][where][0] != tc["nodes"][where][0]:
                continue
            x, y = status_of(en, dest), status_of(tc, dest)
            kind = ("different" if x != y else
                    "missing" if x == "missing" else "operational" if x == "operational" else
                    "ambiguous" if x == "ambiguous" else "inactive")
            stats[kind] += n
            checks["common_explicit_distinct"] += 1
            checks["common_explicit_occurrences"] += n
            checks["common_explicit_" + kind] += n
            if kind == "missing":
                warn("both", where, "local_missing", dest, "no matching temporalId")
            elif kind == "inactive":
                warn("both", where, "local_inactive", dest, x)
            elif kind in ("different", "ambiguous"):
                warn("both", where, "different_local", dest, x + " / " + y)
            if where != dest and (dest, where) in common and where < dest:
                checks["reciprocal_pairs"] += 1
        if stats:
            rollup[number] = dict(stats)
            checks["chapters_with_common_explicit"] += 1
        if common:
            details[number] = [[src, dst, n, status_of(en, dst), status_of(tc, dst)]
                               for (src, dst), n in sorted(common.items())
                               if en["nodes"][src][0] == tc["nodes"][src][0]]
    if seen != set(chapters):
        raise ValueError("Scan omitted chapters")
    summary = {"release": current.release_id(audit["sources"]), "credit": hkel.CREDIT,
               "checks": dict(sorted(checks.items())), "languages": by_language,
               "distinct_documents_with_metadata_contrasts": len(identity),
               "main_section_status_by_language": sections,
               "grouped_review_items": dict(sorted(Counter(row[3] for row in warnings).items())),
               "legal_defect_count": None}
    return summary, warnings, rollup, details


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("release", type=Path, help="release directory containing raw/ and complete/")
    parser.add_argument("--refresh", action="store_true")
    parser.add_argument("--include-schedules", action="store_true",
                        help="also scan numbered provisions and plain references inside schedules")
    parser.add_argument("--legacy-act-veto", action="store_true",
                        help="reproduce the historical case-insensitive 'Act' external-cue filter")
    args = parser.parse_args(argv)
    d = args.release
    audit = json.loads((d / "complete/audit.json").read_text(encoding="utf-8"))
    if audit["group"] != "all":
        parser.error("The all-group audit is required")
    pairs = scan.scan(d, audit, args.refresh,
                      include_schedules=args.include_schedules,
                      legacy_act_veto=args.legacy_act_veto)
    summary, warnings, rollup, details = analysis(pairs, audit)
    folder = d / ("analysis-schedules" if args.include_schedules else "analysis")
    folder.mkdir(exist_ok=True)
    current.write_json(folder / "findings.json", summary)
    current.save(folder / "findings.tsv", output_table(warnings))
    current.write_json(folder / "chapter-checks.json", rollup)
    current.save(folder / "addresses.json", json.dumps(details, separators=(",", ":"), sort_keys=True))
    print(json.dumps(summary, indent=2, sort_keys=True))
    return 0


if __name__ == "__main__":
    sys.exit(main())
