#!/usr/bin/env python3
"""Check enabling captions against their links and apply a scoped Cap. 1 s. 31 reading.

Screen every catalogue subsidiary entry. An enabling caption is not proof
of power. Competing references, repeal, subdelegation and doubts stay open.
"""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
from copy import deepcopy
import csv
import gzip
import hashlib
import io
import json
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
DATA = ROOT / "data/authority_20261207.tsv"
CITES = ROOT / "data/authority_references_20261207.tsv"
REPORT = ROOT / "results/authority.json"
MODULE = ROOT / "HKLaw/AuthorityData.lean"
EN, TC = hkel.LANGUAGES
require = release.require
# Normalized address = chapter / printed section plus any subdivisions.
ID = re.compile(r"[0-9]+[A-Z]{0,5}")
POINT = r"([0-9]+[A-Z]{0,5}(?:\([A-Za-z0-9]{1,12}\))*)"
DISPLAY = {
    EN: re.compile(r"Cap\. ([0-9]+)(?: sub\. leg\. ([A-Z]{1,5}))?,? (?:section|rule|regulation) " + POINT),
    TC: re.compile(r"第([0-9]+)章(?:,?附屬法例([A-Z]{1,5}))?,?第" + POINT + "條"),
}
GENERIC = {
    EN: re.compile(r"(?<![\w-])(?:section|Section) " + POINT + r" of the Ordinance(?![\w-])"),
    TC: re.compile(r"本條例第" + POINT + r"條(?![A-Za-z0-9(])"),
}
LINK = re.compile(r"/hk/cap([0-9]+[A-Z]{0,5})/(s[0-9]+[A-Z]{0,5})")
COLUMNS = "chapter parent version screened en_count tc_count en_label tc_label en_link tc_link en_digest tc_digest target route".split()
REF_FIELDS = "chapter address en_position tc_position provision en_digest tc_digest path_check target route".split()
ELIGIBLE = {"ready", "container", "fragment"}
PATHS = {"noSection", "sectionOnly", "byPrint", "byBoth"}
BLOCK = 80


def path(s):
    return "s" + s.replace("(", "_").replace(")", "")


def extract_formula(root, lang):
    formulae = root.findall("{*}main/{*}enactingFormula[@role='empoweringSection']")
    refs = [n for f in formulae for n in f.iterfind(".//{*}ref")]
    evidence = [scan.inner(f) for f in formulae], [
        [scan.inner(n), n.get("href"), n.get(hkel.XLINK+"href"), n.get("idref")] for n in refs]
    digest = current.text_hash(json.dumps(evidence, ensure_ascii=False, separators=(",",":")))
    result = [len(formulae), "-", "-", digest]
    if len(formulae) != 1 or len(refs) != 1:
        return result
    f, ref = formulae[0], refs[0]
    text = scan.inner(ref)
    if (f.get("status","operational") != "operational" or ref.get("status","operational") != "operational"
            or ref.get(hkel.XML+"lang", lang).lower() not in scan.CONTEXT_LANG[lang]
            or f.get(hkel.XML+"lang", lang).lower() not in scan.CONTEXT_LANG[lang]
            or ref.get("idref") or ref.get(hkel.XLINK+"href") or ref not in list(f)
            or any(hkel.local(n.tag) not in {"ref","marker","br"} for n in f) or len(ref)
            or scan.inner(f).replace(" ","") != "(" + text.replace(" ","") + ")"):
        return result
    if m := DISPLAY[lang].fullmatch(text if lang == EN else text.replace(" ","")):
        result[1] = m[1] + (m[2] or "") + "/" + path(m[3])
    if h := LINK.fullmatch(ref.get("href") or ""):
        result[2] = h[1] + "/" + h[2]
    return result


def local_refs(items, lang):
    handles = {}
    for r in items:
        if r.route != "ready" or "@" in r.key:
            continue
        candidates = GENERIC[lang].findall(r.text)
        if len(candidates) == 1:
            handles[r.key] = (path(candidates[0]), r.pos, current.text_hash(r.text))
    return handles


