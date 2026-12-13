#!/usr/bin/env python3
"""Paired personal appointment clauses for conditional Cap. 1 s.42 analysis."""
from __future__ import annotations

import argparse
from collections import Counter
import csv
from dataclasses import astuple, dataclass
import io
from pathlib import Path
import re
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

ROOT = current.ROOT
TABLE = ROOT / "data/appointments_20261207.tsv"
LEAN = ROOT / "HKLaw/AppointmentsData.lean"
RESULT = ROOT / "results/appointments.json"
SHA256 = "09a66608bd7a97d708175b3d78cbff0a634b5e6ff3e807be57be2bb4f4f7a8ab"
EN, TC = hkel.LANGUAGES
HEADER = ("chapter", "version", "printed", "position_en", "position_tc", "actor_en", "actor_tc",
          "modal_en", "modal_tc", "object_en", "object_tc", "hint_en", "hint_tc",
          "max_years_en", "max_years_tc",
          "normalized_en_sha256", "normalized_tc_sha256")
require = release.require

# These are paired surface labels, scoped to a single aligned address.
# "Council" in another chapter need not be the same entity.
ACTORS = {
    "Academy": "學院",
    "Administration Committee": "行政管理委員會",
    "Authority": "醫管局 總監 委員會 訓練局 監督 保監局 管理局 監管局 市建局",
    "Board": "管理局 委員會 註冊局 董事局 存保委員會",
    "Chancellor": "校監 監督",
    "Chief Executive": "行政長官",
    "Chief Justice": "終審法院首席法官",
    "Commission": "證監會 委員會",
    "Commissioner": "廉政專員 處長 關長 運輸署署長 專員",
    "Commissioner of Police": "警務處處長",
    "Committee": "委員會",
    "Corporation": "保險局",
    "Council": "校董會 發展局 促進局 牙管會 醫務委員會 委員會 法援局 議會 監警會",
    "Director": "處長 署長",
    "Director of Highways": "路政署署長",
    "Financial Secretary": "財政司司長",
    "Monetary Authority": "金融管理專員",
    "Ombudsman": "專員",
    "Registrar": "處長",
    "Secretary": "局長",
    "Secretary for Health": "醫務衞生局局長",
    "Secretary for Justice": "律政司司長",
    "Secretary for Security": "保安局局長",
    "Secretary for Transport and Logistics": "運輸及物流局局長",
    "Trustees": "受託人委員會 受託人",
    "University": "大學",
    "chairman of a disciplinary board": "紀律委員會主席",
}
MODE = {EN: {"may": "may", "shall": "shall", "must": "must"},
        TC: {"可": "ke", "須": "xu", "必須": "bixu"}}
