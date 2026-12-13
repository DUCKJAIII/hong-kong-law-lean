#!/usr/bin/env python3
"""Reproduce paired commencement annotations and selected legal day boundaries."""
from __future__ import annotations

import argparse
from collections import Counter
import csv
from dataclasses import astuple, dataclass
import datetime as dt
import io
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
TABLE = ROOT / "data/appointed_days_20261207.tsv"
RESULT = ROOT / "results/appointed-days.json"
LEAN = ROOT / "HKLaw/AppointedDaysData.lean"
SHA256 = "df2211561b9f2cf7746f979a4e195925108ecdfbb55540c05a98f24cafcc0b70"
EN, TC = hkel.LANGUAGES
require = release.require
MONTHS = "January February March April May June July August September October November December".split()
DAY = {EN: r"(?<![0-9])([0-9]{1,2}) (" + "|".join(MONTHS) + r") ([0-9]{4})(?![0-9])",
       TC: r"(?<![0-9])([0-9]{4})年([0-9]{1,2})月([0-9]{1,2})日"}
DAYS = {lang: re.compile(expr) for lang, expr in DAY.items()}
NOTES = {EN: re.compile(r"(?<![*#+])([*#+])\s*Commencement date\s*:\s*(" + DAY[EN] + r")\.(?=\s|$)"),
         TC: re.compile(r"(?<![*#+])([*#+])生效日期:(" + DAY[TC] + r")。")}
ADDRESS = re.compile(r"[A-Za-z0-9_]+")
DIGEST = re.compile(r"[a-f0-9]{64}")


@dataclass(frozen=True)
class Record:
    chapter: str
    instrument: str
    version: str
    source: str
    location: str
    route: str
    target: str
    target_version: str
    provision: str
    limit: str
    en_day: str
    tc_day: str
    en_sha256: str
    tc_sha256: str

    def identity(self):
        return self.chapter, self.source, self.location, self.target, self.provision, self.limit


HEADER = tuple(Record.__annotations__)


def parse_day(day, lang):
    found = DAYS[lang].fullmatch(day)
    if found is None:
        raise ValueError(f"Not a complete date: {day}")
    a, b, c = found.groups()
    if lang == EN:
        a, b, c = c, MONTHS.index(b) + 1, a
    return dt.date(int(a), int(b), int(c)).isoformat()


def note(root, lang):
    """Only main headings, including two long-title layouts and one TC table."""
    main = root.find("{*}main")
    forms = ("{*}commencementNote", "{*}longTitle/{*}paragraph/{*}commencementNote",
             "{*}text/{*}table/{*}tbody/{*}tr/{*}td/{*}commencementNote")
    labels = [text for path in forms for n in main.findall(path) if (text := scan.inner(n))]
    require(len(labels) <= 1, "Ambiguous main commencement notes")
    if not labels:
        return "-", "-", "-"
    text = labels[0] if lang == EN else labels[0].replace(" ", "")
    found = re.fullmatch(r"\[(" + DAY[lang] + r")\](.*)", text)
    require(found and len(DAYS[lang].findall(text)) == 1, f"Ambiguous heading date: {text[:28]}")
    suffix = found[5].strip()
    kind = "star" if suffix == "*" else "citation" if suffix else "bare"
    return parse_day(found[1], lang), kind, current.text_hash(labels[0])


def heading(cap, rec, roots):
    en, label, a = note(roots[EN], EN)
    tc, other, b = note(roots[TC], TC)
    if "-" not in (en, tc):
        require(en == tc and (label == other or {label, other} == {"bare", "citation"}),
                f"Date or annotation type disagreement in {cap}")
        kind = label if label == other else "mixed"
    else:
        kind = "absent" if en == tc else "unpaired"
    return Record(cap, rec["type"], rec["version"][:10], "heading", "main", kind,
                  "-", "-", "-", "-", en, tc, a, b)


