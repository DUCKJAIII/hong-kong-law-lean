import HKLaw.AppointmentsData
import HKLaw.FineData
import HKLaw.OrdinanceTierClassification
import HKLaw.OrdinanceTierLists
import HKLaw.RegistryData

/-!
# Tier 3C Fine-Snapshot Ordinances Appointments Cross-Ledger · 第 3C 層附表 8 快照條例委任條文交叉總帳

Cross-indexes all `116` bilingual appointment rows in
`HKLaw.Appointments.Snapshot.rows` against the full `3,174`-edition catalogue in
`HKLaw.Registry.Snapshot.parts` and all `73` blocks (`5,812` occurrences) of
`HKLaw.Fines.Snapshot.blocks` using `HKLaw.OrdinanceTierClassification`
(`7 December 2026` HKeL release `a06088fd2679d2bf48262ac6`, Department of Justice
via DATA.GOV.HK, `https://www.elegislation.gov.hk/`; source rights remain with the
HKSAR Government and providers).

## Full-catalogue `classifyChapter` boundary and snapshot-presence labels

* **Full-catalogue lookup with explicit `.unlisted`**: `classifyChapter` delegates
  directly to `HKLaw.OrdinanceTierClassification.classifyChapter`, indexing all
  `3,174` `RegistryData` editions rather than only the `88` chapters present in
  `AppointmentsData`. Unlisted identifiers return `.unlisted` (separate from
  `.t3GCeased`), and `Cap. 128` resolves to `.t3CFineSnapshotOrdinance` via its
  `.prescription` row in `HKLaw.Fines.Snapshot` despite having zero appointment rows.
* **`3C` (`352` ordinances) vs `3D` (`341` ordinances)**: Defined strictly by
  whether `HKLaw.Fines.Snapshot` contains extracted Schedule 8 rows (`Cap. 511`
  with `11` withheld rows and `Cap. 132` with direct monetary penalties belong to
  `3D`). Theorems verify snapshot records only; zero verbatim statutory text is
  reproduced.
-/

namespace HKLaw.Tier3COffenceOrdAppointmentsLedger

open HKLaw
open HKLaw.Appointments
open HKLaw.Current
open HKLaw.Fines
open HKLaw.Fines.Snapshot
open HKLaw.OrdinanceTierClassification
open HKLaw.OrdinanceTierLists
open HKLaw.Registry
open HKLaw.Registry.Snapshot

set_option maxRecDepth 8192
set_option maxHeartbeats 16000000

export HKLaw.OrdinanceTierClassification
  (StrTree CatalogueTier flagship3BChapters flagship3BTree
   fineChapterList fineChapterTree tier3CChaptersSorted tier3CTree
   tier3DChaptersSorted tier3DTree classifyChapter)

def sourcePrefix (s : String) : String :=
  String.ofList (s.toList.takeWhile (· != '_'))

def isoDatePrefix (s : String) : String :=
  String.ofList (s.toList.takeWhile (· != 'T'))

/-- Fast UTF-8 byte-offset stem check (`zero String.ofList` allocations in kernel loops):
checks whether `src` has the exact leading section stem (before `'_'`) `stem` (where `stem` contains no `'_'`). -/
private def hasStemAux (stem src : String) : Nat → Nat → Bool
  | 0, idx =>
    if String.Pos.Raw.atEnd stem ⟨idx⟩ then
      String.Pos.Raw.atEnd src ⟨idx⟩ || (String.Pos.Raw.get src ⟨idx⟩ == '_')
    else false
  | fuel + 1, idx =>
    if String.Pos.Raw.atEnd stem ⟨idx⟩ then
      String.Pos.Raw.atEnd src ⟨idx⟩ || (String.Pos.Raw.get src ⟨idx⟩ == '_')
    else if String.Pos.Raw.atEnd src ⟨idx⟩ then
      false
    else
      (String.Pos.Raw.get stem ⟨idx⟩ == String.Pos.Raw.get src ⟨idx⟩) &&
      hasStemAux stem src fuel (idx + 1)

def matchesStemFast (stem src : String) : Bool :=
  hasStemAux stem src stem.utf8ByteSize 0

