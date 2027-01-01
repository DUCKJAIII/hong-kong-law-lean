import HKLaw.Cap41FinesLedger

/-! Smoke checks, negative tests, and axiom verification for `HKLaw.Cap41FinesLedger`. -/
open HKLaw

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

-- Positive checks
example : Cap41FinesLedger.cap41FineRows.length = 70 := by decide +kernel
example : Cap41FinesLedger.cap41Appointments.length = 4 := by decide +kernel
example : (Cap41FinesLedger.findBySource "s72_5").map (·.level) = some 3 := by decide +kernel
example : (Cap41FinesLedger.findBySource "s95ZJ_5_b").map (·.flags) =
    some "continuing,mode,qualification" := by decide +kernel
example : (Cap41FinesLedger.findBySource "s64I_2").map (·.cue) = some .liability := by decide +kernel
example : (Cap41FinesLedger.findBySource "s128_7_b").map (Cap41FinesLedger.hasFlag "rulemaking") =
    some true := by
  decide +kernel
example : Cap41FinesLedger.flagTokens "custody,mode" = ["custody", "mode"] := by decide
example : Cap41FinesLedger.endsWithA "s13BB_4_a" = true := by decide
example : Cap41FinesLedger.endsWithB "s102_4_b" = true := by decide

-- Negative / counterexample / boundary checks
example : Cap41FinesLedger.flagTokens "" = [] := by decide
example : Cap41FinesLedger.flagTokens "a,,b" = ["a", "b"] := by decide
example : Cap41FinesLedger.flagTokens "a," = ["a"] := by decide
example : Cap41FinesLedger.flagTokens "," = [] := by decide
example : Cap41FinesLedger.flagTokens "-" = [] := by decide
example : Cap41FinesLedger.findBySource "s5E_1" = none := by decide +kernel
example : Cap41FinesLedger.findBySource "s999_1" = none := by decide +kernel
example : Cap41FinesLedger.findBySourceAndOrdinal "s72_5" 2 = none := by decide +kernel
example : Cap41FinesLedger.endsWithA "s102_4_b" = false := by decide
example : Cap41FinesLedger.endsWithB "s13BB_4_a" = false := by decide
example : (HKLaw.Fines.Snapshot.batch029.rows.filter fun r =>
    r.chapter == Cap41FinesLedger.cap41Chapter).length = 0 := by decide +kernel
example : (HKLaw.Fines.Snapshot.batch032.rows.filter fun r =>
    r.chapter == Cap41FinesLedger.cap41Chapter).length = 0 := by decide +kernel
example : Cap41FinesLedger.countFlagToken "repeat" = 0 := by decide +kernel
example : (Cap41FinesLedger.findBySource "s95ZJ_5_b").map (Cap41FinesLedger.hasFlag "custody") =
    some false := by
  decide +kernel

#print axioms HKLaw.Cap41FinesLedger.cap41_block_counts
#print axioms HKLaw.Cap41FinesLedger.cap41_fine_metadata_and_uniqueness
#print axioms HKLaw.Cap41FinesLedger.cap41_batch_disjoint_and_section_split
#print axioms HKLaw.Cap41FinesLedger.cap41_row_in_source_block
#print axioms HKLaw.Cap41FinesLedger.cap41_schedule8_sound
#print axioms HKLaw.Cap41FinesLedger.cap41_level_distribution
#print axioms HKLaw.Cap41FinesLedger.cap41_levels_and_hkd_bounded
#print axioms HKLaw.Cap41FinesLedger.cap41_single_level3_witness
#print axioms HKLaw.Cap41FinesLedger.cap41_cue_partition
#print axioms HKLaw.Cap41FinesLedger.cap41_cue_level_matrix
#print axioms HKLaw.Cap41FinesLedger.cap41_context_iff_ends_with_a_or_b
#print axioms HKLaw.Cap41FinesLedger.cap41_context_suffix_split
#print axioms HKLaw.Cap41FinesLedger.cap41_no_prescription_cues
#print axioms HKLaw.Cap41FinesLedger.cap41_flag_token_dictionary_complete
#print axioms HKLaw.Cap41FinesLedger.cap41_flag_token_counts
#print axioms HKLaw.Cap41FinesLedger.cap41_flag_combo_partition
#print axioms HKLaw.Cap41FinesLedger.cap41_flag_structural_implications
#print axioms HKLaw.Cap41FinesLedger.findBySource_sound
#print axioms HKLaw.Cap41FinesLedger.findBySource_complete
#print axioms HKLaw.Cap41FinesLedger.findBySource_none_iff
#print axioms HKLaw.Cap41FinesLedger.findBySourceAndOrdinal_sound
#print axioms HKLaw.Cap41FinesLedger.findBySourceAndOrdinal_complete
#print axioms HKLaw.Cap41FinesLedger.cap41_appointments_exact
#print axioms HKLaw.Cap41FinesLedger.cap41_appointments_fields_and_mandates
#print axioms HKLaw.Cap41FinesLedger.cap41_appointments_actor_and_modal_split
#print axioms HKLaw.Cap41FinesLedger.cap41_cross_ledger_edition_consistent
#print axioms HKLaw.Cap41FinesLedger.cap41_cross_ledger_sections_disjoint
