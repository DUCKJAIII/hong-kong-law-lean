import Std

/-!
# Education, culture, religion, and social welfare in Basic Law Chapter VI · 基本法第六章教育、文化、宗教及社會事務

Models selected autonomy, protection, and external-relations gates in
Articles 136, 137, 141, 145, 148, and 149 of the Basic Law (`Cap. A101`,
1 July 1997 edition):
https://www.basiclaw.gov.hk/en/basiclaw/chapter6.html
https://www.basiclaw.gov.hk/tc/basiclaw/chapter6.html

All factual characterizations (whether a policy rests on the previous system,
whether an activity contravenes local law, whether an organization is
non-governmental, and whether a counterpart is on the mainland or abroad) are
supplied explicitly by the caller.

Official source: `Cap. A101` (1 July 1997 edition).
HKeL release: `a06088fd2679d2bf48262ac6`.
Credit: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK. The Government of the Hong Kong Special Administrative Region and relevant organisations retain intellectual property rights in the data.
HKeL links: https://www.elegislation.gov.hk/hk/capA101!en and https://www.elegislation.gov.hk/hk/capA101!zh-Hant-HK
-/

namespace HKLaw.EducationCultureSocial

/-! ## Shared field classification · 民間團體及宗教組織領域

Articles 148 and 149 enumerate the same non-exhaustive list of fields
("fields such as ..."). `otherNonGovernmental` preserves that open-ended scope.
-/

inductive CivicField where
  | education
  | science
  | technology
  | culture
  | art
  | sports
  | professions
  | medicineAndHealth
  | labour
  | socialWelfare
  | socialWork
  | religiousOrganization
  | otherNonGovernmental
  deriving Repr, DecidableEq

/-! ## Articles 136 and 137 · education policy, institutional autonomy, and religious schools · 教育政策、院校自主及宗教學校

Paired statutory text (`Article 136`, `Cap. A101`, `BL136`, 1 July 1997 edition):
- EN: "Article 136 On the basis of the previous educational system, the Government of the Hong Kong Special Administrative Region shall, on its own, formulate policies on the development and improvement of education, including policies regarding the educational system and its administration, the language of instruction, the allocation of funds, the examination system, the system of academic awards and the recognition of educational qualifications. Community organizations and individuals may, in accordance with law, run educational undertakings of various kinds in the Hong Kong Special Administrative Region."
- ZH: 「第一百三十六條 香港特別行政區政府在原有教育制度的基礎上，自行制定有關教育的發展和改進的政策，包括教育體制和管理、教學語言、經費分配、考試制度、學位制度和承認學歷等政策。 社會團體和私人可依法在香港特別行政區興辦各種教育事業。」

Paired statutory text (`Article 137`, `Cap. A101`, `BL137`, 1 July 1997 edition):
- EN: "Article 137 Educational institutions of all kinds may retain their autonomy and enjoy academic freedom. They may continue to recruit staff and use teaching materials from outside the Hong Kong Special Administrative Region. Schools run by religious organizations may continue to provide religious education, including courses in religion. Students shall enjoy freedom of choice of educational institutions and freedom to pursue their education outside the Hong Kong Special Administrative Region."
- ZH: 「第一百三十七條 各類院校均可保留其自主性並享有學術自由，可繼續從香港特別行政區以外招聘教職員和選用教材。宗教組織所辦的學校可繼續提供宗教教育，包括開設宗教課程。 學生享有選擇院校和在香港特別行政區以外求學的自由。」
-/

/-- Illustrative education policy areas listed in Article 136. The statutory
list uses "including" and is not exhaustive. -/
inductive EducationPolicyArea where
  | systemAndAdministration
  | languageOfInstruction
  | fundAllocation
  | examinationSystem
  | academicAwards
  | qualificationRecognition
  | otherEducationPolicy
  deriving Repr, DecidableEq