HEAD = {
    EN: re.compile(r"^The ([a-zA-Z -]{2,60}?) (may|must|shall)\b(.{0,85}?)\bappoint (.+)$"),
    TC: re.compile(r"^([\u3400-\u9fff]{1,22}?)(必須|可|須)(.{0,32}?)委任(.+)$"),
}
# Full intervals between the modal and the verb. A blank interval is a
# missing hint, not a determination that there is no precondition.
UNMARKED = {
    EN: re.compile(r"(?:from time to time|in writing(?: under his hand)?|by notice (?:published )?in "
                   r"the Gazette|by notification in the Gazette|by instrument under his hand|also)?"),
    TC: re.compile(r"(?:(?:為施行本(?:條例|條|部|分部)|為本條例的施行|為施行第81條),?而?)?"
                   r"(?:不時|[以藉]?書面(?:方式)?|藉憲報公告|藉其親筆簽署的文書|親自簽署文書|根據本條例|"
                   r"[按以](?:其|它|該局)認為(?:適當|合適)的(?:條款及)?條件)?"),
}
MARKED = {
    EN: (
        ("councilRecommendation", r"on the recommendation of the Council"),
        ("chiefJusticeRecommendation", r"on the recommendation of the Chief Justice"),
        ("fsApproval", r"with the approval of the Financial Secretary"),
        ("priorFSApproval", r"with the prior approval of the Financial Secretary"),
        ("priorCEApproval", r"with the prior approval of the Chief Executive"),
        ("secretaryApproval", r"subject to the approval of the Secretary"),
    ),
    TC: (
        ("councilRecommendation", r"根據校董會的推薦而"),
        ("chiefJusticeRecommendation", r"按終審法院首席法官的建議(?:,為本條例的目的)?"),
        ("fsApproval", r"在財政司司長的?批准下"),
        ("priorFSApproval", r"在獲得財政司司長的事先批准下"),
        ("priorCEApproval", r"在獲得行政長官的事先批准下"),
        ("secretaryApproval", r"在局長的批准下(?:,按議會認為合適的條款|,為施行本(?:部|條例\(第5部除外\))而以書面)?"),
    ),
}
VETO = {
    EN: re.compile(r"\b(?:appoint|approval|consent|recommendation|unless|except|subject to|provided that)\b", re.I),
    TC: re.compile(r"委任|批准|同意|建議|推薦|除非|但[凡如若]|規限"),
}
TERM = {
    EN: re.compile(r"\bfor a term not exceeding ([1-9][0-9]?) years?\.$"),
    TC: re.compile(r"任期均?(?:不得超逾|不超過)([1-9][0-9]?)年。$"),
}
YEARS = {EN: re.compile(r"\b[0-9]+ years?\b", re.I), TC: re.compile(r"[0-9]+年")}
EN_OBJECT = re.compile(
    r"^(?:in writing )?(?:a |an |the |any |other |one or more |such (?:other |number of )?|1 |3 to 6 )?"
    r"(?:legally qualified |eligible |provisional |appointed )?"
    r"(?P<head>persons?|members?|public officers?|judges?|auditors?|chairman|secretary|"
    r"legal practitioners?|legal advisers?)\b", re.I)
EN_HEADS = {
    "person": "person", "member": "member", "public officer": "publicOfficer",
    "judge": "judge", "auditor": "auditor", "chairman": "chair",
    "secretary": "secretary", "legal practitioner": "legalPractitioner", "legal adviser": "legalAdviser",
}
TC_OBJECT = (
    ("person", r"(?:一名|任何)(?:合資格)?人士|一人|任何人(?!員)|其他人(?!員)|某人|某些人|多於一人|"
               r"(?:其|他)認為(?:適當|合適)的(?:任何)?人|一名具法律專業資格的人"),
    ("publicOfficer", r"(?:一名(?:或超過一名)?|任何|其他|職級不低於訂明職級的|其認為適合的|"
                      r"機電工程署的|隸屬機電工程署的|受僱於(?:香港海關|公司註冊處)的任何)?公職人員"),
    ("member", r"(?:土地審裁處|研訊小組的|特別評估委員會的|審裁處|委員會)?(?:一[名位]|1名|任何)?"
               r"(?:上訴委員團|上訴委員備選小組)?(?:成員|委員)(?!會|團)"),
    ("auditor", r"(?:一名(?:或多於一名)?)?核數師"),
    ("judge", r"(?:一名|3名至6名)(?:合資格)?法官"),
    ("secretary", r"(?:一名(?:委員會|臨時)?|委員會的)?秘書(?!長)"),
    ("chair", r"主席"),
    ("legalPractitioner", r"一名法律執業者"),
    ("legalAdviser", r"(?:一名)?法律顧問"),
)


def object_head(lang, tail):
    if lang == EN:
        match = EN_OBJECT.match(tail)
        return EN_HEADS.get(match["head"].lower().removesuffix("s")) if match else None
    matches = [name for name, pat in TC_OBJECT if re.match(pat, tail)]
    return matches[0] if len(matches) == 1 else None


def parse(lang, text):
    """Return one direct personal appointment signature or abstain."""
    m = HEAD[lang].fullmatch(text)
    if not m:
        return None
    actor, modal, interval, tail = m.groups()
    if VETO[lang].search(tail):
        return None
    interval = interval.strip(" ,")
    hint = "unmarked" if UNMARKED[lang].fullmatch(interval) else next(
        (code for code, pat in MARKED[lang] if re.fullmatch(pat, interval)), None)
    obj = object_head(lang, tail)
    terms = TERM[lang].findall(tail)
    if len(YEARS[lang].findall(tail)) != len(terms):
        return None
    return (actor, modal, obj, hint, terms[0] if terms else "-") if obj and hint else None


