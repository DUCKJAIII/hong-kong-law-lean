import HKLaw.AppointmentsData
import HKLaw.AuthorityData
import HKLaw.FineData
import HKLaw.OrdinanceTierClassification
import HKLaw.OrdinanceTierLists
import HKLaw.Qualifications
import HKLaw.RegistryData
import HKLaw.TemporalPeriodsData

/-!
# Tier 3A Constitutional/National Instruments & Tier 3F Not-Yet-In-Operation Ledger ·
# 第 3A 層憲制／全國性文書及第 3F 層尚未實施法例分類帳

Cross-ledger verification over all `60` `.inEffect` constitutional and national
instruments (`Tier 3A`, `HKLaw.Current.Kind.instrument`, identifiers `A1`..`A602`)
and all `24` `.notYet` editions (`Tier 3F`, `2` principal ordinances `Cap. 585`
and `Cap. 657` + `22` subsidiary legislation chapters) in the `7 December 2026`
HKeL release (`a06088fd2679d2bf48262ac6`, Department of Justice via DATA.GOV.HK,
`https://www.elegislation.gov.hk/`; source rights remain with the HKSAR Government
and providers).

## Structural properties and extraction boundaries

* **`Tier 3A` (`60` active `.instrument` editions, all in `part051..part100`)**:
  `54` self-parented (`parent == chapter`) + `6` sub-instruments (`A118A -> A118`,
  `A118B -> A118`, `A217A -> A217`, `A305A -> A305`, `A305B -> A305`,
  `A305C -> A305`); `59` unflagged + `1` `pencilMarked = some true` (`A501`); all
  `60` carry `latest = some true`, `statusCode = some 1`, and `route = .examineOrdinary`,
  with `0` rows across `FineData`, `AuthorityData`, `AppointmentsData`,
  `Qualifications`, and `TemporalPeriodsData`.
* **`Tier 3F` (`24` `.notYet` editions: `11` in `half1`, `13` in `half2`)**:
  `2` `.ordinance` (`Cap. 585`, `Cap. 657`) + `22` `.subsidiary`; all `24` carry
  `latest = some true`, `pencilMarked = some false`, `statusCode = some 6`, and
  `route = .checkCommencement`; parent ordinances split `6` under `3B`, `7` under
  `3C`, `4` under `3D`, and `7` under `3F` (`Cap. 585`, `585A..D`, `Cap. 657`,
  `657A`); all `22` `.subsidiary` chapters appear in `AuthorityData` with
  `screened = false`, `basis = .noSection`, and `reported = .reviewSource`, and `0`
  rows appear in `FineData`, `AppointmentsData`, `Qualifications`, or
  `TemporalPeriodsData`. Zero verbatim statutory text is reproduced.
-/

namespace HKLaw.Tier3AFInstrumentsNotYetLedger

open HKLaw
open HKLaw.Appointments
open HKLaw.Authority
open HKLaw.Current
open HKLaw.OrdinanceTierClassification
open HKLaw.OrdinanceTierLists
open HKLaw.Registry
open HKLaw.Registry.Snapshot
open HKLaw.TemporalPeriods

set_option maxRecDepth 8192
set_option maxHeartbeats 16000000

private def encBytes : List UInt8 → Nat
  | [] => 0
  | b :: bs => (b.toNat + 1) + 257 * encBytes bs

private def encStr (s : String) : Nat :=
  encBytes s.toByteArray.data.toList

inductive NatSet where
  | empty
  | node (k : Nat) (l r : NatSet)
  deriving Repr, DecidableEq

def NatSet.force : NatSet → Bool
  | .empty => true
  | .node _ l r => l.force && r.force

def NatSet.contains (x : Nat) : NatSet → Bool
  | .empty => false
  | .node k l r =>
    if x < k then l.contains x
    else if k < x then r.contains x
    else true

def NatSet.insert (x : Nat) : NatSet → NatSet
  | .empty => .node x .empty .empty
  | .node k l r =>
    if x < k then .node k (l.insert x) r
    else if k < x then .node k l (r.insert x)
    else .node k l r

def NatSet.ofStrs (xs : List String) : NatSet :=
  xs.foldl (fun t s => t.insert (encStr s)) .empty

def tier3FSublegAscii : List String := ["106AH", "10E", "10F", "112DZ", "112EA", "112EB", "112EC", "112ED", "112EE", "156F", "156G", "371E", "503AJ", "525AH", "585A", "585B", "585C", "585D", "633B", "633H", "638D", "657A"]

