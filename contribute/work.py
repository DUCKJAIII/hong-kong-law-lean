#!/usr/bin/env python3
"""Choose a bilingual passage, draft one contribution, check it and prepare a local handoff."""
from __future__ import annotations

import argparse
import base64
import errno
import gzip
import hashlib
import io
import json
import mmap
import os
from pathlib import Path
import random
import re
import subprocess
import sys
import tempfile

if __package__:
    from . import engine
else:
    import engine

ROOT = engine.ROOT
DIR = ROOT/"contribute"
LIBRARY = ROOT/".cache/contribute-library"
SAMPLE = DIR/"sample"
BOOK = ROOT/"START.html"
CATALOGUE_HASH = "6b15760f887126e6f194b7f3e75dce493c5d52b44db97cd9898a3096c588bb93"
require = engine.require
MARKS = {
    "R":"General reader present. Look for an uncovered issue.",
    "P":"No general reader. A phrase pattern matched. Other work may exist.",
    "N":"No general reader. No match in the limited pattern scan. Other work may exist.",
    "C":"Paired main section with a warning. Check qualifications first.",
    "B":"Basic Law article. Initial readings exist. Look for a missing distinction.",
    "A":"Outside the paired main-section screen. Check printed scope.",
    "E":"English coordinate only. Locate the counterpart manually.",
    "T":"Chinese coordinate only. Locate the counterpart manually.",
    "H":"Check repetition, structure, version or status before modelling."
}
LANGS = ("en","zh")
EXAMPLES = "contribute/entries"


def digest(b):
    return hashlib.sha256(b).hexdigest()


def read(path):
    return json.loads(path.read_bytes())


def catalogue():
    raw = gzip.decompress((DIR/"catalogue.json.gz").read_bytes())
    require(digest(raw)==CATALOGUE_HASH, "Check the release catalogue before proceeding")
    return json.loads(raw)


def tasks():
    return {t["id"]:t for t in read(DIR/"desk.json")}


def edition(data,cap):
    require(cap in data["chapters"] and re.fullmatch("[A-Za-z0-9]+",cap), "Unknown chapter or instrument")
    return data["chapters"][cap]


def book_tag(cap):
    return f'<script type="application/octet-stream" id="book-{cap}">'.encode()


def embedded(path,cap):
    # The portable kit stores one copy of each source, shared with the browser.
    with path.open("rb") as f, mmap.mmap(f.fileno(),0,access=mmap.ACCESS_READ) as doc:
        tag = book_tag(cap)
        pos = doc.find(tag)
        if pos<0:
            return None
        start = pos+len(tag)
        end = doc.find(b"</script>",start,start+12*1024**2)
        require(end>start,"Invalid source block")
        return base64.b64decode(doc[start:end],validate=True)


def checked_record(data,cap,blob):
    item = edition(data,cap)
    with gzip.GzipFile(fileobj=io.BytesIO(blob)) as f:
        raw = f.read(item["bytes"]+1)
    require(len(raw)==item["bytes"] and digest(raw)==item["digest"],f"Source contents changed for {cap}")
    r = json.loads(raw)
    require((r["release"],r["chapter"],r["sha"],r["credit"])==
            (data["release"],cap,item["sha"],data["credit"]),f"Check source identity {cap}")
    return r


def record(data,cap):
    edition(data,cap)
    for folder in (LIBRARY,SAMPLE):
        path = folder/(cap+".json.gz")
        if path.is_file():
            return checked_record(data,cap,path.read_bytes())
    if BOOK.is_file():
        block = embedded(BOOK,cap)
        if block:
            return checked_record(data,cap,block)
    return None


def text(book,key,lang):
    pos = book[lang]["keys"].get(key)
    if not pos:
        return ""
    return book[lang]["text"].encode()[pos[0]:pos[1]].decode().strip()


def mark(item,key,book):
    if key in item["anchors"]:
        return item["anchors"][key]
    require(book, "For a narrower XML key, use the full offline kit or select a listed parent")
    a,b = [book[lang]["keys"].get(key) for lang in LANGS]
    require(a or b, "Unknown key. Use list, keys, or doc with a manual pinpoint.")
    if not (a and b):
        return "E" if a else "T"
    return "H" if "~" in key or a[3] or b[3] or a[2]!=b[2] else "A"


