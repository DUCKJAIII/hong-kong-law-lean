#!/usr/bin/env python3
"""Paired explicit Gregorian dates in HKeL body text and editorial notes."""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
import csv
from datetime import date
import gzip
import hashlib
import io
import re
from pathlib import Path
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
DATA = current.ROOT / "data/date_pairs_20261207.tsv"
REPORT = current.ROOT / "results/date-pairs.json"
LEAN = current.ROOT / "HKLaw/DatePairs.lean"
HEADER = ("chapter", "section", "address", "channel", "en_edition", "en_section_pos",
          "tc_edition", "tc_section_pos", "en_dates", "tc_dates", "comparison",
          "en_projection_sha256", "tc_projection_sha256")
MONTHS = "January February March April May June July August September October November December".split()
MONTH_NUM = {k.lower(): i for i, k in enumerate(MONTHS, 1)}
MONTH_NUM.update({k[:3].lower(): i for i, k in enumerate(MONTHS, 1)})
MONTH_NUM["sept"] = 9
MONTH = "(?:" + "|".join(sorted(MONTH_NUM, key=len, reverse=True)) + r")\.?"
DAY = r"([0-9]{1,2})(?:st|nd|rd|th)?"
YEAR = r"([1-9][0-9]{3})"
PATTERN = {
    EN: re.compile(r"(?<![A-Za-z0-9])(?:" + DAY + r"(?: day)?(?: of)? (" + MONTH + r"),? " + YEAR
                   + r"|(" + MONTH + r") " + DAY + r",? " + YEAR + r")(?![A-Za-z0-9])", re.I),
    TC: re.compile(r"(?<![0-9])" + YEAR + r" *年 *([0-9]{1,2}) *月 *([0-9]{1,2}) *日"),
}
# The delimiter cannot occur in XML. No date can cross an omitted block.
BREAK = "\uffff"
NOTE_SKIP = {"sourceNote", "referenceNote", "commencementNote", "editorialNote", "del", "meta"}
# Include table cell / line boundaries in note segmentation. In Cap. 57 s. 76
# 'and' is immediately followed by a br element and then the date.
NOTE_BLOCKS = {"br", "tr", "td", "p", "content", "text"}
BODY_SKIP = norms.SKIP | {"appendix"}
SPLIT = scan.LEVELS | BODY_SKIP | {"def", "content", "text", "continued", "leadIn", "proviso"}
# Normalized whole-section hashes for the contextual examples. Include the
# sibling limbs, historical annotations and footnote markers in this check.
CONTROLS = {
    ("50A", "s38"): ("a6c6ecef0f754d591e673623c6589621a55e1ec5848bec1f3d156e2a3b396b7c",
                      "bd16eaf816e792a825d854403e0fd68f727be0b69e4eb7613d9ea5dd450f614b"),
    ("386", "s7"): ("f35225f662a38e9624ef8d9d303b6f3ad91b0a4e01fadec5489f19006b66142c",
                     "da6083faafa9611e31dc18a3a6a0d269d4af18b76816cb60721b68ce68261c8f"),
    ("60A", "s6H"): ("03940f224b4b4af5fb6de9e4f707f80db32e6e23a4cd321cd1dca2d47fe76a4b",
                      "eb54a3118c33e3536b1d5387c550981c89fc45e14386d7a251901758ed28c488"),
    ("282", "s55"): ("d840fb9c8d9ca16b11b72d4ed3e1d640b781143c3c538d8e7945b15fbe510724",
                      "f7a9593d12181933ec3ff5c4c2969b819819422adee7a773429ba3f1b2e5a590"),
    ("413H", "s16"): ("bf7e661d5ef1b1855e82a29aa214d373cf4983c61beca57aa9ff6431d6fa1bcd",
                       "ef96b53894af193b13f6d4a5a1cd159353d2428a5d757e64a46dc2f3be31a832"),
    ("413H", "s19B"): ("ce2bae6a29b34879113abd60a8fd1b8e16dcb1483124e2874f7dec22a11e9dd5",
                        "335a8ce93336a0034669a0d4f89ec8478e7da618d29eb4357cda1fc8d65eb8d2"),
    ("558N", "s2"): ("95f8d480ce9fd56ea5a48d2520363efe8c8b27c06935943fa7cf5d96dc4cf860",
                      "a87261dc0459271072e67bc0fb977ff56102b7f2ba168aced1f00ae5b121bcda"),
}


