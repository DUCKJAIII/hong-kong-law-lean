#!/usr/bin/env python3
"""Ground a narrow Cap. 622 consequence pattern in two dated HKLM editions."""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
import csv
import gzip
import hashlib
import io
from pathlib import Path
import re
from typing import NamedTuple
import zipfile

if __package__:
    from . import current, fines, hkel, lookup, provisions, release, role_scan, scan
else:
    import current
    import fines
    import hkel
    import lookup
    import provisions
    import release
    import role_scan
    import scan

EN, TC = hkel.LANGUAGES
CAP = "622"
VERSION = "2026-11-16"
TABLE = current.ROOT / "data/corporate_20261207.tsv"
REPORT = current.ROOT / "results/corporate.json"
LEAN = current.ROOT / "HKLaw/CorporateData.lean"
HEADER = ("chapter", "version", "source", EN, TC, "voice", "targets", "level", "daily_hkd")
# The offline check cannot recover the bilingual sentences from structural data.
# Freeze their reviewed decisions, including all withheld keys.
TABLE_SHA = "1904fd83d899ac4f495d836815d579337a8dfb9a6c5aeda22a2f5699177e3d1c"
STATUS = {"absent", "structure", "wording", "qualification", "target", "match", "disagree"}
STEM = r"s[1-9][0-9]{0,3}[A-Z]{0,2}"
SUB = r"[1-9][0-9]?[A-Z]?"
SOURCE = re.compile(STEM + "_" + SUB)
TARGET = re.compile(SOURCE.pattern + r"(?:_[a-z])?")
LABEL = rf"\({SUB}\)(?:\([a-z]\))?"
# A single label, or an explicit OR-list. Never infer the parent of a bare (b).
EN_LIST = rf"{LABEL}(?:(?:, {LABEL})* or {LABEL})?"
TC_LIST = rf"{LABEL}(?:(?:、{LABEL})*或{LABEL})?"
MONEY = r"([1-9][0-9]{0,2}(?:,[0-9]{3})?)"
TAIL = {
    EN: (r"the company, and every responsible person of the company, commit an offence, "
         r"and each is liable to a fine at level ([1-6])"
         r"(?: and, in the case of a continuing offence, to a further fine of \$"
         + MONEY + r" for each day during which the offence continues)?\."),
    TC: (r"公司及其每名責任人均屬犯罪,可各處第([1-6])級罰款"
         r"(?:,如有關罪行是持續的罪行,則可就該罪行持續期間的每一日,另各處罰款\$"
         + MONEY + r")?。"),
}
PATTERNS = {
    EN: {"active": rf"If (?:a|the) company contravenes subsection ({EN_LIST}),? ",
         "passive": rf"If subsection ({EN_LIST}) is contravened, "},
    TC: {"active": rf"如某?公司違反第({TC_LIST})款,該",
         "passive": rf"如第({TC_LIST})款遭違反,(?:有關)?"},
}
# Broad local screen. It deliberately sacrifices recall. It cannot discover
# every qualification in this or another instrument.
QUALIFICATION = {
    EN: re.compile(r"\b(?:unless|except(?:ion)?|subject to|exempt\w*|defen[cs]e|reasonable excuse|"
                   r"relief|despite|notwithstanding|provided that|not (?:required|obliged|liable|"
                   r"guilty|apply|entitled|contravened|to be regarded|subject to|an offence|"
                   r"have to|commit|require|need)|no (?:offence|liability))\b", re.I),
    TC: re.compile(r"除非|除外|例外|不適用|無須|毋須|不須|不規定|不要求|免責|豁免|辯解|抗辯|"
                   r"不屬犯罪|合理辯解|不負|不視為|不論|但[是凡]|儘管|受制於|另有規定|"
                   r"在不抵觸|在符合.{0,32}規定下"),
}
# Independently checked actor-specific qualifications. Both are conditions on
# what the Registrar does once notified. Do not waive a screen for a changed
# sibling, or for the cited duty itself. Hash scan.inner (NFKC and whitespace).
REGISTRAR = {
    ("s107_3", EN): "687953458561d3277e8971c679719ee1c474f07042b317936b3dd02a4043c67c",
    ("s107_3", TC): "075cb8d8c732d10caa3efa91e96e7cab360b4410b248318af2df95a7ed6c65f3",
    ("s770_3", EN): "00fc83fc4613921a8bbd25bf7df41ddf8ba6106846e1c62548b823e9b0d5ab17",
    ("s770_3", TC): "bfbe9ec81294ce775aa91ee497e290593849eb66ee76c590aab01d562354158d",
}
SECTION_THREE = {
    EN: "fcc91fe490631eccacc5a32360b767bbbe6d013db663dd1cd90310b56bb8aa5a",
    TC: "c68d60d740e32080fd460c750ee02040dc9717aa74df56ef1a48169d3e39af04",
}
ANCESTORS = {"main", "part", "division", "subdivision"}
# For the whole cited duty. A source has much stricter form below.
DUTY_TAGS = {"subsection", "num", "content", "leadIn", "continued", "paragraph",
             "subparagraph", "subsubparagraph", "ref", "sourceNote", "term", "sup",
             "b", "i", "inline", "br", "editorialNote", "text"}


