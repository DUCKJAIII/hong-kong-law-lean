import HKLaw.CriminalFlagshipLedger

/-! Smoke checks and axiom verification for `HKLaw.CriminalFlagshipLedger`. -/
open HKLaw

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

-- Positive checks
example : CriminalFlagshipLedger.criminalRows.length = 40 := by decide +kernel
example : CriminalFlagshipLedger.criminalAppointments.length = 1 := by decide +kernel
example : (CriminalFlagshipLedger.findByKey "200" "s23_2" 1).map (·.cue) = some .prescription := by decide +kernel
example : (CriminalFlagshipLedger.findByKey "210" "s25" 1).map (·.flags) = some "-" := by decide +kernel
example : (CriminalFlagshipLedger.findByKey "221" "s90_3_b" 1).map (·.hkd) = some 5000 := by decide +kernel
example : (CriminalFlagshipLedger.findByKey "227" "s59_d" 1).map (·.flags) = some "mode,qualification" := by decide +kernel
example : (CriminalFlagshipLedger.findByKey "455" "s25A_8_b" 1).map (·.level) = some 6 := by decide +kernel
example : CriminalFlagshipLedger.flagTokens "" = [] := by decide
example : CriminalFlagshipLedger.flagTokens "-" = [] := by decide
example : CriminalFlagshipLedger.flagTokens "," = [] := by decide
example : CriminalFlagshipLedger.flagTokens "a,,b" = ["a", "b"] := by decide
example : (CriminalFlagshipLedger.findByKey "200" "s23_2" 1).map (CriminalFlagshipLedger.hasFlag "rulemaking") = some true := by decide +kernel

-- Negative / boundary checks
example : CriminalFlagshipLedger.findByKey "200" "s159AAL_7" 1 = none := by decide +kernel
example : CriminalFlagshipLedger.findByKey "200" "s23_2" 2 = none := by decide +kernel
example : CriminalFlagshipLedger.findByKey "200A" "s1" 1 = none := by decide +kernel
example : CriminalFlagshipLedger.findByKey "228" "s4" 1 = none := by decide +kernel
example : CriminalFlagshipLedger.findByKey "374" "s37" 1 = none := by decide +kernel
example : CriminalFlagshipLedger.isCriminalChapter "200A" = false := by decide
example : CriminalFlagshipLedger.isCriminalChapter "221A" = false := by decide
example : (CriminalFlagshipLedger.findByKey "210" "s25" 1).map (CriminalFlagshipLedger.hasFlag "custody") = some false := by decide +kernel
example : (CriminalFlagshipLedger.findByKey "210" "s25" 1).map (fun r => CriminalFlagshipLedger.hasFlag "custody" { r with flags := "" }) = some false := by decide +kernel
example : CriminalFlagshipLedger.endsWithB "" = false := by decide

#print axioms HKLaw.CriminalFlagshipLedger.criminal_block_counts
#print axioms HKLaw.CriminalFlagshipLedger.criminal_chapter_editions_and_ordinals
#print axioms HKLaw.CriminalFlagshipLedger.criminal_chapters_pairwise_disjoint
#print axioms HKLaw.CriminalFlagshipLedger.criminal_keys_nodup
#print axioms HKLaw.CriminalFlagshipLedger.criminal_row_in_source_block
#print axioms HKLaw.CriminalFlagshipLedger.criminal_schedule8_sound
#print axioms HKLaw.CriminalFlagshipLedger.criminal_level_distribution
#print axioms HKLaw.CriminalFlagshipLedger.criminal_chapter_hkd_bounds
#print axioms HKLaw.CriminalFlagshipLedger.criminal_cue_partition
#print axioms HKLaw.CriminalFlagshipLedger.criminal_cue_level_matrix
#print axioms HKLaw.CriminalFlagshipLedger.criminal_ends_with_b_context_split
#print axioms HKLaw.CriminalFlagshipLedger.criminal_single_prescription_witness
#print axioms HKLaw.CriminalFlagshipLedger.criminal_flag_token_dictionary_complete
#print axioms HKLaw.CriminalFlagshipLedger.criminal_flag_token_counts
#print axioms HKLaw.CriminalFlagshipLedger.criminal_flag_combo_partition
#print axioms HKLaw.CriminalFlagshipLedger.criminal_flag_structural_implications
#print axioms HKLaw.CriminalFlagshipLedger.findByKey_sound
#print axioms HKLaw.CriminalFlagshipLedger.findByKey_complete
#print axioms HKLaw.CriminalFlagshipLedger.findByKey_none_iff
#print axioms HKLaw.CriminalFlagshipLedger.criminal_appointments_exact
#print axioms HKLaw.CriminalFlagshipLedger.cap200_appointment_fields_and_mandate
#print axioms HKLaw.CriminalFlagshipLedger.cap200_appointment_edition_matches_fines
#print axioms HKLaw.CriminalFlagshipLedger.cap200_appointment_section_disjoint
#print axioms HKLaw.CriminalFlagshipLedger.cap200_appointment_s159_neighbor