def relation(text, mark, lang):
    """Match an explicit day comparison anchored exactly to the marked phrase."""
    if text.count(mark) != 1:
        return None
    earlier, later = text.split(mark)
    if lang == EN:
        m = re.search(r"\b(on or (?:after|before)|before|after) (?:the )?commencement(?: date)?\s*$",
                      earlier, re.I)
        if not m or re.search(r"\b(?:immediately|just|directly|or|and|not|shortly|days?|months?|years?)\s*$",
                              earlier[:m.start()], re.I):
            return None
        return {"before": "before", "after": "after", "on or before": "through",
                "on or after": "fromDay"}[m[1].lower()]
    if not re.search(r"(?:生效|實施)(?:之?日期|之日)?$", earlier):
        return None
    if re.search("緊接|緊隨|緊隣", earlier[-120:]):
        return None
    m = re.match(r"(?:當日或)?(?:之|以)?([前後])", later)
    if not m or re.match(r"(?:或|及|和|的?[0-9]+(?:天|日|年|個月))", later[m.end():]):
        return None
    if m[0].startswith("當日"):
        return "through" if m[1] == "前" else "fromDay"
    return "before" if m[1] == "前" else "after"


def annotated(root, lang, rec):
    """Pair a local footnote and marked inline cue, with a unique structural address."""
    main = root.find("{*}main")
    if main.find(".//{*}editorialNote") is None:
        return {}
    sections = [n for n in main.findall(".//{*}section") if n.find("{*}editorialNote") is not None]
    todo = []
    for parent in sections:
        if not ADDRESS.fullmatch(parent.get("temporalId", "")):
            continue
        found = {}
        for n in parent.findall("{*}editorialNote"):
            txt = scan.inner(n)
            if lang == TC:
                txt = txt.replace(" ", "")
            for m in NOTES[lang].finditer(txt):
                marker = m[1]
                if marker in found or txt.count(marker) != 1:
                    found[marker] = None
                else:
                    found[marker] = (parse_day(m[2], lang), txt)
        if any(found.values()):
            todo.append((parent, found))
    if not todo:
        return {}
    rows = list(provisions.walk(root, rec, 0))
    addresses = Counter(n.get("temporalId") for n, _ in rows)
    active = {n for n, loc in rows if loc[6] == "operationalPath" and
              addresses[n.get("temporalId")] == 1 and ADDRESS.fullmatch(n.get("temporalId", ""))}
    out, seen = {}, set()
    for parent, found in todo:
        if parent not in active:
            continue
        for node in parent.iter():
            if node not in active or hkel.local(node.tag) not in scan.LEVELS:
                continue
            for block in node:
                if hkel.local(block.tag) not in {"content", "leadIn", "continued"}:
                    continue
                if not any(mark in scan.inner(block) for mark in found):
                    continue
                text = norms.body(block, lang)
                for mark, value in found.items():
                    if value is None or mark not in text:
                        continue
                    key = parent.get("temporalId"), node.get("temporalId"), mark
                    if key in seen:
                        out.pop(key, None)
                        continue
                    seen.add(key)
                    if cue := relation(text, mark, lang):
                        date, reference = value
                        out[key] = date, cue, current.text_hash(reference + "\0" + text)
    return out


def comparisons(cap, records, roots):
    left = annotated(roots[EN], EN, records[EN])
    if not left:
        return
    right = annotated(roots[TC], TC, records[TC])
    v = records[EN]["version"][:10]
    for key, (d, cue, digest) in sorted(left.items()):
        if key in right and right[key][:2] == (d, cue):
            section, provision, mark = key
            yield Record(cap, records[EN]["type"], v, "comparison", section, cue,
                         cap, v, provision, mark, d, right[key][0], digest, right[key][2])


