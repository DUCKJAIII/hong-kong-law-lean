import HKLaw.Cap139BTradingBreeding

/-! Smoke checks and kernel dependency verification for `HKLaw.Cap139BTradingBreeding`. -/
open HKLaw.Cap139BTradingBreeding

-- Species exclusions under reg. 3 and trader/breeder split under reg. 2.
example : reg3Applies .swine = false := by decide
example : reg3Applies .poultry = false := by decide
example : reg3Applies .quail = true := by decide
example : isDogBreeder (some true) (some true) = some true := by decide
example : isAnimalTrader (some true) (some false) (some false) = some true := by decide
example : isAnimalTrader (some true) (some false) (some true) = some false := by decide
example : isAnimalTrader (some true) none (some false) = none := by decide

-- Licence grant gates across regs. 5, 5B, 5C, 5D, 5E, 5F.
example : canGrantLicence .dogBreederCatA (.individual 25 0 (some true)) 0 4 (some true) (some true) =
    some true := by decide
example : canGrantLicence .dogBreederCatA (.individual 25 0 (some true)) 0 5 (some true) (some true) =
    some false := by decide
example : canGrantLicence .dogBreederCatA (.individual 25 1 (some true)) 0 3 (some true) (some true) =
    some false := by decide
example : canGrantLicence .dogBreederCatA (.individual 17 0 (some true)) 0 2 (some true) (some true) =
    some false := by decide
example : canGrantLicence .dogBreederCatB
    (.bodyCorporateOrPartnership (some true) (some true) (some true)) 0 12 (some true) (some true) =
    some true := by decide
example : canGrantLicence .dogBreederCatB
    (.bodyCorporateOrPartnership (some true) (some true) none) 0 12 (some true) (some true) =
    none := by decide
example : canApproveSubstituteRep (some true) (some true) = some true := by decide
example : canApproveSubstituteRep (some true) (some false) = some false := by decide

-- reg. 4AAB breeding female dog cap and reg. 5G(2) cancellation hearing gate.
example : reg4AABExcessBreedingDogs (some true) 5 4 = .engaged := by decide
example : reg4AABExcessBreedingDogs (some true) 4 4 = .outside := by decide
example : canCancelLicence ⟨false, some true, some false, some false, some false⟩ = some false := by decide
example : canCancelLicence ⟨true, some false, some true, some false, some true⟩ = some true := by decide

-- reg. 5H one-off permit 2-in-4-year cap with surrendered permits excluded.
example : canGrantOneOffPermit (some false) true 22 4 false
    [⟨true, false⟩, ⟨false, true⟩] (some true) = some true := by decide
example : canGrantOneOffPermit (some false) true 22 4 false
    [⟨true, false⟩, ⟨false, false⟩] (some true) = some false := by decide
example : canGrantOneOffPermit (some false) true 22 4 true
    [⟨true, false⟩, ⟨false, false⟩] (some true) = some true := by decide
example : canGrantOneOffPermit (some true) true 22 6 false [] (some true) = some false := by decide
example : canGrantOneOffPermit (some false) true 22 3 false [] (some true) = some false := by decide

-- Offences and reg. 4B(3)-(4) evidential defence.
example : reg4BUnder16DogSale (some true) (some 15) ⟨some false, some false⟩ = .engaged := by decide
example : reg4BUnder16DogSale (some true) (some 15) ⟨some true, some false⟩ = .excluded := by decide
example : reg4BUnder16DogSale (some true) (some 15) ⟨some true, some true⟩ = .engaged := by decide
example : reg4BUnder16DogSale (some true) (some 15) ⟨some true, none⟩ = .unknown := by decide
example : reg4AQuailWithOtherBird (some true) (some true) (some true) (some true) = .engaged := by decide
example : reg7PostGrantMaterialAlteration (some true) (some true) (some true) (some true) (some false) =
    .engaged := by decide
example : reg7PostGrantMaterialAlteration (some true) (some true) (some true) (some true) (some true) =
    .excluded := by decide
example : reg11Hawking (some true) .otherBird = .engaged := by decide
example : reg11Hawking (some true) .poultry = .outside := by decide
example : reg12UnweanedSale (some true) (some true) .otherAnimal = .engaged := by decide
example : reg12UnweanedSale (some true) (some true) .swine = .outside := by decide

#print axioms excluded_livestock_and_poultry_outside
#print axioms covered_animals_and_birds_inside
#print axioms dog_breeder_excluded_from_animal_trader
#print axioms pet_or_offspring_excluded_from_animal_trader
#print axioms second_premises_licence_barred
#print axioms catA_rejects_corporate_or_partnership
#print axioms catA_rejects_over_four_female_dogs
#print axioms catA_rejects_second_catA_licence
#print axioms under18_individual_ineligible
#print axioms reg4AAB_within_limit_outside
#print axioms cancel_barred_without_hearing
#print axioms cancel_unknown_when_hearing_unknown
#print axioms used_permit_not_valid
#print axioms expired_six_month_permit_not_valid
#print axioms surrendered_permit_excluded_from_count
#print axioms third_nonsurrendered_permit_barred
#print axioms reg4B_buyer_16_or_older_outside
#print axioms reg4B_unresolved_prosecution_disproof_stays_unknown
#print axioms level6_and_level5_amounts_verified
#print axioms cap139B_finedata_ledger_verified
#print axioms cap139B_registry_and_authority_verified
