#!/usr/bin/env python3
"""Recover paired definition keys, opening words, scope and numbered limbs from dated HKLM."""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
import csv
import gzip
import io
from pathlib import Path
import re
import sys
from typing import NamedTuple
import zipfile

if __package__:
    from . import current, hkel, norms, provisions, release, renumbering, role_scan, scan
else:
    import current
    import hkel
    import norms
    import provisions
    import release
    import renumbering
    import role_scan
    import scan

ROOT = current.ROOT
EN, TC = hkel.LANGUAGES
require = release.require
TABLE = ROOT / "data/definition_scope_20261207.tsv"
RESULT = ROOT / "results/definition-scope.json"
LEAN = ROOT / "HKLaw/DefinitionScopeData.lean"
SHA256 = "3d0e512bec937ca75f583073998986f224231c6f067648d14f824b8418a687c1"
KINDS = scan.LEVELS | {"part", "division", "subdivision"}
ANNOTATIONS = {"sourceNote", "referenceNote", "editorialNote", "commencementNote"}
SKIPPED = ANNOTATIONS | {"num", "term", "heading"}
EN_WHOLE = re.compile(
    r"this (?:Ordinance|Regulation|Order|By-?law|Rule|Notice|Resolution|Declaration|Code|Instrument|"
    r"Scheme|Designation|Determination|Direction|Proclamation|Statement)|these (?:[Rr]egulations|[Rr]ules|"
    r"[Bb]y-?laws|[Oo]rders|[Dd]irections|[Ss]tatutes|[Rr]esolutions)")
TC_WHOLE = re.compile(r"本(?:條例|規例|規則|命令|附例|公告|決議|決議案|聲明|守則|文書|計劃|指定|決定|指示|宣言|規程)")
UNITS = {
    EN: {"this Part": "part", "this Division": "division", "this Subdivision": "subdivision",
         "this section": "section", "this rule": "section", "this regulation": "section",
         "this bylaw": "section", "this by-law": "section", "this subsection": "subsection",
         "this subrule": "subsection", "this subregulation": "subsection",
         "this paragraph": "paragraph", "this Schedule": "schedule"},
    TC: {"本部": "part", "本分部": "division", "本次分部": "subdivision", "本條": "section",
         "本款": "subsection", "本條規則": "section", "本段": "paragraph", "本附表": "schedule"},
}
PREFACES = {
    EN: re.compile(r"(?:In|For the purposes? of) (.+)"),
    TC: re.compile(r"(?:在(.+?)[中內]|就(.+?)而言|為施行(.+))"),
}
SUBS = {EN: re.compile(r"(?:subsection|subrule|subregulation) ?\(([0-9]+[A-Z]*)\)"),
        TC: re.compile(r"第\(([0-9]+[A-Z]*)\)款")}
QUALIFY = {
    EN: (("specialContext", r",? unless otherwise defined or excluded or the context otherwise requires"),
         ("subjectContext", r",? unless the (?:subject or context|context or subject(?:-matter)?) otherwise requires"),
         ("context", r",? (?:unless|except wh(?:en|ere)) the context (?:otherwise requires|requires otherwise)")),
    TC: (("specialContext", r",?除另予界定、另被豁除或文意另有所指外"),
         ("subjectContext", r",?除(?:所述事項或文意|所規定事項或文意|所述標的或文意|文意或所述事項|文意或標的事項)另有所指外"),
         ("context", r",?除(?:非)?文意另有(?:所指|規定)外")),
}
TAIL = {
    EN: re.compile(r",? the following (?:expressions|words and expressions|terms) (?:have|shall have) "
                   r"(?:the following meanings(?: respectively)?|the meanings hereby respectively assigned to them, namely)$"),
    TC: re.compile(r",?(?:下述|下列|以下)(?:各|的)?(?:詞句|字詞|詞語|詞|字及詞句)(?:分別)?"
                   r"(?:有|具有|具)(?:(?:下述|下列|以下)(?:的)?涵義|現分別給予它們的涵義,即)$"),
}
OPERATORS = {
    EN: re.compile(r"\b(?:(?P<excludes>does not include|do not include|excludes?)|"
                   r"(?P<means>means?)|(?P<includes>includes?))\b", re.I),
    TC: re.compile(r"(?P<excludes>不包括)|(?P<includes>包括)|(?P<means>指(?!明|示|定|令|出|引|控|稱|標|數|揮|向|派|導|認))"),
}


