#!/usr/bin/env python3
"""Local bilingual excerpts for a single review. No model calls, network or credentials."""
from __future__ import annotations

import argparse
from collections import Counter
import csv
import gzip
import hashlib
import io
from pathlib import Path
import sys
import zipfile

if __package__:
    from . import coverage_index as coverage, hkel, norms, provisions, release, role_scan, scan
else:
    import coverage_index as coverage
    import hkel
    import norms
    import provisions
    import release
    import role_scan
    import scan

require = release.require
EN, TC = hkel.LANGUAGES
DEFAULT = coverage.ROOT / ".cache/hkel/all" / release.RELEASE
NOTE = {"sourceNote", "editorialNote", "referenceNote", "commencementNote", "statutoryNote", "footnote", "note"}
FRAME = {"heading", "leadIn", "continued", "proviso", "content", "text", "chapeau"}
HELP = ("Partial quotation for research. Check the complete provision, definitions, exceptions, "
        "dates and other sources before adopting a reading. XML links are unverified.")


def index():
    meta = release.read(coverage.SUMMARY)
    body = gzip.decompress(coverage.SECTIONS.read_bytes())
    require(meta["release"] == release.RELEASE and
            hashlib.sha256(body).hexdigest() == meta["sections_uncompressed_sha256"], "Section evidence changed")
    records = list(csv.DictReader(io.StringIO(body.decode()), delimiter="\t"))
    require(bool(records) and len(records) == meta["totals"]["paired_main"] ==
            len({(r["chapter"], r["section"]) for r in records}), "Missing or repeated paired sections")
    return records


def progress(rows):
    def count(field):
        return sum(int(r[field]) > 0 for r in rows)
    missing = [r for r in rows if r["reader"] == "0"]
    return {
        "paired_main": len(rows), "reader_present": count("reader"), "reader_absent": len(missing),
        "absent_with_pattern": sum(int(r["patterns"]) > 0 for r in missing),
        "absent_without_pattern": sum(int(r["patterns"]) == 0 for r in missing),
        "with_note_caution": count("caution"), "legal_completeness": None
    }


def words(node):
    """Keep the original characters. Normalize only whitespace. Keep notes separate."""
    def chunks(e):
        yield e.text or ""
        for child in e:
            tag = hkel.local(child.tag)
            if tag in FRAME | scan.LEVELS | {"num","def","item","td","br"}:
                yield " "
            if tag not in NOTE:
                yield from chunks(child)
            else:
                yield " "
            if tag in FRAME | scan.LEVELS | {"num","def","item","td","br"}:
                yield " "
            yield child.tail or ""
    return " ".join("".join(chunks(node)).split())


def numbered_context(node, trail=()):
    """Pass through content and proviso only, recording both for later checks."""
    for c in node:
        tag = hkel.local(c.tag)
        if tag in {"proviso", "content"} and any(
                hkel.local(child.tag) in scan.LEVELS | {"proviso"} for child in c):
            yield from numbered_context(c, trail + (c,))
        else:
            yield c, trail


def context(section, path, lang):
    """Require a unique printed branch on each side. Nested Orders need other tools."""
    node = section
    key = scan.printed_path("section", section, "")
    require(key == path.partition("_")[0] == node.get("temporalId") and node.get("status") == "operational",
            "Mismatched main section")
    frames, skipped = [], []
    levels = ["section"]
    for token in path.split("_")[1:]:
        wanted = key + "_" + token
        children = list(numbered_context(node))
        candidates = [(c,trail) for c,trail in children if hkel.local(c.tag) in scan.LEVELS - {"section"}
                      and scan.printed_path(hkel.local(c.tag), c, key) == wanted]
        require(len(candidates) == 1, f"No unique direct printed path {wanted} in {lang}")
        target, wrappers = candidates[0]
        for child, trail in children:
            tag = hkel.local(child.tag)
            if tag in FRAME and (value := words(child)):
                frames.append((key, "/".join([hkel.local(w.tag) for w in trail]+[tag]), value))
            elif tag not in NOTE | FRAME | {"num"} and child is not target:
                skipped.append(scan.printed_path(tag, child, key) or tag)
        key, node = wanted, target
        for ancestor in (*wrappers,node):
            levels.append(hkel.local(ancestor.tag))
            require(ancestor.get("status", "operational") == "operational" and
                    ancestor.get(hkel.XML+"lang", lang).lower() in scan.CONTEXT_LANG[lang],
                    "Held status or language")
    notes = list(dict.fromkeys((hkel.local(n.tag), " ".join("".join(n.itertext()).split()))
                               for n in section.iter() if hkel.local(n.tag) in NOTE))
    require(bool(words(node)), "Selected element contains no text")
    refs = list(dict.fromkeys(x.get("href") or x.get("idref") or words(x)
                              for x in node.iterfind(".//{*}ref")))
    # Do not turn a compound or partly inactive subtree into a rule.
    holds = Counter(n.get("status") for n in node.iter() if n.get("status", "operational") != "operational")
    return {"levels": levels, "key": node.get("temporalId","-"), "frames": frames,
            "target": words(node), "omitted": skipped, "notes": notes, "links": refs, "other_status": holds}


