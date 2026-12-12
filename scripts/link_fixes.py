#!/usr/bin/env python3
"""Review three anchored href alternatives. Never writes or serializes a changed document."""

from __future__ import annotations

import argparse
from copy import deepcopy
import csv
from dataclasses import dataclass
import hashlib
import json
from pathlib import Path
import sys
import zipfile

if __package__:
    from . import current, hkel, release, scan
else:
    import current
    import hkel
    import release
    import scan


REPORT = current.ROOT / "results/link-fixes.json"
LANG = hkel.LANGUAGES
require = release.require


@dataclass(frozen=True)
class Case:
    chapter: str
    source_date: str
    anchor: str
    context: str
    labels: tuple[str, str]
    language: str
    old: str
    new: str
    target: str
    target_date: str
    corroboration: str
    text_sha256: str


# The final digest covers the parsed character data of the affected edition only.
# Original XML byte digests for both languages come from the dated edition map.
CASES = (
    Case("112", "2026-11-13", "s14A_4", "def", ("Cap. 622", "第622章"),
         "en", "/hk/cap32", "/hk/cap622", "622", "2026-11-16", "s357_3",
         "92dc9a61368139ce9f039a33f2f0898f7280e04db98df7be74ff12d38199e50a"),
    Case("117", "2026-11-16", "s29B_11_a", "content", ("Cap. 177", "第177章"),
         "zh-Hant", "/hk/cap77", "/hk/cap177", "177", "2018-04-26", "s1",
         "dc308877341bce227727d10d4fde9b49344ebe69f3869e7cc322a8a9b3f5b8c2"),
    Case("594B", "2021-07-02", "sch2A", "note", ("s. 4D", "第4D條"),
         "zh-Hant", "/hk/cap594D/s4D", "/hk/cap594B/s4D", "594B", "2021-07-02", "s4D",
         "e94bd5710e3a6714b880866a5a6f1003d3c53ded93445f233065347822db1eea"),
)
TARGET_WORDS = {
    "622": ("wholly owned subsidiary", "全資附屬公司"),
    "177": ("Registration of Persons Ordinance", "人事登記條例"),
    "594B": ("Schedule 2A", "附表2A"),
}


def unique(items, label):
    hits = list(items)
    require(len(hits) == 1, f"Expected one {label}, found {len(hits)}")
    return hits[0]


def point(root, key, lang):
    """Require both the exact temporalId and the corresponding printed path."""
    main = unique(root.findall("{*}main"), "main")
    found = []
    stack = [(main, "", "")]
    while stack:
        node, path, status = stack.pop()
        tag = hkel.local(node.tag)
        if tag in hkel.EXCLUDED_FROM_MAIN:
            continue
        status = node.get("status") or status
        if tag in scan.LEVELS:
            path = scan.printed_path(tag, node, path)
        if node.get("temporalId") == key:
            if key == "sch2A":
                num = node.find("{*}num")
                expected = "Schedule 2A" if lang == "en" else "附表2A"
                require(tag == "schedule" and num is not None and scan.inner(num) == expected,
                        "Wrong printed schedule")
            else:
                require(tag in scan.LEVELS and path == key, f"Wrong printed path for {key}")
            require(status == "operational", f"Inactive {key}")
            found.append(node)
        stack.extend((child, path, status) for child in node)
    return unique(found, key)


def reference(root, case, lang):
    anchor = point(root, case.anchor, lang)
    label = case.labels[LANG.index(lang)]
    ref = unique((r for r in anchor.iter() if hkel.local(r.tag) == "ref" and scan.inner(r) == label),
                 f"{case.anchor} {lang} {label}")
    parent = unique((node for node in anchor if ref in node), "direct citation container")
    require(hkel.local(parent.tag) == case.context, "Wrong citation container")
    expected = case.old if lang == case.language else case.new
    require(ref.text == label and len(ref) == 0 and ref.attrib == {"href": expected},
            f"Unexpected label or attributes at {case.anchor} {lang}")
    if case.context == "def":
        name = "WhollyOwnedSubsidiary" if lang == "en" else "全資附屬公司"
        require(parent.get("name") == name and "357(3)" in scan.inner(parent), "Wrong definition")
    if case.context == "content":
        require(TARGET_WORDS["177"][LANG.index(lang)] in scan.inner(parent), "Wrong ordinance title")
    return ref


def compare_trees(original, trial, ref, case):
    """Check child order, text including tails, all element names and every attribute."""
    edits = 0
    for a, b in zip(original.iter(), trial.iter(), strict=True):
        require((a.tag, len(a), a.text, a.tail) == (b.tag, len(b), b.text, b.tail),
                "Unexpected content or structure change")
        if a is ref:
            require(a.get("href") == case.old and case.old != case.new and
                    b.attrib == {**a.attrib, "href": case.new}, "Wrong trial edit")
            edits += 1
        else:
            require(a.attrib == b.attrib, "Unexpected attribute change")
    require(edits == 1, "Expected one changed href")
    require(current.text_hash("".join(trial.itertext())) == case.text_sha256,
            "Changed or unrecognized character data")


def review_copy(case, documents):
    """Apply one change in memory, verify it, and discard the trial tree."""
    for i, lang in enumerate(LANG):
        destination = point(documents[case.target, lang], case.corroboration, lang)
        require(TARGET_WORDS[case.target][i] in scan.inner(destination), "Unexpected target content")
    sources = {lang: documents[case.chapter, lang] for lang in LANG}
    refs = {lang: reference(tree, case, lang) for lang, tree in sources.items()}
    original = sources[case.language]
    trial = deepcopy(original)
    reference(trial, case, case.language).set("href", case.new)
    compare_trees(original, trial, refs[case.language], case)
    require(refs[case.language].get("href") == case.old, "Original was altered")


