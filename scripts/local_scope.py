#!/usr/bin/env python3
"""Compare explicit scope words at a printed address in two HKeL editions.

Only the dated O/S main-body screen is sampled. Components of one translated
sentence can move from a lead-in to a child or continuation. A label pair
never by itself states the proper scope of a Hong Kong enactment.
"""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
import csv
from dataclasses import dataclass
import gzip
import hashlib
import io
from pathlib import Path
import re
import sys
import zipfile

if __package__:
    from . import coverage_index, current, hkel, link_fixes, norms, provisions, release, role_scan, scan
else:
    import coverage_index
    import current
    import hkel
    import link_fixes
    import norms
    import provisions
    import release
    import role_scan
    import scan

ROOT = current.ROOT
DATA = ROOT / "data/local_scope_20261207.tsv.gz"
QUEUE = ROOT / "results/local-scope.tsv"
REPORT = ROOT / "results/local-scope.json"
MODULE = ROOT / "HKLaw/LocalScopeData.lean"
EN, TC = hkel.LANGUAGES
require = release.require
BLOCKS = ("content","leadIn","continued")
MARKS = {
    "條例":"ordinance", "條":"section", "部":"part", "分部":"division", "段":"paragraph",
    "節":"subparagraph", "款":"subsection", "附表":"schedule", "規例":"regulations",
    "規則":"rules", "命令":"order", "公告":"notice", "文書":"instrument", "次分部":"subdivision",
}
PATTERN = {
    EN:re.compile(r"\b(?:this (?:Ordinance|section|subsection|sub-section|Part|Division|Sub-?division|paragraph|subparagraph|"
                  r"Schedule|regulation|rule|subrule|subregulation|order|notice|instrument)|these (?:rules|regulations))\b",re.I),
    TC:re.compile(r"本(?:條例|條|款|部|分部|次分部|段|節|附表|規例|規則|命令|公告|文書)"),
}
PARENT = re.compile(r"\bthe Ordinance\b")
HEADER = """chapter type version printed level block en_position tc_position en_words tc_words
            en_scope tc_scope qualification caution en_digest tc_digest route""".split()
PROFILES = "type en_scope tc_scope qualification caution route".split()
ADDRESS = re.compile(r"s[0-9]+[A-Z]{0,5}(?:_[0-9A-Za-z]{1,12})*")
QUALIFIERS = {"plain","numbered","distributed","otherOrdinance"}
QUEUE_ROUTES = {"contrast","numbered","distributed","otherOrdinance"}
# Hand selected comparison probes. Read the surrounding provisions before
# attributing legal relevance to an occurrence in the same Part or Ordinance.
PLACES = {
    "155S": ("s78",),
    "511": ("s21","s47","s48","s50"),
    "514": ("s155","s159"),
    "522": ("s85","s86","s87"),
    "622": ("s619","s625","s628","s657","s659"),
}
PHRASES = {
    "155S":{"s78":("Application of Division 6","第6分部的適用範圍")},
    "511":{"s21_3_e":("sentenced to imprisonment","被判處監禁"),
           "s47_3":("requirements of this section","本條的規定"),
           "s48_3":("requirements of this section","本條例的規定"),
           "s50_4":("an appeal under this section","根據本條例提出的上訴")},
    "514":{"s155":("the repealed Ordinance","已廢除條例"),"s159":("Part 19","第19部"),
           "s159_1":("Cap. 42","第42章"),"s159_2_b":("immediately before","緊接生效日期前")},
    "522":{"s85":("Falsification of Register","虛假記項"),"s86_1":("for value","有值處置"),
           "s86_2":("shall be taken to represent","即視為向人表示"),
           "s86_3":("due diligence","盡了應盡的努力"),"s87":("Designs Registry","外觀設計註冊處")},
    "622":{"s619_6":("prescribed by regulations made under section 657","根據第657條訂立的規例所訂明"),
           "s625":("prescribed by regulations made under section 657","根據第657條訂立的規例所訂明"),
           "s628_1_b":("a prescribed place","訂明地方"),"s657_2_a":("prescribe places","訂明公司註冊辦事處以外的地方"),
           "s659_1_a":("prescribed information","訂明資料")},
}


def label(token, lang):
    require(PATTERN[lang].fullmatch(token), "Unsupported scope token")
    if lang == TC:
        return MARKS[token[1:]]
    return token.split(" ")[1].lower().replace("sub-section","subsection").replace("sub-division","subdivision")


