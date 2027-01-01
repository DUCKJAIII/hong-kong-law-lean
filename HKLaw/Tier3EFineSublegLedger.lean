import HKLaw.AuthorityData
import HKLaw.FineData
import HKLaw.OrdinanceTierClassification
import HKLaw.OrdinanceTierLists
import HKLaw.Qualifications
import HKLaw.RegistryData
import HKLaw.TemporalPeriodsData

/-!
# Tier 3E Fine-Snapshot Subsidiary Legislation Ledger · 第 3E 層附表 8 快照附屬法例罰款與授權分類帳

Cross-ledger verification over all `402` `.inEffect` subsidiary legislation
editions (`HKLaw.Current.Kind.subsidiary`) that carry at least one extracted
`Cap. 221` Schedule 8 fine-level row in `HKLaw.Fines.Snapshot` (`2,619` rows,
`sumHkd = 81,824,000`), closing `100%` of `HKLaw.Fines.Snapshot` across all `73`
blocks (`906` flagship `3B` + `2,287` `3C` principal ordinances + `2,619` `3E`
subsidiary legislation = `5,812 / 5,812` rows across `24 + 352 + 402 = 778 / 778`
chapters) for the `7 December 2026` HKeL release (`a06088fd2679d2bf48262ac6`,
Department of Justice via DATA.GOV.HK, `https://www.elegislation.gov.hk/`; source
rights remain with the HKSAR Government and providers).

## Snapshot-presence labels, parent-ordinance cross-links, and caveats

* **Parent-ordinance tier distribution (`127` distinct parent ordinances)**:
  `78` chapters (`400` Schedule 8 rows) are made under `3B` flagship ordinances,
  `260` chapters (`1,853` rows) under `3C` fine-snapshot ordinances, and `64`
  chapters (`366` rows) under `3D` no-fine-snapshot principal ordinances (showing
  concretely that `0` principal-ordinance `FineData` rows in `3D` never implies a
  statutory regime lacks subsidiary Schedule 8 offences).
* **Zero `.prescription` cues in `3E`**: All `2,619` `3E` rows split strictly into
  `2,271` `.liability` and `348` `.context` (`0` `.prescription` rulemaking caps),
  and `0` rows carry the `"rulemaking"` flag token.
* **`AuthorityData`, `Qualifications`, and `TemporalPeriodsData` cross-links**:
  All `402` chapters appear 1-to-1 in `HKLaw.Authority.Snapshot.batches` with
  `screened = true` and parent parity against `RegistryData` (`196` `.aligned`,
  `109` `.noCaption`, `66` `.reviewCaption`, `30` `.reviewTarget`, `1`
  `.reviewLink`), alongside `18` `Qualifications` rows and `621` `TemporalPeriods`
  rows across `161` distinct `3E` chapters.
* **`sumHkd` caveat**: `sumHkd = 81,824,000` is a deterministic ledger checksum
  over extracted Schedule 8 amounts, never cumulative liability. Zero verbatim
  statutory text is reproduced.
-/

namespace HKLaw.Tier3EFineSublegLedger

open HKLaw
open HKLaw.Authority
open HKLaw.Current
open HKLaw.Fines
open HKLaw.Fines.Snapshot
open HKLaw.OrdinanceTierClassification
open HKLaw.OrdinanceTierLists
open HKLaw.Registry
open HKLaw.Registry.Snapshot
open HKLaw.TemporalPeriods

set_option maxRecDepth 8192
set_option maxHeartbeats 16000000

def tier3EFineTree : StrTree :=
  StrTree.fromSorted tier3EFineChaptersAscii

def tier3CTreeFast : StrTree :=
  StrTree.fromSorted tier3CChaptersAscii

def tier3DTreeFast : StrTree :=
  StrTree.fromSorted tier3DChaptersAscii

def isTier3EFineChapter (ch : String) : Bool :=
  classifyChapter ch == .t3EFineSnapshotSubsidiary

def topDensity3EChapters : List (String × Nat) := [
  ("295G", 100), ("548F", 84), ("548I", 76), ("313X", 75), ("313A", 62),
  ("571AQ", 53), ("388B", 51), ("478AF", 48), ("599A", 39), ("537AE", 38)
]

