#!/usr/bin/env python3
"""Negative controls for bilingual cues, checked against dated source blocks and the norm ledger."""
from __future__ import annotations

import argparse
from contextlib import ExitStack
from dataclasses import dataclass
import gzip
import hashlib
from pathlib import Path
import sys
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
DATA = current.ROOT / "data/norm_controls_20261207.json"
SHA256 = "02217dbc63661bdd10be2b2fdb33c0f170b92cee905823fdfbf976bd48d6f5a2"
ABSENT = ("-", "0", "-")
require = release.require


@dataclass(frozen=True)
class Case:
    chapter: str
    key: str
    issue: str
    raw: tuple[str, str, str]
    en: tuple[str, ...]
    tc: tuple[str, ...]
    context: tuple[str, ...] = ()
    keep: bool = False

    @property
    def expected(self):
        return self.raw if self.keep else ABSENT


# Short search anchors, in text order. No full legislative passages.
CASES = (
    Case("10", "s68_5", "different_predicates", ("duty", "0", "-"),
         ("pursuant to this section", "shall bind", "consent is not hereby made requisite"),
         ("依據本條例", "本條無規定須", "同意", "具約束力")),
    Case("106", "s13K_7", "validity_saving", ("ban", "0", "-"),
         ("resolution", "shall not be invalid", "by reason only"),
         ("決議", "不得僅因", "無效")),
    Case("109B", "s24_6", "incidental_authorization", ("power", "0", "-"),
         ("days that may be authorized", "a fraction of a day", "a full day"),
         ("可獲授權", "不足1日", "作1日計算"), ("s24_2", "s24_3", "s24_4")),
    Case("225", "s37", "multiple_age_branches", ("-", "0", "lt16"),
         ("above the age of 10", "under the age of 16", "16 years or upwards"),
         ("10歲以上", "未滿16歲", "16歲或以上")),
    Case("115", "s37ZS_1", "exception_outside_operator", ("duty", "14", "-"),
         ("must file", "within 14 days after", "unless late filing", "37ZT(3)"),
         ("須在", "後的14日內", "但如", "第37ZT(3)條", "則屬例外"),
         ("s37ZT_1", "s37ZT_3"), keep=True),
)


def anchored(text, anchors):
    """Every literal must occur in order within the same normalized body."""
    cursor = 0
    for token in anchors:
        found = text.find(token, cursor)
        if found == -1:
            return False
        cursor = found + len(token)
    return True


def pinned():
    meta = release.read(release.SOURCES)
    require(meta["release"] == release.RELEASE == current.release_id(meta["sources"])
            and current.file_hash(release.EDITION) == meta["editions_sha256"], "Unexpected release")
    rows = release.checked_rows(release.EDITION.read_text(encoding="utf-8"))
    target = {case.chapter for case in CASES}
    editions = {(r["chapter"], r["language"]): (n, r) for n, r in enumerate(rows, 1)
                if r["chapter"] in target}
    for cap in target:
        i, en = editions[cap, EN]
        j, tc = editions[cap, TC]
        require(i % 2 == 1 and j == i+1 and en["version"] == tc["version"]
                and all(x["status"] == "InEffect" and x["current"] == "true"
                        and x["pencil_marked"] == "false" and x["status_code"] == "1"
                        and x["type"] in {"O", "S"} for x in (en, tc)), f"Unexpected edition of {cap}")
    return meta, editions


def one_node(root, key):
    nodes = root.findall(f"{{*}}main//*[@temporalId='{key}']")
    require(len(nodes) == 1, f"Expected one {key}")
    node, = nodes
    require(hkel.local(node.tag) in scan.LEVELS and node.get("status", "operational") == "operational",
            f"Check the status or kind of {key}")
    return node


def cues_of(row):
    return row.form, row.days, row.age


def paired(left, right):
    return tuple(a if a == b else empty for a, b, empty in zip(left, right, ABSENT, strict=True))


def verify_operands(case, raw, final):
    for lang in hkel.LANGUAGES:
        require(tuple(raw[lang]) == case.raw, f"Unscreened {lang} grammar changed at {case.key}")
        require(tuple(final[lang]) == case.expected, f"Unexpected {lang} operand at {case.key}")
    require(paired(final[EN], final[TC]) == case.expected, f"Unsafe or lost reading at {case.key}")


def project(case, roots, records, editions):
    """Independently locate the XML node before using the shared projection."""
    require(role_scan.active_pair(case.chapter, records, roots), f"Check {case.chapter} applicability")
    evidence, before, after = {}, {}, {}
    for lang, anchors in ((EN, case.en), (TC, case.tc)):
        serial, edition = editions[case.chapter, lang]
        root = roots[lang]
        node = one_node(root, case.key)
        blocks = node.findall("{*}content")
        require(len(blocks) == 1, f"Expected one body at {case.key}")
        text = norms.body(blocks[0], lang)
        require(anchored(text, anchors), f"Review {lang} context at {case.chapter} {case.key}")
        before[lang] = norms.cues(text, lang, False)
        rows = norms.project(root, records[lang], serial, lang, True)
        found = [row for row in rows if row.key == case.key and row.route == "ready"]
        require(len(found) == 1 and found[0].text == text, f"Ambiguous source {case.key} {lang}")
        row, = found
        after[lang] = cues_of(row)
        evidence[lang] = {
            "edition": serial, "position": row.pos, "xml_sha256": edition["sha256"],
            "body_sha256": current.text_hash(text), "signals": list(anchors),
            "raw": list(before[lang]), "screened": list(after[lang]),
            "context_sha256": {key: current.text_hash(scan.inner(one_node(root, key))) for key in case.context},
        }
    verify_operands(case, before, after)
    return {
        "chapter": case.chapter, "address": case.key, "issue": case.issue,
        "version": editions[case.chapter, EN][1]["version"][:10], "evidence": evidence,
        "paired": list(case.expected),
    }