def clean(node, lang, stop_at_list=False):
    """Normalized operative words before any nested list. Exclude headwords and notes."""
    parts = []

    def visit(n):
        parts.append(n.text or "")
        for child in n:
            tag = hkel.local(child.tag)
            if stop_at_list and tag in scan.LEVELS | {"continued", "proviso"}:
                return False
            if tag in SKIPPED:
                parts.append(" ")
            elif not visit(child):
                return False
            parts.append(child.tail or "")
        return True

    visit(node)
    text = scan.normal("".join(parts))
    return text if lang == EN else text.replace(" ", "")


def frame(text, lang, locations):
    """Recognize only a complete supported frame, never its leading fragment."""
    body = TAIL[lang].sub("", text.strip().rstrip(" —–-:,。")).rstrip(" ,")
    qualifier = "plain"
    for code, expr in QUALIFY[lang]:
        if m := re.search(expr + "$", body):
            qualifier = code
            body = body[:m.start()].rstrip(" ,")
            break
    if not (match := PREFACES[lang].fullmatch(body)):
        return "unread", "-", qualifier
    which = next(value for value in match.groups() if value)
    if (EN_WHOLE if lang == EN else TC_WHOLE).fullmatch(which):
        return "instrument", "-", qualifier
    if m := SUBS[lang].fullmatch(which):
        head = locations.get("section")
        return "subsection", head + "_" + m[1] if head else "-", qualifier
    unit = UNITS[lang].get(which, "unread")
    return unit, locations.get(unit) or "-", qualifier


def operator(text, lang):
    if lang == EN and re.search(r"\b(?:shall|must|may|will|would) not (?:include|mean)\b", text, re.I):
        return "unread"
    operators = [m.lastgroup for m in OPERATORS[lang].finditer(text)]
    if len(operators) == 1:
        restricted = r"\b(?:includes? only|only includes?)\b" if lang == EN else r"(?:只|僅)包括"
        if operators == ["includes"] and re.search(restricted, text, re.I):
            return "includesOnly"
        return operators[0]
    if not operators:
        return "unread"
    exclusion = (r"\bbut (?:does not include|do not include|excludes?)\b" if lang == EN else r"但不包括")
    if operators[-1] == "excludes" and re.search(exclusion, text, re.I):
        if operators == ["includes", "excludes"]:
            return "includesExcept"
        # A parenthetic example introduced by 包括 can occur inside the core
        # criterion, as in the definition of wages in Cap. 57 s. 2(1).
        if operators == ["means", "excludes"] or (lang == TC and operators == ["means", "includes", "excludes"]
                and re.search(r"\(包括[^()]+\)", text)):
            return "meansExcept"
    if operators == ["means", "includes"] and re.search(
            r"\band includes?\b" if lang == EN else r"(?:並|及|亦)包括", text, re.I):
        return "meansPlus"
    return "unread"


def alternatives(node, lang):
    """Check printed limb order and the final connector without reading it as a verdict."""
    children = [n for n in node if hkel.local(n.tag) in scan.LEVELS]
    if not children:
        return "single", 0, "-"
    labels = []
    joins = []
    nested = any(hkel.local(c.tag) in {"continued", "proviso"} for c in node)
    for child in children:
        key = scan.printed_path(hkel.local(child.tag), child, "x")
        labels.append(key.removeprefix("x_") or "-")
        nested |= any(hkel.local(c.tag) in scan.LEVELS for c in child.iter() if c is not child)
        text = clean(child, lang).strip()
        en = re.search(r"[,;]\s*(and|or)\s*$", text, re.I)
        tc = re.search(r"[,;、](及|和|或|以及|或是)$", text)
        if lang == EN and en:
            joins.append(en[1].lower())
        elif lang == TC and tc:
            joins.append("or" if tc[1].startswith("或") else "and")
        else:
            joins.append("-")
    mode = "listed"
    if len(labels) >= 2 and not nested and not set(labels).intersection({"-"}) and len(set(labels)) == len(labels):
        last = joins[-2]
        if last in {"and", "or"} and joins[-1] == "-" and set(joins[:-2]) <= {"-", last}:
            mode = "every" if last == "and" else "anyOne"
    return mode, len(labels), current.text_hash(" ".join(labels))[:16]


class Observation(NamedTuple):
    pos: int
    unit: str
    anchor: str
    qualifier: str
    operator: str
    mode: str
    count: int
    labels: str
    origin: str
    baseline: str