# This is a reviewed crosswalk, not a general parser for commencement powers.
# The addresses are those of the SOURCE or (for notices) unnumbered main body.
# A target carries its own pinned edition. Named scope keys remain predicates.
DIRECT = "106AJ 112DY 241K 241L 241M 241N 245P 374AB 374AC 558R 599K 93B".split()
OFFICES = {
    "400": "chief-executive", "463": "planning-environment-lands",
    "466": "environment-ecology", "486": "constitutional-mainland",
    "511": "housing", "525": "security", "549": "health",
    "558": "chief-secretary", "561": "health", "618": "development",
    "622": "financial-services-treasury", "625": "health",
}
NOTICE = {
    "59AH": ("59", "s6BA_17", [(("s6BA_5", "s6BA_7", "s6BA_8"), "appointed-day")]),
    "354E": ("354", "s38", [(("s11", "s16"), "chemical-1992-three"),
                            (("s17",), "chemical-1992-two")]),
    "354F": ("354", "s38", [(("s11", "s16"), "chemical-354F-A-or-B"),
                            (("s17",), "chemical-354F-A")]),
    "354G": ("354C", "s5", [(("P2", "P7", "P8"), "chemical")]),
    "354H": ("354C", "s5", [(("s4", "P3", "P4", "P5", "P6"), "chemical-1992-three")]),
    "354I": ("354C", "s5", [(("s4",), "chemical-354I-A"),
                             (("P3", "P4", "P5", "P6"), "chemical-354I-A-or-B")]),
    "354Q": ("354", "s38", [(("s16",), "clinical")]),
    "354R": ("354", "s38", [(("s16",), "e-waste-603-sch6-col2-items1-8")]),
    "354W": ("354", "s38", [(("s16",), "container-603-sch8-P2-col3-item1")]),
}
# (source, rule, affected provision(s), limiting facts). A reference to the
# remainder excludes every separate limb of the cited commencement provision.
OTHER = {
    "89": [("s3_5", "deemed", "s3_4", "as-enacted-98-of-1994-s4"),
           ("s12A", "deemed", "s12", "as-enacted-61-of-1988-s8_1")],
    "99": [("s31A", "deemed", "s31", "as-enacted-61-of-1988-s7_1")],
    "591": [("s14_1", "portMidnight", "whole", "subject-s14_2-lease")],
    "659": [("s14_1", "portEnd", "whole", "subject-s14_2-lease")],
    "1155": [("s1_2", "deemed", "whole", "all-purposes")],
    "179C": [("s1_1", "specified", "whole", "order"),
             ("s1_1", "fromDay", "proceedings", "date-proceedings-commenced")],
    "423": [("s1_2", "publication", "remainder", "except-s1_3"),
            ("s1_2", "fromDay", "remainder", "financial-year-start"),
            ("s1_3", "deemed", "P4", "except-s16_c"),
            ("s1_3", "fromDay", "P4", "except-s16_c-financial-year-start")],
    "484": [("s1_2", "following", "whole", "day-after-30-june")],
    "55": [("s1_2", "gazette", "P5", "chief-executive-in-council")],
    "56": [("s1_2", "proclamation", key, "chief-executive")
           for key in ("s19", "s20", "s21", "s31", "s49_3", "s50_3")],
    "95H": [("s1_1", "dependency", "remainder", "1-of-2017-s5"),
            ("s1_2", "gazette", "schedule", "security-except-P1-item3")],
    "156E": [("s1_1", "specified", "remainder", "except-s1_2-to-s1_6")] + [
        (f"s1_{i}", "dependency", "schedule-item" + item, "22-of-2024-" + dep)
        for i, (item, dep) in enumerate((("1b", "s31-re-7F"), ("3", "s54-re-15F"),
                                         ("5", "s54-re-15K"), ("9", "s54-re-15H"),
                                         ("12", "s91_2")), 2)],
    "374Z": [("s1_1", "specified", "remainder", "except-s1_2"),
             ("s1_2", "gazette", "s4", "transport"),
             ("s1_2", "gazette", "s5", "transport-re-s4"),
             ("s1_2", "gazette", "s6", "transport-re-s4")],
    "448G": [("s1_1", "specified", "remainder", "except-s12_2_c"),
             ("s1_2", "gazette", "s12_2_c", "civil-aviation")],
    "538": [("s2_2", "extended", "s2_1", "home-affairs-re-383-s2_3-extended"),
            ("s3_2", "earlier", "s3_1", "education-manpower-re-332"),
            ("s4_3", "earlier", "s4_1-2", "education-manpower-re-530-25-57-332"),
            ("s5_3", "earlier", "s5_1-2", "education-manpower-re-57-25")],
    "599K": [("s12_1", "expiry", "remainder", "except-s12_2"),
             ("s12_2", "saving", "s2", "only-re-s12_2_b-or-c"),
             ("s12_2", "saving", "s12_2_b-list", "only-re-pre-expiry-act-or-omission"),
             ("s12_2", "saving", "s10_4", "only-re-pre-expiry-authorized-administration")],
    "614": [("s1_2", "gazette", "remainder", "justice-except-spent-s1_3")],
    "646": [("s1_2", "gazette", "remainder", "chief-justice-except-s1_3"),
            ("s1_3_a", "publication", "s1_3_a-list", "excludes-s3_1_e"),
            ("s1_3_b", "publication", "P4", "whole-part"),
            ("s1_3_c", "publication", "s28", "re-schedule-s76"),
            ("s1_3_d", "publication", "schedule-s76", "whole-section")],
    "650": [("s1_2", "expiry18", "whole", "eighteen-months-after-publication")],
    "651": [("s1_2", "gazette", "remainder", "health-except-s73"),
            ("s1_3", "dependency", "s73", "22-of-2024-s5_18-re-unprofessional-conduct")],
    "658": [("s1_2", "specified", "remainder", "except-P2"),
            ("s1_3", "postponable", "P2", "housing-s1_4")],
    "660": [("s1_2", "publication", "remainder", "except-s1_3"),
            ("s1_3", "gazette", "P3", "development-except-s14-s16"),
            ("s1_3", "gazette", "P4", "development"),
            ("s1_3", "gazette", "schedule2", "development")],
    **{c: [("s1", "dependency", "whole", "17-of-2021-s7")] for c in ("571AS", "571AT")},
    **{c: [("s1_2", "gazette", "provision-and-purpose", role)] for c, role in OFFICES.items()},
}
RULES = set(OTHER) | set(NOTICE) | set(DIRECT)
UNDATED = {"dependency", "gazette", "proclamation", "expiry18", "publication"}
COMPARE = {"after", "through", "before", "fromDay"}
HEADINGS = {"bare", "citation", "mixed", "star", "absent", "unpaired"}


