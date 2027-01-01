import HKLaw.FineData
import HKLaw.OrdinanceTierClassification
import HKLaw.OrdinanceTierLists
import HKLaw.RegistryData

/-!
# Tier 3C Fine-Snapshot Ordinances Schedule 8 Fines Ledger · 第 3C 層附表 8 快照條例罰款分類帳

Cross-ledger audit over all `352` `.inEffect` non-flagship principal ordinances
that carry at least one extracted row in `HKLaw.Fines.Snapshot` (`2,287` rows,
`sumHkd = 84,402,000`), sharing canonical chapter classification with `#74`–`#77`
via `HKLaw.OrdinanceTierClassification` (`7 December 2026` HKeL release
`a06088fd2679d2bf48262ac6`, Department of Justice via DATA.GOV.HK,
`https://www.elegislation.gov.hk/`; source rights remain with the HKSAR Government
and providers).

## Snapshot-presence labels and extraction-scope caveats

* **`3C` (`352` chapters) vs `3D` (`341` chapters)**: Partition the `693`
  non-flagship `.inEffect` `.ordinance` editions strictly by whether
  `HKLaw.Fines.Snapshot` has matching rows (`Cap. 221` ss. 113B(1)–(2) and
  Schedule 8 `level 1–6` mentions in unique operational main-body sections).
* **Rulemaking `.prescription` inclusion**: `Cap. 128` contributes `1`
  `.prescription` row to `HKLaw.Fines.Snapshot` and therefore resolves to `3C`
  (`classifyChapter "128" = .t3CFineSnapshotOrdinance`), even though it has no
  appointment row in `HKLaw.AppointmentsData`.
* **What `3D` (`0` snapshot rows) does NOT mean**: Absence from
  `HKLaw.Fines.Snapshot` never implies an ordinance is civil-only or penalty-free.
  `3D` includes `Cap. 511` (`11` withheld repetition pairs in `results/fines.json`),
  `Cap. 132` (`pencilMarked = some true` and direct monetary penalties outside
  Schedule 8 level wording), and `64` fine-bearing `3E` subsidiary chapters (`366`
  Schedule 8 rows) made under `3D` parent ordinances.
* **`sumHkd` caveat**: `sumHkd = 84,402,000` is a deterministic checksum over the
  `2,287` extracted `3C` `FineData` occurrences, never an offence count, cumulative
  liability, or sum payable. Theorems verify snapshot records and arithmetic
  consistency only; zero verbatim statutory text is reproduced.
-/

namespace HKLaw.Tier3COffenceOrdFinesLedger

open HKLaw
open HKLaw.Current
open HKLaw.Fines
open HKLaw.Fines.Snapshot
open HKLaw.OrdinanceTierClassification
open HKLaw.OrdinanceTierLists

set_option maxRecDepth 8192
set_option maxHeartbeats 16000000

export HKLaw.OrdinanceTierClassification
  (StrTree CatalogueTier flagship3BChapters flagship3BTree
   fineChapterList fineChapterTree tier3CChaptersSorted tier3CTree
   tier3DChaptersSorted tier3DTree classifyChapter)

/-- Full-catalogue membership predicate for the `352`-ordinance `3C` cohort. -/
def isTier3CChapter (ch : String) : Bool :=
  classifyChapter ch == .t3CFineSnapshotOrdinance

/-- Split a character list on ASCII commas. -/
def splitCommaChars : List Char → List (List Char)
  | [] => [[]]
  | ',' :: cs => [] :: splitCommaChars cs
  | c :: cs =>
    match splitCommaChars cs with
    | [] => [[c]]
    | hd :: tl => (c :: hd) :: tl

/-- Empty-segment hardened flag tokeniser over `Occurrence.flags`. -/
def flagTokens (flags : String) : List String :=
  if flags == "-" || flags.isEmpty then []
  else ((splitCommaChars flags.toList).filter (!·.isEmpty)).map String.ofList

