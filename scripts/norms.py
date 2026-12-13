#!/usr/bin/env python3
"""Project each dated hierarchy position to a route and optional textual operands.

Python reads HKLM and encodes the surface grammar. The Lean executable independently
pairs unique printed addresses, computes conditional consequences and counts results.
A matching pattern does not establish the meaning, completeness or validity of a law.
"""
from __future__ import annotations

import argparse
from collections import Counter
import csv
from dataclasses import dataclass
import gzip
import hashlib
import json
from pathlib import Path
import re
import sys
import tempfile
import zipfile

if __package__:
    from . import current, fines, hkel, provisions, release, role_scan, scan
else:
    import current
    import fines
    import hkel
    import provisions
    import release
    import role_scan
    import scan

ROOT = current.ROOT
DATA = ROOT / "data/norms_20261207.tsv.gz"
REPORT = ROOT / "results/norms.json"
INDEX = ROOT / "results/norms-by-chapter.tsv"
CAUTIONS = ROOT / "results/section-cautions.tsv"
EN, TC = hkel.LANGUAGES
HEADER = "edition\tposition\taddress\troute\tform\tdays\tage\n"
INDEX_HEADER = "chapter\tversion\tpaired\tforms\tperiods\tages\tdefinitions\tunions\n"
CAUTION_HEADER = "chapter\tlanguage\tedition\tposition\tsection\tcues\tnotes_sha256\n"
ROUTES = ("held", "context", "caution", "container", "fragment", "duplicate", "ready")
FORMS = ("duty", "ban", "power", "right", "fiction", "offence", "means", "includes", "excludes")
# Exclude schedules, notes, repeal records, partial commencement and unaligned
# blocks from model instantiation. Their hierarchy entries remain in the ledger.
SKIP = scan.OMIT | {"appendix", "amendingFormula", "action", "foreignText", "table", "statutoryNote",
                    "term", "num", "marginNote", "footnote", "bodyOfInstrument", "quotedText"}
# Only a single match is accepted. The order here matters for negations.
MODAL = {
    EN: (
        ("other", r"\b(?:need not|shall not be required to|may not|shall not be deemed|"
                  r"shall not (?:apply|affect|preclude|prevent)|may be (?:prescribed|specified)|"
                  r"shall be (?:entitled|liable)|no (?:person|one) (?:may|shall) be (?:required|liable))\b"),
        ("ban", r"\b(?:(?:must|shall) not|no (?:person|one) (?:may|shall))\b"),
        ("fiction", r"\b(?:(?:shall be|is|are) deemed|(?:is|are) to be (?:regarded|treated) as)\b"),
        ("right", r"\b(?:is|are) entitled to\b"),
        ("offence", r"\b(?:commits? an offence|(?:is|are) guilty of an offence)\b"),
        ("duty", r"\b(?:shall|must)\b"),
        ("power", r"\bmay\b"),
    ),
    TC: (
        ("other", r"無須|毋須|不須|可否|須否|不可|無權|不屬犯罪"),
        ("ban", r"不得"),
        ("fiction", r"(?:須)?(?:當作|視作|視為)"),
        ("right", r"有權"),
        ("offence", r"即屬犯罪|即犯(?:一項)?罪行|屬犯罪"),
        ("duty", r"必須|須"),
        ("power", r"(?<!認)(?<!許)(?<!尚)(?<!寧)可(?!能|行|以外|見|靠|予以接納|取|用|疑|供)"),
    ),
}
PATTERNS = {lang: re.compile("|".join(f"(?P<{tag}>{pat})" for tag, pat in rules), re.I)
            for lang, rules in MODAL.items()}
MONTH = re.compile(r"\b(?:May [0-9]{1,4}|[0-9]{1,2}(?:st|nd|rd|th)? May [12][0-9]{3}|"
                   r"(?:on|from|before|after|of|by|until) [0-9]{1,2}(?:st|nd|rd|th)? May)\b", re.I)