def extract(directory, meta, editions):
    audit = norms.frozen(directory)
    require(audit["sources"] == meta["sources"], "Source metadata changed")
    output = []
    with ExitStack() as stack:
        archives = {}
        for case in CASES:
            records = audit["chapters"][case.chapter]
            roots = {}
            for lang in hkel.LANGUAGES:
                row = records[lang]
                _, indexed = editions[case.chapter, lang]
                name = row["archive"]
                if name not in archives:
                    stream = stack.enter_context((directory / "raw" / name).open("rb"))
                    require(hkel.digest_stream(stream, hkel.MAX_ZIP) == meta["sources"][lang]["archives"][name],
                            f"Changed {name}")
                    stream.seek(0)
                    archives[name] = stack.enter_context(zipfile.ZipFile(stream))
                    hkel.xml_members(archives[name])
                with archives[name].open(row["member"]) as src:
                    blob = src.read(hkel.MAX_XML + 1)
                require(len(blob) == indexed["bytes"] and row["version"] == indexed["version"]
                        and hashlib.sha256(blob).hexdigest() == row["sha256"] == indexed["sha256"],
                        f"Changed XML for {case.chapter} {lang}")
                roots[lang] = hkel.parse_xml(blob, row["filename"])
            output.append(project(case, roots, records, editions))
    return {"release": release.RELEASE, "credit": hkel.CREDIT, "cases": output}


def selected_ledger(wanted):
    """Bind the exact coordinates and both single-language results to the complete norm ledger."""
    digest = hashlib.sha256()
    selected = {}
    prefixes = tuple(f"{ed}\t{pos}\t".encode() for ed, pos in wanted)
    with gzip.open(norms.DATA, "rb") as src:
        for line in src:
            digest.update(line)
            if line.startswith(prefixes):
                ed, row = norms.decode(line.decode("utf-8"))
                require((ed, row.pos) not in selected, "Repeated ledger coordinate")
                selected[ed, row.pos] = row
    report = release.read(norms.REPORT)
    require(report["release"] == release.RELEASE and digest.hexdigest() == report["uncompressed_sha256"]
            and selected.keys() == wanted, "Incomplete or changed norms ledger")
    return selected


def validate(data, editions, ledger):
    require(data["release"] == release.RELEASE and data["credit"] == hkel.CREDIT, "Wrong release or credit")
    seen = set()
    for case, entry in zip(CASES, data["cases"], strict=True):
        require((entry["chapter"], entry["address"], entry["issue"], entry["paired"]) ==
                (case.chapter, case.key, case.issue, list(case.expected)), "Mismatched example")
        before, after = {}, {}
        for lang, signals in ((EN, case.en), (TC, case.tc)):
            ed, reference = editions[case.chapter, lang]
            evidence = entry["evidence"][lang]
            loc = ed, evidence["position"]
            require(loc not in seen and evidence["edition"] == ed and evidence["signals"] == list(signals)
                    and entry["version"] == reference["version"][:10]
                    and reference["sha256"] == evidence["xml_sha256"]
                    and set(evidence["context_sha256"]) == set(case.context), "Unexpected evidence")
            seen.add(loc)
            before[lang], after[lang] = evidence["raw"], evidence["screened"]
            row = ledger[loc]
            require(row.route == "ready" and row.key == case.key and row.pos == loc[1]
                    and cues_of(row) == tuple(after[lang]), f"Disagreement at {loc}")
        verify_operands(case, before, after)
    require(seen == ledger.keys(), "Unexpected ledger row")


def locations(data):
    return {(x["edition"], x["position"]) for c in data["cases"] for x in c["evidence"].values()}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--from", dest="directory", type=Path, help="Dated release with raw/ and complete/")
    parser.add_argument("--check", action="store_true", help="Verify without writing")
    args = parser.parse_args(argv)
    if not args.directory and not args.check:
        parser.error("Use --from DIRECTORY to regenerate, or --check to verify frozen controls")
    try:
        meta, editions = pinned()
        data = extract(args.directory, meta, editions) if args.directory else release.read(DATA)
        text = release.dumps(data)
        require(current.text_hash(text) == SHA256, "Revisit changed norm controls")
        validate(data, editions, selected_ledger(locations(data)))
        if args.check:
            require(DATA.read_bytes() == text.encode("utf-8"), "Stale norm controls")
        else:
            DATA.write_bytes(text.encode("utf-8"))
        mode = "verified XML" if args.directory else "frozen evidence"
        print(f"Norm controls from {mode} · {len(CASES)} paired cases checked against the projection")
    except (OSError, ValueError, TypeError, KeyError, zipfile.BadZipFile) as exc:
        print(f"Norm controls failed: {exc}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
