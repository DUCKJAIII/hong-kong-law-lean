import HKLaw.Cap571FinesLedger

/-! Smoke checks and axiom verification for `HKLaw.Cap571FinesLedger`. -/
open HKLaw

set_option maxRecDepth 8192
set_option maxHeartbeats 12000000

example : Cap571FinesLedger.cap571FineRows.length = 133 := by decide +kernel
example : Cap571FinesLedger.cap571Appointments.length = 2 := by decide +kernel
example : (match Cap571FinesLedger.findBySource "s112ZN_3" with
    | some r =>
      r.chapter == "571" && r.version == "2026-11-16" && r.source == "s112ZN_3" &&
      r.ordinal == 1 && r.level == 6 && r.hkd == 100000 && r.cue == .prescription &&
      r.flags == "continuing,custody,mode,qualification"
    | none => false) = true := by decide +kernel
example : (Cap571FinesLedger.findBySource "s112ZP_4_b").isNone = true := by decide +kernel
example : Cap571FinesLedger.hasFlag .rulemaking
    ⟨"571", "2026-11-16", "s112ZN_3", 1, 6, 100000, .prescription,
      "continuing,custody,mode,qualification"⟩ = false := by decide +kernel
example : Cap571FinesLedger.splitCommaChars "a,b,c".toList =
    [['a'], ['b'], ['c']] := by decide +kernel

#print axioms HKLaw.Cap571FinesLedger.cap571_batch_partition
#print axioms HKLaw.Cap571FinesLedger.cap571_row_metadata
#print axioms HKLaw.Cap571FinesLedger.cap571_sources_nodup
#print axioms HKLaw.Cap571FinesLedger.cap571_all_schedule8_sound
#print axioms HKLaw.Cap571FinesLedger.cap571_only_levels_1_3_5_6
#print axioms HKLaw.Cap571FinesLedger.cap571_hkd_bounds
#print axioms HKLaw.Cap571FinesLedger.cap571_level_distribution
#print axioms HKLaw.Cap571FinesLedger.cap571_cue_partition
#print axioms HKLaw.Cap571FinesLedger.cap571_cue_level_breakdown
#print axioms HKLaw.Cap571FinesLedger.cap571_prescription_rows
#print axioms HKLaw.Cap571FinesLedger.cap571_flag_tokens_closed
#print axioms HKLaw.Cap571FinesLedger.cap571_flag_token_counts
#print axioms HKLaw.Cap571FinesLedger.cap571_flag_combo_partition
#print axioms HKLaw.Cap571FinesLedger.cap571_rulemaking_profile
#print axioms HKLaw.Cap571FinesLedger.cap571_unflagged_profile
#print axioms HKLaw.Cap571FinesLedger.cap571_continuing_custody_mode_qualification_profiles
#print axioms HKLaw.Cap571FinesLedger.cap571_find_by_source_sound
#print axioms HKLaw.Cap571FinesLedger.cap571_find_by_source_complete
#print axioms HKLaw.Cap571FinesLedger.cap571_find_by_source_and_ordinal_iff
#print axioms HKLaw.Cap571FinesLedger.cap571_withheld_and_appointment_sources_absent
#print axioms HKLaw.Cap571FinesLedger.cap571_appointments_exact
#print axioms HKLaw.Cap571FinesLedger.cap571_cross_ledger_edition_match
