#!/usr/bin/env python3
"""Recover explicit citation forms and attach conditional Cap. 1 readings to AddressData."""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
import csv
from dataclasses import dataclass
import io
from pathlib import Path
import re
import sys
from typing import NamedTuple
import zipfile

if __package__:
    from . import addresses, current, hkel, norms, provisions, release, renumbering, role_scan, scan
else:
    import addresses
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
TABLE = ROOT / "data/citation_scope_20261207.tsv"
LEAN = ROOT / "HKLaw/CitationScopeData.lean"
RESULT = ROOT / "results/citation-scope.json"
SHA256 = "1a3b1bd12d61c5f771b9bf585ca22bc5fdc78b08ecbc5cbdb754bd8ecfbb3bae"
EXTRA_ORDINANCES = {"A305", "A405", "A601"}
FORMER = {
    ("444", "s3_1", "s3_1"): "university",
    ("625", "s5_1", "s5_1"): "ehealth",
    ("625", "s26P", "s12"): "ehealth",
}
PRIOR = re.compile(
    r"\b(?:former (?:section|subsection|rule|regulation|provision)s?|as in force|immediately before|"
    r"as (?:it|they) (?:applied|stood|had effect)|before its repeal|before the repeal)\b|"
    r"原有第|原來的?第|緊接.{0,50}前|廢除前|修訂前|當時有效", re.I)
EXTRA = {"amendingFormula", "action", "footnote", "marginNote", "statutoryNote", "foreignText",
         "bodyOfInstrument", "table", "term"}


class Point(NamedTuple):
    key: str
    printed: str
    tag: str
    scope: str
    status: str
    caution: bool
    nested: bool


@dataclass
class Side:
    keys: dict
    labels: dict
    hits: dict


def frame(node):
    """Surrounding list language can follow EN items and precede TC items.

    These are hold signals. A title somewhere in a parent is not proof
    that this particular reference is made in conjunction with that title.
    """
    parts = []
    for child in node:
        if hkel.local(child.tag) in {"leadIn", "continued"}:
            parts.append(scan.inner(child))
    if hkel.local(node.tag) == "def":
        parts.append(node.text or "")
        for child in node:
            if hkel.local(child.tag) in {"term", "ref"}:
                parts.append(scan.inner(child))
            parts.append(child.tail or "")
    text = " ".join(parts)
    return ({"frame"} if scan.CROSS.search(text) else set()) | ({"time"} if PRIOR.search(text) else set())


def inspect(root, meta, wanted):
    """Follow the plain-reference grammar, retaining form and extra evidence.

    A full section label can point within the containing section. It cannot
    be recovered from source and target numbers alone.
    """
    keys, labels, hits = defaultdict(list), defaultdict(list), defaultdict(list)
    main = root.findall("{*}main")
    require(len(main) == 1, "Expected one main text")
    stack = [(main[0], "", "", "", "", None, provisions.initial(meta), False, True, frozenset())]
    containers, frames = {}, {}
    while stack:
        node, source, section, printed, status, context, scope, caution, top, ancestors = stack.pop()
        tag = hkel.local(node.tag)
        if tag in scan.OMIT:
            continue
        scope = provisions.step(scope, node.get("status", "-"))
        if tag in EXTRA:
            ancestors = ancestors | {tag}
        if tag in scan.LEVELS or tag == "def":
            ancestors = ancestors | {node}
        if tag in scan.LEVELS:
            source = node.get("temporalId", "")
            printed = scan.printed_path(tag, node, printed)
            if tag == "section":
                section = source if scan.SECTION.fullmatch(source) else ""
                status = node.get("status", "")
                caution = bool(norms.note_cues([scan.inner(n) for n in node.iterfind(".//{*}editorialNote")]))
                if not top:
                    ancestors = ancestors | {"nested"}
            point = Point(source, printed, tag, scope, node.get("status") or status or "no_status",
                          caution, "nested" in ancestors)
            if section and scan.ADDRESS.fullmatch(source) and source.partition("_")[0] == section:
                keys[source].append(point)
            if printed:
                labels[printed].append(point)
            context = node
        elif tag in scan.CONTEXT:
            context = node
        if (tag == "ref" and section and status == "operational" and context is not None
                and not (node.get("href") or node.get(hkel.XLINK + "href") or "").strip()
                and not node.get("idref")):
            parsed = scan.point(scan.inner(node))
            if parsed and (key := (source, scan.target_path(parsed, section))) in wanted:
                if context not in containers:
                    containers[context] = scan.context_external(context), bool(PRIOR.search(scan.inner(context)))
                veto, prior = containers[context]
                if not veto and not re.match(r"^\s*(?:of\b|under\b|in\s+(?:Part|Schedule))", node.tail or "", re.I):
                    flags = set()
                    if ancestors.intersection({"amendingFormula", "action"}):
                        flags.add("amendment")
                    if ancestors.intersection({"marginNote", "footnote", "statutoryNote"}):
                        flags.add("note")
                    if ancestors.intersection({"foreignText", "bodyOfInstrument", "nested", "table", "term"}):
                        flags.add("context")
                    if prior:
                        flags.add("time")
                    for owner in ancestors:
                        if isinstance(owner, str):
                            continue
                        if owner not in frames:
                            frames[owner] = frame(owner)
                        flags.update(frames[owner])
                    if scope != "operationalPath":
                        flags.add("status")
                    hits[key].append((parsed[0], flags))
        top = top and tag in norms.MAIN_PARENTS
        stack.extend((child, source, section, printed, status, context, scope, caution, top, ancestors)
                     for child in reversed(node))
    return Side(keys, labels, hits)


