#!/usr/bin/env python3
"""Check bilingual numeric time periods and distinguish local definitions of a counted day."""
from __future__ import annotations

import argparse
from collections import Counter
import csv
from dataclasses import astuple, dataclass
import gzip
import io
from pathlib import Path
import re
import sys
import zipfile

if __package__:
    from . import current, hkel, norms, coverage_index, release, role_scan, scan
else:
    import coverage_index
    import current
    import hkel
    import norms
    import release
    import role_scan
    import scan

ROOT = current.ROOT
TABLE = ROOT / "data/temporal_periods_20261207.tsv"
RESULT = ROOT / "results/temporal-periods.json"
LEAN = ROOT / "HKLaw/TemporalPeriodsData.lean"
SHA256 = "7ae7fa63bc6a929c0e327f0140402b2360ae8541361ba46c5d9c4678f932220d"
EN, TC = hkel.LANGUAGES
require = release.require
ADDRESS = re.compile(r"s[0-9]+[A-Z]{0,5}(?:_[0-9A-Za-z]{1,12})*")
NUMBER = r"([1-9][0-9]{0,2})"
E_UNITS = {"day": "day", "week": "week", "month": "month",
           "business day": "business", "working day": "working"}
T_UNITS = {"日": "day", "天": "day", "星期": "week", "周": "week", "週": "week",
           "月": "month", "工作日": "workDay", "工作天": "workDay",
           "辦公日": "officeDay", "營業日": "business"}
PERIOD_EN = re.compile(
    r"\b(within(?: (?:a|the) period of)?|(?:no|not) later than|"
    r"(?:before|at|on) the (?:expiration|expiry|end) of(?: (?:a|the) period of)?) "
    + NUMBER + r" (working day|business day|day|week|month)s? (after|from)\b", re.I)
PERIOD_TC = re.compile(
    r"(後(?:起計)?(?:的)?|起計(?:的)?|之日起(?:的)?)" + NUMBER +
    r"(?:個)?(工作日|工作天|營業日|辦公日|星期|週|周|日|天|月)(之?內|屆滿時|屆滿前)")
OFFSET_EN = re.compile(r"(?<![0-9])" + NUMBER + r" days? after\b", re.I)
OFFSET_TC = re.compile(r"當(?:日|天)起計的第" + NUMBER + r"(?:日|天)")
POSTAL = {("159M", "s8A_6"), ("537CF", "s34_2_a_ii"), ("537CI", "s21_2_a_ii"),
          ("537CK", "s24_2_a_ii"), ("537CM", "s24_2_a_ii")}
REPEAT = {("59", "s6BA_5_b_i"), ("59", "s6BA_5_b_ii")}
# Bind definitions by both chapter and actual part. "all" only designates
# chapter-level definitions, always subject to the remaining review gates.
DEFINITIONS = {
    ("132CL", "all", "working"): ("s2", "weather"),
    ("295G", "all", "working"): ("s2_1", "saturday"),
    ("511C", "all", "working"): ("s2", "weather"),
    ("511D", "all", "working"): ("s2", "weather"),
    ("548D", "all", "working"): ("s2_1", "weather"),
    ("571", "all", "business"): ("sch1_P1_s1", "weatherSaturday"),
    ("615", "all", "business"): ("sch1_P2_s1", "weather"),
    ("621", "all", "working"): ("s2_1", "weatherSaturday"),
    ("652", "P3", "working"): ("s22_1", "weatherSaturday"),
    ("652", "P4", "working"): ("s58", "weather"),
}
TC_DIRECTION = {"after", "fromDay"}
RELATIONS = {"within", "byDay", "atExpiry", "beforeExpiry", "posted"}
SKIP = norms.SKIP | {"appendix", "def", "form", "amendingClause", "statutoryNote", "blockquote"}


@dataclass(frozen=True)
class Period:
    n: str
    unit: str
    wording: str
    origin: str


@dataclass(frozen=True)
class Record:
    chapter: str
    version: str
    part: str
    printed: str
    temporal_id: str
    block: str
    en_n: str
    en_unit: str
    en_wording: str
    en_origin: str
    tc_n: str
    tc_unit: str
    tc_wording: str
    tc_origin: str
    profile: str
    definition: str
    en_digest: str
    tc_digest: str

    @property
    def en(self):
        return Period(self.en_n, self.en_unit, self.en_wording, self.en_origin)

    @property
    def tc(self):
        return Period(self.tc_n, self.tc_unit, self.tc_wording, self.tc_origin)

    @property
    def route(self):
        return classify(self.en, self.tc)


HEADER = tuple(Record.__annotations__)


