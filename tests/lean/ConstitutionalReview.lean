import HKLaw.ConstitutionalReview

/-! Smoke checks and axiom verification for `HKLaw.ConstitutionalReview`. -/
open HKLaw

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

example : ConstitutionalReview.operativeForEvent17 ⟨true, some 5, false, true, true, .returnWholeLaw, false⟩ 10 20 false = true := by decide
example : ConstitutionalReview.operativeForEvent17 ⟨true, some 5, false, true, true, .returnWholeLaw, true⟩ 10 20 false = true := by decide
example : ConstitutionalReview.operativeForEvent17 ⟨true, some 5, false, true, true, .returnWholeLaw, true⟩ 10 20 true = false := by decide
example : ConstitutionalReview.operativeForEvent17 ⟨true, some 5, false, true, true, .returnWholeLaw, false⟩ 10 20 true = true := by decide
example : ConstitutionalReview.operativeForEvent17 ⟨true, some 15, false, true, true, .returnWholeLaw, false⟩ 10 20 false = false := by decide
example : ConstitutionalReview.mustSeekInterpretation158_3 ⟨false, .centralRegionRelationship, .finalUnappealable, true, true⟩ = false := by decide
example : ConstitutionalReview.mustSeekInterpretation158_3 ⟨true, .centralRegionRelationship, .finalUnappealable, true, true⟩ = true := by decide
example : ConstitutionalReview.governingRuleForCase158_3 ⟨true, true, true, false, false⟩ true true = .standingCommitteeReading := by decide
example : ConstitutionalReview.governingRuleForCase158_3 ⟨true, true, true, false, false⟩ true false = .ordinaryCourtAdjudication := by decide
example : ConstitutionalReview.instrumentSurvives160_2 true false = true := by decide
example : ConstitutionalReview.instrumentSurvives160_2 true true = false := by decide
example : ConstitutionalReview.validReturn17_3 ⟨true, some 5, true, true, true, .purportToAmend, false⟩ = false := by decide
example : ConstitutionalReview.screenRestriction39_2 ⟨true, true, false, true, true⟩ = .contravenesParagraph39_1 := by decide
example : ConstitutionalReview.governingRuleForCase158_3 ⟨true, true, true, false, true⟩ true true = .courtPriorOrderProtected := by decide
#print axioms HKLaw.ConstitutionalReview.citation_18_8_recorded_as_scope
#print axioms HKLaw.ConstitutionalReview.declaration1997_blocks_adoption_and_maintenance
#print axioms HKLaw.ConstitutionalReview.discovered_conflict_triggers_160_and_bars_maintenance8
#print axioms HKLaw.ConstitutionalReview.instrumentSurvives160_2_iff
#print axioms HKLaw.ConstitutionalReview.reporting_does_not_affect_entry_into_force
#print axioms HKLaw.ConstitutionalReview.return17_3_requires_local_enactment
#print axioms HKLaw.ConstitutionalReview.standing_committee_cannot_amend17_3
#print axioms HKLaw.ConstitutionalReview.return17_3_immediate_and_non_retroactive_by_default
#print axioms HKLaw.ConstitutionalReview.retroactivity_exception_requires_covered_event17
#print axioms HKLaw.ConstitutionalReview.citation_39_1_recorded_as_constraint
#print axioms HKLaw.ConstitutionalReview.statutory_prescription_alone_insufficient39_2
#print axioms HKLaw.ConstitutionalReview.unrelated_provision_not_governed_by_interpretation158_3
#print axioms HKLaw.ConstitutionalReview.autonomy_topic_never_requires_referral158_2
#print axioms HKLaw.ConstitutionalReview.non_adjudication_appealable_or_non_determinative_needs_no_referral158_3
#print axioms HKLaw.ConstitutionalReview.ng_siu_tung_order_and_party_boundaries
