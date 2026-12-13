#!/usr/bin/env python3
"""Verify bilingual HKeL section histories in the 7 December 2026 snapshot."""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
import csv
import io
from pathlib import Path
import re
import sys
from typing import NamedTuple
import zipfile

if __package__:
    from . import current, hkel, norms, release, role_scan, scan
else:
    import current
    import hkel
    import norms
    import release
    import role_scan
    import scan

EN, TC = hkel.LANGUAGES
require = release.require
TABLE = current.ROOT / "data/renumbering_20261207.tsv"
RESULT = current.ROOT / "results/renumbering.json"
LEAN = current.ROOT / "HKLaw/Renumbering.lean"
SHA256 = "eff63f2726edea8d37203558719339c61b5a2451ccbca2370476e463bdc0a0f2"
HOST = re.compile(r"s[0-9]+[A-Z]*")
CUES = {
    EN: re.compile(r"previously appeared|re-enacted|renumbered|re-?number", re.I),
    TC: re.compile(r"重編|重新?制定|重新制訂|原為第|以往曾在|先前見於"),
}
# The dates qualify separate starred text in the same XML element. Never use
# these to date the renumbering. Keep them in the fingerprints of the notes.
STARRED = {
    ("1117", "s6"): {EN: "* Commencement date: 18 April 2008.", TC: "* 生效日期 : 2008年4月18日。"},
    ("1117", "s26"): {EN: "* Commencement date: 17 February 1967.", TC: "* 生效日期..1967年2月17日。"},
}
OLD = r"(?P<old>[1-9][0-9]*[A-Z]*)"
NEW = r"(?P<new>[1-9][0-9]*[A-Z]*)"
CAP = r"(?P<cap>[1-9][0-9]*)"
EN_ACT = r"(?P<num>[1-9][0-9]*) of (?P<year>[0-9]{4}) s\. (?P<sec>[1-9][0-9]*)"
TC_ACT = r"(?P<year>[0-9]{4})年第(?P<num>[1-9][0-9]*)號第(?P<sec>[1-9][0-9]*)條"
PATTERNS = {
    EN: (
        ("renumbered", "former", rf"The original section {OLD} (?:was|has been) renumbered as section {NEW}—see {EN_ACT}\."),
        ("renumbered", "destination", rf"This section was originally section {OLD} but has been renumbered as section {NEW}—see {EN_ACT}\."),
        ("reenacted", "destination", rf"This provision previously appeared in s\. {OLD}\. By virtue of {EN_ACT}, it was re-enacted as s\. {NEW}\."),
        ("reenacted", "destination", rf"(?:\* )?This provision previously appeared in (?:s\.|section) {OLD} of Cap\. {CAP}\. By (?:virtue of )?{EN_ACT}, it was re-enacted as s\. {NEW} of this Ordinance\."),
    ),
    TC: (
        ("renumbered", "former", rf"原來的第{OLD}條已重編為第{NEW}條\s*——見{TC_ACT}。"),
        ("renumbered", "destination", rf"本條原為第{OLD}條,現已重編為第{NEW}條\s*——見{TC_ACT}。"),
        ("reenacted", "destination", rf"本條原為第{OLD}條,後憑藉{TC_ACT}重新制訂為第{NEW}條。"),
        ("reenacted", "destination", rf"本條文先前見於第{CAP}章第{OLD}條,但憑藉{TC_ACT}重制定為本條例的第{NEW}條。"),
        ("reenacted", "destination", rf"(?:\* )?(?:本條文以往曾?在|此條文以前曾於)第{CAP}章第{OLD}條出現。憑藉{TC_ACT},(?:現|此條文)重新制定為本條例第{NEW}條。"),
    ),
}


class Claim(NamedTuple):
    kind: str
    role: str
    former_cap: str
    former: str
    destination_cap: str
    destination: str
    amendment: str


class Row(NamedTuple):
    chapter: str
    host: str
    version: str
    claim: Claim
    former_status: str
    former_basis: str
    note_en_sha256: str
    note_tc_sha256: str


HEADER = (*Row._fields[:3], *Claim._fields, *Row._fields[4:])


def parse(cap, host, lang, text):
    """Recognize complete statements, including the direction, in each language."""
    prefix = "Editorial Note:" if lang == EN else "編輯附註:"
    require(text.startswith(prefix), f"Unexpected note prefix at {cap} {host}")
    body = text[len(prefix):].strip()
    if (cap, host) in STARRED:
        suffix = STARRED[cap, host][lang]
        require(body.endswith(suffix), f"Review separate star at {cap} {host}")
        body = body.removesuffix(suffix).rstrip()
    for kind, role, pattern in PATTERNS[lang]:
        if m := re.fullmatch(pattern, body):
            old_cap = m.groupdict().get("cap", cap)
            event = f"{m['year']}/{m['num']}/{m['sec']}"
            claim = Claim(kind, role, old_cap, "s" + m["old"], cap, "s" + m["new"], event)
            require(host == (claim.former if role == "former" else claim.destination),
                    f"Note belongs to a different address at {cap} {host}")
            return claim
    raise ValueError(f"Unrecognized {lang} movement at {cap} {host}")


