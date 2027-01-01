import HKLaw.Cap282FinesLedger

/-! Smoke checks and axiom verification for `HKLaw.Cap282FinesLedger`. -/
open HKLaw

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

-- Positive lookups and counts
#guard Cap282FinesLedger.cap282FineRows.length == 25
#guard Cap282FinesLedger.cap282Appointments.length == 1
#guard (Cap282FinesLedger.findBySource "s45D_2").map (·.level) == some 4
#guard (Cap282FinesLedger.findBySource "s45D_2").map (·.cue) == some .prescription
#guard (Cap282FinesLedger.findBySource "s48_2").map (·.flags) == some "-"
#guard (Cap282FinesLedger.findBySource "s49_2").map (·.cue) == some .context
#guard (Cap282FinesLedger.findBySourceAndOrdinal "s45C_2_a_i" 1).map (·.hkd) == some 100000
#guard Cap282FinesLedger.cap282WithheldCount == 0

-- Negative lookups
#guard (Cap282FinesLedger.findBySource "s16E_6").isNone
#guard (Cap282FinesLedger.findBySource "s999_1").isNone
#guard (Cap282FinesLedger.findBySourceAndOrdinal "s45D_2" 2).isNone
#guard Cap282FinesLedger.isSub282 "282" == false
#guard Cap282FinesLedger.isSub282 "282A" == true
#guard Cap282FinesLedger.isSub282 "282B" == true
#guard Cap282FinesLedger.isSub282 "283" == false

-- Boundary checks on pure List Char helpers (including empty string)
#guard Cap282FinesLedger.flagTokens "" == []
#guard Cap282FinesLedger.flagTokens "-" == []
#guard Cap282FinesLedger.flagTokens "," == []
#guard Cap282FinesLedger.flagTokens "a,,b" == ["a", "b"]
#guard Cap282FinesLedger.flagTokens "qualification" == ["qualification"]
#guard Cap282FinesLedger.flagTokens "continuing,custody,mode,rulemaking" ==
  ["continuing", "custody", "mode", "rulemaking"]
#guard Cap282FinesLedger.sourcePrefixStr "" == ""
#guard Cap282FinesLedger.sourcePrefixStr "s45B" == "s45B"
#guard Cap282FinesLedger.sourcePrefixStr "s45C_2_a_i" == "s45C"
#guard Cap282FinesLedger.endsWithParagraphMarker "" == false
#guard Cap282FinesLedger.endsWithParagraphMarker "s49_2" == false
#guard Cap282FinesLedger.endsWithParagraphMarker "s40_2_a" == true
#guard Cap282FinesLedger.endsWithParagraphMarker "s45C_2_b" == true
#guard Cap282FinesLedger.endsWithParagraphMarker "s45C_2_a_ii" == true
example :
    (Cap282FinesLedger.findBySource "s45D_2").map (Cap282FinesLedger.hasFlag "rulemaking") =
      some true := by
  decide +kernel
example :
    (Cap282FinesLedger.findBySource "s45D_2").map (Cap282FinesLedger.hasFlag "qualification") =
      some false := by
  decide +kernel
-- Synthetic dummy fixture to exercise `hasFlag` on an empty `flags` string (not a snapshot row)
#guard Cap282FinesLedger.hasFlag ""
  ⟨"0", "1970-01-01", "x", 1, 1, 2000, .liability, ""⟩ == false
#guard Cap282FinesLedger.hasFlag "custody"
  ⟨"0", "1970-01-01", "x", 1, 1, 2000, .liability, ""⟩ == false

#print axioms HKLaw.Cap282FinesLedger.cap282_block_counts
#print axioms HKLaw.Cap282FinesLedger.cap282_fine_metadata_and_uniqueness
#print axioms HKLaw.Cap282FinesLedger.cap282_section_prefix_counts
#print axioms HKLaw.Cap282FinesLedger.cap282_multi_row_prefixes_exact
#print axioms HKLaw.Cap282FinesLedger.cap282_row_in_source_block
#print axioms HKLaw.Cap282FinesLedger.cap282_schedule8_sound
#print axioms HKLaw.Cap282FinesLedger.cap282_level_distribution
#print axioms HKLaw.Cap282FinesLedger.cap282_levels_and_hkd_bounded
#print axioms HKLaw.Cap282FinesLedger.cap282_single_level4_witness
#print axioms HKLaw.Cap282FinesLedger.cap282_cue_partition
#print axioms HKLaw.Cap282FinesLedger.cap282_cue_level_matrix
#print axioms HKLaw.Cap282FinesLedger.cap282_cue_structural_witnesses
#print axioms HKLaw.Cap282FinesLedger.cap282_flag_token_dictionary_complete
#print axioms HKLaw.Cap282FinesLedger.cap282_flag_token_counts
#print axioms HKLaw.Cap282FinesLedger.cap282_flag_combo_partition
#print axioms HKLaw.Cap282FinesLedger.cap282_flag_structural_implications
#print axioms HKLaw.Cap282FinesLedger.findBySource_sound
#print axioms HKLaw.Cap282FinesLedger.findBySource_complete
#print axioms HKLaw.Cap282FinesLedger.findBySource_none_iff
#print axioms HKLaw.Cap282FinesLedger.findBySourceAndOrdinal_sound
#print axioms HKLaw.Cap282FinesLedger.findBySourceAndOrdinal_complete
#print axioms HKLaw.Cap282FinesLedger.cap282_withheld_count_zero
#print axioms HKLaw.Cap282FinesLedger.cap282_appointments_exact
#print axioms HKLaw.Cap282FinesLedger.cap282_appointments_fields_and_mandate
#print axioms HKLaw.Cap282FinesLedger.cap282_cross_ledger_edition_consistent
#print axioms HKLaw.Cap282FinesLedger.cap282_cross_ledger_sections_disjoint
#print axioms HKLaw.Cap282FinesLedger.cap282_s16E_6_absent_from_fines