class Pair(NamedTuple):
    chapter: str
    address: str
    term: str
    en: Observation
    tc: Observation


HEADER = ("chapter", "address", "term",
          *(f"{field}_{lang}" for lang in ("en", "tc") for field in Observation._fields))


def structure(root, meta, serial, lang, rows, labels):
    """Reuse Norms' numbered-source eligibility and extend def_key to a single lead-in."""
    path = [None]
    index = defaultdict(list)
    observed, printed, ids, sections = [], Counter(), Counter(), Counter()
    for node, fields in provisions.walk(root, meta, serial):
        _, ordinal, parent, tag, key, _, scope = fields
        pos = int(ordinal)
        record = rows[pos - 1]
        owner = path[int(parent)]
        where = owner[1] if owner else {}
        if tag in KINDS:
            actual = key
            if tag in scan.LEVELS:
                actual = scan.printed_path(tag, node, owner[2] if owner else "")
                if tag == "section" and owner is not None and hkel.local(owner[0].tag) in norms.MAIN_PARENTS:
                    sections[key] += 1
                if actual and (record.key != "-" or record.route == "duplicate"):
                    printed[actual] += 1
            elif actual:
                ids[tag, actual] += 1
            where = {**where, tag: actual}
        else:
            actual = owner[2] if owner else ""
        path.append((node, where, actual))
        if (tag != "def" or record.route not in {"ready", "fragment", "duplicate"} or
                owner is None or scope != "operationalPath"):
            continue
        head = owner[2]
        if not head or record.key.partition("@")[0] != head:
            continue
        terms = norms.def_key(node, lang)
        origin = record.route
        if terms is None:
            leads = node.findall("{*}leadIn")
            if len(leads) != 1 or node.findall("{*}term") or not (terms := norms.def_key(leads[0], lang)):
                continue
            origin = "lead"
        term = current.text_hash(terms)[:24]
        ident = f"{head}@{term}"
        require((origin == "lead" or record.key == ident) and labels.setdefault(ident, terms) == terms,
                "Term key changed or collided")
        leads = owner[0].findall("{*}leadIn")
        text = clean(leads[0], lang) if len(leads) == 1 else ""
        bounds = frame(text, lang, where)
        if bounds[0] == "instrument":
            # "This Ordinance" inside a subsidiary text cannot simply mean the subsidiary file.
            ordinance = ("this Ordinance" if lang == EN else "本條例") in text
            if meta["type"] != ("O" if ordinance else "S"):
                bounds = "ordinanceWord" if ordinance else "unread", "-", bounds[2]
        if meta["type"] == "O" and meta["principal"] == "1" and head == "s3" and not leads:
            bounds = "general", "-", "plain"
        safe = True
        for desc in node.iter():
            kind = hkel.local(desc.tag)
            if kind in ANNOTATIONS:
                continue
            if (desc.get("status", "operational") != "operational" or kind in
                    {"quotedStructure", "quotedText", "amendingFormula", "action", "table", "proviso",
                     "statutoryNote", "foreignText"} or (kind != "term" and
                     desc.get(hkel.XML + "lang", lang).lower() not in scan.CONTEXT_LANG[lang])):
                safe = False
        op = operator(clean(node, lang, stop_at_list=True), lang) if safe else "unread"
        mode, size, sig = alternatives(node, lang)
        if mode == "single" and origin != "ready":
            op = "unread"
        observed.append((head, term, Observation(pos, *bounds, op, mode, size, sig, origin, record.form)))
    for head, term, value in observed:
        if sections[head.partition("_")[0]] != 1 or not all(printed[k] == 1 for k in norms.ancestors(head)):
            continue
        if ((value.unit in scan.LEVELS and printed[value.anchor] != 1) or
                (value.unit in {"part", "division", "subdivision"} and ids[value.unit, value.anchor] != 1)):
            value = value._replace(anchor="-")
        index[head, term].append(value)
    return index


def extract(directory):
    results = []
    for i, (cap, meta, docs) in enumerate(role_scan.pairs(directory, norms.frozen(directory))):
        if not role_scan.active_pair(cap, meta, docs):
            continue
        labels, aligned = {}, []
        for j, lang in enumerate(hkel.LANGUAGES):
            serial = 2 * i + j + 1
            rows = norms.project(docs[lang], meta[lang], serial, lang, True, labels=labels)
            aligned.append(structure(docs[lang], meta[lang], serial, lang, rows, labels))
        en, tc = aligned
        for key in sorted(en.keys() & tc.keys()):
            if len(en[key]) == len(tc[key]) == 1:
                results.append(Pair(cap, *key, en[key][0], tc[key][0]))
    return results


