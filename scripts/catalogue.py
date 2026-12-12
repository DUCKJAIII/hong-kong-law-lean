#!/usr/bin/env python3
"""Compare HKeL chapter metadata and produce a bounded Lean registry. No law text is copied."""

from __future__ import annotations

import argparse
import csv
from collections import Counter
from datetime import datetime
import hashlib
import io
import json
from pathlib import Path
import re
import sys
import tempfile

if __package__:
    from . import current, hkel
else:
    import current
    import hkel

ROOT = Path(__file__).resolve().parents[1]
INPUT = ROOT / "data/catalogue_20261207.json"
FIELDS = ("number", "type", "principal", "version", "current", "pencil_marked", "status",
          "status_code", "filename", "archive")
LABELS = {"1": "In effect", "3": "Partially in operation", "4": "Partially suspended",
          "5": "Suspended", "6": "Not yet in operation", "7": "Cancelled",
          "8": "Ceased to be in force", "9": "Ceased to have effect", "10": "Expired",
          "11": "Had its effect", "12": "Not adopted as laws of the HKSAR", "13": "Omitted",
          "14": "Omitted as expired", "15": "Omitted as spent", "16": "Omitted as withdrawn",
          "17": "Repealed", "18": "Repealed but retained", "19": "Replaced",
          "20": "Rescinded", "21": "Revoked", "22": "Spent", "23": "Proposed",
          "27": "Superseded", "28": "Other", "29": "Rearranged", "30": "Ceased to apply",
          "100": "Withdrawn", "101": "Amendments incorporated"}
SOURCE = hkel.BASE + hkel.json_listing_name("en")
STAMP = "--------------"
ARCHIVES = {next(iter(hkel.archive_names("en", k))): k for k in hkel.GROUPS}


def url(number: str) -> str:
    return "https://www.elegislation.gov.hk/hk/" + ("" if number.startswith("A") else "cap") + number + "!en"


def extract(raw: bytes) -> dict:
    """Retain reproducible metadata. Discard titles and raw-byte hashes from rendered input."""
    meta, chapters = hkel.parse_json_listing(raw, "en")
    if set(meta["archives"]) != set(ARCHIVES) or set(meta.get("file_size", {})) != set(ARCHIVES):
        raise ValueError("Expected four English resources with file sizes")
    original = json.loads(raw.decode("utf-8-sig"))
    stamps = {d["DataResource"]["url"].rsplit("/", 1)[1]: d["DataResource"]["fileDate"]
              for d in original["DataSet"]}
    resources = {ARCHIVES[name]: {"filename": name, "sha256": sha, "bytes": meta["file_size"][name],
                                  "file_date": stamps[name]} for name, sha in meta["archives"].items()}
    values = []
    for number, row in chapters.items():
        if row["url"] != url(number) or row["location"] != f"cap_{number}_en_c":
            raise ValueError(f"Check changed publisher URL or location for {number}")
        row = dict(row, number=number, archive=ARCHIVES[row["archive"]])
        values.append([row[key] for key in FIELDS])
    result = {"format": 1, "source": SOURCE, "credit": hkel.CREDIT, "generated_at": meta["generated_at"],
              "language": "en", "point_of_time": "c", "resources": resources,
              "fields": list(FIELDS), "rows": values}
    validate(result)
    return result


def records(data):
    return [dict(zip(FIELDS, row, strict=True)) for row in data["rows"]]


