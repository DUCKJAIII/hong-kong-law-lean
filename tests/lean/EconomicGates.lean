import HKLaw

/-! Smoke checks and axiom verification for `HKLaw.EconomicGates`. -/
open HKLaw

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

example : EconomicGates.validCurrencyIssue111 true 100 99 .hksarGovernment = false := by decide
example : EconomicGates.validCurrencyIssue111 true 100 100 .hksarGovernment = true := by decide
example : EconomicGates.threePercentRegime121 ⟨.decidedUpon, 19900601, 20470630, false, false, false, false, none, false, false, false, false, false⟩ = false := by decide
example : EconomicGates.recognizedStraddling120 ⟨.decidedUpon, 19900601, 20470630, false, false, false, false, none, false, false, false, false, false⟩ = true := by decide
example : EconomicGates.unchangedRuralRent122 ⟨.decidedUpon, 19980701, 20470630, false, false, true, true, none, false, true, true, true, true⟩ 19980701 = false := by decide
example : EconomicGates.unchangedRuralRent122 ⟨.granted, 19980701, 20470630, false, false, true, true, some 19980701, false, true, true, true, true⟩ 19980701 = true := by decide
example : EconomicGates.unchangedRuralRent122 ⟨.renewed, 19950601, 20470630, false, false, true, true, some 19860701, false, true, true, true, true⟩ 20000101 = true := by decide
example : EconomicGates.chargeableThreePercentAtAssessment121 ⟨.renewed, 19950601, 20470630, false, false, true, true, some 19860701, false, true, true, true, true⟩ 20000101 true = false := by decide
-- Assessment-date boundary for post-1984 small-house grant on 2001-07-01:
-- 2000 assessment and 2001-06-30 (day before grant) remain chargeable; 2001-07-01 (day of grant) is exempt.
example : EconomicGates.unchangedRuralRent122 ⟨.renewed, 19950601, 20470630, false, false, true, true, some 20010701, false, true, true, true, true⟩ 20000101 = false := by decide
example : EconomicGates.chargeableThreePercentAtAssessment121 ⟨.renewed, 19950601, 20470630, false, false, true, true, some 20010701, false, true, true, true, true⟩ 20000101 true = true := by decide
example : EconomicGates.unchangedRuralRent122 ⟨.renewed, 19950601, 20470630, false, false, true, true, some 20010701, false, true, true, true, true⟩ 20010630 = false := by decide
example : EconomicGates.chargeableThreePercentAtAssessment121 ⟨.renewed, 19950601, 20470630, false, false, true, true, some 20010701, false, true, true, true, true⟩ 20010630 true = true := by decide
example : EconomicGates.unchangedRuralRent122 ⟨.renewed, 19950601, 20470630, false, false, true, true, some 20010701, false, true, true, true, true⟩ 20010701 = true := by decide
example : EconomicGates.chargeableThreePercentAtAssessment121 ⟨.renewed, 19950601, 20470630, false, false, true, true, some 20010701, false, true, true, true, true⟩ 20010701 true = false := by decide
example : EconomicGates.postEstablishmentExpiry123 ⟨.renewed, 19900601, 20470630, false, true, false, false, none, false, false, false, false, false⟩ = false := by decide
example : EconomicGates.postEstablishmentExpiry123 ⟨.renewed, 19900601, 20470630, true, false, false, false, none, false, false, false, false, false⟩ = true := by decide
example : EconomicGates.chargeableThreePercentAtAssessment121 ⟨.granted, 19850527, 20470630, false, false, false, false, none, false, false, false, false, false⟩ 20470701 true = false := by decide
example : EconomicGates.hksarMayDesignate134_3 true false ⟨true, true⟩ = false := by decide
example : EconomicGates.hksarMayDesignate134_3 true true ⟨true, true⟩ = true := by decide
example : EconomicGates.hksarMayIssueForeignPermit134_4 true false .hksarForeignNoMainland133 = false := by decide
example : EconomicGates.hksarMayIssueForeignPermit134_4 true true .hksarForeignNoMainland133 = true := by decide
#print axioms HKLaw.EconomicGates.underbacked_issue_barred111
#print axioms HKLaw.EconomicGates.bank_issue_requires_all_four_gates111
#print axioms HKLaw.EconomicGates.regime121_implies_recognition120
#print axioms HKLaw.EconomicGates.decision_to_grant_counts_for_120_not_121
#print axioms HKLaw.EconomicGates.small_house_after_1984_requires_actual_grant122
#print axioms HKLaw.EconomicGates.future_small_house_grant_does_not_exempt122
#print axioms HKLaw.EconomicGates.small_house_grant_assessment_day_boundary122
#print axioms HKLaw.EconomicGates.renewed_small_house_keeps_122_concession
#print axioms HKLaw.EconomicGates.renewal_right_at_expiry_separates_123_from_121
#print axioms HKLaw.EconomicGates.interrupted_or_transferred_holding_ends_122
#print axioms HKLaw.EconomicGates.lease_window_boundaries_120_to_123
#print axioms HKLaw.EconomicGates.foreign_warship_requires_cpg_permission126
#print axioms HKLaw.EconomicGates.commercial_vessel_needs_no_warship_permission126
#print axioms HKLaw.EconomicGates.aviation_citations_132_to_134_recorded
#print axioms HKLaw.EconomicGates.mainland_route_excludes_133_and_134_4
#print axioms HKLaw.EconomicGates.license_vs_designation_and_foreign_permit_boundaries
#print axioms HKLaw.EconomicGates.local_airline_requires_both_limbs