def hrefs(node):
    return [r.get("href") for r in node.iterfind(".//{*}ref[@href]")]


def pair(cap, host, notes):
    values = {}
    for lang in hkel.LANGUAGES:
        note = notes[lang]
        text = scan.inner(note)
        claim = parse(cap, host, lang, text)
        expected = [] if claim.former_cap == cap else ["/hk/cap" + claim.former_cap]
        expected.append("/hk/" + claim.amendment.rsplit("/", 1)[0])
        require(hrefs(note) == expected, f"Unexpected {lang} links at {cap} {host}")
        values[lang] = claim, current.text_hash(text)
    require(values[EN][0] == values[TC][0], f"Language disagreement at {cap} {host}")
    return values[EN][0], values[EN][1], values[TC][1]


def one(items, where):
    require(len(items) == 1, f"Expected one {where}, found {len(items)}")
    return items[0]


def body_sections(root):
    """Check printed numbers independently of their XML identifiers."""
    stack = list(root.findall("{*}main"))
    while stack:
        node = stack.pop()
        tag = hkel.local(node.tag)
        if tag == "section":
            yield node
        elif tag not in scan.OMIT:
            stack.extend(node)


def section(root, ident, status="operational"):
    body = list(body_sections(root))
    hits = [s for s in body if s.get("temporalId") == ident]
    printed = [s for s in body if scan.printed_path("section", s, "") == ident]
    if status == "absent":
        require(not hits and not printed, f"Former number {ident} still present")
        return None
    node = one(hits, ident)
    require(printed == hits and node.get("status") == status and
            node.find("{*}num").get("value") == ident[1:], f"Review number or status of {ident}")
    return node


def basis(node, lang, citation, change="added"):
    """Check a *direct* source note. Nested subsection amendments do not suffice."""
    year, num, sec = citation.split("/")
    if lang == EN:
        label = f"{num} of {year} s. {sec}"
        cue = ("added " if change == "added" else "repealed ") + label
    else:
        label = f"{year}年第{num}號第{sec}條"
        cue = "由" + label + ("增補" if change == "added" else "廢除")
    matches = [n for n in node.findall("{*}sourceNote")
               if cue.lower() in scan.inner(n).lower() and
               any(r.get("href") == f"/hk/{year}/{num}" and scan.inner(r) == label
                   for r in n.iterfind(".//{*}ref"))]
    one(matches, f"{lang} {change} citation {citation}")


def former_site(cap, ident, docs):
    if cap == "1" and ident == "s88A":
        status, citation = "absent", "-"
    elif cap == "1" and ident in {"s91", "s91A", "s93", "s94", "s95", "s96", "s97", "s100"}:
        status, citation = "repealed", "1993/89/27"
    else:
        status, citation = "operational", {"1": "1995/88/2", "1117": "2008/5/8",
                                           "290": "2004/28/32"}[cap]
    for lang, root in docs.items():
        node = section(root, ident, status)
        if node is None:
            continue
        if cap == "290":
            part = one(root.findall(".//{*}part[@temporalId='P7']"), "Cap. 290 Part 7")
            require(node in list(part), "Recheck insertion of s. 25 in Part 7")
            node = part
        basis(node, lang, citation, "repealed" if status == "repealed" else "added")
    return status, citation


def controls(selected):
    """Independent controls from both XML editions. No control adds an edge."""
    for lang in hkel.LANGUAGES:
        igco, procedure, adoption, schools, health = (
            selected[c][lang] for c in ("1", "221", "290", "1117", "599"))
        basis(section(igco, "s81"), lang, "1995/88/2")
        basis(section(procedure, "s101B", "repealed"), lang, "1996/49/4", "repealed")
        basis(section(igco, "s92", "repealed"), lang, "1993/89/26", "repealed")
        basis(section(procedure, "s101J"), lang, "1993/89/33")
        definitions = section(schools, "s2")
        citation = "section 5(1)" if lang == EN else "第5(1)條"
        board = one([d for d in definitions.iterfind(".//{*}def")
                     if any(scan.inner(r) == citation and r.get("href") is None
                            for r in d.iterfind(".//{*}ref"))], "Board definition")
        basis(board, lang, "2008/5/4")
        target = section(schools, "s5")
        sub = one(target.findall("{*}subsection[@temporalId='s5_1']"), "s. 5(1)")
        require(scan.printed_path("subsection", sub, "s5") == "s5_1", "Review printed s. 5(1)")
        require(not section(schools, "s18").findall("{*}subsection"), "Recheck s. 18(1)")
        para = one(section(adoption, "s20J").findall(".//{*}paragraph[@temporalId='s20J_2_a']"),
                   "s. 20J(2)(a)")
        require(("Article 25 of the Convention" if lang == EN else "《公約》第25條") in scan.inner(para),
                "Review treaty reference in Cap. 290")
        saving = section(health, "s17")
        note = one(saving.findall("{*}editorialNote"), "Cap. 599 s. 17 note")
        require(hrefs(note) == ["/hk/cap599B"] and
                hrefs(one(saving.findall("{*}leadIn"), "Cap. 599 s. 17 introduction")) == ["/hk/cap141A"],
                "Review instrument cross-mention")