private def scan3ASlice (ps : List Part) (cursor : List String) :
    Nat × Bool × Bool × Nat × List (String × String) × List String :=
  let step (st : Nat × Bool × List String × Nat × List (String × String) × List String) (e : Edition) :=
    match st with
    | (cnt, ok, cur, selfPar, subPairs, pencils) =>
      match cur with
      | [] => st
      | c :: cs =>
        if e.chapter == c then
          let eOk := e.kind == .instrument && e.status == .inEffect &&
                     e.latest == some true && e.statusCode == some 1 &&
                     e.route == .examineOrdinary &&
                     (e.pencilMarked == some false || e.pencilMarked == some true)
          let isSelf := e.parent == e.chapter
          let subPairs' := if isSelf then subPairs else (e.chapter, e.parent) :: subPairs
          let pencils' := if e.pencilMarked == some true then e.chapter :: pencils else pencils
          (cnt + 1, ok && eOk, cs, selfPar + (if isSelf then 1 else 0), subPairs', pencils')
        else st
  match ps.foldl (fun acc p => p.rows.foldl step acc) (0, true, cursor, 0, [], []) with
  | (cnt, ok, rem, selfPar, subPairs, pencils) =>
    (cnt, ok, rem.isEmpty, selfPar, subPairs.reverse, pencils.reverse)

private def scan3FSlice (bS cS dS fS : NatSet) (ps : List Part) (cursor : List String) :
    Nat × Bool × Bool × List String × Nat × Nat × Nat × Nat × Nat :=
  let step (st : Nat × Bool × List String × List String × Nat × Nat × Nat × Nat × Nat) (e : Edition) :=
    match st with
    | (cnt, ok, cur, ords, nSub, pB, pC, pD, pF) =>
      match cur with
      | [] => st
      | c :: cs =>
        if e.chapter == c then
          let eOk := e.status == .notYet && e.latest == some true &&
                     e.pencilMarked == some false && e.statusCode == some 6 &&
                     e.route == .checkCommencement &&
                     (e.kind == .ordinance || e.kind == .subsidiary)
          let pk := encStr e.parent
          let pTier :=
            if bS.contains pk then 1
            else if cS.contains pk then 2
            else if dS.contains pk then 3
            else if fS.contains pk then 4
            else 0
          let ords' := if e.kind == .ordinance then e.chapter :: ords else ords
          (cnt + 1, ok && eOk && (pTier != 0), cs,
           ords', nSub + (if e.kind == .subsidiary then 1 else 0),
           pB + (if pTier == 1 then 1 else 0),
           pC + (if pTier == 2 then 1 else 0),
           pD + (if pTier == 3 then 1 else 0),
           pF + (if pTier == 4 then 1 else 0))
        else st
  match ps.foldl (fun acc p => p.rows.foldl step acc) (0, true, cursor, [], 0, 0, 0, 0, 0) with
  | (cnt, ok, rem, ords, nSub, pB, pC, pD, pF) =>
    (cnt, ok, rem.isEmpty, ords.reverse, nSub, pB, pC, pD, pF)

structure Tier3AFSummary where
  t3ACnt : Nat
  t3AOk : Bool
  t3ASelfParented : Nat
  t3ASubInstruments : List (String × String)
  t3APencils : List String
  t3FHalf1 : Nat
  t3FHalf2 : Nat
  t3FOk : Bool
  t3FOrdinances : List String
  t3FSubsidiaries : Nat
  t3FParentTiers : Nat × Nat × Nat × Nat
  t3FAuthCount : Nat
  t3FAuthAllUnscreenedReviewSource : Bool
  t3AUnscreenedAuthHits : Nat
  zeroFinesAF : Bool
  zeroApptsAF : Bool
  zeroQualsAF : Bool
  zeroTemporalAF : Bool
  deriving Repr, DecidableEq