class Clause(NamedTuple):
    voice: str
    targets: tuple[str, ...]
    level: int
    daily: int | None


class Row(NamedTuple):
    source: str
    en: str
    tc: str
    clause: Clause | None


def formula(text: str, lang: str, anchor: str) -> Clause | None:
    text = scan.normal(text)
    if lang == TC:
        text = text.replace(" ", "")
    for voice, head in PATTERNS[lang].items():
        if m := re.fullmatch(head + TAIL[lang], text):
            labels, level, money = m.groups()
            tails = tuple("_".join(re.findall(r"\(([a-zA-Z0-9]+)\)", t))
                          for t in re.findall(LABEL, labels))
            if not tails or len(set(tails)) != len(tails):
                return None
            return Clause(voice, tuple(anchor + "_" + t for t in tails), int(level),
                          int(money.replace(",", "")) if money else None)
    return None


def live(node, lang):
    return (node.get("status", "operational") == "operational"
            and node.get(hkel.XML + "lang", lang).lower() in scan.CONTEXT_LANG[lang])


def tag(node):
    return hkel.local(node.tag)


def numbered(node, key, counts):
    """All three labels and the unique temporalId must agree."""
    nums = [c for c in node if tag(c) == "num"]
    if (counts[key] != 1 or node.get("temporalId") != key
            or len(nums) != 1 or nums[0] is not node[0] or len(nums[0])):
        return False
    is_section = tag(node) == "section"
    name = key.rsplit("_", 1)[-1]
    n = name[1:] if is_section else name
    return (node.get("name") == name and nums[0].get("value") == n
            and scan.inner(nums[0]) == (n + "." if is_section else "(" + n + ")"))


def direct_children(parent, kind, key):
    label = key.rsplit("_", 1)[-1]
    return [n for n in parent if tag(n) == kind and
            (n.get("temporalId") == key or n.get("name") == label or
             any(scan.inner(c) == f"({label})" or c.get("value") == label
                 for c in n if tag(c) == "num"))]


def resolves(section, target, counts, lang):
    """Walk the stated target as direct children. Reject ambiguous printed labels."""
    anchor, *steps = target.split("_")
    parent = section
    for kind, label in zip(("subsection", "paragraph"), steps):
        key = anchor + "_" + label
        found = direct_children(parent, kind, key)
        if len(found) != 1 or not numbered(found[0], key, counts):
            return False
        parent = found[0]
        if (any(tag(n) not in DUTY_TAGS or not live(n, lang) for n in parent.iter())
                or not any(tag(n) in {"content", "leadIn"} and scan.inner(n) for n in parent)):
            return False
        anchor = key
    return True


def classify(section, node, counts, lang):
    key = node.get("temporalId", "")
    anchor = key.partition("_")[0]
    if (not SOURCE.fullmatch(key) or not numbered(section, anchor, counts)
            or direct_children(section, "subsection", key) != [node]
            or (section.text or "").strip() or any((c.tail or "").strip() for c in section)
            or any(tag(c) not in {"num", "heading", "subsection", "notes", "statutoryNote",
                                  "editorialNote", "sourceNote"} for c in section)
            or section.get("status") != "operational" or not numbered(node, key, counts)
            or any(t.get("status", "operational") != "operational" or
                   (tag(t) != "term" and not live(t, lang)) for t in section.iter())
            or any(fines.PARTIAL.search(scan.inner(n)) for n in section.iter()
                   if tag(n) == "editorialNote")
            or [tag(n) for n in node] != ["num", "content"]
            or any((s or "").strip() for s in (node.text, node[0].tail, node[1].tail))
            or any(tag(c) != "ref" or c.attrib or len(c) or
                   not re.fullmatch(LABEL, scan.inner(c)) for c in node[1])):
        return "structure", None
    clause = formula(scan.inner(node[1]), lang, anchor)
    if clause is None:
        return "wording", None
    for sibling in section:
        label = sibling.get("temporalId", "")
        text = scan.inner(sibling)
        if ((label, lang) in REGISTRAR and
                all(t != label and not t.startswith(label + "_") for t in clause.targets)
                and current.text_hash(text) == REGISTRAR[label, lang]):
            continue
        if QUALIFICATION[lang].search(text) or any(tag(x) == "proviso" for x in sibling.iter()):
            return "qualification", None
    if any(t.split("_")[:2] == key.split("_") or not resolves(section, t, counts, lang)
           for t in clause.targets):
        return "target", None
    return "match", clause


