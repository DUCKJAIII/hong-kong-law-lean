#!/usr/bin/env python3
"""Build optional compact offline reading copies from the complete, pinned HKeL archives.

All byte windows refer to whitespace-normalised UTF-8 text from the main XML body.
Keep ancestors and numbering context. These are research aids, not verified copies.
"""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
import csv
import gzip
import hashlib
import io
import json
from pathlib import Path
import re
import sys
from zipfile import BadZipFile

if __package__:
    from . import basic_law, coverage_index as coverage, current, hkel, norms, release, role_scan, scan
else:
    import basic_law, coverage_index as coverage, current, hkel, norms, release, role_scan, scan

ROOT = current.ROOT
CATALOGUE = ROOT / "contribute/catalogue.json.gz"
REPORT = ROOT / "results/community-library.json"
LIBRARY = ROOT / ".cache/contribute-library"
EN, TC = hkel.LANGUAGES
require = release.require
MAJOR = {"section","article","schedule","annex","appendix","enactingFormula","preamble","longTitle",
         "part","division","subdivision","chapter","bodyOfInstrument","order"}
BLOCK = MAJOR | scan.LEVELS | {"def","num","heading","content","leadIn","continued","proviso","address",
         "td","tr","th","note","sourceNote","commencementNote","editorialNote","br","item","p","li","table"}
KEY = re.compile(r"[A-Za-z0-9_][A-Za-z0-9_.-]{0,139}")
LANGS = ("en","zh")


def packed(x):
    return json.dumps(x, ensure_ascii=False, separators=(",",":"), sort_keys=True).encode()


def digest(data):
    return hashlib.sha256(data).hexdigest()


def window(body, k):
    start,end = body["keys"][k][:2]
    return body["text"].encode()[start:end].decode().strip()


def body(root, cap, lang):
    """One stored copy of the words per language. No headword or link guessing."""
    main, = root.findall("{*}main")
    buf = bytearray()
    ranges = defaultdict(list)
    numbered = {}
    def gap():
        if buf and buf[-1] != 32:
            buf.append(32)

    def append(txt):
        if not txt:
            return
        if txt[0].isspace():
            gap()
        buf.extend(" ".join(txt.split()).encode())
        if txt[-1].isspace():
            gap()

    def walk(n, hold=False):
        kind = hkel.local(n.tag)
        hold = (hold or n.get("status","operational") != "operational"
                or kind in hkel.EXCLUDED_FROM_MAIN | {"sourceNote", "amendingFormula", "editorialNote"})
        if kind in BLOCK:
            gap()
        start = len(buf)
        ident = n.get("temporalId","")
        key = ""
        if kind in MAJOR | scan.LEVELS and KEY.fullmatch(ident):
            key = ident
        elif kind in MAJOR and not ident:
            key = "tag-" + kind
        article = 0
        if cap=="A101" and kind=="td" and len(n) and hkel.local(n[0].tag)=="p":
            pattern = r"Article (\d+)" if lang==EN else r"第([零一二三四五六七八九十百]+)條"
            token = re.fullmatch(pattern,scan.inner(n[0]))
            if token:
                article = int(token[1]) if lang==EN else basic_law.decode_number(token[1])
                require(1<=article<=160 and article not in numbered, "Ambiguous Basic Law article")
                key, kind = f"BL{article}","basicLaw"
                numbered[article] = basic_law.digest(" ".join("".join(x.itertext()) for x in list(n)[1:]))
        append(n.text)
        for child in n:
            walk(child, hold)
            append(child.tail)
        if key:
            ranges[key].append([start,len(buf),kind,int(hold)])
        if kind in BLOCK:
            gap()

    walk(main)
    require("doc" not in ranges,"Conflicting document identifier")
    keys = {"doc":[0,len(buf),"main",0]}
    for k,values in ranges.items():
        # A nested paragraph sometimes reuses its parent's section ID (e.g. 228 s37).
        # Only one section with this ID can take the section route.
        section = sum(v[2]=="section" for v in values)==1
        for idx,v in enumerate(values,1):
            name = k if len(values)==1 or (section and v[2]=="section") else f"{k}~{idx}"
            require(name not in keys,"Node label collision")
            keys[name] = v
    if cap=="A101":
        require(set(numbered)==set(range(1,161)),"Missing Basic Law article")
    return {"text":buf.decode(),"keys":keys},numbered


def screens():
    meta = release.read(coverage.SUMMARY)
    source = gzip.decompress(coverage.SECTIONS.read_bytes())
    require(meta["release"]==release.RELEASE and digest(source)==meta["sections_uncompressed_sha256"],
            "Section index mismatch")
    screen = defaultdict(dict)
    for r in csv.DictReader(io.StringIO(source.decode()),delimiter="\t"):
        mark = ("C" if int(r["caution"]) else "R" if int(r["reader"]) else
                "P" if int(r["patterns"]) else "N")
        screen[r["chapter"]][r["section"]] = mark
    require(sum(map(len,screen.values()))==meta["totals"]["paired_main"],"Section counts changed")
    return screen


def heading(meta):
    return {"en":meta[EN]["title"],"zh":meta[TC]["title"],"type":meta[EN]["type"],
            "version":meta[EN]["version"][:10],"status":meta[EN]["status"],
            "code":meta[EN]["status_code"],"marked":meta[EN]["pencil_marked"]!="false",
            "enOnly":any(x in meta[TC]["title"] for x in ("只有英文文本","只有英文本")),
            "sha":[meta[k]["sha256"] for k in (EN,TC)]}


