#!/usr/bin/env python3
"""Rejoin selected bilingual HKLM lead-ins and flat lettered paragraphs under explicit readings."""
from __future__ import annotations

import argparse
from collections import Counter
import csv
from dataclasses import astuple, dataclass
import gzip
import hashlib
import io
import json
from pathlib import Path
import re
import sys
import zipfile

if __package__:
    from . import current, hkel, norms, provisions, release, role_scan, scan
else:
    import current
    import hkel
    import norms
    import provisions
    import release
    import role_scan
    import scan

ROOT = current.ROOT
TABLE = ROOT / "data/clause_lists_20261207.tsv"
RESULT = ROOT / "results/clause-lists.json"
LEAN = ROOT / "HKLaw/ClauseListsData.lean"
SHA256 = "d7589f5af9f827ca6c8deb97186036475b050659728e8e518f89eb53fd272c91"
EN, TC = hkel.LANGUAGES
require = release.require
LETTERS = "abcdefgh"
HEADER = ("chapter", "version", "printed", "positions_en", "positions_tc", "letters",
          "frame_en", "frame_tc", "link_en", "link_tc", "block_en_sha256", "block_tc_sha256")
ADDRESS = re.compile(r"s[0-9]+[A-Z]{0,5}(?:_[0-9]+[A-Z]{0,5})?")
LINKS = {EN: {"; and": "all", "; or": "any"}, TC: {";及": "all", ";或": "any"}}
FRAMES = {
    EN: {"must": "checklist", "shall": "checklist", "appliesIf": "applicability",
         "mayRefuseIf": "refusal", "offenceIf": "elements"},
    TC: {"xu": "checklist", "shiYong": "applicability", "keJuJue": "refusal",
         "keJuJueAny": "refusal", "jiShuFanZui": "elements"},
}
VETO = {
    EN: re.compile(r"\b(?:subject to|unless|except|save|only if|provided|despite|notwithstanding|"
                   r"penalt(?:y|ies)|liable|imprisonment|in the alternative|either|instead of)\b", re.I),
    TC: re.compile(r"除非|除外|但如|但凡|但若|規限|儘管|罰款|監禁|一經定罪|二者擇一|其中之一"),
}
SUBCLAUSE = {
    EN: re.compile(r"\b(?:if|where|unless|provided that|in lieu of)\b", re.I),
    TC: re.compile(r"如有|如該|如屬|如若|倘若|在此情況下|但須"),
}
OFFENCE = re.compile(r"A person commits an offence if(?: the person| he)?—")
REFUSAL = re.compile(r"The (?:Water Authority|Commissioner|Authority|Director|Commission) "
                     r"may refuse [^—,;]{2,120} if—")
REFUSAL_TC = re.compile(r"(?:如有(?:以下|下列|下述)(?:任何)?情況,則?|如屬以下情況,|在以下情況下,)"
                        r"(?:水務監督|監督|署長|處長|選管會)可拒絕[^,;。]{1,96}——")
APPLIES = re.compile(r"This (?:section|rule|regulation) applies if—")
APPLIES_TC = re.compile(r"(?:如(?:有|符合)(?:以下|下列)(?:所有)?情況,則?本條即?適用|"
                        r"在(?:以下|下列)情況下,本條適用|本條在(?:以下|下列)情況下適用|"
                        r"本條適用於以下情況)——")
CHECKLIST = re.compile(r"(?:A|An|The|Every|Any|Each|All) [^—,.;]{1,140} (must|shall)—")
CHECKLIST_TC = re.compile(r"[^,;。]{1,78}須——")
QUESTIONABLE_SUBJECT = {
    EN: re.compile(r"\b(?:not|no|if|may|must|shall|where|either|neither|nor|each of)\b", re.I),
    TC: re.compile(r"無須|毋須|不須|免須|非必須|不必須|不得|須否|是否|除非"),
}


