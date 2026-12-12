#!/usr/bin/env python3
"""Compare explicit same-section subsection citations in the 2014 Cap. 622 renderings."""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from collections import Counter
from pathlib import Path

if __package__:
    from . import companies as co
else:
    import companies as co

SNAPSHOT = co.ROOT / "data/subsections_2014.json"
LANGS = ("en", "tc")
# Some labels are attached to the preceding sentence, others start on a new line.
# An opening parenthesis without a closer is a warning, never a recovered label.
MARKER = {
    "en": re.compile(r"(?:^|\. |[0-9]{2}/[0-9]{2}/2014 |Remarks: Not yet in operation )"
                     r"\(([1-9][0-9]*)(\)|(?= [A-Z]))"),
    "tc": re.compile(r"(?:^|。|[0-9]{2}/[0-9]{2}/2014|附註：尚未實施)"
                     r"\(([1-9][0-9]*)(\)|(?=[\u4e00-\u9fff]))"),
}
NUMBER = r"\(([1-9][0-9]*)\)"
CHILD = r"(?:\([a-zA-Z]+\))"
FIRST = rf"{NUMBER}{CHILD}*"
NEXT = rf"(?:{FIRST}|{CHILD}+)"
REF = {
    "en": re.compile(rf"\b[Ss]ubsections? +({FIRST}(?:(?:, *(?:(?:and|or) +)?| (?:and|or|to) +){NEXT})*)"),
    "tc": re.compile(rf"第({FIRST}(?:[、及或至和與]{NEXT})*)款"),
}
NOTE = {"en": re.compile(r"\b(?:Notes?|Remarks?)[—:]|_{4,}"),
        "tc": re.compile(r"附註[—：]|註：|_{4,}")}
EN_OTHER = re.compile(
    r"^[), ]*of (?:that section|another section|such section|section [0-9]+|Schedule [0-9]+"
    r"|the (?:[A-Za-z]+ )*(?:Ordinance|Regulations?))\b", re.IGNORECASE)
TC_OTHER = re.compile(r"(?:該條|該款|上述條文|第[0-9]+[A-Z]*條|第[0-9]+[A-Z]*章\)|附表[0-9]+|》)(?:的)?\(?$")
GUARDS = {"qualified", "note_or_tail", "range"}


def unquoted(text: str) -> str:
    """Mask delimited text before detecting either labels or references."""
    pairs = {"“": "”", "「": "」", "『": "』", '"': '"'}
    stack, out = [], []
    for char in text:
        if stack and char == stack[-1]:
            stack.pop()
        elif char in pairs:
            stack.append(pairs[char])
            if len(stack) == 1:
                out.append("…")
        elif char in pairs.values():
            raise ValueError("unbalanced quotation")
        elif not stack:
            out.append(char)
    if stack:
        raise ValueError("unbalanced quotation")
    return "".join(out)


def candidates(body: str, lang: str) -> tuple[list[int], list[str]]:
    """Keep explicit numeric parents only. Guards quarantine the whole source subsection."""
    found, flags = [], set()
    note = NOTE[lang].search(body)
    for match in REF[lang].finditer(body):
        found.extend(map(int, re.findall(NUMBER, match[1])))
        if note and note.start() < match.start():
            flags.add("note_or_tail")
        if " to " in match[1] or "至" in match[1]:
            flags.add("range")
        if (EN_OTHER.match(body[match.end():]) if lang == "en"
                else TC_OTHER.search(body[:match.start()])):
            flags.add("qualified")
    return sorted(found), sorted(flags)


def scan(body: str, lang: str) -> dict:
    """Scan one normalised section. Header remarks before the first label stay outside."""
    text = unquoted(body)
    starts = list(MARKER[lang].finditer(text))
    labels = [int(m[1]) for m in starts if m[2]]
    damaged = [int(m[1]) for m in starts if not m[2]]
    row = {"labels": labels}
    if damaged:
        row["damaged"] = damaged
    if damaged or labels != list(range(1, len(labels) + 1)):
        return row
    if not labels:
        if REF[lang].search(text):
            row["unsegmented"] = True
        return row
    for i, m in enumerate(starts):
        end = starts[i + 1].start() if i + 1 < len(starts) else len(text)
        found, flags = candidates(text[m.end():end], lang)
        if found:
            row.setdefault("candidates", {})[m[1]] = found
        if flags:
            row.setdefault("guards", {})[m[1]] = flags
    return row


