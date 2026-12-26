import Std

/-!
# Constitutional foundations in Basic Law Chapters I and II · 基本法第一章及第二章憲制基礎

Models selected structural boundaries, law-application gates, judicial
certificate procedures, and local security legislation mandates in Articles
1, 2, 12, 13, 14, 18, 19 and 23 of the Basic Law (`Cap. A101`, 1 July 1997 edition):
https://www.basiclaw.gov.hk/en/basiclaw/chapter1.html
https://www.basiclaw.gov.hk/tc/basiclaw/chapter1.html
https://www.basiclaw.gov.hk/en/basiclaw/chapter2.html
https://www.basiclaw.gov.hk/tc/basiclaw/chapter2.html

All factual characterizations (whether an act is an act of state, whether
turmoil endangers national unity or security and is beyond HKSAR control,
whether consultation occurred, whether a garrison member abided by law, and
whether local legislation prohibits an enumerated category) are supplied
explicitly by the caller. This module records structural conditions from the
1 July 1997 Basic Law text only; it does not adjudicate particular statutes,
amendments, cases, or post-1997 instruments.

Official source: `Cap. A101` (1 July 1997 edition).
HKeL release: `a06088fd2679d2bf48262ac6`.
Credit: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK. The Government of the Hong Kong Special Administrative Region and relevant organisations retain intellectual property rights in the data.
HKeL links: https://www.elegislation.gov.hk/hk/capA101!en and https://www.elegislation.gov.hk/hk/capA101!zh-Hant-HK
-/

namespace HKLaw.ConstitutionalFoundations

/-! ## Articles 1, 2, 12, 13 and 14 · high degree of autonomy and CPG boundary · 高度自治及中央人民政府權限

Paired statutory text (`Article 1`, `Cap. A101`, `BL1`, 1 July 1997 edition):
- EN: "Article 1 The Hong Kong Special Administrative Region is an inalienable part of the People’s Republic of China."
- ZH: 「第一條 香港特別行政區是中華人民共和國不可分離的部分。」

Paired statutory text (`Article 2`, `Cap. A101`, `BL2`, 1 July 1997 edition):
- EN: "Article 2 The National People’s Congress authorizes the Hong Kong Special Administrative Region to exercise a high degree of autonomy and enjoy executive, legislative and independent judicial power, including that of final adjudication, in accordance with the provisions of this Law."
- ZH: 「第二條 全國人民代表大會授權香港特別行政區依照本法的規定實行高度自治，享有行政管理權、立法權、獨立的司法權和終審權。」

Paired statutory text (`Article 12`, `Cap. A101`, `BL12`, 1 July 1997 edition):
- EN: "Article 12 The Hong Kong Special Administrative Region shall be a local administrative region of the People’s Republic of China, which shall enjoy a high degree of autonomy and come directly under the Central People’s Government."
- ZH: 「第十二條 香港特別行政區是中華人民共和國的一個享有高度自治權的地方行政區域，直轄於中央人民政府。」

Paired statutory text (`Article 13`, `Cap. A101`, `BL13`, 1 July 1997 edition):
- EN: "Article 13 The Central People’s Government shall be responsible for the foreign affairs relating to the Hong Kong Special Administrative Region. The Ministry of Foreign Affairs of the People’s Republic of China shall establish an office in Hong Kong to deal with foreign affairs. The Central People’s Government authorizes the Hong Kong Special Administrative Region to conduct relevant external affairs on its own in accordance with this Law."
- ZH: 「第十三條 中央人民政府負責管理與香港特別行政區有關的外交事務。 中華人民共和國外交部在香港設立機構處理外交事務。 中央人民政府授權香港特別行政區依照本法自行處理有關的對外事務。」