def load_pair(directory, cap, path, inventory):
    require(scan.ADDRESS.fullmatch(path), "Use a printed address such as s107_2")
    head = path.partition("_")[0]
    matches = [r for r in inventory if r["chapter"] == cap and r["section"] == head]
    require(len(matches) == 1, "No eligible matched main section at this address")
    item, = matches
    audit = norms.frozen(directory)
    meta = audit["chapters"][cap]
    docs, parts = {}, {}
    for lang, pos in ((EN,"position_en"),(TC,"position_tc")):
        row = meta[lang]
        with zipfile.ZipFile(directory / "raw" / row["archive"]) as z:
            blob = z.read(row["member"])
        require(hashlib.sha256(blob).hexdigest() == row["sha256"], "Unexpected XML bytes")
        doc = docs[lang] = hkel.parse_xml(blob, row["filename"])
        section, fields = next((n, f) for n,f in provisions.walk(doc, row, 1) if f[1] == item[pos])
        require(fields[3:5] == ("section",head) and fields[6] == "operationalPath", "Position mismatch")
        parts[lang] = context(section, path, lang)
    require(role_scan.active_pair(cap, meta, docs), "Ineligible version")
    require(parts[EN]["levels"] == parts[TC]["levels"], "Different hierarchies")
    return meta, parts, item


def render(cap, path, meta, parts, item, limit):
    rows = [f"Cap. {cap} {path} · {meta[EN]['version'][:10]} · HKeL {release.RELEASE}",
            HELP, f"Whole section · {item['reader']} reader entries · {item['patterns']} paired pattern positions"]
    if item["caution"] == "1":
        rows.append("HOLD · Check section-level commencement, transitions or scope before use.")
    for lang in (EN,TC):
        side = parts[lang]
        rows.append(f"\n{lang} · {meta[lang]['title']} · XML {side['key']}")
        rows.extend(f"{key} {tag} · {text}" for key,tag,text in side["frames"])
        rows.append(f"{path} · {side['target']}")
        if side["omitted"]:
            rows.append("Omitted siblings · " + ", ".join(side["omitted"]))
        if side["other_status"]:
            rows.append("HOLD · mixed status " + str(dict(side["other_status"])))
        if side["links"]:
            rows.append("Target refs · " + ", ".join(side["links"]))
        rows.extend(f"Section {tag} · {text}" for tag,text in side["notes"])
    rows += ["", hkel.CREDIT]
    result = "\n".join(rows) + "\n"
    require(len(result) <= limit,
            f"Complete excerpt needs {len(result):,} characters. Select a narrower path or raise --max-chars.")
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--from", dest="directory", type=Path, default=DEFAULT)
    parser.add_argument("--max-chars", type=int, default=6000)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--progress", action="store_true", help="Count distinct paired sections by evidence")
    mode.add_argument("--section", nargs=2, metavar=("CHAPTER","PRINTED_PATH"))
    opts = parser.parse_args()
    records = index()
    if opts.progress:
        print("Paired main sections only. Other specialist studies overlap. No percentage of legal meaning.")
        print(release.dumps(progress(records)), end="")
        return
    cap, path = opts.section
    print(render(cap, path, *load_pair(opts.directory, cap, path, records), opts.max_chars), end="")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError, KeyError, StopIteration, zipfile.BadZipFile) as e:
        sys.exit(f"Review excerpt unavailable. {e}")
