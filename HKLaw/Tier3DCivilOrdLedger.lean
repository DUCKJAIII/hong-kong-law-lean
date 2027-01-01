import HKLaw.AppointmentsData
import HKLaw.FineData
import HKLaw.OrdinanceTierClassification
import HKLaw.OrdinanceTierLists
import HKLaw.Qualifications
import HKLaw.RegistryData

/-!
# Tier 3D No-Fine-Snapshot Ordinances Cross-Ledger · 第 3D 層無附表 8 快照條例跨帳冊核對

Cross-checks all `341` `.inEffect` non-flagship principal Hong Kong ordinances
that carry `0` extracted Schedule 8 fine rows in `HKLaw.Fines.Snapshot` across
four compiled snapshot modules (`7 December 2026` release `a06088fd2679d2bf48262ac6`,
Department of Justice via DATA.GOV.HK, `https://www.elegislation.gov.hk/`; source
rights remain with the HKSAR Government and providers), sharing canonical chapter
classification with `#73`–`#75` and `#77` via `HKLaw.OrdinanceTierClassification`.

## Snapshot-presence labels and extraction-scope caveats

* **`3C` (`352` chapters) vs `3D` (`341` chapters)**: Defined strictly by whether
  `HKLaw.Fines.Snapshot` has extracted Schedule 8 rows (`Cap. 128` resolves to `3C`
  via its `.prescription` row).
* **What `3D` (`0` snapshot rows) does NOT mean**: Absence from `HKLaw.Fines.Snapshot`
  never implies an ordinance is civil-only or lacks statutory penalties. `3D`
  includes `Cap. 511` (`11` withheld repetition pairs in `results/fines.json`, plus
  `5` single-sided withheld locations across `Cap. 388`, `483`, `646`, and `1023`),
  `Cap. 132` (`pencilMarked = some true` and direct monetary penalties outside
  Schedule 8 level wording), and `64` fine-bearing `3E` subsidiary chapters (`366`
  Schedule 8 rows) made under `3D` parent ordinances.
* Zero verbatim statutory text is reproduced.
-/

namespace HKLaw.Tier3DCivilOrdLedger

open HKLaw
open HKLaw.Appointments
open HKLaw.Current
open HKLaw.Fines
open HKLaw.Fines.Snapshot
open HKLaw.OrdinanceTierClassification
open HKLaw.OrdinanceTierLists
open HKLaw.Qualifications
open HKLaw.Registry
open HKLaw.Registry.Snapshot

set_option maxRecDepth 8192
set_option maxHeartbeats 16000000

export HKLaw.OrdinanceTierClassification
  (StrTree CatalogueTier flagship3BChapters flagship3BTree
   fineChapterList fineChapterTree tier3CChaptersSorted tier3CTree
   tier3DChaptersSorted tier3DTree classifyChapter dedupAdj sortStr sortedInter)

def tier3DFastTree : StrTree :=
  StrTree.fromSorted tier3DChaptersAscii

def isTier3DChapter (ch : String) : Bool :=
  classifyChapter ch == .t3DNoFineSnapshotOrdinance

def tier3DAppointments : List Appointments.Row :=
  let dT := tier3DFastTree
  if dT.force then
    Appointments.Snapshot.rows.filter fun r => dT.contains r.loc.chapter
  else []

def tier3DApptChapters : List String :=
  dedupAdj (sortStr (tier3DAppointments.map (·.loc.chapter)))

def tier3DQualifications :=
  let dT := tier3DFastTree
  if dT.force then
    Qualifications.inventory.filter fun a => dT.contains a.chapter
  else []

def tier3DQualChapters : List String :=
  dedupAdj (sortStr (tier3DQualifications.map (·.chapter)))

def tier3DCrossOverlapChapters : List String :=
  sortedInter tier3DApptChapters tier3DQualChapters

/-! ## 1. Pure head-cursor `RegistryData` check over `341` `3D` ordinances -/

