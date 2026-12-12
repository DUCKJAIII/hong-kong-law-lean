#!/usr/bin/env python3
"""Generate the Lean data module and the offline explorer from the same bounded inputs."""
from __future__ import annotations

import argparse
import csv
import json
import re
import sys
from datetime import date
from pathlib import Path

if __package__:
    from . import companies, definitions, continuity, subsections
    from .basic_law import ROOT, SNAPSHOT, references
else:
    import companies, definitions, continuity, subsections
    from basic_law import ROOT, SNAPSHOT, references

ROLES = {"ground", "consequence", "scope", "procedure", "exceptionRule", "constraint",
         "authority", "definition", "mixed", "review"}
INSTRUMENT = "https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclawtext_doc{}.pdf"


def read_table(name, header):
    with (ROOT / "data" / name).open(encoding="utf-8", newline="") as f:
        reader = csv.DictReader(f, delimiter="\t")
        if reader.fieldnames != header.split():
            raise ValueError(f"wrong fields in {name}")
        result = list(reader)
    if any(None in r or not all(r.values()) for r in result):
        raise ValueError(f"missing or extra column in {name}")
    return result


def compact(d: str) -> int:
    return int(date.fromisoformat(d).strftime("%Y%m%d"))


def load_inputs():
    snapshot = json.loads(SNAPSHOT.read_text(encoding="utf-8"))
    articles = read_table("topics.tsv", "article en tc")
    if [int(a["article"]) for a in articles] != list(range(1, 161)):
        raise ValueError("topics must match all 160 headings in order")
    for a, raw in zip(articles, snapshot["articles"]):
        a["article"] = int(a["article"])
        a["chapter"] = raw["chapter"]

    refs = references(snapshot)
    readings = read_table("readings.tsv", "article target role en tc")
    for r in readings:
        r["article"] = int(r["article"])
        key = r["article"], r["target"]
        if key not in refs or r["role"] not in ROLES:
            raise ValueError(f"unrecognised or duplicate reading {r}")
        r["mentions"] = list(refs.pop(key))
    if refs:
        raise ValueError(f"new citations need editorial review: {list(refs)}")

    timeline = json.loads((ROOT / "data/timeline.json").read_text(encoding="utf-8"))
    if timeline["until"] != snapshot["observed"]:
        raise ValueError("the snapshot and timeline have different cutoffs")
    dates = {"annex3": 19970701}
    prior = 0
    for d, source, en, tc in timeline["events"]:
        if not (prior <= compact(d) <= compact(timeline["until"])) or not en or not tc:
            raise ValueError("invalid or unsorted event")
        prior = compact(d)
        if source.isdecimal():
            if source in dates:
                raise ValueError(f"repeated instrument {source}")
            timeline["sources"][source] = INSTRUMENT.format(source)
            dates[source] = prior
        if source not in timeline["sources"]:
            raise ValueError(f"undocumented timeline source: {source}")
    if not all(link.startswith("https://") for link in timeline["sources"].values()):
        raise ValueError("use secure source URLs")

    listing = []
    seen = set()
    removed = timeline.pop("removedBy")
    for name, source, en, tc in timeline.pop("annexIII"):
        if not re.fullmatch(r"[a-z][a-zA-Z]*", name) or name in seen:
            raise ValueError(f"duplicate or invalid Annex III label {name!r}")
        seen.add(name)
        start, stop = dates[source], dates[removed[name]] if name in removed else None
        if stop is not None and stop < start:
            raise ValueError(f"reversed listing interval for {name}")
        listing.append({"name": name, "source": source, "en": en, "tc": tc, "start": start, "stop": stop})
    if removed.keys() - seen:
        raise ValueError("deletion without an Annex III entry")
    timeline["entries"] = listing
    terms = definitions.load()
    analysis = definitions.analyze(terms)
    return {"continuity": list(continuity.cases().values()), "companies": historic_projection(),
            "subsections": local_groups(),
            "definitions": {"terms": terms["terms"], "sources": terms["sources"],
                            "date": terms["as_of"], "review": analysis["review"],
                            "withoutScope": analysis["without_scope"]["cyclic_components"]},
            "articles": articles, "citations": readings, "timeline": timeline,
            "chapterURL": snapshot["chapterURL"]}


def local_groups():
    raw = json.loads(subsections.SNAPSHOT.read_text(encoding="utf-8"))
    report = subsections.audit(raw)
    groups = []
    layout = []
    for row in raw["sections"]:
        compared = subsections.compare(row)
        if "excluded" in compared:
            layout.append(None)
            continue
        last = len(compared["labels"])
        layout.append(last)
        by_source = {}
        for language in ("en", "tc"):
            for number, target in compared[language]:
                by_source.setdefault(number, {"en": [], "tc": []})[language].append(target)
        for number, pair in sorted(by_source.items()):
            groups.append([row["section"], last, number, pair["en"], pair["tc"]])
    if any(report[lang]["unresolved"] for lang in ("en", "tc")):
        raise ValueError("out-of-range labels require review before building the checked projection")
    return {"report": report, "groups": groups, "layout": layout}