def validate(data):
    if (data["source"] != SOURCE or data["credit"] != hkel.CREDIT or data["format"] != 1
            or data["fields"] != list(FIELDS) or data["language"] != "en"
            or data["point_of_time"] != "c" or not data["rows"]):
        raise ValueError("Invalid catalogue header or empty catalogue")
    datetime.fromisoformat(data["generated_at"])
    if set(data["resources"]) != set(hkel.GROUPS):
        raise ValueError("Missing archive group")
    for group, resource in data["resources"].items():
        if (ARCHIVES.get(resource["filename"]) != group or not 0 < resource["bytes"] <= hkel.MAX_ZIP
                or not re.fullmatch("[a-f0-9]{64}", resource["sha256"])):
            raise ValueError("Malformed resource")
        datetime.fromisoformat(resource["file_date"])
    seen, files = set(), set()
    for row in records(data):
        number = row["number"]
        if number in seen or not re.fullmatch(r"A?[0-9]+[A-Z]{0,2}", number):
            raise ValueError(f"Duplicate or malformed chapter {number}")
        seen.add(number)
        if ((row["type"] == "I") != number.startswith("A") or row["type"] not in current.KIND
                or row["archive"] not in data["resources"]
                or (row["type"] == "I") != (row["archive"] == "instruments")):
            raise ValueError(f"Check chapter kind for {number}")
        if (row["current"] not in {"true", "false"} or row["pencil_marked"] not in {"true", "false"}
                or row["status"] not in current.CATEGORY or row["status_code"] not in LABELS):
            raise ValueError(f"Check status fields for {number}")
        datetime.fromisoformat(row["version"])
        if (row["filename"] in files or not re.fullmatch(r"cap_A?[0-9]+[A-Z]{0,2}_"
                                                         r"(?:[0-9]{14}|-{14})_en_c\.xml", row["filename"])):
            raise ValueError(f"Duplicate or malformed filename for {number}")
        files.add(row["filename"])
        current.edition(number, row)


def compact(data) -> str:
    return json.dumps(data, ensure_ascii=False, sort_keys=True, separators=(",", ":"))


def saved(data) -> str:
    header = {k: v for k, v in data.items() if k != "rows"}
    content = json.dumps(header, ensure_ascii=False, indent=2, sort_keys=True)
    return content[:-2] + ',\n  "rows": [\n    ' + ",\n    ".join(map(compact, data["rows"])) + "\n  ]\n}\n"


def load(path=INPUT):
    data = json.loads(path.read_text(encoding="utf-8"))
    validate(data)
    return data


def count(rows, predicate):
    return sum(bool(predicate(row)) for row in rows)


def counts(rows):
    return [len(rows), count(rows, lambda r: r["current"] == "true"),
            *(count(rows, lambda r: r["status"] == cat) for cat in
              ("InEffect", "NoLongerInEffect", "NotYetInEffect")),
            *(count(rows, lambda r: (r["status"], r["status_code"]) == pair) for pair in
              (("InEffect", "5"), ("NoLongerInEffect", "29"), ("NoLongerInEffect", "19"))),
            count(rows, lambda r: r["pencil_marked"] == "true")]


def tips(row):
    code = row["status_code"]
    actions = []
    if code == "5":
        actions.append("Check the suspension, its duration and the operating instrument.")
    elif code == "6":
        actions.append("Check commencement notices before applying this text.")
    elif code == "19":
        actions.append("Identify the replacing text, its scope and any savings.")
    elif code == "29":
        actions.append("Trace the rearrangement and the source date. Preserve the old number.")
    elif code != "1":
        actions.append("Verify the status history and any applicable savings at the relevant date.")
    if row["pencil_marked"] == "true":
        actions.append("Read the publisher's pencil marks and verify commencement.")
    if STAMP in row["filename"]:
        actions.append("Use the listing's version field. No timestamp is encoded in this filename.")
    if row["current"] != "true":
        actions.append("Check the edition selection.")
    return actions


