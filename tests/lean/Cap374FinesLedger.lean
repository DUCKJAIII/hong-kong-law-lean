import HKLaw.Cap374FinesLedger

/-! Smoke checks and axiom verification for `HKLaw.Cap374FinesLedger`. -/
open HKLaw

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

example : Cap374FinesLedger.cap374FineRows.length = 114 := by decide +kernel
example : Cap374FinesLedger.cap374Appointments.length = 1 := by decide +kernel
example : Cap374FinesLedger.countLevel 5 = 2 := by decide +kernel
example : Cap374FinesLedger.countCue .liability = 48 := by decide +kernel
example : Cap374FinesLedger.countCue .context = 66 := by decide +kernel
example : Cap374FinesLedger.countCue .prescription = 0 := by decide +kernel
example : (Cap374FinesLedger.findBySourceAndOrdinal "s39A_1_b" 2).map Fines.Occurrence.level = some 4 := by
  decide +kernel
example : Cap374FinesLedger.findBySourceAndOrdinal "s15" 1 = none := by decide +kernel
example : Cap374FinesLedger.findBySourceAndOrdinal "s58_1" 1 = none := by decide +kernel

#print axioms HKLaw.Cap374FinesLedger.cap374_batch_provenance
#print axioms HKLaw.Cap374FinesLedger.cap374_all_chapter_and_version
#print axioms HKLaw.Cap374FinesLedger.cap374_ordinals_and_keys
#print axioms HKLaw.Cap374FinesLedger.cap374_schedule8_sound
#print axioms HKLaw.Cap374FinesLedger.cap374_level_distribution
#print axioms HKLaw.Cap374FinesLedger.cap374_cue_partition
#print axioms HKLaw.Cap374FinesLedger.cap374_level5_only_context
#print axioms HKLaw.Cap374FinesLedger.cap374_flag_dictionary_and_counts
#print axioms HKLaw.Cap374FinesLedger.cap374_flag_combo_partition
#print axioms HKLaw.Cap374FinesLedger.cap374_flag_implications
#print axioms HKLaw.Cap374FinesLedger.findBySourceAndOrdinal_sound
#print axioms HKLaw.Cap374FinesLedger.findBySourceAndOrdinal_complete
#print axioms HKLaw.Cap374FinesLedger.cap374_multi_ordinal_monotone
#print axioms HKLaw.Cap374FinesLedger.cap374_withheld_s15_absent
#print axioms HKLaw.Cap374FinesLedger.cap374_appointments_exact
#print axioms HKLaw.Cap374FinesLedger.cap374_cross_ledger_edition_and_disjoint