def render(pairs):
    buffer = io.StringIO(newline="")
    writer = csv.writer(buffer, dialect="excel-tab", lineterminator="\n")
    writer.writerow(HEADER)
    for row in pairs:
        writer.writerow([*row[:3], *row.en, *row.tc])
    return buffer.getvalue()


def decode(text):
    reader = csv.reader(io.StringIO(text), dialect="excel-tab", strict=True)
    require(tuple(next(reader, [])) == HEADER, "Unexpected definition columns")
    rows = []

    def obs(values):
        return Observation(int(values[0]), *values[1:6], int(values[6]), *values[7:])

    for row in reader:
        require(len(row) == len(HEADER), "Missing definition evidence")
        rows.append(Pair(*row[:3], obs(row[3:13]), obs(row[13:])))
    require(render(rows) == text, "Noncanonical definition table")
    return rows


def route(d):
    """Mirror Evidence.route. Lean independently checks totals and selected decisions."""
    a, b = d.en, d.tc
    if "unread" in (a.unit, b.unit):
        return "reviewScope"
    if a.unit != b.unit:
        return "differentScope"
    if a.qualifier != b.qualifier:
        return "differentQualifier"
    if a.unit in {"schedule", "ordinanceWord"}:
        return "reviewScope"
    if a.anchor != b.anchor or (a.unit not in {"general", "instrument"} and a.anchor in {"", "-"}):
        return "reviewAnchor"
    if "unread" in (a.operator, b.operator):
        return "reviewForm"
    if a.operator != b.operator:
        return "differentForm"
    if (a.mode, a.count, a.labels) != (b.mode, b.count, b.labels):
        return "differentList"
    if a.mode == "listed" or (a.count != 0 if a.mode == "single" else a.count < 2):
        return "reviewList"
    return "candidate"


CONTROLS = {
    ("480", "s56A_2", "f602d66677e40cf8fa5630f4"): ("section", "instrument"),
    ("480", "s56A_2", "9a683eb487c62589f3dd4b41"): ("section", "instrument"),
    ("514", "s159_1", "02364d737f16a10a03f12455"): ("part", "schedule"),
    ("622", "s625", "b6ee40dc6176814a6189f02a"): ("division", "part"),
    ("653", "s53_2", "ca806c0c8181de85a5400b14"): ("section", "instrument"),
}


def baseline(row):
    return (row.en.origin == row.tc.origin == "ready" and row.en.baseline == row.tc.baseline != "-")


def compare_norms(rows):
    """Verify all positions against the frozen Norms stream, including every original ready pair."""
    editions = renumbering.pinned()
    serials = {pair: n for n, pair in enumerate(editions, 1)}
    targets, controls = {}, dict(CONTROLS)
    ready = set()
    for d in rows:
        addr = d.address + "@" + d.term
        if d[:3] in controls:
            require((d.en.unit, d.tc.unit) == controls.pop(d[:3]) and route(d) == "differentScope",
                    f"Missing scope control at {d[:2]}")
        for lang, a in ((EN, d.en), (TC, d.tc)):
            pos = (str(serials[d.chapter, lang]), str(a.pos))
            require(pos not in targets, "Repeated edition and position")
            expected = (d.address, "fragment", "-") if a.origin == "lead" else (addr, a.origin, a.baseline)
            targets[pos] = expected
        if d.en.origin == d.tc.origin == "ready":
            ready.add((d.chapter, addr))
    require(not controls, "Missing paired scope controls")
    by_serial = {str(serial): pair for pair, serial in serials.items()}
    paired = {EN: set(), TC: set()}
    with gzip.open(norms.DATA, "rt", encoding="utf-8") as source:
        require(next(source, "") == norms.HEADER, "Invalid Norms columns")
        for line in source:
            edition, pos, key, path, form, _, _ = line.split("\t")
            if record := targets.pop((edition, pos), None):
                require(record == (key, path, form), f"Norms record changed at {edition}/{pos}")
            if path == "ready" and "@" in key:
                cap, lang = by_serial[edition]
                paired[lang].add((cap, key))
    require(not targets and paired[EN] & paired[TC] == ready, "Missing paired terms or positions")
    return editions