def full_scan(directory):
    raw, mentions = [], []
    audit = norms.frozen(directory)
    serial = 0
    for cap, meta, docs in role_scan.pairs(directory, audit):
        serial += 2
        e, t = meta[EN], meta[TC]
        if e["type"] != "S":
            continue
        require(t["type"] == "S" and e["principal"] == t["principal"], "Inconsistent principal chapter")
        active = role_scan.active_pair(cap, meta, docs)
        en, tc = [extract_formula(docs[l], l) for l in hkel.LANGUAGES]
        raw.append([cap, e["principal"], e["version"][:10], int(active), *[v for pair in zip(en,tc) for v in pair]])
        if not active:
            continue
        left, right = [local_refs(norms.project(docs[l],meta[l],serial-i,l,True),l)
                       for l, i in [(EN,1),(TC,0)]]
        for key in sorted(left.keys() & right.keys()):
            if left[key][0] == right[key][0]:
                mentions.append([cap,key,left[key][1],right[key][1],left[key][0],left[key][2],right[key][2]])
    return raw, mentions


def destination(raw):
    return raw.partition("_")[0]


def section_census():
    """Dated, printed and XML main-section agreement, excluding flagged sections."""
    sections = defaultdict(set)
    blob = gzip.decompress(coverage_index.SECTIONS.read_bytes())
    require(hashlib.sha256(blob).hexdigest() == release.read(coverage_index.SUMMARY)["sections_uncompressed_sha256"],
            "Wrong section census")
    for row in csv.DictReader(io.StringIO(blob.decode("utf8")), delimiter="\t"):
        if row["caution"] == "0":
            sections[row["chapter"]].add(row["section"])
    return sections


def witnesses(nodes, heads):
    """Keep only unambiguous, printed, consecutive paths to a screened section.

    Coordinates are language-specific. A different or reused temporalId demotes
    the complete path (including descendants), without overwriting its label.
    """
    counts = Counter(r[3] for r in nodes if r[3])
    printed = Counter(r[6] for r in nodes if r[2] in scan.LEVELS and r[6] != "-")
    valid, paths = {}, {}
    for pos, parent, kind, key, _, scope, label, route in nodes:
        if (kind not in scan.LEVELS or route not in ELIGIBLE or scope != "operationalPath"
                or label == "-" or printed[label] != 1):
            continue
        ancestor, _, _ = label.rpartition("_")
        if kind == "section":
            if label not in heads:
                continue
            inherited = True
        elif not ancestor or parent not in valid or valid[parent][0] != ancestor:
            continue
        else:
            inherited = valid[parent][1]
        same = inherited and key == label and counts[key] == 1
        valid[pos] = label, same
        paths[label] = same
    return paths


def inspect_paths():
    heads = section_census()
    index = {}
    with gzip.open(norms.DATA, "rt", encoding="utf-8") as ns, gzip.open(provisions.DATA, "rt", encoding="utf-8") as ps:
        inv = coverage_index.inventories(ns, ps)
        for ed, edition, _ in coverage_index.editions():
            cap = edition["chapter"]
            le, en, _ = next(inv, (0,[],{}))
            te, tc, _ = next(inv, (0,[],{}))
            require((le, te) == (ed, ed+1), "Incomplete address evidence")
            if cap not in heads:
                continue
            left, right = witnesses(en,heads[cap]), witnesses(tc,heads[cap])
            for key in left.keys() & right.keys():
                index[cap+"/"+key] = "byBoth" if left[key] and right[key] else "byPrint"
        require(next(inv,None) is None,"Unexpected target edition")
    return heads, index


def path_check(evidence, label):
    heads, paths = evidence
    chapter, _, path = label.partition("/")
    if path.partition("_")[0] not in heads.get(chapter, ()):
        return "noSection"
    return paths.get(label, "sectionOnly")