/-- Actors expressly permitted by Article 136 to run educational undertakings
in accordance with law. -/
inductive EducationRunner where
  | communityOrganization
  | individual
  deriving Repr, DecidableEq

structure EducationUndertakingFacts where
  runner : EducationRunner
  inAccordanceWithLaw : Bool
  deriving Repr, DecidableEq

/-- Under Article 136, community organizations and individuals may run
educational undertakings of various kinds when done in accordance with law. -/
def mayRunEducationUndertaking136 (f : EducationUndertakingFacts) : Bool :=
  f.inAccordanceWithLaw

structure InstitutionAutonomyFacts where
  area : EducationPolicyArea
  basedOnPreviousSystem : Bool
  formulatedByHKSAR : Bool
  retainsAutonomy : Bool
  academicFreedom : Bool
  recruitsStaffOutsideHKSAR : Bool
  usesMaterialsOutsideHKSAR : Bool
  religiousSchool : Bool
  runsInAccordanceWithLaw : Bool
  studentChoiceProtected : Bool
  studentStudyOutsideProtected : Bool
  deriving Repr, DecidableEq

/-- Core Articles 136–137 gate: HKSAR formulates its own education policies
on the basis of the previous system, institutions retain autonomy, academic
freedom, and external staff/material recruitment, lawful operation holds, and
student choice and overseas study freedoms are respected. -/
def educationAutonomyComplies136_137 (f : InstitutionAutonomyFacts) : Bool :=
  f.basedOnPreviousSystem &&
  f.formulatedByHKSAR &&
  f.retainsAutonomy &&
  f.academicFreedom &&
  f.recruitsStaffOutsideHKSAR &&
  f.usesMaterialsOutsideHKSAR &&
  f.runsInAccordanceWithLaw &&
  f.studentChoiceProtected &&
  f.studentStudyOutsideProtected

/-- Specific Article 137 protection for schools run by religious organizations
to continue providing religious education, including courses in religion,
subject to law. This records a protected entitlement rather than a prohibition
on other lawful courses about religion. -/
def religiousSchoolProtected137 (f : InstitutionAutonomyFacts) : Bool :=
  f.religiousSchool && f.runsInAccordanceWithLaw

theorem education_autonomy136_137 (f : InstitutionAutonomyFacts) :
    (educationAutonomyComplies136_137 f = true ↔
      f.basedOnPreviousSystem = true ∧
      f.formulatedByHKSAR = true ∧
      f.retainsAutonomy = true ∧
      f.academicFreedom = true ∧
      f.recruitsStaffOutsideHKSAR = true ∧
      f.usesMaterialsOutsideHKSAR = true ∧
      f.runsInAccordanceWithLaw = true ∧
      f.studentChoiceProtected = true ∧
      f.studentStudyOutsideProtected = true) ∧
    (religiousSchoolProtected137 f = true ↔
      f.religiousSchool = true ∧ f.runsInAccordanceWithLaw = true) := by
  simp [educationAutonomyComplies136_137, religiousSchoolProtected137, and_assoc]

/-! ## Articles 141 and 148 · religious freedom, protection, and mainland counterpart principles · 宗教自由、權益保護及與內地關係原則

Paired statutory text (`Article 141`, `Cap. A101`, `BL141`, 1 July 1997 edition):
- EN: "Article 141 The Government of the Hong Kong Special Administrative Region shall not restrict the freedom of religious belief, interfere in the internal affairs of religious organizations or restrict religious activities which do not contravene the laws of the Region. Religious organizations shall, in accordance with law, enjoy the rights to acquire, use, dispose of and inherit property and the right to receive financial assistance. Their previous property rights and interests shall be maintained and protected. Religious organizations may, according to their previous practice, continue to run seminaries and other schools, hospitals and welfare institutions and to provide other social services. Religious organizations and believers in the Hong Kong Special Administrative Region may maintain and develop their relations with religious organizations and believers elsewhere."
- ZH: 「第一百四十一條 香港特別行政區政府不限制宗教信仰自由，不干預宗教組織的內部事務，不限制與香港特別行政區法律沒有抵觸的宗教活動。 宗教組織依法享有財產的取得、使用、處置、繼承以及接受資助的權利。財產方面的原有權益仍予保持和保護。 宗教組織可按原有辦法繼續興辦宗教院校、其他學校、醫院和福利機構以及提供其他社會服務。 香港特別行政區的宗教組織和教徒可與其他地方的宗教組織和教徒保持和發展關係。」