def main_keys(record, screen):
    left, right = (record[l]["keys"] for l in LANGS)
    merged = {}
    for k in dict.fromkeys([*left,*right]):
        tags = [s[k][2] for s in (left,right) if k in s]
        if k!="doc" and not any(t in MAJOR | {"basicLaw"} for t in tags):
            continue
        if k in screen:
            require(tags==["section","section"] and not (left[k][3] or right[k][3]),
                    f"Check screened key {record['chapter']}/{k}")
            merged[k] = screen[k]
        elif len(tags)==1:
            merged[k] = "E" if k in left else "T"
        elif tags[0]!=tags[1] or "~" in k or left[k][3] or right[k][3]:
            merged[k] = "H"
        elif tags[0]=="basicLaw":
            merged[k] = "B"
        else:
            merged[k] = "A"
    require(screen.keys() <= merged.keys(), "Lost paired section")
    return merged


def generate(directory, write, library=LIBRARY):
    audit=norms.frozen(directory)
    by_cap=screens()
    catalog={}
    constitutional = release.read(ROOT/"data/basic_law.json")["articles"]
    different = {}
    if write:
        library.mkdir(parents=True,exist_ok=True)
    for seq,(cap,meta,roots) in enumerate(role_scan.pairs(directory,audit),1):
        item = heading(meta)
        record = {"chapter":cap, "release":release.RELEASE, "sha":item["sha"], "credit":hkel.CREDIT}
        for lang,short in zip((EN,TC),LANGS):
            record[short], printed = body(roots[lang], cap, lang)
            if cap=="A101":
                which = "tc" if short=="zh" else "en"
                different[short] = sorted(i for i,s in printed.items()
                                          if constitutional[i-1][which]["sha256"]!=s)
        item["anchors"]=main_keys(record,by_cap.get(cap,{}))
        raw = packed(record)
        item["digest"]=digest(raw)
        item["bytes"]=len(raw)
        if write:
            path = library/f"{cap}.json.gz"
            temp = path.with_suffix(".tmp")
            temp.write_bytes(gzip.compress(raw,compresslevel=5,mtime=0))
            temp.replace(path)
        catalog[cap]=item
        if seq%500==0:
            print(f"Indexed {seq:,} chapter pairs",flush=True)
    return {"release":release.RELEASE,"credit":hkel.CREDIT,"chapters":catalog,
            "article_fingerprints_to_compare":different}


def validate(data, library=None):
    meta=release.read(release.SOURCES)
    require(data["release"]==meta["release"]==release.RELEASE and data["credit"]==hkel.CREDIT
            and current.file_hash(release.EDITION)==meta["editions_sha256"],"Edition evidence mismatch")
    editions = {a["chapter"]:{EN:a,TC:b} for _,a,b in coverage.editions()}
    chapters = data["chapters"]
    require(editions.keys()==chapters.keys(),"Not all chapter identifiers represented")
    screen=screens()
    count=Counter()
    for cap,item in chapters.items():
        require(heading(editions[cap])=={k:item[k] for k in heading(editions[cap])},
                f"Unexpected metadata {cap}")
        require(re.fullmatch(r"[0-9a-f]{64}",item["digest"]) and 0<item["bytes"]<64*1024*1024,
                "Bad source hash or length")
        marks=item["anchors"]
        require(marks.get("doc")=="A" and set(marks.values())<=set("RPNCBETHA"),"Invalid anchor class")
        require({k:v for k,v in marks.items() if v in "RPNC"}==screen.get(cap,{}),"Changed section routing")
        count.update(marks.values())
        if library:
            raw=gzip.decompress((library/f"{cap}.json.gz").read_bytes())
            require(len(raw)==item["bytes"] and digest(raw)==item["digest"], f"Stale record {cap}")
            rec=json.loads(raw)
            require(rec["credit"]==hkel.CREDIT and
                    (rec["chapter"],rec["release"],rec["sha"])==(cap,release.RELEASE,item["sha"]) and
                    main_keys(rec,screen.get(cap,{}))==marks,"Library/catalogue mismatch")
    require({k for k,v in chapters["A101"]["anchors"].items() if v=="B"}=={f"BL{i}"for i in range(1,161)}
            and count["B"]==160,"Article selector mismatch")
    return {"credit":hkel.CREDIT,"release":release.RELEASE,"catalogue_sha256":digest(packed(data)),
            "chapters":len(chapters),"by_anchor":dict(count),
            "paired_main":sum(count[k]for k in "RPNC"),
            "article_fingerprints_to_compare":data["article_fingerprints_to_compare"],
            "reader_absent":release.read(coverage.SUMMARY)["totals"]["paired_without_reader"],
            "en_only_titles":sum(x["enOnly"]for x in chapters.values()),
            "meaning_complete":None,
            "scope":"Browsing coordinates overlap and do not count independent legal rules. No status is inferred."}


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    mode=ap.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check",action="store_true")
    mode.add_argument("--write",action="store_true")
    ap.add_argument("--from",type=Path,dest="directory")
    ap.add_argument("--library",type=Path,help="Also check an assembled source folder")
    a=ap.parse_args()
    if a.write and (not a.directory or a.library):
        ap.error("--write requires --from, without --library")
    data=generate(a.directory,a.write) if a.directory else json.loads(gzip.decompress(CATALOGUE.read_bytes()))
    report=validate(data,LIBRARY if a.write else a.library)
    if a.write:
        CATALOGUE.write_bytes(gzip.compress(packed(data),compresslevel=9,mtime=0))
        current.write_json(REPORT,report)
    else:
        require(gzip.decompress(CATALOGUE.read_bytes())==packed(data) and report==release.read(REPORT),
                "Contributor coverage changed")
    print(f"{report['chapters']:,} identifiers, {report['paired_main']:,} paired main sections, 160 Basic Law articles.")


if __name__=="__main__":
    try:
        main()
    except (OSError,ValueError,KeyError,BadZipFile) as exc:
        sys.exit(f"Community library check failed. {exc}")
