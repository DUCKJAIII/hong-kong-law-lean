import HKLaw.CorporateWithheld

/-! Smoke checks and axiom verification for `HKLaw.CorporateWithheld`. -/
open HKLaw

set_option maxRecDepth 8192
set_option maxHeartbeats 12000000

example : CorporateWithheld.withheld.length = 148 := by decide +kernel
example : CorporateBreach.rules.length + CorporateWithheld.withheld.length = 200 := by decide +kernel
example : CorporateWithheld.classifyPair .match .match = .paired := by decide
example : CorporateWithheld.classifyPair .qualification .absent = .requiresManualReading := by decide
example : CorporateWithheld.classifyPair .wording .wording = .requiresManualReading := by decide
example : CorporateWithheld.classifyPair .absent .structure = .requiresManualReading := by decide
example : CorporateWithheld.classifyOutcome
    (CorporateBreach.assess? CorporateBreach.rules "s107_6" "s107_2" (some true) .company) = .triggered := by
  decide +kernel
example : CorporateWithheld.classifyOutcome
    (CorporateBreach.assess? CorporateBreach.rules "s107_6" "s107_2" (some false) .company) = .conditionsFalse := by
  decide +kernel
example : CorporateWithheld.classifyOutcome
    (CorporateBreach.assess? CorporateBreach.rules "s107_6" "s107_2" none .company) = .missingFacts := by
  decide +kernel
example : CorporateWithheld.classifyOutcome
    (CorporateBreach.assess? CorporateBreach.rules "s435_3" "s435_1" (some false) .company) = .unlinkedOrWithheld := by
  decide +kernel
example : CorporateBreach.assess? CorporateBreach.rules "s445_5" "s445_1" (some true) .company = none := by
  decide +kernel
example : CorporateBreach.assess? CorporateBreach.rules "s445_6" "s445_1" (some true) .company = none := by
  decide +kernel
example : CorporateBreach.assess? CorporateBreach.rules "s655_6" "s655_1" (some true) .company = none := by
  decide +kernel

#print axioms HKLaw.CorporateWithheld.withheld_count_and_nodup
#print axioms HKLaw.CorporateWithheld.candidate_key_partition
#print axioms HKLaw.CorporateWithheld.withheld_disjoint_from_rules
#print axioms HKLaw.CorporateWithheld.withheld_never_assessed
#print axioms HKLaw.CorporateWithheld.withheld_not_both_match
#print axioms HKLaw.CorporateWithheld.classifyPair_eq_paired_iff
#print axioms HKLaw.CorporateWithheld.withheld_all_manual_reading
#print axioms HKLaw.CorporateWithheld.assessment_outcome_witnesses
#print axioms HKLaw.CorporateWithheld.withheld_never_conditions_false
#print axioms HKLaw.CorporateWithheld.no_single_language_screen_decides
#print axioms HKLaw.CorporateWithheld.screen_tallies_match_json
#print axioms HKLaw.CorporateWithheld.language_candidate_counts
#print axioms HKLaw.CorporateWithheld.absent_and_asymmetric_witnesses
#print axioms HKLaw.CorporateWithheld.matched_summary_matches_json
