#!/usr/bin/env python3
"""Replay paired HKeL section notes and their hand-reviewed scope, dated 2026-12-07."""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
from contextlib import ExitStack
import csv
import gzip
import hashlib
from pathlib import Path
import re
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

EN, TC = hkel.LANGUAGES
BOOK = current.ROOT / "data/qualifications_20261207.tsv"
LEAN = current.ROOT / "HKLaw/Qualifications.lean"
REVIEW_SHA = "fcdc4d3bf3c664371875313d68fc5de743a0b6e759fe1de4c35b9dfbe65f4e57"
INPUT_SHA = "be01cfd504ed04fed1694a14f8333070b52dc57120010cff4f26edfd7f973adb"
EDITION_SHA = "5c86a1037f49969e4906ac8954e652c5998e800e1af3e73c71a20a4f0c6c4fdd"
ACTIONS = {
    "readSaving": {"transition", "externalTransition"},
    "readCommencement": {"partialAddition", "partialAmendment"},
    "traceMarker": {"pendingPart", "pendingWhole", "externalPending"},
    "traceOrders": {"suspension"},
    "traceHistory": {"endedSuspension"},
    "testConditions": {"proceeding", "land", "transfer", "residential", "desertion", "marriage",
                       "accident", "struckOff", "exceptConnection", "onlyConnection"},
}
BEGIN = "-- BEGIN reviewed section notes"
END = "-- END reviewed section notes"
SIDES = {EN: "en_", TC: "tc_"}
# Footnote positions for the notes which say only "* Not yet in operation".
STARS = {("448G", "s12"): ["s12_2_c"], ("463", "s3"): ["s3_5"],
         ("561", "s33"): ["s33_4_a"], ("622", "s54"): ["s54_1_a_ii"],
         ("646", "s3"): ["s3_1_e", "s3_3"]}
# The addition is pending even though there is a numbered node under the parent.
INSERTS = {"s4AAC": ["s4AAC_1", "s4AAC_2"], "s5AC": ["s5AC_2_d"],
           "s5S": ["s5S_1_c"], "s19": ["s19_2_b"]}
# Normalized section/subsection hashes include any source notes. They bind the
# controls in the Lean examples to the two selected XML bodies as well as the notes.
BODIES = {
    ("104", "s28_7"): ("78aaa40a7294a7107353e1e1016ffbea699f74af79c216e4381d7aecb363f216",
                       "299678323d96dde4dab0c73fb79a6a04e7ba1550ddfcbdbfc126336426ad4e7d"),
    ("282", "s55_7"): ("e39e428c9e17bae23d70b863893171cc61c9d06440d57cabe47d5736be76006e",
                       "eac6bc730d5b3de8b3331ab0796e00f7fd857f2aba64db2a96562db817237581"),
    ("511", "s45"): ("509c50864bcf53082ed57779bea0bd5ff9d57b0840fda798cbe993ed4906414a",
                     "008e302bbc923399b2f9daef9bba90262905bd16b8813906907035cc74407101"),
    ("511", "s47"): ("97aa339016525ac0c6f04e1be103fab8b4b0e282102bf524438f74dfec25e92e",
                     "76f821698ed1705b04877705ee05fff9990e8fe61db3cfe89ff303d63a728a9c"),
    ("511", "s48"): ("25229c2a43e11ed38197b31c692075ca8f637063b9297e0bbccde51acdf4e216",
                     "ce81b8b471656448b2936e5b1070dcd05293a9e1fa5f7d48beee28bbce8fd54d"),
}


def read_table(path, expected):
    if current.file_hash(path) != expected:
        raise ValueError(f"Review the changed input {path.name} before generating Lean")
    with path.open(encoding="utf-8") as stream:
        return list(csv.DictReader(stream, delimiter="\t"))


