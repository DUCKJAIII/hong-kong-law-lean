import HKLaw

/-! Smoke checks and kernel proof verification for `HKLaw.PairedLabelsSingle`. -/
open HKLaw
open HKLaw.PairedLabelsSingle

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

example : entries.length = 79 := entries_count_and_nodup.1
example : (entries.map (·.chapter)).Nodup := entries_count_and_nodup.2
example : fastEntries.map witnessKey = HKLaw.PairedLabelClassifier.batchSingle.map witnessKey := by decide +kernel
example : "113" ∈ fastEntries.map (·.chapter) := by decide +kernel
example : "290" ∈ fastEntries.map (·.chapter) := by decide +kernel
example : "375" ∈ fastEntries.map (·.chapter) := by decide +kernel
example : 168 + 83 + 141 + 79 = 471 := global_tier2_batch2_partition.2.2.2.2.1

example : "622" ∉ fastEntries.map (·.chapter) := by decide +kernel
example : "6" ∉ fastEntries.map (·.chapter) := by decide +kernel
example : "112" ∉ fastEntries.map (·.chapter) := by decide +kernel
example : "155L" ∉ fastEntries.map (·.chapter) := by decide +kernel

-- Shared pattern classifier positive and negative boundary checks (including `1(a)` vs `(1)(a)`)
example : classifyPattern "1(a)" "(1)(a)" = .prefixDepth := by decide +kernel
example : classifyPattern "(1)(a)" "1(a)" = .prefixDepth := by decide +kernel
example : classifyPattern "5(1)" "5(l)" = .glyph1VsL := by decide +kernel
example : classifyPattern "5(1)" "5(1)" ≠ .glyph1VsL := by decide +kernel
example : classifyPattern "11" "11(7)" = .prefixDepth := by decide +kernel
example : classifyPattern "(4)" "4" = .prefixDepth := by decide +kernel
example : classifyPattern "5" "4" = .offByOneInt := by decide +kernel
example : classifyPattern "23(2)" "24(2)" = .offByOneBase := by decide +kernel
example : classifyPattern "27A(3)" "27(3)" = .insertedLetterSuffix := by decide +kernel
example : classifyPattern "29BAB" "29BA" = .insertedLetterSuffix := by decide +kernel
example : parseLabel "1ABCDEF".toList = none := by decide
example : parseLabel "1(12345678901)".toList = none := by decide
example : classifyPattern "1(12345678901)" "1(12345678901)(a)" = .other := by decide +kernel
example : classifyPattern "1ABCDEF(a)" "1ABCDEF" = .other := by decide +kernel
example : classifyPattern "" "(1)" = .other := by decide +kernel
example : classifyPattern "01" "2" = .other := by decide +kernel
example : classifyPattern "(01)" "(0l)" = .other := by decide +kernel
example : classifyPattern "11" "11(7)" = classifyPattern "11(7)" "11" :=
  classifyPattern_symmetric "11" "11(7)"

-- Shared fail-closed verification guard
example : verificationGuard ⟨some true, some true, some true⟩ = .readyToReconcile := by decide
example : verificationGuard ⟨none, some true, some true⟩ = .unresolved := by decide
example : verificationGuard ⟨some true, none, some true⟩ = .unresolved := by decide
example : verificationGuard ⟨some true, some true, none⟩ = .unresolved := by decide
example : verificationGuard ⟨some false, some true, some true⟩ = .unresolved := by decide
example : verificationGuard ⟨some true, some false, some true⟩ = .unresolved := by decide
example : verificationGuard ⟨some true, some true, some false⟩ = .unresolved := by decide

#print axioms HKLaw.PairedLabelsSingle.classifyChars_symmetric
#print axioms HKLaw.PairedLabelsSingle.classifyPattern_symmetric
#print axioms HKLaw.PairedLabelsSingle.entries_eq_fastEntries
#print axioms HKLaw.PairedLabelsSingle.entries_count_and_nodup
#print axioms HKLaw.PairedLabelsSingle.global_tier2_batch2_partition
#print axioms HKLaw.PairedLabelsSingle.pattern_partition
#print axioms HKLaw.PairedLabelsSingle.level_breakdown
#print axioms HKLaw.PairedLabelsSingle.paired_review_overlap
#print axioms HKLaw.PairedLabelsSingle.single_chapter_does_not_imply_same_category
#print axioms HKLaw.PairedLabelsSingle.fail_closed_resolution_guard
#print axioms HKLaw.PairedLabelsSingle.resolution_guard_unresolved_on_missing_or_false