def one(root, key):
    values = root.findall('.//{*}main//*[@temporalId="' + key + '"]')
    require(len(values) == 1, f"Expected a unique address {key}")
    return values[0]


def direct(text, lang):
    pattern = (r"This (Order|Regulation|Notice) comes into operation on (" + DAY[EN] + r")\."
               if lang == EN else r"本(命令|規例|公告)自(" + DAY[TC] + r")起實施。")
    m = re.fullmatch(pattern, text)
    require(m, f"Unexpected direct commencement phrase in {lang}")
    return (m[1] if lang == EN else {"命令": "Order", "規例": "Regulation", "公告": "Notice"}[m[1]],
            parse_day(m[2], lang))


def notice_text(root, lang):
    main = root.find("{*}main")
    chunks = [scan.inner(n) for n in main if hkel.local(n.tag) in
              {"leadIn", "paragraph", "content", "text", "continued", "proviso"} and scan.inner(n)]
    text = " ".join(chunks) if lang == EN else "".join(chunks).replace(" ", "")
    anchor = r"\bI appoint " if lang == EN else "指定"
    found = list(re.finditer(anchor + "(" + DAY[lang] + ")", text))
    require(len(found) == len(DAYS[lang].findall(text)) == 1, f"Missing unique appointment {lang}")
    return parse_day(found[0][1], lang), current.text_hash(text)


def source(root, cap, lang, key, route):
    """Use complete section digests, including restrictions elsewhere in that section."""
    parent = one(root, key.split("_")[0])
    part = one(root, key)
    require(part in set(parent.iter()) and parent.get("status") == "operational" and
            part.get("status", "operational") == "operational",
            f"Inactive source {cap} {key}")
    # Savings refer back to the same midnight event in subsection (1).
    n = one(root, "s12_1") if route == "saving" else part
    evidence = scan.inner(parent)
    if route == "extended":
        # The nominal limit was extended twice. Require the actual pair of
        # editorial observations at this address as well as the stated date.
        siblings = list(root.find("{*}main"))
        notes = siblings[siblings.index(parent)+1:][:1]
        require(notes and hkel.local(notes[0].tag) == "editorialNote", "Missing suspension extension note")
        note_text = scan.inner(notes[0])
        evidence += "\0" + note_text
        observation = note_text if lang == EN else note_text.replace(" ", "")
        dates = [parse_day(m[0], lang) for m in DAYS[lang].finditer(observation)]
        require(dates[-2:] == ["1998-01-31", "1998-02-28"] and "498" in observation and
                "48" in observation, "Different extension sequence")
    txt = scan.inner(n)
    if lang == TC:
        txt = txt.replace(" ", "")
    days = [parse_day(m[0], lang) for m in DAYS[lang].finditer(txt)]
    if route in UNDATED:
        require(not days or (cap, key) == ("423", "s1_2"), f"Unexpected date at {key}")
        d = "-"
    else:
        require(len(days) == 1, f"Date not unique at {cap} {key} {lang}")
        d = days[0]
    return d, current.text_hash(evidence)