def frozen_inputs():
    meta = release.read(release.SOURCES)
    text = release.EDITION.read_text(encoding="utf-8")
    table = current.ROOT / "results/findings.tsv"
    require(meta["release"] == release.RELEASE == current.release_id(meta["sources"])
            and current.text_hash(text) == meta["editions_sha256"]
            and current.file_hash(table) == meta["tables"]["findings.tsv"], "Stale release evidence")
    editions = {(r["chapter"], r["language"]): r for r in release.checked_rows(text)}
    with table.open(encoding="utf-8", newline="") as stream:
        observed = [(r["chapter"], r["language"], r["where"], r["observed"], r["count"], r["check"])
                    for r in csv.DictReader(stream, delimiter="\t") if r["check"] in {"uri_label", "unlisted_uri"}]
    require(sorted(observed) == sorted((c.chapter, c.language, c.anchor, c.old, "1",
              "unlisted_uri" if c.context == "note" else "uri_label") for c in CASES),
            "Unexpected chapter-link observations")
    for c in CASES:
        require(c.new == "/hk/cap" + c.target + ("/s4D" if c.context == "note" else ""),
                "Candidate destination disagrees with scope")
        for lang in LANG:
            require(("594D", lang) not in editions, "Recheck the unlisted chapter")
            for chapter, date in ((c.chapter, c.source_date), (c.target, c.target_date)):
                row = editions[chapter, lang]
                require(row["version"] == date + "T00:00:00" and row["status_code"] == "1"
                        and row["current"] == "true", f"Wrong edition of {chapter}")
    return meta, editions


def validate_xml(raw, edition):
    cap, lang = edition["chapter"], edition["language"]
    require(len(raw) == edition["bytes"] and hashlib.sha256(raw).hexdigest() == edition["sha256"],
            f"XML digest or size mismatch for {cap} {lang}")
    root = hkel.parse_xml(raw, cap)
    fields = scan.document_fields(root)
    xml_lang = "en" if lang == "en" else "zh-Hant-HK"
    require(fields["docNumber"] == cap and fields["identifier"] == f"/hk/cap{cap}!{xml_lang}"
            and fields["root_language"] == fields["main_language"] == xml_lang
            and fields["date"] == edition["version"][:10], f"XML identity mismatch for {cap} {lang}")
    return root


def replay(directory, meta, editions):
    raw = directory / "raw"
    audit_file = directory / "complete/audit.json"
    require(current.file_hash(audit_file) == meta["audit_sha256"], "Different audit")
    audit = release.read(audit_file)
    chapters = {c.chapter for c in CASES} | {c.target for c in CASES}
    documents = {}
    for lang in LANG:
        info, catalogue = hkel.read_catalogue(raw, lang, "all")
        require(info == meta["sources"][lang] and "594D" not in catalogue, "Different catalogue")
        for name in sorted({catalogue[c]["archive"] for c in chapters}):
            with (raw / name).open("rb") as f:
                require(hkel.digest_stream(f, hkel.MAX_ZIP) == info["archives"][name], f"Wrong archive {name}")
                f.seek(0)
                with zipfile.ZipFile(f) as archive:
                    members = hkel.xml_members(archive)
                    for cap in chapters:
                        row = catalogue[cap]
                        if row["archive"] != name:
                            continue
                        member = members[row["filename"]]
                        checked = audit["chapters"][cap][lang]
                        edition = editions[cap, lang]
                        require(member.filename == checked["member"] and member.file_size == edition["bytes"]
                                and checked["sha256"] == edition["sha256"]
                                and all(checked[k] == v for k, v in row.items()), "Member mismatch")
                        documents[cap, lang] = validate_xml(archive.read(member), edition)
    for case in CASES:
        review_copy(case, documents)


def evidence(editions):
    """Reconstruct the expected, abbreviated evidence table from pinned observations."""
    def pair(cap):
        return {lang: editions[cap, lang]["sha256"] for lang in LANG}

    return {"release": release.RELEASE, "credit": hkel.CREDIT, "mode": "in_memory_review_only",
            "cases": [{
                "chapter": c.chapter, "source_date": c.source_date, "temporalId": c.anchor,
                "container": c.context, "labels": dict(zip(LANG, c.labels)),
                "language": c.language, "before": c.old, "proposed": c.new, "parallel_href": c.new,
                "source_xml_sha256": pair(c.chapter), "target_xml_sha256": pair(c.target),
                "target_chapter": c.target, "target_date": c.target_date,
                "corroborating_node": c.corroboration,
                "trial": {"changed_attribute": "href", "changes": 1, "unrelated_changes": 0,
                          "character_data_sha256_before_and_after": c.text_sha256},
            } for c in CASES]}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--from-release", type=Path, help="Verify archived originals and replay three trials")
    parser.add_argument("--check", action="store_true", help="Compare with the recorded JSON")
    args = parser.parse_args(argv)
    if not args.check and args.from_release is None:
        parser.error("Supply --check or --from-release DIRECTORY")
    try:
        meta, editions = frozen_inputs()
        if args.from_release is not None:
            replay(args.from_release, meta, editions)
        result = release.dumps(evidence(editions))
        if args.check:
            require(REPORT.read_text(encoding="utf-8") == result, "Stale link-fixes.json")
            print("Verified three in-memory XML trials and frozen evidence." if args.from_release is not None
                  else "Verified frozen evidence for three links. XML replay was not requested.")
        else:
            sys.stdout.write(result)
    except (OSError, KeyError, ValueError, zipfile.BadZipFile) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    main()