def dates(text, lang):
    values = []
    for match in PATTERN[lang].finditer(text):
        if lang == TC:
            y, m, d = map(int, match.groups())
        else:
            day, month, year = ((match[1], match[2], match[3]) if match[1] else
                                (match[5], match[4], match[6]))
            y, m, d = int(year), MONTH_NUM[month.lower().rstrip(".")], int(day)
        try:
            value = date(y, m, d)
        except ValueError:
            values.append(f"!{y:04d}{m:02d}{d:02d}")
        else:
            values.append(value.isoformat().replace("-", ""))
    return values


def compare(en, tc):
    if not en and not tc:
        raise ValueError("A date site needs a recognized token")
    if any(x.startswith("!") for x in en + tc):
        return "invalid"
    if not en or not tc:
        return "englishOnly" if en else "chineseOnly"
    if en == tc:
        return "same"
    if Counter(en) == Counter(tc):
        return "reordered"
    if set(en) == set(tc):
        return "multiplicity"
    if set(en) < set(tc) or set(tc) < set(en):
        return "subset"
    return "different"


def projections(section, key, lang):
    """Direct body text by numbered path. Keep notes separate at section level."""
    buffers = defaultdict(list)
    seen = Counter()
    notes = buffers["note", key]

    def collect(n, out, skips):
        out.append(n.text or "")
        for c in n:
            kind = hkel.local(c.tag)
            if (kind in skips or c.get("status", "operational") != "operational" or
                    c.get(hkel.XML + "lang", lang).lower() not in scan.CONTEXT_LANG[lang]):
                out.append(BREAK)
            else:
                if kind in NOTE_BLOCKS:
                    out.append(BREAK)
                collect(c, out, skips)
                if kind in NOTE_BLOCKS:
                    out.append(BREAK)
            out.append(c.tail or "")

    def visit(n, path, in_definition=False):
        tag = hkel.local(n.tag)
        if (n.get("status", "operational") != "operational" or
                n.get(hkel.XML + "lang", lang).lower() not in scan.CONTEXT_LANG[lang]):
            return
        if tag == "editorialNote":
            notes.append(BREAK)
            collect(n, notes, NOTE_SKIP)
            return
        if tag in BODY_SKIP:
            return
        if tag in scan.LEVELS and n is not section and not in_definition:
            address = scan.printed_path(tag, n, path)
            if not address or address != n.get("temporalId") or tag == "section":
                return
            path = address
        if tag in scan.LEVELS and not in_definition:
            seen[path] += 1
        out = buffers["body", path]
        out.append(n.text or "")
        # Some definition lists place a paragraph beside its def instead
        # of inside it (243A reg. 21(6)). Group at the definition container.
        after_def = False
        for c in n:
            kind = hkel.local(c.tag)
            after_def = kind == "def" or (after_def and kind == "paragraph")
            if kind in SPLIT or c.get("status") or c.get(hkel.XML + "lang"):
                out.append(BREAK)
                visit(c, path, in_definition or tag == "def" or (after_def and kind == "paragraph"))
                out.append(BREAK)
            else:
                visit(c, path, in_definition or tag == "def")
            out.append(c.tail or "")

    visit(section, key)
    return {(channel, path): scan.normal("".join(parts)) for (channel, path), parts in buffers.items()
            if all(seen[k] == 1 for k in norms.ancestors(path))}


def sections(root, info, edition):
    """Select unique direct sections with a matching printed number and active XML path."""
    candidates, ids, parents = {}, Counter(), {0: True}
    for n, (_, pos, parent, kind, key, status, scope) in provisions.walk(root, info, edition):
        main = parents[int(parent)]
        parents[int(pos)] = main and kind in norms.MAIN_PARENTS
        if kind == "section" and main:
            ids[key] += 1
            if (status == "operational" and scope == "operationalPath" and
                    key and scan.printed_path(kind, n, "") == key):
                candidates[key] = (pos, n)
    return {k: v for k, v in candidates.items() if ids[k] == 1}


