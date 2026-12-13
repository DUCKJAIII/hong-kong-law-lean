#!/usr/bin/env python3
"""Rebuild the offline participation board and reproducible contribution kits."""
from __future__ import annotations

import argparse
import base64
import json
from pathlib import Path
import sys
import zipfile

if __package__:
    from . import release, volunteer_library as library, contributor_sources, privacy_checks
else:
    import release, volunteer_library as library, contributor_sources, privacy_checks

ROOT = library.ROOT
sys.path.insert(0,str(ROOT))
from contribute import engine, work

DIR = ROOT / "contribute"
WEB = DIR / "web"
HTML = ROOT / "site/contribute.html"
LEAN = ROOT / "HKLaw/ContributionExamples.lean"
REPORT = ROOT / "results/community.json"
CACHE = ROOT / ".cache"
SAMPLES = ("1","59","59AH","103","139B","228","1014A","A101")
require = release.require


def verified():
    data = work.catalogue()
    evidence = release.read(DIR/"sources.json")
    contributor_sources.validate(evidence)
    summary = release.read(library.REPORT)
    require(summary["catalogue_sha256"]==work.CATALOGUE_HASH and summary["release"]==data["release"],
            "Catalogue release changed")
    cards = release.read(DIR/"desk.json")
    require(len(cards)==len(work.tasks()) and all(t["id"]!="open" and engine.IDENT.fullmatch(t["id"]) and
            t["anchor"] in evidence["passages"] and t["chapter"]==evidence["passages"][t["anchor"]]["chapter"]
            and set(t["refs"])<=evidence["passages"].keys() and type(t["worked"]) is bool
            and all(t[k].strip() for k in ("title","tc","focus","focusTC","pin")) for t in cards),
            "Check starter card identities or sources")
    sample={}
    require({p.name[:-8] for p in work.SAMPLE.glob("*.json.gz")}==set(SAMPLES),"Starter copies changed")
    for c in SAMPLES:
        sample[c]=work.checked_record(data,c,(work.SAMPLE/f"{c}.json.gz").read_bytes())
    for k,p in evidence["passages"].items():
        if k=="notice":
            continue  # The separate notice extractor preserves a different title spacing.
        for l in work.LANGS:
            require(work.text(sample[p["chapter"]],k,l)==p[l],f"Source extract mismatch {k}")
    entries = [(p.stem,engine.load_file(p)) for p in sorted((DIR/"entries").glob("*.json"))]
    require({t["id"] for t in cards if t["worked"]}=={name for name,r in entries if r["task"]!="open"},
            "Example and starter IDs disagree")
    checks={}
    for name,r in entries:
        receipt = work.check(data,r,True)
        require(r["type"]=="rule" and receipt["quotes_matched"]==["en","zh"] and
                r["task"] in (name,"open"),"Check worked reading")
        checks[name]={k:receipt[k] for k in ("chapter","anchor","file_sha256","tests")}
    generated = engine.render(entries).encode()
    summary = {
        "release":data["release"],"credit":data["credit"],"catalogue_sha256":work.CATALOGUE_HASH,
        "identifiers":len(data["chapters"]), "paired_main":summary["paired_main"],
        "without_general_reader":summary["reader_absent"],"compact_sources":list(SAMPLES),
        "open_starters":sum(not t["worked"] for t in cards),
        "worked_readings":len(entries),"scenarios":sum(len(r["tests"]) for _,r in entries),
        "lean_source_sha256":work.digest(generated),"examples":checks,
        "meaning_complete":None,"legal_review":"pending",
        "scope":"Proposals and examples are separate from the general reader. Re-run Lean for proof results."
    }
    info={"hash":work.CATALOGUE_HASH,"desk":cards,"passages":evidence["passages"],
          "example":dict(entries)["statement"],"gaps":summary["without_general_reader"],
          "paired":summary["paired_main"],"labels":release.read(WEB/"labels.json")}
    return data,info,summary,generated


def template(info):
    raw = (WEB/"board.html").read_text(encoding="utf8")
    js = "\n".join((WEB/s).read_text(encoding="utf8") for s in ("board.js","response.js","ui.js"))
    require("</script" not in js.lower(),"Unsafe embedded script")
    data = json.dumps(info,ensure_ascii=False,separators=(",",":"),sort_keys=True).replace("<","\\u003c")
    html = raw.replace("@@STYLE@@",(WEB/"board.css").read_text(encoding="utf8"))
    html = html.replace("@@SCRIPT@@",js).replace("@@DATA@@",data)
    html = html.replace("@@CATALOGUE@@",base64.b64encode(library.CATALOGUE.read_bytes()).decode())
    return html.encode().split(b"@@BOOKS@@")