def summary(rows):
    require(current.text_hash(render(rows)) == SHA256, "Definition projection changed")
    require(len(set(d[:3] for d in rows)) == len(rows), "Duplicate paired definition")
    editions = compare_norms(rows)
    candidates = [d for d in rows if route(d) == "candidate"]
    extensions = [d for d in candidates if not baseline(d)]
    sources = Counter(editions[d.chapter, EN]["type"] for d in candidates)
    differences = sorted({(d.chapter, d.address, d.en.unit, d.tc.unit)
                          for d in rows if route(d) == "differentScope"})
    return {
        "release": release.RELEASE, "date": "2026-12-07", "source": hkel.CREDIT,
        "projection_sha256": SHA256, "norms_sha256": current.file_hash(norms.DATA),
        "pairs": len(rows), "chapters": len({d.chapter for d in rows}),
        "hosts": len({d[:2] for d in rows}),
        "norms_ready_pairs": sum(d.en.origin == d.tc.origin == "ready" for d in rows),
        "norms_matched_operator": sum(map(baseline, rows)),
        "by_route": dict(Counter(map(route, rows))),
        "different_scope_hosts": [dict(zip(("chapter", "path", "en", "tc"), key)) for key in differences],
        "candidates": {
            "pairs": len(candidates), "chapters": len({d.chapter for d in candidates}),
            "hosts": len({d[:2] for d in candidates}),
            "additional_to_norms_operator": len(extensions),
            "by_source_type": dict(sources),
            "by_scope": dict(Counter(d.en.unit for d in candidates)),
            "by_qualifier": dict(Counter(d.en.qualifier for d in candidates)),
            "by_operator": dict(Counter(d.en.operator for d in candidates)),
            "by_list": dict(Counter(d.en.mode for d in candidates)),
            "listed": sum(d.en.count > 0 for d in candidates),
            "listed_limbs": sum(d.en.count for d in candidates),
        },
        "unconditional_membership_decisions": 0,
    }


EXAMPLES = {
    ("1", "s3", "38ad796f852a38068f1d4bfb"): "adultTerm",
    ("1", "s3", "d0bd516b991c6f19c66dec11"): "personTerm",
    ("1", "s34_6", "a2d63b10c09e10aa03212409"): "subsidiaryTerm",
    ("10", "s48", "2c4c0167eb4c4ef05e8ef429"): "partTerm",
    ("57", "s2_1", "7ee861af9fee81a6f0069c15"): "tipsTerm",
    ("57", "s2_1", "99ab17be2d2a660119835df8"): "wagesTerm",
    ("514", "s2_1", "b88d347d44cff7dde1509c0c"): "registrarTerm",
    ("1023", "s2", "ecdba6f22669b32bc13899bf"): "companyOfficialTerm",
    **{key: name for key, name in zip(CONTROLS,
                                      ("allowanceTerm", "benefitTerm", "repealedOrdinanceTerm",
                                       "prescribedTerm", "specifiedOfficerTerm"), strict=True)},
}