def subsection_lean(data):
    groups = data["groups"]
    width = 32
    chunks, names = [], []
    for index in range(0, len(groups), width):
        part = groups[index:index+width]
        name = f"group{index // width + 1:02d}"
        names.append(name)
        rows = ",\n    ".join(f"⟨{n}, {last}, {k}, {en}, {tc}⟩" for n, last, k, en, tc in part)
        en, tc = (sum(len(g[i]) for g in part) for i in (3, 4))
        chunks.append(f"""def {name} : Block where
  rows :=
   [{rows}]
  count := {len(part)}
  enTotal := {en}
  tcTotal := {tc}
  checked := by decide +kernel
  sizes := by decide +kernel""")
    declarations = "\n\n".join(chunks)
    blocks = ",\n   ".join(", ".join(names[i:i+6]) for i in range(0, len(names), 6))
    return f"""-- Generated by scripts/generate.py from the paired 2014 subsection projection.
-- Fields: section, highest consecutive label, source, English targets, Chinese targets.
import HKLaw.Subsections

namespace HKLaw.Subsections.Archive

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

{declarations}

def blocks : List Block :=
  [{blocks}]

end HKLaw.Subsections.Archive
"""


def historic_projection():
    source = json.loads(companies.ARCHIVE.read_text(encoding="utf-8"))
    report = companies.audit(source)
    if report["review"]:
        raise ValueError(f"review the bilingual predecessor matches first: {report['review']}")
    rows = [{"number": r["number"], "en": r["en"]["predecessor"], "tc": r["tc"]["predecessor"]}
            for r in source["sections"] if r["en"]["predecessor"] or r["tc"]["predecessor"]]
    return {"report": report, "rows": rows}


def companies_lean(projection):
    report, rows = projection["report"], projection["rows"]
    targets = sorted(set(report["en"]["targets"]) | set(report["tc"]["targets"]),
                     key=lambda s: (int(re.match(r"\d+", s)[0]), s))
    constructors = "\n".join("  | s" + t for t in targets)

    def groups(pairs):
        return ",\n   ".join(f"({n}, [" + ", ".join(".s" + old for old in numbers) + "])"
                            for n, numbers in pairs)

    def language_block(lang):
        items = groups((row["number"], row[lang]) for row in rows if row[lang])
        pre = groups(report[lang]["pre_amended"].items())
        marked = report[lang]["not_yet_in_operation"]
        return f"""def {lang} : List (Nat × List Old) :=
  [{items}]

def {lang}Fixed : List (Nat × List Old) :=
  [{pre}]

def {lang}Whole : List Nat := {marked['whole']}

def {lang}Partial : List Nat := {marked['partial']}"""

    return f"""-- Generated by scripts/generate.py from the 2014 WIPO Lex rendering.
-- s153A is a predecessor section label. No legal status is encoded.
import Std

namespace HKLaw.Companies

inductive Old where
{constructors}
  deriving Repr, BEq, DecidableEq

{language_block('en')}

{language_block('tc')}

end HKLaw.Companies
"""


def lean_source(data):
    groups = []
    for c in range(1, 10):
        numbers = [a["article"] for a in data["articles"] if a["chapter"] == c]
        groups.append(f"({c}, {numbers})")
    edges = []
    for ref in data["citations"]:
        target = "." + ref["target"].replace(":", " ")
        a, b = ref["mentions"]
        edges.append(f"⟨{ref['article']}, {target}, {a}, {b}, .{ref['role']}⟩")
    timeline = data["timeline"]
    constructors = "\n".join(f"  | {e['name']}" for e in timeline["entries"])
    intervals = []
    for e in timeline["entries"]:
        stop = f"some {e['stop']}" if e["stop"] is not None else "none"
        intervals.append(f"⟨.{e['name']}, {e['start']}, {stop}⟩")
    sep = ",\n   "
    return f"""-- Generated by scripts/generate.py. Edit the reviewed inputs in data/ instead.
import HKLaw.Basic

namespace HKLaw.Data

def observedThrough : Nat := {compact(timeline['until'])}

def chapterArticles : List (Nat × List Nat) :=
  [{sep.join(groups)}]

def citations : List Citation :=
  [{sep.join(edges)}]

inductive Entry where
{constructors}
  deriving Repr, DecidableEq, BEq

structure Listing where
  entry : Entry
  added : Nat
  removed : Option Nat
  deriving Repr, DecidableEq

/-- List decisions only. Dates use YYYYMMDD with exclusive removal endpoints. -/
def listing : List Listing :=
  [{sep.join(intervals)}]

end HKLaw.Data
"""


def site_data(data):
    payload = json.dumps(data, ensure_ascii=False, separators=(",", ":")).replace("<", "\\u003c")
    return "// Generated by scripts/generate.py. Research metadata only.\nwindow.HKLAW = " + payload + ";\n"


def update(path: Path, output: str, check: bool) -> bool:
    if path.is_file() and path.read_bytes() == output.encode("utf-8"):
        return True
    if check:
        cmd = "scripts/report.py --write" if path.parent.name == "results" else "scripts/generate.py"
        print(f"{path.relative_to(ROOT)} is stale. Run python3 {cmd}", file=sys.stderr)
        return False
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(output, encoding="utf-8", newline="\n")
    print("Wrote", path.relative_to(ROOT))
    return True


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--check", action="store_true", help="fail if generated files differ")
    args = p.parse_args()
    data = load_inputs()
    results = [update(ROOT / "HKLaw/Data.lean", lean_source(data), args.check),
               update(ROOT / "HKLaw/CompaniesData.lean", companies_lean(data["companies"]), args.check),
               update(ROOT / "HKLaw/SubsectionData.lean", subsection_lean(data["subsections"]), args.check),
               update(ROOT / "site/data.js", site_data(data), args.check)]
    print(f"{len(data['articles'])} article pairs, {len(data['citations'])} reference pairs, "
          f"{len(data['timeline']['events'])} dated events.")
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main())