def make_rows(cap, pair, versions, editions, stats):
    if not role_scan.active_pair(cap, versions, pair):
        return
    if any(not hkel.same_version(scan.document_fields(pair[l])["date"] or "", versions[l]["version"])
           for l in hkel.LANGUAGES):
        stats["date_identity_withheld"] += 1
        return
    stats["eligible_chapters"] += 1
    e, t = (editions[cap, l] for l in hkel.LANGUAGES)
    a, b = (sections(pair[l], versions[l], i) for l, i in ((EN, e), (TC, t)))
    stats["en_sections"] += len(a)
    stats["tc_sections"] += len(b)
    for key in sorted(a.keys() & b.keys()):
        stats["paired_sections"] += 1
        ea, en = a[key]
        ta, tc = b[key]
        if (cap, key) in CONTROLS:
            if tuple(current.text_hash(scan.inner(n)) for n in (en, tc)) != CONTROLS[cap, key]:
                raise ValueError(f"Changed contextual control in {cap} {key}")
            stats["pinned_section_controls"] += 1
        left, right = projections(en, key, EN), projections(tc, key, TC)
        stats["en_sites_without_peer"] += len(left.keys() - right.keys())
        stats["tc_sites_without_peer"] += len(right.keys() - left.keys())
        for channel, address in sorted(left.keys() & right.keys()):
            stats["paired_" + channel + "_sites_considered"] += 1
            x, y = left[channel, address], right[channel, address]
            if not (re.search(r"[0-9]{4}", x) or re.search(r"[0-9]{4}", y)):
                continue
            xs, ys = dates(x, EN), dates(y, TC)
            if xs or ys:
                yield [cap, key, address, channel, str(e), ea, str(t), ta, ",".join(xs) or "-",
                       ",".join(ys) or "-", compare(xs, ys), current.text_hash(x), current.text_hash(y)]


def contents(rows):
    stream = io.StringIO(newline="")
    writer = csv.writer(stream, delimiter="\t", lineterminator="\n")
    writer.writerow(HEADER)
    writer.writerows(rows)
    return stream.getvalue()


def extract(directory):
    manifest = release.read(release.SOURCES)
    audit_file = directory / "complete/audit.json"
    if (manifest["release"] != release.RELEASE or current.release_id(manifest["sources"]) != release.RELEASE
            or current.file_hash(audit_file) != manifest["audit_sha256"]
            or current.file_hash(release.EDITION) != manifest["editions_sha256"]):
        raise ValueError("Expected the pinned HKeL snapshot and edition ledger")
    audit = release.read(audit_file)
    if audit["sources"] != manifest["sources"]:
        raise ValueError("Archive mapping differs from the pinned release")
    with release.EDITION.open(encoding="utf-8") as stream:
        editions = {(row["chapter"], row["language"]): i
                    for i, row in enumerate(csv.DictReader(stream, delimiter="\t"), 1)}
    result, stats = [], Counter()
    for cap, versions, pair in role_scan.pairs(directory, audit):
        stats["chapters"] += 1
        result.extend(make_rows(cap, pair, versions, editions, stats))
    return result, dict(stats)


PIN = "5c159804bd71494ebe56d3b519645fe46825cbb706f73a01ba14120e3af6cc71"
COVERAGE = {
    "chapters": 3174,
    "eligible_chapters": 2277,
    "en_sections": 48714,
    "tc_sections": 48555,
    "paired_sections": 48550,
    "en_sites_without_peer": 1516,
    "tc_sites_without_peer": 994,
    "paired_body_sites_considered": 320509,
    "paired_note_sites_considered": 48550,
    "pinned_section_controls": 7,
}
# Local reading after inspecting both sections. This labels review questions
# only, and never assigns an effective date or a controlling language.
QUESTIONS = {
    ("282", "s55", "note"): ("editorial", "s55_7", "doubleDagger"),
    ("386", "s7", "note"): ("editorial", "s7_2_a", "asterisk"),
    ("60A", "s6H", "note"): ("editorial", "s6H_2", "asterisk"),
    ("50A", "s38_4", "body"): ("body", "s38_4", "readWith38_3"),
    ("413H", "s16_1", "body"): ("interval", "s16_1", "exclusiveVersusInclusive"),
    ("413H", "s19B_1", "body"): ("interval", "s19B_1", "exclusiveVersusInclusive"),
    ("558N", "s2", "body"): ("sharedYear", "s2", "annexXV"),
}
BEGIN = "-- BEGIN weighted date pairs"
END = "-- END weighted date pairs"


def decode(encoded):
    if encoded == "-":
        return []
    values = encoded.split(",")
    for text in values:
        if not re.fullmatch("!?[1-9][0-9]{7}", text):
            raise ValueError("Expected a Gregorian date token")
        valid = True
        try:
            date.fromisoformat(text.lstrip("!")[0:4] + "-" + text[-4:-2] + "-" + text[-2:])
        except ValueError:
            valid = False
        if valid == text.startswith("!"):
            raise ValueError("Wrong validity flag on date token")
    return values