def to_review(row, editions):
    if row["screened"] == "0":
        return "reviewSource"
    if row["en_count"] == row["tc_count"] == "0":
        return "noCaption"
    if row["en_count"] != "1" or row["tc_count"] != "1" or "-" in (row["en_label"], row["tc_label"]):
        return "reviewCaption"
    if row["en_label"] != row["tc_label"]:
        return "labelsDiffer"
    if "-" in (row["en_link"], row["tc_link"]):
        return "reviewLink"
    if not (destination(row["en_label"]) == row["en_link"] == row["tc_link"]):
        return "linkConflict"
    label = row["en_label"].split("/")[0]
    if label != row["parent"] or label not in editions or editions[label]["type"] != "O":
        return "reviewAuthority"
    if row["target"] == "noSection":
        return "reviewTarget"
    return "aligned"


def render(header, rows):
    return "".join("\t".join(map(str, fields))+"\n" for fields in [header, *rows])


def classify(raw, mentions, evidence):
    chapters = {r["chapter"]:r for _,r,_ in coverage_index.editions()}
    entries, refs, good = [], [], {}
    for row in raw:
        v = [*map(str,row), path_check(evidence,row[6]) if row[6] == row[7] else "noSection"]
        route = to_review(dict(zip(COLUMNS[:-1],v,strict=True)), chapters)
        entries.append(v + [route])
        if route == "aligned":
            good[v[0]] = v[1]
    for row in mentions:
        cap = row[0]
        base = good.get(cap)
        full = base+"/"+row[4] if base else "-"
        path = path_check(evidence,chapters[cap]["principal"] + "/" + row[4])
        route = "candidate" if base and path != "noSection" else "review"
        refs.append([*map(str,row), path, full, route])
    return render(COLUMNS,entries), render(REF_FIELDS,refs)

OLD, NEW = "/hk/cap171/s4A", "/hk/cap171A/s4A"
TEXT_DIGEST = {
    EN:"eaff23338d956a253f476fb04edc185376281999931bbacef10b1aa13e7f5a45",
    TC:"3e8f41a3588e5822a482137682a432dac5a3b851c23a8e54c8847ae512082c2e",
}


def trial(roots, lang):
    """Change exactly one href in an in-memory copy and compare entire parsed trees."""
    src = roots["171B"]
    formula, = src.findall("{*}main/{*}enactingFormula[@role='empoweringSection']")
    observed, = formula.findall("{*}ref")
    require(observed.attrib == {"href":OLD} and extract_formula(src, lang)[:3] ==
            [1,"171A/s4A","171/s4A"], "Caption or link changed")
    current_node = link_fixes.point(roots["171"], "s4A", lang)
    proposed_node = link_fixes.point(roots["171A"], "s4A_2", lang)
    require(("The Secretary may" if lang == EN else "局長可") in scan.inner(current_node),
            "Check principal section")
    require(("Director may specify by notice published in the Gazette" if lang == EN else
             "署長可為施行第(1)款而藉憲報刊登的公告指明") in scan.inner(proposed_node),
            "Check subsidiary provision")
    copy = deepcopy(src)
    node, = copy.findall("{*}main/{*}enactingFormula[@role='empoweringSection']/{*}ref")
    node.set("href", NEW)
    case = link_fixes.Case("171B","2013-04-25","","enactingFormula",
        ("Cap. 171 sub. leg. A, regulation 4A","第171章,附屬法例A,第4A條"),lang,OLD,NEW,
        "171A","2015-02-06","s4A_2",TEXT_DIGEST[lang])
    link_fixes.compare_trees(src, copy, observed, case)
    require(extract_formula(copy,lang)[:3] == [1,"171A/s4A","171A/s4A"], "Failed proposed edit")
    require(observed.get("href") == OLD, "Source was modified")