Paired statutory text (`Article 14`, `Cap. A101`, `BL14`, 1 July 1997 edition):
- EN: "Article 14 The Central People’s Government shall be responsible for the defence of the Hong Kong Special Administrative Region. The Government of the Hong Kong Special Administrative Region shall be responsible for the maintenance of public order in the Region. Military forces stationed by the Central People’s Government in the Hong Kong Special Administrative Region for defence shall not interfere in the local affairs of the Region. The Government of the Hong Kong Special Administrative Region may, when necessary, ask the Central People’s Government for assistance from the garrison in the maintenance of public order and in disaster relief. In addition to abiding by national laws, members of the garrison shall abide by the laws of the Hong Kong Special Administrative Region. Expenditure for the garrison shall be borne by the Central People’s Government."
- ZH: 「第十四條 中央人民政府負責管理香港特別行政區的防務。 香港特別行政區政府負責維持香港特別行政區的社會治安。 中央人民政府派駐香港特別行政區負責防務的軍隊不干預香港特別行政區的地方事務。香港特別行政區政府在必要時，可向中央人民政府請求駐軍協助維持社會治安和救助災害。 駐軍人員除須遵守全國性的法律外，還須遵守香港特別行政區的法律。 駐軍費用由中央人民政府負擔。」
-/

inductive ConstitutionalDomain where
  | territorialStatus
  | foreignAffairs
  | externalAffairsAuthorized
  | defence
  | publicOrder
  | localAutonomy
  deriving Repr, DecidableEq

inductive AuthorityBody where
  | cpg
  | hksar
  | hksarAuthorizedUnderBL
  deriving Repr, DecidableEq

/-- Allocation of primary responsibility under Articles 1, 2, 12, 13 and 14. -/
def responsibleAuthority : ConstitutionalDomain → AuthorityBody
  | .territorialStatus => .cpg
  | .foreignAffairs => .cpg
  | .defence => .cpg
  | .externalAffairsAuthorized => .hksarAuthorizedUnderBL
  | .publicOrder => .hksar
  | .localAutonomy => .hksar

structure AutonomyStatus where
  inalienablePartOfPRC : Bool
  directlyUnderCPG : Bool
  highDegreeOfAutonomy : Bool
  executiveLegislativeIndependentJudicial : Bool
  deriving Repr, DecidableEq

/-- Combined constitutional status boundary under Articles 1, 2 and 12. -/
def constitutionalStatusValid (s : AutonomyStatus) : Bool :=
  s.inalienablePartOfPRC &&
  s.directlyUnderCPG &&
  s.highDegreeOfAutonomy &&
  s.executiveLegislativeIndependentJudicial

structure GarrisonFacts where
  interferesLocalAffairs : Bool
  abidesNationalLaws : Bool
  abidesHKSARLaws : Bool
  expenditureBorneByCPG : Bool
  deriving Repr, DecidableEq

/-- Standing conduct and expenditure obligations for garrison forces under Article 14. -/
def garrisonComplies14 (f : GarrisonFacts) : Bool :=
  !f.interferesLocalAffairs &&
  f.abidesNationalLaws &&
  f.abidesHKSARLaws &&
  f.expenditureBorneByCPG

/-- Under Article 14, the HKSAR Government may ask the CPG for garrison
assistance when necessary for maintenance of public order or disaster relief. -/
def garrisonAssistancePermitted14
    (hksarRequestedWhenNecessary : Bool)
    (publicOrderOrDisasterRelief : Bool) : Bool :=
  hksarRequestedWhenNecessary && publicOrderOrDisasterRelief

/-- Combined boundary theorem for Articles 1, 2, 12, 13 and 14: constitutional
status requires both inalienability/CPG subordination and high degree of
autonomy; foreign affairs and defence belong to the CPG while public order,
local autonomy, and authorized external affairs belong to the HKSAR; garrison
forces must not interfere in local affairs, must obey both national and HKSAR
laws, and are funded by the CPG, while assistance requires an HKSAR request
for public order or disaster relief. -/
theorem autonomy_and_cpg_boundary
    (s : AutonomyStatus) (g : GarrisonFacts)
    (hksarRequested publicOrderOrDisasterRelief : Bool) :
    (constitutionalStatusValid s = true ↔
      s.inalienablePartOfPRC = true ∧
      s.directlyUnderCPG = true ∧
      s.highDegreeOfAutonomy = true ∧
      s.executiveLegislativeIndependentJudicial = true) ∧
    (responsibleAuthority .territorialStatus = .cpg ∧
      responsibleAuthority .foreignAffairs = .cpg ∧
      responsibleAuthority .defence = .cpg ∧
      responsibleAuthority .externalAffairsAuthorized = .hksarAuthorizedUnderBL ∧
      responsibleAuthority .publicOrder = .hksar ∧
      responsibleAuthority .localAutonomy = .hksar) ∧
    (garrisonComplies14 g = true →
      g.interferesLocalAffairs = false ∧
      g.abidesNationalLaws = true ∧
      g.abidesHKSARLaws = true ∧
      g.expenditureBorneByCPG = true) ∧
    (garrisonAssistancePermitted14 hksarRequested publicOrderOrDisasterRelief = true ↔
      hksarRequested = true ∧ publicOrderOrDisasterRelief = true) := by
  refine ⟨?_, ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩, ?_, ?_⟩
  · simp [constitutionalStatusValid, Bool.and_eq_true, and_assoc]
  · intro hg
    simp [garrisonComplies14, Bool.and_eq_true, and_assoc] at hg
    exact hg
  · simp [garrisonAssistancePermitted14, Bool.and_eq_true]