CASES = """
open Examples

-- Positive test inputs and scope checks on specific frozen headwords.
def trial (d : Entry) (site : UseSite) (r : Review) (f : Facts) : Result :=
  d.evaluate { site with term := d.term } r f

def exampleSite (chapter path : String) : UseSite :=
  { chapter, path, term := "" }

theorem age_boundary :
    trial adultTerm (exampleSite "1" "s3") (assumeReview .means) (adult 17) = .excluded ∧
    trial adultTerm (exampleSite "1" "s3") (assumeReview .means) (adult 18) = .included ∧
    trial adultTerm (exampleSite "1" "s3")
      { assumeReview .means with bilingualUse := some .cognate } (adult 18) = .unknown ∧
    trial adultTerm (exampleSite "1" "s3")
      { assumeReview .means with bilingualUse := some .grammatical, variantChecked := some true }
      (adult 18) = .included := by decide +kernel

theorem character_of_inclusion :
    trial personTerm (exampleSite "1" "s3") (assumeReview .includes)
      { core := some false, exhaustive := some true } = .openMeaning ∧
    trial personTerm (exampleSite "1" "s3") (assumeReview .includes)
      { core := some true } = .included ∧
    trial companyOfficialTerm (exampleSite "1023" "s2") (assumeReview .includesOnly)
      { core := some false, exhaustive := some true } = .excluded ∧
    trial companyOfficialTerm (exampleSite "1023" "s2") (assumeReview .includes)
      { core := some false, exhaustive := some true } = .unknown := by decide +kernel

theorem limited_to_the_section :
    trial subsidiaryTerm (exampleSite "1" "s34_1") (assumeReview .excludes)
      { core := some true } = .excluded ∧
    trial subsidiaryTerm (exampleSite "1" "s3") (assumeReview .excludes)
      { core := some true } = .outside := by decide +kernel

theorem part_review :
    trial partTerm (exampleSite "10" "s48") (assumeReview .means)
      { core := some true } = .unknown ∧
    trial partTerm { exampleSite "10" "s48" with part := some "P4" } (assumeReview .means)
      { core := some true } = .included ∧
    trial partTerm { exampleSite "10" "s3" with part := some "P1" } (assumeReview .means)
      { core := some true } = .outside := by decide +kernel

theorem two_limb_definition :
    trial tipsTerm (exampleSite "57" "s2_1") (assumeReview .means .every)
      (tips (some true) (some true) (some true)) = .included ∧
    trial tipsTerm (exampleSite "57" "s2_1") (assumeReview .means .every)
      (tips (some true) (some true) (some false)) = .excluded ∧
    trial tipsTerm (exampleSite "57" "s2_1") (assumeReview .means .every)
      (tips (some true) (some true) none) = .unknown ∧
    trial tipsTerm (exampleSite "57" "s2_1") (assumeReview .means .anyOne)
      (tips (some true) (some true) (some true)) = .unknown := by decide +kernel

theorem eleven_exclusions :
    trial wagesTerm (exampleSite "57" "s2_1") (assumeReview .meansExcept .anyOne)
      (wages (some true) { specialExpenses := some true }) = .excluded ∧
    trial wagesTerm (exampleSite "57" "s2_1") (assumeReview .meansExcept .anyOne)
      (wages (some true) {}) = .unknown ∧
    trial wagesTerm (exampleSite "57" "s2_1") (assumeReview .meansExcept .anyOne)
      { core := some true, limbs := List.replicate 10 (some false) } = .unknown ∧
    trial wagesTerm (exampleSite "57" "s2_1") (assumeReview .meansExcept .anyOne)
      { core := some true, limbs := List.replicate 11 (some false) } = .included ∧
    trial wagesTerm (exampleSite "57" "s2_1")
      { assumeReview .meansExcept .anyOne with expressException := none }
      { core := some true, limbs := List.replicate 11 (some false) } = .unknown := by decide +kernel

def registrarReview : Review :=
  { assumeReview .means with
    instrument := some HKLaw.Authority.Snapshot.cap514C.instrument
    confirmedPower := some ⟨"514", "s149"⟩ }

theorem precise_power :
    trial registrarTerm (exampleSite "514C" "s3_1") registrarReview
      { core := some true } = .included ∧
    trial registrarTerm (exampleSite "514C" "s3_1")
      { registrarReview with confirmedPower := none } { core := some true } = .unknown ∧
    trial registrarTerm (exampleSite "514C" "s3_1")
      { registrarReview with confirmedPower := some ⟨"514", "s148"⟩ }
      { core := some true } = .unknown ∧
    trial registrarTerm (exampleSite "514C" "s3_1")
      { registrarReview with contraryIntention := some true }
      { core := some true } = .displaced := by decide +kernel

theorem five_holds (u : UseSite) (r : Review) (f : Facts) :
    allowanceTerm.evaluate u r f = .held .differentScope ∧
    benefitTerm.evaluate u r f = .held .differentScope ∧
    repealedOrdinanceTerm.evaluate u r f = .held .differentScope ∧
    prescribedTerm.evaluate u r f = .held .differentScope ∧
    specifiedOfficerTerm.evaluate u r f = .held .differentScope := by
  unfold Entry.evaluate
  have a : allowanceTerm.evidence.route = .differentScope := by decide +kernel
  have b : benefitTerm.evidence.route = .differentScope := by decide +kernel
  have c : repealedOrdinanceTerm.evidence.route = .differentScope := by decide +kernel
  have d : prescribedTerm.evidence.route = .differentScope := by decide +kernel
  have e : specifiedOfficerTerm.evidence.route = .differentScope := by decide +kernel
  simp only [a, b, c, d, e, ne_eq, reduceCtorEq, not_false_eq_true, ↓reduceIte, and_self]
"""


