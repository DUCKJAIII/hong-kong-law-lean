#!/usr/bin/env python3
"""Test a locally built kit in an empty directory. Never run this on a third-party ZIP."""
from __future__ import annotations
import argparse
import base64
import json
from pathlib import Path
import os
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile

if __package__:
    from . import community
else:
    import community
from contribute import work

ROOT=community.ROOT
require=community.require


def smoke(full,lean):
    path=community.CACHE/("HKLaw-Contribute.zip" if full else "HKLaw-Quickstart.zip")
    data=work.catalogue()
    expected=set(data["chapters"] if full else community.SAMPLES)
    allowed = {"HKLaw/" + name for name in community.kit_files()} | {"HKLaw/START.html"}
    board = (community.CACHE / "HKLaw-Join.html") if full else community.HTML
    community.privacy_checks.archive(path, allowed, board)
    with tempfile.TemporaryDirectory(prefix="HK Law 測試 ") as tmp:
        root=Path(tmp)/"HKLaw"
        with zipfile.ZipFile(path) as z:
            for file in z.namelist():
                name=Path(file)
                require(name.parts[0]=="HKLaw" and ".." not in name.parts and
                        ".cache" not in name.parts and "work" not in name.parts and "outbox" not in name.parts,
                        "Unexpected archive member")
                src=ROOT/name.relative_to("HKLaw")
                if name.name!="START.html":
                    require(z.read(file)==src.read_bytes(),f"Changed kit member {name}")
            z.extractall(tmp)
        for guide in root.rglob("*.md"):
            for link in re.findall(r"\]\(([^)]+)\)", guide.read_text(encoding="utf-8")):
                if link.startswith(("https://", "#")):
                    continue
                target = (guide.parent / link.split("#", 1)[0]).resolve()
                require(target.is_relative_to(root.resolve()) and target.exists(),
                        f"Unusable local link in {guide.name}")
        html=(root/"START.html").read_bytes()
        seen=set()
        pattern=rb'<script type="application/octet-stream" id="book-([A-Za-z0-9]+)">([^<]+)</script>'
        for match in re.finditer(pattern,html):
            c=match[1].decode()
            require(c not in seen and c in expected,"Duplicate or unexpected text block")
            work.checked_record(data,c,base64.b64decode(match[2],validate=True))
            seen.add(c)
        require(seen==expected,"Incomplete reading copies")
        print(f"{path.name} · {len(seen):,} independently decoded and matched source records",flush=True)
        env=os.environ.copy()
        for key in ("LEAN_PATH","LEAN_SRC_PATH","PYTHONPATH","HKLAW_ALIGNMENT_DIR"):
            env.pop(key,None)
        if (ROOT/".cache/lean/bin/lean").is_file():
            env["PATH"]=os.pathsep.join((str(ROOT/".cache/lean/bin"),env.get("PATH","")))
        def run(*args,fail=False):
            res=subprocess.run([sys.executable,"contribute/work.py",*map(str,args)],cwd=root,
                               stdin=subprocess.DEVNULL,capture_output=True,encoding="utf-8",env=env,timeout=180)
            require(bool(res.returncode)==fail, f"{args} · {res.stderr[:600]}")
            return res.stderr if fail else res.stdout
        require("BL75" in run("show","A101","BL75"), "Basic Law selector failed")
        require("教堂周年會議" in run("show","1014A","s3"),"Missing bilingual evidence")
        require("at least ten clear days" in run("show","1014A","app0_s3"),"Main and appendix collided")
        require("1 May 2001" in run("show","--task","register"),"No appointment evidence")
        require("Draft" in run("start","--any"),"No local suggestion")
        require((root/"STYLE.md").is_file(), "Missing guidance for contributors")
        require("Draft" in run("start","--task","replace"),"Guided draft unavailable")
        draft = root/"contribute/work/replace.json"
        draft.write_text("Keep this contributor's draft.", encoding="utf-8")
        second = run("start","--task","replace")
        require("Existing draft kept" in second and "replace-2.json" in second and
                draft.read_text(encoding="utf-8")=="Keep this contributor's draft.",
                "Reused path clobbered")
        if full:
            require("15 days" in run("show","622","s107_2"),"Full source unavailable")
            run("start","622","s107_2","--question")
            q=root/"contribute/work/622-s107_2-question.json"
        else:
            require("Text unavailable" in run("show","622","s107"),"Unexpected compact source")
            run("start","622","s107")
            q=root/"contribute/work/622-s107-question.json"
        r=json.loads(q.read_bytes())
        r.update(pinpoint="s. 107(2)",issue="Which day starts this period?",
                 example="The event takes place before a holiday.",resolve="Check the time rule and any exception.")
        q.write_bytes(work.engine.encoded(r))
        if not full:
            require("No local text" in run("check",q,"--strict-source",fail=True),"Missing source not flagged")
        receipt=json.loads(run("pack",q))
        require(receipt["legal_review"]=="pending" and receipt["lean"]=="not applicable","Wrong question status")
        entry="contribute/entries/statement.json"
        first = json.loads(run("check", entry, "--strict-source"))
        require(first["quotes_matched"] == ["en", "zh"] and first["tests"] == 9,
                "JOIN.md example disagrees with the extracted kit")
        receipt=json.loads(run("pack",entry,"--strict-source",*(["--lean"] if lean else [])))
        proposal=root/receipt["local_file"]
        require(proposal.read_bytes()==(root/entry).read_bytes() and receipt["quotes_matched"]==["en","zh"],
                "Rule handoff failed")
        if lean:
            require(receipt["lean"].endswith("passed"),"Missing Lean receipt")
        modified=json.loads(proposal.read_bytes())
        modified["tests"][0]["expect"]="outside"
        (root/"bad.json").write_bytes(work.engine.encoded(modified))
        require("model gives" in run("check","bad.json",fail=True),"Changed outcome passed")
        require(shutil.which("lean",path=env.get("PATH")) or not lean,"Compiler missing")
        print(f"{path.name} · stand-alone search, drafting, question, rule, negative control and handoff passed. Lean {receipt['lean']}.")


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--lean",action="store_true")
    args=parser.parse_args()
    for full in (False,True):
        smoke(full,args.lean)