/-! ## Article 18 · laws in force, Annex III, and emergency national laws · 在香港特區實行的法律、附件三及緊急狀態

Paired statutory text (`Article 18`, `Cap. A101`, `BL18`, 1 July 1997 edition):
- EN: "Article 18 The laws in force in the Hong Kong Special Administrative Region shall be this Law, the laws previously in force in Hong Kong as provided for in Article 8 of this Law, and the laws enacted by the legislature of the Region. National laws shall not be applied in the Hong Kong Special Administrative Region except for those listed in Annex III to this Law. The laws listed therein shall be applied locally by way of promulgation or legislation by the Region. The Standing Committee of the National People’s Congress may add to or delete from the list of laws in Annex III after consulting its Committee for the Basic Law of the Hong Kong Special Administrative Region and the government of the Region. Laws listed in Annex III to this Law shall be confined to those relating to defence and foreign affairs as well as other matters outside the limits of the autonomy of the Region as specified by this Law. In the event that the Standing Committee of the National People’s Congress decides to declare a state of war or, by reason of turmoil within the Hong Kong Special Administrative Region which endangers national unity or security and is beyond the control of the government of the Region, decides that the Region is in a state of emergency, the Central People’s Government may issue an order applying the relevant national laws in the Region."
- ZH: 「第十八條 在香港特別行政區實行的法律為本法以及本法第八條規定的香港原有法律和香港特別行政區立法機關制定的法律。 全國性法律除列於本法附件三者外，不在香港特別行政區實施。凡列於本法附件三之法律，由香港特別行政區在當地公布或立法實施。 全國人民代表大會常務委員會在徵詢其所屬的香港特別行政區基本法委員會和香港特別行政區政府的意見後，可對列於本法附件三的法律作出增減，任何列入附件三的法律，限於有關國防、外交和其他按本法規定不屬於香港特別行政區自治範圍的法律。 全國人民代表大會常務委員會決定宣布戰爭狀態或因香港特別行政區內發生香港特別行政區政府不能控制的危及國家統一或安全的動亂而決定香港特別行政區進入緊急狀態，中央人民政府可發布命令將有關全國性法律在香港特別行政區實施。」
-/

inductive LawSource where
  | basicLaw
  | previouslyInForceArt8
  | enactedByLegislature
  | nationalLaw
  deriving Repr, DecidableEq

inductive LocalApplicationMethod where
  | promulgation
  | legislation
  deriving Repr, DecidableEq

inductive NationalLawSubject where
  | defence
  | foreignAffairs
  | outsideAutonomyLimits
  | withinAutonomyLimits
  deriving Repr, DecidableEq

inductive EmergencyBasis where
  | none
  | stateOfWarDeclaredByNPCSC
  | turmoilEmergencyDeclaredByNPCSC (endangersUnityOrSecurity beyondHKSARControl : Bool)
  deriving Repr, DecidableEq

structure AnnexIIIAmendmentFacts where
  subject : NationalLawSubject
  consultedBasicLawCommittee : Bool
  consultedHKSARGovernment : Bool
  deriving Repr, DecidableEq

structure NationalLawApplicationFacts where
  listedInAnnexIII : Bool
  subject : NationalLawSubject
  localMethod : Option LocalApplicationMethod
  emergencyBasis : EmergencyBasis
  cpgOrderIssued : Bool
  deriving Repr, DecidableEq