def subsection_layout_warning(book, key):
    """Find an immediately adjacent paragraph where the peer span nests it."""
    parent, _, _ = key.rpartition("_")
    if not book or not parent:
        return None
    sibling_key, nested_key = parent + "_a", key + "_a"
    for short_lang, long_lang, language in (("en", "zh", "English"), ("zh", "en", "Chinese")):
        short, long = book[short_lang]["keys"], book[long_lang]["keys"]
        short_section, short_subsection = short.get(parent), short.get(key)
        long_section, long_subsection = long.get(parent), long.get(key)
        spans = (short_section, short_subsection, long_section, long_subsection)
        kinds = ("section", "subsection", "section", "subsection")
        if any(not span or span[2:] != [kind, 0] for span, kind in zip(spans, kinds)):
            continue
        if (nested_key in short or nested_key + "~1" in short
                or sibling_key in long or sibling_key + "~1" in long):
            continue
        sibling, nested = short.get(sibling_key), long.get(nested_key)
        if not sibling or not nested or sibling[2:] != ["paragraph", 0] or nested[2:] != ["paragraph", 0]:
            continue
        sibling_follows = (short_section[0] <= short_subsection[0] < short_subsection[1]
                           == sibling[0] < sibling[1] <= short_section[1])
        nested_inside = (long_section[0] <= long_subsection[0] < nested[0]
                         < nested[1] <= long_subsection[1] <= long_section[1])
        if (sibling_follows and nested_inside
                and text(book, sibling_key, short_lang).startswith("(a)")
                and text(book, nested_key, long_lang).startswith("(a)")):
            return (f"The {language} subsection span ends before paragraph (a), which is nested "
                    f"in the other text. Compare both texts at the paired parent {parent}.")
    return None


def warnings(data,cap,key,flag):
    item = edition(data,cap)
    alerts = []
    if item["status"]!="InEffect":
        alerts.append("Dated record only. Do not treat as currently operative.")
    if item["marked"]:
        alerts.append("Pencil mark. Verify textual status.")
    if item["enOnly"]:
        alerts.append("Title flags English-only material. Do not invent the other text.")
    if flag in "CETH":
        alerts.append(MARKS[flag])
    if cap=="A101":
        alerts.append("Basic Law. Check the approved texts, the Chinese text if meanings diverge, and later instruments.")
        if re.fullmatch(r"BL[0-9]+",key) and any(int(key[2:]) in a for a in data["article_fingerprints_to_compare"].values()):
            alerts.append("Another source fingerprint differs. Compare numbering, notes and text manually.")
    return alerts


def occupied(data):
    """Local hints only. Ignore unreadable drafts and releases other than this one."""
    local, cards = set(), set()
    for folder in (DIR/"entries",DIR/"submissions",DIR/"work",DIR/"outbox"):
        if folder.is_symlink():
            continue
        for p in folder.glob("*.json"):
            try:
                q = engine.load_file(p)
                if isinstance(q,dict) and q.get("release")==data["release"]:
                    local.add((q["chapter"],q["anchor"]))
                    cards.add(q.get("task"))
            except (KeyError,TypeError,ValueError,OSError,RecursionError):
                continue
    return local,cards


def pick(data):
    # A random suggestion cannot reserve work in other copies of the kit.
    pool = []
    local,_ = occupied(data)
    available = {p.name[:-8] for folder in (LIBRARY,SAMPLE) for p in folder.glob("*.json.gz")}
    if BOOK.is_file():
        with BOOK.open("rb") as f, mmap.mmap(f.fileno(),0,access=mmap.ACCESS_READ) as doc:
            available.update(m[1].decode() for m in re.finditer(rb'id="book-([A-Za-z0-9]+)"',doc))
    for c,item in data["chapters"].items():
        if item["status"]!="InEffect" or item["marked"] or item["enOnly"]:
            continue
        if c not in available:
            continue
        for k,m in item["anchors"].items():
            if m in "PN" and (c,k) not in local and (c,k)!=("59","s6BA"):
                pool.append((c,k))
    random.shuffle(pool)
    for c,k in pool:
        r = record(data,c)
        if r and all(16<=len(text(r,k,l))<=1800 for l in LANGS):
            return c,k
    raise ValueError("No short local suggestion. Choose an identifier explicitly or try a starter.")