def frame(lang, intro, tail):
    """A closing sentence is accepted only for the precise Chinese offence construction."""
    if not intro or VETO[lang].search(intro):
        return None
    if lang == EN:
        if tail:
            return None
        if APPLIES.fullmatch(intro):
            return "appliesIf"
        if REFUSAL.fullmatch(intro):
            return "mayRefuseIf"
        if OFFENCE.fullmatch(intro):
            return "offenceIf"
        if (m := CHECKLIST.fullmatch(intro)) and not QUESTIONABLE_SUBJECT[EN].search(intro[:m.start(1)]):
            return m[1]
    else:
        if tail:
            if (re.fullmatch(r"(?:任何人如?|如(?:任何人|某人)?)——", intro) and
                    re.fullmatch(r"則?(?:該人)?即屬犯罪。", tail)):
                return "jiShuFanZui"
            return None
        if APPLIES_TC.fullmatch(intro):
            return "shiYong"
        if REFUSAL_TC.fullmatch(intro):
            return "keJuJueAny" if "任何情況" in intro else "keJuJue"
        if CHECKLIST_TC.fullmatch(intro) and not QUESTIONABLE_SUBJECT[TC].search(intro):
            return "xu"
    return None


def classify(en, tc, connector_en, connector_tc):
    kind = FRAMES[EN].get(en)
    join = LINKS[EN].get(connector_en)
    if not kind or not join or kind != FRAMES[TC].get(tc) or join != LINKS[TC].get(connector_tc):
        return None
    if kind == "checklist" and join != "all" or kind == "refusal" and join != "any":
        return None
    return kind, join


def connector(lang, texts, trailing):
    """No guessing from missing punctuation. Only the penultimate item has a connector."""
    if not 2 <= len(texts) <= len(LETTERS):
        return None
    end = "." if lang == EN else "," if trailing else "。"
    if not texts[-1].endswith(end) or any(not x.endswith(";") for x in texts[:-2]):
        return None
    token = next((s for s in LINKS[lang] if texts[-2].endswith(s)), None)
    if not token:
        return None
    for i, text in enumerate(texts):
        if (text.count(";") != int(i < len(texts)-1) or
                VETO[lang].search(text) or SUBCLAUSE[lang].search(text)):
            return None
        stem = text.split(";")[0] if ";" in text else text[:-1]
        if not stem.strip() or "——" in stem or (lang == TC and "。" in stem):
            return None
        if lang == EN and (stem.endswith("—") or ". " in stem):
            return None
    return token


def usable(node, lang):
    return (node.get("status", "operational") == "operational" and
            node.get(hkel.XML+"lang", lang).lower() in scan.CONTEXT_LANG[lang])


def sequence(node):
    """Ignore only source annotations and layout whitespace around the specified children."""
    if (node.text or "").strip() or any((x.tail or "").strip() for x in node):
        return []
    return [hkel.local(x.tag) for x in node if hkel.local(x.tag) != "sourceNote"]


def inspect_node(node, lang):
    """Inspect one section or subsection and all its immediate paragraph children."""
    key = node.get("temporalId", "")
    kind = hkel.local(node.tag)
    if (not ADDRESS.fullmatch(key) or not usable(node, lang)
            or kind != ("subsection" if "_" in key else "section")):
        return None
    printed = scan.printed_path(kind, node, key.partition("_")[0])
    if printed != key:
        return None
    ps = node.findall("{*}paragraph")
    if not 2 <= len(ps) <= len(LETTERS):
        return None
    trailing = node.find("{*}continued")
    tags = sequence(node)
    if kind == "section" and tags[1:2] == ["heading"]:
        tags.pop(1)
    if tags != ["num", "leadIn", *(["paragraph"]*len(ps))] + (["continued"] if trailing is not None else []):
        return None
    blocks = [node.find("{*}leadIn")]
    for p, letter in zip(ps, LETTERS):
        expected = key + "_" + letter
        if (not usable(p, lang) or sequence(p) != ["num", "content"] or
                scan.printed_path("paragraph", p, key) != expected or p.get("temporalId") != expected):
            return None
        blocks.append(p.find("{*}content"))
    if trailing is not None:
        blocks.append(trailing)
    if not all(usable(el, lang) for el in blocks):
        return None
    lead = norms.body(blocks[0], lang)
    tail = norms.body(trailing, lang) if trailing is not None else ""
    if trailing is not None and not tail:
        return None
    shape = frame(lang, lead, tail)
    if not shape:
        return None
    texts = [norms.body(e, lang) for e in blocks[1:1+len(ps)]]
    token = connector(lang, texts, bool(tail))
    if not token:
        return None
    if "所有情況" in lead and LINKS[lang][token] != "all":
        return None
    material = json.dumps([lead, texts, tail], ensure_ascii=False, separators=(",", ":"))
    return shape, token, current.text_hash(material), [node, *ps]