def compare(kind, en, tc, context):
    if context != "plain":
        return context
    if en == tc:
        return "same"
    if (en,tc) in {("rule","rules"),("regulation","regulations")}:
        return "collectiveOrSingle"
    if kind == "S":
        if (en,tc) in {("rule","section"),("regulation","section"),
                       ("subrule","subsection"),("subregulation","subsection")}:
            return "localNumber"
        if (en,tc) in {("section","subparagraph"),("paragraph","subsection"),("paragraph","section"),
                       ("subparagraph","paragraph"),("subparagraph","subsection")}:
            return "layout"
    return "contrast"


@dataclass(frozen=True)
class Block:
    label: str
    pos: str
    text: str
    level: str


def contexts(root, meta, edition, lang):
    paths = [("",True,True,False)]
    counts, sections = Counter(), Counter()
    found = {}
    # Unnumbered containers may lack a row in the structural ledger.
    skip = set()
    def avoid(el):
        if (hkel.local(el.tag) in norms.SKIP or el.get(hkel.XML+"lang",lang).lower() not in scan.CONTEXT_LANG[lang]
                or el.get("status","operational")!="operational"):
            skip.update(x for x in el.iter() if hkel.local(x.tag) in scan.LEVELS)
        else:
            for child in el:
                avoid(child)
    for main in root.findall("{*}main"):
        avoid(main)
    for el, record in provisions.walk(root,meta,edition):
        _,pos,parent,kind,key,mark,route = record
        path,main_parent,ok,in_main_section = paths[int(parent)]
        ok = (ok and el not in skip and route not in ("checkStatus","checkEdition")
              and kind not in norms.SKIP and el.get(hkel.XML+"lang",lang).lower() in scan.CONTEXT_LANG[lang])
        if kind == "section":
            in_main_section = main_parent
            if main_parent:
                sections[key] += 1
            ok = ok and main_parent and mark == "operational"
        if kind in scan.LEVELS:
            path = scan.printed_path(kind,el,path)
            # Include a pending duplicate in the same section scheme,
            # never a number belonging to an Order or appendix.
            if in_main_section:
                counts[path] += 1
            if kind == "section":
                ok = ok and path==key
        paths.append((path,main_parent and kind in norms.MAIN_PARENTS,ok and kind!="def",in_main_section))
        if not (ok and path and kind in scan.LEVELS and route=="operationalPath"):
            continue
        for group in BLOCKS:
            blocks = el.findall("{*}"+group)
            if len(blocks)!=1:
                continue
            block, = blocks
            if (block.get("status","operational")!="operational" or
                    block.get(hkel.XML+"lang",lang).lower() not in scan.CONTEXT_LANG[lang]):
                continue
            text = norms.body(block,lang)
            hits = PATTERN[lang].findall(text)
            if len(hits)==1:
                found[path,group] = Block(hits[0],pos,text,kind)
    return {k:v for k,v in found.items() if sections[k[0].split("_")[0]]==1
            and all(counts[x]==1 for x in norms.ancestors(k[0]))}


def qualification(key, en, tc, left, right, kind):
    m = re.search(r"\bthis subsection \(([0-9]+[A-Z]*)\)",en.text,re.I)
    if m and f"本條第({m[1]})款" in tc.text and key[0].split("_")[1:2] == [m[1]]:
        return "numbered"
    # This identifiable transfer of conditions is confined to a whole
    # parent in the two source texts, not inferred from one offset.
    path, group = key
    parent = path.rpartition("_")[0]
    if (group=="content" and en.label.lower()=="this ordinance" and tc.label=="本款"
        and (lead:=left.get((parent,"leadIn"))) and lead.label.lower()=="this subsection"
        and (tail:=right.get((parent,"continued"))) and tail.label=="本條例"
        and "commencement" in lead.text and "生效日期" in tc.text
        and "for the purposes of this Ordinance" in en.text and "就本條例而言" in tail.text):
        return "distributed"
    if kind=="S" and tc.label=="本條例" and PARENT.search(en.text):
        return "otherOrdinance"
    return "plain"


def cautions():
    return {(r["chapter"],r["section"]) for r in coverage_index.tsv(norms.CAUTIONS)}