private def scanReg3DSlice (ps : List Part) (cursor : List String) :
    Nat × Bool × Bool × List String :=
  let step (st : Nat × Bool × List String × List String) (e : Edition) :=
    match st with
    | (cnt, ok, cur, pencils) =>
      match cur with
      | [] => (cnt, ok, [], pencils)
      | c :: cs =>
        if e.chapter == c then
          let eOk := e.kind == .ordinance && e.status == .inEffect &&
                     e.latest == some true && e.statusCode == some 1 &&
                     e.route == .examineOrdinary &&
                     (e.pencilMarked == some false || e.pencilMarked == some true)
          let pencils' := if e.pencilMarked == some true then e.chapter :: pencils else pencils
          (cnt + 1, ok && eOk, cs, pencils')
        else (cnt, ok, cur, pencils)
  match ps.foldl (fun acc p => p.rows.foldl step acc) (0, true, cursor, []) with
  | (cnt, ok, rem, pencils) => (cnt, ok, rem.isEmpty, pencils.reverse)

theorem reg3D_half1_verified :
    scanReg3DSlice (Registry.Snapshot.parts.take 50) tier3DChaptersRegHalf1 =
      (95, true, true, ["91", "132"]) := by
  decide +kernel

theorem reg3D_half2_verified :
    scanReg3DSlice (Registry.Snapshot.parts.drop 50) tier3DChaptersRegHalf2 =
      (246, true, true, ["450"]) := by
  decide +kernel

/-! ## 2. Global `0`-fines disjointness + `AppointmentsData` & `Qualifications` cross-ledger -/

structure Tier3DSummary where
  dTreeBounded : Bool
  dListLen : Nat
  fineDisjoint : Bool
  apptLen : Nat
  apptChapters : List String
  apptAllMandateSome : Bool
  apptDuties : Nat
  apptAuthorities : Nat
  apptShallXu : Nat
  apptMayKe : Nat
  apptObjCounts : List Nat
  apptHintCounts : List Nat
  apptAllNoMaxYears : Bool
  qualLen : Nat
  qualChapters : List String
  qualKindCounts : List Nat
  qualEvCounts : List Nat
  qualRevCounts : List Nat
  overlapChapters : List String
  unionChaptersLen : Nat
  deriving Repr, DecidableEq

def compute3DSummary : Tier3DSummary :=
  let dT := tier3DFastTree
  if dT.force then
    let fChs := mergeTwoAscii (mergeTwoAscii fine3BChaptersAscii tier3CChaptersAscii) tier3EFineChaptersAscii
    let apps := Appointments.Snapshot.rows.filter fun r => dT.contains r.loc.chapter
    let aChs := dedupAdj (sortStr (apps.map (·.loc.chapter)))
    let quals := Qualifications.inventory.filter fun a => dT.contains a.chapter
    let qChs := dedupAdj (sortStr (quals.map (·.chapter)))
    ⟨dT.bounded none none,
     tier3DChaptersAscii.length,
     (sortedInter tier3DChaptersAscii fChs).isEmpty,
     apps.length,
     aChs,
     apps.all (fun r => r.mandate.isSome),
     (apps.filter (fun r => r.mandate == some .duty)).length,
     (apps.filter (fun r => r.mandate == some .authority)).length,
     (apps.filter (fun r => r.en == .shall && r.tc == .xu)).length,
     (apps.filter (fun r => r.en == .may && r.tc == .ke)).length,
     [(apps.filter (fun r => r.objectEN == .person && r.objectTC == .person)).length,
      (apps.filter (fun r => r.objectEN == .judge && r.objectTC == .judge)).length,
      (apps.filter (fun r => r.objectEN == .auditor && r.objectTC == .auditor)).length,
      (apps.filter (fun r => r.objectEN == .publicOfficer && r.objectTC == .publicOfficer)).length],
     [(apps.filter (fun r => r.hintEN == .unmarked && r.hintTC == .unmarked)).length,
      (apps.filter (fun r => r.hintEN == .chiefJusticeRecommendation && r.hintTC == .chiefJusticeRecommendation)).length],
     apps.all (fun r => r.maxYearsEN.isNone && r.maxYearsTC.isNone),
     quals.length,
     qChs,
     [(quals.filter (fun a => a.kind == .transition)).length,
      (quals.filter (fun a => a.kind == .residential)).length,
      (quals.filter (fun a => a.kind == .pendingPart)).length,
      (quals.filter (fun a => a.kind == .transfer)).length,
      (quals.filter (fun a => a.kind == .externalPending)).length,
      (quals.filter (fun a => a.kind == .onlyConnection)).length],
     [(quals.filter (fun a => a.evidence == .bothCues)).length,
      (quals.filter (fun a => a.evidence == .singleCue)).length,
      (quals.filter (fun a => a.evidence == .englishNoteOnly)).length],
     [(quals.filter (fun a => Qualifications.review a.kind == .readSaving)).length,
      (quals.filter (fun a => Qualifications.review a.kind == .testConditions)).length,
      (quals.filter (fun a => Qualifications.review a.kind == .traceMarker)).length],
     sortedInter aChs qChs,
     (dedupAdj (sortStr (aChs ++ qChs))).length⟩
  else
    ⟨false, 0, false, 0, [], false, 0, 0, 0, 0, [], [], false, 0, [], [], [], [], [], 0⟩

def expected3DSummary : Tier3DSummary :=
  ⟨true, 341, true,
   8, ["1114", "122", "322", "472", "511", "589", "66"],
   true, 5, 3, 5, 3, [4, 2, 1, 1], [6, 2], true,
   27, ["1053", "1109", "159", "4", "401", "49", "503", "511", "558", "620", "646", "89", "99"],
   [12, 7, 4, 2, 1, 1], [24, 2, 1], [12, 10, 5],
   ["511"], 19⟩

theorem tier3D_summary_verified : compute3DSummary = expected3DSummary := by
  decide +kernel

theorem tier3D_shared_classification_and_zero_fines :
    tier3DChaptersAscii = tier3DChaptersSorted ∧
    compute3DSummary.dListLen = 341 ∧
    compute3DSummary.fineDisjoint = true ∧
    classifyChapter "128" = .t3CFineSnapshotOrdinance ∧
    classifyChapter "511" = .t3DNoFineSnapshotOrdinance ∧
    classifyChapter "132" = .t3DNoFineSnapshotOrdinance ∧
    classifyChapter "UNLISTED_CHAPTER" = .unlisted := by
  have hb := HKLaw.OrdinanceTierClassification.boundary_chapter_controls
  refine ⟨HKLaw.OrdinanceTierLists.ascii_ordinance_lists_eq_shared.2,
          by rw [tier3D_summary_verified]; rfl,
          by rw [tier3D_summary_verified]; rfl,
          hb.1, hb.2.1, hb.2.2.1, hb.2.2.2.2.2.2.2.2⟩

theorem registry_partition_3D_totals :
    (scanReg3DSlice (Registry.Snapshot.parts.take 50) tier3DChaptersRegHalf1).1 +
      (scanReg3DSlice (Registry.Snapshot.parts.drop 50) tier3DChaptersRegHalf2).1 = 341 ∧
    (scanReg3DSlice (Registry.Snapshot.parts.take 50) tier3DChaptersRegHalf1).2.2.2 ++
      (scanReg3DSlice (Registry.Snapshot.parts.drop 50) tier3DChaptersRegHalf2).2.2.2 =
      ["91", "132", "450"] := by
  rw [reg3D_half1_verified, reg3D_half2_verified]; decide

theorem tier3D_appointments_and_qualifications_totals :
    compute3DSummary.apptLen = 8 ∧
    compute3DSummary.apptChapters = ["1114", "122", "322", "472", "511", "589", "66"] ∧
    compute3DSummary.apptDuties = 5 ∧
    compute3DSummary.apptAuthorities = 3 ∧
    compute3DSummary.apptObjCounts = [4, 2, 1, 1] ∧
    compute3DSummary.apptHintCounts = [6, 2] ∧
    compute3DSummary.apptAllNoMaxYears = true ∧
    compute3DSummary.qualLen = 27 ∧
    compute3DSummary.qualChapters.length = 13 ∧
    compute3DSummary.qualKindCounts = [12, 7, 4, 2, 1, 1] ∧
    compute3DSummary.qualEvCounts = [24, 2, 1] ∧
    compute3DSummary.qualRevCounts = [12, 10, 5] ∧
    compute3DSummary.overlapChapters = ["511"] ∧
    compute3DSummary.unionChaptersLen = 19 := by
  rw [tier3D_summary_verified]; decide

end HKLaw.Tier3DCivilOrdLedger