DEFINITION = {
    EN: re.compile(r"\b(?:(?P<excludes>(?:does|do) not include|excludes?)|(?P<means>means?)|"
                   r"(?P<includes>includes?))\b", re.I),
    TC: re.compile(r"(?P<excludes>不包括)|(?P<includes>包括)|(?P<means>指(?!明|示|定|令|出|引|控|稱|標|數|揮|向))"),
}
# Only count explicit AFTER phrases, never BEFORE, business days or periods in months.
PERIOD = {
    EN: re.compile(r"\bwithin ([1-9]\d{0,2}) days? after\b", re.I),
    TC: re.compile(r"後(?:起計)?(?:的)?([1-9]\d{0,2})(?:日|天)(?:之)?內"),
}
AGE = {
    EN: re.compile(r"\b(?:(?:under (?:the age of )?|(?:has|have) not attained the age of )"
                   r"(?P<below>[1-9]\d?) years?(?: of age)?|(?:has|have) attained the age of "
                   r"(?P<min>[1-9]\d?) years?|(?P<over>[1-9]\d?) years of age or (?:over|above))\b", re.I),
    TC: re.compile(r"(?:(?:未滿|不滿|未年滿)(?P<below>[1-9]\d?)歲|(?<!不)(?<!未)年滿(?P<min>[1-9]\d?)歲)"),
}
AGE_VETO = {EN: re.compile(r"\b(?:not under|no[t]? (?:less|more) than|unless|except)\b", re.I),
            TC: re.compile("並非|除非|但不包括|不適用於|非年滿|沒有年滿")}
ALLOWED_KEY = re.compile(r"s[0-9]+[A-Z]{0,5}(?:_[0-9A-Za-z]{1,12})*(?:@[a-f0-9]{24})?")
MAIN_PARENTS = {"main", "chapter", "part", "division", "subdivision"}
NOTE_CUES = {
    "cessation": re.compile(r"\b(?:ceased? to (?:operate|have effect|be in operation)|suspension of (?:operation|sections?))\b"
                            r"|停止施行|暫停施行|中止實施|停止實施|不再有效", re.I),
    "commencement": re.compile(r"\b(?:not yet (?:in operation|in force|commenced)|(?:have|has) yet to apply)\b"
                               r"|尚未|未曾實施|未生效", re.I),
    "scope": re.compile(r"\b(?:does|do|shall) not apply\b|不適用", re.I),
    "transition": re.compile(r"\b(?:transitional|saving|saver) provisions?\b|\bcontinues? to have effect\b|"
                             r"過渡(?:性)?條文|保留條文|繼續有效", re.I)
}


def note_cues(notes):
    """An editorial warning withholds a section. It cannot decide its operation."""
    reasons = {label for label, regex in NOTE_CUES.items() if any(regex.search(s) for s in notes)}
    if not reasons and any(fines.PARTIAL.search(s) for s in notes):
        reasons.add("partial")
    return "+".join(sorted(reasons))


def cues(text, lang, definition=False):
    """Return one form and zero or one operand per independent family."""
    clean = MONTH.sub(" ", text) if lang == EN and not definition else text
    matches = list((DEFINITION if definition else PATTERNS)[lang].finditer(clean))
    form = matches[0].lastgroup if len(matches) == 1 else "-"
    if form == "other":
        form = "-"
    days = PERIOD[lang].findall(text) if not definition else []
    ages = list(AGE[lang].finditer(text))
    age = "-"
    if len(ages) == 1 and not AGE_VETO[lang].search(text):
        m = ages[0]
        age = ("lt" if m.lastgroup == "below" else "ge") + m[m.lastgroup]
    return form, days[0] if len(days) == 1 else "0", age