def inspect(root, lang):
    """Census of direct main-section subsections with a responsible-person mention."""
    fields = scan.document_fields(root)
    if (tag(root) != "ordinance" or fields.get("docNumber") != CAP or fields.get("date") != VERSION
            or fields.get("docStatus") != "In effect" or lang not in hkel.LANGUAGES
            or (fields["root_language"] or "").lower() not in scan.CONTEXT_LANG[lang]
            or (fields["main_language"] or "").lower() not in scan.CONTEXT_LANG[lang]):
        raise ValueError("Require the dated in-effect Cap. 622 edition and expected language")
    mains = [n for n in root if tag(n) == "main"]
    if len(mains) != 1 or not live(root, lang):
        raise ValueError("Missing or ambiguous main HKLM body")
    counts = Counter(n.get("temporalId") for n in mains[0].iter())
    result = {}
    todo = [mains[0]]
    sections = []
    while todo:
        n = todo.pop()
        if tag(n) in ANCESTORS and live(n, lang):
            todo.extend(reversed(n))
        elif tag(n) == "section":
            sections.append(n)
    # Numbering in a schedule starts again. Compare printed section numbers
    # only in the main body, even if another section has a different XML key.
    printed = Counter(scan.inner(c).removesuffix(".") for n in sections for c in n if tag(c) == "num")
    for n in sections:
        for s in n:
            if tag(s) != "subsection":
                continue
            text = scan.inner(s)
            if not ("responsible person" in text.lower() if lang == EN
                    else "責任人" in text.replace(" ", "")):
                continue
            key = s.get("temporalId", "")
            unique = printed[key.partition("_")[0].removeprefix("s")] == 1
            result[key] = classify(n, s, counts, lang) if unique else ("structure", None)
    return result


def align(en, tc):
    rows = []
    for key in sorted(en.keys() | tc.keys()):
        a, left = en.get(key, ("absent", None))
        b, right = tc.get(key, ("absent", None))
        if a == b == "match" and left != right:
            a = b = "disagree"
        rows.append(Row(key, a, b, left if a == b == "match" else None))
    return rows


def editions():
    meta = release.read(release.SOURCES)
    if meta["release"] != release.RELEASE or current.release_id(meta["sources"]) != release.RELEASE:
        raise ValueError("Changed release identity")
    docs = lookup.documents(CAP)
    for d in docs.values():
        if (d["type"] != "O" or d["principal"] != CAP or d["version"] != VERSION + "T00:00:00"
                or d["member_match"] != "exact" or provisions.initial(d) != "unmarked"):
            raise ValueError("Unexpected edition of Cap. 622")
    return docs


def extract(directory: Path):
    """Verify only the two relevant archives and members of the sealed run."""
    meta = release.read(release.SOURCES)
    audit_path = directory / "complete/audit.json"
    if current.file_hash(audit_path) != meta["audit_sha256"]:
        raise ValueError("Audit differs from the frozen HKeL release")
    audit = release.read(audit_path)
    if (meta["release"] != release.RELEASE or audit["sources"] != meta["sources"]
            or current.release_id(audit["sources"]) != release.RELEASE):
        raise ValueError("Unexpected HKeL release")
    versions = audit["chapters"][CAP]
    roots = {}
    raw = directory / "raw"
    for doc in editions().values():
        lang = doc["language"]
        row = versions[lang]
        listed, catalogue = hkel.read_catalogue(raw, lang, "all")
        if (listed != audit["sources"][lang] or any(row[k] != v for k, v in catalogue[CAP].items())
                or row["sha256"] != doc["sha256"] or row["version"] != doc["version"]):
            raise ValueError(f"Changed Cap. 622 identity in {lang}")
        expected = listed["archives"][row["archive"]]
        with (raw / row["archive"]).open("rb") as source:
            if hkel.digest_stream(source, hkel.MAX_ZIP) != expected:
                raise ValueError(f"Changed archive for {lang}")
            source.seek(0)
            with zipfile.ZipFile(source) as archive:
                hkel.xml_members(archive)
                with archive.open(row["member"]) as member:
                    data = member.read(hkel.MAX_XML + 1)
        if (len(data) > hkel.MAX_XML or len(data) != int(doc["bytes"])
                or hashlib.sha256(data).hexdigest() != doc["sha256"]):
            raise ValueError(f"XML digest or size mismatch for {lang}")
        roots[lang] = hkel.parse_xml(data, row["filename"])
        basis = roots[lang].findall("{*}main//{*}section[@temporalId='s3']")
        if (len(basis) != 1 or basis[0].get("status") != "operational"
                or current.text_hash(scan.inner(basis[0])) != SECTION_THREE[lang]):
            raise ValueError(f"Revisit the responsible-person definition in {lang}")
    if not role_scan.active_pair(CAP, versions, roots):
        raise ValueError("Require an in-effect bilingual pair for Cap. 622")
    return align(inspect(roots[EN], EN), inspect(roots[TC], TC))


