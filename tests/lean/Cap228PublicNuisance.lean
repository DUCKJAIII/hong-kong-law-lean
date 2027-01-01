import HKLaw

/-! Smoke checks, boundary/unknown counterexamples and axiom verification for
`HKLaw.Cap228PublicNuisance`. -/
open HKLaw.Cap228PublicNuisance

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

-- Anchor count & penalty specs
example : anchoredPenalties.length = 6 := by decide +kernel
example : penaltyS4A.mode = .fineOrImprisonment := by decide
example : penaltyS4B2.hkd = 50000 ∧ penaltyS4D2.hkd = 50000 := by decide

-- s. 4A: trigger, lawful excuse, unknown, s. 35 shield
private def base4A : Obstruction4AFacts := {
  setsOutOrLeavesOrCauses := some true
  obstructsInconveniencesOrEndangers := some true
  personOrVehicleInPublicPlace := some true
  hasLawfulAuthorityOrExcuse := some false
  s35LawfulAuthority := some false
}
example : eval4A base4A = some true := by decide
example : eval4A { base4A with hasLawfulAuthorityOrExcuse := some true } = some false := by decide
example : eval4A { base4A with hasLawfulAuthorityOrExcuse := none } = none := by decide
example : eval4A { base4A with s35LawfulAuthority := some true } = some false := by decide
example : eval4A { base4A with personOrVehicleInPublicPlace := some false } = some false := by decide

-- s. 4B(1)–(3): passive incident core vs dropper actor, contractor aggravated, disjunctive defence
private def incident4B : DroppedObjectIncidentFacts := {
  droppedOrAllowedToFall := some true
  fromBuilding := some true
  dangerOrInjuryInOrNearPublicPlace := some true
  s35LawfulAuthority := some false
}
private def dropper4B1 : DroppedObject4B1Facts := {
  incident := incident4B
  isDropperOrAllower := some true
}
private def site4B : DroppedObject4B2Facts := {
  incident := incident4B
  inCourseOfConstructionRepairOrDecoration := some true
  actor := some .principalContractorOnSite
}
example : eval4BIncident incident4B = some true := by decide
example : eval4B1 dropper4B1 = some true := by decide
example : eval4B1 { dropper4B1 with isDropperOrAllower := some false } = some false := by decide
example : eval4B2 site4B ⟨some false, some false⟩ ⟨false, false⟩ = some true := by decide
example : eval4B2 site4B ⟨some false, some false⟩ ⟨true, true⟩ = some true := by decide
example : eval4B2 site4B ⟨some true, some false⟩ ⟨false, false⟩ = some false := by decide
example : eval4B2 site4B ⟨some false, some true⟩ ⟨false, false⟩ = some false := by decide
example : eval4B2 site4B ⟨none, some false⟩ ⟨false, false⟩ = none := by decide
example : eval4B2 { site4B with actor := some .neither } ⟨some false, some false⟩ ⟨false, false⟩ =
    some false := by decide
example : eval4B2 { site4B with inCourseOfConstructionRepairOrDecoration := some false }
    ⟨some false, some false⟩ ⟨false, false⟩ = some false := by decide

-- s. 4D(1)–(4): vessel vs public-body tidal land, conjunctive defence, sewage exclusion
private def marineBase : MarineLitter4D1Facts := {
  depositsOrCausesOrPermits := some true
  intoWatersOfHK := some false
  likelySweptByTideIntoWatersOfHK := some true
  placeManagedByPublicOfficerOrBody := some false
  hasLawfulAuthorityOrExcuse := some false
  sewageDischargeUsualCourse := some false
  s35LawfulAuthority := some false
}
example : eval4D1 marineBase = some true := by decide
example : eval4D1 { marineBase with placeManagedByPublicOfficerOrBody := some true } =
    some false := by decide
example : eval4D1 { marineBase with intoWatersOfHK := some true
                                    placeManagedByPublicOfficerOrBody := some true } =
    some true := by decide
example : eval4D1 { marineBase with sewageDischargeUsualCourse := some true } =
    some false := by decide
example : eval4D2 marineBase (.vessel (some true) (some true)) ⟨some false, some false⟩ ⟨true, true⟩ =
    some true := by decide