def inspect(root, lang, wanted=None):
    """Exclude section notes, nested Orders and subordinate clauses with their own caput."""
    hits = {}
    seen = Counter(n.get("temporalId") for n in root.iterfind("{*}main//*[@temporalId]"))
    for sec in root.iterfind("{*}main//{*}section"):
        key = sec.get("temporalId", "")
        if (not scan.SECTION.fullmatch(key) or sec.get("status") != "operational"
                or seen[key] != 1 or scan.printed_path("section", sec, "") != key
                or sec.find(".//{*}editorialNote") is not None or sec.find(".//{*}commencementNote") is not None
                or sec.find("{*}proviso") is not None or sec.find("{*}continued") is not None):
            continue
        if sec.find("{*}leadIn") is not None:
            candidates = [sec]
        else:
            candidates = sec.findall("{*}subsection")
        for node in candidates:
            name = node.get("temporalId", "")
            if ((wanted is not None and name not in wanted) or name.partition("_")[0] != key
                    or node.find("{*}leadIn") is None):
                continue
            hit = inspect_node(node, lang)
            if hit and all(seen[x.get("temporalId")] == 1 for x in hit[3]):
                hits[name] = hit
    return hits


@dataclass(frozen=True)
class Record:
    chapter: str
    version: str
    printed: str
    positions_en: str
    positions_tc: str
    letters: str
    en: str
    tc: str
    link_en: str
    link_tc: str
    digest_en: str
    digest_tc: str

    @property
    def model(self):
        return classify(self.en, self.tc, self.link_en, self.link_tc)


def extract(directory):
    rows = []
    audit = norms.frozen(directory)
    for i, (cap, records, roots) in enumerate(role_scan.pairs(directory, audit)):
        if not role_scan.active_pair(cap, records, roots):
            continue
        left = inspect(roots[EN], EN)
        if not left:
            continue
        right = inspect(roots[TC], TC, left)
        if not right:
            continue
        # Distinct from printed labels. Confirm the actual hierarchy positions
        # assigned to every parent and item are those of eligible fragments.
        coords = {}
        for side, lang in enumerate(hkel.LANGUAGES, 1):
            ed = 2*i+side
            projection = norms.project(roots[lang], records[lang], ed, lang, True)
            coords[lang] = {n: str(r.pos) for (n, fields), r in zip(
                provisions.walk(roots[lang], records[lang], ed), projection, strict=True)
                if r.route == "fragment" and r.key == n.get("temporalId")
                and fields[6] == "operationalPath"}
        for key, (en, a, digest, nodes) in left.items():
            if key not in right:
                continue
            tc, b, other, translated = right[key]
            if (not classify(en, tc, a, b) or len(nodes) != len(translated)
                    or any(n not in coords[EN] for n in nodes)
                    or any(n not in coords[TC] for n in translated)):
                continue
            rows.append(Record(cap, records[EN]["version"][:10], key,
                               ",".join(coords[EN][n] for n in nodes),
                               ",".join(coords[TC][n] for n in translated), LETTERS[:len(nodes)-1],
                               en, tc, a, b, digest, other))
    return rows


def render(rows):
    f = io.StringIO(newline="")
    writer = csv.writer(f, dialect="excel-tab", lineterminator="\n")
    writer.writerow(HEADER)
    writer.writerows(map(astuple, rows))
    return f.getvalue()


def decode(text):
    reader = csv.reader(io.StringIO(text), dialect="excel-tab", strict=True)
    require(tuple(next(reader, [])) == HEADER, "Bad clause-list header")
    rows = [Record(*fields) for fields in reader]
    require(render(rows) == text, "Noncanonical clause-list projection")
    return rows


def editions():
    meta = release.read(release.SOURCES)
    require(meta["release"] == release.RELEASE == current.release_id(meta["sources"]) and
            current.file_hash(release.EDITION) == meta["editions_sha256"], "Changed edition index")
    source = release.checked_rows(release.EDITION.read_text(encoding="utf-8"))
    return {(s["chapter"], s["language"]): (i, s) for i, s in enumerate(source, 1)}