def starred(roots, lang):
    """A narrow, positive counterexample to the bare-number matcher."""
    section = link_fixes.point(roots["59"], "s6BA", lang)
    target, = section.findall("{*}subsection[@temporalId='s6BA_17']")
    number, = target.findall("{*}num")
    require(number.get("value") == "17" and scan.inner(number) == "*(17)"
            and target.get("status","operational") == "operational"
            and not scan.printed_path("subsection",target,"s6BA"), "Changed starred reference")
    note, = section.findall("{*}editorialNote")
    ref, = note.findall(".//{*}ref[@href='/hk/cap59AH']")
    notice = roots["59AH"]
    date = "1 May 2001" if lang == EN else "2001年5月1日"
    require(extract_formula(notice,lang)[:3] == [1,"59/s6BA_17","59/s6BA"]
            and scan.inner(ref) and date in scan.inner(note)
            and ("appoint a day" if lang == EN else "指定某日期") in scan.inner(target)
            and any(date in scan.inner(n) and "6BA(17)" in scan.inner(n)
                    for n in notice.findall("{*}main/{*}content")), "Check appointed date")


def verify_notice(directory):
    sources = norms.frozen(directory)
    editions = {(r["chapter"], r["language"]): r for r in
                release.checked_rows(release.EDITION.read_text(encoding="utf-8"))}
    for lang in (EN,TC):
        roots = {}
        for cap in ("171","171A","171B","59","59AH"):
            row = sources["chapters"][cap][lang]
            with zipfile.ZipFile(directory/"raw"/row["archive"]) as z:
                data = z.read(row["member"])
            edition = editions[cap,lang]
            require(row["sha256"] == edition["sha256"], "Raw audit and edition disagree")
            roots[cap] = link_fixes.validate_xml(data, edition)
        trial(roots,lang)
        starred(roots,lang)


def parse_table(text, names):
    records = csv.DictReader(io.StringIO(text), delimiter="\t")
    require(records.fieldnames == names, "Evidence columns changed")
    rows = list(records)
    require(all(None not in r and all(r.values()) for r in rows), "Missing or extra field")
    return rows


def validate(tab, refs, evidence=None):
    inventory = {r["chapter"]:(ed,r) for ed,r,_ in coverage_index.editions()}
    chapters = {k:x for k,(_,x) in inventory.items()}
    entries = parse_table(tab,COLUMNS)
    references = parse_table(refs,REF_FIELDS)
    expected = [c for c, r in chapters.items() if r["type"] == "S"]
    require([r["chapter"] for r in entries] == expected, "Missing, repeated or reordered subsidiary chapter")
    for r in entries:
        e = chapters[r["chapter"]]
        require(e["principal"] == r["parent"] and r["version"] == e["version"][:10], "Check version or parent")
        require(r["screened"] in ("1","0") and (r["screened"] == "0" or
                provisions_ok(e)), "Check source status")
        for prefix in ("en","tc"):
            count, label, link, digest = [r[prefix+"_"+k] for k in ("count","label","link","digest")]
            require(count in ("0","1","2") and re.fullmatch("[a-f0-9]{64}",digest), "Invalid caption count or hash")
            require(count == "1" or label == link == "-", "Used ambiguous caption")
            for key, pattern in [(label,norms.ALLOWED_KEY), (link,coverage_index.NUMBER)]:
                if key == "-":
                    continue
                chapter, path = key.split("/")
                require(ID.fullmatch(chapter) and pattern.fullmatch(path) and "@" not in path,
                        "Malformed printed or linked label")
        require(r["target"] in PATHS and r["route"] == to_review(r,chapters), "Inconsistent route")
    by_chapter = {r["chapter"]:r for r in entries}
    require(by_chapter["59AH"]["target"] == "sectionOnly" and
            by_chapter["59AH"]["en_label"] == by_chapter["59AH"]["tc_label"] == "59/s6BA_17",
            "Check starred example")
    seen, positions = set(), {}
    for r in references:
        cap = r["chapter"]
        ed, source = inventory[cap]
        k = (cap,r["address"])
        require(k not in seen and source["type"] == "S" and by_chapter[cap]["screened"] == "1",
                "Invalid source of a generic mention")
        seen.add(k)
        for key in ("address","provision"):
            require(norms.ALLOWED_KEY.fullmatch(r[key]) and "@" not in r[key], "Invalid printed mention")
        for index, label in enumerate(("en","tc")):
            pos = r[label+"_position"]
            require(re.fullmatch("[1-9][0-9]*", pos) and re.fullmatch("[a-f0-9]{64}", r[label+"_digest"]),
                    "Invalid mention coordinates")
            coordinates = str(ed+index)+"\t"+pos
            require(coordinates not in positions,"Duplicated mention position")
            positions[coordinates] = r["address"]
    with gzip.open(norms.DATA,"rt",encoding="utf-8") as src:
        for line in src:
            if "\tready\t" in line:
                e,p,k,_ = line.split("\t",3)
                requested = positions.pop(e+"\t"+p, None)
                require(requested in (None,k),"Mention at a different printed address")
    require(not positions,"Unknown or held mention position")
    replay = classify([[r[k] for k in COLUMNS[:-2]] for r in entries],
                      [[r[k] for k in REF_FIELDS[:-3]] for r in references],
                      evidence if evidence is not None else inspect_paths())
    require(replay == (tab,refs),"Target or screening results changed")
    exact, = [r for r in entries if r["chapter"] == "171B"]
    require(exact["route"] == "linkConflict" and exact["en_label"] == exact["tc_label"] == "171A/s4A"
            and exact["en_link"] == exact["tc_link"] == "171/s4A" and exact["target"] == "byBoth",
            "Check the bilingual authority contrast")
    return entries,references,chapters


