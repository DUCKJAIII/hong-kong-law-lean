import HKLaw.Cap615FinesLedger

/-! Smoke checks and axiom verification for `HKLaw.Cap615FinesLedger`. -/
open HKLaw

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

example : Cap615FinesLedger.cap615FineRows.length = 73 := by decide +kernel
example : Cap615FinesLedger.cap615Appointments.length = 2 := by decide +kernel
example : (Cap615FinesLedger.findBySource "s76E_6").map (·.level) = some 4 := by decide +kernel
example : Cap615FinesLedger.findBySource Cap615FinesLedger.withheldFineSource = none := by decide +kernel
example : Cap615FinesLedger.hasFlag "rulemaking"
    ⟨"615", "2026-09-24", "s53ZTL_8_b", 1, 6, 100000, .context, "custody,mode,qualification,rulemaking"⟩ = true := by
  decide

#print axioms HKLaw.Cap615FinesLedger.cap615_block_counts
#print axioms HKLaw.Cap615FinesLedger.cap615_fine_metadata_and_uniqueness
#print axioms HKLaw.Cap615FinesLedger.cap615_batch_and_section_split
#print axioms HKLaw.Cap615FinesLedger.cap615_row_in_source_block
#print axioms HKLaw.Cap615FinesLedger.cap615_schedule8_sound
#print axioms HKLaw.Cap615FinesLedger.cap615_level_distribution
#print axioms HKLaw.Cap615FinesLedger.cap615_levels_and_hkd_bounded
#print axioms HKLaw.Cap615FinesLedger.cap615_single_level4_witness
#print axioms HKLaw.Cap615FinesLedger.cap615_cue_partition
#print axioms HKLaw.Cap615FinesLedger.cap615_cue_level_matrix
#print axioms HKLaw.Cap615FinesLedger.cap615_context_iff_ends_with_b
#print axioms HKLaw.Cap615FinesLedger.cap615_no_prescription_cues
#print axioms HKLaw.Cap615FinesLedger.cap615_flag_token_dictionary_complete
#print axioms HKLaw.Cap615FinesLedger.cap615_flag_token_counts
#print axioms HKLaw.Cap615FinesLedger.cap615_flag_combo_partition
#print axioms HKLaw.Cap615FinesLedger.cap615_flag_structural_implications
#print axioms HKLaw.Cap615FinesLedger.findBySource_sound
#print axioms HKLaw.Cap615FinesLedger.findBySource_complete
#print axioms HKLaw.Cap615FinesLedger.findBySource_none_iff
#print axioms HKLaw.Cap615FinesLedger.findBySourceAndOrdinal_sound
#print axioms HKLaw.Cap615FinesLedger.findBySourceAndOrdinal_complete
#print axioms HKLaw.Cap615FinesLedger.withheld_s53ZVK_3_absent
#print axioms HKLaw.Cap615FinesLedger.cap615_appointments_exact
#print axioms HKLaw.Cap615FinesLedger.cap615_appointments_fields_and_mandates
#print axioms HKLaw.Cap615FinesLedger.cap615_cross_ledger_edition_consistent
#print axioms HKLaw.Cap615FinesLedger.cap615_cross_ledger_sections_disjoint
#print axioms HKLaw.Cap615FinesLedger.cap615_appointments_distinct_from_withheld