Paired statutory text (`Article 148`, `Cap. A101`, `BL148`, 1 July 1997 edition):
- EN: "Article 148 The relationship between non-governmental organizations in fields such as education, science, technology, culture, art, sports, the professions, medicine and health, labour, social welfare and social work as well as religious organizations in the Hong Kong Special Administrative Region and their counterparts on the mainland shall be based on the principles of non-subordination, non-interference and mutual respect."
- ZH: 「第一百四十八條 香港特別行政區的教育、科學、技術、文化、藝術、體育、專業、醫療衞生、勞工、社會福利、社會工作等方面的民間團體和宗教組織同內地相應的團體和組織的關係，應以互不隸屬、互不干涉和互相尊重的原則為基礎。」
-/

structure ReligiousProtectionFacts where
  noBeliefRestriction : Bool
  noInternalInterference : Bool
  activityContravenesLaw : Bool
  noLawfulActivityRestriction : Bool
  propertyAndFundingProtected : Bool
  previousPropertyMaintained : Bool
  schoolsAndWelfareProtected : Bool
  externalRelationsAllowed : Bool
  deriving Repr, DecidableEq

/-- Under Article 141, religious belief, internal affairs, property and funding
rights, previous property interests, schools/hospitals/welfare institutions,
and external relations are protected; the non-restriction guarantee for
religious activities applies to activities not contravening HKSAR law. -/
def religiousProtectionComplies141 (f : ReligiousProtectionFacts) : Bool :=
  f.noBeliefRestriction &&
  f.noInternalInterference &&
  (f.activityContravenesLaw || f.noLawfulActivityRestriction) &&
  f.propertyAndFundingProtected &&
  f.previousPropertyMaintained &&
  f.schoolsAndWelfareProtected &&
  f.externalRelationsAllowed

structure MainlandRelationFacts where
  field : CivicField
  nonSubordination : Bool
  nonInterference : Bool
  mutualRespect : Bool
  deriving Repr, DecidableEq

/-- Under Article 148, relations between HKSAR NGOs or religious organizations
and their mainland counterparts rest on mutual non-subordination,
non-interference, and mutual respect. -/
def mainlandRelationComplies148 (f : MainlandRelationFacts) : Bool :=
  f.nonSubordination && f.nonInterference && f.mutualRespect

def religiousNonSubordinationComplies141_148
    (r : ReligiousProtectionFacts) (m : MainlandRelationFacts) : Bool :=
  religiousProtectionComplies141 r && mainlandRelationComplies148 m

theorem religious_non_subordination141_148
    (r : ReligiousProtectionFacts) (m : MainlandRelationFacts) :
    religiousNonSubordinationComplies141_148 r m = true ↔
      r.noBeliefRestriction = true ∧
      r.noInternalInterference = true ∧
      (r.activityContravenesLaw = false → r.noLawfulActivityRestriction = true) ∧
      r.propertyAndFundingProtected = true ∧
      r.previousPropertyMaintained = true ∧
      r.schoolsAndWelfareProtected = true ∧
      r.externalRelationsAllowed = true ∧
      m.nonSubordination = true ∧
      m.nonInterference = true ∧
      m.mutualRespect = true := by
  have hlaw : (r.activityContravenesLaw || r.noLawfulActivityRestriction) = true ↔
      (r.activityContravenesLaw = false → r.noLawfulActivityRestriction = true) := by
    cases r.activityContravenesLaw <;> cases r.noLawfulActivityRestriction <;> decide
  simp [religiousNonSubordinationComplies141_148, religiousProtectionComplies141,
    mainlandRelationComplies148, hlaw, and_assoc]