def candidates(text, lang):
    if lang == EN:
        for m in PERIOD_EN.finditer(text):
            op = m[1].lower()
            if re.search(r"\b(?:not|no|at least|less than|more than|earlier than)\s*$",
                         text[:m.start()], re.I):
                continue
            if op.startswith("within"):
                wording = "within"
            elif op.endswith("later than"):
                wording = "byDay"
            elif op.startswith("before"):
                wording = "beforeExpiry"
            else:
                wording = "atExpiry"
            yield Period(m[2], E_UNITS[m[3].lower()], wording, "after" if m[4].lower() == "after" else "fromDay")
    else:
        for m in PERIOD_TC.finditer(text):
            wording = "within" if m[4].endswith("內") else "atExpiry" if m[4].endswith("時") else "beforeExpiry"
            yield Period(m[2], T_UNITS[m[3]], wording, "after" if m[1].startswith("後") else "fromDay")


def pair(cap, path, en, tc):
    # A third day counted inclusively can match two days *after* posting.
    if (cap, path) in POSTAL:
        left, right = OFFSET_EN.findall(en), OFFSET_TC.findall(tc)
        if len(left) == len(right) == 1 and "registered post" in en and "掛號" in tc:
            return Period(left[0], "day", "posted", "after"), Period(right[0], "day", "posted", "inclusive")
        return None
    left, right = list(candidates(en, EN)), list(candidates(tc, TC))
    if (cap, path) in REPEAT:
        # Parallel "within" and "on expiry" wording in Chinese refers to
        # the same month. The English exception refers back to the expiry.
        if (left == [Period("1", "month", "atExpiry", "after")] and
                right == [Period("1", "month", "within", "after"), left[0]]
                and "unless, before" in en and "除非" in tc):
            return left[0], right[1]
        return None
    if len(left) == len(right) == 1:
        return left[0], right[0]
    return None


def classify(e, t):
    if e.wording == "posted" or t.wording == "posted":
        return "ordinal" if (e.wording == t.wording and e.unit == t.unit == "day" and
                             e.origin == "after" and t.origin == "inclusive" and
                             int(t.n) == int(e.n) + 1) else "review"
    unit = (e.unit == t.unit or (e.unit == "working" and t.unit == "workDay")
            or (e.unit == "business" and t.unit in {"workDay", "officeDay"}))
    op = e.wording == t.wording or (e.wording == "byDay" and t.wording == "within")
    if not unit or e.n != t.n or not op:
        return "review"
    return "after" if e.origin == t.origin == "after" else "startReview"


def local_definition(cap, part, unit):
    if unit not in {"business", "working"}:
        return "-", "ordinary"
    return DEFINITIONS.get((cap, part, unit), DEFINITIONS.get((cap, "all", unit), ("-", "unresolved")))


def defining_text(root, key, unit, profile, lang):
    where = root.findall('.//{*}main//*[@temporalId="' + key + '"]')
    require(len(where) == 1, f"Ambiguous definition source {key}")
    terms = [scan.inner(n) for n in where[0].findall(".//{*}def")
             if re.search(r"\b" + unit + r" day\b", scan.inner(n)[:55], re.I)
             and "non-working" not in scan.inner(n)[:55]]
    require(len(terms) == 1, f"Non-unique {unit} definition at {key}")
    s = terms[0]
    weather = (("gale warning day" in s and "black rainstorm warning day" in s)
               if lang == EN else ("烈風警告日" in s and "黑色暴雨警告日" in s))
    holiday = bool(re.search(r"(?:general|public) holiday" if lang == EN else "公眾假[日期]", s))
    saturday = ("Saturday" if lang == EN else "星期六") in s
    require(holiday and weather == (profile in {"weather", "weatherSaturday"}) and
            saturday == (profile in {"saturday", "weatherSaturday"}), f"Check {key} {unit} {lang} {profile}")
    return s


