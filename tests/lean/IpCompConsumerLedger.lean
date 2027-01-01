import HKLaw.IpCompConsumerLedger

/-! Smoke checks and axiom verification for `HKLaw.IpCompConsumerLedger`. -/
open HKLaw

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

-- Positive smoke checks
example : IpCompConsumerLedger.ipCompConsumerRows.length = 27 := by decide +kernel
example : IpCompConsumerLedger.cap528Rows.length = 8 := by decide +kernel
example : IpCompConsumerLedger.cap514Rows.length = 4 := by decide +kernel
example : IpCompConsumerLedger.cap619Rows.length = 11 := by decide +kernel
example : IpCompConsumerLedger.cap362Rows.length = 4 := by decide +kernel
example : IpCompConsumerLedger.cap362Appointments.length = 1 := by decide +kernel
example : (IpCompConsumerLedger.findBySource "s105_b").map (·.level) = some 6 := by decide +kernel
example : (IpCompConsumerLedger.findByChapterSourceOrdinal "514" "s141_i" 1).map (·.hkd) = some 50000 := by
  decide +kernel
example : (IpCompConsumerLedger.findByChapterSourceOrdinal "528" "s119_1" 1).map
    (IpCompConsumerLedger.hasFlag "custody") = some true := by decide +kernel

-- Negative and boundary smoke checks (including empty/dash strings)
example : IpCompConsumerLedger.findBySource "s14_1" = none := by decide +kernel
example : IpCompConsumerLedger.findByChapterSourceOrdinal "528" "s105_b" 1 = none := by decide +kernel
example : IpCompConsumerLedger.flagTokens "" = [] := by decide
example : IpCompConsumerLedger.flagTokens "-" = [] := by decide
example : IpCompConsumerLedger.flagTokens "a,,b" = ["a", "b"] := by decide
example : IpCompConsumerLedger.endsWithB "" = false := by decide
example : IpCompConsumerLedger.endsWithB "b" = false := by decide
example : IpCompConsumerLedger.endsWithB "_b" = true := by decide
example : IpCompConsumerLedger.sourcePrefix "" = [] := by decide
example : IpCompConsumerLedger.sourcePrefix "s144" = ['s', '1', '4', '4'] := by decide

#print axioms HKLaw.IpCompConsumerLedger.ipCompConsumer_boundary_blocks_empty
#print axioms HKLaw.IpCompConsumerLedger.ipCompConsumer_chapter_counts
#print axioms HKLaw.IpCompConsumerLedger.ipCompConsumer_editions_and_ordinals
#print axioms HKLaw.IpCompConsumerLedger.ipCompConsumer_disjoint_and_nodup
#print axioms HKLaw.IpCompConsumerLedger.ipCompConsumer_row_in_source_block
#print axioms HKLaw.IpCompConsumerLedger.ipCompConsumer_schedule8_sound
#print axioms HKLaw.IpCompConsumerLedger.ipCompConsumer_combined_level_histogram
#print axioms HKLaw.IpCompConsumerLedger.ipCompConsumer_per_chapter_level_histograms
#print axioms HKLaw.IpCompConsumerLedger.ipCompConsumer_levels_hkd_bounds_and_sum
#print axioms HKLaw.IpCompConsumerLedger.ipCompConsumer_cue_partition
#print axioms HKLaw.IpCompConsumerLedger.ipCompConsumer_cue_level_matrix
#print axioms HKLaw.IpCompConsumerLedger.ipCompConsumer_endsWithB_vs_context
#print axioms HKLaw.IpCompConsumerLedger.ipCompConsumer_flag_dictionary_and_counts
#print axioms HKLaw.IpCompConsumerLedger.ipCompConsumer_flag_combo_partition
#print axioms HKLaw.IpCompConsumerLedger.ipCompConsumer_flag_structural_invariants
#print axioms HKLaw.IpCompConsumerLedger.findBySource_sound
#print axioms HKLaw.IpCompConsumerLedger.findBySource_complete
#print axioms HKLaw.IpCompConsumerLedger.findByChapterSourceOrdinal_sound
#print axioms HKLaw.IpCompConsumerLedger.findByChapterSourceOrdinal_complete
#print axioms HKLaw.IpCompConsumerLedger.ipCompConsumer_appointments_exact
#print axioms HKLaw.IpCompConsumerLedger.cap362_appointment_fields_and_mandate
#print axioms HKLaw.IpCompConsumerLedger.cap362_cross_ledger_edition_consistent
#print axioms HKLaw.IpCompConsumerLedger.cap362_cross_ledger_sections_disjoint