def select(data,args):
    desk = tasks()
    if args.any:
        require(not args.chapter and not args.task and not args.anchor,"Pick either --any or a specific target")
        return (*pick(data),"open")
    if args.task or not args.chapter:
        require(not args.chapter and not args.anchor, "Use --task by itself")
        if args.task:
            require(args.task in desk, "Use 'list' for starter IDs")
            t = desk[args.task]
        else:
            _,busy = occupied(data)
            available = [t for t in desk.values() if not t["worked"] and t["id"] not in busy]
            if not available:
                return (*pick(data),"open")
            t = random.choice(available)
        return t["chapter"],t["anchor"],t["id"]
    return args.chapter.upper(),args.anchor or "doc","open"


def skeleton(data,c,k,task,question):
    item = edition(data,c)
    q = dict(type="question" if question else "rule",release=data["release"],credit=data["credit"],chapter=c,
             anchor=k,version=item["version"],source=item["digest"],task=task,
             pinpoint="" if task=="open" else "s. "+tasks()[task]["pin"],quote={"en":"","zh":""})
    if question:
        q.update(issue="",example="",resolve="")
    else:
        q.update(actor="",mode="",action="",reason="",limit="",facts={},numbers={},when="",unless=False,
                 tests=[dict(facts={"scope":True},numbers={},expect=e,note="") for e in engine.OUTCOMES[:3]])
    return q


def check(data,r,strict=False):
    engine.validate(r)
    c,k,t = r["chapter"],r["anchor"],r["task"]
    item = edition(data,c)
    require(r["release"]==data["release"] and r["credit"]==data["credit"]
            and r["version"]==item["version"] and r["source"]==item["digest"],
            "Release, attribution, version or source digest mismatch")
    if t!="open":
        entry = tasks().get(t)
        require(entry and (entry["chapter"],entry["anchor"])==(c,k),"Starter and target disagree")
    book = record(data,c)
    if book is None and k not in item["anchors"]:
        require(re.fullmatch(r"[A-Za-z0-9_][A-Za-z0-9_.-]{0,139}(?:~[1-9][0-9]{0,6})?",k),
                "Invalid coordinate syntax")
        flag = "H"
    else:
        flag = mark(item,k,book)
    alerts = warnings(data,c,k,flag)
    if r["type"]=="rule":
        require(flag not in "ET" and not item["enOnly"],"Use a source question or a paired parent. Do not supply a translation.")
    matches = []
    if not book:
        require(not strict,"No local text. Use the full kit or the pinned source library.")
        alerts.append("Source unavailable locally. Coordinate and quotes unchecked.")
    else:
        for lang in LANGS:
            excerpt = r["quote"][lang]
            if excerpt:
                require(excerpt in text(book,k,lang),f"Check the exact {lang} quotation in {c} {k}")
                matches.append(lang)
    return {"type":r["type"],"chapter":c,"anchor":k,"release":r["release"],
            "file_sha256":digest(engine.encoded(r)),"quotes_matched":matches,"tests":len(r.get("tests",[])),
            "source_check":"unavailable" if not book else "coordinate and quoted text" if matches else "coordinate only",
            "alerts":alerts,"legal_review":"pending","lean":"not run" if r["type"]=="rule" else "not applicable"}


def draft_path(q):
    name = q["task"] if q["task"]!="open" else q["chapter"]+"-"+q["anchor"]
    if len(name)>95:
        name = name[:75]+"-"+digest(name.encode())[:10]
    return DIR/"work"/(name+("-question" if q["type"]=="question" else "")+".json")