def profile(d):
    def reading(a):
        return a.unit, a.qualifier, a.operator, a.mode, a.count
    return reading(d.en), reading(d.tc), d.en.labels == d.tc.labels


def lean(rows, report):
    out = ["import HKLaw.AuthorityData", "import HKLaw.DefinitionScope", "",
           "-- Generated by scripts/definition_scope.py. Department of Justice via DATA.GOV.HK.",
           "-- HKSAR Government and providers retain rights. See docs/DEFINITION-SCOPE.md.",
           "namespace HKLaw.DefinitionScope.Snapshot", "", "set_option maxRecDepth 8192",
           "set_option maxHeartbeats 10000000", ""]
    codes = {v: f"p{i:03}" for i, v in enumerate(sorted(set(map(profile, rows))), 1)}

    def reading(a, variable):
        unit, qualifier, op, mode, count = a
        unit = "sectionLocal" if unit == "section" else unit
        return f"⟨.{unit}, {variable}, .{qualifier}, .{op}, .{mode}, {count}⟩"

    for (en, tc, same), code in codes.items():
        pair = f'{reading(en, "x")}, {reading(tc, "y")}, {str(same).lower()}'
        out.append(f"def {code} (x y : String) : Evidence := ⟨{pair}⟩")
    out.append("")
    names, samples = [], dict(EXAMPLES)
    for i in range(0, len(rows), 96):
        block = rows[i:i + 96]
        name = f"b{len(names) + 1:03}"
        names.append(name)
        out += [f"def {name} : Checked where", "  rows := ["]
        candidates = [d for d in block if route(d) == "candidate"]
        for j, row in enumerate(block):
            cap, path, key, en, tc = row
            code = codes[profile(row)]
            end = "," if j + 1 < len(block) else "]"
            out.append(f'    ⟨"{cap}", "{path}", "{key}", {code} "{en.anchor}" "{tc.anchor}"⟩{end}')
        out += [f"  size := {len(block)}", f"  candidates := {len(candidates)}",
                f"  listed := {sum(d.en.count > 0 for d in candidates)}", "  checked := by decide +kernel", ""]
        for j, row in enumerate(block):
            if key := samples.pop(row[:3], None):
                out += [f"def {key} : Entry := ({name}.rows[{j}]?).getD default", ""]
    require(not samples, f"Missing examples {samples}")
    out += ["def batches : List Checked := [",
            ",\n".join("  " + ", ".join(names[i:i+12]) for i in range(0, len(names), 12)) + "]", "",
            "def lookup (chapter path term : String) : Option Entry :=",
            "  batches.findSome? fun b => b.lookup chapter path term", "",
            "def run (chapter path : String) (u : UseSite) (r : Review) (f : Facts) : Option Result :=",
            "  (lookup chapter path u.term).map (fun d => d.evaluate u r f)", "",
            "theorem totals :",
            f'    (batches.map Checked.size).sum = {report["pairs"]} ∧',
            f'    (batches.map Checked.candidates).sum = {report["candidates"]["pairs"]} ∧',
            f'    (batches.map Checked.listed).sum = {report["candidates"]["listed"]} := by decide +kernel',
            CASES, "end HKLaw.DefinitionScope.Snapshot", ""]
    return "\n".join(out)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--from", dest="directory", type=Path, help="Frozen release with raw/ and complete/")
    parser.add_argument("--check", action="store_true", help="Compare the dated projection, Lean and JSON")
    args = parser.parse_args(argv)
    if not args.directory and not args.check:
        parser.error("Use --from DIRECTORY to regenerate, or --check to verify offline")
    try:
        rows = extract(args.directory) if args.directory else decode(TABLE.read_bytes().decode("utf-8"))
        report = summary(rows)
        outputs = {TABLE: render(rows), LEAN: lean(rows, report), RESULT: release.dumps(report)}
        for path, value in outputs.items():
            if args.check:
                require(path.read_bytes() == value.encode("utf-8"), f"Stale file {path.name}")
            else:
                path.write_bytes(value.encode("utf-8"))
        method = "paired XML" if args.directory else "frozen evidence"
        print(f'Definition scope from {method} · {len(rows):,} pairs · {report["candidates"]["pairs"]:,} candidates')
    except (OSError, KeyError, TypeError, ValueError, zipfile.BadZipFile, csv.Error) as error:
        print(f"Definition scope check failed: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
