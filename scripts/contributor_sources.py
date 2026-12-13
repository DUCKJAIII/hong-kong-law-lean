#!/usr/bin/env python3
"""Bind the starter tasks to small excerpts of the pinned bilingual source files."""
from __future__ import annotations

import argparse
import hashlib
import sys
from pathlib import Path
from zipfile import ZipFile, BadZipFile

if __package__:
    from . import hkel, release, norms, scan, current
else:
    import hkel, release, norms, scan, current

ROOT = current.ROOT
DATA = ROOT / "contribute" / "sources.json"
require = release.require
CAP = "59"
NOTICE = "59AH"
ANCHORS = tuple(f"s6BA_{i}" for i in range(1,20)) + ("sch4","notice")
# Exact excerpts from tagged bilingual source bytes. No claim about a later edition.
DIGEST = "f076910039fe8702f1457e37adfdc75054af18a7e7701a50ecc14a000681d8e3"


def text(node):
    """Join neighbouring blocks with spaces, retaining ordinary inline characters."""
    blocks = {"def","num","heading","content","paragraph","subparagraph","leadIn","continued",
              "td","tr","th","note","sourceNote","commencementNote","editorialNote","br","item"}
    def chunks(n):
        yield n.text or ""
        for child in n:
            boundary = hkel.local(child.tag) in blocks
            if boundary:
                yield " "
            yield from chunks(child)
            if boundary:
                yield " "
            yield child.tail or ""
    return " ".join("".join(chunks(node)).split())


def get_nodes(root, cap):
    mains = root.findall("{*}main")
    require(len(mains)==1, "Ambiguous main body")
    if cap == NOTICE:
        return {"notice": mains[0]}
    def one(key):
        found = mains[0].findall(f".//*[@temporalId='{key}']")
        require(len(found)==1 and found[0].get("status")=="operational", f"Check {key}")
        return found[0]
    section = one("s6BA")
    require(scan.printed_path("section",section,"")=="s6BA","Different printed section")
    pieces = section.findall("{*}subsection")
    require(len(pieces)==19,"Unexpected subsection count")
    result = {}
    for i,n in enumerate(pieces,1):
        key = f"s6BA_{i}"
        number = n.find("{*}num")
        expected = ("*" if i==17 else "")+f"({i})"
        require(n.get("temporalId")==key and number is not None and number.get("value")==str(i)
                and text(number)==expected and n.get("status","operational")=="operational",
                f"Check printed subsection {i}")
        result[key] = n
    result["sch4"] = one("sch4")
    return result


def extract(directory):
    audit = norms.frozen(directory)["chapters"]
    out = {"release": release.RELEASE, "credit": hkel.CREDIT, "editions": {}, "passages": {}}
    for cap in (CAP,NOTICE):
        meta = audit[cap]
        out["editions"][cap] = ed = {"version":meta["en"]["version"][:10]}
        for lang,short in zip(hkel.LANGUAGES,("en","zh")):
            r = meta[lang]
            with ZipFile(directory / "raw" / r["archive"]) as z:
                blob = z.read(r["member"])
            require(hashlib.sha256(blob).hexdigest()==r["sha256"],"Different member")
            root = hkel.parse_xml(blob,r["filename"])
            fields = scan.document_fields(root)
            require(fields["docNumber"]==cap and fields["root_language"].lower() in scan.CONTEXT_LANG[lang]
                    and r["version"]==meta["en"]["version"] and r["status"]=="InEffect",
                    f"Unexpected edition {cap}/{lang}")
            ed[short] = {"title":r["title"],"sha256":r["sha256"]}
            for key,node in get_nodes(root,cap).items():
                out["passages"].setdefault(key,{"chapter":cap})[short]=text(node)
    return out


def validate(data):
    require(data["credit"]==hkel.CREDIT and data["release"]==release.RELEASE,"Wrong HKeL attribution or release")
    require(set(data["passages"])==set(ANCHORS),"Missing passage")
    require(set(data["editions"])=={CAP,NOTICE},"Sources changed")
    index = {(r["chapter"],r["language"]):r for r in
             release.checked_rows(release.EDITION.read_text(encoding="utf8"))}
    for cap,edition in data["editions"].items():
        for short,lang in (("en","en"),("zh","zh-Hant")):
            entry=index[cap,lang]
            require(edition[short]=={"title":entry["title"],"sha256":entry["sha256"]} and
                    edition["version"]==entry["version"][:10],"Source fingerprint mismatch")
    for key,row in data["passages"].items():
        require(row["chapter"]==(NOTICE if key=="notice" else CAP) and row["en"] and row["zh"],
                "Missing bilingual text")
    require("1 May 2001" in data["passages"]["notice"]["en"] and
            "2001年5月1日" in data["passages"]["notice"]["zh"],"Recheck day of application")
    require(current.text_hash(release.dumps(data))==DIGEST,"Recheck source text against the edition")


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--from",dest="directory",type=Path)
    mode=parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check",action="store_true")
    mode.add_argument("--write",action="store_true")
    args=parser.parse_args()
    if args.write and not args.directory:
        parser.error("--write requires the pinned release")
    data=extract(args.directory) if args.directory else release.read(DATA)
    validate(data)
    body=release.dumps(data).encode()
    if args.write:
        DATA.write_bytes(body)
    else:
        require(DATA.read_bytes()==body,"Starter source copy differs")
    print(f"{len(ANCHORS)} bilingual passages for Cap. 59, Schedule 4 and Cap. 59AH.")


if __name__ == "__main__":
    try:
        main()
    except (OSError, KeyError, BadZipFile, ValueError) as exc:
        sys.exit(f"Source checks failed. {exc}")