def effects(cap, records, roots, audit):
    if cap not in RULES:
        return
    row = records[EN]
    kind, v = row["type"], row["version"][:10]
    if cap in NOTICE:
        target, power, targets = NOTICE[cap]
        on, sha = notice_text(roots[EN], EN)
        tc, other = notice_text(roots[TC], TC)
        require(on == tc, f"Different appointments at {cap}")
        ver = audit["chapters"][target][EN]["version"][:10]
        for keys, limit in targets:
            for point in keys:
                yield Record(cap, kind, v, "notice", "main", "purpose" if cap == "59AH" else "application",
                             target, ver, point, power + "-" + limit, on, tc, sha, other)
        return
    if cap in DIRECT:
        match = []
        for lang in hkel.LANGUAGES:
            s = one(roots[lang], "s1")
            content = s.findall("{*}content")
            require(len(content) == 1 and all(hkel.local(c.tag) in {"num", "heading", "content"}
                                              for c in s), f"Unexpected commencement children at {cap}")
            match.append(direct(norms.body(content[0], lang), lang))
        require(match[0] == match[1], "Different commencement phrases")
        items = [("s1", "specified", "whole", match[0][0].lower())]
    else:
        items = []
    for key, route, provision, limit in items + OTHER.get(cap, []):
        (on, sha), (tc, other) = (source(roots[lang], cap, lang, key, route)
                                  for lang in hkel.LANGUAGES)
        require(on == tc, f"Date disagreement at {cap} {key}")
        yield Record(cap, kind, v, "clause", key, route, cap, v, provision, limit, on, tc, sha, other)


def targets(cap, recs, roots):
    """Check underlying powers and target addresses independently of the notices."""
    for target, power, groups in NOTICE.values():
        if cap != target:
            continue
        for lang in hkel.LANGUAGES:
            root = roots[lang]
            path = {n: row[6] for n, row in provisions.walk(root, recs[lang], 0)}
            authority = one(root, power)
            require(path.get(authority) == "operationalPath", f"Check {cap} {power}")
            for keys, _ in groups:
                for k in keys:
                    n = one(root, k)
                    require(path.get(n) == "operationalPath", f"Check target {cap} {k}")
                    if cap == "59":
                        text = scan.inner(n)
                        require(("On and after the appointed day" in text if lang == EN else
                                 bool(re.search("自指定(?:日期)?(?:當日)?開始", text))),
                                f"Unexpected target boundary in {k}")


def extract(directory):
    audit = norms.frozen(directory)
    rows = []
    for cap, rec, roots in role_scan.pairs(directory, audit):
        if not role_scan.active_pair(cap, rec, roots):
            continue
        rows.append(heading(cap, rec[EN], roots))
        targets(cap, rec, roots)
        rows.extend(effects(cap, rec, roots, audit))
        rows.extend(comparisons(cap, rec, roots))
    return rows


def render(rows):
    buf = io.StringIO(newline="")
    writer = csv.writer(buf, dialect="excel-tab", lineterminator="\n")
    writer.writerow(HEADER)
    writer.writerows(map(astuple, rows))
    return buf.getvalue()


def decode(text):
    reader = csv.reader(io.StringIO(text), dialect="excel-tab", strict=True)
    require(tuple(next(reader, [])) == HEADER, "Unexpected appointed-day columns")
    rows = [Record(*r) for r in reader]
    require(render(rows) == text, "Noncanonical appointed-day ledger")
    return rows


def editions():
    meta = release.read(release.SOURCES)
    require(meta["release"] == release.RELEASE == current.release_id(meta["sources"]) and
            current.file_hash(release.EDITION) == meta["editions_sha256"], "Changed edition index")
    return {(x["chapter"], x["language"]): x for x in
            release.checked_rows(release.EDITION.read_text(encoding="utf-8"))}


def valid(s):
    try:
        return dt.date.fromisoformat(s).isoformat() == s and s[0] != "0"
    except ValueError:
        return False


def legal_shapes():
    items = {(c, k, r, c, p, v) for c, specs in OTHER.items() for k, r, p, v in specs}
    for c, (t, a, groups) in NOTICE.items():
        for keys, purpose in groups:
            for k in keys:
                items.add((c, "main", "purpose" if c == "59AH" else "application", t, k, a + "-" + purpose))
    return items