/-! ## Article 145 · social welfare policy formulation · 社會福利政策

Paired statutory text (`Article 145`, `Cap. A101`, `BL145`, 1 July 1997 edition):
- EN: "Article 145 On the basis of the previous social welfare system, the Government of the Hong Kong Special Administrative Region shall, on its own, formulate policies on the development and improvement of this system in the light of the economic conditions and social needs."
- ZH: 「第一百四十五條 香港特別行政區政府在原有社會福利制度的基礎上，根據經濟條件和社會需要，自行制定其發展、改進的政策。」
-/

structure SocialWelfarePolicyFacts where
  basedOnPreviousSystem : Bool
  formulatedByHKSAR : Bool
  considersEconomicConditions : Bool
  considersSocialNeeds : Bool
  deriving Repr, DecidableEq

/-- Under Article 145, the HKSAR Government formulates policies on developing
and improving the social welfare system on its own, on the basis of the
previous system, in the light of economic conditions and social needs. -/
def socialWelfarePolicyComplies145 (f : SocialWelfarePolicyFacts) : Bool :=
  f.basedOnPreviousSystem &&
  f.formulatedByHKSAR &&
  f.considersEconomicConditions &&
  f.considersSocialNeeds

theorem social_welfare145 (f : SocialWelfarePolicyFacts) :
    socialWelfarePolicyComplies145 f = true ↔
      f.basedOnPreviousSystem = true ∧
      f.formulatedByHKSAR = true ∧
      f.considersEconomicConditions = true ∧
      f.considersSocialNeeds = true := by
  simp [socialWelfarePolicyComplies145, and_assoc]

/-! ## Article 149 · NGO and religious organization overseas ties · 民間團體及宗教組織對外聯繫

Paired statutory text (`Article 149`, `Cap. A101`, `BL149`, 1 July 1997 edition):
- EN: "Article 149 Non-governmental organizations in fields such as education, science, technology, culture, art, sports, the professions, medicine and health, labour, social welfare and social work as well as religious organizations in the Hong Kong Special Administrative Region may maintain and develop relations with their counterparts in foreign countries and regions and with relevant international organizations. They may, as required, use the name “Hong Kong, China” in the relevant activities."
- ZH: 「第一百四十九條 香港特別行政區的教育、科學、技術、文化、藝術、體育、專業、醫療衞生、勞工、社會福利、社會工作等方面的民間團體和宗教組織可同世界各國、各地區及國際的有關團體和組織保持和發展關係，各該團體和組織可根據需要冠用“中國香港”的名義，參與有關活動。」
-/

inductive ExternalCounterpart where
  | foreignCountry
  | foreignRegion
  | internationalOrganization
  deriving Repr, DecidableEq

inductive NgoOverseasRoute where
  | mayMaintainAndDevelop
  | mayMaintainAndDevelopAsHKChina
  | outsideNgoScope
  deriving Repr, DecidableEq

structure NgoOverseasTieFacts where
  field : CivicField
  nonGovernmental : Bool
  counterpart : ExternalCounterpart
  usesHKChinaName : Bool
  requiredForActivity : Bool
  deriving Repr, DecidableEq

/-- Under Article 149, HKSAR NGOs and religious organizations may maintain and
develop relations with foreign countries, regions, and relevant international
organizations; using the name "Hong Kong, China" is permitted as required. -/
def ngoOverseasTie149 (f : NgoOverseasTieFacts) : NgoOverseasRoute :=
  if !f.nonGovernmental then .outsideNgoScope
  else if f.usesHKChinaName && f.requiredForActivity then .mayMaintainAndDevelopAsHKChina
  else .mayMaintainAndDevelop