def fingerprint(hashes: list[str]) -> str:
    return co.digest("\n".join(hashes))


def extract(en: str, tc: str) -> dict:
    result = {"format": 1, "source": co.SOURCE, "edition": "2014", "fingerprints": {},
              "render_hashes": {},
              "sections": [{"section": n} for n in range(1, 922)]}
    for lang, text in zip(LANGS, (en, tc)):
        boundary = co.SCHEDULE[lang].search(text)
        if not boundary:
            raise ValueError(f"{lang}: missing Schedule 1 boundary")
        text = text[:boundary.start()]
        starts = list(co.HEADINGS[lang].finditer(text))
        if [int(m[1]) for m in starts] != list(range(1, 922)):
            raise ValueError(f"{lang}: expected ordered main sections 1–921")
        hashes, full = [], hashlib.sha256()
        for i, m in enumerate(starts):
            end = starts[i + 1].start() if i + 1 < len(starts) else len(text)
            body = co.normalize(text[m.end():end], lang)
            if len(body) < 10:
                raise ValueError(f"{lang}: truncated section {i + 1}")
            hashes.append(co.digest(body))
            # The companion index intentionally ignores punctuation, including damaged labels.
            full.update(body.encode("utf-8") + b"\0")
            result["sections"][i][lang] = scan(body, lang)
        result["fingerprints"][lang] = fingerprint(hashes)
        result["render_hashes"][lang] = full.hexdigest()
    return result


def render(snapshot: dict) -> str:
    """One line per section keeps the full bilingual projection diffable."""
    header = {k: v for k, v in snapshot.items() if k != "sections"}
    rows = ",\n".join("    " + json.dumps(row, ensure_ascii=False) for row in snapshot["sections"])
    return json.dumps(header, indent=2)[:-2] + ',\n  "sections": [\n' + rows + "\n  ]\n}\n"


def check_snapshot(data: dict) -> None:
    if (data["format"], data["source"], data["edition"]) != (1, co.SOURCE, "2014"):
        raise ValueError("unsupported projection")
    if [r["section"] for r in data["sections"]] != list(range(1, 922)):
        raise ValueError("incomplete historical section index")
    # A projection from another rendering must be investigated, even if counts agree.
    archive = json.loads(co.ARCHIVE.read_text(encoding="utf-8"))
    if ((archive["edition"], archive["source"]) != ("2014", co.SOURCE)
            or [r["number"] for r in archive["sections"]] != list(range(1, 922))):
        raise ValueError("incomplete companion index")
    for lang in LANGS:
        if not re.fullmatch(r"[a-f0-9]{64}", data["render_hashes"][lang]):
            raise ValueError(f"{lang}: invalid rendering hash")
        expected = fingerprint([r[lang]["sha256"] for r in archive["sections"]])
        if data["fingerprints"][lang] != expected:
            raise ValueError(f"{lang}: source fingerprints differ from companies_2014.json")


def positive_numbers(items: list) -> bool:
    return isinstance(items, list) and all(type(i) is int and i > 0 for i in items)


def usable(row: dict) -> bool:
    labels = row["labels"]
    if set(row) - {"labels", "damaged", "unsegmented", "candidates", "guards"}:
        raise ValueError("unexpected section fields")
    if not positive_numbers(labels) or not positive_numbers(row.get("damaged", [])):
        raise ValueError("invalid subsection labels")
    candidates_by_source = row.get("candidates", {})
    guards = row.get("guards", {})
    if not isinstance(candidates_by_source, dict) or not isinstance(guards, dict):
        raise ValueError("invalid candidate or guard mapping")
    keys = {str(n) for n in labels}
    for source, numbers in candidates_by_source.items():
        if (source not in keys or not numbers or not positive_numbers(numbers)
                or numbers != sorted(numbers)):
            raise ValueError(f"invalid candidate list at {source}")
    for source, flags in guards.items():
        if (source not in candidates_by_source or not isinstance(flags, list) or not flags
                or not set(flags) <= GUARDS):
            raise ValueError(f"invalid guard at {source}")
    return (not row.get("damaged") and not row.get("unsegmented")
            and labels == list(range(1, len(labels) + 1)))