/-- Fast `YYYY-MM-DD` prefix check against `YYYY-MM-DDTHH:MM:SS` without `String.ofList`. -/
def matchesIsoDateFast (fullIso ymd : String) : Bool :=
  fullIso.toList.takeWhile (· != 'T') == ymd.toList

private def collapseRunsAux : String → List String → List String
  | _, [] => []
  | prev, x :: xs =>
    if x == prev then collapseRunsAux prev xs else x :: collapseRunsAux x xs

def collapseRuns : List String → List String
  | [] => []
  | x :: xs => x :: collapseRunsAux x xs

def apptChapters : List String :=
  collapseRuns (Appointments.Snapshot.rows.map (·.loc.chapter))

def appt3BChapters : List String := ["123", "200", "282", "362", "374", "41", "485", "486", "571", "615", "622"]
def appt3CChapters : List String := ["1075", "1115", "1116", "1126", "113", "1132", "1135", "1141", "1145", "131", "138", "161", "163", "208", "261", "277", "28", "283", "285", "291", "311", "318", "349", "360", "365", "368", "371", "397", "400", "408", "409", "415", "424", "444", "446", "47", "473", "478", "493", "494", "498", "504", "505", "506", "51", "516", "518", "542", "548", "556", "561", "563", "565", "576", "581", "583", "584", "587", "594", "595", "601", "618", "625", "629", "630", "635", "653", "658", "8", "92"]
def appt3DChapters : List String := ["1114", "122", "322", "472", "511", "589", "66"]
def apptFine81Cursor : List String := ["1075", "1115", "1116", "1126", "113", "1132", "1135", "1141", "1145", "123", "131", "138", "161", "163", "200", "208", "261", "277", "28", "282", "283", "285", "291", "311", "318", "349", "360", "362", "365", "368", "371", "374", "397", "400", "408", "409", "41", "415", "424", "444", "446", "47", "473", "478", "485", "486", "493", "494", "498", "504", "505", "506", "51", "516", "518", "542", "548", "556", "561", "563", "565", "571", "576", "581", "583", "584", "587", "594", "595", "601", "615", "618", "622", "625", "629", "630", "635", "653", "658", "8", "92"]
def apptReg88Cursor : List String := ["8", "28", "41", "47", "51", "66", "92", "113", "122", "123", "131", "138", "161", "163", "200", "208", "261", "277", "282", "283", "285", "291", "311", "318", "322", "349", "360", "362", "365", "368", "371", "374", "397", "400", "408", "409", "415", "424", "444", "446", "472", "473", "478", "485", "486", "493", "494", "498", "504", "505", "506", "511", "516", "518", "542", "548", "556", "561", "563", "565", "571", "576", "581", "583", "584", "587", "589", "594", "595", "601", "615", "618", "622", "625", "629", "630", "635", "653", "658", "1075", "1114", "1115", "1116", "1126", "1132", "1135", "1141", "1145"]

private theorem appt_partition_eq_ascii :
    appt3BChapters = sortedInter apptChapters flagship3BChapters ∧
    appt3CChapters = sortedInter apptChapters tier3CChaptersAscii ∧
    appt3DChapters = sortedInter apptChapters tier3DChaptersAscii ∧
    apptFine81Cursor = sortedInter apptChapters
      (mergeTwoAscii (mergeTwoAscii fine3BChaptersAscii tier3CChaptersAscii) tier3EFineChaptersAscii) := by
  decide +kernel

theorem appt_partition_eq_shared :
    appt3BChapters = sortedInter apptChapters flagship3BChapters ∧
    appt3CChapters = sortedInter apptChapters tier3CChaptersSorted ∧
    appt3DChapters = sortedInter apptChapters tier3DChaptersSorted ∧
    apptFine81Cursor = sortedInter apptChapters fineChapterList := by
  have ha := appt_partition_eq_ascii
  have ho := HKLaw.OrdinanceTierLists.ascii_ordinance_lists_eq_shared
  have hf := HKLaw.OrdinanceTierLists.fine_ascii_partition_exact
  refine ⟨ha.1, ?_, ?_, ?_⟩
  · rw [← ho.1]; exact ha.2.1
  · rw [← ho.2]; exact ha.2.2.1
  · rw [← hf.2.2.2.2.2]; exact ha.2.2.2