def tabulate(rows):
    output = io.StringIO()
    writer = csv.writer(output, delimiter="\t", lineterminator="\n")
    writer.writerow(HEADER)
    for key, en, tc, rule in rows:
        data = (rule.voice, "|".join(rule.targets), rule.level, rule.daily or "-") if rule else ("-",) * 4
        writer.writerow((CAP, VERSION, key, en, tc, *data))
    return output.getvalue()


def read_rows(text):
    """Only canonical local addresses and numeric literals reach the Lean writer."""
    reader = csv.reader(io.StringIO(text), delimiter="\t", strict=True)
    if next(reader, None) != list(HEADER):
        raise ValueError("Unexpected corporate data header")
    rows = []
    for cap, version, key, en, tc, voice, targets, level, daily in reader:
        if (cap != CAP or version != VERSION or not SOURCE.fullmatch(key)
                or (rows and key <= rows[-1].source) or {en, tc} - STATUS
                or en == tc == "absent" or ("disagree" in {en, tc} and en != tc)):
            raise ValueError(f"Invalid corporate key or classification at line {reader.line_num}")
        rule = None
        if en == tc == "match":
            keys = tuple(targets.split("|"))
            stem = key.split("_")[0] + "_"
            if (voice not in PATTERNS[EN] or not re.fullmatch(r"[1-6]", level)
                    or not re.fullmatch(r"-|[1-9][0-9]{0,5}", daily)
                    or len(keys) != len(set(keys))
                    or any(not TARGET.fullmatch(t) or not t.startswith(stem)
                           or t == key or t.startswith(key + "_") for t in keys)):
                raise ValueError(f"Invalid corporate consequence for {key}")
            rule = Clause(voice, keys, int(level), None if daily == "-" else int(daily))
        elif (voice, targets, level, daily) != ("-",) * 4:
            raise ValueError(f"Withheld entry {key} cannot carry a rule")
        rows.append(Row(key, en, tc, rule))
    if not rows or tabulate(rows) != text:
        raise ValueError("Empty or non-canonical corporate projection")
    return rows


def check_paths(rows, docs):
    """Verify all admitted source and target chains in both archived editions."""
    wanted = {"s3", "s3_1", "s3_2", "s3_3"}
    for r in rows:
        if r.clause:
            wanted.add(r.source)
            for target in r.clause.targets:
                wanted.update(fines.ancestors(target))
    prefixes = tuple(f"{i}\t".encode() for i in docs)
    by_key = defaultdict(list)
    digest = hashlib.sha256()
    with gzip.open(provisions.DATA, "rb") as stream:
        for raw in stream:
            digest.update(raw)
            if not raw.startswith(prefixes):
                continue
            serial, pos, parent, kind, label, status, scope = raw.decode().rstrip("\n").split("\t")
            if label in wanted:
                by_key[int(serial), label].append((pos, parent, kind, status, scope))
    if digest.hexdigest() != release.read(provisions.RESULT)["uncompressed_sha256"]:
        raise ValueError("Changed structural projection")
    for serial in docs:
        for label in sorted(wanted):
            paths = by_key[serial, label]
            if len(paths) != 1:
                raise ValueError(f"{serial}: expected one occurrence of {label}")
            _, parent, kind, status, scope = paths[0]
            ancestor = label.rpartition("_")[0]
            if (kind != ("section", "subsection", "paragraph")[label.count("_")]
                    or scope != "operationalPath" or (not ancestor and status != "operational")
                    or (ancestor and parent != by_key[serial, ancestor][0][0])):
                raise ValueError(f"{serial}: unverified path to {label}")
    return len(wanted)