def verify_rows(rows):
    """Check all section positions against the stored, independently digested hierarchy."""
    manifest = release.read(release.SOURCES)
    if (manifest["release"] != release.RELEASE or current.release_id(manifest["sources"]) != release.RELEASE
            or current.file_hash(release.EDITION) != manifest["editions_sha256"]):
        raise ValueError("Changed HKeL edition ledger")
    with release.EDITION.open(encoding="utf-8") as stream:
        docs = dict(enumerate(csv.DictReader(stream, delimiter="\t"), 1))
    locations, seen, controls = {}, set(), set()
    for row in rows:
        cap, section, address, channel, en, ep, tc, tp, xs, ys, outcome, a, b = row
        key = cap, address, channel
        if (not scan.SECTION.fullmatch(section) or not scan.ADDRESS.fullmatch(address) or
                address.split("_")[0] != section or channel not in {"body", "note"} or
                (channel == "note" and section != address) or key in seen):
            raise ValueError(f"Malformed or duplicate paired site {key}")
        seen.add(key)
        if outcome != compare(decode(xs), decode(ys)):
            raise ValueError(f"Wrong date classification at {key}")
        if outcome == "different":
            controls.add(key)
        for ed, pos, digest, lang in ((en, ep, a, EN), (tc, tp, b, TC)):
            doc = docs[int(ed)]
            if (doc["chapter"] != cap or doc["language"] != lang or doc["type"] not in {"O", "S"} or
                    provisions.initial(doc) != "unmarked" or doc["member_match"] != "exact" or
                    not re.fullmatch("[a-f0-9]{64}", digest) or
                    locations.setdefault((ed, pos), section) != section):
                raise ValueError(f"Unexpected edition or digest at {key}")
        if not hkel.same_version(docs[int(en)]["version"], docs[int(tc)]["version"]):
            raise ValueError(f"Different versions at {key}")
    if controls != QUESTIONS.keys():
        raise ValueError("Revisit the contextual questions before refreshing this study")
    digest = hashlib.sha256()
    with gzip.open(provisions.DATA, "rb") as stream:
        for raw in stream:
            digest.update(raw)
            if b"\tsection\t" in raw:
                ed, pos, _, kind, section, status, scope = raw.decode().rstrip("\n").split("\t")
                if (ed, pos) in locations:
                    if (kind, section, status, scope) != ("section", locations.pop((ed, pos)),
                                                         "operational", "operationalPath"):
                        raise ValueError(f"Different parent section {ed}:{pos}")
    if locations or digest.hexdigest() != release.read(provisions.RESULT)["uncompressed_sha256"]:
        raise ValueError("Unmatched date site or changed hierarchy")


def report(rows, stats):
    counts = {ch: Counter(r[10] for r in rows if r[3] == ch) for ch in ("body", "note")}
    tokens = {lang: sum(len(decode(r[index])) for r in rows) for lang, index in ((EN, 8), (TC, 9))}
    review = []
    for r in rows:
        if r[10] == "different":
            question, location, control = QUESTIONS[r[0], r[2], r[3]]
            xs, ys = (Counter(decode(r[i])) for i in (8, 9))
            review.append(dict(chapter=r[0], address=r[2], channel=r[3], question=question, source=location,
                               control=control, en_unmatched=list((xs - ys).elements()),
                               tc_unmatched=list((ys - xs).elements())))
    return {
        "format": 1, "release": release.RELEASE, "credit": hkel.CREDIT,
        "audit_sha256": release.read(release.SOURCES)["audit_sha256"],
        "table_sha256": current.text_hash(contents(rows)),
        "coverage": stats, "date_sites": len(rows), "date_bearing_chapters": len({r[0] for r in rows}),
        "date_bearing_sections": len({(r[0], r[1]) for r in rows}),
        "distinct_sequence_pairs": len({(r[8], r[9]) for r in rows}),
        "tokens": tokens, "comparisons": counts, "contextual_review": review,
        "legal_date_selected": False,
    }


def lean_days(s):
    return "[" + ", ".join(v.lstrip("!") for v in decode(s)) + "]"