def compatible(en, tc):
    if not en or not tc:
        return False
    who, modal, obj, hint, years = en
    other, verb, target, gate, bound = tc
    return (other in ACTORS.get(who, "").split() and modal in MODE[EN] and verb in MODE[TC] and
            (modal == "may") == (verb == "可") and obj == target and obj in EN_HEADS.values() and
            years == bound and re.fullmatch(r"-|[1-9][0-9]?", years) and
            hint == gate and hint in {"unmarked", *(k for k, _ in MARKED[EN])})


@dataclass(frozen=True)
class Record:
    chapter: str
    version: str
    printed: str
    en_pos: int
    tc_pos: int
    actor_en: str
    actor_tc: str
    modal_en: str
    modal_tc: str
    object_en: str
    object_tc: str
    hint_en: str
    hint_tc: str
    years_en: str
    years_tc: str
    en_sha256: str
    tc_sha256: str


def project(chapter, version, a, b):
    if "@" in a.key or a.key != b.key or a.route != "ready" or b.route != "ready":
        return None
    if "appoint" not in a.text or "委任" not in b.text:
        return None
    left = parse(EN, a.text)
    right = parse(TC, b.text)
    if not compatible(left, right):
        return None
    return Record(chapter, version, a.key, a.pos, b.pos, *[item for pair in zip(left, right) for item in pair],
                  current.text_hash(a.text), current.text_hash(b.text))


def withheld_sections(root):
    """Do not rely on status alone. See the editorial note in Cap. 151, s.26B."""
    return {scan.printed_path("section", el, "") for el in root.iterfind("{*}main//{*}section")
            if (el.find(".//{*}editorialNote") is not None or
                el.find(".//{*}commencementNote") is not None)}


def extract(directory):
    rows = []
    audit = norms.frozen(directory)
    for i, (chapter, meta, roots) in enumerate(role_scan.pairs(directory, audit)):
        if meta[EN]["type"] != "O" or not role_scan.active_pair(chapter, meta, roots):
            continue
        withheld = withheld_sections(roots[EN]) | withheld_sections(roots[TC])
        labels = {}
        sides = [norms.project(roots[lang], meta[lang], 2*i+k, lang, True, labels=labels)
                 for k, lang in enumerate(hkel.LANGUAGES, 1)]
        for a, b in norms.paired(*sides):
            if a.key.partition("_")[0] in withheld:
                continue
            if (r := project(chapter, meta[EN]["version"][:10], a, b)) is not None:
                rows.append(r)
    return rows


def render(rows):
    f = io.StringIO(newline="")
    writer = csv.writer(f, dialect="excel-tab", lineterminator="\n")
    writer.writerow(HEADER)
    writer.writerows(map(astuple, rows))
    return f.getvalue()


def pinned():
    meta = release.read(release.SOURCES)
    require(meta["release"] == release.RELEASE == current.release_id(meta["sources"])
            and current.file_hash(release.EDITION) == meta["editions_sha256"], "Changed edition index")
    rows = release.checked_rows(release.EDITION.read_text(encoding="utf-8"))
    return {(r["chapter"], r["language"]): r for r in rows}


def decode(text):
    reader = csv.reader(io.StringIO(text), dialect="excel-tab", strict=True)
    require(tuple(next(reader, [])) == HEADER, "Unexpected columns")
    rows = []
    for fields in reader:
        require(len(fields) == len(HEADER), "Wrong field count")
        rows.append(Record(*fields[:3], *map(int, fields[3:5]), *fields[5:]))
    require(render(rows) == text, "Noncanonical appointment data")
    return rows