def provisions_ok(e):
    return e["status"] == "InEffect" and e["status_code"] == "1" and e["pencil_marked"] == "false" and e["current"] == "true"


def report(tab, refs, entries, references):
    candidate = [r for r in references if r["route"] == "candidate"]
    return {"release":release.RELEASE, "credit":hkel.CREDIT, "subsidiary_entries":len(entries),
            "routes":dict(Counter(r["route"] for r in entries)), "generic_mentions":len(references),
            "chapters_with_mentions":len({r["chapter"] for r in references}), "offered":len(candidate),
            "offered_chapters":len({r["chapter"] for r in candidate}),
            "offered_with_child_path":sum("_" in r["provision"] for r in candidate),
            "offered_path_checks":dict(Counter(r["path_check"] for r in candidate)),
            "aligned_basis_checks":dict(Counter(r["target"] for r in entries if r["route"]=="aligned")),
            "starred_control":{"chapter":"59AH","power":"59/s6BA_17","printed":"*(17)",
                               "appointed_for":["s6BA_5","s6BA_7","s6BA_8"],"appointed_day":"2001-05-01"},
            "authority_sha256":current.text_hash(tab), "mentions_sha256":current.text_hash(refs),
            "proposed_notice_links":{"chapter":"171B", "version":"2013-04-25",
                "languages":[EN,TC],"before":OLD,"proposed":NEW,"role":"empoweringSection",
                "text_sha256":TEXT_DIGEST, "corroboration":"171A/s4A_2", "original_target_exists":True},
            "scope":"A candidate selects a chapter and preserves the printed child path. Verify legal power and target independently.",
            "legal_error_count":None}


def lean_address(value):
    if value == "-":
        return "none"
    a,b = value.split("/")
    return f'some ⟨"{a}", "{b}"⟩'


def bool_str(b):
    return "true" if b else "false"