/-- Laws listed in Annex III are confined to defence, foreign affairs, and
other matters outside the limits of HKSAR autonomy. -/
def annexIIISubjectEligible18 : NationalLawSubject → Bool
  | .withinAutonomyLimits => false
  | .defence | .foreignAffairs | .outsideAutonomyLimits => true

/-- NPCSC addition to or deletion from Annex III requires consulting both the
Committee for the Basic Law and the HKSAR Government. -/
def annexIIIConsultationMet18
    (consultedBasicLawCommittee consultedHKSARGovernment : Bool) : Bool :=
  consultedBasicLawCommittee && consultedHKSARGovernment

/-- Valid addition to Annex III: both consultations completed and subject
confined outside HKSAR autonomy limits. -/
def annexIIIAdditionValid18 (f : AnnexIIIAmendmentFacts) : Bool :=
  annexIIIConsultationMet18 f.consultedBasicLawCommittee f.consultedHKSARGovernment &&
  annexIIISubjectEligible18 f.subject

/-- Valid deletion from Annex III: both consultations completed. -/
def annexIIIDeletionValid18
    (consultedBasicLawCommittee consultedHKSARGovernment : Bool) : Bool :=
  annexIIIConsultationMet18 consultedBasicLawCommittee consultedHKSARGovernment

/-- Emergency trigger by the NPCSC under Article 18(4). -/
def emergencyTriggered18 : EmergencyBasis → Bool
  | .none => false
  | .stateOfWarDeclaredByNPCSC => true
  | .turmoilEmergencyDeclaredByNPCSC endangersUnityOrSecurity beyondHKSARControl =>
    endangersUnityOrSecurity && beyondHKSARControl

/-- Determines whether a law source satisfies Article 18 requirements to be
in force in the HKSAR. -/
def lawInForce18 (src : LawSource) (nat : Option NationalLawApplicationFacts) : Bool :=
  match src with
  | .basicLaw | .previouslyInForceArt8 | .enactedByLegislature => true
  | .nationalLaw =>
    match nat with
    | none => false
    | some f =>
      (f.listedInAnnexIII && annexIIISubjectEligible18 f.subject && f.localMethod.isSome) ||
      (emergencyTriggered18 f.emergencyBasis && f.cpgOrderIssued)

/-- Under Article 18, the Basic Law, Article 8 laws previously in force, and
laws enacted by the HKSAR legislature are in force; national laws apply only
via an eligible, locally implemented Annex III listing or an NPCSC-declared
war/emergency with a CPG order; and Annex III additions require both
consultations and a subject outside autonomy limits. -/
theorem annexIII_and_emergency18
    (f : NationalLawApplicationFacts) (a : AnnexIIIAmendmentFacts)
    (nat : Option NationalLawApplicationFacts) :
    (lawInForce18 .basicLaw nat = true ∧
      lawInForce18 .previouslyInForceArt8 nat = true ∧
      lawInForce18 .enactedByLegislature nat = true) ∧
    lawInForce18 .nationalLaw none = false ∧
    (lawInForce18 .nationalLaw (some f) = true ↔
      (f.listedInAnnexIII = true ∧
        annexIIISubjectEligible18 f.subject = true ∧
        f.localMethod.isSome = true) ∨
      (emergencyTriggered18 f.emergencyBasis = true ∧ f.cpgOrderIssued = true)) ∧
    (emergencyTriggered18 f.emergencyBasis = false →
      lawInForce18 .nationalLaw (some f) = true →
      f.listedInAnnexIII = true ∧
      annexIIISubjectEligible18 f.subject = true ∧
      f.localMethod.isSome = true) ∧
    (annexIIIAdditionValid18 a = true ↔
      a.consultedBasicLawCommittee = true ∧
      a.consultedHKSARGovernment = true ∧
      annexIIISubjectEligible18 a.subject = true) := by
  refine ⟨⟨rfl, rfl, rfl⟩, rfl, ?_, ?_, ?_⟩
  · simp [lawInForce18, Bool.or_eq_true, Bool.and_eq_true, and_assoc]
  · intro hemerg hlaw
    simp [lawInForce18, hemerg, Bool.and_eq_true, and_assoc] at hlaw
    exact hlaw
  · simp [annexIIIAdditionValid18, annexIIIConsultationMet18, Bool.and_eq_true, and_assoc]