# Vetoes address known cases where an auxiliary describes validity, a
# calculation input or a consequence instead of a free-standing deontic verb.
# The initial candidates remain reproducible with cues(). See NORM-CONTROLS.
FORM_VETO = {
    EN: re.compile(r"\b(?:(?:shall|must) (?:bind|not be (?:invalid|void|affected|prejudiced))|"
                   r"may be (?:authori[sz]ed|permitted)|shall (?:have effect|cease to have effect))\b", re.I),
    TC: re.compile(r"無規定須|並無規定須|不(?:得|可)(?:僅)?因.{0,175}(?:無效|失效)|可獲(?:授權|准許)"),
}
OTHER_AGE = {
    EN: re.compile(r"\b(?:above|over|below|less than|more than) (?:the age of )?[0-9]{1,3}\b"
                   r"|\b[0-9]{1,3} (?:years? )?(?:of age )?or (?:more|less|below|older|younger)\b", re.I),
    TC: re.compile(r"[0-9]{1,3}歲(?:或)?(?:以上|以下)|(?:超過|低於|多於|少於)[0-9]{1,3}歲"),
}


def screened(text, lang, definition=False):
    form, days, age = cues(text, lang, definition)
    if not definition and form != "-" and FORM_VETO[lang].search(text):
        form = "-"
    if age != "-" and OTHER_AGE[lang].search(text):
        age = "-"
    return form, days, age


def body(n, lang, *, drop_headwords=False):
    """Retain inline text and spacing. A nested source defeats this grammar."""
    pieces = []

    def visit(el):
        pieces.append(el.text or "")
        for c in el:
            kind = hkel.local(c.tag)
            if drop_headwords and el is n and kind == "term":
                pieces.append(" ")
            elif kind in {"sourceNote", "editorialNote", "commencementNote", "referenceNote"}:
                pieces.append(" ")
            elif (kind in scan.LEVELS or kind in hkel.EXCLUDED_FROM_MAIN or
                  kind in {"def", "table", "proviso", "continued", "quotedText", "leadIn", "note"} or
                  c.get("status", "operational") != "operational" or
                  (kind != "term" and c.get(hkel.XML + "lang", lang).lower() not in scan.CONTEXT_LANG[lang])):
                return False
            elif not visit(c):
                return False
            pieces.append(c.tail or "")
        return True

    if not visit(n):
        return ""
    text = scan.normal("".join(pieces))
    return text if lang == EN else text.replace(" ", "")


def def_key(n, lang):
    """Two separate term lists must match across both editions, even after reordering."""
    labels = {EN: [], TC: []}
    for term in n.findall("{*}term"):
        code = term.get(hkel.XML + "lang", lang).lower()
        group = next((k for k in hkel.LANGUAGES if code in scan.CONTEXT_LANG[k]), None)
        t = scan.inner(term)
        if not group or not t:
            return None
        labels[group].append(t.replace(" ", "") if group == TC else t)
    if not all(labels.values()):
        return None
    return json.dumps([labels[EN], labels[TC]], ensure_ascii=False, separators=(",", ":"))


@dataclass
class Row:
    pos: int
    key: str = "-"
    route: str = "context"
    form: str = "-"
    days: str = "0"
    age: str = "-"
    text: str = ""

    def line(self, ed):
        return f"{ed}\t{self.pos}\t{self.key}\t{self.route}\t{self.form}\t{self.days}\t{self.age}\n"