def blocks(root, lang):
    """Printed main-body paths only. Cut appendices and schedules before counting."""
    labels, xml_keys, entries = Counter(), Counter(), {}
    mains = root.findall("{*}main")
    require(len(mains) == 1, "Ambiguous main")
    def visit(node, path, part, active):
        kind = hkel.local(node.tag)
        key = node.get("temporalId", "")
        if kind in SKIP or node.get(hkel.XML + "lang", lang).lower() not in scan.CONTEXT_LANG[lang]:
            return
        if kind == "part":
            part = key or "-"
        active = active and node.get("status", "operational") == "operational"
        if kind in scan.LEVELS:
            if kind == "section" and path:
                return
            path = scan.printed_path(kind, node, path)
            if not ADDRESS.fullmatch(path):
                return
            labels[path] += 1
            xml_keys[key] += 1
            if kind == "section":
                active = active and key == path and node.get("status") == "operational"
                if active and norms.note_cues([scan.inner(n) for n in node.iterfind(".//{*}editorialNote")]):
                    active = False
            if active and ADDRESS.fullmatch(key):
                candidates_ = [n for n in node if hkel.local(n.tag) in {"content", "leadIn", "continued"}]
                if len(candidates_) == 1:
                    n = candidates_[0]
                    raw = scan.inner(n)
                    if ((lang == EN and (" after" in raw or " from" in raw)) or
                            (lang == TC and ("後" in raw or "起" in raw))):
                        if n.get("status", "operational") == "operational" and (
                                n.get(hkel.XML + "lang", lang).lower() in scan.CONTEXT_LANG[lang]):
                            text = norms.body(n, lang)
                            if text and (next(candidates(text, lang), None) is not None or
                                         (OFFSET_EN if lang == EN else OFFSET_TC).search(text)):
                                entries[path] = (part, key, hkel.local(n.tag), text)
        if kind in norms.MAIN_PARENTS or kind in scan.LEVELS:
            for child in node:
                if hkel.local(child.tag) in norms.MAIN_PARENTS | scan.LEVELS:
                    visit(child, path, part, active)
    visit(mains[0], "", "-", True)
    return {p: r for p, r in entries.items()
            if xml_keys[r[1]] == 1 and all(labels[k] == 1 for k in norms.ancestors(p))}


def from_pair(cap, version, roots):
    left = blocks(roots[EN], EN)
    if not left:
        return
    right = blocks(roots[TC], TC)
    definitions = {}
    for path in sorted(left.keys() & right.keys()):
        a, b = left[path], right[path]
        if a[:3] != b[:3] or not (matched := pair(cap, path, a[3], b[3])):
            continue
        en, tc = matched
        point, profile = local_definition(cap, a[0], en.unit)
        digests = []
        for lang, raw in ((EN, a), (TC, b)):
            value = raw[3]
            if point != "-":
                k = lang, point, en.unit
                if k not in definitions:
                    definitions[k] = defining_text(roots[lang], point, en.unit, profile, lang)
                value += "\0" + definitions[k]
            digests.append(current.text_hash(value))
        yield Record(cap, version, *a[:1], path, a[1], a[2], *astuple(en), *astuple(tc),
                     profile, point, *digests)


def extract(directory):
    rows = []
    audit = norms.frozen(directory)
    for c, editions, roots in role_scan.pairs(directory, audit):
        if role_scan.active_pair(c, editions, roots):
            rows.extend(from_pair(c, editions[EN]["version"][:10], roots))
    return rows


def render(rows):
    f = io.StringIO(newline="")
    writer = csv.writer(f, dialect="excel-tab", lineterminator="\n")
    writer.writerow(HEADER)
    writer.writerows(map(astuple, rows))
    return f.getvalue()


def decode(text):
    reader = csv.reader(io.StringIO(text), dialect="excel-tab", strict=True)
    require(tuple(next(reader, [])) == HEADER, "Unexpected period columns")
    rows = [Record(*r) for r in reader]
    require(render(rows) == text, "Noncanonical period projection")
    return rows


def anchors():
    tally = release.read(coverage_index.SUMMARY)
    data = gzip.decompress(coverage_index.SECTIONS.read_bytes()).decode("utf8")
    require(tally["release"] == release.RELEASE and
            current.text_hash(data) == tally["sections_uncompressed_sha256"], "Changed section index")
    chapters = {en["chapter"]: en["version"][:10] for _, en, _ in coverage_index.editions()}
    return {(r["chapter"], r["section"]): chapters[r["chapter"]]
            for r in csv.DictReader(io.StringIO(data), delimiter="\t") if r["caution"] == "0"}


def validate(rows, index):
    seen = set()
    for r in rows:
        k = r.chapter, r.printed
        require(k not in seen and index.get((r.chapter, r.printed.split("_")[0])) == r.version,
                "Duplicate, uncertain or out-of-version section")
        seen.add(k)
        require(re.fullmatch(r"[0-9]+[A-Z]*", r.chapter) and re.fullmatch(r"[-0-9A-Za-z_]+", r.part)
                and ADDRESS.fullmatch(r.printed) and ADDRESS.fullmatch(r.temporal_id)
                and r.block in {"content", "leadIn", "continued"}, "Unexpected period path")
        require(all(re.fullmatch(r"[0-9a-f]{64}", d) for d in (r.en_digest, r.tc_digest)),
                "Missing text fingerprints")
        require(r.en_unit in E_UNITS.values() and r.tc_unit in T_UNITS.values()
                and r.en_origin in TC_DIRECTION and r.tc_origin in TC_DIRECTION | {"inclusive"}
                and r.en_wording in RELATIONS and r.tc_wording in RELATIONS - {"byDay"}
                and re.fullmatch(NUMBER, r.en_n) and re.fullmatch(NUMBER, r.tc_n),
                "Unexpected period terms")
        require((r.route == "ordinal") == (k in POSTAL) == (r.tc_origin == "inclusive")
                and (k in POSTAL or "posted" not in (r.en_wording, r.tc_wording)), "Postal basis differs")
        require((r.definition, r.profile) == local_definition(r.chapter, r.part, r.en_unit),
                "Working-day definition does not match this part")
    require((POSTAL | REPEAT) <= seen, "Missing bilingual controls")