def summarize(data):
    rows = records(data)
    identifiers = {r["number"]: r for r in rows}
    def choices(f):
        return [r["number"] for r in rows if f(r)]
    def status(group):
        return dict(sorted(Counter(r["status"] for r in group).items()))
    missing = choices(lambda r: r["principal"] not in identifiers)
    unusual = choices(lambda r: r["type"] == "S" and r["status"] == "InEffect"
                      and r["principal"] in identifiers and identifiers[r["principal"]]["status"] != "InEffect")
    mismatches = {}
    for row in rows:
        issues = sorted(set(hkel.filename_issues(row, row["number"], "en")) - {"filename_without_stamp"})
        if issues:
            mismatches[row["number"]] = issues
    return {
        "source": data["source"], "credit": data["credit"], "generated_at": data["generated_at"],
        "scope": "English catalogue fields only. No archive payloads, judgments or legal error count.",
        "projection_sha256": hashlib.sha256(compact(data).encode("utf-8")).hexdigest(),
        "records": len(rows), "latest": count(rows, lambda r: r["current"] == "true"),
        "kind": dict(sorted(Counter(r["type"] for r in rows).items())),
        "category": status(rows),
        "by_kind": {k: status(r for r in rows if r["type"] == k) for k in current.KIND},
        "status_code": {code: {"label": LABELS[code], "count": n} for code, n in
                        sorted(Counter(r["status_code"] for r in rows).items(), key=lambda v: int(v[0]))},
        "suspended": choices(lambda r: r["status_code"] == "5"),
        "rearranged": choices(lambda r: r["status_code"] == "29"),
        "replaced": choices(lambda r: r["status_code"] == "19"),
        "pencil_marked": choices(lambda r: r["pencil_marked"] == "true"),
        "latest_and_no_longer_in_effect": count(rows, lambda r: r["current"] == "true" and
                                              r["status"] == "NoLongerInEffect"),
        "without_filename_stamp": count(rows, lambda r: STAMP in r["filename"]),
        "non_midnight": choices(lambda r: r["version"][11:19] != "00:00:00"),
        "archive_documents": dict(sorted(Counter(r["archive"] for r in rows).items())),
        "archive_bytes_advertised": sum(item["bytes"] for item in data["resources"].values()),
        "missing_parent_records": missing, "in_effect_subsidiary_other_parent_status": unusual,
        "filename_discrepancies": mismatches, "context_rows": count(rows, tips),
        "legal_defect_count": None,
    }


def table(data) -> str:
    output = io.StringIO(newline="")
    writer = csv.writer(output, delimiter="\t", lineterminator="\n")
    writer.writerow(["chapter", "kind", "parent", "version", "category", "code", "detail",
                     "pencil_marked", "placeholder", "action", "official_link"])
    for row in records(data):
        actions = tips(row)
        if actions:
            writer.writerow([*map(current.tsv_cell, (row[key] for key in
                             ("number", "type", "principal", "version", "status", "status_code"))),
                             LABELS[row["status_code"]], row["pencil_marked"],
                             str(STAMP in row["filename"]).lower(), " ".join(actions), url(row["number"])])
    return output.getvalue()


def lean(data) -> str:
    rows = records(data)
    content = ["import HKLaw.Registry", "",
               "-- Generated by scripts/catalogue.py. HKeL English list, Department of Justice,",
               "-- via DATA.GOV.HK. The Government of the HKSAR and providers retain their rights.",
               "-- The checked counts describe records, not the application of any law.",
               "", "namespace HKLaw.Registry.Snapshot", "", "open HKLaw.Current", "",
               "set_option maxRecDepth 4096", "set_option maxHeartbeats 8000000", "",
               f'def listDate : String := "{data["generated_at"]}"', ""]
    def record(ns):
        return "⟨" + ", ".join(map(str, ns)) + "⟩"
    names = []
    locate = {}
    for i in range(0, len(rows), 32):
        subset = rows[i:i + 32]
        name = f"part{len(names)+1:03}"
        names.append(name)
        entries = []
        for j, row in enumerate(subset):
            locate[row["number"]] = name, j
            entries.append("    " + current.edition(row["number"], row))
        content += [f"def {name} : Part where", "  rows := [", ",\n".join(entries) + "]",
                    f"  counts := {record(counts(subset))}", "  checked := by decide +kernel", ""]
    content += ["def parts : List Part := [" + ", ".join(names) + "]", "",
                "def catalogue : List Edition := parts.flatMap Part.rows", "",
                "theorem catalogue_totals :",
                f"    total (parts.map Part.counts) = {record(counts(rows))} := by decide +kernel", ""]
    # Concrete regression cases from the frozen list. A fresh import must be reviewed independently.
    for cap, route in (("1B", "checkSavings"), ("372B", "checkSuspension"),
                       ("585", "checkCommencement"), ("341B", "traceRearrangement"),
                       ("61I", "traceReplacement")):
        if cap in locate:
            name, j = locate[cap]
            content += [f"theorem cap_{cap}_route :",
                        f"    ({name}.rows[{j}]?).map (fun e => (e.chapter, e.route)) =",
                        f'      some ("{cap}", .{route}) := by decide +kernel', ""]
    content += ["end HKLaw.Registry.Snapshot", ""]
    return "\n".join(content)