def project(root, meta, ed, lang, active, *, hierarchy=None, labels=None, cautions=None):
    """One row per saved structural position, never one per regular-expression hit."""
    rows, paths, seen = [], [("", False, False, True)], Counter()
    xml_sections = Counter()
    labels = {} if labels is None else labels
    # A wrapper without a status, number or ID need not be in the structural
    # ledger. Its unnumbered descendants still inherit its language and scope.
    withheld = set()
    def withhold(node):
        if (hkel.local(node.tag) in SKIP or
                node.get(hkel.XML + "lang", lang).lower() not in scan.CONTEXT_LANG[lang]):
            if len(node):
                withheld.update(x for x in node.iter() if hkel.local(x.tag) in scan.LEVELS | {"def"})
            return
        for child in node:
            withhold(child)
    for main in root.findall("{*}main"):
        withhold(main)
    for el, fields in provisions.walk(root, meta, ed):
        if hierarchy is not None:
            hierarchy.update(("\t".join(fields) + "\n").encode())
        _, pos, parent, kind, xml_key, _, scope = fields
        row = Row(int(pos))
        rows.append(row)
        path, omit, under_list, main_parent = paths[int(parent)]
        omit = (omit or kind in SKIP or el in withheld or
                el.get(hkel.XML + "lang", lang).lower() not in scan.CONTEXT_LANG[lang])
        level = kind in scan.LEVELS
        # A printed number inside another numbering scheme (e.g. the
        # appendix to Cap. 1014A) cannot duplicate a main-body section.
        if level and not omit and (kind != "section" or main_parent):
            path = scan.printed_path(kind, el, path)
            if path:
                seen[path] += 1
        if kind == "section":
            # A rule nested inside an Order needs that Order in its identity.
            # An additional blank section may still reuse the same XML key.
            if main_parent:
                xml_sections[xml_key] += 1
            omit = omit or not main_parent or path != xml_key or el.get("status") != "operational"
            if active and not omit and path and scope == "operationalPath":
                notes = [scan.inner(note) for note in el.iterfind(".//{*}editorialNote")]
                if notes and (signals := note_cues(notes)):
                    row.key, row.route, omit = path, "caution", True
                    if cautions is not None:
                        cautions.append((ed, int(pos), path, signals, current.text_hash("\0".join(notes))))
        listed = any(hkel.local(c.tag) in {"leadIn", "continued", "proviso"} for c in el)
        paths.append((path, omit or kind == "def", under_list or listed, main_parent and kind in MAIN_PARENTS))
        if not active or scope != "operationalPath":
            row.route = "held"
            continue
        if omit or not path or not (level or kind == "def"):
            continue
        row.key = path
        if kind == "def":
            terms = def_key(el, lang)
            if not terms:
                row.route = "fragment"
                continue
            row.key += "@" + current.text_hash(terms)[:24]
            if labels.setdefault(row.key, terms) != terms:
                raise ValueError(f"Term digest collision at {row.key}")
            seen[row.key] += 1
            text = "" if listed else body(el, lang)
        else:
            content = el.findall("{*}content")
            if not content:
                row.route = "container" if not listed else "fragment"
                continue
            if (under_list or listed or len(content) != 1 or
                    any(hkel.local(c.tag) in scan.LEVELS | {"def"} for c in el)):
                row.route = "fragment"
                continue
            block = content[0]
            text = (body(block, lang) if block.get("status", "operational") == "operational" and
                    block.get(hkel.XML + "lang", lang).lower() in scan.CONTEXT_LANG[lang] else "")
        if not text:
            row.route = "fragment"
            continue
        row.route = "ready"
        row.text = text
        observation = body(el, lang, drop_headwords=True) if kind == "def" else text
        row.form, row.days, row.age = screened(observation, lang, kind == "def")
    for r in rows:
        if r.route != "ready":
            continue
        k = r.key.split("@")[0]
        if (xml_sections[k.partition("_")[0]] != 1 or seen[r.key] != 1
                or any(seen[x] != 1 for x in ancestors(k))):
            r.key, r.route, r.form, r.days, r.age = "-", "duplicate", "-", "0", "-"
    return rows


def ancestors(k):
    while k:
        yield k
        k = k.rpartition("_")[0]


def paired(left, right):
    index = {r.key: r for r in right if r.route == "ready"}
    for a in left:
        if a.route == "ready" and (b := index.get(a.key)) is not None:
            yield a, b


def agree(a, b):
    return ((a.form if a.form == b.form else "-"), (a.days if a.days == b.days else "0"),
            (a.age if a.age == b.age else "-"))


def classify(left, right):
    t = Counter()
    for a, b in paired(left, right):
        t["paired"] += 1
        form, days, age = agree(a, b)
        if form != "-":
            t["forms"] += 1
            t[form] += 1
            t["definitions"] += int("@" in a.key)
        if days != "0":
            t["periods"] += 1
            t["ordinary_short"] += int(int(days) <= 6)
            t["court_short"] += int(int(days) <= 7)
        if age != "-":
            t["ages"] += 1
            t[age[:2]] += 1
        t["unions"] += int((form, days, age) != ("-", "0", "-"))
    return t


