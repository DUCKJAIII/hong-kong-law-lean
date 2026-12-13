#!/usr/bin/env python3
"""Replay the dated Cap. 151 s. 26N and 151B/C observations. No current-status inference."""
from __future__ import annotations

import argparse
from collections import defaultdict
from datetime import date
import gzip
import hashlib
from pathlib import Path
import re
from typing import NamedTuple
import zipfile

if __package__:
    from . import current, hkel, lookup, provisions, release, scan
else:
    import current
    import hkel
    import lookup
    import provisions
    import release

    import scan

EN, TC = hkel.LANGUAGES
LEAN = current.ROOT / "HKLaw/Societies.lean"
VERSIONS = {"151": "2024-03-23", "151B": "2018-04-26", "151C": "2018-04-26"}
EDITION_SIGNATURE = "f73b71add97f0dc0d609606d1428e9a27d9f48ca9d69b56f33724f86ca8a4515"
# SHA-256 of scan.inner for s.26N, including the historical source notes.
POWER = {
    EN: "633e361882c09c27f63732814edbd16c1651b7c17039cf47f5c4aa73ae3665b9",
    TC: "ff8c151fd779b3b1b4361f356dab0f6ab83caf671b894ed845d1ce0c8edd19d6",
}
PRINCIPAL = ("s26A", "s26B", "s26C", "s26N", "s26N_1", "s26N_1_a", "s26N_1_b",
             "s26N_2", "s26N_3", "s26N_4")


class Event(NamedTuple):
    chapter: str
    subsection: int
    targets: tuple[str, ...]
    effective: date


OBSERVATIONS = (
    Event("151B", 1, ("s26C",), date(1991, 4, 1)),
    Event("151C", 3, ("s26A", "s26B"), date(1991, 8, 16)),
)
TITLES = {
    ("151B", EN): "Societies (Suspension of Section 26C) Order",
    ("151C", EN): "Societies (Suspension of Sections 26A and 26B) Order",
    ("151B", TC): "《社團(第26C條暫停施行)令》",
    ("151C", TC): "《社團(第26A及26B條暫停施行)令》",
}
# Each pattern requires the entire declaration, including target and polarity.
DECLARATIONS = {
    ("151B", EN): r"It is declared that with effect from (.+) section 26C of the "
                  r"Societies Ordinance \(Cap\. 151\) shall cease to be in operation\.",
    ("151C", EN): r"It is declared that with effect from (.+) sections 26A and 26B "
                  r"of the Ordinance shall cease to be in operation\.",
    ("151B", TC): r"現宣布自(.+)起,《社團條例》\(第151章\)第26C條停止施行。",
    ("151C", TC): r"現宣布自(.+)起,本條例第26A及26B條停止施行。",
}


def parse_date(text, lang):
    if lang == EN and (m := re.fullmatch(r"([1-9][0-9]?) (April|August) ([0-9]{4})", text)):
        return date(int(m[3]), {"April": 4, "August": 8}[m[2]], int(m[1]))
    if lang == TC and (m := re.fullmatch(r"([0-9]{4})年([1-9][0-9]?)月([1-9][0-9]?)日", text)):
        return date(int(m[1]), int(m[2]), int(m[3]))
    raise ValueError("Expected a dated suspension in the current language")


def one(node, path):
    hits = node.findall(path)
    if len(hits) != 1:
        raise ValueError(f"Expected one {path}")
    return hits[0]


def section(main, key):
    n = one(main, f"{{*}}section[@temporalId='{key}']")
    number = one(n, "{*}num")
    if (n.get("status") != "operational" or n.get("name") != key
            or number.get("value") != key[1:] or scan.inner(number) != key[1:] + "."
            or len(main.findall(f".//*[@temporalId='{key}']")) != 1):
        raise ValueError(f"Check printed position or XML marker at {key}")
    return n