def extract(folder):
    warning = cautions()
    for seq,(cap,meta,docs) in enumerate(role_scan.pairs(folder,norms.frozen(folder))):
        if cap in PHRASES or cap=="622B":
            verify_examples(cap,docs)
        if not role_scan.active_pair(cap,meta,docs):
            continue
        left,right = [contexts(docs[lang],meta[lang],2*seq+i,lang)
                      for i,lang in enumerate((EN,TC),1)]
        kind,version = meta[EN]["type"],meta[EN]["version"][:10]
        for key in sorted(left.keys() & right.keys()):
            en,tc = left[key],right[key]
            if en.level != tc.level:
                continue
            a,b = label(en.label,EN),label(tc.label,TC)
            q = qualification(key,en,tc,left,right,kind)
            row = [cap,kind,version,key[0],en.level,key[1],en.pos,tc.pos,en.label,tc.label,a,b,q,
                   str(int((cap,key[0].split("_")[0]) in warning)),current.text_hash(en.text),
                   current.text_hash(tc.text),compare(kind,a,b,q)]
            yield dict(zip(HEADER,row,strict=True))


def verify_examples(cap,docs):
    for i,lang in enumerate((EN,TC)):
        root=docs[lang]
        if cap=="622B":
            caption,=root.findall("{*}main/{*}enactingFormula")
            links=caption.findall("{*}ref")
            require(caption.get("role")==("empoweringSection" if lang==EN else None)
                    and [x.get("href") for x in links]==["/hk/cap622/s659","/hk/cap622/s660"]
                    and scan.inner(caption).replace(" ","")==("(Cap.622,sections659and660)" if lang==EN
                                                             else "(第622章第659及660條)"),
                    "Check the two powers for Cap. 622B")
            continue
        for path,labels in PHRASES[cap].items():
            words=scan.inner(link_fixes.point(root,path,lang))
            require(labels[i] in (words if lang==EN else words.replace(" ","")),
                    f"Check example {cap}/{path} {lang}")


def places(cap,nodes):
    result={}
    for key in PLACES[cap]:
        found=[r for r in nodes if r[2]=="section" and r[3]==key]
        require(len(found)==1 and found[0][4:7]==("operational","operationalPath",key),
                f"Check main section {cap}/{key}")
        pos=found[0][0]
        path=[]
        while pos:
            index,parent,tag,name,_,_,_,_=nodes[pos-1]
            require(index==pos and 0 <= parent < pos and tag in coverage_index.STRUCTURE | {"section"},
                    "Non-main context for scope experiment")
            if tag not in {"main","chapter"}:
                require(re.fullmatch(r"[A-Za-z0-9_]+",name) and
                        sum(n[2]==tag and n[3]==name for n in nodes)==1,"Uncertain ancestor key")
                path.append((tag,name))
            pos=parent
        result[cap,key]=path
    return result


def write_rows(rows):
    return ("\t".join(HEADER)+"\n"+"".join("\t".join(r[k] for k in HEADER)+"\n" for r in rows))


def parse_rows(text):
    parser=csv.DictReader(io.StringIO(text),delimiter="\t")
    require(parser.fieldnames == HEADER,"Unexpected scope ledger columns")
    rows = list(parser)
    require(all(None not in r and all(r.values()) for r in rows) and text==write_rows(rows),
            "Missing or malformed scope row")
    return rows