def validate(rows, index):
    expected = {cap for cap, lang in index if lang == EN and
                all(index[cap, side]["type"] in {"O", "S"} and
                    provisions.initial(index[cap, side]) != "checkEdition" for side in hkel.LANGUAGES) and
                index[cap, EN]["type"] == index[cap, TC]["type"] and
                hkel.same_version(index[cap, EN]["version"], index[cap, TC]["version"])}
    # Active-pair XML verification also checks the number inside the document.
    # Bind that exclusion to the frozen independent metadata discrepancy table.
    findings = ROOT / "results/findings.tsv"
    require(current.file_hash(findings) == release.read(release.SOURCES)["tables"]["findings.tsv"],
            "Changed metadata discrepancy table")
    with findings.open(encoding="utf-8", newline="") as f:
        expected -= {r["chapter"] for r in csv.DictReader(f, dialect="excel-tab")
                     if r["where"] == "meta" and r["check"] == "docNumber"}
    headings, actual, direct, seen = {}, set(), set(), set()
    for r in rows:
        c, key, tag, route = r.chapter, r.location, r.source, r.route
        require(c in expected and r.identity() not in seen and ADDRESS.fullmatch(key),
                f"Bad or repeated address at {c} {key}")
        seen.add(r.identity())
        require(valid(r.version) and all(index[c, lang]["version"][:10] == r.version and
                index[c, lang]["type"] == r.instrument for lang in hkel.LANGUAGES), f"Bad edition at {c}")
        dates = [r.en_day, r.tc_day]
        for d, h in zip(dates, (r.en_sha256, r.tc_sha256), strict=True):
            require((d == "-" or valid(d)) and ((tag == "heading" and d == "-" and h == "-") or
                    ((tag != "heading" or d != "-") and DIGEST.fullmatch(h))), f"Bad source at {c} {key}")
        if tag == "heading":
            require(c not in headings and route in HEADINGS and key == "main" and
                    (r.target, r.target_version, r.provision, r.limit) == ("-",) * 4 and
                    dates.count("-") == {"unpaired": 1, "absent": 2}.get(route, 0) and
                    (route == "unpaired" or r.en_day == r.tc_day), f"Bad heading at {c}")
            headings[c] = r
            continue
        require(c in headings and r.target in expected and all(
            index[r.target, side]["version"][:10] == r.target_version for side in hkel.LANGUAGES)
            and r.en_day == r.tc_day and (r.en_day == "-") == (route in UNDATED),
            f"Check source or target day in {c} {key}")
        if tag == "comparison":
            require(r.target == c and route in COMPARE and r.limit in {"*", "#", "+"} and
                    ADDRESS.fullmatch(r.provision) and (r.provision == key or r.provision.startswith(key + "_")),
                    f"Bad marked comparison in {c} {key}")
        elif tag == "clause" and c in DIRECT and key == "s1":
            require(c not in direct and route == "specified" and r.target == c and r.provision == "whole" and
                    r.limit in {"order", "notice", "regulation"} and r.en_day == headings[c].en_day,
                    f"Unexpected direct commencement in {c}")
            direct.add(c)
        else:
            require(tag == ("notice" if c in NOTICE else "clause"), f"Bad effect label in {c}")
            actual.add((c, key, route, r.target, r.provision, r.limit))
    require(set(headings) == expected and actual == legal_shapes() and direct == set(DIRECT),
            "Incomplete or changed heading, notice or clause inventory")


def summary(rows):
    groups = {tag: [r for r in rows if r.source == tag] for tag in ("heading", "comparison", "notice", "clause")}
    return {
        "release": release.RELEASE, "projection_sha256": current.text_hash(render(rows)),
        "credit": hkel.CREDIT, "rows": len(rows),
        "paired_heading_dates": sum(r.en_day == r.tc_day != "-" for r in groups["heading"]),
        "body_source_chapters": len({r.chapter for r in rows if r.source in {"notice", "clause"}}),
        "body_source_locations": len({(r.chapter, r.location) for r in rows
                                      if r.source in {"notice", "clause"}}),
        "body_scopes_with_bilingual_date": sum(r.source in {"notice", "clause"} and
                                               r.en_day != "-" for r in rows),
        "groups": {tag: {"chapters": len({r.chapter for r in items}), "rows": len(items),
                         "routes": dict(Counter(r.route for r in items))} for tag, items in groups.items()},
        "scope": "Heading observations, selected source-specific date limbs and local marked comparisons. "
                 "No assertion of present force or historical applicability.",
    }