def frozen(directory):
    audit = directory / "complete/audit.json"
    release.require(current.file_hash(audit) == release.read(release.SOURCES)["audit_sha256"],
                    "This extraction is pinned to the 7 December 2026 release")
    return release.read(audit)


def extract(directory, dest):
    audit = frozen(directory)
    hierarchy = hashlib.sha256(provisions.HEADER.encode())
    warnings = [CAUTION_HEADER]
    with dest.open("wb") as f, gzip.GzipFile(filename="", mode="wb", fileobj=f, mtime=0, compresslevel=6) as gz:
        gz.write(HEADER.encode())
        ed = 0
        for cap, meta, roots in role_scan.pairs(directory, audit):
            labels = {}
            active = role_scan.active_pair(cap, meta, roots)
            for lang in hkel.LANGUAGES:
                ed += 1
                cautions = []
                items = project(roots[lang], meta[lang], ed, lang, active, hierarchy=hierarchy,
                                labels=labels, cautions=cautions)
                warnings.extend("\t".join([cap, lang, *map(str, r)]) + "\n" for r in cautions)
                gz.write("".join(r.line(ed) for r in items).encode())
                if ed % 1000 == 0:
                    current.say(f"Examined {ed:,} editions")
    release.require(hierarchy.hexdigest() == release.read(provisions.RESULT)["uncompressed_sha256"],
                    "Position or ancestor changed since the structural audit")
    return "".join(warnings)


def lookup(directory, chapter, address):
    """Restore the exact source contexts locally without distributing a text archive."""
    audit = frozen(directory)
    if chapter not in audit["chapters"]:
        raise ValueError("Chapter is absent from the release")
    meta = audit["chapters"][chapter]
    ed = 2 * sorted(audit["chapters"]).index(chapter)
    docs = {}
    for lang in hkel.LANGUAGES:
        entry = meta[lang]
        with zipfile.ZipFile(directory / "raw" / entry["archive"]) as z:
            blob = z.read(entry["member"])
        release.require(hashlib.sha256(blob).hexdigest() == entry["sha256"], "Changed XML")
        docs[lang] = hkel.parse_xml(blob, entry["filename"])
    active = role_scan.active_pair(chapter, meta, docs)
    labels = {}
    rows = [project(docs[lang], meta[lang], ed+i, lang, active, labels=labels)
            for i, lang in enumerate(hkel.LANGUAGES, 1)]
    hits = [(a, b) for a, b in paired(*rows) if a.key == address or
            (address.endswith("@") and a.key.startswith(address))]
    if not hits:
        raise ValueError("No eligible pair at this printed address")
    print(hkel.CREDIT)
    print(f"Chapter {chapter} · {meta[EN]['version'][:10]} · English {ed+1} / Traditional Chinese {ed+2}")
    for a, b in hits:
        print(f"{a.key} · positions {a.pos} / {b.pos} · form, days, age {agree(a,b)}")
        print(a.text)
        print(b.text)
    print("Check the complete provision and its applicable version before using any model.")


def editions():
    with release.EDITION.open(encoding="utf-8") as src:
        records = list(csv.DictReader(src, delimiter="\t"))
    if len(records) % 2:
        raise ValueError("Expected paired editions")
    for i in range(0, len(records), 2):
        a, b = records[i:i+2]
        release.require(a["chapter"] == b["chapter"] and a["language"] == EN and b["language"] == TC,
                        f"Unpaired editions at {i+1}")
        yield i+1, a["chapter"], a["version"][:10]


