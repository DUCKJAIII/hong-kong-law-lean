import Std

/-!
# External affairs gates in Basic Law Chapter VII · 基本法第七章對外事務門檻

Models selected eligibility and authorization gates in Articles 150–157 of the
Basic Law (`Cap. A101`, 1 July 1997 edition), together with statutory applicant
conditions in section 3(2) of the *Hong Kong Special Administrative Region
Passports Ordinance* (`Cap. 539`):
- https://www.basiclaw.gov.hk/en/basiclaw/chapter7.html
- https://www.basiclaw.gov.hk/tc/basiclaw/chapter7.html
- https://www.elegislation.gov.hk/hk/cap539/s3

All factual characterizations (whether an organization is limited to states,
whether a field is an appropriate autonomous field, whether a foreign state has
formal diplomatic relations with or is recognized by the People's Republic of
China, and whether an applicant's permanent identity card is valid) are supplied
explicitly by the caller.

Official source: `Cap. A101` (1 July 1997 edition).
HKeL release: `a06088fd2679d2bf48262ac6`.
Credit: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK. The Government of the Hong Kong Special Administrative Region and relevant organisations retain intellectual property rights in the data.
HKeL links: https://www.elegislation.gov.hk/hk/capA101!en and https://www.elegislation.gov.hk/hk/capA101!zh-Hant-HK
-/

namespace HKLaw.ExternalAffairs

/-! ## Articles 150–152 · delegations, autonomous fields, and international organizations · 對外談判、自治領域及國際組織

Source context (`Article 150`, `Cap. A101`, `BL150`, 1 July 1997 edition):
- EN: "Article 150 Representatives of the Government of the Hong Kong Special
  Administrative Region may, as members of delegations of the Government of
  the People’s Republic of China, participate in negotiations at the
  diplomatic level directly affecting the Region conducted by the Central
  People’s Government."
- ZH: 「第一百五十條 香港特別行政區政府的代表，可作為中華人民共和國政府代表團的成員，參加由中央
  人民政府進行的同香港特別行政區直接有關的外交談判。」

Paired statutory text (`Article 151`, `Cap. A101`, `BL151`, 1 July 1997 edition):
- EN: "Article 151 The Hong Kong Special Administrative Region may on its own,
  using the name “Hong Kong, China”, maintain and develop relations and
  conclude and implement agreements with foreign states and regions and
  relevant international organizations in the appropriate fields, including
  the economic, trade, financial and monetary, shipping, communications,
  tourism, cultural and sports fields."
- ZH: 「第一百五十一條 香港特別行政區可在經濟、貿易、金融、航運、通訊、旅遊、文化、體育等領域以
  “中國香港”的名義，單獨地同世界各國、各地區及有關國際組織保持和發展關係，簽訂和履行有關
  協議。」

Paired statutory text (`Article 152`, `Cap. A101`, `BL152`, 1 July 1997 edition):
- EN: "Article 152 Representatives of the Government of the Hong Kong Special
  Administrative Region may, as members of delegations of the People’s
  Republic of China, participate in international organizations or conferences
  in appropriate fields limited to states and affecting the Region, or may
  attend in such other capacity as may be permitted by the Central People’s
  Government and the international organization or conference concerned, and
  may express their views, using the name “Hong Kong, China”. The Hong Kong
  Special Administrative Region may, using the name “Hong Kong, China”,
  participate in international organizations and conferences not limited to
  states. The Central People’s Government shall take the necessary steps to
  ensure that the Hong Kong Special Administrative Region shall continue to
  retain its status in an appropriate capacity in those international
  organizations of which the People’s Republic of China is a member and in
  which Hong Kong participates in one capacity or another. The Central
  People’s Government shall, where necessary, facilitate the continued
  participation of the Hong Kong Special Administrative Region in an
  appropriate capacity in those international organizations in which Hong Kong
  is a participant in one capacity or another, but of which the People’s
  Republic of China is not a member."
- ZH: 「第一百五十二條 對以國家為單位參加的、同香港特別行政區有關的、適當領域的國際組織和國際會
  議，香港特別行政區政府可派遣代表作為中華人民共和國代表團的成員或以中央人民政府和上述有關
  國際組織或國際會議允許的身份參加，並以“中國香港”的名義發表意見。 香港特別行政區可以“
  中國香港”的名義參加不以國家為單位參加的國際組織和國際會議。 對中華人民共和國已參加而香
  港也以某種形式參加了的國際組織，中央人民政府將採取必要措施使香港特別行政區以適當形式繼續
  保持在這些組織中的地位。 對中華人民共和國尚未參加而香港已以某種形式參加的國際組織，中央
  人民政府將根據需要使香港特別行政區以適當形式繼續參加這些組織。」
-/

/-- Caller-supplied facts for Article 151 autonomous external relations. -/
structure AutonomousRelationFacts151 where
  inAppropriateField : Bool
  usesNameHongKongChina : Bool
  counterpartForeignStateRegionOrRelevantOrg : Bool
  deriving Repr, DecidableEq

/-- Under Article 151, the HKSAR may act on its own when the activity is in an
appropriate field, uses the name "Hong Kong, China", and is with a foreign
state, region, or relevant international organization. -/
def mayActAsHKChina151 (f : AutonomousRelationFacts151) : Bool :=
  f.inAppropriateField &&
  f.usesNameHongKongChina &&
  f.counterpartForeignStateRegionOrRelevantOrg

theorem art151_requires_field_name_and_counterpart (f : AutonomousRelationFacts151) :
    mayActAsHKChina151 f = true ↔
      f.inAppropriateField = true ∧
      f.usesNameHongKongChina = true ∧
      f.counterpartForeignStateRegionOrRelevantOrg = true := by
  rcases f with ⟨fld, nm, cp⟩
  cases fld <;> cases nm <;> cases cp <;> decide

inductive OrgScope where
  | stateOnly
  | notLimitedToStates
  deriving Repr, DecidableEq

/-- Distinct Article 152 participation routes, separating membership in a PRC
delegation from attendance in another capacity permitted jointly by the Central
People's Government and the international organization or conference concerned. -/
inductive OrgRoute where
  | mayParticipateAsHKChina
  | mayParticipateInPRCDelegation
  | mayAttendInOtherPermittedCapacity
  | outsideRoute
  deriving Repr, DecidableEq

structure OrgParticipationFacts where
  scope : OrgScope
  inAppropriateField : Bool
  relevantToHKSAR : Bool
  usesNameHongKongChina : Bool
  inPRCDelegation : Bool
  permittedByCPG : Bool
  permittedByBodyConcerned : Bool
  deriving Repr, DecidableEq

/-- Under Article 152:
- Organizations or conferences not limited to states allow participation using
  the name "Hong Kong, China".
- State-only organizations or conferences require both an appropriate field and
  relevance to the HKSAR (`affecting the Region`), and distinguish joining a
  PRC delegation from attending in another capacity permitted by *both* the CPG
  and the international organization or conference concerned. -/
def orgParticipation152 (f : OrgParticipationFacts) : OrgRoute :=
  match f.scope with
  | .notLimitedToStates =>
    if f.usesNameHongKongChina then .mayParticipateAsHKChina else .outsideRoute
  | .stateOnly =>
    if !(f.inAppropriateField && f.relevantToHKSAR) then .outsideRoute
    else if f.inPRCDelegation then .mayParticipateInPRCDelegation
    else if f.permittedByCPG && f.permittedByBodyConcerned then
      .mayAttendInOtherPermittedCapacity
    else .outsideRoute

/-- CPG permission alone without permission from the body concerned is
insufficient for the other-capacity route in a state-only body under Art. 152,
and state-only participation requires both an appropriate field and relevance to
Hong Kong. -/
theorem org152_state_only_routes_distinguished :
    orgParticipation152 ⟨.stateOnly, true, true, true, false, false, false⟩ = .outsideRoute ∧
    orgParticipation152 ⟨.stateOnly, false, true, true, true, false, false⟩ = .outsideRoute ∧
    orgParticipation152 ⟨.stateOnly, true, false, true, true, false, false⟩ = .outsideRoute ∧
    orgParticipation152 ⟨.stateOnly, true, true, true, true, false, false⟩ =
      .mayParticipateInPRCDelegation ∧
    orgParticipation152 ⟨.stateOnly, true, true, true, false, true, false⟩ = .outsideRoute ∧
    orgParticipation152 ⟨.stateOnly, true, true, true, false, false, true⟩ = .outsideRoute ∧
    orgParticipation152 ⟨.stateOnly, true, true, true, false, true, true⟩ =
      .mayAttendInOtherPermittedCapacity ∧
    orgParticipation152 ⟨.notLimitedToStates, false, false, true, false, false, false⟩ =
      .mayParticipateAsHKChina ∧
    orgParticipation152 ⟨.notLimitedToStates, true, true, false, false, false, false⟩ =
      .outsideRoute := by
  decide

/-! ## Article 153 · application of international agreements · 國際協議的適用

Paired statutory text (`Article 153`, `Cap. A101`, `BL153`, 1 July 1997 edition):
- EN: "Article 153 The application to the Hong Kong Special Administrative
  Region of international agreements to which the People’s Republic of China
  is or becomes a party shall be decided by the Central People’s Government,
  in accordance with the circumstances and needs of the Region, and after
  seeking the views of the government of the Region. International agreements
  to which the People’s Republic of China is not a party but which are
  implemented in Hong Kong may continue to be implemented in the Hong Kong
  Special Administrative Region. The Central People’s Government shall, as
  necessary, authorize or assist the government of the Region to make
  appropriate arrangements for the application to the Region of other relevant
  international agreements."
- ZH: 「第一百五十三條 中華人民共和國締結的國際協議，中央人民政府可根據香港特別行政區的情況和需
  要，在徵詢香港特別行政區政府的意見後，決定是否適用於香港特別行政區。 中華人民共和國尚未
  參加但已適用於香港的國際協議仍可繼續適用。中央人民政府根據需要授權或協助香港特別行政區政
  府作出適當安排，使其他有關國際協議適用於香港特別行政區。」
-/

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

/-- Under Article 153, PRC-party agreements require the Central People's
Government to seek HKSAR views before deciding on extension, while non-PRC
agreements already implemented in Hong Kong may continue to be implemented. -/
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

/-! ## Article 154 and Cap. 539 s. 3(2) · constitutional authorization vs passport applicant eligibility · 特區護照授權與申請人資格

Paired statutory text (`Article 154`, `Cap. A101`, `BL154`, 1 July 1997 edition):
- EN: "Article 154 The Central People’s Government shall authorize the
  Government of the Hong Kong Special Administrative Region to issue, in
  accordance with law, passports of the Hong Kong Special Administrative
  Region of the People’s Republic of China to all Chinese citizens who hold
  permanent identity cards of the Region, and travel documents of the Hong
  Kong Special Administrative Region of the People’s Republic of China to all
  other persons lawfully residing in the Region. The above passports and
  documents shall be valid for all states and regions and shall record the
  holder’s right to return to the Region. The Government of the Hong Kong
  Special Administrative Region may apply immigration controls on entry into,
  stay in and departure from the Region by persons from foreign states and
  regions."
- ZH: 「第一百五十四條 中央人民政府授權香港特別行政區政府依照法律給持有香港特別行政區永久性居民
  身份證的中國公民簽發中華人民共和國香港特別行政區護照，給在香港特別行政區的其他合法居留者
  簽發中華人民共和國香港特別行政區的其他旅行證件。上述護照和證件，前往各國和各地區有效，並
  載明持有人有返回香港特別行政區的權利。 對世界各國或各地區的人入境、逗留和離境，香港特別
  行政區政府可實行出入境管制。」

Paraphrased statutory summary (`Cap. 539 s. 3(2)`, *Hong Kong Special
Administrative Region Passports Ordinance* / 《香港特別行政區護照條例》;
`539.json.gz` not in `contribute/sample/`, verify at
https://www.elegislation.gov.hk/hk/cap539/s3):
- Under `Cap. 539 s. 3(2)`, the Director of Immigration shall not issue an HKSAR
  passport unless the applicant satisfies all three statutory conditions:
  (a) Chinese citizen, (b) permanent resident of the HKSAR, and (c) holder of a
  *valid* permanent identity card.
-/

/-- Constitutional and legal authority of the HKSAR Government to issue HKSAR
passports under Article 154(1), kept separate from individual applicant
eligibility. -/
structure IssuerAuthority154 where
  authorizedByCPG : Bool
  issuedInAccordanceWithLaw : Bool
  deriving Repr, DecidableEq

def issuerAuthorized154 (auth : IssuerAuthority154) : Bool :=
  auth.authorizedByCPG && auth.issuedInAccordanceWithLaw

/-- Individual applicant eligibility under Article 154(1) as implemented by
`Cap. 539 s. 3(2)(a)–(c)` (requiring a *valid* permanent identity card). -/
structure PassportApplicant539 where
  chineseCitizen : Bool
  permanentResident : Bool
  holdsValidPermanentIdentityCard : Bool
  deriving Repr, DecidableEq

def applicantEligible539_3_2 (a : PassportApplicant539) : Bool :=
  a.chineseCitizen && a.permanentResident && a.holdsValidPermanentIdentityCard

/-- Combined check requiring both Article 154(1) issuer authorization and
`Cap. 539 s. 3(2)` applicant eligibility. -/
def mayIssuePassport154 (auth : IssuerAuthority154) (a : PassportApplicant539) : Bool :=
  issuerAuthorized154 auth && applicantEligible539_3_2 a

theorem passport154_separates_authority_and_valid_pic
    (auth : IssuerAuthority154) (a : PassportApplicant539) :
    (applicantEligible539_3_2 a = true ↔
      a.chineseCitizen = true ∧
      a.permanentResident = true ∧
      a.holdsValidPermanentIdentityCard = true) ∧
    (mayIssuePassport154 auth a = true ↔
      issuerAuthorized154 auth = true ∧ applicantEligible539_3_2 a = true) := by
  rcases auth with ⟨cpg, law⟩
  rcases a with ⟨cit, pr, pic⟩
  cases cpg <;> cases law <;> cases cit <;> cases pr <;> cases pic <;> decide

/-! ## Articles 155 and 156 · visa abolition agreements and trade missions · 互免簽證協議及駐外經貿機構

Paired statutory text (`Article 155`, `Cap. A101`, `BL155`, 1 July 1997 edition):
- EN: "Article 155 The Central People’s Government shall assist or authorize
  the Government of the Hong Kong Special Administrative Region to conclude
  visa abolition agreements with foreign states or regions."
- ZH: 「第一百五十五條 中央人民政府協助或授權香港特別行政區政府與各國或各地區締結互免簽證協議。」

Source context (`Article 156`, `Cap. A101`, `BL156`, 1 July 1997 edition):
- EN: "Article 156 The Hong Kong Special Administrative Region may, as
  necessary, establish official or semi-official economic and trade missions
  in foreign countries and shall report the establishment of such missions to
  the Central People’s Government for the record."
- ZH: 「第一百五十六條 香港特別行政區可根據需要在外國設立官方或半官方的經濟和貿易機構，報中央人
  民政府備案。」
-/

/-- Under Article 155, *either* CPG assistance *or* CPG authorization suffices
for the HKSAR Government to conclude a visa abolition agreement with a foreign
state or region. -/
def mayConcludeVisaAbolition155
    (assistedByCPG authorizedByCPG foreignStateOrRegion : Bool) : Bool :=
  (assistedByCPG || authorizedByCPG) && foreignStateOrRegion

theorem visa155_assistance_or_authorization :
    mayConcludeVisaAbolition155 true false true = true ∧
    mayConcludeVisaAbolition155 false true true = true ∧
    mayConcludeVisaAbolition155 false false true = false ∧
    mayConcludeVisaAbolition155 true true false = false := by
  decide

/-! ## Article 157 · new vs existing missions and diplomatic recognition tiers · 外國領事及其他官方、半官方或民間機構

Paired statutory text (`Article 157`, `Cap. A101`, `BL157`, 1 July 1997 edition):
- EN: "Article 157 The establishment of foreign consular and other official or
  semi-official missions in the Hong Kong Special Administrative Region shall
  require the approval of the Central People’s Government. Consular and other
  official missions established in Hong Kong by states which have formal
  diplomatic relations with the People’s Republic of China may be maintained.
  According to the circumstances of each case, consular and other official
  missions established in Hong Kong by states which have no formal diplomatic
  relations with the People’s Republic of China may be permitted either to
  remain or be changed to semi-official missions. States not recognized by the
  People’s Republic of China may only establish non-governmental institutions
  in the Region."
- ZH: 「第一百五十七條 外國在香港特別行政區設立領事機構或其他官方、半官方機構，須經中央人民政府
  批准。 已同中華人民共和國建立正式外交關係的國家在香港設立的領事機構和其他官方機構，可予
  保留。 尚未同中華人民共和國建立正式外交關係的國家在香港設立的領事機構和其他官方機構，可
  根據情況允許保留或改為半官方機構。 尚未為中華人民共和國承認的國家，只能在香港特別行政區
  設立民間機構。」
-/

/-- Three diplomatic-relation tiers in Article 157: formal diplomatic relations,
recognized states without formal diplomatic relations, and states not recognized
by the People's Republic of China. -/
inductive StateRelation157 where
  | formalDiplomaticRelations
  | noFormalDiplomaticRelations
  | unrecognizedByPRC
  deriving Repr, DecidableEq

/-- Case-by-case disposition for an existing consular or official mission of a
recognized state without formal diplomatic relations (Art. 157, sentence 3). -/
inductive ExistingNoRelationsDisposition where
  | permittedToRemain
  | changedToSemiOfficial
  | notPermitted
  deriving Repr, DecidableEq

/-- Mission action under Article 157, separating establishment of a new
consular/official/semi-official mission from retention/conversion of an existing
consular/official mission and establishment of a non-governmental institution. -/
inductive MissionAction157 where
  | establishNewOfficialOrSemiOfficial (cpgApproved : Bool)
  | existingOfficialMission (caseDisposition : ExistingNoRelationsDisposition)
  | establishNonGovernmentalInstitution
  deriving Repr, DecidableEq

inductive MissionRoute157 where
  | newMissionApprovedByCPG
  | requiresCPGApproval
  | existingMissionMaintained
  | existingPermittedToRemain
  | existingChangedToSemiOfficial
  | existingNotPermitted
  | nonGovernmentalInstitutionPermitted
  | restrictedToNonGovernmentalOnly
  deriving Repr, DecidableEq

/-- Evaluates Article 157 across new mission establishment, existing mission
maintenance or conversion, and non-recognition restrictions. -/
def screenMission157 (rel : StateRelation157) (act : MissionAction157) : MissionRoute157 :=
  match rel, act with
  | .unrecognizedByPRC, .establishNonGovernmentalInstitution =>
    .nonGovernmentalInstitutionPermitted
  | .unrecognizedByPRC, _ =>
    .restrictedToNonGovernmentalOnly
  | _, .establishNonGovernmentalInstitution =>
    .nonGovernmentalInstitutionPermitted
  | _, .establishNewOfficialOrSemiOfficial cpgApproved =>
    if cpgApproved then .newMissionApprovedByCPG else .requiresCPGApproval
  | .formalDiplomaticRelations, .existingOfficialMission _ =>
    .existingMissionMaintained
  | .noFormalDiplomaticRelations, .existingOfficialMission .permittedToRemain =>
    .existingPermittedToRemain
  | .noFormalDiplomaticRelations, .existingOfficialMission .changedToSemiOfficial =>
    .existingChangedToSemiOfficial
  | .noFormalDiplomaticRelations, .existingOfficialMission .notPermitted =>
    .existingNotPermitted

theorem consular157_distinguishes_new_existing_and_recognition :
    screenMission157 .formalDiplomaticRelations (.establishNewOfficialOrSemiOfficial true) =
      .newMissionApprovedByCPG ∧
    screenMission157 .formalDiplomaticRelations (.establishNewOfficialOrSemiOfficial false) =
      .requiresCPGApproval ∧
    screenMission157 .formalDiplomaticRelations (.existingOfficialMission .notPermitted) =
      .existingMissionMaintained ∧
    screenMission157 .noFormalDiplomaticRelations (.establishNewOfficialOrSemiOfficial true) =
      .newMissionApprovedByCPG ∧
    screenMission157 .noFormalDiplomaticRelations (.existingOfficialMission .permittedToRemain) =
      .existingPermittedToRemain ∧
    screenMission157 .noFormalDiplomaticRelations (.existingOfficialMission .changedToSemiOfficial) =
      .existingChangedToSemiOfficial ∧
    screenMission157 .unrecognizedByPRC (.establishNewOfficialOrSemiOfficial true) =
      .restrictedToNonGovernmentalOnly ∧
    screenMission157 .unrecognizedByPRC (.existingOfficialMission .permittedToRemain) =
      .restrictedToNonGovernmentalOnly ∧
    screenMission157 .unrecognizedByPRC .establishNonGovernmentalInstitution =
      .nonGovernmentalInstitutionPermitted := by
  decide

end HKLaw.ExternalAffairs