def classify_pair(en, tc):
    """Two cue hits, two notes with just one hit, or no matching Chinese note."""
    left, right = en["cues"] != "-", tc["cues"] != "-"
    if not (left or right):
        raise ValueError("Expected a cue in at least one language")
    for side, hit in ((en, left), (tc, right)):
        digest = side["notes_sha256"]
        if not (re.fullmatch("[a-f0-9]{64}", digest) or (not hit and digest == "-")):
            raise ValueError("A cue needs authenticated note text")
    if left and right:
        return "bothCues"
    if en["notes_sha256"] == "-":
        raise ValueError("Unexpected absence of English note")
    return "englishNoteOnly" if tc["notes_sha256"] == "-" else "singleCue"


def paired(rows, warnings, editions):
    """Exact coverage of the prior screen, without assuming aligned XML positions."""
    seen, hits, addresses = set(), [], {}
    for row in rows:
        key = cap, section = row["chapter"], row["section"]
        if key in seen or row["kind"] not in ACTIONS.get(row["action"], set()):
            raise ValueError(f"Duplicate location or wrong review action at {key}")
        seen.add(key)
        evidence = []
        for lang, prefix in SIDES.items():
            side = {k.removeprefix(prefix): v for k, v in row.items() if k.startswith(prefix)}
            ed, pos = int(side["edition"]), int(side["position"])
            doc = editions.get(ed, {})
            if ((doc.get("chapter"), doc.get("language")) != (cap, lang) or
                    provisions.initial(doc) != "unmarked" or doc["member_match"] != "exact" or
                    pos <= 0 or (ed, pos) in addresses):
                raise ValueError(f"Changed or ambiguous edition address at {key} {lang}")
            addresses[ed, pos] = row, lang
            if side["cues"] != "-":
                hits.append(dict(chapter=cap, language=lang, section=section, **side))
            evidence.append(side)
        if (classify_pair(*evidence) != row["pair"] or
                (row["pair"] == "englishNoteOnly") != (key == ("4", "s21F"))):
            raise ValueError(f"Check paired-note coverage at {key}")
    if sorted(hits, key=lambda r: (int(r["edition"]), int(r["position"]))) != warnings:
        raise ValueError("Cue hits differ from section-cautions.tsv")
    return addresses


def check_hierarchy(addresses):
    """Authenticate both routes even when the screen retained only one side."""
    digest = hashlib.sha256()
    unmatched = set(addresses)
    edition_ids = {str(ed).encode() for ed, _ in addresses}
    with gzip.open(provisions.DATA, "rb") as stream:
        for line in stream:
            digest.update(line)
            if line.partition(b"\t")[0] not in edition_ids:
                continue
            ed, pos, _, kind, key, status, scope = line.decode().rstrip("\n").split("\t")
            loc = int(ed), int(pos)
            if loc in addresses:
                if (loc not in unmatched or (kind, key, status, scope) !=
                        ("section", addresses[loc][0]["section"], "operational", "operationalPath")):
                    raise ValueError(f"Unexpected section path at {loc}")
                unmatched.remove(loc)
    if unmatched or digest.hexdigest() != release.read(provisions.RESULT)["uncompressed_sha256"]:
        raise ValueError("Missing section or changed hierarchy")


def one(section, key):
    nodes = [node for node in section.iter() if node.get("temporalId") == key]
    if len(nodes) != 1:
        raise ValueError(f"Check unique location {key}")
    return nodes[0]


def accident_markers(n, lang, notes):
    body = one(n, "s55_7")
    others = [x.get("temporalId") for x in n if x.get("temporalId") and "††" in scan.inner(x)]
    expected = "†† Commencement date: 1 January 1997." if lang == EN else "†† 生效日期:1997年7月1日。"
    identity = "67 of 1996" if lang == EN else "1996年第67號"
    if (others != ["s55_7"] or scan.inner(body).count("††") != 1 or identity not in scan.inner(body)
            or " ".join(notes).count("††") != 1 or expected not in " ".join(notes)):
        raise ValueError("Check the double dagger in s. 55(7) against the Gazette")


def execution_scope(n, section, lang):
    body = one(n, section + "_3")
    text = scan.inner(body)
    token = ("this section" if lang == EN else "本條的規定" if section == "s47" else "本條例的規定")
    reference = "section 45" if lang == EN else "第45條"
    if (section not in ("s47", "s48") or text.count(token) != 1 or text.count(reference) != 1
            or hkel.local(body.tag) != "subsection"):
        raise ValueError("Revisit the statutory scope comparison in Cap. 511")