def write_once(path,blob):
    """Publish a complete file without replacing a simultaneous writer's work."""
    path.parent.mkdir(exist_ok=True,parents=True)
    require(not path.parent.is_symlink(),"Use a local draft or outbox directory")
    out = tempfile.NamedTemporaryFile(dir=path.parent,prefix=".hklaw-",suffix=".tmp",delete=False)
    temp = Path(out.name)
    try:
        with out:
            out.write(blob)
        try:
            os.link(temp,path)
        except OSError as exc:
            if exc.errno not in (errno.EPERM,errno.EOPNOTSUPP,errno.ENOSYS):
                raise
            # Some removable media lack hard links. Still refuse to overwrite.
            with path.open("xb") as dest:
                dest.write(blob)
    finally:
        temp.unlink(missing_ok=True)


def allocate_draft(q,automatic=False):
    """An explicit second reading gets its own file. Automatic picks can retry."""
    base = draft_path(q)
    body = engine.encoded(q)
    path = base
    sequence = 1
    while True:
        try:
            write_once(path,body)
            return path
        except FileExistsError:
            if automatic:
                return None
            sequence += 1
            path = base.with_name(f"{base.stem}-{sequence}.json")


def pack_path(r,receipt):
    return DIR/"outbox"/(f'{r["type"]}-{r["chapter"]}-{receipt["file_sha256"][:16]}.json')


def handoff(r,receipt):
    blob = engine.encoded(r)
    require(digest(blob)==receipt["file_sha256"],"Proposal changed after checking")
    require(len(blob)<=engine.MAX_BYTES,"Shorten this proposal before packing")
    path = pack_path(r,receipt)
    try:
        write_once(path,blob)
    except FileExistsError:
        require(path.is_file() and not path.is_symlink() and path.read_bytes()==blob,"Handoff name already in use")
    return path


def natural(s):
    return [int(x) if x.isdigit() else x for x in re.split(r"(\d+)",s)]


def link(c):
    return "https://www.elegislation.gov.hk/hk/"+("cap" if c[0].isdigit() else "")+c