def topFlagCombos3E : List (String × Nat) := [
  ("custody,qualification", 522), ("qualification", 514), ("-", 489),
  ("custody", 478), ("custody,mode,qualification", 132), ("custody,mode", 97),
  ("continuing,custody,qualification", 57), ("continuing", 44)
]

abbrev Vec6 := Nat × Nat × Nat × Nat × Nat × Nat

def bumpVec6 (v : Vec6) (lvl : Nat) : Vec6 :=
  match v with
  | (a, b, c, d, e, f) =>
    match lvl with
    | 1 => (a + 1, b, c, d, e, f)
    | 2 => (a, b + 1, c, d, e, f)
    | 3 => (a, b, c + 1, d, e, f)
    | 4 => (a, b, c, d + 1, e, f)
    | 5 => (a, b, c, d, e + 1, f)
    | 6 => (a, b, c, d, e, f + 1)
    | _ => (a, b, c, d, e, f)

def addVec6 (x y : Vec6) : Vec6 :=
  match x, y with
  | (a1, b1, c1, d1, e1, f1), (a2, b2, c2, d2, e2, f2) =>
    (a1 + a2, b1 + b2, c1 + c2, d1 + d2, e1 + e2, f1 + f2)

def vec6ToList : Vec6 → List Nat
  | (a, b, c, d, e, f) => [a, b, c, d, e, f]

def flagIndicatorTable : List (String × Vec6) := [
  ("custody,qualification", (1, 1, 0, 0, 0, 0)),
  ("qualification", (0, 1, 0, 0, 0, 0)),
  ("custody", (1, 0, 0, 0, 0, 0)),
  ("-", (0, 0, 0, 0, 0, 0)),
  ("custody,mode,qualification", (1, 1, 1, 0, 0, 0)),
  ("custody,mode", (1, 0, 1, 0, 0, 0)),
  ("continuing", (0, 0, 0, 1, 0, 0)),
  ("continuing,custody,qualification", (1, 1, 0, 1, 0, 0)),
  ("mode,qualification", (0, 1, 1, 0, 0, 0)),
  ("continuing,qualification", (0, 1, 0, 1, 0, 0)),
  ("custody,qualification,repeat", (1, 1, 0, 0, 1, 0)),
  ("continuing,custody,mode,qualification", (1, 1, 1, 1, 0, 0)),
  ("mode", (0, 0, 1, 0, 0, 0)),
  ("custody,repeat", (1, 0, 0, 0, 1, 0)),
  ("custody,rulemaking", (1, 0, 0, 0, 0, 1)),
  ("continuing,custody", (1, 0, 0, 1, 0, 0)),
  ("custody,mode,qualification,repeat", (1, 1, 1, 0, 1, 0)),
  ("continuing,custody,repeat", (1, 0, 0, 1, 1, 0)),
  ("rulemaking", (0, 0, 0, 0, 0, 1)),
  ("qualification,repeat", (0, 1, 0, 0, 1, 0)),
  ("continuing,custody,qualification,repeat", (1, 1, 0, 1, 1, 0)),
  ("continuing,mode,qualification", (0, 1, 1, 1, 0, 0)),
  ("continuing,custody,mode", (1, 0, 1, 1, 0, 0)),
  ("continuing,mode", (0, 0, 1, 1, 0, 0)),
  ("custody,mode,qualification,rulemaking", (1, 1, 1, 0, 0, 1)),
  ("custody,mode,repeat", (1, 0, 1, 0, 1, 0)),
  ("repeat", (0, 0, 0, 0, 1, 0)),
  ("custody,qualification,rulemaking", (1, 1, 0, 0, 0, 1)),
  ("continuing,custody,rulemaking", (1, 0, 0, 1, 0, 1)),
  ("continuing,repeat", (0, 0, 0, 1, 1, 0)),
  ("qualification,rulemaking", (0, 1, 0, 0, 0, 1)),
  ("mode,repeat", (0, 0, 1, 0, 1, 0)),
  ("custody,mode,rulemaking", (1, 0, 1, 0, 0, 1)),
  ("continuing,qualification,repeat", (0, 1, 0, 1, 1, 0)),
  ("continuing,rulemaking", (0, 0, 0, 1, 0, 1)),
  ("continuing,custody,mode,qualification,repeat", (1, 1, 1, 1, 1, 0)),
  ("continuing,custody,mode,qualification,rulemaking", (1, 1, 1, 1, 0, 1)),
  ("continuing,custody,qualification,rulemaking", (1, 1, 0, 1, 0, 1)),
  ("continuing,custody,mode,repeat", (1, 0, 1, 1, 1, 0)),
  ("continuing,custody,repeat,rulemaking", (1, 0, 0, 1, 1, 1)),
  ("continuing,qualification,rulemaking", (0, 1, 0, 1, 0, 1)),
  ("mode,qualification,rulemaking", (0, 1, 1, 0, 0, 1)),
  ("continuing,custody,mode,rulemaking", (1, 0, 1, 1, 0, 1)),
  ("custody,repeat,rulemaking", (1, 0, 0, 0, 1, 1))
]