def inspect(row, lang, n):
    cap, section = row["chapter"], row["section"]
    texts = [scan.inner(x) for x in n.iterfind(".//{*}editorialNote")]
    digest = current.text_hash("\0".join(texts)) if texts else "-"
    if (scan.printed_path("section", n, "") != section or digest != row[SIDES[lang] + "notes_sha256"]
            or (norms.note_cues(texts) or "-") != row[SIDES[lang] + "cues"]):
        raise ValueError(f"Different section number, note or cue at {cap} {section} {lang}")
    if (cap, section) in STARS:
        marked = [x.get("temporalId") for x in n.iter() if x.get("temporalId")
                  and scan.inner(x).startswith("*")]
        if marked != STARS[cap, section]:
            raise ValueError(f"Inspect the marked subprovision of {cap} {section}")
    if cap == "571" and section == "s101A":
        terms = [x for x in n.iterfind(".//{*}def") if scan.inner(x).startswith("#")]
        limbs = [x for x in n.iterfind(".//{*}paragraph") if scan.inner(x).startswith("#")]
        if (len(terms), len(limbs)) != (12, 3):
            raise ValueError("Check marked definitions and paragraphs in 571")
    if cap == "156":
        text = "Addition not yet in operation" if lang == EN else "增補尚未實施"
        if (scan.inner(n).count(text) != len(INSERTS.get(section, [])) or
                any(text not in scan.inner(one(n, key)) for key in INSERTS.get(section, []))):
            raise ValueError("Check inline addition markers in Cap. 156")
    if row["kind"] == "transfer":
        text = "130 of 2007" if lang == EN else "2007年第130號法律公告"
        if row["pair"] == "englishNoteOnly" and lang == TC:
            if text not in scan.inner(one(n, "s21F_3A")):
                raise ValueError("Check the Chinese amendment history in 4 s. 21F(3A)")
        elif not any(text in t and "(12)" in t for t in texts):
            raise ValueError("Check L.N. 130/2007 para. (12) pointer")
    if cap == "542" and section in ("s3", "s67"):
        history = one(n, "s3_2A...2B" if section == "s3" else "s67_4")
        if ("Repealed" if lang == EN else "廢除") not in scan.inner(history):
            raise ValueError("Recheck repealed historical targets in Cap. 542")
    if cap == "282" and section == "s55":
        accident_markers(n, lang, texts)
    if cap == "511" and section in ("s47", "s48"):
        execution_scope(n, section, lang)
    for (chapter, key), hashes in BODIES.items():
        if (cap, section) == (chapter, key.split("_")[0]):
            if current.text_hash(scan.inner(one(n, key))) != hashes[hkel.LANGUAGES.index(lang)]:
                raise ValueError(f"Review {chapter} {key} {lang} source text")


