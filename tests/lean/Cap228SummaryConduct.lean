import HKLaw.Cap228SummaryConduct

/-! Smoke checks and kernel dependency verification for `HKLaw.Cap228SummaryConduct`. -/
open HKLaw.Cap228SummaryConduct

-- s. 12A objectionable performance and conviction-independent forfeiture.
example : s12AOffenceOutcome (some true) (some true) (some true) (some false) (some false) =
    .engaged := by decide
example : s12AForfeitureOrderPermitted (some true) (some true) (some true) (some false) =
    some true := by decide

-- Repeat-conviction tiers across s. 16A, s. 26A, and custodial-only s. 26B.
example : s16APenalty 1 = some ⟨some 1, some 2000, 0⟩ := by decide
example : s16APenalty 2 = some ⟨some 1, some 2000, 3⟩ := by decide
example : s26APenalty 2 = some ⟨some 1, some 2000, 1⟩ := by decide
example : s26APenalty 3 = some ⟨some 1, some 2000, 12⟩ := by decide
example : s26BPenalty 2 = some ⟨none, none, 3⟩ := by decide
example : s26BPenalty 3 = some ⟨none, none, 18⟩ := by decide

-- s. 20(a)-(c) message vs persistent telephone call limbs.
example : s20Outcome ⟨some true, some false, some true, some true, some true,
    some false, some false, some false⟩ = .engaged := by decide
example : s20Outcome ⟨some true, some false, some true, some false, some true,
    some false, some false, some false⟩ = .outside := by decide
example : s20Outcome ⟨some false, some false, some false, some false, some true,
    some true, some false, some false⟩ = .engaged := by decide
example : s20Outcome ⟨some false, some false, some false, some false, some true,
    some true, some true, some false⟩ = .outside := by decide

-- s. 21 performer consent proviso and s. 24 unexplained police equipment possession.
example : s21UniformOutcome .hkPoliceForce (some true) (some false)
    (some false) (some false) (some false) = .engaged := by decide
example : s21UniformOutcome .hkPoliceForce (some true) (some false)
    (some true) (some true) (some false) = .excluded := by decide
example : s24PoliceArticleOutcome (some false) (some true) (some false) (some false) =
    .engaged := by decide
example : s24PoliceArticleOutcome (some true) (some true) (some false) (some false) =
    .outside := by decide

-- s. 28 drunkenness gradations, s. 29 naval smoking exemptions, and s. 34 bars.
example : s28_3NonMotorVehicleOrHorseOutcome (some true) (some true) (some false)
    (some true) (some false) = .engaged := by decide
example : s28_3NonMotorVehicleOrHorseOutcome (some true) (some true) (some true)
    (some true) (some false) = .outside := by decide
example : s28_5DrunkWithFirearmOutcome (some true) (some false) (some true)
    (some false) (some false) = .outside := by decide
example : s28_5DrunkWithFirearmOutcome (some true) (some false) (some true)
    (some true) (some false) = .engaged := by decide
example : s29SmokingOutcome (some true) (.vesselInNavalDockOrAlongsideNavalPremises (some true))
    (some false) (some false) = .excluded := by decide
example : s29SmokingOutcome (some true) .ordnanceMagazineOrMilitaryWorkshop
    (some false) (some false) = .engaged := by decide
example : s34IndictmentSaved (some true) = some false := by decide
example : s34CivilActionSaved (some false) = some true := by decide

#print axioms s12A_reward_irrelevant
#print axioms s12A_forfeiture_independent_of_conviction
#print axioms s26B_has_no_monetary_fine_in_any_tier
#print axioms s20b_honest_belief_not_false_fails_limbB
#print axioms s20c_reasonable_cause_bars_limbC
#print axioms s21_performer_with_commissioner_consent_never_engaged
#print axioms s28_3_motor_vehicle_outside
#print axioms s29_pla_navy_member_never_engaged
#print axioms s29_naval_residence_outside
#print axioms cap228_modeled_finedata_and_registry_verified