example : eval4D2 marineBase (.vessel (some true) (some false)) ⟨some false, some false⟩ ⟨false, false⟩ =
    some false := by decide
example : eval4D2 marineBase (.vessel (some true) none) ⟨some false, some false⟩ ⟨false, false⟩ =
    none := by decide
example : eval4D2 marineBase (.vessel (some true) (some true)) ⟨some true, some false⟩ ⟨false, false⟩ =
    some true := by decide
example : eval4D2 marineBase (.vessel (some true) (some true)) ⟨some true, some true⟩ ⟨false, false⟩ =
    some false := by decide
example : eval4D2 marineBase (.vessel (some true) (some true)) ⟨some true, none⟩ ⟨false, false⟩ =
    none := by decide
example : eval4D2 marineBase (.placeOrPremises (some true) (some true) (some true))
    ⟨some false, some false⟩ ⟨false, false⟩ = some false := by decide
example : eval4D2 marineBase (.placeOrPremises (some false) (some true) (some false))
    ⟨some false, some false⟩ ⟨false, false⟩ = some false := by decide

-- s. 4E(1)–(9): written director auth, warship, dwelling warrant, purported compliance
private def authFEHD : Auth4E1 := ⟨some .foodAndEnvHygiene, some true, some true⟩
private def authMarine : Auth4E1 := ⟨some .marine, some true, some true⟩
private def authOther : Auth4E1 := ⟨some .other, some true, some true⟩
private def noWarrant : Warrant4E5 := ⟨some false, some false, some false, some false⟩
private def validWarrant : Warrant4E5 := ⟨some true, some true, some true, some true⟩
example : authorized4E1 authOther = some false := by decide
example : entryPermitted4E3 authOther (some true) .nonDwellingPlaceOrPremises =
    some false := by decide
example : entryPermitted4E3 authFEHD (some true) (.nonDwellingVessel (some false)) =
    some true := by decide
example : entryPermitted4E3 authMarine (some true) (.nonDwellingVessel (some true)) =
    some false := by decide
example : entryPermitted4E3 authFEHD (some true) (.dwellingVessel (some false) noWarrant) =
    some false := by decide
example : entryPermitted4E3 authFEHD (some true) (.dwellingVessel (some false) validWarrant) =
    some true := by decide
example : entryPermitted4E3 authFEHD (some false) (.dwellingVessel (some false) validWarrant) =
    some true := by decide
example : entryPermitted4E3 authFEHD none (.solelyDwellingPremises (some false) validWarrant) =
    some true := by decide
example : entryPermitted4E3 ⟨some .marine, some false, some true⟩ (some true)
    .nonDwellingPlaceOrPremises = some false := by decide
example : entryPermitted4E3 authFEHD (some true) (.solelyDwellingPremises none noWarrant) =
    none := by decide
-- Officer with permission to enter who actually entered vs stayed outside
example : requirement4E6Valid authFEHD (some true) .nonDwellingPlaceOrPremises
    (some true) (some true) = some true := by decide
example : requirement4E6Valid authFEHD (some true) .nonDwellingPlaceOrPremises
    (some false) (some true) = some false := by decide
example : requirement4E6Valid authFEHD (some true) .nonDwellingPlaceOrPremises
    none (some true) = none := by decide
example : productionDuty4E7 (some true) (some true) = some true := by decide
example : productionDuty4E8 (some true) (some false) = some false := by decide

private def base4E9 : Offence4E9Facts := {
  validRequirementUnder2Or6 := some true
  gaveNameAndAddress := some true
  metOtherNonInspectionRequirements := some true
  failsToPermitIdInspection := some false
  hasReasonableExcuseForRefusingInspection := some false
  inPurportedCompliance := some true
  producesMateriallyFalseDoc := some false
  knowsDocFalse := some false
  recklessAsToTruth := some false
  producesDocWithIntentToMislead := some false
  s35LawfulAuthority := some false
}
example : eval4E9 base4E9 = some false := by decide
example : eval4E9 { base4E9 with gaveNameAndAddress := some false
                                 hasReasonableExcuseForRefusingInspection := some true } =
    some true := by decide
