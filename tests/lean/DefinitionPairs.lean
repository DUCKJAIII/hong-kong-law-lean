import HKLaw

/-! Negative/boundary smoke checks and axiom verification for `HKLaw.DefinitionPairs`. -/
open HKLaw.DefinitionPairs

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

-- Positive and negative `ScopeKind.ofChinese?` checks (cues in `scripts/definition_scan.py`).
example : ScopeKind.ofChinese? "規則" = some .rules := by rfl
example : ScopeKind.ofChinese? "命令" = none := by rfl
example : ScopeKind.ofChinese? "公告" = none := by rfl
example : ScopeKind.ofChinese? "次分部" = none := by rfl
example : ScopeKind.ofChinese? "款" = none := by rfl

-- Chapter lookup boundaries (Cap. 1005 has a 3-term cycle with no reciprocal pair).
example : forChapter "1005" = [] := by decide +kernel
example : HKLaw.DefinitionChecks.check
    HKLaw.DefinitionChecks.cap1005_s2_group1.length
    [(0, 2), (1, 0), (1, 1), (2, 1), (2, 2)]
    [(0, 2), (2, 1)]
    [(0, 1), (1, 2)] = true ∧ forChapter "1005" = [] :=
  ⟨three_term_cycle_without_reciprocal_pair.2.1,
   three_term_cycle_without_reciprocal_pair.2.2⟩
example : (forChapter "1112A").length = 4 := by decide +kernel

-- Negative checks on term distinctness, canonical order, non-emptiness, and sorting.
example : isDistinctTerms
    ⟨"1", "2025-01-01T00:00:00", "s2", .ordinance, "alpha", "甲", "beta", "甲", true⟩ = false := by rfl
example : isCanonicalPair
    ⟨"1", "2025-01-01T00:00:00", "s2", .ordinance, "beta", "乙", "alpha", "甲", true⟩ = false := by decide +kernel
example : isCanonicalPair
    ⟨"1", "2025-01-01T00:00:00", "s2", .ordinance, "alpha", "甲", "beta", "甲", true⟩ = false := by decide +kernel
example : hasNonemptyTerms
    ⟨"1", "2025-01-01T00:00:00", "s2", .ordinance, "", "甲", "beta", "乙", true⟩ = false := by rfl
example : hasNonemptyTerms
    ⟨"1", "2025-01-01T00:00:00", "s2", .ordinance, "alpha", "", "beta", "乙", true⟩ = false := by rfl
example : hasNonemptyTerms
    ⟨"1", "2025-01-01T00:00:00", "s2", .ordinance, "alpha", "甲", "", "乙", true⟩ = false := by rfl
example : hasNonemptyTerms
    ⟨"1", "2025-01-01T00:00:00", "s2", .ordinance, "alpha", "甲", "beta", "", true⟩ = false := by rfl
example : isSortedLE ["20", "102"] = false := by decide +kernel

-- Negative checks on metadata well-formedness.
example : hasWellFormedMetadata
    ⟨"1", "2025-01-01T00:00:00", "r2", .rules, "a", "甲", "b", "乙", true⟩ = false := by decide +kernel
example : hasWellFormedMetadata
    ⟨"1", "2025-01-01T00:00:01", "s2", .rules, "a", "甲", "b", "乙", true⟩ = false := by decide +kernel
example : hasWellFormedMetadata
    ⟨"1", "2025-01-01", "s2", .rules, "a", "甲", "b", "乙", true⟩ = false := by decide +kernel

#print axioms HKLaw.DefinitionPairs.scope_roundtrip
#print axioms HKLaw.DefinitionPairs.pairs_length
#print axioms HKLaw.DefinitionPairs.both_after_marker_counts
#print axioms HKLaw.DefinitionPairs.scope_counts
#print axioms HKLaw.DefinitionPairs.pairs_chapters_sorted
#print axioms HKLaw.DefinitionPairs.chapter_count
#print axioms HKLaw.DefinitionPairs.all_terms_nonempty
#print axioms HKLaw.DefinitionPairs.all_terms_canonical_order
#print axioms HKLaw.DefinitionPairs.all_distinct_terms
#print axioms HKLaw.DefinitionPairs.pairs_no_swapped_duplicates
#print axioms HKLaw.DefinitionPairs.all_metadata_well_formed
#print axioms HKLaw.DefinitionPairs.chapter_determines_version
#print axioms HKLaw.DefinitionPairs.chapter_unit_determines_scope
#print axioms HKLaw.DefinitionPairs.pairs_keys_nodup
#print axioms HKLaw.DefinitionPairs.pairs_nodup
#print axioms HKLaw.DefinitionPairs.cap1112A_ashes_witness
#print axioms HKLaw.DefinitionPairs.cap123_composite_domestic_witness
#print axioms HKLaw.DefinitionPairs.cap117_stock_return_witness
#print axioms HKLaw.DefinitionPairs.cap117_s19_16_non_uniform
#print axioms HKLaw.DefinitionPairs.cap106_headwords_agree
#print axioms HKLaw.DefinitionPairs.cap1112A_ashes_headwords_agree
#print axioms HKLaw.DefinitionPairs.three_term_cycle_without_reciprocal_pair