def compare(section: dict) -> dict:
    """Apply paired exclusions before testing existence and comparing multiplicity."""
    n = section["section"]
    good = [usable(section[lang]) for lang in LANGS]
    result = {"section": n, "withheld": {}, "en": [], "tc": [], "differences": []}
    labels = section["en"]["labels"]
    if not all(good) or labels != section["tc"]["labels"]:
        result["excluded"] = {lang: {k: v for k, v in section[lang].items()
                                     if k in {"labels", "damaged", "unsegmented"}} for lang in LANGS}
        return result
    result["labels"] = labels
    for source in labels:
        key = str(source)
        flags = {lang: section[lang]["guards"][key] for lang in LANGS
                 if key in section[lang].get("guards", {})}
        if flags:
            result["withheld"][key] = flags
            continue
        refs = {lang: section[lang].get("candidates", {}).get(key, []) for lang in LANGS}
        for lang, targets in refs.items():
            result[lang].extend([source, t] for t in targets)
        if refs["en"] != refs["tc"]:
            kind = "multiplicity" if set(refs["en"]) == set(refs["tc"]) else "targets"
            result["differences"].append({"section": n, "source": source, "kind": kind, **refs})
    return result


def audit(data: dict) -> dict:
    check_snapshot(data)
    results = [compare(row) for row in data["sections"]]
    out = {"source": co.SOURCE, "edition": "2014", "sections": len(results),
           "excluded_sections": {str(r["section"]): r["excluded"] for r in results if "excluded" in r},
           "withheld_sources": [{"section": r["section"], "source": int(k), "flags": flags}
                                for r in results for k, flags in r["withheld"].items()],
           "paired_numbered_sections": sum(bool(r.get("labels")) for r in results),
           "paired_unnumbered_sections": sum(r.get("labels") == [] for r in results),
           "paired_labels": sum(len(r.get("labels", [])) for r in results),
           "differences": [d for r in results for d in r["differences"]]}
    links = {}
    for lang in LANGS:
        edges = Counter((r["section"], src, dst) for r in results for src, dst in r[lang])
        links[lang] = set(edges)
        out[lang] = {
            "source_sections": len({n for n, _, _ in edges}),
            "source_subsections": len({(n, src) for n, src, _ in edges}),
            "occurrences": sum(edges.values()), "distinct_links": len(edges),
            "unresolved": [list(edge) for edge in sorted(edges)
                           if edge[2] not in results[edge[0] - 1]["labels"]],
        }
    shared = links["en"] & links["tc"]
    reciprocal = {(n, a, b) for n, a, b in shared if a < b and (n, b, a) in shared}
    out["shared_links"] = len(shared)
    out["shared_reciprocal_pairs"] = len(reciprocal)
    out["shared_reciprocal_sections"] = len({n for n, _, _ in reciprocal})
    out["difference_counts"] = dict(Counter(item["kind"] for item in out["differences"]))
    return out


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    source = parser.add_mutually_exclusive_group()
    source.add_argument("--extract", nargs=2, type=Path, metavar=("EN_TEXT", "TC_TEXT"))
    source.add_argument("--html", type=Path, help="combined WIPO Lex HTML rendering")
    parser.add_argument("--write", type=Path, help="write structural snapshot")
    parser.add_argument("--section", type=int, choices=range(1, 922), metavar="1..921")
    args = parser.parse_args()
    try:
        if args.extract:
            data = extract(*(f.read_text(encoding="utf-8-sig") for f in args.extract))
        elif args.html:
            text = co.chapter_text(args.html.read_text(encoding="utf-8-sig"))
            data = extract(text, text)
        else:
            data = json.loads(SNAPSHOT.read_text(encoding="utf-8"))
        report = audit(data)
        if args.write:
            args.write.write_text(render(data), encoding="utf-8", newline="\n")
        display = compare(data["sections"][args.section - 1]) if args.section else report
        print(json.dumps(display, indent=2, ensure_ascii=False))
        return int(any(report[lang]["unresolved"] for lang in LANGS))
    except (OSError, ValueError, TypeError, KeyError) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    sys.exit(main())
