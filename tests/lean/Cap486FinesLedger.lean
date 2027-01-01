import HKLaw.Cap486FinesLedger

/-! Smoke checks and axiom verification for `HKLaw.Cap486FinesLedger`. -/
open HKLaw

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

-- Positive snapshot lookups and counts
example : Cap486FinesLedger.cap486FineRows.length = 26 := by decide +kernel
example : Cap486FinesLedger.cap486Appointments.length = 1 := by decide +kernel
example : (Cap486FinesLedger.findBySource "s50A_1_b_i").map (·.level) = some 6 := by decide +kernel
example : (Cap486FinesLedger.findBySource "s63B_5").map (·.hkd) = some 50000 := by decide +kernel
example : (Cap486FinesLedger.findBySource "s70_3").map (·.cue) = some .prescription := by
  decide +kernel
example : (Cap486FinesLedger.findBySourceAndOrdinal "s44_10" 1).map (·.cue) = some .context := by
  decide +kernel

-- Negative and boundary checks
example : Cap486FinesLedger.findBySource "s5_3" = none := by decide +kernel
example : Cap486FinesLedger.findBySource "s99_1" = none := by decide +kernel
example : Cap486FinesLedger.findBySourceAndOrdinal "s14A_6" 2 = none := by decide +kernel
example : Cap486FinesLedger.countLevel 4 = 0 := by decide +kernel
example : Cap486FinesLedger.countFlagToken "repeat" = 5 := by decide +kernel
example : Cap486FinesLedger.countFlagToken "nonexistent" = 0 := by decide +kernel
example : (Cap486FinesLedger.findBySource "s32_5").map (Cap486FinesLedger.hasFlag "repeat") =
    some false := by
  decide +kernel
example : Cap486FinesLedger.flagTokens "" = [] := by decide
example : Cap486FinesLedger.flagTokens "-" = [] := by decide
example : Cap486FinesLedger.flagTokens "a,,b" = ["a", "b"] := by decide
example : Cap486FinesLedger.sourcePrefixStr "s50A_1_a_i" = "s50A" := by decide
example : Cap486FinesLedger.sourcePrefixStr "s5_3" = "s5" := by decide

-- Axiom verification for every public theorem in `HKLaw.Cap486FinesLedger`
#print axioms HKLaw.Cap486FinesLedger.cap486_block_counts
#print axioms HKLaw.Cap486FinesLedger.cap486_fine_metadata_and_uniqueness
#print axioms HKLaw.Cap486FinesLedger.cap486_section_prefix_partition
#print axioms HKLaw.Cap486FinesLedger.cap486_row_in_batch039
#print axioms HKLaw.Cap486FinesLedger.cap486_schedule8_sound
#print axioms HKLaw.Cap486FinesLedger.cap486_level_distribution
#print axioms HKLaw.Cap486FinesLedger.cap486_levels_and_hkd_exact_set
#print axioms HKLaw.Cap486FinesLedger.cap486_cue_partition
#print axioms HKLaw.Cap486FinesLedger.cap486_cue_level_matrix
#print axioms HKLaw.Cap486FinesLedger.cap486_cue_outlier_witnesses
#print axioms HKLaw.Cap486FinesLedger.cap486_flag_token_dictionary_complete
#print axioms HKLaw.Cap486FinesLedger.cap486_flag_token_counts
#print axioms HKLaw.Cap486FinesLedger.cap486_flag_combo_partition
#print axioms HKLaw.Cap486FinesLedger.cap486_flag_structural_implications
#print axioms HKLaw.Cap486FinesLedger.findBySource_sound
#print axioms HKLaw.Cap486FinesLedger.findBySource_complete
#print axioms HKLaw.Cap486FinesLedger.findBySource_none_iff
#print axioms HKLaw.Cap486FinesLedger.findBySourceAndOrdinal_sound
#print axioms HKLaw.Cap486FinesLedger.findBySourceAndOrdinal_complete
#print axioms HKLaw.Cap486FinesLedger.cap486_appointments_exact
#print axioms HKLaw.Cap486FinesLedger.cap486_appointments_fields_and_mandate
#print axioms HKLaw.Cap486FinesLedger.cap486_cross_ledger_edition_consistent
#print axioms HKLaw.Cap486FinesLedger.cap486_cross_ledger_sections_disjoint