def witnesses(rows):
    """Tie each source to the exact position in the paired fine projection."""
    metadata = release.read(fines.REPORT)
    text = fines.TABLE.read_bytes().decode("utf-8")
    if metadata["release"] != release.RELEASE or current.text_hash(text) != metadata["tsv_sha256"]:
        raise ValueError("Changed fine projection")
    locations = defaultdict(list)
    for i, row in enumerate(fines.read_rows(text)):
        if row[0] == CAP:
            locations[row[2]].append((i, row))
    result = {}
    for r in rows:
        if not r.clause:
            continue
        if len(locations[r.source]) != 1:
            raise ValueError(f"Ambiguous fine at {r.source}")
        i, (_, version, _, _, level, _, cue, flags) = locations[r.source][0]
        if (version != VERSION or level != r.clause.level or cue != "liability"
                or (r.clause.daily and "continuing" not in flags)
                or (set(flags.split(",")) - {"-", "continuing", "qualification"})
                or ("qualification" in flags and r.source not in {"s107_6", "s770_6"})):
            raise ValueError(f"Revisit fine context for {r.source}")
        result[r.source] = i
    return result


def report(rows, docs, checked):
    clauses = [r.clause for r in rows if r.clause]
    return {
        "release": release.RELEASE, "chapter": CAP, "version": VERSION,
        "credit": release.read(release.SOURCES)["credit"],
        "xml_sha256": {r["language"]: r["sha256"] for r in docs.values()},
        "tsv_sha256": current.text_hash(tabulate(rows)),
        "scope": "Cap. 622 only. Direct main-section subsections with a responsible-person mention.",
        "unit": "Paired consequence clauses. Evaluate each alternative and each party separately.",
        "candidate_keys": len(rows),
        "candidate_subsections": {lang: sum(getattr(r, field) != "absent" for r in rows)
                                  for lang, field in ((EN, "en"), (TC, "tc"))},
        "screen_results_en_tc": dict(Counter(f"{r.en}/{r.tc}" for r in rows)),
        "withheld_keys": len(rows) - len(clauses),
        "clauses": len(clauses),
        "sections": len({r.source.partition("_")[0] for r in rows if r.clause}),
        "links": sum(len(r.targets) for r in clauses),
        "alternative_lists": sum(len(r.targets) > 1 for r in clauses),
        "by_voice": dict(Counter(r.voice for r in clauses)),
        "by_level": dict(Counter(str(r.level) for r in clauses)),
        "daily_limb": sum(r.daily is not None for r in clauses),
        "daily_rates_hkd": dict(Counter(str(r.daily) for r in clauses if r.daily is not None)),
        "distinct_anchors_per_language_including_s3": checked,
        "limits": "No assessment of the underlying breach, exceptions outside the screen, guilt or sentence.",
    }