def validate(rows, editions):
    locations = set()
    previous = ("", 0)
    for r in rows:
        key = r.chapter, r.printed
        require(re.fullmatch(r"[1-9][0-9]{0,3}", r.chapter)
                and re.fullmatch(r"s[0-9]+[A-Z]{0,6}(?:_[0-9A-Za-z]{1,12})*", r.printed)
                and re.fullmatch(r"[0-9]{4}-[0-9]{2}-[0-9]{2}", r.version)
                and 0 < r.en_pos and 0 < r.tc_pos and key not in locations
                and previous < (r.chapter, r.en_pos), f"Unexpected location {key}")
        previous = r.chapter, r.en_pos
        locations.add(key)
        for lang in hkel.LANGUAGES:
            edition = editions[r.chapter, lang]
            require(edition["version"][:10] == r.version and edition["type"] == "O"
                    and edition["current"] == "true" and edition["pencil_marked"] == "false"
                    and edition["status"] == "InEffect" and edition["status_code"] == "1",
                    f"Edition unavailable at {key} in {lang}")
        require(compatible((r.actor_en, r.modal_en, r.object_en, r.hint_en, r.years_en),
                           (r.actor_tc, r.modal_tc, r.object_tc, r.hint_tc, r.years_tc)),
                f"Inconsistent cues at {key}")
        require(all(re.fullmatch("[a-f0-9]{64}", d) for d in (r.en_sha256, r.tc_sha256)),
                f"Malformed normalized digest at {key}")
    require(("151", "s26B_1") not in locations, "Suspension note was overlooked")


def summary(rows, editions):
    return {
        "credit": hkel.CREDIT, "release": release.RELEASE,
        "projection_sha256": current.text_hash(render(rows)),
        "editions_sha256": current.file_hash(release.EDITION),
        "cap1_version": editions["1", EN]["version"][:10],
        "sections": ["2(1)", "42(a)", "42(c)", "42 proviso"],
        "unit": "Bilingual printed block, subject to external legal and factual review",
        "paired_blocks": len(rows), "chapters": len({r.chapter for r in rows}),
        "source_mandates": Counter("authority" if r.modal_en == "may" else "duty" for r in rows),
        "objects": Counter(r.object_en for r in rows),
        "visible_conditions": Counter(r.hint_en for r in rows),
        "years_ceiling": Counter(r.years_en for r in rows if r.years_en != "-"),
    }


EXAMPLES = """-- Hypothetical review inputs. No facts about any individual or proposed action.
private def assumeReviewed (p : Proposal) (gates : List Requirement)
    (answers : List Response := []) : Review where
  proposal := some p
  applicableVersionAndScope := some true
  grantAsRead := some true
  holderActingUnderThisGrant := some true
  personAppointedUnderThisGrant := some true
  contraryIntentionForThisPower := some false
  otherConditionsMet := some true
  requirements := some gates
  responses := answers

-- Exchange Fund Ordinance. The duty to appoint is distinct from the further power.
private def ma : Proposal := ⟨cap66_s5A_1.loc, .remove, "example-MA", none⟩

theorem ma_conditional :
    cap66_s5A_1.mandate = some .duty ∧
    evaluate cap66_s5A_1 ma (assumeReviewed ma []) = .power .remove ∧
    evaluate cap66_s5A_1 ma { assumeReviewed ma [] with requirements := none } = .unknown ∧
    evaluate cap66_s5A_1 ma { assumeReviewed ma [] with
      contraryIntentionForThisPower := some true } = .outside := by decide +kernel

-- City University of Hong Kong Ordinance. Original recommendation is not carried over.
private def city : Proposal := ⟨cap1132_s4_4.loc, .suspend, "example-city", none⟩
private def council : Requirement := ⟨.recommendation, "Council", false⟩
private def cityResponse (p : Option Proposal) (b : Bool) : Response := ⟨p, council, b⟩

theorem council_review :
    cap1132_s4_4.mandate = some .authority ∧
    evaluate cap1132_s4_4 city (assumeReviewed city []) = .unknown ∧
    evaluate cap1132_s4_4 city (assumeReviewed city [council]
      [cityResponse none true]) = .unknown ∧
    evaluate cap1132_s4_4 city (assumeReviewed city [council]
      [cityResponse (some city) false]) = .conditionFailed ∧
    evaluate cap1132_s4_4 city (assumeReviewed city [council]
      [cityResponse (some city) true]) = .power .suspend := by decide +kernel

-- Deposit Protection Scheme Ordinance. The visible prior-approval cue matters.
private def audit : Proposal := ⟨cap581_s19_1.loc, .reappoint, "example-audit", none⟩
private def priorFS : Requirement := ⟨.approval, "Financial Secretary", true⟩

theorem prior_approval :
    evaluate cap581_s19_1 audit (assumeReviewed audit [priorFS]
      [⟨some audit, { priorFS with prior := false }, true⟩]) = .unknown ∧
    evaluate cap581_s19_1 audit (assumeReviewed audit [priorFS]
      [⟨some audit, priorFS, true⟩]) = .power .reappoint := by decide +kernel

-- Hong Kong Examinations and Assessment Authority Ordinance. One role at a time.
private def term (years : Option Nat) : Proposal :=
  ⟨cap261_s3_5_a.loc, .specifyTerm, "example-HKEAA", years⟩

private def testTerm (years : Option Nat) : Outcome :=
  evaluate cap261_s3_5_a (term years) (assumeReviewed (term years) [])

theorem three_year_ceiling :
    testTerm none = .unknown ∧ testTerm (some 0) = .unknown ∧
    testTerm (some 3) = .power .specifyTerm ∧
    testTerm (some 4) = .conditionFailed := by decide +kernel"""