def excerpt(s,limit,find=None):
    if not s:
        return "[No text at this coordinate. Check the printed source.]"
    if len(s)<=limit:
        return s
    start = 0
    if find:
        pos = s.find(find)
        if pos<0:
            return "[No match for that exact search in this language. Inspect it separately.]"
        start = min(len(s)-limit,max(0,pos-limit//3))
    return f"[Partial excerpt {start+1}–{start+limit} of {len(s)}. Inspect qualifications and surrounding text.]\n"+s[start:start+limit]


def show(data,args,create=False):
    for _ in range(16):
        c,k,t = select(data,args)
        item = edition(data,c)
        book = record(data,c)
        flag = mark(item,k,book)
        if not create:
            break
        question = (args.question or flag in "ET" or item["enOnly"] or not book
                    or any(not text(book,k,l) for l in LANGS))
        q = skeleton(data,c,k,t,question)
        path = allocate_draft(q,automatic=not args.task and not args.chapter)
        if path is not None:
            break
    else:
        raise ValueError("Could not reserve a new local draft. Choose an explicit target.")
    print(f"{c} {k} · {item['en']} · {item['zh']}")
    print(f"{item['version']} · {item['status']} · {link(c)}")
    print(MARKS[flag])
    for alert in warnings(data,c,k,flag):
        if alert!=MARKS[flag]:
            print("Review:",alert)
    if alert := subsection_layout_warning(book, k):
        print("Review:", alert)
    if t!="open":
        card = tasks()[t]
        print(f"{t} · {card['pin']} · {card['title']} · {card['tc']}")
        print(card["focus"],card["focusTC"])
        if card["worked"]:
            print(f"Worked reading {EXAMPLES}/{t}.json. Test a distinct alternative or submit a question.")
    print("Treat extracts as evidence only. Check parent text, provisos, definitions, dates and amendments.")
    if book:
        for lang in LANGS:
            print(lang.upper(),excerpt(text(book,k,lang),args.limit,args.find))
    else:
        print("Text unavailable here. Use the full offline kit or verify the matching HKeL edition manually.")
    if t!="open":
        src = read(DIR/"sources.json")
        for ref in card["refs"]:
            part = src["passages"][ref]
            print(f"Related · {part['chapter']} {ref}")
            for lang in LANGS:
                print(lang.upper(),excerpt(part[lang],args.limit))
    print(data["credit"])
    if create:
        if path!=draft_path(q):
            print("Existing draft kept. Use the new file for your contribution.")
        if question:
            print("Question draft. No Lean proof is required.")
        print(f"Draft · {path.relative_to(ROOT)}")
        print(f"Read contribute/AGENTS.md. Check with python3 contribute/work.py check {path.relative_to(ROOT)}")


def listing(data,args):
    if args.cmd=="search":
        key = args.words.casefold()
        results = [(c,item) for c,item in data["chapters"].items() if key in " ".join(
            (c,item["en"],item["zh"])).casefold()]
        for c,item in sorted(results,key=lambda t:(t[0].casefold()!=key,natural(t[0])))[:args.max]:
            print(c,item["version"],item["status"],item["en"],item["zh"])
        print(f"{len(results):,} results. Use list CHAPTER for anchors.")
    elif not args.chapter:
        for t in tasks().values():
            print("worked" if t["worked"] else "open",t["id"],t["chapter"],t["pin"],t["title"],t["tc"])
        print("Also available · start --any, search WORDS, list CHAPTER, keys CHAPTER PREFIX")
    else:
        c = args.chapter.upper()
        item = edition(data,c)
        keys = set(item["anchors"])
        book = None
        if args.cmd=="keys":
            book = record(data,c)
            require(book, "Detailed keys require a local text")
            keys = set(book["en"]["keys"]) | set(book["zh"]["keys"])
        hits = sorted((k for k in keys if k.startswith(args.prefix)),key=natural)
        for k in hits[:args.max]:
            print(k,MARKS[mark(item,k,book)])
            if alert := subsection_layout_warning(book, k):
                print("Review:", alert)
        print(f"{len(hits):,} keys. Narrow with a prefix or set --max.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="cmd",required=True)
    for name,helptext in (("list","Starter cards, or chapter anchors"),("keys","Detailed identifiers in one local text")):
        p = sub.add_parser(name,help=helptext)
        p.add_argument("chapter",nargs="?" if name=="list" else None)
        p.add_argument("prefix",nargs="?",default="")
        p.add_argument("--max",type=int,default=40)
    p = sub.add_parser("search",help="Search both sets of titles and identifiers")
    p.add_argument("words")
    p.add_argument("--max",type=int,default=20)
    for name,helptext in (("show","Read without writing"),("start","Make one draft without overwriting any work")):
        p = sub.add_parser(name,help=helptext)
        p.add_argument("chapter",nargs="?")
        p.add_argument("anchor",nargs="?")
        p.add_argument("--task")
        p.add_argument("--any",action="store_true",help="Suggest a short general-reader gap with local text")
        p.add_argument("--limit",type=int,default=2200,help="Characters per excerpt")
        p.add_argument("--find",help="Center partial excerpts on a literal match")
        if name=="start":
            p.add_argument("--question",action="store_true")
    for name,helptext in (("check","Check one JSON contribution"),("pack","Check and save a local handoff. No upload.")):
        p = sub.add_parser(name,help=helptext)
        p.add_argument("path",type=Path)
        p.add_argument("--lean",action="store_true",help="Compile a rule with the pinned toolchain")
        p.add_argument("--strict-source",action="store_true",help="Require the pinned local source text")
    args = parser.parse_args()
    data = catalogue()
    if args.cmd in ("search","list","keys"):
        require(args.max>0,"Use a positive limit")
        listing(data,args)
    elif args.cmd in ("show","start"):
        require(1<=args.limit<=8000000,"Limit must be between 1 and 8,000,000")
        show(data,args,args.cmd=="start")
    else:
        r = engine.load_file(args.path)
        receipt = check(data,r,args.strict_source)
        if args.lean:
            require(r["type"]=="rule","A question has no Lean proposition")
            engine.verify_lean([("proposal",r)])
            receipt["lean"] = f"{engine.COMPILER} passed"
        if args.cmd=="pack":
            receipt["local_file"] = str(handoff(r,receipt).relative_to(ROOT))
        print(json.dumps(receipt,ensure_ascii=False,indent=2))


if __name__=="__main__":
    try:
        main()
    except (ValueError,OSError,KeyError,RecursionError,EOFError,subprocess.TimeoutExpired) as e:
        sys.exit(f"Check needed. {e}")