def verify(rows):
    editions={r["chapter"]:(ed,r) for ed,r,_ in coverage_index.editions()}
    warning=cautions()
    previous=None
    positions, labels=defaultdict(list), {}
    for r in rows:
        cap,path,level,group=(r[k] for k in ("chapter","printed","level","block"))
        row_key=(cap,path,group)
        require(previous is None or previous<row_key,"Repeated or unordered scope address")
        previous=row_key
        ed,meta=editions[cap]
        require(meta["type"]==r["type"] and r["type"] in ("O","S") and meta["version"][:10]==r["version"]
                and provisions.initial(meta)!="checkEdition","Scope source status or version mismatch")
        require(ADDRESS.fullmatch(path) and level in scan.LEVELS and group in BLOCKS,"Bad scope address")
        require(int((cap,path.partition("_")[0]) in warning)==int(r["caution"]) and r["caution"] in ("0","1"),
                "Unacknowledged editorial warning")
        for offset,(prefix,lang) in enumerate([("en",EN),("tc",TC)]):
            pos=r[prefix+"_position"]
            require(re.fullmatch("[1-9][0-9]*",pos) and re.fullmatch("[0-9a-f]{64}",r[prefix+"_digest"]),
                    "Invalid scope coordinates or hash")
            loc=ed+offset,int(pos)
            require(labels.setdefault(loc,path)==path,"A source coordinate has two different printed labels")
            require(label(r[prefix+"_words"],lang)==r[prefix+"_scope"],"Scope word or code mismatch")
            positions[loc].append((level,path))
        q=r["qualification"]
        require(q in QUALIFIERS and r["route"]==compare(r["type"],r["en_scope"],r["tc_scope"],q),
                "Scope comparison mismatch")
        if q=="numbered":
            require((r["en_scope"],r["tc_scope"])==("subsection","section"),"Check numbered qualifier")
        if q=="distributed":
            require((r["en_scope"],r["tc_scope"])==("ordinance","subsection"),"Check distributed pair")
        if q=="otherOrdinance":
            require(r["type"]=="S" and r["tc_scope"]=="ordinance","Check external reference")
    anchored={}
    places_by_edition={ed+i:cap for cap,(ed,_) in editions.items() if cap in PLACES for i in (0,1)}
    with gzip.open(provisions.DATA,"rt",encoding="utf-8") as ps, gzip.open(norms.DATA,"rt",encoding="utf-8") as ns:
        for ed,nodes,_ in coverage_index.inventories(ns,ps):
            if (cap:=places_by_edition.pop(ed,None)) is not None:
                observed=places(cap,nodes)
                if ed % 2:
                    anchored.update(observed)
                else:
                    require(all(anchored[k]==v for k,v in observed.items()),"Different ancestor chains")
            for pos,_,kind,key,_,scope,printed,_ in nodes:
                for level,path in positions.pop((ed,pos),()):
                    require(kind==level and scope=="operationalPath" and (printed=="-" or printed==path),
                            f"Scope address detached from source at {ed}/{pos}")
                    if level=="section":
                        require(key==path,"Inconsistent main section")
    require(not positions and not places_by_edition,"Scope positions outside the edition ledger")
    for cap,path,words in (("511","s47_3",("this section","本條")),("511","s48_3",("this section","本條例")),
                          ("514","s159_1",("this Part","本附表")),("514","s159_2",("this Part","本部")),
                          ("522","s86_3",("this section","本條例")),("622","s625",("this Division","本部"))):
        example, = [r for r in rows if (r["chapter"],r["printed"])==(cap,path)]
        require((example["en_words"],example["tc_words"])==words,f"Review changed anchor {cap}/{path}")
    return anchored


def summary(rows,queue):
    def counts(rs):
        return dict(Counter(r["route"] for r in rs))
    return dict(release=release.RELEASE,credit=hkel.CREDIT,
        chapter_count=len({r["chapter"] for r in rows}),pairs=len(rows),
        ordinance=counts(r for r in rows if r["type"]=="O"),
        subsidiary=counts(r for r in rows if r["type"]=="S"),
        queue=len(queue),queued_with_caution=sum(int(r["caution"]) for r in queue),
        queued_chapters=len({r["chapter"] for r in queue}),
        contrasts_with_caution=sum(int(r["caution"]) for r in queue if r["route"]=="contrast"),
        matched_cues_with_caution=sum(int(r["caution"]) for r in rows),
        uncompressed_sha256=current.text_hash(write_rows(rows)),queue_sha256=current.text_hash(write_rows(queue)),
        scope="Individual scope words at the same printed block. Compare both complete texts in context.",
        legal_differences=None)


def lookup(folder,cap,address):
    records=[r for r in parse_rows(gzip.decompress(DATA.read_bytes()).decode("utf8"))
             if r["chapter"]==cap and r["printed"]==address]
    require(records,"No such paired scope in this extraction")
    source=norms.frozen(folder)["chapters"][cap]
    indexes={r["language"]:r for r in coverage_index.tsv(release.EDITION) if r["chapter"]==cap}
    for offset,(lang,prefix) in enumerate([(EN,"en"),(TC,"tc")]):
        meta=source[lang]
        with zipfile.ZipFile(folder/"raw"/meta["archive"]) as archive:
            blob=archive.read(meta["member"])
        require(hashlib.sha256(blob).hexdigest()==indexes[lang]["sha256"],"Source bytes changed")
        docs=contexts(hkel.parse_xml(blob,meta["filename"]),meta,offset+1,lang)
        for r in records:
            x=docs[address,r["block"]]
            require(current.text_hash(x.text)==r[prefix+"_digest"] and x.pos==r[prefix+"_position"]
                    and x.label==r[prefix+"_words"],"Caption no longer reproducible")
            print(f'{cap} {address} {r["version"]} {lang} {r["block"]} {r["route"]}')
            print(x.text)