/-! ## Article 19 · independent judicial power and act-of-state certificate · 獨立司法權及國家行為證明文件

Paired statutory text (`Article 19`, `Cap. A101`, `BL19`, 1 July 1997 edition):
- EN: "Article 19 The Hong Kong Special Administrative Region shall be vested with independent judicial power, including that of final adjudication. The courts of the Hong Kong Special Administrative Region shall have jurisdiction over all cases in the Region, except that the restrictions on their jurisdiction imposed by the legal system and principles previously in force in Hong Kong shall be maintained. The courts of the Hong Kong Special Administrative Region shall have no jurisdiction over acts of state such as defence and foreign affairs. The courts of the Region shall obtain a certificate from the Chief Executive on questions of fact concerning acts of state such as defence and foreign affairs whenever such questions arise in the adjudication of cases. This certificate shall be binding on the courts. Before issuing such a certificate, the Chief Executive shall obtain a certifying document from the Central People’s Government."
- ZH: 「第十九條 香港特別行政區享有獨立的司法權和終審權。 香港特別行政區法院除繼續保持香港原有法律制度和原則對法院審判權所作的限制外，對香港特別行政區所有的案件均有審判權。 香港特別行政區法院對國防、外交等國家行為無管轄權。香港特別行政區法院在審理案件中遇有涉及國防、外交等國家行為的事實問題，應取得行政長官就該等問題發出的證明文件，上述文件對法院有約束力。行政長官在發出證明文件前，須取得中央人民政府的證明書。」
-/

inductive CaseCategory where
  | ordinaryCase
  | priorRestrictionBarred
  | actOfStateDefence
  | actOfStateForeignAffairs
  | actOfStateOther
  deriving Repr, DecidableEq

inductive JurisdictionDecision where
  | exercisesJurisdiction
  | barredByPriorRestriction
  | noJurisdictionActOfState
  deriving Repr, DecidableEq

/-- Jurisdiction determination under Article 19(2)-(3). -/
def courtJurisdiction19 : CaseCategory → JurisdictionDecision
  | .ordinaryCase => .exercisesJurisdiction
  | .priorRestrictionBarred => .barredByPriorRestriction
  | .actOfStateDefence | .actOfStateForeignAffairs | .actOfStateOther =>
    .noJurisdictionActOfState

structure ActOfStateQuestionFacts where
  questionArisesInAdjudication : Bool
  cpgCertifyingDocumentObtained : Bool
  ceCertificateIssued : Bool
  deriving Repr, DecidableEq

inductive CertificateStatus where
  | notTriggered
  | missingCPGCertifyingDocument
  | certificateRequired
  | bindingOnCourts
  deriving Repr, DecidableEq

/-- Mandatory Chief Executive certificate sequence under Article 19(4):
when a question of fact concerning an act of state arises, the CE must obtain
a certifying document from the CPG before issuing a certificate that binds the
courts. -/
def actOfStateCertificateStatus19 (f : ActOfStateQuestionFacts) : CertificateStatus :=
  if !f.questionArisesInAdjudication then
    .notTriggered
  else if !f.cpgCertifyingDocumentObtained then
    .missingCPGCertifyingDocument
  else if !f.ceCertificateIssued then
    .certificateRequired
  else
    .bindingOnCourts

/-- Under Article 19, HKSAR courts have no jurisdiction over acts of state
such as defence and foreign affairs, and prior jurisdictional restrictions are
maintained. Whenever a question of fact concerning an act of state arises in
adjudication, a Chief Executive certificate is binding on the courts iff the
Chief Executive obtained a certifying document from the CPG and issued the
certificate. -/
theorem act_of_state_certificate19 (f : ActOfStateQuestionFacts) :
    (courtJurisdiction19 .ordinaryCase = .exercisesJurisdiction ∧
      courtJurisdiction19 .priorRestrictionBarred = .barredByPriorRestriction ∧
      courtJurisdiction19 .actOfStateDefence = .noJurisdictionActOfState ∧
      courtJurisdiction19 .actOfStateForeignAffairs = .noJurisdictionActOfState ∧
      courtJurisdiction19 .actOfStateOther = .noJurisdictionActOfState) ∧
    (f.questionArisesInAdjudication = false →
      actOfStateCertificateStatus19 f = .notTriggered) ∧
    (f.questionArisesInAdjudication = true →
      (actOfStateCertificateStatus19 f = .bindingOnCourts ↔
        f.cpgCertifyingDocumentObtained = true ∧ f.ceCertificateIssued = true)) ∧
    (f.questionArisesInAdjudication = true →
      f.cpgCertifyingDocumentObtained = false →
      actOfStateCertificateStatus19 f = .missingCPGCertifyingDocument) := by
  cases f with
  | mk arises cpg ce =>
    cases arises <;> cases cpg <;> cases ce <;>
      simp [courtJurisdiction19, actOfStateCertificateStatus19]