def extract(directory):
    """Select by cues in either language before consulting the directed claims."""
    selected, candidates, count = {}, {}, Counter()
    for cap, meta, docs in role_scan.pairs(directory, norms.frozen(directory)):
        if not role_scan.active_pair(cap, meta, docs):
            continue
        matches = defaultdict(set)
        for lang in hkel.LANGUAGES:
            for node in docs[lang].iterfind(".//{*}section"):
                host = node.get("temporalId", "")
                if node.get("status") != "operational" or not HOST.fullmatch(host):
                    continue
                for note in node.iterfind(".//{*}editorialNote"):
                    count[lang] += 1
                    if CUES[lang].search(scan.inner(note)):
                        require(lang not in matches[host], f"Duplicate cue at {cap} {host}")
                        matches[host].add(lang)
        if matches:
            selected[cap] = docs
        for host, languages in matches.items():
            candidates[cap, host] = languages, meta[EN]["version"][:10]
    require(count == {EN: 1470, TC: 1702}, "Operational editorial-note universe changed")
    require(candidates.pop(("599", "s17"))[0] == {TC}, "Expected subsidiary instrument control")
    controls(selected)
    rows = []
    for (cap, host), (languages, version) in sorted(candidates.items()):
        require(languages == {EN, TC}, f"Unpaired note at {cap} {host}")
        notes = {lang: one(section(root, host).findall("{*}editorialNote"), f"{cap} {host} note")
                 for lang, root in selected[cap].items()}
        claim, en, tc = pair(cap, host, notes)
        status, source = former_site(claim.former_cap, claim.former, selected[claim.former_cap])
        rows.append(Row(cap, host, version, claim, status, source, en, tc))
    return rows


def render(rows):
    output = io.StringIO(newline="")
    writer = csv.writer(output, dialect="excel-tab", lineterminator="\n")
    writer.writerow(HEADER)
    for row in rows:
        writer.writerow((*row[:3], *row.claim, *row[4:]))
    return output.getvalue()


def decode(text):
    reader = csv.reader(io.StringIO(text), dialect="excel-tab", strict=True)
    require(tuple(next(reader, [])) == HEADER, "Unexpected movement columns")
    rows = []
    for record in reader:
        require(len(record) == len(HEADER), "Wrong movement field count")
        rows.append(Row(*record[:3], Claim(*record[3:10]), *record[10:]))
    require(render(rows) == text, "Expected canonical TSV")
    return rows


def pinned():
    meta = release.read(release.SOURCES)
    require(meta["release"] == release.RELEASE == current.release_id(meta["sources"])
            and current.file_hash(release.EDITION) == meta["editions_sha256"], "Changed edition index")
    rows = release.checked_rows(release.EDITION.read_text(encoding="utf-8"))
    return {(r["chapter"], r["language"]): r for r in rows}


EVENTS = {
    "1993/89/27": ("igco", "reenacted", "1"),
    "2004/28/31": ("adoption", "renumbered", "290"),
    "2008/5/3": ("schools", "renumbered", "1117"),
}