def status(side, key):
    points = side.keys.get(key, [])
    return ("missing" if not points else "ambiguous" if len(points) > 1 else points[0].status)


def check_path(side, point, flags):
    if point.scope != "operationalPath":
        flags.add("status")
    if point.caution:
        flags.add("caution")
    if point.nested:
        flags.add("context")
    if not point.printed:
        flags.add("path")
        return
    for address in norms.ancestors(point.printed):
        visible = side.labels.get(address, [])
        if len(visible) != 1 or not visible[0].key or len(side.keys.get(visible[0].key, [])) != 1:
            flags.add("path")


def observe(side, row, lang):
    src, dst = row["source"], row["target"]
    refs = side.hits.get((src, dst), [])
    forms = {form for form, _ in refs}
    require(len(forms) == 1 and forms <= {"section", "subsection"}, f"Review form at {src}, {dst}")
    require(len(side.keys[src]) == 1, f"Non-unique source at {src}")
    origin = side.keys[src][0]
    require(status(side, dst) == row["en" if lang == EN else "tc"], f"Changed status at {dst}")
    flags = set().union(*(fs for _, fs in refs))
    check_path(side, origin, flags)
    if origin.key != origin.printed:
        flags.add("source")
    printed = row["printed_en" if lang == EN else "printed_tc"]
    targets = side.keys.get(dst, [])
    if not targets:
        aliases = side.labels.get(dst, [])
        require((aliases[0].key if len(aliases) == 1 else "") == printed, f"Changed printed path at {dst}")
        if printed:
            targets = aliases
    if len(targets) == 1:
        target = targets[0]
        check_path(side, target, flags)
        if target.printed != dst:
            flags.add("path")
        target_tag = target.tag
    else:
        target_tag = "-"
    return len(refs), next(iter(forms)), flags, origin.tag, origin.printed, target_tag


class Evidence(NamedTuple):
    chapter: str
    source: str
    target: str
    form: str
    en_count: int
    tc_count: int
    flags_en: str
    flags_tc: str


def tagset(flags):
    return ",".join(sorted(flags)) or "-"


def flagset(text):
    return set() if text == "-" else set(text.split(","))


def combine(c, row, sides):
    a, b = [observe(sides[lang], row, lang) for lang in hkel.LANGUAGES]
    require(a[1] == b[1] and a[3] == b[3] and min(a[0], b[0]) == row["occurrences"],
            f"Unpaired source or form in {c}, {row['source']}")
    if a[4] != b[4] or a[5] != b[5]:
        a[2].add("path")
        b[2].add("path")
    return Evidence(c, row["source"], row["target"], a[1], a[0], b[0], tagset(a[2]), tagset(b[2]))


def extract(directory, rows):
    grouped = defaultdict(list)
    for row in rows:
        grouped[row["chapter"]].append(row)
    table = []
    for c, meta, docs in role_scan.pairs(directory, norms.frozen(directory)):
        if c not in grouped:
            continue
        wanted = {(r["source"], r["target"]) for r in grouped[c]}
        sides = {lang: inspect(root, meta[lang], wanted) for lang, root in docs.items()}
        table.extend(combine(c, row, sides) for row in grouped[c])
    require(len(rows) == len(table), "Incomplete XML evidence")
    return table


def render(entries):
    buffer = io.StringIO(newline="")
    writer = csv.writer(buffer, dialect="excel-tab", lineterminator="\n")
    writer.writerow(Evidence._fields)
    writer.writerows(entries)
    return buffer.getvalue()