/-! ## Article 23 · HKSAR enactment of national security laws on its own · 自行立法維護國家安全

Paired statutory text (`Article 23`, `Cap. A101`, `BL23`, 1 July 1997 edition):
- EN: "Article 23 The Hong Kong Special Administrative Region shall enact laws on its own to prohibit any act of treason, secession, sedition, subversion against the Central People’s Government, or theft of state secrets, to prohibit foreign political organizations or bodies from conducting political activities in the Region, and to prohibit political organizations or bodies of the Region from establishing ties with foreign political organizations or bodies."
- ZH: 「第二十三條 香港特別行政區應自行立法禁止任何叛國、分裂國家、煽動叛亂、顛覆中央人民政府及竊取國家機密的行為，禁止外國的政治性組織或團體在香港特別行政區進行政治活動，禁止香港特別行政區的政治性組織或團體與外國的政治性組織或團體建立聯繫。」
-/

/-- The seven enumerated prohibition categories in Basic Law Article 23. -/
inductive Article23Category where
  | treason
  | secession
  | sedition
  | subversionAgainstCPG
  | theftOfStateSecrets
  | foreignPoliticalOrgActivityInHKSAR
  | localPoliticalOrgTiesWithForeign
  deriving Repr, DecidableEq

def allArticle23Categories : List Article23Category :=
  [ .treason
  , .secession
  , .sedition
  , .subversionAgainstCPG
  , .theftOfStateSecrets
  , .foreignPoliticalOrgActivityInHKSAR
  , .localPoliticalOrgTiesWithForeign
  ]

/-- Caller-supplied checklist for Article 23 scope. This captures only whether
HKSAR legislation enacted on its own covers each enumerated category; it does
not evaluate the sufficiency, proportionality, or human-rights compatibility of
any particular statutory provision. -/
structure LocalSecurityCoverage where
  enactedByHKSAROnItsOwn : Bool
  prohibitsTreason : Bool
  prohibitsSecession : Bool
  prohibitsSedition : Bool
  prohibitsSubversionAgainstCPG : Bool
  prohibitsTheftOfStateSecrets : Bool
  prohibitsForeignPoliticalActivities : Bool
  prohibitsTiesWithForeignPoliticalOrgs : Bool
  deriving Repr, DecidableEq

def LocalSecurityCoverage.coversCategory (c : LocalSecurityCoverage) : Article23Category → Bool
  | .treason => c.prohibitsTreason
  | .secession => c.prohibitsSecession
  | .sedition => c.prohibitsSedition
  | .subversionAgainstCPG => c.prohibitsSubversionAgainstCPG
  | .theftOfStateSecrets => c.prohibitsTheftOfStateSecrets
  | .foreignPoliticalOrgActivityInHKSAR => c.prohibitsForeignPoliticalActivities
  | .localPoliticalOrgTiesWithForeign => c.prohibitsTiesWithForeignPoliticalOrgs

/-- Checks whether a supplied legislative coverage record satisfies the Article 23
enactment-on-its-own premise and covers all seven enumerated categories. -/
def satisfiesArticle23 (c : LocalSecurityCoverage) : Bool :=
  c.enactedByHKSAROnItsOwn && allArticle23Categories.all c.coversCategory