def topDensity3CChapters : List (String × Nat) := [
  ("584", 68), ("618", 59), ("478", 56), ("548", 56), ("369", 53),
  ("426", 48), ("313", 45), ("588", 41), ("332", 38), ("649", 34),
  ("603", 32), ("106", 31), ("134", 29), ("415", 29), ("494", 28)
]

def topFlagCombos : List (String × Nat) := [
  ("custody,qualification", 388), ("custody", 324), ("qualification", 318),
  ("-", 264), ("custody,mode", 201), ("custody,mode,qualification", 189),
  ("mode,qualification", 67), ("custody,rulemaking", 53), ("mode", 48),
  ("continuing,custody,mode,qualification", 42)
]

def fine3BChaptersCursor : List String := fine3BChaptersAscii
def fine3CChaptersCursor : List String := tier3CChaptersAscii

theorem fine3CChaptersCursor_eq_shared :
    fine3CChaptersCursor = tier3CChaptersSorted :=
  HKLaw.OrdinanceTierLists.ascii_ordinance_lists_eq_shared.1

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

/-- Complete `44`-entry flag-token indicator table `(custody, qualification, mode, continuing, repeat, rulemaking)`,
verified sound against `flagTokens` and exhaustive across all `5,812` `FineData` rows. -/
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

def checkFlagTableSound : Bool :=
  flagIndicatorTable.all fun (s, (cu, qu, mo, co, re, ru)) =>
    let toks := flagTokens s
    (cu == (if toks.contains "custody" then 1 else 0)) &&
    (qu == (if toks.contains "qualification" then 1 else 0)) &&
    (mo == (if toks.contains "mode" then 1 else 0)) &&
    (co == (if toks.contains "continuing" then 1 else 0)) &&
    (re == (if toks.contains "repeat" then 1 else 0)) &&
    (ru == (if toks.contains "rulemaking" then 1 else 0))

theorem flagIndicatorTable_sound : checkFlagTableSound = true := by
  decide +kernel

def findFlagVec : List (String × Vec6) → String → Option Vec6
  | [], _ => none
  | (k, v) :: rest, q => if k == q then some v else findFlagVec rest q

private def bumpAssoc : List (String × Nat) → String → List (String × Nat)
  | [], _ => []
  | (k, n) :: rest, q =>
    if k == q then (k, n + 1) :: rest else (k, n) :: bumpAssoc rest q

private def bumpChunk (c : Nat × Nat × Nat × Nat × Nat) (idx hkd : Nat) :
    Nat × Nat × Nat × Nat × Nat :=
  match c with
  | (c0, c1, c2, c3, c4) =>
    if idx < 500 then (c0 + hkd, c1, c2, c3, c4)
    else if idx < 1000 then (c0, c1 + hkd, c2, c3, c4)
    else if idx < 1500 then (c0, c1, c2 + hkd, c3, c4)
    else if idx < 2000 then (c0, c1, c2, c3 + hkd, c4)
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

structure LedgerSummary where
  totalFineRows : Nat
  distinctFineChaps : Nat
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
  cap128PresRows : Nat
  deriving Repr, DecidableEq

private def zeroCombos : List (String × Nat) := topFlagCombos.map fun p => (p.1, 0)
private def zeroTopChapters : List (String × Nat) := topDensity3CChapters.map fun p => (p.1, 0)