def pages(data,info,full):
    head,tail=template(info)
    yield head
    for c in (sorted(data["chapters"]) if full else SAMPLES):
        path=(library.LIBRARY if full else work.SAMPLE)/f"{c}.json.gz"
        blob=path.read_bytes()
        if full:
            work.checked_record(data,c,blob)
        yield work.book_tag(c)+base64.b64encode(blob)+b"</script>\n"
    yield tail


def update(write,path,raw):
    if write:
        path.write_bytes(raw)
    else:
        require(path.read_bytes()==raw,"Refresh "+str(path.relative_to(ROOT))+" via scripts/community.py --write")


def bundle(shared,html,output):
    # A fixed, public allowlist. No user drafts, history, toolchain, local paths or credentials.
    files={}
    for file in shared:
        src=ROOT/file
        require(not src.is_symlink() and src.resolve().is_relative_to(ROOT),"Unexpected source file")
        files[file]=src.read_bytes()
        privacy_checks.scan(files[file], file)
    files["START.html"]=html.read_bytes()
    privacy_checks.scan(files["START.html"],"START.html")
    require(b"github.com/" not in files["START.html"].lower(),"Unexpected account link in offline board")
    prefix="HKLaw/"
    temp=output.with_suffix(".tmp")
    with zipfile.ZipFile(temp,"w",compression=zipfile.ZIP_DEFLATED) as z:
        for name,blob in sorted(files.items()):
            a=zipfile.ZipInfo(prefix+name,date_time=(2026,12,7,0,0,0))
            a.create_system=3
            a.external_attr=0o100644 << 16
            z.writestr(a,blob,compress_type=zipfile.ZIP_DEFLATED,compresslevel=5)
    with zipfile.ZipFile(temp) as z:
        require(len(z.namelist())==len(files) and all(z.read(prefix+k)==v for k,v in files.items()),
                "Bad kit contents")
    temp.replace(output)
    print(f"{output.name} · {output.stat().st_size:,} bytes · {work.digest(output.read_bytes())}")


def kit_files():
    shared=["JOIN.md","join.txt","STYLE.md","lean-toolchain","HKLaw/Basic.lean","HKLaw/Charter.lean",
            "HKLaw/Community.lean","HKLaw/ContributionExamples.lean","HKLaw/Training.lean",
            "contribute/AGENTS.md","contribute/work.py","contribute/engine.py","contribute/desk.json",
            "contribute/sources.json","contribute/catalogue.json.gz","results/community.json",
            "skills/hk-law-contribute/SKILL.md","skills/hk-law-contribute/agents/openai.yaml"]
    shared.extend("contribute/entries/"+p.name for p in sorted((DIR/"entries").glob("*.json")))
    return shared


def build_kits(data,info,full):
    shared = kit_files()
    CACHE.mkdir(exist_ok=True)
    bundle(shared,HTML,CACHE/"HKLaw-Quickstart.zip")
    if not full:
        return
    path=CACHE/"HKLaw-Join.html"
    tmp=path.with_suffix(".tmp")
    with tmp.open("wb") as f:
        for block in pages(data,info,True):
            f.write(block)
    tmp.replace(path)
    print(f"{path.name} · {path.stat().st_size:,} bytes · {work.digest(path.read_bytes())}")
    bundle(shared,path,CACHE/"HKLaw-Contribute.zip")


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    option=parser.add_mutually_exclusive_group(required=True)
    option.add_argument("--write",action="store_true")
    option.add_argument("--check",action="store_true")
    option.add_argument("--kit",choices=("compact","full"))
    args=parser.parse_args()
    data,info,summary,lean=verified()
    update(args.write,LEAN,lean)
    update(args.write,REPORT,release.dumps(summary).encode())
    update(args.write,HTML,b"".join(pages(data,info,False)))
    if args.kit:
        build_kits(data,info,args.kit=="full")
    print(f"{summary['identifiers']:,} identifiers · {summary['open_starters']} open starters · "
          f"{summary['worked_readings']} worked readings · {summary['scenarios']} scenarios")


if __name__=="__main__":
    try:
        main()
    except (OSError,ValueError,KeyError,EOFError,zipfile.BadZipFile) as exc:
        sys.exit(f"Board check failed. {exc}")
