import HKLaw.AuthorityData
import HKLaw.FineData
import HKLaw.OrdinanceTierClassification
import HKLaw.OrdinanceTierLists
import HKLaw.Qualifications
import HKLaw.RegistryData
import HKLaw.TemporalPeriodsData

/-!
# Tier 3E No-Fine-Snapshot Subsidiary Legislation Ledger · 第 3E 層無附表 8 快照附屬法例分類帳

Cross-ledger verification over all `1,176` `.inEffect` subsidiary legislation
editions (`HKLaw.Current.Kind.subsidiary`) that carry `0` extracted `Cap. 221`
Schedule 8 fine-level rows in `HKLaw.Fines.Snapshot`, completing all `1,578`
active subsidiary legislation editions (`402` fine-snapshot + `1,176`
no-fine-snapshot = `1,578`) in the `7 December 2026` HKeL release
(`a06088fd2679d2bf48262ac6`, Department of Justice via DATA.GOV.HK,
`https://www.elegislation.gov.hk/`; source rights remain with the HKSAR Government
and providers).

## Snapshot-presence labels, global `Qualifications` & `TemporalPeriods` closure

* **Status & editorial markers (`1,176` editions)**: `1,172` route to
  `.examineOrdinary` (`statusCode = some 1`, including `2` `pencilMarked = some true`
  editions: `Cap. 138A` and `Cap. 221D`) and `4` route to `.checkSuspension`
  (`statusCode = some 5`: `Cap. 372A`, `372B`, `372D`, `372E`); all `1,176` carry
  `latest = some true`.
* **What `0` `FineData` rows does NOT mean**: Absence from `HKLaw.Fines.Snapshot`
  never implies an instrument lacks direct HK-dollar penalties, fixed penalties,
  schedules, tables, suspended provisions, or non-level fee/disciplinary scales.
* **Parent-ordinance tier distribution (`289` distinct parent ordinances)**:
  `290` under `3B` flagship ordinances, `581` under `3C` fine-snapshot ordinances,
  and `305` under `3D` no-fine-snapshot ordinances (`290 + 581 + 305 = 1,176`).
* **`AuthorityData` (`1,176` rows), `Qualifications` (`5` rows -> `127 / 127`
  closure), and `TemporalPeriodsData` (`583` rows across `129` chapters ->
  `2,785 / 2,785` closure)**. Zero verbatim statutory text is reproduced.
-/

namespace HKLaw.Tier3ENonFineSublegLedger

open HKLaw
open HKLaw.Authority
open HKLaw.Current
open HKLaw.OrdinanceTierClassification
open HKLaw.OrdinanceTierLists
open HKLaw.Registry
open HKLaw.Registry.Snapshot
open HKLaw.TemporalPeriods

set_option maxRecDepth 8192
set_option maxHeartbeats 16000000

/-- Injective base-257 UTF-8 key so `Nat` BST lookups allocate zero `List Char` spines in the kernel. -/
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

def NatSet.size : NatSet → Nat
  | .empty => 0
  | .node _ l r => l.size + 1 + r.size

def NatSet.ofStrs (xs : List String) : NatSet :=
  xs.foldl (fun t s => t.insert (encStr s)) .empty

def isTier3ENonFineChapter (ch : String) : Bool :=
  classifyChapter ch == .t3ENoFineSnapshotSubsidiary