def site(data) -> str:
    rows = [[r["number"], r["type"], r["principal"], r["version"], r["status"], r["status_code"],
             r["pencil_marked"] == "true", STAMP in r["filename"]] for r in records(data)]
    model = {"date": data["generated_at"], "source": data["source"], "credit": data["credit"],
             "codes": {c: LABELS[c] for c in sorted({r[5] for r in rows})}, "rows": rows}
    return ("// Generated by scripts/catalogue.py from the saved HKeL English metadata.\n"
            "window.HK_CATALOGUE = " + compact(model).replace("<", "\\u003c") + ";\n")


def outputs(data):
    return {ROOT / "HKLaw/RegistryData.lean": lean(data),
            ROOT / "site/catalogue-data.js": site(data),
            ROOT / "results/catalogue.json": json.dumps(summarize(data), indent=2, ensure_ascii=False) + "\n",
            ROOT / "results/catalogue-review.tsv": table(data)}


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    source = parser.add_mutually_exclusive_group()
    source.add_argument("--from", dest="path", type=Path, help="use an official English JSON list")
    source.add_argument("--fetch", action="store_true", help="download the current English JSON list")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--check", action="store_true", help="check frozen outputs or compare a live list")
    mode.add_argument("--write", action="store_true", help="regenerate outputs using the stored snapshot")
    mode.add_argument("--save", type=Path, help="save a new projection to a new file")
    args = parser.parse_args(argv)
    if args.write and (args.path or args.fetch):
        parser.error("Compare a new list with --check or save it separately using --save")
    if args.fetch:
        with tempfile.TemporaryDirectory() as temp:
            path = Path(temp) / hkel.json_listing_name("en")
            hkel.download(path, hkel.MAX_LIST)
            data = extract(path.read_bytes())
    elif args.path:
        data = extract(args.path.read_bytes())
    else:
        data = load()
    if args.save:
        with args.save.open("x", encoding="utf-8", newline="\n") as stream:
            stream.write(saved(data))
        return 0
    if args.check and (args.path or args.fetch):
        old = load()
        if data != old:
            print(f"The metadata differs from {old['generated_at']}. "
                  "Inspect the new projection before updating the snapshot.", file=sys.stderr)
            return 1
        print(f"All {len(data['rows']):,} projected catalogue entries and archive metadata match.")
        return 0
    if args.check or args.write:
        stale = []
        for path, text in outputs(data).items():
            if not path.exists() or path.read_bytes() != text.encode("utf-8"):
                if args.write:
                    current.save(path, text)
                else:
                    stale.append(str(path.relative_to(ROOT)))
        if stale:
            print("Stale catalogue files", ", ".join(stale), file=sys.stderr)
            return 1
        print(f"{len(data['rows']):,} English catalogue entries. Publisher list {data['generated_at']}.")
    else:
        print(json.dumps(summarize(data), indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (ValueError, OSError, KeyError) as exc:
        print(f"Unable to process the catalogue. {exc}", file=sys.stderr)
        sys.exit(1)