def validate(rows, index):
    """Require disjoint, increasing positions and one complete letter range on each side."""
    keys, wanted = set(), {}
    for r in rows:
        unique = r.chapter, r.printed
        require(re.fullmatch(r"[0-9]{1,4}[A-Z]{0,2}", r.chapter) and ADDRESS.fullmatch(r.printed)
                and re.fullmatch(r"[0-9]{4}-[0-9]{2}-[0-9]{2}", r.version)
                and unique not in keys and r.model and 2 <= len(r.letters) <= len(LETTERS)
                and LETTERS.startswith(r.letters), f"Bad clause evidence at {unique}")
        keys.add(unique)
        for lang, pos, digest in ((EN, r.positions_en, r.digest_en), (TC, r.positions_tc, r.digest_tc)):
            serial, ed = index[r.chapter, lang]
            require(ed["version"][:10] == r.version and ed["type"] in {"O", "S"}
                    and provisions.initial(ed) != "checkEdition" and re.fullmatch("[0-9a-f]{64}", digest)
                    and re.fullmatch(r"[1-9][0-9]*(?:,[1-9][0-9]*){2,8}", pos), f"Bad edition at {unique}")
            nums = list(map(int, pos.split(",")))
            require(nums == sorted(set(nums)) and len(nums) == len(r.letters)+1,
                    f"Unexpected paragraph positions at {unique}")
            paths = [r.printed] + [r.printed + "_" + letter for letter in r.letters]
            for i, (k, n) in enumerate(zip(paths, nums, strict=True)):
                point = serial, n
                require(point not in wanted, "Parent or item reused")
                wanted[point] = (k, nums[0] if i else None)
    return wanted


def crosswalk(wanted):
    """Check every selected coordinate against both complete, pinned ledgers."""
    nh, ph = hashlib.sha256(), hashlib.sha256()
    hit = set()
    with gzip.open(norms.DATA, "rb") as ns, gzip.open(provisions.DATA, "rb") as ps:
        for line, record in zip(ns, ps, strict=True):
            nh.update(line)
            ph.update(record)
            if b"\tfragment\t" not in line:
                continue
            ed, pos, _ = line.split(b"\t", 2)
            loc = int(ed), int(pos)
            if loc not in wanted:
                continue
            _, row = norms.decode(line.decode("utf-8"))
            serial, n, parent, kind, key, mark, scope = record.decode("utf-8").rstrip("\n").split("\t")
            path, leader = wanted[loc]
            require(loc not in hit and (int(serial), int(n)) == loc and row.route == "fragment"
                    and row.key == key == path and scope == "operationalPath" and mark in {"-", "operational"}
                    and ((leader is None and kind in {"section", "subsection"})
                         or (leader is not None and kind == "paragraph" and int(parent) == leader)),
                    f"Unexpected hierarchy at {loc}")
            hit.add(loc)
    require(hit == wanted.keys(), "A selected paragraph is no longer an eligible fragment")
    require(nh.hexdigest() == release.read(norms.REPORT)["uncompressed_sha256"] and
            ph.hexdigest() == release.read(provisions.RESULT)["uncompressed_sha256"], "Ledger changed")


def summary(rows):
    return {
        "release": release.RELEASE, "credit": hkel.CREDIT,
        "projection_sha256": current.text_hash(render(rows)),
        "editions_sha256": current.file_hash(release.EDITION),
        "paired_lists": len(rows), "chapters": len({r.chapter for r in rows}),
        "paired_items": sum(len(r.letters) for r in rows),
        "items_per_list": Counter(str(len(r.letters)) for r in rows),
        "frames": Counter(r.model[0] for r in rows), "links": Counter(r.model[1] for r in rows),
        "by_reading": Counter("/".join(r.model) for r in rows),
        "unit": "One bilingual parent with a flat list. Each paragraph is an opaque fact.",
        "legal_completeness": None,
    }