/-- Article 23 boundary theorem: compliance requires enactment by the HKSAR on
its own and coverage of every one of the seven enumerated categories. -/
theorem local_security_legislation23 (c : LocalSecurityCoverage) :
    (satisfiesArticle23 c = true ↔
      c.enactedByHKSAROnItsOwn = true ∧
      ∀ cat : Article23Category, c.coversCategory cat = true) ∧
    (c.enactedByHKSAROnItsOwn = false → satisfiesArticle23 c = false) ∧
    allArticle23Categories.length = 7 := by
  refine ⟨?_, ?_, rfl⟩
  · constructor
    · intro h
      simp only [satisfiesArticle23, Bool.and_eq_true, List.all_eq_true] at h
      refine ⟨h.1, ?_⟩
      intro cat
      cases cat <;> exact h.2 _ (by simp [allArticle23Categories])
    · rintro ⟨hown, hall⟩
      simp only [satisfiesArticle23, Bool.and_eq_true, List.all_eq_true]
      exact ⟨hown, fun cat _ => hall cat⟩
  · intro hown
    simp [satisfiesArticle23, hown]

/-! ## Smoke checks · positive, boundary, and counterexample cases -/

private def fullSecurityCoverage : LocalSecurityCoverage :=
  ⟨true, true, true, true, true, true, true, true⟩

-- Positive autonomy status and garrison compliance; boundary failure on interference.
example : constitutionalStatusValid ⟨true, true, true, true⟩ = true := by decide
example : constitutionalStatusValid ⟨false, true, true, true⟩ = false := by decide
example : garrisonComplies14 ⟨false, true, true, true⟩ = true := by decide
example : garrisonComplies14 ⟨true, true, true, true⟩ = false := by decide
example : garrisonComplies14 ⟨false, true, false, true⟩ = false := by decide
example : garrisonAssistancePermitted14 true true = true := by decide
example : garrisonAssistancePermitted14 true false = false := by decide
example : garrisonAssistancePermitted14 false true = false := by decide

-- Article 18: Annex III positive, autonomy-limit counterexample, missing method,
-- turmoil emergency boundary (requires both prongs + CPG order), and consultation.
example : lawInForce18 .nationalLaw
    (some ⟨true, .defence, some .promulgation, .none, false⟩) = true := by decide
example : lawInForce18 .nationalLaw
    (some ⟨true, .withinAutonomyLimits, some .legislation, .none, false⟩) = false := by decide
example : lawInForce18 .nationalLaw
    (some ⟨true, .foreignAffairs, none, .none, false⟩) = false := by decide
example : lawInForce18 .nationalLaw
    (some ⟨false, .withinAutonomyLimits, none,
      .turmoilEmergencyDeclaredByNPCSC true true, true⟩) = true := by decide
example : lawInForce18 .nationalLaw
    (some ⟨false, .withinAutonomyLimits, none,
      .turmoilEmergencyDeclaredByNPCSC true false, true⟩) = false := by decide
example : lawInForce18 .nationalLaw
    (some ⟨false, .withinAutonomyLimits, none, .stateOfWarDeclaredByNPCSC, false⟩) = false := by decide
example : annexIIIAdditionValid18 ⟨.outsideAutonomyLimits, true, false⟩ = false := by decide
example : annexIIIDeletionValid18 true true = true := by decide
example : annexIIIDeletionValid18 true false = false := by decide

-- Article 19: jurisdiction boundary and mandatory CPG → CE certificate sequence.
example : courtJurisdiction19 .actOfStateDefence = .noJurisdictionActOfState := by decide
example : actOfStateCertificateStatus19 ⟨false, false, false⟩ = .notTriggered := by decide
example : actOfStateCertificateStatus19 ⟨true, false, true⟩ = .missingCPGCertifyingDocument := by decide
example : actOfStateCertificateStatus19 ⟨true, true, false⟩ = .certificateRequired := by decide
example : actOfStateCertificateStatus19 ⟨true, true, true⟩ = .bindingOnCourts := by decide

-- Article 23: complete local coverage passes; non-local or missing category fails.
example : satisfiesArticle23 fullSecurityCoverage = true := by decide
example : satisfiesArticle23 { fullSecurityCoverage with enactedByHKSAROnItsOwn := false } = false := by decide
example : satisfiesArticle23 { fullSecurityCoverage with prohibitsTheftOfStateSecrets := false } = false := by decide

end HKLaw.ConstitutionalFoundations