def decode(line):
    ed, pos, key, route, form, days, age = line.rstrip("\n").split("\t")
    if not (re.fullmatch("[1-9][0-9]*", ed) and re.fullmatch("[1-9][0-9]*", pos)):
        raise ValueError("Invalid edition or position")
    if route not in ROUTES or (key != "-" and not ALLOWED_KEY.fullmatch(key)):
        raise ValueError(f"Bad route or address at {ed}/{pos}")
    if form not in (*FORMS, "-") or not re.fullmatch("0|[1-9][0-9]{0,2}", days):
        raise ValueError(f"Invalid operator or duration at {ed}/{pos}")
    if not re.fullmatch("-|(?:lt|ge)[1-9][0-9]?", age):
        raise ValueError(f"Invalid age at {ed}/{pos}")
    if (key == "-") != (route in {"held", "context", "duplicate"}):
        raise ValueError(f"Wrong key for route at {ed}/{pos}")
    if route == "ready":
        if (key == "-" or ("@" in key and (form not in ("-", *FORMS[6:]) or days != "0"))
                or ("@" not in key and form in FORMS[6:])):
            raise ValueError(f"Wrong operand kind at {ed}/{pos}")
    elif (form, days, age) != ("-", "0", "-"):
        raise ValueError(f"Withheld record has operands at {ed}/{pos}")
    return int(ed), Row(int(pos), key, route, form, days, age)


def read_editions(src, hierarchy, digest, totals):
    """Require every ledger row, including every failure, to match a hierarchy position."""
    if src.readline() != HEADER or hierarchy.readline() != provisions.HEADER:
        raise ValueError("Unexpected column labels")
    digest.update(HEADER.encode())
    items, ready, current_ed, blocked = [], set(), 1, set()
    for line, node in zip(src, hierarchy, strict=True):
        digest.update(line.encode())
        ed, r = decode(line)
        serial, pos, parent, kind, _, _, scope = node.strip("\n").split("\t")
        if ed != current_ed:
            if ed != current_ed + 1 or not items:
                raise ValueError("Skipped an edition")
            yield current_ed, items
            items, ready, current_ed, blocked = [], set(), ed, set()
        if ed != int(serial) or r.pos != int(pos) or r.pos != len(items)+1:
            raise ValueError("Hierarchy and ledger positions differ")
        if scope != "operationalPath" and r.route != "held":
            raise ValueError("An unverified status has bypassed review")
        if r.route == "caution":
            if kind != "section" or not re.fullmatch(r"s[0-9]+[A-Z]{0,5}", r.key):
                raise ValueError("Invalid section caution")
            blocked.add(pos)
        if parent in blocked:
            blocked.add(pos)
            if r.route not in {"held", "context"}:
                raise ValueError("A section caution has been bypassed")
        if r.route == "ready":
            if r.key in ready or (kind == "def") != ("@" in r.key) or kind not in scan.LEVELS | {"def"}:
                raise ValueError("Invalid ready block or duplicated printed path")
            ready.add(r.key)
        items.append(r)
        totals[r.route] += 1
    if items:
        yield current_ed, items