def check_order(main, event, lang):
    cap = event.chapter
    title = one(main, "{*}docTitle")
    formula = one(main, "{*}enactingFormula")
    authority = one(formula, "{*}ref")
    expected = (f"Cap. 151{',' if cap == '151C' else ''} section 26N({event.subsection})"
                if lang == EN else f"第151章第26N({event.subsection})條")
    if (scan.inner(title) != TITLES[cap, lang] or formula.get("role") != "empoweringSection"
            or authority.get("href") != "/hk/cap151/s26N" or scan.inner(authority) != expected
            or scan.inner(formula) != f"({expected})"):
        raise ValueError(f"Check {cap} title or empowering provision")
    commencement = scan.inner(one(main, "{*}commencementNote"))
    if not (commencement.startswith("[") and commencement.endswith("]")):
        raise ValueError("Expected bracketed order commencement")
    para = section(main, "s2")
    body = one(para, "{*}content")
    if (para.get("role") != "paragraph" or [hkel.local(n.tag) for n in para] != ["num", "heading", "content"]
            or any(hkel.local(n.tag) != "ref" or len(n) for n in body)
            or any(n.get("status", "operational") != "operational" for n in para.iter())
            or [n.get("href") for n in body if n.get("href")] != (["/hk/cap151"] if cap == "151B" else [])):
        raise ValueError(f"Unexpected order paragraph in {cap}")
    match = re.fullmatch(DECLARATIONS[cap, lang], scan.inner(body))
    if (not match or parse_date(match[1], lang) != event.effective
            or parse_date(commencement[1:-1], lang) != event.effective):
        raise ValueError(f"Unexpected declaration or date in {cap}")
    return event.effective


def check_note(main, event, key, lang):
    if key not in event.targets:
        raise ValueError("Wrong section for the suspension order")
    parent = section(main, key)
    note = one(parent, "{*}editorialNote")
    links = [r.get("href") for r in note.iterfind(".//{*}ref") if r.get("href")]
    if note.get("type") != "footnote" or links != ["/hk/cap" + event.chapter]:
        raise ValueError(f"Unexpected order link for {key}")
    title = re.escape(TITLES[event.chapter, lang])
    suffix = event.chapter[-1]
    pattern = (rf"Editorial Note: This section ceased to operate with effect from (.+)—see the "
               rf"{title} \(Cap\. 151 sub\. leg\. {suffix}\)\." if lang == EN else
               rf"編輯附註: 本條自(.+)起停止施行——見{title}\(第151章,附屬法例{suffix}\)。")
    m = re.fullmatch(pattern, scan.inner(note))
    if not m or parse_date(m[1], lang) != event.effective:
        raise ValueError(f"Unexpected cessation note at {key}")
    return key, event.effective


def check_language(roots, lang):
    for cap, root in roots.items():
        fields = scan.document_fields(root)
        if (fields.get("docNumber") != cap or fields.get("docStatus") != "In effect"
                or fields.get("date") != VERSIONS[cap]
                or (fields["root_language"] or "").lower() not in scan.CONTEXT_LANG[lang]):
            raise ValueError(f"Unexpected XML identity for {cap}")
    main = one(roots["151"], "{*}main")
    if current.text_hash(scan.inner(section(main, "s26N"))) != POWER[lang]:
        raise ValueError("Revisit the four limbs of the s. 26N power")
    results = []
    for event in OBSERVATIONS:
        order = one(roots[event.chapter], "{*}main")
        effective = check_order(order, event, lang)
        for key in event.targets:
            _, noted = check_note(main, event, key, lang)
            if noted != effective:
                raise ValueError("Cessation date differs from order")
            results.append((event.chapter, event.subsection, key, effective.isoformat()))
    return results


def editions():
    frozen = release.read(release.SOURCES)
    if frozen["release"] != release.RELEASE or current.release_id(frozen["sources"]) != release.RELEASE:
        raise ValueError("Changed release identity")
    docs = {i: r for cap in VERSIONS for i, r in lookup.documents(cap).items()}
    if current.text_hash("\n".join(r["sha256"] for r in docs.values())) != EDITION_SIGNATURE:
        raise ValueError("Changed XML inventory for Societies Ordinance and orders")
    for doc in docs.values():
        cap = doc["chapter"]
        if (doc["type"] != ("O" if cap == "151" else "S") or doc["principal"] != "151"
                or doc["version"] != VERSIONS[cap] + "T00:00:00" or doc["member_match"] != "exact"
                or provisions.initial(doc) != "unmarked"):
            raise ValueError("Review dated Societies editions")
    return docs