def findFlagVec : List (String × Vec6) → String → Option Vec6
  | [], _ => none
  | (k, v) :: rest, q => if k == q then some v else findFlagVec rest q

private def bumpAssoc : List (String × Nat) → String → List (String × Nat)
  | [], _ => []
  | (k, n) :: rest, q =>
    if k == q then (k, n + 1) :: rest else (k, n) :: bumpAssoc rest q

private def bumpChunk600 (c : Nat × Nat × Nat × Nat × Nat) (idx hkd : Nat) :
    Nat × Nat × Nat × Nat × Nat :=
  match c with
  | (c0, c1, c2, c3, c4) =>
    if idx < 600 then (c0 + hkd, c1, c2, c3, c4)
    else if idx < 1200 then (c0, c1 + hkd, c2, c3, c4)
    else if idx < 1800 then (c0, c1, c2 + hkd, c3, c4)
    else if idx < 2400 then (c0, c1, c2, c3 + hkd, c4)
    else (c0, c1, c2, c3, c4 + hkd)

private def bumpOrd (o : Nat × Nat × Nat × Nat) (ord : Nat) :
    Nat × Nat × Nat × Nat :=
  match o with
  | (gt1, o1, o2, o3) =>
    let gt1' := if ord > 1 then gt1 + 1 else gt1
    match ord with
    | 1 => (gt1', o1 + 1, o2, o3)
    | 2 => (gt1', o1, o2 + 1, o3)
    | 3 => (gt1', o1, o2, o3 + 1)
    | _ => (gt1', o1, o2, o3)

/-! ## 1. Pure head-cursor Registry scan over `402` `3E` fine-bearing chapters (`<= 50` parts per half) -/

private def scanReg3EFineSlice (ps : List Part) (cursor : List String) :
    Nat × Bool × Bool × Nat × Nat × Nat × List (String × Nat) :=
  let bT := flagship3BTree
  let cT := tier3CTreeFast
  let dT := tier3DTreeFast
  if bT.force && cT.force && dT.force then
    let step (st : Nat × Bool × List String × Nat × Nat × Nat × List (String × Nat)) (e : Edition) :=
      match st with
      | (cnt, ok, cur, pB, pC, pD, pList) =>
        match cur with
        | [] => (cnt, ok, [], pB, pC, pD, pList)
        | c :: cs =>
          if e.chapter == c then
            let eOk := e.kind == .subsidiary && e.status == .inEffect &&
                       e.latest == some true && e.pencilMarked == some false &&
                       e.statusCode == some 1 && e.route == .examineOrdinary
            let pTier :=
              if bT.contains e.parent then 1
              else if cT.contains e.parent then 2
              else if dT.contains e.parent then 3
              else 0
            (cnt + 1, ok && eOk && (pTier != 0), cs,
             pB + (if pTier == 1 then 1 else 0),
             pC + (if pTier == 2 then 1 else 0),
             pD + (if pTier == 3 then 1 else 0),
             (e.chapter, pTier) :: pList)
          else (cnt, ok, cur, pB, pC, pD, pList)
    match ps.foldl (fun acc p => p.rows.foldl step acc) (0, true, cursor, 0, 0, 0, []) with
    | (cnt, ok, rem, pB, pC, pD, pList) => (cnt, ok, rem.isEmpty, pB, pC, pD, pList.reverse)
  else (0, false, false, 0, 0, 0, [])

def reg3EFHalf1 := scanReg3EFineSlice (Registry.Snapshot.parts.take 50) tier3EFineChaptersRegHalf1
def reg3EFHalf2 := scanReg3EFineSlice (Registry.Snapshot.parts.drop 50) tier3EFineChaptersRegHalf2

/-! ## 2. Pure head-cursor `FineData` closure (`5,812 / 5,812` rows, `sumHkd = 81,824,000`) -/

structure Fine3ESummary where
  totalRows : Nat
  distinctChaps : Nat
  chaps3B : Nat
  chaps3C : Nat
  chaps3E : Nat
  rows3B : Nat
  rows3C : Nat
  rows3E : Nat
  cursorsDrained : Bool
  hkdSum : Nat
  hkdChunks : Nat × Nat × Nat × Nat × Nat
  liab : Vec6
  ctx : Vec6
  pres : Vec6
  ords : Nat × Nat × Nat × Nat
  flags : Vec6
  combos : List (String × Nat)
  topChapters : List (String × Nat)
  allSchedule8Sound : Bool
  allOrdinalPos : Bool
  allFlagsKnown : Bool
  deriving Repr, DecidableEq

private def zeroCombos3E : List (String × Nat) := topFlagCombos3E.map fun p => (p.1, 0)
private def zeroTop3E : List (String × Nat) := topDensity3EChapters.map fun p => (p.1, 0)

private def stepFine3E
    (st : String × Nat × List String × List String × List String × Fine3ESummary)
    (r : Occurrence) :
    String × Nat × List String × List String × List String × Fine3ESummary :=
  match st with
  | (prev, tier, bRem, cRem, eRem,
     ⟨tot, dCh, cB, cC, cE, n3B, n3C, n3E, dr, hkd, chks, li, ct, pr, od, fl, cb, tc, s8, op, fk⟩) =>
    let (isNew, tier', bRem', cRem', eRem') :=
      if r.chapter == prev then (false, tier, bRem, cRem, eRem)
      else
        match bRem with
        | b :: bs =>
          if r.chapter == b then (true, 1, bs, cRem, eRem)
          else match cRem with
          | c :: cs =>
            if r.chapter == c then (true, 2, bRem, cs, eRem)
            else match eRem with
            | e :: es => if r.chapter == e then (true, 3, bRem, cRem, es) else (true, 0, bRem, cRem, eRem)
            | [] => (true, 0, bRem, cRem, [])
          | [] =>
            match eRem with
            | e :: es => if r.chapter == e then (true, 3, bRem, [], es) else (true, 0, bRem, [], eRem)
            | [] => (true, 0, bRem, [], [])
        | [] =>
          match cRem with
          | c :: cs =>
            if r.chapter == c then (true, 2, [], cs, eRem)
            else match eRem with
            | e :: es => if r.chapter == e then (true, 3, [], cRem, es) else (true, 0, [], cRem, eRem)
            | [] => (true, 0, [], cRem, [])
          | [] =>
            match eRem with
            | e :: es => if r.chapter == e then (true, 3, [], [], es) else (true, 0, [], [], eRem)
            | [] => (true, 0, [], [], [])
    let dCh' := if isNew then dCh + 1 else dCh
    let cB' := if isNew && tier' == 1 then cB + 1 else cB
    let cC' := if isNew && tier' == 2 then cC + 1 else cC
    let cE' := if isNew && tier' == 3 then cE + 1 else cE
    let s8' := s8 && (Fines.amount r.level == some r.hkd) && (tier' != 0)
    let op' := op && decide (0 < r.ordinal)
    match findFlagVec flagIndicatorTable r.flags with
    | none =>
      (r.chapter, tier', bRem', cRem', eRem',
       ⟨tot + 1, dCh', cB', cC', cE', n3B, n3C, n3E, dr, hkd, chks, li, ct, pr, od, fl, cb, tc, s8', op', false⟩)
    | some fv =>
      if tier' == 3 then
        let li' := match r.cue with | .liability => bumpVec6 li r.level | _ => li
        let ct' := match r.cue with | .context => bumpVec6 ct r.level | _ => ct
        let pr' := match r.cue with | .prescription => bumpVec6 pr r.level | _ => pr
        (r.chapter, 3, bRem', cRem', eRem',
         ⟨tot + 1, dCh', cB', cC', cE', n3B, n3C, n3E + 1, dr,
          hkd + r.hkd, bumpChunk600 chks n3E r.hkd,
          li', ct', pr', bumpOrd od r.ordinal,
          addVec6 fl fv, bumpAssoc cb r.flags, bumpAssoc tc r.chapter,
          s8', op', fk⟩)
      else if tier' == 2 then
        (r.chapter, 2, bRem', cRem', eRem',
         ⟨tot + 1, dCh', cB', cC', cE', n3B, n3C + 1, n3E, dr, hkd, chks, li, ct, pr, od, fl, cb, tc, s8', op', fk⟩)
      else
        (r.chapter, 1, bRem', cRem', eRem',
         ⟨tot + 1, dCh', cB', cC', cE', n3B + 1, n3C, n3E, dr, hkd, chks, li, ct, pr, od, fl, cb, tc, s8', op', fk⟩)

def computeFine3ESummary : Fine3ESummary :=
  let init : Fine3ESummary :=
    ⟨0, 0, 0, 0, 0, 0, 0, 0, false, 0, (0,0,0,0,0),
     (0,0,0,0,0,0), (0,0,0,0,0,0), (0,0,0,0,0,0),
     (0,0,0,0), (0,0,0,0,0,0), zeroCombos3E, zeroTop3E, true, true, true⟩
  match Fines.Snapshot.blocks.foldl (fun acc b => b.rows.foldl stepFine3E acc)
      ("", 0, fine3BChaptersAscii, tier3CChaptersAscii, tier3EFineChaptersAscii, init) with
  | (_, _, bRem, cRem, eRem, res) =>
    { res with cursorsDrained := bRem.isEmpty && cRem.isEmpty && eRem.isEmpty }

def expectedFine3ESummary : Fine3ESummary := {
  totalRows := 5812
  distinctChaps := 778
  chaps3B := 24
  chaps3C := 352
  chaps3E := 402
  rows3B := 906
  rows3C := 2287
  rows3E := 2619
  cursorsDrained := true
  hkdSum := 81824000
  hkdChunks := (15849000, 12620000, 32084000, 15636000, 5635000)
  liab := (327, 398, 594, 381, 303, 268)
  ctx := (25, 21, 56, 20, 41, 185)
  pres := (0, 0, 0, 0, 0, 0)
  ords := (17, 2602, 17, 0)
  flags := (1434, 1381, 361, 243, 125, 0)
  combos := topFlagCombos3E
  topChapters := topDensity3EChapters
  allSchedule8Sound := true
  allOrdinalPos := true
  allFlagsKnown := true
}

theorem tier3E_fines_closure_verified :
    computeFine3ESummary = expectedFine3ESummary := by
  decide +kernel

/-! ## 3. Pure head-cursor `AuthorityData`, `Qualifications`, and `TemporalPeriodsData` cross-ledger -/

structure Cross3EStats where
  regHalf1Cnt : Nat
  regHalf2Cnt : Nat
  regBothOk : Bool
  parentChaps3B : Nat
  parentChaps3C : Nat
  parentChaps3D : Nat
  distinctParents : Nat
  authCount : Nat
  authCursorDrained : Bool
  authAllScreened : Bool
  authBasisByBoth : Nat
  authBasisNoSection : Nat
  authRoutes : List Nat
  qualRows : Nat
  temporalRows : Nat
  temporalDistinctChaps : Nat
  deriving Repr, DecidableEq

def computeCross3EStats : Cross3EStats :=
  let (c1, ok1, dr1, b1, cc1, d1, _) := reg3EFHalf1
  let (c2, ok2, dr2, b2, cc2, d2, _) := reg3EFHalf2
  -- Pure head-cursor over ASCII-sorted Authority.Snapshot.batches (2,272 rows)
  let stepAuth (st : List String × Nat × Bool × Nat × Nat × Nat × Nat × Nat × Nat × Nat × List String) (r : Authority.Checked) :=
    match st with
    | (cur, cnt, scrOk, bBoth, bNoSec, rAl, rNoCap, rRevCap, rRevTgt, rRevLnk, pars) =>
      match cur with
      | [] => st
      | c :: cs =>
        if r.instrument.chapter == c then
          (cs, cnt + 1, scrOk && r.instrument.screened,
           bBoth + (if r.instrument.basis == .byBoth then 1 else 0),
           bNoSec + (if r.instrument.basis == .noSection then 1 else 0),
           rAl + (if r.reported == .aligned then 1 else 0),
           rNoCap + (if r.reported == .noCaption then 1 else 0),
           rRevCap + (if r.reported == .reviewCaption then 1 else 0),
           rRevTgt + (if r.reported == .reviewTarget then 1 else 0),
           rRevLnk + (if r.reported == .reviewLink then 1 else 0),
           r.instrument.parent :: pars)
        else st
  let (aRem, aCnt, aScr, aBoth, aNoSec, rAl, rNoCap, rRevCap, rRevTgt, rRevLnk, pars) :=
    Authority.Snapshot.batches.foldl (fun acc b => b.rows.foldl stepAuth acc)
      (tier3EFineChaptersAscii, 0, true, 0, 0, 0, 0, 0, 0, 0, [])
  let distinctPars := (dedupAdj (sortStr pars)).length
  let eT := tier3EFineTree
  if eT.force then
    let qCnt := (Qualifications.inventory.filter fun q => eT.contains q.chapter).length
    let (_, _, tpRows, tpChs) :=
      TemporalPeriods.Snapshot.rows.foldl
        (fun (prev, hit, n, chs) r =>
          let hit' := if r.chapter == prev then hit else eT.contains r.chapter
          let chs' := if hit' && r.chapter != prev then r.chapter :: chs else chs
          (r.chapter, hit', if hit' then n + 1 else n, chs'))
        ("", false, 0, [])
    ⟨c1, c2, ok1 && ok2 && dr1 && dr2,
     b1 + b2, cc1 + cc2, d1 + d2,
     distinctPars,
     aCnt, aRem.isEmpty, aScr, aBoth, aNoSec,
     [rAl, rNoCap, rRevCap, rRevTgt, rRevLnk],
     qCnt, tpRows, (dedupAdj (sortStr tpChs)).length⟩
  else
    ⟨0, 0, false, 0, 0, 0, 0, 0, false, false, 0, 0, [], 0, 0, 0⟩

def expectedCross3EStats : Cross3EStats :=
  ⟨199, 203, true,
   78, 260, 64,
   127,
   402, true, true, 197, 205,
   [196, 109, 66, 30, 1],
   18, 621, 161⟩

theorem tier3E_cross_ledgers_verified :
    computeCross3EStats = expectedCross3EStats := by
  decide +kernel

theorem global_fines_5812_closure :
    computeFine3ESummary.totalRows = 5812 ∧
    computeFine3ESummary.distinctChaps = 778 ∧
    computeFine3ESummary.rows3B = 906 ∧
    computeFine3ESummary.rows3C = 2287 ∧
    computeFine3ESummary.rows3E = 2619 ∧
    906 + 2287 + 2619 = 5812 ∧
    24 + 352 + 402 = 778 ∧
    computeFine3ESummary.hkdSum = 81824000 ∧
    vec6ToList computeFine3ESummary.liab = [327, 398, 594, 381, 303, 268] ∧
    vec6ToList computeFine3ESummary.ctx = [25, 21, 56, 20, 41, 185] ∧
    vec6ToList computeFine3ESummary.pres = [0, 0, 0, 0, 0, 0] ∧
    2271 + 348 + 0 = 2619 ∧
    List.zipWith (· + ·)
      (vec6ToList computeFine3ESummary.liab)
      (vec6ToList computeFine3ESummary.ctx) = [352, 419, 650, 401, 344, 453] ∧
    computeFine3ESummary.ords = (17, 2602, 17, 0) ∧
    vec6ToList computeFine3ESummary.flags = [1434, 1381, 361, 243, 125, 0] := by
  rw [tier3E_fines_closure_verified]; decide

theorem tier3E_parent_authority_qual_temporal_summary :
    computeCross3EStats.regHalf1Cnt + computeCross3EStats.regHalf2Cnt = 402 ∧
    computeCross3EStats.regBothOk = true ∧
    computeCross3EStats.parentChaps3B = 78 ∧
    computeCross3EStats.parentChaps3C = 260 ∧
    computeCross3EStats.parentChaps3D = 64 ∧
    78 + 260 + 64 = 402 ∧
    computeCross3EStats.distinctParents = 127 ∧
    computeCross3EStats.authCount = 402 ∧
    computeCross3EStats.authAllScreened = true ∧
    computeCross3EStats.authRoutes = [196, 109, 66, 30, 1] ∧
    computeCross3EStats.qualRows = 18 ∧
    computeCross3EStats.temporalRows = 621 ∧
    computeCross3EStats.temporalDistinctChaps = 161 := by
  rw [tier3E_cross_ledgers_verified]; decide

end HKLaw.Tier3EFineSublegLedger
