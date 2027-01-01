import HKLaw.PropertyImmigLedger

/-! Smoke checks and axiom verification for `HKLaw.PropertyImmigLedger`. -/
open HKLaw

set_option maxRecDepth 8192
set_option maxHeartbeats 8000000

-- Positive checks
#guard PropertyImmigLedger.cap344Rows.length == 15
#guard PropertyImmigLedger.cap115Rows.length == 13
#guard PropertyImmigLedger.propertyImmigFineRows.length == 28
#guard PropertyImmigLedger.cap219Rules.length == 18
#guard PropertyImmigLedger.cap347Rules.length == 1
#guard PropertyImmigLedger.propertyImmigRules.length == 19
#guard (PropertyImmigLedger.findFineBySource "344" "s40B_2").map (·.level) == some 5
#guard (PropertyImmigLedger.findFineBySource "115" "s6A_4").map (·.hkd) == some 100000
#guard (PropertyImmigLedger.findRuleByProvision "219" "s23A_3").bind (·.anchor) == some 20030509
#guard (PropertyImmigLedger.findRuleByProvision "347" "s38_4_a").map (·.route) == some .before

-- Negative and boundary checks
#guard (PropertyImmigLedger.findFineBySource "219" "s1").isNone
#guard (PropertyImmigLedger.findFineBySource "347" "s38_4_a").isNone
#guard (Fines.Snapshot.lookup "219" "s1").isEmpty
#guard (Fines.Snapshot.lookup "347" "s38_4_a").isEmpty
#guard (PropertyImmigLedger.findFineBySource "115" "s37ZS_1").isNone
#guard (PropertyImmigLedger.findRuleByProvision "344" "s11_3").isNone
#guard (PropertyImmigLedger.findRuleByProvision "115" "s38_1").isNone
#guard PropertyImmigLedger.flagTokens "" == []
#guard PropertyImmigLedger.flagTokens "-" == []
#guard PropertyImmigLedger.flagTokens "a,,b," == ["a", "b"]
#guard PropertyImmigLedger.flagTokens "," == []
example :
    (PropertyImmigLedger.findFineBySource "344" "s40B_2").map
      (PropertyImmigLedger.hasFlag "continuing") = some true := by decide +kernel
example :
    (PropertyImmigLedger.findFineBySource "344" "s40B_2").map
      (PropertyImmigLedger.hasFlag "repeat") = some false := by decide +kernel
#guard PropertyImmigLedger.startsWithS37Z "s37ZS_1" == true
#guard PropertyImmigLedger.startsWithS37Z "s38AA_2" == false

-- Axiom checks for every public theorem
#print axioms HKLaw.PropertyImmigLedger.fine_block_counts
#print axioms HKLaw.PropertyImmigLedger.fine_adjacent_blocks_clean
#print axioms HKLaw.PropertyImmigLedger.fine_global_chapter_counts
#print axioms HKLaw.PropertyImmigLedger.fine_metadata_and_uniqueness
#print axioms HKLaw.PropertyImmigLedger.cap115_disjoint_from_appeal_scope
#print axioms HKLaw.PropertyImmigLedger.fine_row_in_source_block
#print axioms HKLaw.PropertyImmigLedger.fine_schedule8_sound
#print axioms HKLaw.PropertyImmigLedger.fine_level_histograms_and_totals
#print axioms HKLaw.PropertyImmigLedger.cap344_level_and_hkd_bounds
#print axioms HKLaw.PropertyImmigLedger.cap115_level_and_hkd_bounds
#print axioms HKLaw.PropertyImmigLedger.cap344_single_level1_witness
#print axioms HKLaw.PropertyImmigLedger.fine_cue_partitions
#print axioms HKLaw.PropertyImmigLedger.fine_cue_level_matrices
#print axioms HKLaw.PropertyImmigLedger.cap115_context_classification
#print axioms HKLaw.PropertyImmigLedger.fine_no_prescription_cues
#print axioms HKLaw.PropertyImmigLedger.fine_flag_token_dictionary_and_counts
#print axioms HKLaw.PropertyImmigLedger.fine_flag_combo_partitions
#print axioms HKLaw.PropertyImmigLedger.fine_flag_structural_invariants
#print axioms HKLaw.PropertyImmigLedger.findFineBySource_sound
#print axioms HKLaw.PropertyImmigLedger.findFineByKey_sound
#print axioms HKLaw.PropertyImmigLedger.findFineByKey_complete
#print axioms HKLaw.PropertyImmigLedger.findFineBySource_none_iff
#print axioms HKLaw.PropertyImmigLedger.cap219_and_cap347_no_snapshot_fines
#print axioms HKLaw.PropertyImmigLedger.appointed_days_headings_exact
#print axioms HKLaw.PropertyImmigLedger.appointed_days_headings_valid
#print axioms HKLaw.PropertyImmigLedger.appointed_days_rules_exact
#print axioms HKLaw.PropertyImmigLedger.appointed_days_total_entries
#print axioms HKLaw.PropertyImmigLedger.appointed_days_no_external_targets
#print axioms HKLaw.PropertyImmigLedger.appointed_days_rules_valid
#print axioms HKLaw.PropertyImmigLedger.appointed_days_rules_metadata_and_uniqueness
#print axioms HKLaw.PropertyImmigLedger.cap219_route_anchor_and_location_summary
#print axioms HKLaw.PropertyImmigLedger.cap347_rule_summary
#print axioms HKLaw.PropertyImmigLedger.findRuleByProvision_sound
#print axioms HKLaw.PropertyImmigLedger.findRuleByProvision_complete
#print axioms HKLaw.PropertyImmigLedger.comparison_boundary_examples
