#!/usr/bin/env python3
"""Inspect both sides of one stored XML key, or emit checkable Lean examples for its paths."""
from __future__ import annotations

import argparse
import csv
import gzip
import hashlib
import json
import re
import sys
from urllib.parse import unquote

if __package__:
    from . import current, provisions, release
else:
    import current
    import provisions
    import release


def documents(chapter):
    if not re.fullmatch(r"A?[0-9]+[A-Z]{0,2}", chapter):
        raise ValueError("Use an identifier such as 622, 594B or A101")
    meta = release.read(release.SOURCES)
    if current.file_hash(release.EDITION) != meta["editions_sha256"]:
        raise ValueError("Changed edition map")
    with release.EDITION.open(encoding="utf-8") as f:
        rows = {i: r for i, r in enumerate(csv.DictReader(f, delimiter="\t"), 1)
                if r["chapter"] == chapter}
    if [r["language"] for r in rows.values()] != list(current.LANG):
        raise ValueError("Identifier absent from the dated edition inventory")
    return rows


def matches(chapter, key=None):
    editions = documents(chapter)
    result = {i: {"edition": r, "paths": []} for i, r in editions.items()}
    if key is None:
        return result
    if not key:
        raise ValueError("Use a nonempty temporalId")
    digest = hashlib.sha256()
    ancestry = {}
    prefixes = tuple(f"{i}\t".encode() for i in editions)
    with gzip.open(provisions.DATA, "rb") as f:
        for raw in f:
            digest.update(raw)
            if not raw.startswith(prefixes):
                continue
            serial, pos, parent, kind, label, mark, scope = raw.decode().rstrip("\n").split("\t")
            serial, pos, parent = int(serial), int(pos), int(parent)
            ancestors = [] if parent == 0 else ancestry[(serial, parent)]
            path = ancestors + [dict(position=pos, parent=parent, kind=kind, label=unquote(label),
                                     status=mark, scope=scope)]
            ancestry[serial, pos] = path
            if path[-1]["label"] == key:
                result[serial]["paths"].append(path)
    if digest.hexdigest() != release.read(provisions.RESULT)["uncompressed_sha256"]:
        raise ValueError("Changed hierarchy, check the projection")
    return result


def lean(rows):
    """Emit only constrained numeric indices, marks, digests and routes into Lean."""
    out = ["import HKLaw.Provisions", "import HKLaw.EditionData", "",
           "open HKLaw.Provisions HKLaw.Current", "",
           "-- The extractor supplies each hierarchy path. The kernel checks the",
           "-- edition digest and the result of replaying the path's status markers."]
    n = 0
    for serial, result in rows.items():
        row = result["edition"]
        block, idx = divmod(serial - 1, 32)
        digest = row["sha256"]
        if not re.fullmatch("[a-f0-9]{64}", digest):
            raise ValueError("Invalid edition hash")
        ref = f"HKLaw.Current.Snapshot.block{block+1:04}.rows[{idx}]?"
        for path in result["paths"]:
            status = [entry["status"] for entry in path]
            scope = path[-1]["scope"]
            if not set(status) <= provisions.STATUS or scope not in provisions.ROUTES:
                raise ValueError("Invalid path marker")
            marks = ", ".join(".absent" if m == "-" else "." + m for m in status)
            n += 1
            out += ["", f"-- Edition {serial}, positions " + " → ".join(str(r["position"]) for r in path),
                    f"example : ({ref}).map (fun doc =>",
                    f"    (doc.digest.sha256, ([{marks}] : List Mark).foldl descend (start doc.edition))) =",
                    f'    some ("{digest}", Scope.{scope}) := by decide +kernel']
    if n == 0:
        raise ValueError("No exact key to replay. Consult the printed hierarchy and the other version.")
    return "\n".join(out) + "\n"


def display(rows, key):
    lines = []
    for serial, record in rows.items():
        row = record["edition"]
        lines += [f"{serial:05d} · {row['language']} · {row['title']}",
                  f"  {row['version']} · {row['status']} · code {row['status_code']}",
                  f"  {row['file']} · XML SHA-256 {row['sha256']}"]
        if key is not None:
            if not record["paths"]:
                lines.append("  No exact XML key. Check printed numbering and the relevant edition.")
            for path in record["paths"]:
                steps = [f"{node['position']} {node['kind']} {node['label']}".rstrip() for node in path]
                lines += ["  " + " → ".join(steps), "  " + path[-1]["scope"]]
    return "\n".join(lines)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("chapter", type=str.upper)
    p.add_argument("key", nargs="?", help="case-sensitive HKLM temporalId, e.g. s619_6_b")
    opt = p.add_mutually_exclusive_group()
    opt.add_argument("--lean", action="store_true")
    opt.add_argument("--json", action="store_true")
    args = p.parse_args()
    if args.lean and not args.key:
        p.error("--lean requires a temporalId")
    try:
        rows = matches(args.chapter, args.key)
        if args.lean:
            sys.stdout.write(lean(rows))
        elif args.json:
            print(json.dumps(rows, indent=2, ensure_ascii=False))
        else:
            print(display(rows, args.key))
    except (OSError, ValueError) as exc:
        p.error(str(exc))


if __name__ == "__main__":
    main()