-- Gives name and address, meets every other requirement, refuses ID inspection with reasonable excuse -> some false
example : eval4E9 { base4E9 with gaveNameAndAddress := some true
                                 metOtherNonInspectionRequirements := some true
                                 failsToPermitIdInspection := some true
                                 hasReasonableExcuseForRefusingInspection := some true } =
    some false := by decide
example : eval4E9 { base4E9 with producesMateriallyFalseDoc := some true
                                 recklessAsToTruth := some true } =
    some true := by decide
example : eval4E9 { base4E9 with producesDocWithIntentToMislead := some true } =
    some true := by decide
example : eval4E9 { base4E9 with inPurportedCompliance := some false
                                 producesDocWithIntentToMislead := some true } =
    some false := by decide
example : eval4E9 { base4E9 with inPurportedCompliance := none
                                 producesMateriallyFalseDoc := some true
                                 knowsDocFalse := some true } =
    none := by decide
example : eval4E9 { base4E9 with failsToPermitIdInspection := some true
                                 hasReasonableExcuseForRefusingInspection := none } =
    none := by decide

-- s. 31 occupier liability and s. 34 no double punishment
private def base31 : Occupier31Facts := {
  offenceKind := .s4A
  offenceCommitted := some true
  atOnOrFromPremises := some true
  personInActualOccupation := some true
  actualOffenderFirstConvicted := some false
  dwellingHouseLetInFlats := some true
  personIsOccupierOfOffendingFlat := some true
  s35LawfulAuthority := some false
}
example : eval31 base31 = some true := by decide
example : eval31 { base31 with actualOffenderFirstConvicted := some true } = some false := by decide
example : eval31 { base31 with personIsOccupierOfOffendingFlat := some false } =
    some false := by decide
example : eval31 { base31 with dwellingHouseLetInFlats := none
                               personIsOccupierOfOffendingFlat := some false } =
    none := by decide
example : eval31 { base31 with offenceKind := .other "s4D" } = some false := by decide
example : (eval31For4A base4A (some true) (some true) (some false) (some false) none).1 =
    some true := by decide
example : punishmentPermitted34 (some true) = some false := by decide
example : compensationActionPermitted34 (some true) (some false) = some true := by decide
example : compensationActionPermitted34 (some true) (some true) = some false := by decide