def decode(text):
    reader = csv.reader(io.StringIO(text), dialect="excel-tab", strict=True)
    require(tuple(next(reader, [])) == Evidence._fields, "Unexpected evidence columns")
    entries = []
    for row in reader:
        require(len(row) == len(Evidence._fields), "Unexpected evidence row")
        entries.append(Evidence(*row[:4], *map(int, row[4:6]), *row[6:]))
    require(render(entries) == text, "Noncanonical scope evidence")
    return entries


def reviewed(rows):
    """Import only the dispositions attached to these exact dated identities."""
    lookup = {(r["chapter"], r["source"], r["target"]): r for r in rows}
    _, missing = addresses.account(rows)
    require((ROOT / "results/missing-review.tsv").read_bytes() == missing.encode(),
            "Recheck missing group dispositions")
    routes = {}
    for name, key, n in (("missing", "route", 400), ("inactive", "decision", 60), ("alignment", "route", 30)):
        path = ROOT / f"results/{name}-review.tsv"
        with path.open(encoding="utf-8", newline="") as source:
            records = list(csv.DictReader(source, dialect="excel-tab"))
        require(len(records) == n, f"Changed {name} review scope")
        for r in records:
            identity = (r["chapter"], r.get("source") or r["where"], r.get("target") or r["observed"])
            original = lookup[identity]
            category = addresses.outcome(original["en"], original["tc"])
            require(identity not in routes and {"noExactKey": "missing", "checkStatus": "inactive",
                    "notUnique": "alignment", "different": "alignment"}.get(category) == name,
                    f"Review identity changed at {identity}")
            routes[identity] = r[key]
    return routes


def history_keys():
    text = renumbering.TABLE.read_bytes().decode("utf-8")
    require(current.text_hash(text) == renumbering.SHA256, "Changed movement evidence")
    return {(r.claim.former_cap, r.claim.former) for r in renumbering.decode(text)
            if r.former_status == "operational"}


def direction(identity, flags, review):
    if identity in FORMER:
        require("time" in flags, f"Lost former-text cue {identity}")
        return FORMER[identity]
    cap, src, dst = identity
    if cap == "109" and src.startswith("s46AA_6_a_") and dst in {"s44", "s71", "s72", "s111"}:
        require("frame" in flags, "Revisit the named Road Traffic Ordinance")
        return "roadTraffic"
    if identity == ("A305", "s123", "s3"):
        require("amendment" in flags, "Recheck the Cap. 1 amendment")
        return "amendsCapOne"
    if "amendment" in flags or review == "amendment":
        return "amendment"
    if review == "schedule" or identity == ("A601", "s6_2", "s1"):
        return "schedule"
    if review in {"otherInstrument", "external_context"}:
        return "outsideInstrument"
    if review in {"history", "former_text", "express_saving"}:
        return "pastText"
    return "ordinary"


class Profile(NamedTuple):
    source: str
    form: str
    relation: str
    direction: str
    path: str
    surrounding: bool
    time: bool
    repeated: bool
    note: bool
    reused: bool

    def rule(self):
        section = 31 if self.source == "subsidiary" else 17
        return f"s{section}_{2 if self.form == 'provision' else 3}"

    def possible(self, row, *, all_checks):
        """Mirror only the two fixed Lean experiments for an independent total."""
        if (self.direction != "ordinary" or self.relation == "identicalKey" or
                self.form == "subdivision" and self.relation == "differentProvision"):
            return False
        if not all_checks and (any(self[5:]) or self.path == "printedAlternative"):
            return False
        return ((self.path == "exact" and row["en"] == row["tc"] == "operational") or
                (self.path == "printedAlternative" and row["en"] == row["tc"] == "missing"))


def profile(r, e, typ, review, reused):
    identity = r["chapter"], r["source"], r["target"]
    require(identity == e[:3] and min(e.en_count, e.tc_count) == r["occurrences"],
            f"Order, address or occurrence mismatch at {identity}")
    cap, source, target = identity
    require((typ == "I") == (cap in EXTRA_ORDINANCES), f"Unreviewed source class {cap}")
    origin = {"O": "ordinance", "S": "subsidiary", "I": "listedOrdinance"}[typ]
    form = {"section": "provision", "subsection": "subdivision"}[e.form]
    old = target.partition("_")[0]
    relation = ("identicalKey" if source == target else "sameProvision"
                if source.partition("_")[0] == old else "differentProvision")
    require(form == "provision" or relation != "differentProvision", "Subdivision outside its section")
    flags = flagset(e.flags_en) | flagset(e.flags_tc)
    require(flags <= {"frame", "status", "path", "source", "context", "amendment", "note", "caution", "time"},
            "Unknown evidence flags")
    decision = direction(identity, flags, review)
    raw = addresses.outcome(r["en"], r["tc"])
    if "status" in flags or raw == "checkStatus":
        path = "statusHold"
    elif flags & {"source", "path"}:
        path = "unverified"
    elif raw == "bothOperational":
        path = "exact"
    elif raw == "noExactKey" and r["printed_en"] and r["printed_tc"]:
        path = "printedAlternative"
    else:
        path = "unverified"
    return Profile(origin, form, relation, decision, path, bool(flags & {"frame", "context"}),
                   bool(flags & {"time", "caution"}), max(e.en_count, e.tc_count) > 1,
                   "note" in flags, (cap, old) in reused)