def mayMaintainOverseasTies149 (f : NgoOverseasTieFacts) : Bool :=
  f.nonGovernmental

def mayUseHKChinaName149 (f : NgoOverseasTieFacts) : Bool :=
  f.nonGovernmental && f.requiredForActivity

theorem ngo_overseas_ties149 (f : NgoOverseasTieFacts) :
    (mayMaintainOverseasTies149 f = true ↔ f.nonGovernmental = true) ∧
    (mayUseHKChinaName149 f = true ↔
      f.nonGovernmental = true ∧ f.requiredForActivity = true) ∧
    (ngoOverseasTie149 f = .mayMaintainAndDevelopAsHKChina ↔
      f.nonGovernmental = true ∧ f.usesHKChinaName = true ∧ f.requiredForActivity = true) ∧
    (ngoOverseasTie149 f = .outsideNgoScope ↔ f.nonGovernmental = false) := by
  rcases f with ⟨field, ng, cp, useName, req⟩
  cases ng <;> cases useName <;> cases req <;> simp [
    mayMaintainOverseasTies149, mayUseHKChinaName149, ngoOverseasTie149]

/-! ## Smoke examples · 邊界及反例檢查 -/

-- Articles 136–137: positive autonomous institution, religious school protection, and counterexamples.
example :
    educationAutonomyComplies136_137
      ⟨.languageOfInstruction, true, true, true, true, true, true, false, true, true, true⟩ = true := by
  decide

example :
    religiousSchoolProtected137
      ⟨.systemAndAdministration, true, true, true, true, true, true, true, true, true, true⟩ = true ∧
    religiousSchoolProtected137
      ⟨.systemAndAdministration, true, true, true, true, true, true, true, false, true, true⟩ = false ∧
    educationAutonomyComplies136_137
      ⟨.academicAwards, true, false, true, true, true, true, false, true, true, true⟩ = false := by
  decide

example :
    mayRunEducationUndertaking136 ⟨.communityOrganization, true⟩ = true ∧
    mayRunEducationUndertaking136 ⟨.individual, false⟩ = false := by
  decide

-- Articles 141 & 148: lawful activity restriction check, boundary for unlawful activity, and subordination failure.
example :
    religiousNonSubordinationComplies141_148
      ⟨true, true, false, true, true, true, true, true⟩
      ⟨.religiousOrganization, true, true, true⟩ = true ∧
    religiousNonSubordinationComplies141_148
      ⟨true, true, true, false, true, true, true, true⟩
      ⟨.education, true, true, true⟩ = true ∧
    religiousNonSubordinationComplies141_148
      ⟨true, true, false, false, true, true, true, true⟩
      ⟨.education, true, true, true⟩ = false ∧
    religiousNonSubordinationComplies141_148
      ⟨true, true, false, true, true, true, true, true⟩
      ⟨.religiousOrganization, false, true, true⟩ = false := by
  decide

-- Article 145: missing economic/social basis fails compliance.
example :
    socialWelfarePolicyComplies145 ⟨true, true, true, true⟩ = true ∧
    socialWelfarePolicyComplies145 ⟨true, true, false, true⟩ = false ∧
    socialWelfarePolicyComplies145 ⟨false, true, true, true⟩ = false := by
  decide

-- Article 149: NGO vs non-NGO, open-ended field, and "Hong Kong, China" naming condition.
example :
    ngoOverseasTie149 ⟨.sports, true, .internationalOrganization, true, true⟩ =
      .mayMaintainAndDevelopAsHKChina ∧
    ngoOverseasTie149 ⟨.otherNonGovernmental, true, .foreignCountry, true, false⟩ =
      .mayMaintainAndDevelop ∧
    ngoOverseasTie149 ⟨.science, false, .foreignRegion, true, true⟩ =
      .outsideNgoScope := by
  decide

end HKLaw.EducationCultureSocial
