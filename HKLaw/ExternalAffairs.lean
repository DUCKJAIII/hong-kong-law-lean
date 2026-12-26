import Std

/-!
# External affairs gates in Basic Law Chapter VII · 基本法第七章對外事務門檻

Models selected eligibility and authorization gates in Articles 150–157 of the
Basic Law (`Cap. A101`, 1 July 1997 edition):
https://www.basiclaw.gov.hk/en/basiclaw/chapter7.html
https://www.basiclaw.gov.hk/tc/basiclaw/chapter7.html

All factual characterizations (whether an organization is limited to states,
whether a field is diplomatic/defence vs autonomous economic/cultural, and
whether diplomatic relations exist) are supplied explicitly by the caller.
-/

namespace HKLaw.ExternalAffairs

/-! ## Articles 150–152 · delegations, autonomous fields, and international organizations -/

inductive OrgScope where
  | stateOnly
  | notLimitedToStates
  deriving Repr, DecidableEq

inductive OrgRoute where
  | mayParticipateAsHKChina
  | mayParticipateInCPGDelegation
  | outsideRoute
  deriving Repr, DecidableEq

structure OrgParticipationFacts where
  scope : OrgScope
  relevantToHKSAR : Bool
  inCPGDelegation : Bool
  permittedByCPG : Bool
  deriving Repr, DecidableEq

/-- Under Article 152, state-only international organizations affecting the
HKSAR require participation as members of CPG delegations (or another permitted
form), whereas non-state-only organizations permit participation in the name
"Hong Kong, China". -/
def orgParticipation152 (f : OrgParticipationFacts) : OrgRoute :=
  match f.scope with
  | .notLimitedToStates => .mayParticipateAsHKChina
  | .stateOnly =>
    if f.relevantToHKSAR && (f.inCPGDelegation || f.permittedByCPG)
    then .mayParticipateInCPGDelegation
    else .outsideRoute

theorem org152_state_only_requires_cpg_delegation :
    orgParticipation152 ⟨.stateOnly, true, false, false⟩ = .outsideRoute ∧
    orgParticipation152 ⟨.stateOnly, true, true, false⟩ = .mayParticipateInCPGDelegation ∧
    orgParticipation152 ⟨.stateOnly, true, false, true⟩ = .mayParticipateInCPGDelegation ∧
    orgParticipation152 ⟨.notLimitedToStates, false, false, false⟩ = .mayParticipateAsHKChina := by
  decide

/-! ## Article 153 · application of international agreements -/

structure AgreementFacts where
  prcIsParty : Bool
  appliedBefore1997 : Bool
  hksarViewsSought : Bool
  cpgDecidesToApply : Bool
  deriving Repr, DecidableEq

inductive AgreementOutcome where
  | mayContinueToApply
  | extendedByCPG
  | viewsRequiredBeforeExtension
  | outsidePRCPartyRoute
  deriving Repr, DecidableEq

/-- Under Article 153, PRC-party agreements not previously applied require the
Central People's Government to seek HKSAR views before deciding on extension. -/
def agreementApplication153 (f : AgreementFacts) : AgreementOutcome :=
  if f.appliedBefore1997 && !f.prcIsParty then .mayContinueToApply
  else if !f.prcIsParty then .outsidePRCPartyRoute
  else if !f.hksarViewsSought then .viewsRequiredBeforeExtension
  else if f.cpgDecidesToApply then .extendedByCPG
  else .outsidePRCPartyRoute

theorem agreement153_views_required_for_extension :
    agreementApplication153 ⟨true, false, false, true⟩ = .viewsRequiredBeforeExtension ∧
    agreementApplication153 ⟨true, false, true, true⟩ = .extendedByCPG ∧
    agreementApplication153 ⟨false, true, false, false⟩ = .mayContinueToApply ∧
    agreementApplication153 ⟨false, false, true, true⟩ = .outsidePRCPartyRoute := by
  decide

/-! ## Article 154 · HKSAR passport eligibility -/

structure PassportFacts where
  authorizedByCPG : Bool
  chineseCitizen : Bool
  permanentResident : Bool
  holdsPermanentIdentityCard : Bool
  deriving Repr, DecidableEq

def passportEligible154 (f : PassportFacts) : Bool :=
  f.authorizedByCPG && f.chineseCitizen && f.permanentResident && f.holdsPermanentIdentityCard

theorem passport154_requires_all_three (f : PassportFacts) :
    passportEligible154 f = true ↔
      f.authorizedByCPG = true ∧ f.chineseCitizen = true ∧
      f.permanentResident = true ∧ f.holdsPermanentIdentityCard = true := by
  rcases f with ⟨a, c, p, id⟩
  cases a <;> cases c <;> cases p <;> cases id <;> decide

/-! ## Article 157 · consular and official or semi-official missions -/

inductive StateRelation where
  | formalDiplomaticRelations
  | noFormalDiplomaticRelations
  deriving Repr, DecidableEq

inductive MissionRoute where
  | consularWithCPGApproval
  | permittedOrTemporary
  | unofficialOnly
  | requiresCPGApproval
  deriving Repr, DecidableEq

structure MissionFacts where
  relation : StateRelation
  cpgApproved : Bool
  permittedOrTemporary : Bool
  deriving Repr, DecidableEq

/-- Article 157 separates consular/official missions of states having formal
diplomatic relations with the PRC from those of states without formal relations. -/
def missionEstablishment157 (f : MissionFacts) : MissionRoute :=
  match f.relation with
  | .formalDiplomaticRelations =>
    if f.cpgApproved then .consularWithCPGApproval else .requiresCPGApproval
  | .noFormalDiplomaticRelations =>
    if f.permittedOrTemporary then .permittedOrTemporary else .unofficialOnly

theorem consular157_distinguishes_diplomatic_ties :
    missionEstablishment157 ⟨.formalDiplomaticRelations, true, false⟩ = .consularWithCPGApproval ∧
    missionEstablishment157 ⟨.formalDiplomaticRelations, false, true⟩ = .requiresCPGApproval ∧
    missionEstablishment157 ⟨.noFormalDiplomaticRelations, false, true⟩ = .permittedOrTemporary ∧
    missionEstablishment157 ⟨.noFormalDiplomaticRelations, false, false⟩ = .unofficialOnly := by
  decide

/-! ## Articles 151 and 155 · autonomous fields and mutual visa abolition -/

def mayActAsHKChina151 (autonomousField : Bool) (inAppropriateField : Bool) : Bool :=
  autonomousField && inAppropriateField

def mayConcludeVisaAbolition155 (authorizedByCPG : Bool) (foreignStateOrRegion : Bool) : Bool :=
  authorizedByCPG && foreignStateOrRegion

end HKLaw.ExternalAffairs