def generated(source, rows):
    """Emit each distinct ordered pair once with its two channel multiplicities."""
    if source.count(BEGIN) != 1 or source.count(END) != 1 or source.index(BEGIN) >= source.index(END):
        raise ValueError("Cannot locate the bounded Lean inventory")
    groups = defaultdict(Counter)
    for r in rows:
        groups[r[8], r[9], r[10]][r[3]] += 1
    records = []
    for (xs, ys, outcome), count in sorted(groups.items()):
        n, m = count["body"], count["note"]
        if outcome == "same":
            records.append(f"  shared {n} {m} {lean_days(xs)}")
        else:
            records.append(f"  ⟨{n}, {m}, {lean_days(xs)}, {lean_days(ys)}, .{outcome}⟩")
    lines = [BEGIN, "namespace Snapshot", ""]
    names = []
    for start in range(0, len(records), 48):
        name = f"batch{len(names):02d}"
        names.append(name)
        lines += [f"def {name} : List Group := [", ",\n".join(records[start:start + 48]), "]",
                  f"theorem {name}_checked : {name}.all Group.check = true := by decide +kernel", ""]
    lines += ["def batches : List (List Group) := [" + ", ".join(names) + "]", ""]
    lines += ["theorem allChecked : batches.all (fun xs => xs.all Group.check) = true := by",
              "  simp only [batches, List.all_cons, List.all_nil, Bool.and_true,"]
    for i in range(0, len(names), 5):
        lines.append("    " + ", ".join(n + "_checked" for n in names[i:i + 5]) +
                     ("]" if i + 5 >= len(names) else ","))
    lines.append("")
    counts = Counter(r[10] for r in rows)
    totals = [len(groups), sum(r[3] == "body" for r in rows), sum(r[3] == "note" for r in rows),
              *(sum(len(decode(r[i])) for r in rows) for i in (8, 9)),
              *(counts[s] for s in ("same", "reordered", "multiplicity", "englishOnly",
                                    "chineseOnly", "subset", "different", "invalid"))]
    lines += ["theorem totals : (batches.map subtotal).foldl Counts.add {} =",
              "    ⟨" + ", ".join(str(n) for n in totals) + "⟩ := by decide +kernel", "",
              "def questions : List Question := ["]
    cases = []
    for r in rows:
        if r[10] == "different":
            key = (r[0], r[2], r[3])
            a, b = (Counter(decode(r[i])) for i in (8, 9))
            [en] = (a - b).elements()
            [tc] = (b - a).elements()
            cases.append(f'  ⟨"{r[0]}", "{r[2]}", .{QUESTIONS[key][0]}, {en}, {tc}⟩')
    lines += [",\n".join(cases), "]", "end Snapshot", END]
    return source.split(BEGIN)[0] + "\n".join(lines) + source.split(END)[1]


def check(directory=None, write=False):
    if directory is None:
        if current.file_hash(DATA) != PIN:
            raise ValueError("Changed date table")
        with DATA.open(encoding="utf-8") as stream:
            reader = csv.reader(stream, delimiter="\t")
            if tuple(next(reader, [])) != HEADER:
                raise ValueError("Unexpected date columns")
            rows = list(reader)
        stats = COVERAGE
    else:
        rows, stats = extract(directory)
    table = contents(rows)
    if current.text_hash(table) != PIN or stats != COVERAGE:
        raise ValueError("Revisit the scope, dated evidence or extraction before updating this study")
    verify_rows(rows)
    summary = report(rows, stats)
    lean_source = generated(LEAN.read_text(encoding="utf-8"), rows)
    for path, expected in ((DATA, table), (REPORT, release.dumps(summary)), (LEAN, lean_source)):
        if write:
            current.save(path, expected)
        elif path.read_bytes() != expected.encode("utf-8"):
            raise ValueError(f"Different {path.name}")
    return summary


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--from", type=Path, dest="directory", metavar="RELEASE_DIR")
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check", action="store_true")
    mode.add_argument("--write", action="store_true")
    args = parser.parse_args()
    try:
        result = check(args.directory, args.write)
    except (OSError, KeyError, ValueError, zipfile.BadZipFile) as exc:
        parser.error(str(exc))
    print(f"{result['date_sites']} sites with date tokens in {result['date_bearing_chapters']} chapters, "
          f"{result['distinct_sequence_pairs']} distinct sequence pairs, "
          f"{len(result['contextual_review'])} with unshared dates on both sides, "
          + ("XML replayed" if args.directory else "offline ledger checked"))


if __name__ == "__main__":
    main()
