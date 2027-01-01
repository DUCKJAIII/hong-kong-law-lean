import HKLaw.MainSectionDifferences

/-! Smoke checks, boundary checks, and axiom verification for `HKLaw.MainSectionDifferences`. -/
open HKLaw
open HKLaw.MainSectionDifferences

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

-- Parity spot checks
example : rows.length = 10 := by decide
example : allDiffKinds.map kindCount = [6, 2, 2] := by decide
example : legalDefectCount = none := rfl
example : cap235.enOnlyLabels.length = 20 := by decide
example : cap315.enOnlyLabels.length = 4 := by decide
example : "1" ∉ rows.map Row.chapter := by decide

-- Classifier positive, symmetric, empty, and fail-closed boundary checks
example : classifyMainSectionDiff (some []) (some []) = .symmetric := by decide
example : classifyMainSectionDiff none (some ["s0"]) = .unresolved := by decide
example : classifyMainSectionDiff (some ["s0"]) none = .unresolved := by decide
example : classifyMainSectionDiff (some ["s0"]) (some ["s0"]) = .unresolved := by decide
example : classifyMainSectionDiff (some [""]) (some []) = .unresolved := by decide
example : classifyMainSectionDiff (some ["s"]) (some []) = .unresolved := by decide
example : classifyMainSectionDiff (some ["s1a"]) (some []) = .unresolved := by decide
example : classifyMainSectionDiff (some ["s1ABCDEF"]) (some []) = .unresolved := by decide
example : classifyMainSectionDiff (some ["s1ABCDE"]) (some []) = .enOnlySectionSet 1 := by decide
example : classifyMainSectionDiff (some ["s1", "s1"]) (some []) = .unresolved := by decide
example : classifyMainSectionDiff (some ["s0", "s1"]) (some []) = .mixedOrOther := by decide
-- Symmetric ZH-side boundary checks
example : classifyMainSectionDiff (some []) (some [""]) = .unresolved := by decide
example : classifyMainSectionDiff (some []) (some ["s1a"]) = .unresolved := by decide
example : classifyMainSectionDiff (some []) (some ["s1", "s1"]) = .unresolved := by decide
example : classifyMainSectionDiff (some []) (some ["s0", "s1"]) = .mixedOrOther := by decide
-- Leading-zero and delimiter/scope near-misses
example : isValidSectionLabel "s0" = true := by decide
example : isValidSectionLabel "s00" = false := by decide
example : isValidSectionLabel "s01" = false := by decide
example : isValidSectionLabel "s0A" = false := by decide
example : isValidSectionLabel "s12A" = true := by decide
example : isValidSectionLabel "s1_1" = false := by decide
example : isValidSectionLabel "s32A_1" = false := by decide
example : isValidSectionLabel "sch1" = false := by decide
example : isValidSectionLabel "sch1_s1" = false := by decide
example : isValidSectionLabel "S1" = false := by decide
example : isValidSectionLabel "32" = false := by decide
example : isValidSectionLabel "s1A2" = false := by decide
example : classifyMainSectionDiff (some ["s00"]) (some []) = .unresolved := by decide
example : classifyMainSectionDiff (some ["s01"]) (some []) = .unresolved := by decide
example : classifyMainSectionDiff (some ["s1_1"]) (some []) = .unresolved := by decide
example : classifyMainSectionDiff (some ["s32A_1"]) (some []) = .unresolved := by decide
example : classifyMainSectionDiff (some ["sch1_s1"]) (some []) = .unresolved := by decide
example : classifyMainSectionDiff (some ["S1"]) (some []) = .unresolved := by decide
example : classifyMainSectionDiff (some ["32"]) (some []) = .unresolved := by decide
example : classifyMainSectionDiff (some ["s32"]) (some ["s32A"]) = .mixedOrOther := by decide
example : classifyMainSectionDiff (some ["s32A"]) (some ["s32A"]) = .unresolved := by decide
-- Edition-pair screen checks (English-only placeholder & version/chapter mismatch)
example : classifyEditionPairDiff cap41.enDoc.edition cap41.tcDoc.edition (some true)
    (some ["s0"]) (some []) = .excludedEnglishOnlyTitle := by decide
example : classifyEditionPairDiff cap41.enDoc.edition cap41.tcDoc.edition none
    (some ["s0"]) (some []) = .unresolved := by decide
example : classifyEditionPairDiff cap41.enDoc.edition
    { cap41.tcDoc.edition with versionDate := "2020-01-01T00:00:00" } (some false)
    (some ["s0"]) (some []) = .unresolved := by decide
example : classifyEditionPairDiff cap41.enDoc.edition
    { cap41.tcDoc.edition with chapter := "42" } (some false)
    (some ["s0"]) (some []) = .unresolved := by decide

-- Every public theorem verified axiom-clean
#print axioms HKLaw.MainSectionDifferences.rows_total_and_nodup
#print axioms HKLaw.MainSectionDifferences.all_rows_listed_in_registry
#print axioms HKLaw.MainSectionDifferences.document_metadata_aligned
#print axioms HKLaw.MainSectionDifferences.coverage_tsv_exact_parity
#print axioms HKLaw.MainSectionDifferences.coverage_bounds_and_gating
#print axioms HKLaw.MainSectionDifferences.section_labels_pinned_and_sorted
#print axioms HKLaw.MainSectionDifferences.status_and_pencil_profile
#print axioms HKLaw.MainSectionDifferences.no_uniform_language_holds_extra_zero_marker
#print axioms HKLaw.MainSectionDifferences.zero_marker_distinct_from_section_sets
#print axioms HKLaw.MainSectionDifferences.equal_section_counts_do_not_imply_equal_label_sets
#print axioms HKLaw.MainSectionDifferences.section_set_rows_not_code1_eligible
#print axioms HKLaw.MainSectionDifferences.all_rows_classify_consistently
#print axioms HKLaw.MainSectionDifferences.classify_fail_closed
#print axioms HKLaw.MainSectionDifferences.classify_edition_pair_fail_closed
#print axioms HKLaw.MainSectionDifferences.non_member_cap1_absent