def emit(rows, indexes):
    rules = [(r.source, r.clause) for r in rows if r.clause]
    if dict(rules).get("s107_6") != Clause("active", ("s107_2",), 3, 300):
        raise ValueError("Revisit the s.107(6) integration")

    def render(key, clause):
        anchor = key.partition("_")[0]
        targets = ", ".join(f'"{k}"' for k in clause.targets)
        rate = "none" if clause.daily is None else f"some {clause.daily}"
        return f'⟨"{anchor}", "{key}", [{targets}], .{clause.voice}, {clause.level}, {rate}⟩'

    lines = [
        "import HKLaw.CorporateBreach", "import HKLaw.FineData", "",
        "-- Generated by scripts/corporate.py. Department of Justice via DATA.GOV.HK.",
        "-- The HKSAR Government and relevant organisations retain rights in the source data.",
        "-- Matched Cap. 622 consequences only. See docs/CORPORATE.md for assumptions.",
        "namespace HKLaw.CorporateBreach", "",
        "set_option maxRecDepth 8192", "set_option maxHeartbeats 12000000", "",
        "def nameChange : Clause :=", "  " + render("s107_6", dict(rules)["s107_6"]), "",
        "def observed : List (Clause × Option HKLaw.Fines.Occurrence) := ["]
    pairs = []
    for key, clause in rules:
        # Batch indexing follows scripts/fines.py. The kernel checks each lookup.
        batch, position = divmod(indexes[key], 80)
        witness = f"HKLaw.Fines.Snapshot.batch{batch + 1:03d}.rows[{position}]?"
        code = "nameChange" if key == "s107_6" else render(key, clause)
        pairs.append(f"  ({code}, {witness})")
    lines.extend([",\n".join(pairs) + "]", "",
        "def rules : List Clause := observed.map Prod.fst", "",
        "theorem allChecked : observed.all (fun p => p.1.check p.2) = true := by decide +kernel",
        "theorem uniqueSources : (rules.map Clause.source).eraseDups = rules.map Clause.source :=",
        "  by decide +kernel",
        f"theorem count : rules.length = {len(rules)} := by decide +kernel",
        f"theorem links : (rules.map (·.targets.length)).sum = {sum(len(r.targets) for _, r in rules)} :=",
        "  by decide +kernel",
        f"theorem withDaily : (rules.filter (·.daily.isSome)).length = {sum(r.daily is not None for _, r in rules)} :=",
        "  by decide +kernel", "",
        "/-- An observation on this frozen subset only. The evaluator reads the",
        "    actual daily limb and never derives a rate from the level. -/",
        "theorem observedRates : rules.all (fun r => match r.daily with",
        "    | none => true",
        "    | some d => [(3, 300), (4, 700), (5, 1000), (6, 2000)].contains (r.level, d)) = true :=",
        "  by decide +kernel", "",
        "/-- Supply a separate conclusion on the s.107(2) notice duty. -/",
        "def for107 (breach : Option Bool) (party : Party) (continuing : Option Bool := none) : Result :=",
        "  nameChange.assess breach party continuing", "",
        'theorem link107 : rules.filter (·.source == "s107_6") = [nameChange] := by decide +kernel',
        "theorem routed107 (b c : Option Bool) (p : Party) :",
        '    assess? rules "s107_6" "s107_2" b p c = some (for107 b p c) := by',
        "  unfold assess?", "  rw [link107]", "  rfl", "",
        "example : for107 (some true) .company (some true) =",
        "    ⟨some true, some 3, some 300, some true⟩ := by decide +kernel",
        "example : for107 (some true) .company =",
        "    ⟨some true, some 3, none, none⟩ := by decide +kernel",
        "example : for107 none .company (some true) =",
        "    ⟨none, none, none, none⟩ := by decide +kernel",
        "example : for107 (some true) (.person { personAtCompany.officer := some true }) =",
        "    ⟨none, none, none, none⟩ := by decide +kernel",
        'example : assess? rules "s107_6" "s107_3" (some true) .company = none := by decide +kernel',
        'example : assess? rules "s435_3" "s435_1" (some true) .company = none := by decide +kernel',
        'example : assess? rules "s94_3" "s94_2_b" (some true) .company = none := by decide +kernel',
        'example : assess? rules "s94_4" "s94_2_b" (some true) .company (some true) =',
        "    some ⟨some true, some 5, some 1000, some true⟩ := by decide +kernel",
        'example : assess? rules "s218_4" "s218_3" (some true) .company (some true) =',
        "    some ⟨some true, some 3, none, some false⟩ := by decide +kernel",
        "", "end HKLaw.CorporateBreach", ""])
    return "\n".join(lines)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--from", dest="directory", type=Path, help="Complete dated release directory")
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check", action="store_true", help="Verify generated artifacts without writing")
    mode.add_argument("--write", action="store_true", help="Regenerate from the dated release")
    args = parser.parse_args(argv)
    if args.write and args.directory is None:
        parser.error("--write requires --from DIRECTORY")
    table = (tabulate(extract(args.directory)) if args.directory else TABLE.read_bytes().decode("utf-8"))
    rows = read_rows(table)
    if current.text_hash(table) != TABLE_SHA:
        raise ValueError("Corporate decision table changed. Review the source projections.")
    docs = editions()
    checked = check_paths(rows, docs)
    metadata = report(rows, docs, checked)
    output = emit(rows, witnesses(rows))
    for path, payload in ((TABLE, table), (REPORT, release.dumps(metadata)), (LEAN, output)):
        if args.check:
            if not path.exists() or path.read_bytes() != payload.encode("utf-8"):
                raise SystemExit(f"Stale corporate projection: {path.name}")
        else:
            current.save(path, payload)
    print(f"Cap. 622: {metadata['clauses']} paired consequences, {metadata['links']} target links, "
          f"{metadata['daily_limb']} continuing limbs, {metadata['withheld_keys']} withheld keys")


if __name__ == "__main__":
    main()
