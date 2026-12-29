import HKLaw.FineData

/-!
# Withheld fine pairs, Cap. 155 tiers and spelling controls · 未配對罰款、第 155 章級數及字形校核

Encodes the 15 `withheld_both_nonempty` pairs and 4 `spelling_controls` from
`results/fines.json` (7 December 2026 release `a06088fd2679d2bf48262ac6`),
plus scale-separation theorems comparing `Cap. 221 Sch. 8` and `Cap. 155 Sch. 13`.
See docs/FINES.md. No correction is applied to source texts.
-/

namespace HKLaw.FineAnomalies
open HKLaw.Fines

structure WithheldPair where
  chapter : String
  source : String
  en : List Nat
  tc : List Nat
  deriving Repr, DecidableEq

def withheldBothNonempty : List WithheldPair := [
  ⟨"268B", "s19", [1], [1, 1]⟩,
  ⟨"448", "s2A_7_a", [6], [6, 6]⟩,
  ⟨"511", "s55_3_a_ii", [6], [6, 6]⟩,
  ⟨"511", "s55_3_b_ii", [6], [6, 6]⟩,
  ⟨"511", "s55_3_c_ii", [5], [5, 5]⟩,
  ⟨"511", "s55_3_d_i", [6], [6, 6]⟩,
  ⟨"511", "s55_3_d_ii", [5], [5, 5]⟩,
  ⟨"511", "s55_4_a_ii", [6], [6, 6]⟩,
  ⟨"511", "s55_4_b_i", [6], [6, 6]⟩,
  ⟨"511", "s55_4_b_ii", [5], [5, 5]⟩,
  ⟨"511", "s55_5_a_ii", [5], [5, 5]⟩,
  ⟨"511", "s55_5_b_i", [6], [6, 6]⟩,
  ⟨"511", "s55_5_b_ii", [5], [5, 5]⟩,
  ⟨"553", "s47", [6, 6], [6]⟩,
  ⟨"553", "s48", [6, 6], [6]⟩]

def chapterCount (ch : String) : Nat :=
  (withheldBothNonempty.filter fun w => w.chapter == ch).length

theorem withheld_totals :
    withheldBothNonempty.length = 15 ∧
    (withheldBothNonempty.map WithheldPair.chapter).eraseDups.length = 4 ∧
    (withheldBothNonempty.map fun w => (w.chapter, w.source)).Nodup ∧
    ["268B", "448", "511", "553"].map chapterCount = [1, 1, 11, 2] := by
  decide

/-- Every withheld location where both languages matched at least one level
differs solely by repeating the same level numeral. -/
theorem every_withheld_pair_is_same_numeral_repetition :
    withheldBothNonempty.all (fun w =>
      w.en.eraseDups == w.tc.eraseDups &&
      w.en.eraseDups.length == 1 &&
      w.en.length != w.tc.length) = true := by
  decide

/-- For levels 1 to 6, every Cap. 155 Thirteenth Schedule tier is exactly double
the corresponding Cap. 221 Schedule 8 ordinary fine level. -/
theorem cap155_double_cap221_1_to_6 (n : Nat) (lo : 1 ≤ n) (hi : n ≤ 6) :
    ∃ b a, bankTier n = some b ∧ amount n = some a ∧ b = 2 * a := by
  match n with
  | 1 => exact ⟨4000, 2000, rfl, rfl, rfl⟩
  | 2 => exact ⟨10000, 5000, rfl, rfl, rfl⟩
  | 3 => exact ⟨20000, 10000, rfl, rfl, rfl⟩
  | 4 => exact ⟨50000, 25000, rfl, rfl, rfl⟩
  | 5 => exact ⟨100000, 50000, rfl, rfl, rfl⟩
  | 6 => exact ⟨200000, 100000, rfl, rfl, rfl⟩

/-- Cap. 155 tiers 7 to 9 have no counterpart in Cap. 221 Schedule 8. -/
theorem cap155_tiers_7_to_9_outside_cap221 :
    (bankTier 7).isSome = true ∧ amount 7 = none ∧
    (bankTier 8).isSome = true ∧ amount 8 = none ∧
    (bankTier 9).isSome = true ∧ amount 9 = none := by
  decide

structure SpellingControl where
  chapter : String
  source : String
  observedEn : String
  tcLevel : Nat
  deriving Repr, DecidableEq

def spellingControls : List SpellingControl := [
  ⟨"228", "s14", "level l", 1⟩,
  ⟨"228", "s15", "level l", 1⟩,
  ⟨"228", "s22_1", "level l", 1⟩,
  ⟨"602", "s42_5", "leve1 4", 4⟩]

def verifiedSpellingAmount (s : SpellingControl) (verifiedCopyConfirmed : Option Bool) : Option Nat :=
  match verifiedCopyConfirmed with
  | some true => amount s.tcLevel
  | _ => none

theorem spelling_controls_totals :
    spellingControls.length = 4 ∧
    (spellingControls.filter fun s => s.chapter == "228").length = 3 ∧
    (spellingControls.filter fun s => s.chapter == "602").length = 1 := by
  decide

theorem unverified_spelling_withheld (s : SpellingControl) :
    verifiedSpellingAmount s none = none ∧
    verifiedSpellingAmount s (some false) = none := by
  exact ⟨rfl, rfl⟩

end HKLaw.FineAnomalies
