import HKLaw.Cap123FinesLedger

/-! Smoke checks and axiom verification for `HKLaw.Cap123FinesLedger`. -/
open HKLaw

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

-- Positive ledger checks
#guard Cap123FinesLedger.cap123FineRows.length == 27
#guard Cap123FinesLedger.cap123SubsidiaryRowsInBatch003.length == 10
#guard Cap123FinesLedger.cap123Appointments.length == 2
#guard (Cap123FinesLedger.findBySource "s40_1C").map (·.level) == some 1
#guard (Cap123FinesLedger.findBySource "s40_1A").map (·.level) == some 2
#guard (Cap123FinesLedger.findBySource "s40_1B_i").map (·.cue) == some .context
#guard (Cap123FinesLedger.findBySource "s38_4_a").map (·.flags) ==
  some "continuing,custody,qualification,rulemaking"
#guard (Cap123FinesLedger.findBySource "s53B").map (·.flags) ==
  some "custody,qualification"

-- Negative and boundary checks
#guard Cap123FinesLedger.findBySource "s5_2A" |>.isNone
#guard Cap123FinesLedger.findBySource "s11_3A" |>.isNone
#guard Cap123FinesLedger.findBySourceAndOrdinal "s40_1C" 2 |>.isNone
#guard Cap123FinesLedger.cap123FineRows.all (fun r => r.chapter == "123")
#guard Cap123FinesLedger.cap123SubsidiaryRowsInBatch003.all (fun r => r.chapter != "123")
#guard Cap123FinesLedger.countFlagToken "mode" == 0
#guard Cap123FinesLedger.countFlagCombo "-" == 0

-- Pure helper boundary checks
example : Cap123FinesLedger.endsWithI "s40_1B_i" = true := by decide
example : Cap123FinesLedger.endsWithI "s40_1B_ii" = false := by decide
example : Cap123FinesLedger.endsWithA "s38_4_a" = true := by decide
example : Cap123FinesLedger.endsWithA "s40_1A" = false := by decide
example : Cap123FinesLedger.sourcePrefixString "s53B" = "s53B" := by decide
example : Cap123FinesLedger.sourcePrefixString "s40_1B_i" = "s40" := by decide
example : Cap123FinesLedger.flagTokens "" = [] := by decide
example : Cap123FinesLedger.flagTokens "-" = [] := by decide
example : Cap123FinesLedger.flagTokens "a,,b" = ["a", "b"] := by decide
-- Synthetic row (not a snapshot literal)
example : Cap123FinesLedger.hasFlag ""
    ⟨"123", "2026-03-01", "x", 1, 3, 10000, .liability, ""⟩ = false := by decide
#guard (Cap123FinesLedger.findBySource "s38_4_a").map
    (Cap123FinesLedger.hasFlag "rulemaking") == some true
#guard (Cap123FinesLedger.findBySource "s53B").map
    (Cap123FinesLedger.hasFlag "continuing") == some false

-- Axiom verification for every public theorem
#print axioms HKLaw.Cap123FinesLedger.cap123_block_counts
#print axioms HKLaw.Cap123FinesLedger.cap123_fine_metadata_and_uniqueness
#print axioms HKLaw.Cap123FinesLedger.cap123_section_prefix_partition
#print axioms HKLaw.Cap123FinesLedger.cap123_row_in_source_block
#print axioms HKLaw.Cap123FinesLedger.cap123_schedule8_sound
#print axioms HKLaw.Cap123FinesLedger.cap123_level_distribution
#print axioms HKLaw.Cap123FinesLedger.cap123_all_six_levels_present
#print axioms HKLaw.Cap123FinesLedger.cap123_extreme_level_witnesses
#print axioms HKLaw.Cap123FinesLedger.cap123_cue_partition
#print axioms HKLaw.Cap123FinesLedger.cap123_cue_level_matrix
#print axioms HKLaw.Cap123FinesLedger.cap123_context_iff_ends_with_a_or_i
#print axioms HKLaw.Cap123FinesLedger.cap123_single_i_context_witness
#print axioms HKLaw.Cap123FinesLedger.cap123_context_levels_at_least_4
#print axioms HKLaw.Cap123FinesLedger.cap123_no_prescription_cues
#print axioms HKLaw.Cap123FinesLedger.cap123_flag_token_dictionary_complete
#print axioms HKLaw.Cap123FinesLedger.cap123_flag_token_counts
#print axioms HKLaw.Cap123FinesLedger.cap123_flag_combo_partition
#print axioms HKLaw.Cap123FinesLedger.cap123_flag_structural_implications
#print axioms HKLaw.Cap123FinesLedger.findBySource_sound
#print axioms HKLaw.Cap123FinesLedger.findBySource_complete
#print axioms HKLaw.Cap123FinesLedger.findBySource_none_iff
#print axioms HKLaw.Cap123FinesLedger.findBySourceAndOrdinal_sound
#print axioms HKLaw.Cap123FinesLedger.findBySourceAndOrdinal_complete
#print axioms HKLaw.Cap123FinesLedger.cap123_appointments_exact
#print axioms HKLaw.Cap123FinesLedger.cap123_appointments_fields_and_mandates
#print axioms HKLaw.Cap123FinesLedger.cap123_appointments_symmetric_profile
#print axioms HKLaw.Cap123FinesLedger.cap123_cross_ledger_edition_consistent
#print axioms HKLaw.Cap123FinesLedger.cap123_cross_ledger_sections_disjoint