def tier3CRows : List Row :=
  Appointments.Snapshot.rows.filter fun r => appt3CChapters.contains r.loc.chapter

def tier3CChapters : List String := appt3CChapters

def rowsInChapter3C (ch : String) : Nat :=
  (tier3CRows.filter fun r => r.loc.chapter == ch).length

/-- Store raw native `e.versionDate` strings (zero `String.ofList` during the 3,174-row scan!). -/
private def scanRegApptCursor : Bool × List String × List (String × String) :=
  let step (st : Bool × List String × List (String × String)) (e : Edition) :=
    match st with
    | (ok, cur, acc) =>
      match cur with
      | [] => (ok, [], acc)
      | c :: cs =>
        if e.chapter == c then
          let eOk := e.kind == .ordinance && e.status == .inEffect &&
                     e.statusCode == some 1 && e.latest == some true &&
                     e.pencilMarked == some false
          (ok && eOk, cs, (e.chapter, e.versionDate) :: acc)
        else
          (ok, cur, acc)
  Registry.Snapshot.parts.foldl (fun acc p => p.rows.foldl step acc) (true, apptReg88Cursor, [])

def lookupAssocStr : List (String × String) → String → Option String
  | [], _ => none
  | (k, v) :: rest, q => if k == q then some v else lookupAssocStr rest q

/-- Pre-grouped `(chapter, stems)` over the `116` appointment rows (`88` chapters). -/
private def buildApptStems : List Row → List (String × List (List Char))
  | [] => []
  | r :: rs =>
    let st := r.loc.printed.toList.takeWhile (· != '_')
    match buildApptStems rs with
    | (ch, sts) :: rest =>
      if ch == r.loc.chapter then (ch, st :: sts) :: rest
      else (r.loc.chapter, [st]) :: (ch, sts) :: rest
    | [] => [(r.loc.chapter, [st])]

private def matchesCharStem : List Char → List Char → Bool
  | [], [] => true
  | [], '_' :: _ => true
  | [], _ => false
  | p :: ps, c :: cs => (p == c) && matchesCharStem ps cs
  | _, [] => false

private def lookupStems : List (String × List (List Char)) → String → List (List Char)
  | [], _ => []
  | (k, v) :: rest, q => if k == q then v else lookupStems rest q

structure FineChapterSummary where
  chapter : String
  versions : List String
  stemHits : Nat
  count : Nat
  liability : Nat
  prescription : Nat
  context : Nat
  level1 : Nat
  level2 : Nat
  level3 : Nat
  level4 : Nat
  level5 : Nat
  level6 : Nat
  deriving Repr, DecidableEq

private def addUniqueStr (s : String) (xs : List String) : List String :=
  if xs.contains s then xs else s :: xs

private def mkSingleSummary (r : Occurrence) (hitStem : Bool) : FineChapterSummary :=
  ⟨r.chapter, [r.version], if hitStem then 1 else 0, 1,
   if r.cue == .liability then 1 else 0,
   if r.cue == .prescription then 1 else 0,
   if r.cue == .context then 1 else 0,
   if r.level == 1 then 1 else 0,
   if r.level == 2 then 1 else 0,
   if r.level == 3 then 1 else 0,
   if r.level == 4 then 1 else 0,
   if r.level == 5 then 1 else 0,
   if r.level == 6 then 1 else 0⟩

private def addFineRow (s : FineChapterSummary) (r : Occurrence) (hitStem : Bool) : FineChapterSummary :=
  ⟨s.chapter,
   addUniqueStr r.version s.versions,
   s.stemHits + (if hitStem then 1 else 0),
   s.count + 1,
   s.liability + (if r.cue == .liability then 1 else 0),
   s.prescription + (if r.cue == .prescription then 1 else 0),
   s.context + (if r.cue == .context then 1 else 0),
   s.level1 + (if r.level == 1 then 1 else 0),
   s.level2 + (if r.level == 2 then 1 else 0),
   s.level3 + (if r.level == 3 then 1 else 0),
   s.level4 + (if r.level == 4 then 1 else 0),
   s.level5 + (if r.level == 5 then 1 else 0),
   s.level6 + (if r.level == 6 then 1 else 0)⟩