private def stepFineRow
    (st : String × Nat × List String × List String × LedgerSummary)
    (r : Occurrence) :
    String × Nat × List String × List String × LedgerSummary :=
  match st with
  | (prev, tier, bRem, cRem,
     ⟨tot, dCh, cB, cC, cE, n3B, n3C, n3E, dr, hkd, chks, li, ct, pr, od, fl, cb, tc, s8, op, fk, c128⟩) =>
    let (isNew, tier', bRem', cRem') :=
      if r.chapter == prev then (false, tier, bRem, cRem)
      else match bRem with
      | b :: bs =>
        if r.chapter == b then (true, 1, bs, cRem)
        else match cRem with
        | c :: cs => if r.chapter == c then (true, 2, bRem, cs) else (true, 3, bRem, cRem)
        | [] => (true, 3, bRem, [])
      | [] =>
        match cRem with
        | c :: cs => if r.chapter == c then (true, 2, [], cs) else (true, 3, [], cRem)
        | [] => (true, 3, [], [])
    let dCh' := if isNew then dCh + 1 else dCh
    let cB' := if isNew && tier' == 1 then cB + 1 else cB
    let cC' := if isNew && tier' == 2 then cC + 1 else cC
    let cE' := if isNew && tier' == 3 then cE + 1 else cE
    let s8' := s8 && (Fines.amount r.level == some r.hkd)
    let op' := op && decide (0 < r.ordinal)
    match findFlagVec flagIndicatorTable r.flags with
    | none =>
      (r.chapter, tier', bRem', cRem',
       ⟨tot + 1, dCh', cB', cC', cE', n3B, n3C, n3E, dr, hkd, chks, li, ct, pr, od, fl, cb, tc, s8', op', false, c128⟩)
    | some fv =>
      if tier' == 2 then
        let li' := match r.cue with | .liability => bumpVec6 li r.level | _ => li
        let ct' := match r.cue with | .context => bumpVec6 ct r.level | _ => ct
        let pr' := match r.cue with | .prescription => bumpVec6 pr r.level | _ => pr
        let c128' := if r.chapter == "128" && r.cue == .prescription then c128 + 1 else c128
        (r.chapter, 2, bRem', cRem',
         ⟨tot + 1, dCh', cB', cC', cE', n3B, n3C + 1, n3E, dr,
          hkd + r.hkd, bumpChunk chks n3C r.hkd,
          li', ct', pr', bumpOrd od r.ordinal,
          addVec6 fl fv, bumpAssoc cb r.flags, bumpAssoc tc r.chapter,
          s8', op', fk, c128'⟩)
      else if tier' == 1 then
        (r.chapter, 1, bRem', cRem',
         ⟨tot + 1, dCh', cB', cC', cE', n3B + 1, n3C, n3E, dr,
          hkd, chks, li, ct, pr, od, fl, cb, tc, s8', op', fk, c128⟩)
      else
        (r.chapter, 3, bRem', cRem',
         ⟨tot + 1, dCh', cB', cC', cE', n3B, n3C, n3E + 1, dr,
          hkd, chks, li, ct, pr, od, fl, cb, tc, s8', op', fk, c128⟩)

def computeSummary : LedgerSummary :=
  let init : LedgerSummary :=
    ⟨0, 0, 0, 0, 0, 0, 0, 0, false, 0, (0,0,0,0,0),
     (0,0,0,0,0,0), (0,0,0,0,0,0), (0,0,0,0,0,0),
     (0,0,0,0), (0,0,0,0,0,0), zeroCombos, zeroTopChapters, true, true, true, 0⟩
  match Fines.Snapshot.blocks.foldl (fun acc b => b.rows.foldl stepFineRow acc)
      ("", 0, fine3BChaptersCursor, fine3CChaptersCursor, init) with
  | (_, _, bRem, cRem, res) =>
    { res with cursorsDrained := bRem.isEmpty && cRem.isEmpty }

def expectedSummary : LedgerSummary := {
  totalFineRows := 5812
  distinctFineChaps := 778
  chaps3B := 24
  chaps3C := 352
  chaps3E := 402
  rows3B := 906
  rows3C := 2287
  rows3E := 2619
  cursorsDrained := true
  hkdSum := 84402000
  hkdChunks := (14145000, 16263000, 14789000, 27377000, 11828000)
  liab := (193, 308, 390, 219, 301, 225)
  ctx := (30, 50, 83, 63, 110, 251)
  pres := (8, 13, 13, 9, 6, 15)
  ords := (21, 2266, 20, 1)
  flags := (1430, 1191, 615, 252, 159, 137)
  combos := topFlagCombos
  topChapters := topDensity3CChapters
  allSchedule8Sound := true
  allOrdinalPos := true
  allFlagsKnown := true
  cap128PresRows := 1
}

theorem tier3C_ledger_summary_exact : computeSummary = expectedSummary := by
  decide +kernel

theorem tier3C_shared_classification_controls :
    fine3CChaptersCursor = tier3CChaptersSorted ∧
    tier3CChaptersSorted.length = 352 ∧
    tier3DChaptersSorted.length = 341 ∧
    classifyChapter "128" = .t3CFineSnapshotOrdinance ∧
    classifyChapter "511" = .t3DNoFineSnapshotOrdinance ∧
    classifyChapter "132" = .t3DNoFineSnapshotOrdinance ∧
    classifyChapter "UNLISTED_CHAPTER" = .unlisted ∧
    computeSummary.cap128PresRows = 1 := by
  have hb := HKLaw.OrdinanceTierClassification.boundary_chapter_controls
  have ht := HKLaw.OrdinanceTierClassification.trees_strictly_bounded
  refine ⟨fine3CChaptersCursor_eq_shared,
          ht.2.2.2.2.1,
          ht.2.2.2.2.2.1,
          hb.1, hb.2.1, hb.2.2.1, hb.2.2.2.2.2.2.2.2,
          by rw [tier3C_ledger_summary_exact]; rfl⟩

theorem tier3CFineRows_count_and_sumHkd :
    computeSummary.totalFineRows = 5812 ∧
    computeSummary.distinctFineChaps = 778 ∧
    computeSummary.chaps3B = 24 ∧
    computeSummary.chaps3C = 352 ∧
    computeSummary.chaps3E = 402 ∧
    24 + 352 + 402 = 778 ∧
    computeSummary.rows3B = 906 ∧
    computeSummary.rows3C = 2287 ∧
    computeSummary.rows3E = 2619 ∧
    906 + 2287 + 2619 = 5812 ∧
    computeSummary.cursorsDrained = true ∧
    computeSummary.hkdSum = 84402000 ∧
    computeSummary.hkdChunks = (14145000, 16263000, 14789000, 27377000, 11828000) ∧
    14145000 + 16263000 + 14789000 + 27377000 + 11828000 = 84402000 ∧
    computeSummary.allSchedule8Sound = true ∧
    computeSummary.allOrdinalPos = true ∧
    computeSummary.allFlagsKnown = true := by
  rw [tier3C_ledger_summary_exact]; decide

theorem tier3C_cue_and_level_matrix :
    vec6ToList computeSummary.liab = [193, 308, 390, 219, 301, 225] ∧
    vec6ToList computeSummary.ctx = [30, 50, 83, 63, 110, 251] ∧
    vec6ToList computeSummary.pres = [8, 13, 13, 9, 6, 15] ∧
    (vec6ToList computeSummary.liab).sum = 1636 ∧
    (vec6ToList computeSummary.ctx).sum = 587 ∧
    (vec6ToList computeSummary.pres).sum = 64 ∧
    1636 + 587 + 64 = 2287 ∧
    List.zipWith (· + ·)
      (List.zipWith (· + ·) (vec6ToList computeSummary.liab) (vec6ToList computeSummary.ctx))
      (vec6ToList computeSummary.pres) = [231, 371, 486, 291, 417, 491] := by
  rw [tier3C_ledger_summary_exact]; decide

theorem tier3C_ordinals_flags_and_density :
    computeSummary.ords = (21, 2266, 20, 1) ∧
    vec6ToList computeSummary.flags = [1430, 1191, 615, 252, 159, 137] ∧
    computeSummary.combos = topFlagCombos ∧
    computeSummary.topChapters = topDensity3CChapters := by
  rw [tier3C_ledger_summary_exact]; decide

end HKLaw.Tier3COffenceOrdFinesLedger
