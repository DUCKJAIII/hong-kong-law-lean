#!/usr/bin/env python3
"""Historical bilingual structural audit of Cap. 622 in WIPO Lex record 15683.

Only section headings, fingerprints, commencement remarks and explicit references
to named sections of the predecessor Ordinance are captured. No consolidation,
subsection validation, legal effect or present-day status is inferred.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
import urllib.request
from collections import Counter
from pathlib import Path

if __package__:
    from .basic_law import ROOT, chapter_text, digest
else:
    from basic_law import ROOT, chapter_text, digest

SOURCE = "https://www.wipo.int/wipolex/en/legislation/details/15683"
ARCHIVE = ROOT / "data/companies_2014.json"
NUM = r"[0-9]+[A-Z]*"
PAREN = r"(?:\([0-9A-Za-z]+\))"
CITE = rf"{NUM}{PAREN}*"
MORE = rf"(?:{CITE}|{PAREN}+)"
EN = re.compile(
    rf"\b[Ss]ections?\s+({CITE}(?:(?:,\s*|\s+(?:and|or)\s+){MORE})*)"
    r",?\s+of(?:, and the Eighth Schedule to,)? the (?:pre-amended )?predecessor Ordinance\b"
)
TC = re.compile(rf"(?:修訂前的)?《前身條例》第({CITE}(?:[或、及]{MORE})*)條")
# A terminal 'of the predecessor Ordinance' can qualify two coordinated
# clauses, even when the qualifier appears only once. Keep this narrowly
# reviewed syntax separate from the immediate pattern (see s.766(1)(a)).
SHARED_EN = re.compile(
    rf"\bunder section ({CITE}), or on which the order was made under section "
    rf"{CITE}, of the predecessor Ordinance\b"
)
HEADINGS = {"en": re.compile(r"(?m)^[ \t]*Section:\s*(\d+)\b"),
            "tc": re.compile(r"(?m)^[ \t]*條：\s*(\d+)\b")}
SCHEDULE = {"en": re.compile(r"(?m)^[ \t]*Schedule:\s*1\b"),
            "tc": re.compile(r"(?m)^[ \t]*附表：\s*1\b")}


def normalize(body: str, lang: str) -> str:
    if lang == "en":
        body = re.sub(r"Cap 622 - Companies Ordinance \d+", " ", body)
        return " ".join(body.split())
    body = re.sub(r"第\s*622\s*章\s*-\s*《公司條例》\s*\d+", "", body)
    return "".join(body.split()).replace("（", "(").replace("）", ")")


def shared_qualifiers(body: str, lang: str) -> list[str]:
    if lang == "tc":
        return []
    return [re.sub(PAREN, "", s) for s in SHARED_EN.findall(normalize(body, lang))]


def mentions(body: str, lang: str, *, fixed_only=False) -> list[str]:
    """Count explicit section *numbers*, not all their subsection references."""
    pattern = {"en": EN, "tc": TC}[lang]
    found = []
    for match in pattern.finditer(normalize(body, lang)):
        if fixed_only and not ("pre-amended " in match[0] or "修訂前的" in match[0]):
            continue
        stripped = re.sub(PAREN, "", match[1])
        found.extend(re.findall(NUM, stripped))
    if not fixed_only:
        found.extend(shared_qualifiers(body, lang))
    return sorted(found)


def remark(text: str, lang: str):
    if lang == "en":
        if re.search(r"Remarks:\s+Not yet in operation", text):
            return "whole"
        if "not yet in operation" in text:
            return "partial"
    else:
        if "附註：尚未實施" in text:
            return "whole"
        if "尚未實施" in text:
            return "partial"
    return "unmarked"


def sections(text: str, lang: str) -> dict[int, dict]:
    # Both renderings include an appendix after the 921 numbered main sections.
    text = SCHEDULE[lang].split(text, maxsplit=1)[0]
    items = list(HEADINGS[lang].finditer(text))
    numbers = [int(m[1]) for m in items]
    if numbers != list(range(1, 922)):
        missing = sorted(set(range(1, 922)) - set(numbers))
        raise ValueError(f"{lang}: expected ordered main sections 1–921, got {len(numbers)}. Missing {missing[:20]}")
    data = {}
    for i, start in enumerate(items):
        end = items[i + 1].start() if i + 1 < len(items) else len(text)
        body = normalize(text[start.end():end], lang)
        if len(body) < 10:
            raise ValueError(f"{lang}: truncated section {numbers[i]}")
        data[numbers[i]] = {"sha256": digest(body), "predecessor": mentions(body, lang),
                            "pre_amended": mentions(body, lang, fixed_only=True),
                            "remark": remark(body, lang)}
        shared = shared_qualifiers(body, lang)
        if shared:
            data[numbers[i]]["shared_qualifier"] = shared
    return data


def from_html(source: str) -> dict:
    """Read a combined rendering. Require both markers to bound the final section."""
    text = chapter_text(source)
    if not all(pat.search(text) for pat in SCHEDULE.values()):
        raise ValueError("expected the two full 2014 texts including Schedule 1 markers")
    return extract(text, text)


def fetch() -> dict:
    request = urllib.request.Request(SOURCE, headers={"User-Agent": "HKLaw-research/0.1"})
    with urllib.request.urlopen(request, timeout=90) as response:
        if not response.geturl().startswith("https://"):
            raise ValueError("expected an HTTPS record")
        page = response.read(32 * 1024 * 1024 + 1)
    if len(page) > 32 * 1024 * 1024:
        raise ValueError("unexpectedly large archive rendering")
    return from_html(page.decode("utf-8-sig"))


def extract(en, tc):
    left, right = sections(en, "en"), sections(tc, "tc")
    return {"source": SOURCE, "edition": "2014", "sections": [
        {"number": n, "en": left[n], "tc": right[n]} for n in left
    ]}


def audit(snapshot: dict) -> dict:
    if snapshot["source"] != SOURCE or snapshot["edition"] != "2014":
        raise ValueError("unsupported source or edition")
    rows = snapshot["sections"]
    if [r["number"] for r in rows] != list(range(1, 922)):
        raise ValueError("incomplete or reordered historical section index")
    result = {"sections": len(rows), "edition": "2014", "source": SOURCE, "review": []}
    for lang in ("en", "tc"):
        counts, sources, pairs, shared, fixed = Counter(), [], set(), {}, {}
        marked = {"whole": [], "partial": []}
        for row in rows:
            n, data = row["number"], row[lang]
            if not re.fullmatch("[0-9a-f]{64}", data["sha256"]):
                raise ValueError(f"bad section fingerprint at {n}")
            if data["remark"] != "unmarked":
                if data["remark"] not in marked:
                    raise ValueError(f"unexpected commencement label at {n}")
                marked[data["remark"]].append(n)
            for label, group in (("pre_amended", fixed), ("shared_qualifier", shared)):
                subset = data.get(label, [])
                if Counter(subset) - Counter(data["predecessor"]):
                    raise ValueError(f"{label} outside predecessor references at {n}")
                if subset:
                    group[n] = subset
            if data["predecessor"]:
                sources.append(n)
                for old in data["predecessor"]:
                    if not re.fullmatch(NUM, old):
                        raise ValueError(f"malformed predecessor number at {n}")
                    counts[old] += 1
                    pairs.add((n, old))
        result[lang] = {"source_sections": len(sources), "distinct_pairs": len(pairs),
                        "number_occurrences": sum(counts.values()), "distinct_numbers": len(counts),
                        "targets": dict(sorted(counts.items())), "not_yet_in_operation": marked,
                        "pre_amended": fixed, "shared_qualifier": shared}
    for row in rows:
        for key in ("predecessor", "pre_amended", "remark"):
            if row["en"][key] != row["tc"][key]:
                result["review"].append({"section": row["number"], "field": key,
                                         "en": row["en"][key], "tc": row["tc"][key]})
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    source = parser.add_mutually_exclusive_group()
    source.add_argument("--extract", nargs=2, type=Path, metavar=("EN_TEXT", "TC_TEXT"),
                        help="rendered WIPO Lex chapter text, with one heading per line")
    source.add_argument("--html", type=Path, help="combined HTML rendering of the WIPO Lex record")
    source.add_argument("--fetch", action="store_true", help="try downloading the WIPO Lex HTML record")
    parser.add_argument("--write", type=Path, help="write a new structural projection")
    parser.add_argument("--section", type=int, choices=range(1, 922), metavar="1..921")
    args = parser.parse_args()
    try:
        if args.extract:
            snapshot = extract(*(f.read_text(encoding="utf-8-sig") for f in args.extract))
        elif args.html:
            snapshot = from_html(args.html.read_text(encoding="utf-8-sig"))
        elif args.fetch:
            snapshot = fetch()
        else:
            snapshot = json.loads(ARCHIVE.read_text(encoding="utf-8"))
        result = audit(snapshot)
    except (OSError, ValueError, KeyError) as exc:
        parser.error(str(exc))
    if args.write:
        args.write.parent.mkdir(parents=True, exist_ok=True)
        args.write.write_text(json.dumps(snapshot, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    display = snapshot["sections"][args.section - 1] if args.section else result
    print(json.dumps(display, ensure_ascii=False, indent=2))
    return int(bool(result["review"]))


if __name__ == "__main__":
    sys.exit(main())