private def stepFineApptFast
    (stemMap : List (String × List (List Char)))
    (st : String × Bool × List (List Char) × List String × Nat × List FineChapterSummary)
    (r : Occurrence) :
    String × Bool × List (List Char) × List String × Nat × List FineChapterSummary :=
  match st with
  | (prev, hit, curStems, cur, tot, acc) =>
    let (hit', curStems', cur') :=
      if r.chapter == prev then (hit, curStems, cur)
      else match cur with
      | c :: cs =>
        if r.chapter == c then (true, lookupStems stemMap c, cs)
        else (false, [], cur)
      | [] => (false, [], [])
    if !hit' then
      (r.chapter, false, [], cur', tot + 1, acc)
    else
      let srcCs := r.source.toList
      let hitStem := curStems'.any (fun p => matchesCharStem p srcCs)
      let acc' :=
        match acc with
        | s :: rest =>
          if s.chapter == r.chapter then addFineRow s r hitStem :: rest
          else mkSingleSummary r hitStem :: s :: rest
        | [] => [mkSingleSummary r hitStem]
      (r.chapter, true, curStems', cur', tot + 1, acc')

def fineApptScan : Nat × Bool × List FineChapterSummary :=
  let stemMap := buildApptStems Appointments.Snapshot.rows
  match Fines.Snapshot.blocks.foldl (fun st b => b.rows.foldl (stepFineApptFast stemMap) st)
      ("", false, [], apptFine81Cursor, 0, []) with
  | (_, _, _, rem, tot, acc) => (tot, rem.isEmpty, acc.reverse)

def findFineSummary : List FineChapterSummary → String → Option FineChapterSummary
  | [], _ => none
  | s :: rest, q => if s.chapter == q then some s else findFineSummary rest q

def matchesFineVersion (sums : List FineChapterSummary) (r : Row) : Bool :=
  match findFineSummary sums r.loc.chapter with
  | some s => s.versions == [r.loc.version]
  | none => false

private def checkNodup {α : Type} [BEq α] : List α → Bool
  | [] => true
  | x :: xs => !xs.contains x && checkNodup xs

structure ApptLedgerSummary where
  totalApptRows : Nat
  distinctApptChaps : Nat
  regAllFlagsOk : Bool
  regCursorDrained : Bool
  fineCursorDrained : Bool
  rows3B : Nat
  rows3C : Nat
  rows3D : Nat
  chaps3B : Nat
  chaps3C : Nat
  chaps3D : Nat
  fineTotalScanned : Nat
  fineApptChaps : Nat
  fine3CChaps : Nat
  fine3CRows : Nat
  fine3CLiab : Nat
  fine3CPres : Nat
  fine3CCtx : Nat
  fine3CLevels : List Nat
  mandates : Nat × Nat × Nat
  modalsEN : Nat × Nat × Nat
  modalsTC : Nat × Nat × Nat
  objectsAligned : Bool
  objectCounts : List Nat
  hintsAligned : Bool
  hintCounts : List Nat
  maxYearsAligned : Bool
  maxYearsNone : Nat
  maxYearsThree : List (String × String)
  allKeysNodup : Bool
  multiplicity : Nat × Nat × Nat
  fineVersionMatches : Nat
  regVersionMatches : Nat
  prefixOverlaps3C : Nat
  prefixOverlapsAll : Nat
  deriving Repr, DecidableEq

def computeApptSummary : ApptLedgerSummary :=
  let allRows := Appointments.Snapshot.rows
  let chs := apptChapters
  let (regOk, regRem, regPairs) := scanRegApptCursor
  let (totF, fineDrained, fSums) := fineApptScan
  let r3B := (allRows.filter fun r => appt3BChapters.contains r.loc.chapter).length
  let rows3CList := allRows.filter fun r => appt3CChapters.contains r.loc.chapter
  let r3C := rows3CList.length
  let r3D := (allRows.filter fun r => appt3DChapters.contains r.loc.chapter).length
  let f3C := fSums.filter fun s => appt3CChapters.contains s.chapter
  let matchesRegFast (r : Row) : Bool :=
    match lookupAssocStr regPairs r.loc.chapter with
    | some vd => matchesIsoDateFast vd r.loc.version
    | none => false
  let mults := appt3CChapters.map fun ch => (rows3CList.filter fun r => r.loc.chapter == ch).length
  ⟨allRows.length, chs.length, regOk, regRem.isEmpty, fineDrained,
   r3B, r3C, r3D, appt3BChapters.length, appt3CChapters.length, appt3DChapters.length,
   totF, fSums.length, f3C.length,
   (f3C.map FineChapterSummary.count).sum,
   (f3C.map FineChapterSummary.liability).sum,
   (f3C.map FineChapterSummary.prescription).sum,
   (f3C.map FineChapterSummary.context).sum,
   [(f3C.map FineChapterSummary.level1).sum,
    (f3C.map FineChapterSummary.level2).sum,
    (f3C.map FineChapterSummary.level3).sum,
    (f3C.map FineChapterSummary.level4).sum,
    (f3C.map FineChapterSummary.level5).sum,
    (f3C.map FineChapterSummary.level6).sum],
   ((rows3CList.filter (·.mandate == some .authority)).length,
    (rows3CList.filter (·.mandate == some .duty)).length,
    (rows3CList.filter (·.mandate == none)).length),
   ((rows3CList.filter (·.en == .may)).length,
    (rows3CList.filter (·.en == .shall)).length,
    (rows3CList.filter (·.en == .must)).length),
   ((rows3CList.filter (·.tc == .ke)).length,
    (rows3CList.filter (·.tc == .xu)).length,
    (rows3CList.filter (·.tc == .bixu)).length),
   (rows3CList.all fun r => r.objectEN == r.objectTC),
   [(rows3CList.filter (·.objectEN == .publicOfficer)).length,
    (rows3CList.filter (·.objectEN == .person)).length,
    (rows3CList.filter (·.objectEN == .auditor)).length,
    (rows3CList.filter (·.objectEN == .legalPractitioner)).length,
    (rows3CList.filter (·.objectEN == .member)).length,
    (rows3CList.filter (·.objectEN == .secretary)).length,
    (rows3CList.filter (·.objectEN == .legalAdviser)).length,
    (rows3CList.filter (·.objectEN == .judge)).length,
    (rows3CList.filter (·.objectEN == .chair)).length],
   (rows3CList.all fun r => r.hintEN == r.hintTC),
   [(rows3CList.filter (·.hintEN == .unmarked)).length,
    (rows3CList.filter (·.hintEN == .secretaryApproval)).length,
    (rows3CList.filter (·.hintEN == .councilRecommendation)).length,
    (rows3CList.filter (·.hintEN == .fsApproval)).length,
    (rows3CList.filter (·.hintEN == .priorFSApproval)).length,
    (rows3CList.filter (·.hintEN == .chiefJusticeRecommendation)).length,
    (rows3CList.filter (·.hintEN == .priorCEApproval)).length],
   (rows3CList.all fun r => r.maxYearsEN == r.maxYearsTC),
   (rows3CList.filter (·.maxYearsEN == none)).length,
   ((rows3CList.filter (·.maxYearsEN == some 3)).map fun r => (r.loc.chapter, r.loc.printed)),
   checkNodup (allRows.map fun r => (r.loc.chapter, r.loc.printed)),
   ((mults.filter (· == 1)).length,
    (mults.filter (· > 1)).length,
    mults.foldl Nat.max 0),
   (rows3CList.filter (matchesFineVersion fSums)).length,
   (rows3CList.filter matchesRegFast).length,
   (f3C.map FineChapterSummary.stemHits).sum,
   (fSums.map FineChapterSummary.stemHits).sum⟩

def expectedApptSummary : ApptLedgerSummary :=
  ⟨116, 88, true, true, true,
   17, 91, 8, 11, 70, 7,
   5812, 81, 70, 635, 444, 14, 177, [53, 123, 153, 66, 80, 160],
   (52, 39, 0), (52, 37, 2), (52, 39, 0),
   true, [34, 25, 18, 5, 4, 2, 2, 1, 0],
   true, [82, 3, 2, 1, 1, 1, 1],
   true, 90, [("261", "s3_5_a")],
   true, (55, 15, 5), 91, 91, 0, 0⟩

theorem tier3C_appointments_summary_exact :
    computeApptSummary = expectedApptSummary := by
  decide +kernel

theorem full_catalogue_classifier_cap128_and_unlisted :
    classifyChapter "128" = .t3CFineSnapshotOrdinance ∧
    classifyChapter "511" = .t3DNoFineSnapshotOrdinance ∧
    classifyChapter "132" = .t3DNoFineSnapshotOrdinance ∧
    classifyChapter "A111" = .t3GCeased ∧
    classifyChapter "UNLISTED_CHAPTER" = .unlisted ∧
    (Appointments.Snapshot.rows.filter fun r => r.loc.chapter == "128").length = 0 := by
  have hb := HKLaw.OrdinanceTierClassification.boundary_chapter_controls
  refine ⟨hb.1, hb.2.1, hb.2.2.1, hb.2.2.2.2.2.2.2.1, hb.2.2.2.2.2.2.2.2, ?_⟩
  decide +kernel

theorem global_tier_partition :
    computeApptSummary.totalApptRows = 116 ∧
    computeApptSummary.distinctApptChaps = 88 ∧
    computeApptSummary.rows3B = 17 ∧
    computeApptSummary.rows3C = 91 ∧
    computeApptSummary.rows3D = 8 ∧
    17 + 91 + 8 = 116 ∧
    computeApptSummary.chaps3B = 11 ∧
    computeApptSummary.chaps3C = 70 ∧
    computeApptSummary.chaps3D = 7 ∧
    11 + 70 + 7 = 88 ∧
    appt3DChapters = ["1114", "122", "322", "472", "511", "589", "66"] := by
  rw [tier3C_appointments_summary_exact]; decide

theorem tier3C_mandate_modal_object_hint_maxYears :
    computeApptSummary.mandates = (52, 39, 0) ∧
    computeApptSummary.modalsEN = (52, 37, 2) ∧
    computeApptSummary.modalsTC = (52, 39, 0) ∧
    computeApptSummary.objectsAligned = true ∧
    computeApptSummary.objectCounts = [34, 25, 18, 5, 4, 2, 2, 1, 0] ∧
    computeApptSummary.hintsAligned = true ∧
    computeApptSummary.hintCounts = [82, 3, 2, 1, 1, 1, 1] ∧
    computeApptSummary.maxYearsAligned = true ∧
    computeApptSummary.maxYearsNone = 90 ∧
    computeApptSummary.maxYearsThree = [("261", "s3_5_a")] := by
  rw [tier3C_appointments_summary_exact]; decide

theorem tier3C_edition_parity_disjointness_and_fine_profile :
    computeApptSummary.regAllFlagsOk = true ∧
    computeApptSummary.regCursorDrained = true ∧
    computeApptSummary.fineCursorDrained = true ∧
    computeApptSummary.allKeysNodup = true ∧
    computeApptSummary.multiplicity = (55, 15, 5) ∧
    computeApptSummary.fineVersionMatches = 91 ∧
    computeApptSummary.regVersionMatches = 91 ∧
    computeApptSummary.prefixOverlaps3C = 0 ∧
    computeApptSummary.prefixOverlapsAll = 0 ∧
    computeApptSummary.fine3CChaps = 70 ∧
    computeApptSummary.fine3CRows = 635 ∧
    computeApptSummary.fine3CLiab = 444 ∧
    computeApptSummary.fine3CPres = 14 ∧
    computeApptSummary.fine3CCtx = 177 ∧
    computeApptSummary.fine3CLevels = [53, 123, 153, 66, 80, 160] := by
  rw [tier3C_appointments_summary_exact]; decide

end HKLaw.Tier3COffenceOrdAppointmentsLedger