EXAMPLES = """
/-- Hypothetical review for examples only. -/
private def complete : Review :=
  ⟨some true, some true, some true, some true, some true⟩

/-- Select an exact subsection, keeping the notice date outside the calculation. -/
def industrial (subsection : Nat) (review : Review) (event : Nat) : Option Bool :=
  let r := cap59AH_s6BA_5
  let scope := { r.target with provision := "s6BA_" ++ toString subsection }
  [cap59AH_s6BA_5, cap59AH_s6BA_7, cap59AH_s6BA_8].findSome?
    (fun row => row.assess scope review event)

theorem noticeAndTarget :
    cap59AH_heading.date = some 20010309 ∧
    industrial 5 complete 20010309 = some false ∧
    industrial 7 complete 20010430 = some false ∧
    industrial 7 complete 20010501 = some true ∧
    industrial 8 complete 20010501 = some true ∧
    industrial 5 {} 20010501 = none ∧
    industrial 6 complete 20010501 = none ∧
    cap59AH_s6BA_5.boundary (.published 20010309) = none := by decide +kernel

theorem wasteClasses :
    cap354E_heading.date = some 19921113 ∧
    cap354E_s16.boundary = some 19921118 ∧
    cap354E_s17.target.limit = "s38-chemical-1992-two" ∧
    cap354E_s16.target.limit = "s38-chemical-1992-three" ∧
    cap354F_s17.target.limit = "s38-chemical-354F-A" ∧
    cap354I_s4.target.limit = "s5-chemical-354I-A" ∧
    cap354I_P3.target.limit = "s5-chemical-354I-A-or-B" ∧
    cap354Q_s16.boundary = some 20110801 ∧
    cap354R_s16.boundary = some 20181231 ∧
    cap354W_s16.boundary = some 20230501 ∧
    cap354Q_s16.assess cap354R_s16.target complete 20230501 = none := by decide +kernel

theorem selectedComparisons :
    cap651_heading.date = some 20250101 ∧
    cap651_remainder.boundary = none ∧ cap651_s73.boundary = none ∧
    cap651_mark_s57_a.assess cap651_mark_s57_a.target complete 20260730 = some true ∧
    cap651_mark_s57_b.assess cap651_mark_s57_b.target complete 20260731 = some false ∧
    cap622_mark_s359_6.assess cap622_mark_s359_6.target complete 20190131 = some false ∧
    cap622_mark_s359_6.assess cap622_mark_s359_6.target complete 20190201 = some true := by
  decide +kernel

theorem staggered :
    cap658_remainder.boundary = some 20260301 ∧
    cap658_P2.boundary = none ∧ cap658_P2.boundary .unchanged = some 20270301 ∧
    cap658_P2.boundary (.revised 20270228) = none ∧
    cap658_P2.boundary (.revised 20270401) = some 20270401 ∧
    cap374Z_remainder.boundary = some 20211101 ∧ cap374Z_s4.boundary = none ∧
    cap374Z_s5.boundary (.published 20211101) = none ∧
    cap484_whole.boundary = some 19970701 ∧
    cap538_s3_1.boundary = none ∧ cap538_s3_1.boundary .unchanged = some 19971031 ∧
    cap538_s3_1.boundary (.revised 19971101) = none := by decide +kernel

theorem changesInTime :
    cap89_s3_4.boundary = some 19930201 ∧
    cap89_s12.boundary = some 19870701 ∧ cap99_s31.boundary = some 19870701 ∧
    cap538_s2_1.boundary .unchanged = none ∧
    cap538_s2_1.boundary (.extension 19980131) = none ∧
    cap538_s2_1.boundary (.extension 19980228) = some 19980228 ∧
    cap591_whole.assess cap591_whole.target complete 20470630 .unchanged = none ∧
    cap659_whole.assess cap659_whole.target complete 20470630 .unchanged = some false ∧
    cap659_whole.assess cap659_whole.target complete 20470701 .unchanged = some true ∧
    cap659_whole.boundary (.termination 20480101) = none ∧
    cap591_whole.boundary (.renewal 20480101) = some 20480101 := by decide +kernel

theorem limitedEffects :
    cap179C_proceedings.assess cap179C_proceedings.target complete 19730702 = some false ∧
    cap179C_proceedings.assess cap179C_proceedings.target complete 19730703 = some true ∧
    cap599K_whole.boundary = some 20201224 ∧
    cap599K_remainder.assess cap599K_remainder.target complete 20231223 = none ∧
    cap599K_remainder.assess cap599K_remainder.target complete 20231224 = some true ∧
    cap599K_s10_4.assess cap599K_s10_4.target complete 20231224 = some true ∧
    cap599K_s10_4.assess cap599K_s10_4.target {} 20231224 = none := by decide +kernel
"""