-- Exact axiom audit for every exported theorem
#print axioms HKLaw.Cap228PublicNuisance.neg_mono
#print axioms HKLaw.Cap228PublicNuisance.conj_false_left
#print axioms HKLaw.Cap228PublicNuisance.conj_false_right
#print axioms HKLaw.Cap228PublicNuisance.disj_true_left
#print axioms HKLaw.Cap228PublicNuisance.disj_true_right
#print axioms HKLaw.Cap228PublicNuisance.unlessTrue_false_left
#print axioms HKLaw.Cap228PublicNuisance.unlessTrue_true_right
#print axioms HKLaw.Cap228PublicNuisance.conj_mono
#print axioms HKLaw.Cap228PublicNuisance.disj_mono
#print axioms HKLaw.Cap228PublicNuisance.unlessTrue_mono
#print axioms HKLaw.Cap228PublicNuisance.conj_eq_some_true_iff
#print axioms HKLaw.Cap228PublicNuisance.disj_eq_some_true_iff
#print axioms HKLaw.Cap228PublicNuisance.neg_eq_some_true_iff
#print axioms HKLaw.Cap228PublicNuisance.neg_eq_some_false_iff
#print axioms HKLaw.Cap228PublicNuisance.unlessTrue_eq_some_true_iff
#print axioms HKLaw.Cap228PublicNuisance.cap228_six_fine_rows_anchored
#print axioms HKLaw.Cap228PublicNuisance.s4B2_strictly_higher_penalty_than_s4B1
#print axioms HKLaw.Cap228PublicNuisance.s4D2_strictly_higher_penalty_than_s4D1
#print axioms HKLaw.Cap228PublicNuisance.s35_shield_blocks_liability
#print axioms HKLaw.Cap228PublicNuisance.s35_unknown_preserves_uncertainty
#print axioms HKLaw.Cap228PublicNuisance.s34_no_double_punishment
#print axioms HKLaw.Cap228PublicNuisance.eval4A_eq_true_iff
#print axioms HKLaw.Cap228PublicNuisance.eval4A_lawful_excuse_or_s35_bars
#print axioms HKLaw.Cap228PublicNuisance.eval4A_mono
#print axioms HKLaw.Cap228PublicNuisance.penalty4A_is_alternative_mode
#print axioms HKLaw.Cap228PublicNuisance.eval4B1_eq_true_iff
#print axioms HKLaw.Cap228PublicNuisance.eval4B2_eq_true_iff
#print axioms HKLaw.Cap228PublicNuisance.s4B2_requires_s4B1_core
#print axioms HKLaw.Cap228PublicNuisance.s4B2_independent_of_dropper_actor
#print axioms HKLaw.Cap228PublicNuisance.s4B3_non_defences_irrelevant
#print axioms HKLaw.Cap228PublicNuisance.s4B3_either_limb_suffices
#print axioms HKLaw.Cap228PublicNuisance.eval4BIncident_mono
#print axioms HKLaw.Cap228PublicNuisance.eval4B1_mono
#print axioms HKLaw.Cap228PublicNuisance.eval4B2_mono
#print axioms HKLaw.Cap228PublicNuisance.eval4D1_eq_true_iff
#print axioms HKLaw.Cap228PublicNuisance.s4D4_sewage_excludes_both
#print axioms HKLaw.Cap228PublicNuisance.s4D1_tidal_public_body_excluded
#print axioms HKLaw.Cap228PublicNuisance.s4D2_place_public_body_excluded
#print axioms HKLaw.Cap228PublicNuisance.s4D2_requires_committed_from_source
#print axioms HKLaw.Cap228PublicNuisance.s4D2_requires_s4D1
#print axioms HKLaw.Cap228PublicNuisance.s4D3_non_defences_irrelevant
#print axioms HKLaw.Cap228PublicNuisance.s4D3_single_limb_insufficient
#print axioms HKLaw.Cap228PublicNuisance.s4D3_strictly_stronger_than_s4B3
#print axioms HKLaw.Cap228PublicNuisance.eval4D1_mono
#print axioms HKLaw.Cap228PublicNuisance.eval4D2_mono
#print axioms HKLaw.Cap228PublicNuisance.s4E3_warship_never_boardable
#print axioms HKLaw.Cap228PublicNuisance.s4E4_dwelling_vessel_blocked_without_perm_or_warrant
#print axioms HKLaw.Cap228PublicNuisance.s4E4_dwelling_premises_blocked_without_perm_or_warrant
#print axioms HKLaw.Cap228PublicNuisance.s4E5_warrant_authorizes_without_officer_suspicion
#print axioms HKLaw.Cap228PublicNuisance.s4E1_requires_written_director_auth
#print axioms HKLaw.Cap228PublicNuisance.s4E1_other_director_rejected
#print axioms HKLaw.Cap228PublicNuisance.s4E9_requires_valid_requirement
#print axioms HKLaw.Cap228PublicNuisance.s4E9_intent_to_mislead_independent_of_material_falsity
#print axioms HKLaw.Cap228PublicNuisance.s4E9C_requires_purported_compliance
#print axioms HKLaw.Cap228PublicNuisance.s4E9_reasonable_excuse_clears_limb_b_only
#print axioms HKLaw.Cap228PublicNuisance.eval4E9_mono
#print axioms HKLaw.Cap228PublicNuisance.s31_only_s4_1_s4_14_s4A
#print axioms HKLaw.Cap228PublicNuisance.s31_excludes_s4B_and_s4D
#print axioms HKLaw.Cap228PublicNuisance.s31_first_conviction_preempts_occupier
#print axioms HKLaw.Cap228PublicNuisance.s31_flat_proviso_protects_non_flat_occupier
#print axioms HKLaw.Cap228PublicNuisance.eval31_mono
#print axioms HKLaw.Cap228PublicNuisance.s4E6_requires_actual_boarding_or_entry