def module(rows,queue,anchored):
    classes=Counter(tuple(r[k] for k in PROFILES) for r in rows)
    extra={("511","s47_3"),("514","s159_2"),("26","s60_c")}
    def profile(kind,en,tc,q,flag):
        return f'⟨{str(kind=="S").lower()}, .{en}, .{tc}, .{q}, {str(flag=="1").lower()}⟩'
    def anchor(r):
        return f'cap{r["chapter"]}_{r["printed"]}_{r["block"]}'
    out=["import HKLaw.LocalScope","",
         "-- Generated by scripts/local_scope.py from the dated scope-word projection.",
         "-- Department of Justice via DATA.GOV.HK. HKSAR Government and providers retain rights.",
         "namespace HKLaw.LocalScope.Snapshot","","set_option maxRecDepth 8192",
         "set_option maxHeartbeats 4000000","",
         "def groups : List Group := ["]
    out.append(",\n".join(f"  ⟨{profile(*k[:-1])}, .{k[-1]}, {v}, by decide +kernel⟩"
                          for k,v in sorted(classes.items()))+"]")
    out.append("")
    for (chapter,key),units in sorted(anchored.items()):
        fields=", ".join(f'(.{tag}, "{name}")' for tag,name in units)
        out.extend([f'def at{chapter}_{key} : Place := ⟨"{chapter}", [{fields}]⟩',""])
    for r in rows:
        if r["route"] not in QUEUE_ROUTES and (r["chapter"],r["printed"]) not in extra:
            continue
        p=profile(*(r[k] for k in PROFILES[:-1]))
        name=anchor(r)
        out.extend([f'def {name} : Occurrence :=',
            f'  ⟨"{r["chapter"]}", "{r["printed"]}", "{r["block"]}", {r["en_position"]}, {r["tc_position"]}, {p}⟩',
            f'theorem {name}_route : {name}.pair.route = .{r["route"]} := by decide +kernel',""])
    out.append("def queue : List Occurrence := [\n  "+",\n  ".join(map(anchor,queue))+"]")
    out.extend(["",
        "theorem totals :",
        f"    (groups.map Group.size).sum = {len(rows)} ∧",
        f"    ((groups.filter (·.reported.queue)).map Group.size).sum = {len(queue)} ∧",
        f"    queue.length = {len(queue)} ∧ queue.all (fun x => x.pair.route.queue) = true ∧",
        f"    (queue.filter (fun x => x.pair.route == .contrast)).length = {sum(r['route']=='contrast' for r in queue)} ∧",
        f"    (queue.filter (fun x => x.pair.caution)).length = {sum(r['caution']=='1' for r in queue)} := by decide +kernel",
        "",
        "theorem every_queued_group :",
        "    groups.all (fun g => if g.reported.queue then",
        "      decide ((queue.filter (fun r => decide (r.pair = g.phrase))).length = g.size)",
        "    else true) = true := by decide +kernel",
        "", "end HKLaw.LocalScope.Snapshot",""])
    return "\n".join(out)


def process(rows,write):
    anchored=verify(rows)
    queue=[r for r in rows if r["route"] in QUEUE_ROUTES]
    result=summary(rows,queue)
    rows_text=write_rows(rows)
    queue_text=write_rows(queue)
    lean=module(rows,queue,anchored)
    if write:
        import tempfile
        with tempfile.TemporaryDirectory(dir=DATA.parent) as tmp:
            target=Path(tmp)/"scope.gz"
            with target.open("wb") as s, gzip.GzipFile(filename="", mode="wb",fileobj=s,mtime=0,compresslevel=6) as z:
                z.write(rows_text.encode("utf8"))
            target.replace(DATA)
        current.write_json(REPORT,result)
        current.save(QUEUE,queue_text)
        current.save(MODULE,lean)
    else:
        require(gzip.decompress(DATA.read_bytes()).decode("utf8")==rows_text and
                release.read(REPORT)==result and QUEUE.read_text(encoding="utf8")==queue_text and
                MODULE.read_text(encoding="utf8")==lean,"Check dated scope-word projection")
    print(f'{len(rows):,} scope phrase pairs, {len(queue):,} review rows, '
          f'{sum(r["route"]=="contrast" for r in queue)} competing surface labels.')


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--from",dest="source",type=Path)
    mode=parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check",action="store_true")
    mode.add_argument("--write",action="store_true")
    mode.add_argument("--lookup",nargs=2,metavar=("CHAPTER","PRINTED"))
    args=parser.parse_args()
    if not args.source and (args.write or args.lookup):
        parser.error("Provide --from with the folder for the recorded release")
    if args.lookup:
        return lookup(args.source,*args.lookup)
    rows=list(extract(args.source)) if args.source else parse_rows(gzip.decompress(DATA.read_bytes()).decode("utf8"))
    process(rows,args.write)


if __name__=="__main__":
    try:
        main()
    except (OSError,ValueError,KeyError,zipfile.BadZipFile) as e:
        sys.exit(f"Incomplete scope comparison. {e}")
