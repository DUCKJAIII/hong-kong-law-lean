import HKLaw.Cap485FinesLedger

/-! Smoke checks and axiom verification for `HKLaw.Cap485FinesLedger`. -/
open HKLaw

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

example : Cap485FinesLedger.cap485FineRows.length = 28 := by decide +kernel
example : Cap485FinesLedger.cap485SubsidiaryRows.length = 24 := by decide +kernel
example : Cap485FinesLedger.cap485Appointments.length = 1 := by decide +kernel
example : (Cap485FinesLedger.findBySource "s30_3").map (·.level) = some 2 := by decide +kernel
example : (Cap485FinesLedger.findBySource "s46_2").map (·.cue) = some .prescription := by decide +kernel
example : Cap485FinesLedger.findBySource "s6D_2" = none := by decide +kernel
example : Cap485FinesLedger.findBySource "s999_not_present" = none := by decide +kernel
example : Cap485FinesLedger.findBySourceAndOrdinal "s30_3" 2 = none := by decide +kernel
example : Cap485FinesLedger.isSubsidiary485 "485" = false := by decide
example : Cap485FinesLedger.isSubsidiary485 "485A" = true := by decide
example : Cap485FinesLedger.isSubsidiary485 "486" = false := by decide
example : (Cap485FinesLedger.findBySource "s43A_4_a").map (Cap485FinesLedger.hasFlag "repeat") = some true := by
  decide +kernel
example : (Cap485FinesLedger.findBySource "s41B_6").map (Cap485FinesLedger.hasFlag "rulemaking") = some false := by
  decide +kernel
example : Cap485FinesLedger.flagTokens "" = [] := by decide
example : Cap485FinesLedger.flagTokens "a,,b" = ["a", "b"] := by decide
-- Synthetic negative test for empty flag string
example : Cap485FinesLedger.hasFlag "" ⟨"485", "2026-10-05", "x", 1, 4, 25000, .liability, ""⟩ = false := by
  decide
example : Cap485FinesLedger.endsWithContextSuffix "s43D_1_i" = true := by decide
example : Cap485FinesLedger.endsWithContextSuffix "s42_12" = false := by decide

#print axioms HKLaw.Cap485FinesLedger.cap485_block_counts
#print axioms HKLaw.Cap485FinesLedger.cap485_fine_metadata_and_uniqueness
#print axioms HKLaw.Cap485FinesLedger.cap485_subsidiary_scope_excluded
#print axioms HKLaw.Cap485FinesLedger.cap485_section_range_split
#print axioms HKLaw.Cap485FinesLedger.cap485_row_in_source_block
#print axioms HKLaw.Cap485FinesLedger.cap485_schedule8_sound
#print axioms HKLaw.Cap485FinesLedger.cap485_level_distribution
#print axioms HKLaw.Cap485FinesLedger.cap485_levels_and_hkd_bounded
#print axioms HKLaw.Cap485FinesLedger.cap485_single_level2_witness
#print axioms HKLaw.Cap485FinesLedger.cap485_cue_partition
#print axioms HKLaw.Cap485FinesLedger.cap485_cue_level_matrix
#print axioms HKLaw.Cap485FinesLedger.cap485_context_iff_paragraph_suffix
#print axioms HKLaw.Cap485FinesLedger.cap485_prescription_iff_rulemaking
#print axioms HKLaw.Cap485FinesLedger.cap485_flag_token_dictionary_complete
#print axioms HKLaw.Cap485FinesLedger.cap485_flag_token_counts
#print axioms HKLaw.Cap485FinesLedger.cap485_flag_combo_partition
#print axioms HKLaw.Cap485FinesLedger.cap485_flag_structural_implications
#print axioms HKLaw.Cap485FinesLedger.findBySource_sound
#print axioms HKLaw.Cap485FinesLedger.findBySource_complete
#print axioms HKLaw.Cap485FinesLedger.findBySource_none_iff
#print axioms HKLaw.Cap485FinesLedger.findBySourceAndOrdinal_sound
#print axioms HKLaw.Cap485FinesLedger.findBySourceAndOrdinal_complete
#print axioms HKLaw.Cap485FinesLedger.cap485_appointments_exact
#print axioms HKLaw.Cap485FinesLedger.cap485_appointments_fields_and_mandate
#print axioms HKLaw.Cap485FinesLedger.cap485_cross_ledger_edition_consistent
#print axioms HKLaw.Cap485FinesLedger.cap485_cross_ledger_sections_disjoint
#print axioms HKLaw.Cap485FinesLedger.cap485_cross_ledger_prefix_gap