def project(rows, entries):
    require(len(rows) == len(entries) == 22639, "Require every frozen address group")
    require(current.text_hash(render(entries)) == SHA256, "Changed scope projection")
    require((ROOT / "HKLaw/AddressData.lean").read_bytes() == addresses.lean(rows).encode("utf-8"),
            "AddressData and position order disagree")
    editions = renumbering.pinned()
    routes = reviewed(rows)
    reused = history_keys()
    projected = []
    for r, e in zip(rows, entries, strict=True):
        left, right = (editions[e.chapter, lang] for lang in hkel.LANGUAGES)
        require(left["type"] == right["type"] and hkel.same_version(left["version"], right["version"]),
                f"Conflicting source types for {e.chapter}")
        projected.append(profile(r, e, left["type"], routes.get(e[:3]), reused))
    return projected


def summary(rows, entries, profiles):
    totals = {}
    for name, all_checks in (("basicChecks", False), ("allChecks", True)):
        subset = [p for p, r in zip(profiles, rows) if p.possible(r, all_checks=all_checks)]
        totals[name] = {"groups": len(subset), "by_basis": dict(Counter(p.rule() for p in subset)),
                        "by_path": dict(Counter(p.path for p in subset))}
    return {
        "release": release.RELEASE, "date": "2026-12-07", "source": hkel.CREDIT,
        "projection_sha256": current.text_hash(render(entries)),
        "addresses_sha256": current.file_hash(addresses.HITS),
        "review_sha256": {name: current.file_hash(ROOT / f"results/{name}-review.tsv")
                          for name in ("missing", "alignment", "inactive")},
        "groups": len(profiles), "matched_occurrences": sum(r["occurrences"] for r in rows),
        "chapters": len({e.chapter for e in entries}),
        "by_source": dict(Counter(p.source for p in profiles)),
        "by_form": dict(Counter(p.form for p in profiles)),
        "by_relation": dict(Counter(p.relation for p in profiles)),
        "by_direction": dict(Counter(p.direction for p in profiles)),
        "by_path": dict(Counter(p.path for p in profiles)),
        "potential_basis_by_form": dict(Counter(p.rule() for p in profiles)),
        "by_flag": dict(Counter(flag for e in entries for flag in flagset(e.flags_en) | flagset(e.flags_tc))),
        "both_operational_by_flag": dict(Counter(flag for e, r in zip(entries, rows)
                                                if r["en"] == r["tc"] == "operational"
                                                for flag in flagset(e.flags_en) | flagset(e.flags_tc))),
        "more_than_one_reference_either_side": sum(p.repeated for p in profiles),
        "different_multiplicity": sum(e.en_count != e.tc_count for e in entries),
        "reused_target_number": sum(p.reused for p in profiles),
        "hypothetical_candidates": totals, "unconditional_resolutions": 0,
    }


def batches(rows, profiles):
    """The same partition, order and block width as scripts/addresses.py."""
    blocks = defaultdict(list)
    for row, profile in zip(rows, profiles, strict=True):
        blocks[row["en"], row["tc"]].append((row, profile))
    for _, block in sorted(blocks.items()):
        for start in range(0, len(block), 96):
            yield block[start:start + 96]


def lines_of(items, width, indent="    "):
    return ",\n".join(indent + ", ".join(items[i:i+width]) for i in range(0, len(items), width))