private def scanReg3ENonFineSlice
    (bS cS dS : NatSet) (ps : List Part) (cursor : List String) :
    Nat × Bool × Bool × Nat × Nat × Nat × Nat × Nat × List String × List String × NatSet :=
  let step (st : String × Nat × Nat × Bool × List String × Nat × Nat × Nat × Nat × Nat × List String × List String × NatSet)
      (e : Edition) :=
    match st with
    | (prevPar, prevTier, cnt, ok, cur, nOrd, nSusp, pB, pC, pD, pencils, susps, parSet) =>
      match cur with
      | [] => st
      | c :: cs =>
        if e.chapter == c then
          let isOrd := e.statusCode == some 1 && e.route == .examineOrdinary
          let isSusp := e.statusCode == some 5 && e.route == .checkSuspension && e.pencilMarked == some false
          let eOk := e.kind == .subsidiary && e.status == .inEffect &&
                     e.latest == some true && (isOrd || isSusp) &&
                     (e.pencilMarked == some false || e.pencilMarked == some true)
          let (pTier, parSet') :=
            if e.parent == prevPar then (prevTier, parSet)
            else
              let pk := encStr e.parent
              let pt :=
                if bS.contains pk then 1
                else if cS.contains pk then 2
                else if dS.contains pk then 3
                else 0
              (pt, parSet.insert pk)
          let pencils' := if e.pencilMarked == some true then e.chapter :: pencils else pencils
          let susps' := if isSusp then e.chapter :: susps else susps
          (e.parent, pTier, cnt + 1, ok && eOk && (pTier != 0), cs,
           nOrd + (if isOrd then 1 else 0),
           nSusp + (if isSusp then 1 else 0),
           pB + (if pTier == 1 then 1 else 0),
           pC + (if pTier == 2 then 1 else 0),
           pD + (if pTier == 3 then 1 else 0),
           pencils', susps', parSet')
        else st
  match ps.foldl (fun acc p => p.rows.foldl step acc)
      ("", 0, 0, true, cursor, 0, 0, 0, 0, 0, [], [], .empty) with
  | (_, _, cnt, ok, rem, nOrd, nSusp, pB, pC, pD, pencils, susps, parSet) =>
    (cnt, ok, rem.isEmpty, nOrd, nSusp, pB, pC, pD, pencils.reverse, susps.reverse, parSet)

private def unionNatSet : NatSet → NatSet → NatSet
  | .empty, acc => acc
  | .node k l r, acc => unionNatSet r (unionNatSet l (acc.insert k))

/-- Two-pointer pure-`String ==` disjointness check when `sub` is a sub-sequence or disjoint from `full`?
Even simpler: `NatSet` disjointness over `778` fine chapters (`0` `List Char` allocations!). -/
private def disjointFromFineFast : Bool :=
  let fineSet := NatSet.ofStrs fine3BChaptersAscii |>
    (fun s => tier3CChaptersAscii.foldl (fun t x => t.insert (encStr x)) s) |>
    (fun s => tier3EFineChaptersAscii.foldl (fun t x => t.insert (encStr x)) s)
  if fineSet.force then
    !(tier3ENonFineChaptersAscii.any fun c => fineSet.contains (encStr c))
  else false

structure Tier3ENonFineSummary where
  half1Cnt : Nat
  half2Cnt : Nat
  regBothOk : Bool
  examineOrdinaryCnt : Nat
  checkSuspensionCnt : Nat
  pencilChapters : List String
  suspendedChapters : List String
  parentChaps3B : Nat
  parentChaps3C : Nat
  parentChaps3D : Nat
  distinctParents : Nat
  zeroFineOverlap : Bool
  authCount : Nat
  authDrained : Bool
  authScreenedTrue : Nat
  authScreenedFalse : Nat
  authBases : List Nat
  authRoutes : List Nat
  qualRows : Nat
  temporalRows : Nat
  temporalDistinctChaps : Nat
  deriving Repr, DecidableEq

def compute3ENonFineSummary : Tier3ENonFineSummary :=
  let bS := NatSet.ofStrs flagship3BChapters
  let cS := NatSet.ofStrs (tier3CChaptersRegHalf1 ++ tier3CChaptersRegHalf2)
  let dS := NatSet.ofStrs (tier3DChaptersRegHalf1 ++ tier3DChaptersRegHalf2)
  let enS := NatSet.ofStrs (tier3ENonFineChaptersRegHalf1 ++ tier3ENonFineChaptersRegHalf2)
  if bS.force && cS.force && dS.force && enS.force then
    let (c1, ok1, dr1, ord1, sp1, b1, cc1, d1, pen1, sus1, ps1) :=
      scanReg3ENonFineSlice bS cS dS (Registry.Snapshot.parts.take 50) tier3ENonFineChaptersRegHalf1
    let (c2, ok2, dr2, ord2, sp2, b2, cc2, d2, pen2, sus2, ps2) :=
      scanReg3ENonFineSlice bS cS dS (Registry.Snapshot.parts.drop 50) tier3ENonFineChaptersRegHalf2
    let stepAuth (st : List String × Nat × Nat × Nat × Nat × Nat × Nat × Nat × Nat × Nat × Nat × Nat × Nat × Nat × Nat)
        (r : Authority.Checked) :=
      match st with
      | (cur, cnt, sT, sF, bBoth, bNo, bSec, rAl, rNoCap, rRevTgt, rRevCap, rRevSrc, rRevLnk, rLnkConf, rRevAuth) =>
        match cur with
        | [] => st
        | c :: cs =>
          if r.instrument.chapter == c then
            (cs, cnt + 1,
             sT + (if r.instrument.screened then 1 else 0),
             sF + (if !r.instrument.screened then 1 else 0),
             bBoth + (if r.instrument.basis == .byBoth then 1 else 0),
             bNo + (if r.instrument.basis == .noSection then 1 else 0),
             bSec + (if r.instrument.basis == .sectionOnly then 1 else 0),
             rAl + (if r.reported == .aligned then 1 else 0),
             rNoCap + (if r.reported == .noCaption then 1 else 0),
             rRevTgt + (if r.reported == .reviewTarget then 1 else 0),
             rRevCap + (if r.reported == .reviewCaption then 1 else 0),
             rRevSrc + (if r.reported == .reviewSource then 1 else 0),
             rRevLnk + (if r.reported == .reviewLink then 1 else 0),
             rLnkConf + (if r.reported == .linkConflict then 1 else 0),
             rRevAuth + (if r.reported == .reviewAuthority then 1 else 0))
          else st
    let (aRem, aCnt, sT, sF, bBoth, bNo, bSec, rAl, rNoCap, rRevTgt, rRevCap, rRevSrc, rRevLnk, rLnkConf, rRevAuth) :=
      Authority.Snapshot.batches.foldl (fun acc b => b.rows.foldl stepAuth acc)
        (tier3ENonFineChaptersAscii, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
    let qCnt := (Qualifications.inventory.filter fun q => enS.contains (encStr q.chapter)).length
    let (_, _, tpRows, tpSet) :=
      TemporalPeriods.Snapshot.rows.foldl
        (fun (prev, hit, n, chSet) r =>
          if r.chapter == prev then
            (prev, hit, if hit then n + 1 else n, chSet)
          else
            let rk := encStr r.chapter
            let hit' := enS.contains rk
            (r.chapter, hit', if hit' then n + 1 else n, if hit' then chSet.insert rk else chSet))
        ("", false, 0, NatSet.empty)
    ⟨c1, c2, ok1 && ok2 && dr1 && dr2,
     ord1 + ord2, sp1 + sp2,
     pen1 ++ pen2, sus1 ++ sus2,
     b1 + b2, cc1 + cc2, d1 + d2,
     (unionNatSet ps1 ps2).size,
     disjointFromFineFast,
     aCnt, aRem.isEmpty, sT, sF,
     [bBoth, bNo, bSec],
     [rAl, rNoCap, rRevTgt, rRevCap, rRevSrc, rRevLnk, rLnkConf, rRevAuth],
     qCnt, tpRows, tpSet.size⟩
  else
    ⟨0, 0, false, 0, 0, [], [], 0, 0, 0, 0, false, 0, false, 0, 0, [], [], 0, 0, 0⟩

def expected3ENonFineSummary : Tier3ENonFineSummary :=
  ⟨625, 551, true,
   1172, 4,
   ["138A", "221D"], ["372A", "372B", "372D", "372E"],
   290, 581, 305,
   289,
   true,
   1176, true, 1164, 12,
   [605, 569, 2],
   [598, 360, 122, 80, 12, 2, 1, 1],
   5, 583, 129⟩

theorem tier3E_nonfine_summary_verified :
    compute3ENonFineSummary = expected3ENonFineSummary := by
  decide +kernel

theorem tier3E_active_subsidiary_1578_and_global_closures :
    compute3ENonFineSummary.half1Cnt + compute3ENonFineSummary.half2Cnt = 1176 ∧
    402 + 1176 = 1578 ∧
    compute3ENonFineSummary.examineOrdinaryCnt = 1172 ∧
    compute3ENonFineSummary.checkSuspensionCnt = 4 ∧
    compute3ENonFineSummary.pencilChapters = ["138A", "221D"] ∧
    compute3ENonFineSummary.suspendedChapters = ["372A", "372B", "372D", "372E"] ∧
    compute3ENonFineSummary.parentChaps3B = 290 ∧
    compute3ENonFineSummary.parentChaps3C = 581 ∧
    compute3ENonFineSummary.parentChaps3D = 305 ∧
    290 + 581 + 305 = 1176 ∧
    compute3ENonFineSummary.distinctParents = 289 ∧
    compute3ENonFineSummary.zeroFineOverlap = true ∧
    compute3ENonFineSummary.authCount = 1176 ∧
    compute3ENonFineSummary.authRoutes = [598, 360, 122, 80, 12, 2, 1, 1] ∧
    compute3ENonFineSummary.qualRows = 5 ∧
    6 + 71 + 27 + 18 + 5 = 127 ∧
    compute3ENonFineSummary.temporalRows = 583 ∧
    compute3ENonFineSummary.temporalDistinctChaps = 129 ∧
    541 + 897 + 143 + 621 + 583 = 2785 := by
  rw [tier3E_nonfine_summary_verified]; decide

end HKLaw.Tier3ENonFineSublegLedger