def paths(docs):
    """Check section attributes separately from the unarchived editorial wording."""
    found = defaultdict(list)
    digest = hashlib.sha256()
    prefixes = tuple(f"{i}\t".encode() for i in docs)
    with gzip.open(provisions.DATA, "rb") as stream:
        for raw in stream:
            digest.update(raw)
            if raw.startswith(prefixes):
                i, pos, parent, kind, key, status, scope = raw.decode().rstrip("\n").split("\t")
                found[int(i), key].append((pos, parent, kind, status, scope))
    if digest.hexdigest() != release.read(provisions.RESULT)["uncompressed_sha256"]:
        raise ValueError("Changed provision hierarchy")
    for serial, doc in docs.items():
        for key in PRINCIPAL if doc["chapter"] == "151" else ("s1", "s2"):
            entries = found[serial, key]
            if len(entries) != 1:
                raise ValueError(f"Ambiguous or absent {serial} {key}")
            _, parent, kind, status, scope = entries[0]
            anchor = key.rpartition("_")[0]
            if (kind != ("section", "subsection", "paragraph")[key.count("_")]
                    or scope != "operationalPath" or (not anchor and status != "operational")
                    or (anchor and parent != found[serial, anchor][0][0])):
                raise ValueError(f"Unexpected path at {serial} {key}")


def extract(directory, docs):
    """Validate the frozen manifest and read six members from two authenticated ZIPs."""
    frozen = release.read(release.SOURCES)
    audit_path = directory / "complete/audit.json"
    if current.file_hash(audit_path) != frozen["audit_sha256"]:
        raise ValueError("Audit differs from the dated HKeL release")
    audit = release.read(audit_path)
    if audit["sources"] != frozen["sources"]:
        raise ValueError("Changed archive inventory")
    raw = directory / "raw"
    checked = {}
    for lang in hkel.LANGUAGES:
        meta, entries = hkel.read_catalogue(raw, lang, "all")
        if meta != frozen["sources"][lang]:
            raise ValueError("Unexpected listing identity")
        archive_name = audit["chapters"]["151"][lang]["archive"]
        expected = meta["archives"][archive_name]
        roots = {}
        with (raw / archive_name).open("rb") as source:
            if hkel.digest_stream(source, hkel.MAX_ZIP) != expected:
                raise ValueError(f"Different archive for {lang}")
            source.seek(0)
            with zipfile.ZipFile(source) as archive:
                hkel.xml_members(archive)
                for doc in docs.values():
                    if doc["language"] != lang:
                        continue
                    cap = doc["chapter"]
                    row = audit["chapters"][cap][lang]
                    if (row["archive"] != archive_name or row["sha256"] != doc["sha256"]
                            or any(row[k] != v for k, v in entries[cap].items())):
                        raise ValueError(f"Changed listing for {cap}")
                    with archive.open(row["member"]) as f:
                        data = f.read(hkel.MAX_XML + 1)
                    if (len(data) != int(doc["bytes"]) or len(data) > hkel.MAX_XML
                            or hashlib.sha256(data).hexdigest() != doc["sha256"]):
                        raise ValueError(f"Different member for {cap} {lang}")
                    roots[cap] = hkel.parse_xml(data, row["filename"])
        checked[lang] = check_language(roots, lang)
    if checked[EN] != checked[TC]:
        raise ValueError("Different English and Chinese suspension evidence")
    return checked[EN]


def check_lean(source):
    for item in OBSERVATIONS:
        change = {("s26C",): "suspendC", ("s26A", "s26B"): "suspendAB"}[item.targets]
        expected = f"def cap{item.chapter} : Order := ⟨{item.effective:%Y%m%d}, .{change}, some true⟩"
        if source.splitlines().count(expected) != 1:
            raise ValueError("Dated Lean event differs from evidence")
    if source.splitlines().count("def snapshot : Nat := 20261207") != 1:
        raise ValueError("Check Lean evidence horizon")


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--from", dest="directory", type=Path, help="Complete local dated HKeL release")
    parser.add_argument("--check", required=True, action="store_true")
    args = parser.parse_args(argv)
    docs = editions()
    check_lean(LEAN.read_text(encoding="utf-8"))
    paths(docs)
    print("Cap. 151 s.26N, 151B/C: six edition digests, archived XML markers and Lean dates checked")
    if args.directory:
        for order, basis, key, day in extract(args.directory, docs):
            print(f"Cap. {order} para. 2 under s.26N({basis}): {key} ceased {day} (both texts and notes)")
    else:
        print("Offline check only. Use --from DIRECTORY to replay the two texts and notes.")


if __name__ == "__main__":
    main()