def lookup(directory, index, rows, chapter, key):
    """Reconstruct all items from the verified local bytes without publishing paragraphs."""
    hits = [r for r in rows if r.chapter == chapter and r.printed == key]
    require(len(hits) == 1, "No selected list at this address")
    selected, = hits
    audit = norms.frozen(directory)
    material = []
    for lang, digest in ((EN, selected.digest_en), (TC, selected.digest_tc)):
        info = audit["chapters"][chapter][lang]
        with zipfile.ZipFile(directory / "raw" / info["archive"]) as z:
            with z.open(info["member"]) as stream:
                blob = stream.read(hkel.MAX_XML+1)
        require(hashlib.sha256(blob).hexdigest() == info["sha256"] == index[chapter, lang][1]["sha256"],
                "Unexpected XML digest")
        root = hkel.parse_xml(blob, info["filename"])
        _, _, observed, nodes = inspect(root, lang, {key})[key]
        require(digest == observed, f"Changed {lang} list")
        top, *paragraphs = nodes
        material.append((lang, norms.body(top.find("{*}leadIn"), lang)))
        for letter, p in zip(selected.letters, paragraphs, strict=True):
            material.append(("("+letter+")", norms.body(p.find("{*}content"), lang)))
        tail = top.find("{*}continued")
        if tail is not None:
            material.append(("+", norms.body(tail, lang)))
    print(hkel.CREDIT)
    print(f"Chapter {chapter} · {selected.version} · {key} · {'/'.join(selected.model)}")
    for label, text in material:
        print(label, text)
    print("Check the complete law, context, exceptions and interpretation before supplying facts.")


EXAMPLES = """-- The assumptions below are local to these examples. In particular, no case-specific
-- exception or interpretation has been determined by the XML scan.
private def assumeReviewed (r : Row) (items : List (Char × Bool)) : Review where
  source := some r.loc
  caseKey := "example"
  versionAndAuthority := some true
  readingConfirmed := some true
  sharedConditions := some true
  exceptionApplies := some false
  inclusiveAlternatives := some true
  items := items

-- Cap. 10 s. 60K(3). The complete exhibit and verification requirements.
theorem affidavit_contents :
    evaluate cap10_s60K_3 (assumeReviewed cap10_s60K_3 [('a',true)]) = .unknown ∧
    evaluate cap10_s60K_3 (assumeReviewed cap10_s60K_3 [('b',false)]) = .checklistMissed ∧
    evaluate cap10_s60K_3 (assumeReviewed cap10_s60K_3 [('b',true),('a',true)]) = .checklistMet ∧
    evaluate cap10_s60K_3 (assumeReviewed cap10_s60K_3 [('a',true),('a',false)]) = .unknown ∧
    evaluate cap10_s60K_3 (assumeReviewed cap10_s60K_3 [('c',false)]) = .unknown := by decide +kernel

-- Cap. 610 s. 10(2). A refusal is discretionary, and the surrounding section matters.
theorem refusal_is_conditional :
    evaluate cap610_s10_2 (assumeReviewed cap610_s10_2 [('a',false)]) = .unknown ∧
    evaluate cap610_s10_2 (assumeReviewed cap610_s10_2 [('b',true)]) = .mayRefuse ∧
    evaluate cap610_s10_2 (assumeReviewed cap610_s10_2 [('a',false),('b',false)]) = .notTriggered ∧
    evaluate cap610_s10_2 { assumeReviewed cap610_s10_2 [('a',true)] with
      inclusiveAlternatives := none } = .unknown ∧
    evaluate cap610_s10_2 { assumeReviewed cap610_s10_2 [('a',true)] with
      exceptionApplies := some true } = .excepted := by decide +kernel

-- Cap. 228 s. 7(2). (a) addresses the publication, (b) includes a mental element.
theorem publication_alone_insufficient :
    evaluate cap228_s7_2 (assumeReviewed cap228_s7_2 [('a',true)]) = .unknown ∧
    evaluate cap228_s7_2 (assumeReviewed cap228_s7_2 [('a',true),('b',false)]) = .notTriggered ∧
    evaluate cap228_s7_2 (assumeReviewed cap228_s7_2 [('a',true),('b',true)]) = .elements ∧
    evaluate cap228_s7_2 (assumeReviewed cap610_s10_2 [('a',true),('b',true)]) = .unknown := by decide +kernel

-- Cap. 106AG s. 7(1). Only the relevant successful connected bidders and their spectrum
-- count. Use one exact common unit for the total and cap. The third fact includes the
-- correct bidders, Authority, further auction and compliance with the specified terms.
def spectrum (r : Review) (connectedSuccessful total cap : Option Nat)
    (furtherAuctionAsSpecified : Option Bool) : Outcome :=
  let a := connectedSuccessful.map (fun n => decide (2 ≤ n))
  let b := total.bind fun t => cap.map (fun limit => decide (limit < t))
  let facts := [('a',a), ('b',b), ('c',furtherAuctionAsSpecified)]
  evaluate cap106AG_s7_1 { r with
    items := facts.filterMap (fun (k, v) => v.map (fun result => (k, result))) }

theorem spectrum_iff (n total limit : Nat) (again : Bool) :
    spectrum (assumeReviewed cap106AG_s7_1 []) (some n) (some total) (some limit) (some again)
      = .applies ↔ 2 ≤ n ∧ limit < total ∧ again = true := by
  unfold spectrum
  cases again <;> by_cases hn : 2 ≤ n <;> by_cases ht : limit < total <;>
    simp [hn, ht] <;> decide +kernel

theorem spectrum_boundaries :
    let r := assumeReviewed cap106AG_s7_1 []
    spectrum r (some 2) (some 21) (some 20) (some true) = .applies ∧
    spectrum r (some 2) (some 20) (some 20) none = .notTriggered ∧
    spectrum r (some 1) none none none = .notTriggered ∧
    spectrum r (some 2) (some 21) (some 20) none = .unknown ∧
    spectrum r (some 2) (some 21) none (some true) = .unknown ∧
    spectrum {} (some 2) (some 21) (some 20) (some true) = .unknown := by decide +kernel"""