def validate(rows, editions):
    """One movement per former address, with exactly its observed note roles."""
    hosts = set()
    groups = defaultdict(list)
    for row in rows:
        c = row.claim
        host = row.chapter, row.host
        old = c.former_cap, c.former
        new = c.destination_cap, c.destination
        require(host not in hosts and old != new and c.role in {"former", "destination"}
                and host == (old if c.role == "former" else new), "Duplicate or misplaced note")
        require(HOST.fullmatch(c.former) and HOST.fullmatch(c.destination)
                and re.fullmatch(r"[1-9][0-9]*", c.destination_cap), "Invalid section address")
        require(c.amendment in EVENTS and EVENTS[c.amendment][1:] == (c.kind, c.former_cap)
                and (c.kind != "renumbered" or c.former_cap == c.destination_cap),
                "Unknown authority or direction")
        require(row.former_status in {"absent", "repealed", "operational"}
                and (row.former_basis == "-") == (row.former_status == "absent")
                and all(re.fullmatch("[a-f0-9]{64}", h) for h in row[-2:]), "Invalid evidence")
        for lang in hkel.LANGUAGES:
            ed = editions[row.chapter, lang]
            require(ed["version"][:10] == row.version and ed["type"] == "O" and ed["status_code"] == "1"
                    and ed["current"] in {"true", "1"} and ed["pencil_marked"] in {"false", "0"},
                    f"Edition changed at {host}")
        hosts.add(host)
        groups[old].append(row)
    require(list(rows) == sorted(rows), "Movement order changed")
    moves = []
    destinations = set()
    for old, group in sorted(groups.items(), key=lambda item: (int(item[0][0]), item[0][1])):
        row = group[0]
        c = row.claim
        destination = c.destination_cap, c.destination
        roles = ["destination", "former"] if c.kind == "renumbered" else ["destination"]
        require(sorted(r.claim.role for r in group) == roles and
                all(r.claim._replace(role=c.role) == c and r[4:6] == row[4:6] for r in group),
                f"Missing or inconsistent companion at {old}")
        require(destination not in destinations, f"Two moves to {destination}")
        require(c.kind != "renumbered" or row.former_status == "operational", "Check reuse")
        destinations.add(destination)
        moves.append(next(r for r in group if r.claim.role == "destination"))
    require(not destinations.intersection(groups), "Chain requires independent review")
    return moves


def summary(rows, moves):
    return {
        "release": release.RELEASE,
        "date": "2026-12-07",
        "source": hkel.CREDIT,
        "projection_sha256": current.text_hash(render(rows)),
        "operational_editorial_notes_screened": {EN: 1470, TC: 1702},
        "cue_hits": {EN: len(rows), TC: len(rows) + 1},
        "paired_section_notes": len(rows),
        "hosts_by_chapter": dict(Counter(r.chapter for r in rows)),
        "distinct_moves": len(moves),
        "by_amendment": dict(Counter(r.claim.amendment for r in moves)),
        "by_kind": dict(Counter(r.claim.kind for r in moves)),
        "across_chapters": sum(r.claim.former_cap != r.claim.destination_cap for r in moves),
        "former_status": dict(Counter(r.former_status for r in moves)),
        "former_operational_addition": dict(Counter(r.former_basis for r in moves
                                                     if r.former_status == "operational")),
        "controls_outside_move_count": {
            "599/s17": "Extra TC cue covers Cap. 141A and Cap. 599B, not a section move",
            "1/s81": "1993 committee text includes 221/s101B, now marked repealed by 1996/49/4",
            "1/s92": "Repealed by 1993/89/26, 221/s101J added by 1993/89/33",
            "1117/s2": "Board definition cites s5_1. No subsection (1) at s18",
            "290/s20J_2_a": "Convention Article 25",
        },
    }


START = "-- BEGIN generated moves\n"
END = "-- END generated moves\n"


def with_projection(text, moves):
    require(text.count(START) == text.count(END) == 1, "Missing Lean evidence markers")
    before, after = text.split(START)
    _, after = after.split(END)
    literals = []
    for row in moves:
        c = row.claim
        event = EVENTS[c.amendment][0]
        literals.append(f'  ⟨⟨{c.former_cap}, "{c.former}"⟩, ⟨{c.destination_cap}, "{c.destination}"⟩, '
                        f'.{event}, .{row.former_status}⟩')
    return before + START + "def moves : List Move := [\n" + ",\n".join(literals) + "]\n" + END + after


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--from", dest="directory", type=Path, help="Dated release with raw/ and complete/")
    parser.add_argument("--check", action="store_true", help="Compare all outputs without writing")
    args = parser.parse_args(argv)
    if not args.check and not args.directory:
        parser.error("Use --from DIRECTORY to regenerate, or --check for the offline evidence check")
    try:
        editions = pinned()
        rows = extract(args.directory) if args.directory else decode(TABLE.read_bytes().decode("utf-8"))
        moves = validate(rows, editions)
        report = summary(rows, moves)
        require(report["projection_sha256"] == SHA256, "Review changed section histories")
        files = {TABLE: render(rows), RESULT: release.dumps(report),
                 LEAN: with_projection(LEAN.read_bytes().decode("utf-8"), moves)}
        for path, text in files.items():
            if args.check:
                require(path.read_bytes() == text.encode("utf-8"), f"Stale file {path.name}")
            else:
                path.write_bytes(text.encode("utf-8"))
        method = "verified XML" if args.directory else "frozen evidence"
        print(f"Section histories from {method} · {len(rows)} note pairs · {len(moves)} distinct moves")
    except (OSError, ValueError, KeyError, TypeError, csv.Error, zipfile.BadZipFile) as error:
        print(f"Renumbering check failed: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