def lean(rows):
    lines = ["import HKLaw.Appointments", "",
             "-- Generated from the dated bilingual projection by scripts/appointments.py.",
             "-- Department of Justice, HKeL via DATA.GOV.HK. Source rights remain with the providers.",
             "namespace HKLaw.Appointments.Snapshot", "", "set_option maxRecDepth 8192",
             "set_option maxHeartbeats 4000000", ""]
    names = []
    for r in rows:
        name = f"cap{r.chapter}_{r.printed}"
        names.append(name)
        bounds = ["none" if n == "-" else f"some {n}" for n in (r.years_en, r.years_tc)]
        mode = "authority" if r.modal_en == "may" else "duty"
        lines += [
            f'def {name} : Row :=',
            f'  ⟨⟨"{r.chapter}", "{r.version}", "{r.printed}", {r.en_pos}, {r.tc_pos}⟩,',
            f'   "{r.actor_en}", "{r.actor_tc}", .{MODE[EN][r.modal_en]}, .{MODE[TC][r.modal_tc]},',
            f'   .{r.object_en}, .{r.object_tc}, .{r.hint_en}, .{r.hint_tc}, {bounds[0]}, {bounds[1]}⟩',
            f'theorem {name}_reading : {name}.mandate = some .{mode} := by decide +kernel', ""]
    lines += ["def rows : List Row := [",
              ",\n".join("  " + ", ".join(names[i:i+5]) for i in range(0, len(names), 5)) + "]", "",
              f"theorem row_count : rows.length = {len(rows)} := by decide +kernel",
              "theorem all_paired : rows.all (fun row => row.mandate.isSome) = true := by decide +kernel",
              "", EXAMPLES, "", "end HKLaw.Appointments.Snapshot", ""]
    return "\n".join(lines)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--from", dest="directory", type=Path, help="Dated release with raw/ and complete/")
    parser.add_argument("--check", action="store_true", help="Compare all outputs without writing them")
    args = parser.parse_args(argv)
    if not args.directory and not args.check:
        parser.error("Use --from DIRECTORY to regenerate, or --check for the offline evidence check")
    try:
        editions = pinned()
        rows = extract(args.directory) if args.directory else decode(TABLE.read_bytes().decode("utf-8"))
        validate(rows, editions)
        report = summary(rows, editions)
        require(report["projection_sha256"] == SHA256, "Revisit changed appointment projection")
        files = {TABLE: render(rows), RESULT: release.dumps(report), LEAN: lean(rows)}
        for path, text in files.items():
            if args.check:
                require(path.read_bytes() == text.encode("utf-8"), f"Stale file {path.name}")
            else:
                path.write_bytes(text.encode("utf-8"))
        method = "verified XML" if args.directory else "frozen evidence"
        print(f"Appointment readings from {method} · {len(rows)} paired blocks · {report['chapters']} chapters")
    except (OSError, ValueError, KeyError, TypeError, csv.Error, zipfile.BadZipFile) as error:
        print(f"Appointment check failed: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