def inspect(path, warnings=None):
    digest = hashlib.sha256()
    routes, counts, chapters = Counter(), Counter(), Counter()
    if warnings is None:
        warnings = CAUTIONS.read_text(encoding="utf-8")
    release.require(warnings.startswith(CAUTION_HEADER), "Missing note columns")
    records = iter(warnings.splitlines()[1:])
    signals, flagged, both = Counter(), set(), set()
    index = [INDEX_HEADER]
    with gzip.open(path, "rt", encoding="utf-8") as src, \
            gzip.open(provisions.DATA, "rt", encoding="utf-8") as original:
        tables = read_editions(src, original, digest, routes)
        for ed, chapter, version in editions():
            left_id, left = next(tables, (0, []))
            right_id, right = next(tables, (0, []))
            if (left_id, right_id) != (ed, ed + 1):
                raise ValueError("Missing norms for an edition")
            for e, lang, items in ((ed, EN, left), (ed+1, TC, right)):
                for r in items:
                    if r.route != "caution":
                        continue
                    cap, code, serial, pos, sec, cues, sha = next(records, "").split("\t")
                    release.require((cap, code, serial, pos, sec) == (chapter, lang, str(e), str(r.pos), r.key)
                                    and re.fullmatch("[0-9a-f]{64}", sha)
                                    and set(cues.split("+")) <= set(NOTE_CUES) | {"partial"},
                                    "Section caution evidence differs")
                    signals.update(cues.split("+"))
                    if (cap, sec, EN) in flagged and lang == TC:
                        both.add((cap, sec))
                    flagged.add((cap, sec, lang))
            t = classify(left, right)
            counts.update(t)
            chapters.update(k for k, v in t.items() if v)
            index.append("\t".join([chapter, version, *(str(t[k]) for k in INDEX_HEADER.strip().split("\t")[2:])]) + "\n")
        if next(tables, None) is not None:
            raise ValueError("Extra editions")
    release.require(next(records, None) is None, "Unused note evidence")
    release.require(all(("151", key) in both for key in ("s26A", "s26B", "s26C")), "Check suspension notes")
    return {
        "release": release.RELEASE, "credit": hkel.CREDIT, "uncompressed_sha256": digest.hexdigest(),
        "chapter_pairs": len(index)-1, "editions": 2*(len(index)-1), "positions": sum(routes.values()),
        "routes": dict(routes), "matched": dict(counts), "chapters_with_match": dict(chapters),
        "note_screen": {"distinct_sections": len({(c,k) for c,k,_ in flagged}), "both_languages": len(both),
                        "cues_by_edition": dict(signals), "sha256": current.text_hash(warnings)},
        "scope": "Conditional operations on paired textual patterns. Families overlap. Review individually.",
        "individually_reviewed_legal_rules": None,
    }, "".join(index)


def verify_or_write(args):
    if args.lookup:
        return lookup(args.directory, *args.lookup)
    if args.lean:
        summary = release.read(REPORT)
        required = ("editions", "positions", "routes", "matched", "chapters_with_match")
        expected = {k: summary[k] for k in required}
        release.require(release.read(args.lean) == expected, "Native Lean pairing or operator counts differ")
        print(f"Lean reproduced {expected['matched']['unions']:,} paired locations and all exclusion counts.")
        return
    if args.stream:
        expected = release.read(REPORT)
        digest = hashlib.sha256()
        with gzip.open(DATA, "rb") as src:
            while chunk := src.read(1024 * 1024):
                digest.update(chunk)
                sys.stdout.buffer.write(chunk)
        release.require(digest.hexdigest() == expected["uncompressed_sha256"], "Bad ledger digest")
        return
    with tempfile.TemporaryDirectory(dir=DATA.parent if args.write else None) as tmp:
        src = DATA
        warnings = CAUTIONS.read_text(encoding="utf-8") if not args.directory else None
        if args.directory:
            src = Path(tmp) / DATA.name
            warnings = extract(args.directory, src)
        result, index = inspect(src, warnings)
        if args.write:
            src.replace(DATA)
            current.write_json(REPORT, result)
            current.save(INDEX, index)
            current.save(CAUTIONS, warnings)
        elif (result != release.read(REPORT) or index != INDEX.read_text(encoding="utf-8")
              or warnings != CAUTIONS.read_text(encoding="utf-8")):
            raise ValueError("Dated norm ledger or summary differs")
    print(f"{result['positions']:,} structural positions, {result['matched']['unions']:,} matched pattern locations.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--from", type=Path, dest="directory", help="the dated release with raw and complete")
    action = parser.add_mutually_exclusive_group(required=True)
    action.add_argument("--write", action="store_true")
    action.add_argument("--check", action="store_true")
    action.add_argument("--stream", action="store_true")
    action.add_argument("--lean", type=Path, help="compare JSON from hknorms")
    action.add_argument("--lookup", nargs=2, metavar=("CHAPTER", "KEY"))
    args = parser.parse_args()
    if not args.directory and (args.write or args.lookup):
        parser.error("A new ledger or local text lookup needs --from DIRECTORY")
    if args.directory and (args.stream or args.lean):
        parser.error("--stream and --lean use the stored data")
    verify_or_write(args)


if __name__ == "__main__":
    try:
        main()
    except (KeyError, ValueError, OSError, zipfile.BadZipFile) as exc:
        sys.exit(f"Norm projection failed. {exc}")