def compute3AFSummary : Tier3AFSummary :=
  let bS := NatSet.ofStrs flagship3BChapters
  let cS := NatSet.ofStrs tier3CChaptersAscii
  let dS := NatSet.ofStrs tier3DChaptersAscii
  let aS := NatSet.ofStrs tier3AChaptersReg
  let fList := tier3FChaptersRegHalf1 ++ tier3FChaptersRegHalf2
  let fS := NatSet.ofStrs fList
  let afList := tier3AChaptersReg ++ fList
  let afS := NatSet.ofStrs afList
  let fineSet := NatSet.ofStrs fine3BChaptersAscii |>
    (fun s => tier3CChaptersAscii.foldl (fun t x => t.insert (encStr x)) s) |>
    (fun s => tier3EFineChaptersAscii.foldl (fun t x => t.insert (encStr x)) s)
  if bS.force && cS.force && dS.force && aS.force && fS.force && afS.force && fineSet.force then
    let (aCnt, aOk, aDr, aSelf, aSubs, aPen) := scan3ASlice (Registry.Snapshot.parts.drop 50) tier3AChaptersReg
    let (f1, fok1, fdr1, ord1, sub1, b1, c1, d1, ff1) := scan3FSlice bS cS dS fS (Registry.Snapshot.parts.take 50) tier3FChaptersRegHalf1
    let (f2, fok2, fdr2, ord2, sub2, b2, c2, d2, ff2) := scan3FSlice bS cS dS fS (Registry.Snapshot.parts.drop 50) tier3FChaptersRegHalf2
    let stepAuth (st : List String × Nat × Bool × Nat) (r : Authority.Checked) :=
      match st with
      | (cur, fHits, fOk, aHits) =>
        let aHits' := if aS.contains (encStr r.instrument.chapter) then aHits + 1 else aHits
        match cur with
        | [] => ([], fHits, fOk, aHits')
        | c :: cs =>
          if r.instrument.chapter == c then
            let rOk := !r.instrument.screened && r.instrument.basis == .noSection && r.reported == .reviewSource
            (cs, fHits + 1, fOk && rOk, aHits')
          else (cur, fHits, fOk, aHits')
    let (fRem, fAuthCnt, fAuthOk, aAuthHits) :=
      Authority.Snapshot.batches.foldl (fun acc b => b.rows.foldl stepAuth acc)
        (tier3FSublegAscii, 0, true, 0)
    let zFine := !(afList.any fun c => fineSet.contains (encStr c))
    let zAppt := !(Appointments.Snapshot.rows.any fun r => afS.contains (encStr r.loc.chapter))
    let zQual := !(Qualifications.inventory.any fun q => afS.contains (encStr q.chapter))
    let (_, _, tpHits) :=
      TemporalPeriods.Snapshot.rows.foldl
        (fun (prev, hit, n) r =>
          if r.chapter == prev then (prev, hit, if hit then n + 1 else n)
          else
            let hit' := afS.contains (encStr r.chapter)
            (r.chapter, hit', if hit' then n + 1 else n))
        ("", false, 0)
    ⟨aCnt, aOk && aDr, aSelf, aSubs, aPen,
     f1, f2, fok1 && fok2 && fdr1 && fdr2 && fRem.isEmpty,
     ord1 ++ ord2, sub1 + sub2,
     (b1 + b2, c1 + c2, d1 + d2, ff1 + ff2),
     fAuthCnt, fAuthOk, aAuthHits,
     zFine, zAppt, zQual, tpHits == 0⟩
  else
    ⟨0, false, 0, [], [], 0, 0, false, [], 0, (0,0,0,0), 0, false, 1, false, false, false, false⟩

def expected3AFSummary : Tier3AFSummary :=
  ⟨60, true, 54,
   [("A118A", "A118"), ("A118B", "A118"), ("A217A", "A217"),
    ("A305A", "A305"), ("A305B", "A305"), ("A305C", "A305")],
   ["A501"],
   11, 13, true,
   ["585", "657"], 22,
   (6, 7, 4, 7),
   22, true, 0,
   true, true, true, true⟩

theorem tier3AF_summary_verified :
    compute3AFSummary = expected3AFSummary := by
  decide +kernel

theorem tier3A_60_instruments_and_tier3F_24_notYet_verified :
    compute3AFSummary.t3ACnt = 60 ∧
    compute3AFSummary.t3ASelfParented = 54 ∧
    compute3AFSummary.t3ASubInstruments.length = 6 ∧
    54 + 6 = 60 ∧
    compute3AFSummary.t3APencils = ["A501"] ∧
    compute3AFSummary.t3FHalf1 + compute3AFSummary.t3FHalf2 = 24 ∧
    compute3AFSummary.t3FOrdinances = ["585", "657"] ∧
    compute3AFSummary.t3FSubsidiaries = 22 ∧
    compute3AFSummary.t3FParentTiers = (6, 7, 4, 7) ∧
    6 + 7 + 4 + 7 = 24 ∧
    compute3AFSummary.t3FAuthCount = 22 ∧
    compute3AFSummary.t3FAuthAllUnscreenedReviewSource = true ∧
    compute3AFSummary.t3AUnscreenedAuthHits = 0 ∧
    compute3AFSummary.zeroFinesAF = true ∧
    compute3AFSummary.zeroApptsAF = true ∧
    compute3AFSummary.zeroQualsAF = true ∧
    compute3AFSummary.zeroTemporalAF = true := by
  rw [tier3AF_summary_verified]; decide

end HKLaw.Tier3AFInstrumentsNotYetLedger