def lean(rows):
    out = ["import HKLaw.ClauseLists", "",
           "-- Generated from the paired fragments by scripts/clause_lists.py.",
           "-- Department of Justice, HKeL via DATA.GOV.HK. Source rights remain with the providers.",
           "namespace HKLaw.ClauseLists.Snapshot", "",
           "set_option maxRecDepth 8192", "set_option maxHeartbeats 8000000", ""]
    names = []
    for r in rows:
        name = "cap" + r.chapter + "_" + r.printed
        names.append(name)
        kind, link = r.model
        out += [f'def {name} : Row :=',
                f'  ⟨⟨"{r.chapter}", "{r.version}", "{r.printed}"⟩, '
                f'[{r.positions_en}], [{r.positions_tc}],',
                f'   .{r.en}, .{r.tc}, "{r.link_en}", "{r.link_tc}"⟩',
                f'theorem {name}_reading : {name}.reading = some ⟨.{kind}, .{link}⟩ := by decide +kernel', ""]
    out += ["def rows : List Row := [",
            ",\n".join("  " + ", ".join(names[i:i+5]) for i in range(0, len(names), 5)) + "]", "",
            "theorem totals :",
            f"    rows.length = {len(rows)} ∧ (rows.map (fun r => r.letters.length)).sum = "
            f"{sum(len(r.letters) for r in rows)} := by decide +kernel", "",
            "def lookup (chapter path : String) : Option Row :=",
            "  match rows.filter (fun r => r.loc.chapter == chapter && r.loc.printed == path) with",
            "  | [r] => some r", "  | _ => none", "",
            EXAMPLES, "", "end HKLaw.ClauseLists.Snapshot", ""]
    return "\n".join(out)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--from", dest="directory", type=Path, help="Dated archive containing raw/ and complete/")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--check", action="store_true", help="Compare outputs without writing")
    mode.add_argument("--lookup", nargs=2, metavar=("CHAPTER", "ADDRESS"), help="Display the source list locally")
    args = parser.parse_args(argv)
    if not args.directory and not args.check:
        parser.error("Use --from DIRECTORY for generation or lookup, or --check for the offline check")
    try:
        index = editions()
        replay = args.directory and not args.lookup
        rows = extract(args.directory) if replay else decode(TABLE.read_bytes().decode("utf-8"))
        wanted = validate(rows, index)
        report = summary(rows)
        require(report["projection_sha256"] == SHA256, "Revisit changed list projection")
        crosswalk(wanted)
        if args.lookup:
            lookup(args.directory, index, rows, *args.lookup)
            return 0
        for path, text in ((TABLE, render(rows)), (RESULT, release.dumps(report)), (LEAN, lean(rows))):
            if args.check:
                require(path.read_bytes() == text.encode("utf-8"), f"Stale file {path.name}")
            else:
                path.write_bytes(text.encode("utf-8"))
        source = "verified XML" if replay else "frozen evidence"
        print(f"Clause lists from {source} · {len(rows)} bilingual parents · "
              f"{report['paired_items']:,} lettered items · {report['chapters']} chapters")
    except (OSError, ValueError, KeyError, TypeError, csv.Error, zipfile.BadZipFile) as error:
        print(f"Clause list check failed: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