def summary(rows):
    return {"release": release.RELEASE, "credit": hkel.CREDIT, "projection_sha256": current.text_hash(render(rows)),
            "paired_blocks": len(rows), "chapters": len({r.chapter for r in rows}),
            "sections": len({(r.chapter, r.printed.split("_")[0]) for r in rows}),
            "routes": dict(Counter(r.route for r in rows)),
            "english_units": dict(Counter(r.en_unit for r in rows)),
            "profiles": dict(Counter(r.profile for r in rows)),
            "without_day_definition": sum(r.profile == "unresolved" for r in rows),
            "held": [f"{r.chapter}/{r.printed}" for r in rows if r.route == "review"],
            "unconditional_deadlines": 0,
            "scope": "Paired period expressions. A time limit or an expiry depends on further evidence."}


def lean(rows):
    def expr(p):
        return f"⟨{p.n}, .{p.unit}, .{p.wording}, .{p.origin}⟩"
    out = ["import HKLaw.TemporalPeriods", "", "-- Generated by scripts/temporal_periods.py.",
           "namespace HKLaw.TemporalPeriods.Snapshot", "set_option maxHeartbeats 8000000",
           "set_option maxRecDepth 8192", ""]
    names = []
    refs = []
    for r in rows:
        body = (f'⟨"{r.chapter}", {r.version.replace("-", "")}, "{r.part}", "{r.printed}", '
                f'"{r.temporal_id}", "{r.block}", {expr(r.en)}, {expr(r.tc)}, '
                f'.{r.profile}, "{r.definition}", .{r.route}⟩')
        if (r.chapter, r.printed) in (REPEAT | POSTAL | {("59", "s6BA_8_b"), ("652", "s30_2"),
                ("652", "s59_5_e"), ("622", "s107_2"), ("20", "s8"), ("115", "s37ZS_1")}):
            key = f"cap{r.chapter}_{r.printed}"
            out.append(f"def {key} : Row := {body}")
            refs.append(key)
        else:
            refs.append(body)
    for i in range(0, len(rows), 48):
        name = f"batch{i // 48}"
        names.append(name)
        out += ["", f"private def {name} : List Row := [", "  " + ",\n  ".join(refs[i:i+48]) + "]",
                f"private theorem {name}_ok : {name}.all Row.valid = true := by decide +kernel"]
    out += ["", "def rows : List Row := [" + ", ".join(names) + "].flatten",
            f"theorem size : rows.length = {len(rows)} := by decide +kernel",
            "theorem checked : rows.all Row.valid = true := by",
            "  simp only [rows, List.flatten_cons, List.flatten_nil, List.all_append, List.all_nil,",
            "    Bool.and_true, " + ", ".join(x + "_ok" for x in names) + "]", "",
            "def lookup (chapter path : String) : Option Row :=",
            "  match rows.filter (fun r => r.chapter == chapter && r.printed == path) with",
            "  | [r] => some r", "  | _ => none", "", "end HKLaw.TemporalPeriods.Snapshot", ""]
    return "\n".join(out)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--from", dest="source", type=Path)
    action = parser.add_mutually_exclusive_group(required=True)
    action.add_argument("--check", action="store_true")
    action.add_argument("--write", action="store_true")
    args = parser.parse_args()
    if args.write and not args.source:
        parser.error("--write requires the dated archives under --from DIRECTORY")
    rows = extract(args.source) if args.source else decode(TABLE.read_bytes().decode("utf8"))
    validate(rows, anchors())
    report = summary(rows)
    require(report["projection_sha256"] == SHA256, "Different period pairs. Recheck against source.")
    for path, body in ((TABLE, render(rows)), (RESULT, release.dumps(report)), (LEAN, lean(rows))):
        if args.check:
            require(path.read_bytes() == body.encode("utf8"), f"Stale {path.name}")
        else:
            path.write_bytes(body.encode("utf8"))
    print(f"Temporal periods · {len(rows):,} paired blocks · {report['chapters']} chapters")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, TypeError, KeyError, csv.Error, zipfile.BadZipFile) as error:
        sys.exit(f"Period check failed. {error}")