def literal(x):
    return "none" if x == "-" else "(some " + x.replace("-", "") + ")"


def expression(r):
    law = {"O": "ordinance", "S": "subsidiary"}[r.instrument]
    start = f'⟨"{r.chapter}", .{law}, {r.version.replace("-", "")}, '
    end = f"{literal(r.en_day)}, {literal(r.tc_day)}⟩"
    if r.source == "heading":
        return f"{start}.{r.route}, {end}"
    return (f'{start}.{r.source}, "{r.location}", .{r.route}, '
            f'⟨"{r.target}", {r.target_version.replace("-", "")}, "{r.provision}", "{r.limit}"⟩, {end}')


def lean(rows):
    out = ["import HKLaw.AppointedDays", "", "-- Generated by scripts/appointed_days.py from the pinned pairing.",
           "namespace HKLaw.AppointedDays.Snapshot", "", "set_option maxRecDepth 8192",
           "set_option maxHeartbeats 8000000", ""]
    names = Counter()
    for name, kind, items in (("headers", "Header", [r for r in rows if r.source == "heading"]),
                              ("rules", "Rule", [r for r in rows if r.source != "heading"])):
        values = []
        for r in items:
            expr = expression(r)
            if kind == "Header" and r.chapter not in RULES:
                values.append(expr)
                continue
            label = ("heading" if kind == "Header" else
                     ("mark_" if r.source == "comparison" else "") + r.provision.replace("-", "_"))
            base = f"cap{r.chapter}_{label}"
            names[base] += 1
            handle = base if names[base] == 1 else f"{base}_{names[base]}"
            out.append(f"def {handle} : {kind} := {expr}")
            values.append(handle)
        groups = []
        for i in range(0, len(values), 45):
            ident = name + str(i // 45)
            groups.append(ident)
            out.extend(["", f"private def {ident} : List {kind} := [",
                        "  " + ",\n  ".join(values[i:i+45]) + "]",
                        f"private theorem {ident}_ok : {ident}.all {kind}.valid = true := by decide +kernel"])
        out.extend(["", f"def {name} : List {kind} := [" + ", ".join(groups) + "].flatten",
                    f"theorem {name}_length : {name}.length = {len(items)} := by decide +kernel",
                    f"theorem {name}_valid : {name}.all {kind}.valid = true := by",
                    f"  simp only [{name}, List.flatten_cons, List.flatten_nil, List.all_append,",
                    "    List.all_nil, Bool.and_true, " +
                    ", ".join(g + "_ok" for g in groups) + "]", ""])
    out += ["def bySource (chapter : String) : List Rule :=",
            "  rules.filter (fun r => r.issuer == chapter)", "",
            "def byTarget (chapter provision : String) : List Rule :=",
            "  rules.filter (fun r => r.target.chapter == chapter && r.target.provision == provision)",
            EXAMPLES, "end HKLaw.AppointedDays.Snapshot", ""]
    return "\n".join(out)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--from", dest="directory", type=Path, help="Pinned complete and raw directories")
    parser.add_argument("--check", action="store_true", help="Compare without writing")
    args = parser.parse_args(argv)
    if not args.directory and not args.check:
        parser.error("Supply --from DIRECTORY or --check")
    try:
        index = editions()
        rows = extract(args.directory) if args.directory else decode(TABLE.read_bytes().decode("utf-8"))
        validate(rows, index)
        report = summary(rows)
        require(report["projection_sha256"] == SHA256, "Changed appointed-days projection")
        for path, value in ((TABLE, render(rows)), (RESULT, release.dumps(report)), (LEAN, lean(rows))):
            if args.check:
                require(path.read_bytes() == value.encode("utf-8"), f"Stale file {path.name}")
            else:
                path.write_bytes(value.encode("utf-8"))
        how = "verified XML" if args.directory else "frozen evidence"
        g = report["groups"]
        print(f"Appointed days from {how} · {report['paired_heading_dates']:,} paired heading dates · "
              f"{g['clause']['rows'] + g['notice']['rows']} scoped body entries · "
              f"{g['comparison']['rows']} local comparisons")
        return 0
    except (OSError, ValueError, KeyError, TypeError, csv.Error, zipfile.BadZipFile) as err:
        print(f"Appointed days check failed: {err}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
