import HKLaw.CorpFinTailLedger

/-! Smoke checks and axiom verification for `HKLaw.CorpFinTailLedger`. -/
open HKLaw

set_option maxRecDepth 8192
set_option maxHeartbeats 8000000

-- Positive checks
example : CorpFinTailLedger.cap117FineRows.length = 1 := by decide +kernel
example : CorpFinTailLedger.cap32TemporalRows.length = 40 := by decide +kernel
example : CorpFinTailLedger.cap117TemporalRows.length = 20 := by decide +kernel
example : CorpFinTailLedger.cap155TemporalRows.length = 8 := by decide +kernel
example : CorpFinTailLedger.cap32Rules.length = 4 := by decide +kernel
example : CorpFinTailLedger.cap155Rules.length = 2 := by decide +kernel
example : CorpFinTailLedger.cap117WithheldKeys.length = 9 := by decide
example : CorpFinTailLedger.sourcePrefix "s228A_19" = ['s', '2', '2', '8', 'A'] := by decide
example : AppointedDays.Snapshot.cap32_mark_s228A_19.boundary = some 20040213 := by decide +kernel
example : AppointedDays.Snapshot.cap155_mark_s3_1_c_ii.boundary = some 20140303 := by decide +kernel

-- Negative and boundary checks
example : CorpFinTailLedger.cap32FineRows = [] := by decide +kernel
example : CorpFinTailLedger.cap155FineRows = [] := by decide +kernel
example : CorpFinTailLedger.cap608FineRows = [] := by decide +kernel
example : CorpFinTailLedger.cap608TemporalRows = [] := by decide +kernel
example : CorpFinTailLedger.cap112Headers = [] := by decide +kernel
example : CorpFinTailLedger.cap117Rules = [] := by decide +kernel
example : CorpFinTailLedger.cap608Rules = [] := by decide +kernel
example : CorpFinTailLedger.isTargetChapter "155S" = false := by decide
example : CorpFinTailLedger.isTargetChapter "112" = true := by decide
example : CorpFinTailLedger.cap117WithheldKeys.elem "s60" = false := by decide
example : CorpFinTailLedger.cap117WithheldKeys.elem "s45_7" = true := by decide

-- Axiom audit for every public theorem
#print axioms HKLaw.CorpFinTailLedger.fine_snapshot_block_counts
#print axioms HKLaw.CorpFinTailLedger.cap117_fine_exact
#print axioms HKLaw.CorpFinTailLedger.cap117_fine_in_batch003
#print axioms HKLaw.CorpFinTailLedger.cap117_fine_schedule8_sound
#print axioms HKLaw.CorpFinTailLedger.cap117_withheld_keys_absent
#print axioms HKLaw.CorpFinTailLedger.cap155_no_paired_fines_separate_scale
#print axioms HKLaw.CorpFinTailLedger.temporal_row_valid_of_mem
#print axioms HKLaw.CorpFinTailLedger.temporal_counts_editions_and_nodup
#print axioms HKLaw.CorpFinTailLedger.cap32_temporal_splits
#print axioms HKLaw.CorpFinTailLedger.cap32_temporal_invariants
#print axioms HKLaw.CorpFinTailLedger.cap117_temporal_splits
#print axioms HKLaw.CorpFinTailLedger.cap117_temporal_invariants
#print axioms HKLaw.CorpFinTailLedger.cap155_temporal_splits
#print axioms HKLaw.CorpFinTailLedger.cap155_temporal_invariants
#print axioms HKLaw.CorpFinTailLedger.business_unit_rows_all_unresolved
#print axioms HKLaw.CorpFinTailLedger.appointed_headers_exact
#print axioms HKLaw.CorpFinTailLedger.appointed_rules_exact
#print axioms HKLaw.CorpFinTailLedger.appointed_boundaries_and_marks
#print axioms HKLaw.CorpFinTailLedger.appointed_no_external_rules_targeting_group
#print axioms HKLaw.CorpFinTailLedger.cross_ledger_editions_consistent
#print axioms HKLaw.CorpFinTailLedger.cap117_fine_disjoint_from_temporal
#print axioms HKLaw.CorpFinTailLedger.cap117_withheld_exact_disjoint_from_temporal
#print axioms HKLaw.CorpFinTailLedger.cap32_temporal_exact_disjoint_from_appointed_marks
#print axioms HKLaw.CorpFinTailLedger.cap155_temporal_disjoint_from_appointed_marks
