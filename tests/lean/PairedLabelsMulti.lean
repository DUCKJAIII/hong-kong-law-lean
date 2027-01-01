import HKLaw

/-! Smoke checks, boundary cases, and kernel proof verification for `HKLaw.PairedLabelsMulti`. -/
open HKLaw
open HKLaw.PairedLabelsMulti

set_option maxRecDepth 8192
set_option maxHeartbeats 16000000

example :
    countInSnapshot "113" = 1 ∧
    (entries.any fun w => w.chapter == "113") = false ∧
    countInSnapshot "622" = 31 ∧
    (entries.any fun w => w.chapter == "622") = false ∧
    countInSnapshot "6" = 2 ∧
    (entries.any fun w => w.chapter == "6") = true ∧
    (entries.any fun w => w.chapter == "51D") = true ∧
    (entries.any fun w => w.chapter == "7") = true ∧
    (chapterCounts.any fun p => p.2 == 6) = false ∧
    entries.map witnessKey = HKLaw.PairedLabelClassifier.batchMulti.map witnessKey := by
  decide +kernel

-- Shared pattern classifier positive checks (including `1(a)` vs `(1)(a)`)
example : classifyPair "1(a)" "(1)(a)" = .prefixDepth := by decide
example : classifyPair "(1)(a)" "1(a)" = .prefixDepth := by decide
example : classifyPair "7(l)(a)" "7(1)(a)" = .glyph1VsL := by decide
example : classifyPair "(1)(i)" "(l)(i)" = .glyph1VsL := by decide
example : classifyPair "3(b)" "3(a)" = .sameBaseDiffChild := by decide
example : classifyPair "38" "38(1)(a)" = .prefixDepth := by decide
example : classifyPair "11" "11(7)" = .prefixDepth := by decide
example : classifyPair "(4)" "4" = .prefixDepth := by decide
example : classifyPair "5(2)(c)" "(5)(2)(c)" = .prefixDepth := by decide
example : classifyPair "3(b)" "(3)(b)" = .prefixDepth := by decide
example : classifyPair "5" "4" = .offByOneInt := by decide
example : classifyPair "3A" "2A" = .offByOneBase := by decide
example : classifyPair "2B" "2" = .insertedLetterSuffix := by decide
example : classifyPair "3A" "3AA" = .insertedLetterSuffix := by decide

-- Malformed, overlong, and negative boundary checks
example : parseLabel "1ABCDEF".toList = none := by decide
example : parseLabel "1(12345678901)".toList = none := by decide
example : classifyPair "1(12345678901)" "1(12345678901)(a)" = .other := by decide
example : classifyPair "1ABCDEF(a)" "1ABCDEF" = .other := by decide
example : classifyPair "481(1)" "483(1)" = .other := by decide
example : classifyPair "5(1)" "5(1)" = .other := by decide
example : classifyPair "" "(1)" = .other := by decide
example : classifyPair "(1)" "(2)" = .other := by decide
example : classifyPair "01" "2" = .other := by decide
example : classifyPair "3(1" "3(10" = .other := by decide

-- Shared fail-closed verification guard
example : verificationGuard ⟨some true, some true, some true⟩ = .readyToReconcile := by decide
example : verificationGuard ⟨none, some true, some true⟩ = .unresolved := by decide
example : verificationGuard ⟨some true, none, some true⟩ = .unresolved := by decide
example : verificationGuard ⟨some true, some true, none⟩ = .unresolved := by decide
example : verificationGuard ⟨some false, some true, some true⟩ = .unresolved := by decide
example : verificationGuard ⟨some true, some false, some true⟩ = .unresolved := by decide
example : verificationGuard ⟨some true, some true, some false⟩ = .unresolved := by decide

#print axioms HKLaw.PairedLabelsMulti.chapterCounts_lookup_eq
#print axioms HKLaw.PairedLabelsMulti.entries_eq_countInSnapshot
#print axioms HKLaw.PairedLabelsMulti.classifyPair_symmetric
#print axioms HKLaw.PairedLabelsMulti.entries_count_and_nodup
#print axioms HKLaw.PairedLabelsMulti.pattern_partition
#print axioms HKLaw.PairedLabelsMulti.level_breakdown
#print axioms HKLaw.PairedLabelsMulti.paired_review_overlap
#print axioms HKLaw.PairedLabelsMulti.glyph_direction_not_uniform_in_multi
#print axioms HKLaw.PairedLabelsMulti.fail_closed_resolution_guard
