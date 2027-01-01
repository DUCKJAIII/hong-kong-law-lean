import HKLaw

/-! Smoke checks and axiom verification for `HKLaw.ExternalAffairs`. -/
open HKLaw
open HKLaw.ExternalAffairs

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

-- Art. 151: field, "Hong Kong, China" naming, and counterpart conditions
example : mayActAsHKChina151 ⟨true, true, true⟩ = true := by decide
example : mayActAsHKChina151 ⟨true, false, true⟩ = false := by decide
example : mayActAsHKChina151 ⟨true, true, false⟩ = false := by decide

-- Art. 152: PRC delegation vs other permitted capacity; CPG permission alone is insufficient
example : orgParticipation152 ⟨.stateOnly, true, true, true, true, false, false⟩ =
    .mayParticipateInPRCDelegation := by decide
example : orgParticipation152 ⟨.stateOnly, true, true, true, false, true, false⟩ =
    .outsideRoute := by decide
example : orgParticipation152 ⟨.stateOnly, true, true, true, false, true, true⟩ =
    .mayAttendInOtherPermittedCapacity := by decide
example : orgParticipation152 ⟨.stateOnly, false, true, true, true, true, true⟩ =
    .outsideRoute := by decide
example : orgParticipation152 ⟨.stateOnly, true, false, true, true, true, true⟩ =
    .outsideRoute := by decide

-- Art. 154 & Cap. 539 s. 3(2): separate issuer authorization from applicant eligibility (valid PIC)
example : issuerAuthorized154 ⟨true, true⟩ = true := by decide
example : applicantEligible539_3_2 ⟨true, true, false⟩ = false := by decide
example : applicantEligible539_3_2 ⟨true, true, true⟩ = true := by decide
example : mayIssuePassport154 ⟨false, true⟩ ⟨true, true, true⟩ = false := by decide
example : mayIssuePassport154 ⟨true, true⟩ ⟨true, true, true⟩ = true := by decide

-- Art. 155: either CPG assistance or CPG authorization suffices
example : mayConcludeVisaAbolition155 true false true = true := by decide
example : mayConcludeVisaAbolition155 false true true = true := by decide

-- Art. 157: new vs existing missions, and unrecognized vs no formal diplomatic relations
example : screenMission157 .formalDiplomaticRelations (.establishNewOfficialOrSemiOfficial false) =
    .requiresCPGApproval := by decide
example : screenMission157 .formalDiplomaticRelations (.existingOfficialMission .notPermitted) =
    .existingMissionMaintained := by decide
example : screenMission157 .noFormalDiplomaticRelations (.existingOfficialMission .changedToSemiOfficial) =
    .existingChangedToSemiOfficial := by decide
example : screenMission157 .unrecognizedByPRC (.establishNewOfficialOrSemiOfficial true) =
    .restrictedToNonGovernmentalOnly := by decide
example : screenMission157 .unrecognizedByPRC .establishNonGovernmentalInstitution =
    .nonGovernmentalInstitutionPermitted := by decide

#print axioms HKLaw.ExternalAffairs.art151_requires_field_name_and_counterpart
#print axioms HKLaw.ExternalAffairs.org152_state_only_routes_distinguished
#print axioms HKLaw.ExternalAffairs.agreement153_views_required_for_extension
#print axioms HKLaw.ExternalAffairs.passport154_separates_authority_and_valid_pic
#print axioms HKLaw.ExternalAffairs.visa155_assistance_or_authorization
#print axioms HKLaw.ExternalAffairs.consular157_distinguishes_new_existing_and_recognition