def lean(rows, profiles, report):
    out = ["import HKLaw.AddressData", "import HKLaw.CitationScope", "",
           "-- Generated by scripts/citation_scope.py. Each vector follows its named AddressData block.",
           "-- Department of Justice via DATA.GOV.HK. HKSAR Government and providers retain source rights.",
           "namespace HKLaw.CitationScope.Snapshot", "", "set_option maxRecDepth 8192",
           "set_option maxHeartbeats 10000000", ""]
    codes = {p: f"p{i:03}" for i, p in enumerate(sorted(set(profiles)), 1)}
    for p, code in codes.items():
        types = ", ".join("." + value for value in p[:5])
        flags = ", ".join(str(value).lower() for value in p[5:])
        out.append(f"def {code} : Profile := ⟨{types}, ⟨{flags}⟩⟩")
    out.append("")
    names = []
    examples = {
        ("444", "s3_1", "s3_1"): ".immediatelyBefore 20160527",
        ("625", "s5_1", "s5_1"): ".immediatelyBefore 20251201",
        ("A305", "s123", "s3"): ".namedOther 1 (reading15 {})",
        ("109", "s46AA_6_a_i", "s44"): ".namedOther 374 (reading15 {})",
        ("109", "s46AA_6_a_iv", "s111"): ".namedOther 374 (reading15 {})",
        ("106", "s22B_4", "s22B_3_a"): ".candidate .s17_3 .exact",
        ("159M", "s8_1A", "s8_1_a"): ".candidate .s31_3 .exact",
        ("1117", "s8_1", "s6_1_h"): ".candidate .s17_2 .exact",
        ("155M", "s28_2_b", "s63"): ".checkOther (reading15 {})",
        ("227", "s122_4", "s119_a"): ".checkAddress",
    }
    for i, part in enumerate(batches(rows, profiles), 1):
        name = f"b{i:03}"
        names.append(name)
        fields = [codes[p] for r, p in part]
        basic = sum(p.possible(r, all_checks=False) for r, p in part)
        full = sum(p.possible(r, all_checks=True) for r, p in part)
        out += [f"def {name} : Checked where",
                f"  batch := ⟨HKLaw.Addresses.Snapshot.batch{i:03}, [",
                lines_of(fields, 12) + "], by decide +kernel⟩", f"  basicCount := {basic}",
                f"  extendedCount := {full}", "  evaluated := by decide +kernel", ""]
        for r, p in part:
            key = r["chapter"], r["source"], r["target"]
            if key in examples:
                args = " ".join('"' + item + '"' for item in key)
                expected = examples.pop(key)
                out += [f"example : ({name}.lookup {args}).map (fun g => g.evaluate allChecks) =",
                        f"    some ({expected}) := by decide +kernel", ""]
    require(not examples, f"Recheck examples at {list(examples)}")
    totals = report["hypothetical_candidates"]
    out += ["def batches : List Checked := [", lines_of(names, 12, "  ") + "]", "",
            "def lookup (chapter source target : String) : Option Group :=",
            "  batches.findSome? fun b => b.lookup chapter source target", "",
            "def run (chapter source target : String) (facts : Facts) : Option Decision :=",
            "  (lookup chapter source target).map (fun g => g.evaluate facts)", "",
            "theorem original_blocks :",
            "    batches.map (fun c => c.batch.block) = HKLaw.Addresses.Snapshot.blocks := by rfl", "",
            "theorem every_group (f : Facts) :",
            f'    (batches.map (fun c => (c.batch.evaluate f).length)).sum = {report["groups"]} := by',
            "  simp only [Batch.every_outcome]",
            "  exact HKLaw.Addresses.Snapshot.address_totals.1", "",
            "theorem scenario_counts :",
            f'    (batches.map Checked.basicCount).sum = {totals["basicChecks"]["groups"]} ∧',
            f'    (batches.map Checked.extendedCount).sum = {totals["allChecks"]["groups"]} := by decide +kernel',
            "", "end HKLaw.CitationScope.Snapshot", ""]
    return "\n".join(out)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--from", dest="directory", type=Path, help="Frozen release with raw/ and complete/")
    parser.add_argument("--check", action="store_true", help="Compare evidence and generated files")
    args = parser.parse_args(argv)
    if not args.directory and not args.check:
        parser.error("Use --from DIRECTORY to regenerate, or --check to verify offline")
    try:
        rows = addresses.read_rows(addresses.HITS.read_bytes().decode("utf-8"))
        entries = extract(args.directory, rows) if args.directory else decode(TABLE.read_bytes().decode("utf-8"))
        profiles = project(rows, entries)
        report = summary(rows, entries, profiles)
        outputs = {TABLE: render(entries), LEAN: lean(rows, profiles, report), RESULT: release.dumps(report)}
        for path, value in outputs.items():
            if args.check:
                require(path.read_bytes() == value.encode("utf-8"), f"Stale file {path.name}")
            else:
                path.write_bytes(value.encode("utf-8"))
        method = "paired XML" if args.directory else "frozen evidence"
        print(f"Citation scope from {method} · {len(entries):,} groups · {len(set(profiles))} profiles")
    except (OSError, KeyError, TypeError, ValueError, zipfile.BadZipFile, csv.Error) as error:
        print(f"Citation scope check failed: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