def replay(directory, editions, addresses, meta):
    audit_path = directory / "complete/audit.json"
    if current.file_hash(audit_path) != meta["audit_sha256"]:
        raise ValueError("Audit differs from the dated HKeL release")
    audit, raw = release.read(audit_path), directory / "raw"
    if audit["sources"] != meta["sources"]:
        raise ValueError("Changed archive inventory")
    grouped = defaultdict(dict)
    for ed, pos in addresses:
        grouped[ed][pos] = addresses[ed, pos][0]
    archives, listings = {}, {}
    with ExitStack() as stack:
        for lang in hkel.LANGUAGES:
            summary, listings[lang] = hkel.read_catalogue(raw, lang, "all")
            if summary != meta["sources"][lang]:
                raise ValueError("Unexpected listing identity")
        for cap in sorted({editions[ed]["chapter"] for ed in grouped}):
            pair = {}
            versions = audit["chapters"][cap]
            for lang in hkel.LANGUAGES:
                info = versions[lang]
                filename = info["archive"]
                if any(info[k] != v for k, v in listings[lang][cap].items()):
                    raise ValueError("Unexpected chapter metadata")
                if filename not in archives:
                    stream = stack.enter_context((raw / filename).open("rb"))
                    if hkel.digest_stream(stream, hkel.MAX_ZIP) != meta["sources"][lang]["archives"][filename]:
                        raise ValueError("Unexpected archive bytes")
                    stream.seek(0)
                    archives[filename] = stack.enter_context(zipfile.ZipFile(stream))
                    hkel.xml_members(archives[filename])
                with archives[filename].open(info["member"]) as source:
                    data = source.read(hkel.MAX_XML + 1)
                if len(data) > hkel.MAX_XML or hashlib.sha256(data).hexdigest() != info["sha256"]:
                    raise ValueError(f"Wrong XML for {cap} {lang}")
                pair[lang] = hkel.parse_xml(data, info["filename"])
            if not role_scan.active_pair(cap, versions, pair):
                raise ValueError(f"Check XML identity or version in {cap}")
            for ed in (i for i in grouped if editions[i]["chapter"] == cap):
                doc = editions[ed]
                lang, expected = doc["language"], grouped[ed]
                if doc["sha256"] != versions[lang]["sha256"]:
                    raise ValueError(f"Different edition of {cap} {lang}")
                seen = Counter()
                keys = {row["section"] for row in expected.values()}
                for n, (_, pos, _, kind, key, status, scope) in provisions.walk(pair[lang], doc, ed):
                    if kind == "section" and key in keys:
                        seen[key] += 1
                        if (int(pos) not in expected or expected[int(pos)]["section"] != key or
                                status != "operational" or scope != "operationalPath"):
                            raise ValueError(f"Inspect section position {ed}:{pos}")
                        inspect(expected[int(pos)], lang, n)
                if seen != Counter(keys):
                    raise ValueError(f"Duplicate or missing sections in {cap} {lang}")


def generated(source, rows):
    if source.count(BEGIN) != 1 or source.count(END) != 1 or source.index(BEGIN) >= source.index(END):
        raise ValueError("Expected a single delimited Lean inventory")
    lines = [f'  ⟨"{r["chapter"]}", "{r["section"]}", .{r["kind"]}, .{r["pair"]}, '
             f'"{r["target"]}", "{r["authority"]}"⟩' for r in rows]
    inventory = "def inventory : List Annotation := [\n" + ",\n".join(lines) + "\n]\n"
    return source.split(BEGIN)[0] + BEGIN + "\n" + inventory + END + source.split(END)[1]


def check(directory=None, write=False):
    rows = read_table(BOOK, REVIEW_SHA)
    warnings = read_table(norms.CAUTIONS, INPUT_SHA)
    editions = dict(enumerate(read_table(release.EDITION, EDITION_SHA), 1))
    meta = release.read(release.SOURCES)
    if (meta["release"] != release.RELEASE or current.release_id(meta["sources"]) != release.RELEASE
            or meta["editions_sha256"] != EDITION_SHA):
        raise ValueError("Changed release identity")
    addresses = paired(rows, warnings, editions)
    check_hierarchy(addresses)
    if directory is not None:
        replay(directory, editions, addresses, meta)
    source = LEAN.read_text(encoding="utf-8")
    expected = generated(source, rows)
    if write:
        current.save(LEAN, expected)
    elif source != expected:
        raise ValueError("The Lean review inventory differs from the curated evidence")
    return len(addresses), len(warnings), Counter(r["pair"] for r in rows)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--from", metavar="RELEASE_DIR", type=Path, dest="directory")
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check", action="store_true")
    mode.add_argument("--write", action="store_true", help="refresh only the generated Lean inventory")
    args = parser.parse_args()
    try:
        locations, cues, pairs = check(args.directory, args.write)
    except (OSError, ValueError, KeyError, zipfile.BadZipFile) as exc:
        parser.error(str(exc))
    print(f"{locations} positions, {cues} cue hits, {sum(pairs.values())} paired locations "
          f"({pairs['bothCues']} paired cues, {pairs['singleCue']} single cue with notes in both, "
          f"{pairs['englishNoteOnly']} English note only), "
          + ("XML replayed" if args.directory else "offline evidence checked"))


if __name__ == "__main__":
    main()
