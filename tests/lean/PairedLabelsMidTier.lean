import HKLaw

/-! Smoke checks and kernel proof verification for `HKLaw.PairedLabelsMidTier`. -/
open HKLaw
open HKLaw.PairedLabelsMidTier

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

-- Positive and negative boundary checks on anchored snapshot entries
example : entries.length = 83 := by decide +kernel
example : 6 ≤ countInSnapshot "602" ∧ countInSnapshot "602" ≤ 17 :=
  (entries_all_mid_tier "602").mp (by decide)
example : ¬ (6 ≤ countInSnapshot "571" ∧ countInSnapshot "571" ≤ 17) :=
  fun h => (by decide : ¬ ("571" ∈ chapters)) ((entries_all_mid_tier "571").mpr h)
example : ¬ (6 ≤ countInSnapshot "123N" ∧ countInSnapshot "123N" ≤ 17) :=
  fun h => (by decide : ¬ ("123N" ∈ chapters)) ((entries_all_mid_tier "123N").mpr h)
example : ¬ (6 ≤ countInSnapshot "9999" ∧ countInSnapshot "9999" ≤ 17) :=
  fun h => (by decide : ¬ ("9999" ∈ chapters)) ((entries_all_mid_tier "9999").mpr h)
example : (entries.filter fun w => w.chapter == "529B").length = 8 := by decide +kernel

-- Shared classifier checks (including `1(a)` vs `(1)(a)` `.prefixDepth` parity)
example : classifyPair "1(a)" "(1)(a)" = .prefixDepth := by decide
example : classifyPair "(1)(a)" "1(a)" = .prefixDepth := by decide
example : classifyPair "5(1)" "5(l)" = .glyph1VsL := by decide
example : classifyPair "5(l)" "5(1)" = .glyph1VsL := by decide
example : classifyPair "27(a)" "27(b)" = .sameBaseDiffChild := by decide
example : classifyPair "11" "11(7)" = .prefixDepth := by decide
example : classifyPair "11(7)" "11" = .prefixDepth := by decide
example : classifyPair "4" "3" = .offByOneInt := by decide
example : classifyPair "3" "4" = .offByOneInt := by decide
example : classifyPair "3A" "2A" = .offByOneBase := by decide
example : classifyPair "24(2)" "25(2)" = .offByOneBase := by decide
example : classifyPair "27A(3)" "27(3)" = .insertedLetterSuffix := by decide
example : classifyPair "3A" "3AA" = .insertedLetterSuffix := by decide

-- Malformed, overlong, and identical boundary rejection checks
example : parseLabel "1ABCDEF".toList = none := by decide
example : parseLabel "1(12345678901)".toList = none := by decide
example : classifyPair "1(12345678901)" "1(12345678901)(a)" = .other := by decide
example : classifyPair "1ABCDEF(a)" "1ABCDEF" = .other := by decide
example : classifyPair "" "" = .other := by decide
example : classifyPair "" "(1)" = .other := by decide
example : classifyPair "11" "11" = .other := by decide
example : classifyPair "04" "3" = .other := by decide
example : classifyPair "03" "3A" = .other := by decide
example : classifyPair "11(1" "11(10)" = .other := by decide

private def leadingZeroWitness : HKLaw.Exchange.Witness :=
  { chapter := "0"
    version := "2026-01-01"
    temporalId := "s04"
    level := "section"
    en := ["04"]
    tc := ["3"]
    observed := "04"
    comparison := "3"
    checked := by decide +kernel }

example : offByOneDirection leadingZeroWitness = none := by decide
example : entries.all (fun w => classifyPair w.observed w.comparison == classifyPair w.comparison w.observed) = true := by
  decide +kernel

-- Shared fail-closed verification guard
example : verificationGuard ⟨some true, some true, some true⟩ = .readyToReconcile := by decide
example : verificationGuard ⟨none, some true, some true⟩ = .unresolved := by decide
example : verificationGuard ⟨some true, none, some true⟩ = .unresolved := by decide
example : verificationGuard ⟨some true, some true, none⟩ = .unresolved := by decide
example : verificationGuard ⟨some false, some true, some true⟩ = .unresolved := by decide
example : verificationGuard ⟨some true, some false, some true⟩ = .unresolved := by decide
example : verificationGuard ⟨some true, some true, some false⟩ = .unresolved := by decide

#print axioms HKLaw.PairedLabelsMidTier.entries_count_and_nodup
#print axioms HKLaw.PairedLabelsMidTier.entries_all_mid_tier
#print axioms HKLaw.PairedLabelsMidTier.classifyPair_symmetric
#print axioms HKLaw.PairedLabelsMidTier.pattern_partition
#print axioms HKLaw.PairedLabelsMidTier.level_breakdown
#print axioms HKLaw.PairedLabelsMidTier.paired_review_overlap_empty
#print axioms HKLaw.PairedLabelsMidTier.off_by_one_direction_not_uniform
#print axioms HKLaw.PairedLabelsMidTier.fail_closed_resolution_guard