def module(entries, references, chapters):
    groups = defaultdict(list)
    for r in references:
        groups[r["chapter"]].append(r)
    out = ["import HKLaw.Authority", "",
           "-- Generated by scripts/authority.py. Department of Justice via DATA.GOV.HK.",
           "-- HKSAR Government and providers retain rights. See docs/AUTHORITY.md.",
           "namespace HKLaw.Authority.Snapshot", "",
           "set_option maxRecDepth 12288", "set_option maxHeartbeats 10000000", ""]
    batches, anchors, total = [], {}, 0
    for start in range(0,len(entries),BLOCK):
        chunk = entries[start:start+BLOCK]
        name = f"batch{len(batches)+1:03d}"
        batches.append(name)
        covered = count = 0
        rows = []
        for pos,x in enumerate(chunk):
            cap,parent = x["chapter"],x["parent"]
            captions = [f'⟨{x[p+"_count"]}, {lean_address(x[p+"_label"])}, {lean_address(x[p+"_link"])}⟩'
                        for p in ("en","tc")]
            ordinary = chapters.get(parent,{}).get("type") == "O"
            entry = (f'⟨"{cap}", "{parent}", {bool_str(x["screened"]=="1")}, {", ".join(captions)}, '
                     f'{bool_str(ordinary)}, .{x["target"]}⟩')
            cases = []
            for m in groups[cap]:
                case = (f'⟨⟨"{cap}", "{m["address"]}"⟩, {m["en_position"]}, {m["tc_position"]}, '
                        f'"{m["provision"]}", .{m["path_check"]}⟩')
                candidate = lean_address(m["target"]) if m["route"]=="candidate" else "none"
                cases.append(f"({case}, {candidate})")
                covered += int(m["route"] == "candidate")
                count += 1
            rows.append(f'    ⟨{entry}, .{x["route"]}, ['+",\n     ".join(cases)+"]⟩")
            if cap in ("1007A","171B","151C","290A","59AH","514C"):
                anchors[cap] = f"({name}.rows[{pos}]?).getD default"
        total += covered
        out.extend([f"def {name} : Batch where", "  rows := [", ",\n".join(rows)+"]",
                    "  verified := by decide +kernel", f"  size := {len(rows)}",
                    f"  mentions := {count}", f"  candidates := {covered}",
                    "  count := by decide +kernel",""])
    out += ["def batches : List Batch := [" + ", ".join(batches) + "]","",
            "theorem totals :", f"    (batches.map Batch.size).sum = {len(entries)} ∧",
            f"    (batches.map Batch.mentions).sum = {len(references)} ∧",
            f"    (batches.map Batch.candidates).sum = {total} := by decide +kernel",""]
    for k in sorted(anchors):
        out.extend([f"def cap{k} : Checked := {anchors[k]}", ""])
    out.extend(["end HKLaw.Authority.Snapshot",""])
    return "\n".join(out)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--from", dest="source",type=Path)
    mode = p.add_mutually_exclusive_group(required=True)
    mode.add_argument("--write", action="store_true")
    mode.add_argument("--check", action="store_true")
    args = p.parse_args()
    if args.write and not args.source:
        p.error("--write requires --from DIRECTORY")
    evidence = inspect_paths()
    if args.source:
        verify_notice(args.source)
        tab, refs = classify(*full_scan(args.source), evidence)
    else:
        tab, refs = (p.read_text(encoding="utf8") for p in (DATA,CITES))
    entries, references, chapters = validate(tab,refs,evidence)
    result = report(tab,refs,entries,references)
    lean = module(entries,references,chapters)
    if args.write:
        for file, content in ((MODULE,lean),(DATA,tab),(CITES,refs)):
            current.save(file,content)
        current.write_json(REPORT,result)
    else:
        require(release.read(REPORT) == result and MODULE.read_text(encoding="utf8") == lean and
                DATA.read_text(encoding="utf8") == tab and CITES.read_text(encoding="utf8") == refs,
                "Dated authority outputs differ")
    print(f"{len(entries):,} subsidiary entries, {len(references):,} paired generic references, "
          f"{result['offered']:,} conditional parent chapter candidates.")


if __name__ == "__main__":
    try:
        main()
    except (KeyError,ValueError,OSError,zipfile.BadZipFile) as e:
        sys.exit(f"Authority check failed. {e}")
