import HKLaw.LegislativeLifecycle

/-! Smoke checks and axiom verification for `HKLaw.LegislativeLifecycle`. -/
open HKLaw

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

example : LegislativeLifecycle.timelyVacancySelection53_2 .vacant true 6 = true := by decide
example : LegislativeLifecycle.timelyVacancySelection53_2 .shortInability true 2 = false := by decide
example : LegislativeLifecycle.mayApproveUnilateralShortTerm51_2 ⟨true, false, true, true, true, true, 500, 500⟩ = true := by decide
example : LegislativeLifecycle.mayApproveUnilateralShortTerm51_2 ⟨true, true, true, true, true, true, 500, 500⟩ = false := by decide
example : LegislativeLifecycle.mayApproveUnilateralShortTerm51_2 ⟨true, false, true, false, true, true, 500, 500⟩ = false := by decide
example : LegislativeLifecycle.mayApproveUnilateralShortTerm51_2 ⟨true, false, true, true, true, false, 500, 500⟩ = false := by decide
example : LegislativeLifecycle.legcoTermYears69 0 = none := by decide
example : LegislativeLifecycle.legcoTermYears69 1 = some 2 := by decide
example : LegislativeLifecycle.legcoTermYears69 2 = some 4 := by decide
example : LegislativeLifecycle.timelyReconstitution70 true true 3 = true := by decide
example : LegislativeLifecycle.timelyReconstitution70 true true 4 = false := by decide
example : LegislativeLifecycle.billArt76ConditionsMet true true false = false := by decide
example : LegislativeLifecycle.billArt76ConditionsMet true true true = true := by decide
example : LegislativeLifecycle.billTakesEffect76 true true true false = false := by decide
example : LegislativeLifecycle.billTakesEffect76 true true true true = true := by decide
example : LegislativeLifecycle.presidentMustDeclare79 ⟨false, false, 0, false, false, false, true, false, false, false, false, 90, 0, 0, false, 0, 0⟩ = false := by decide
example : LegislativeLifecycle.presidentMustDeclare79 ⟨false, false, 0, false, false, false, true, true, false, false, false, 90, 0, 0, false, 0, 0⟩ = true := by decide
#print axioms HKLaw.LegislativeLifecycle.citation_53_45_recorded_as_procedure
#print axioms HKLaw.LegislativeLifecycle.third_consecutive_ce_term_barred46
#print axioms HKLaw.LegislativeLifecycle.consecutive_cap_boundaries46
#print axioms HKLaw.LegislativeLifecycle.vacancy_selection_requires_vacancy_and_art45
#print axioms HKLaw.LegislativeLifecycle.vacancy_window_exceeded53_2
#print axioms HKLaw.LegislativeLifecycle.two_routes_in_51_are_mutually_exclusive
#print axioms HKLaw.LegislativeLifecycle.no_unilateral_short_term_when_already_approved51
#print axioms HKLaw.LegislativeLifecycle.no_unilateral_short_term_without_dissolution51
#print axioms HKLaw.LegislativeLifecycle.no_unilateral_short_term_unless_dissolution_prevents_approval51
#print axioms HKLaw.LegislativeLifecycle.no_unilateral_short_term_without_prior_year_basis51
#print axioms HKLaw.LegislativeLifecycle.no_unilateral_short_term_above_prior_year51
#print axioms HKLaw.LegislativeLifecycle.citation_70_68_recorded_as_procedure
#print axioms HKLaw.LegislativeLifecycle.first_term_uniquely_two_years69
#print axioms HKLaw.LegislativeLifecycle.reconstitution_after_three_months_fails70
#print axioms HKLaw.LegislativeLifecycle.art76_conditions_met_without_commencement
#print axioms HKLaw.LegislativeLifecycle.signature_without_promulgation_not_effective76
#print axioms HKLaw.LegislativeLifecycle.repassed_bill_without_signature_not_effective76
#print axioms HKLaw.LegislativeLifecycle.compound_grounds_79_1_4_6_require_both_limbs
#print axioms HKLaw.LegislativeLifecycle.consent_or_valid_reason_blocks_79_2
#print axioms HKLaw.LegislativeLifecycle.non_vote_grounds_need_no_plenary_division79
#print axioms HKLaw.LegislativeLifecycle.grounds_6_and_7_require_two_thirds_present
#print axioms HKLaw.LegislativeLifecycle.no_vote_free_screen_for_79_6_and_7
