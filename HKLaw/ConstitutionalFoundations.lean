import HKLaw.Catalogue
import HKLaw.ConstitutionalReview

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
turmoil within the HKSAR endangers national unity or security and is beyond
HKSAR control, whether consultation occurred, whether local implementation is
effective, whether a garrison member abided by law, and whether local
legislation prohibits an enumerated category) are supplied explicitly by the
caller. This module records structural conditions from the 1 July 1997 Basic
Law text only; it does not adjudicate particular statutes, amendments, cases,
or external post-1997 instruments (such as the 2011 NPCSC Interpretation
`Instrument 24` on state immunity modeled in `HKLaw.CharterRights`, Annex III
`Instruments 1–5` tracked in `HKLaw.CharterAnnexIII`, or the 2024 Safeguarding
National Security Ordinance).

Cross-references in `HKLaw.Data.citations` link Article 18 to Annex III and
Article 8, and Article 84 to Article 18. Article 18(1) law-in-force dispatch
delegates pre-1997 continuity to `HKLaw.ConstitutionalReview.maintainedUnaltered8_160`
and local enactment operativity (including Article 17(2)–(3) reporting, return,
and non-retroactivity) to `HKLaw.ConstitutionalReview.operativeForEvent17`.

Official source: `Cap. A101` (1 July 1997 edition).
HKeL release: `a06088fd2679d2bf48262ac6`.
Credit: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK. The Government of the Hong Kong Special Administrative Region and relevant organisations retain intellectual property rights in the data.
HKeL links: https://www.elegislation.gov.hk/hk/capA101!en and https://www.elegislation.gov.hk/hk/capA101!zh-Hant-HK
-/

namespace HKLaw.ConstitutionalFoundations

/-! ## Citation anchors in `HKLaw.Data` · 條文交互參照索引 -/

theorem citation_18_annex3_recorded_as_mixed :
    resolve (.annex 3) = .indexed ∧
    (Data.citations.find? fun c => c.source == 18 && c.target == .annex 3) =
      some ⟨18, .annex 3, 3, 4, .mixed⟩ := by decide +kernel

theorem citation_84_18_recorded_as_scope :
    resolve (.article 18) = .indexed ∧
    (Data.citations.find? fun c => c.source == 84 && c.target == .article 18) =
      some ⟨84, .article 18, 1, 1, .scope⟩ := by decide +kernel

theorem citation_18_8_consistent_with_review :
    resolve (.article 8) = .indexed ∧
    (Data.citations.find? fun c => c.source == 18 && c.target == .article 8) =
      some ⟨18, .article 8, 1, 1, .scope⟩ :=
  ⟨by decide +kernel, ConstitutionalReview.citation_18_8_recorded_as_scope⟩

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

/-- Textual responsibility domains allocated by Articles 13 and 14. Post-1997
state-immunity policy determinations (2011 `Instrument 24`) are tracked
separately in `HKLaw.CharterRights`. -/
inductive ConstitutionalDomain where
  | foreignAffairs
  | defence
  | publicOrder
  | externalAffairsAuthorized
  deriving Repr, DecidableEq

/-- Responsible body under Articles 13 and 14. -/
inductive AuthorityBody where
  | cpg
  | hksarGovernment
  | hksarAuthorizedByCPG
  deriving Repr, DecidableEq

/-- Allocation of primary responsibility strictly under Articles 13 and 14. -/
def responsibleAuthority : ConstitutionalDomain → AuthorityBody
  | .foreignAffairs => .cpg
  | .defence => .cpg
  | .publicOrder => .hksarGovernment
  | .externalAffairsAuthorized => .hksarAuthorizedByCPG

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

/-- Eligibility under Article 14(3) for the HKSAR Government to ask the CPG for
assistance from the garrison: requires necessity and at least one covered
purpose (maintenance of public order or disaster relief), independent of whether
the HKSAR Government has already made a request. -/
def mayRequestGarrisonAssistance14
    (whenNecessary publicOrder disasterRelief : Bool) : Bool :=
  whenNecessary && (publicOrder || disasterRelief)

/-- Checks whether a qualifying Article 14(3) garrison-assistance request has
been made by the HKSAR Government to the CPG under eligible necessity and
purpose conditions. -/
def garrisonAssistanceRequested14
    (hksarGovAskedCPG whenNecessary publicOrder disasterRelief : Bool) : Bool :=
  hksarGovAskedCPG &&
    mayRequestGarrisonAssistance14 whenNecessary publicOrder disasterRelief

/-- Across Articles 13 and 14, only foreign affairs and defence are assigned
directly to the CPG. -/
theorem authority_body_cpg_iff (d : ConstitutionalDomain) :
    responsibleAuthority d = .cpg ↔ d = .foreignAffairs ∨ d = .defence := by
  cases d <;> simp [responsibleAuthority]

/-- Public order belongs to the HKSAR Government, and authorized external
affairs belong to the HKSAR as authorized by the CPG—distinct from both direct
CPG authority and unqualified HKSAR Government authority. -/
theorem authority_body_hksar_separation :
    responsibleAuthority .publicOrder = .hksarGovernment ∧
    responsibleAuthority .publicOrder ≠ .cpg ∧
    responsibleAuthority .externalAffairsAuthorized = .hksarAuthorizedByCPG ∧
    responsibleAuthority .externalAffairsAuthorized ≠ .cpg ∧
    responsibleAuthority .externalAffairsAuthorized ≠ .hksarGovernment := by
  decide

/-- Constitutional status under Articles 1, 2 and 12 fails whenever any one of
the four elements fails. -/
theorem constitutional_status_valid_iff (s : AutonomyStatus) :
    constitutionalStatusValid s = true ↔
      s.inalienablePartOfPRC = true ∧
      s.directlyUnderCPG = true ∧
      s.highDegreeOfAutonomy = true ∧
      s.executiveLegislativeIndependentJudicial = true := by
  simp [constitutionalStatusValid, Bool.and_eq_true, and_assoc]

/-- Garrison compliance under Article 14 requires non-interference, obedience
to both national and HKSAR laws, and CPG funding; violating any single duty
defeats compliance. -/
theorem garrison_compliance_requires_all_four (g : GarrisonFacts) :
    garrisonComplies14 g = true ↔
      g.interferesLocalAffairs = false ∧
      g.abidesNationalLaws = true ∧
      g.abidesHKSARLaws = true ∧
      g.expenditureBorneByCPG = true := by
  simp [garrisonComplies14, Bool.and_eq_true, and_assoc]

/-- Eligibility to ask the CPG for garrison assistance under Article 14(3) holds
iff necessity and at least one statutory purpose (public order or disaster
relief) are present, prior to any request being made. -/
theorem garrison_assistance_eligible_iff14
    (whenNecessary publicOrder disasterRelief : Bool) :
    mayRequestGarrisonAssistance14 whenNecessary publicOrder disasterRelief = true ↔
      whenNecessary = true ∧
      (publicOrder = true ∨ disasterRelief = true) := by
  simp [mayRequestGarrisonAssistance14, Bool.and_eq_true, Bool.or_eq_true]

/-- Eligibility to request garrison assistance under Article 14(3) is distinct
from an existing request: a qualifying need and purpose satisfy
`mayRequestGarrisonAssistance14` while `garrisonAssistanceRequested14` remains
`false` until the HKSAR Government has asked the CPG. -/
theorem garrison_assistance_eligible_before_request14
    (whenNecessary publicOrder disasterRelief : Bool)
    (hNec : whenNecessary = true)
    (hPurp : publicOrder = true ∨ disasterRelief = true) :
    mayRequestGarrisonAssistance14 whenNecessary publicOrder disasterRelief = true ∧
    garrisonAssistanceRequested14 false whenNecessary publicOrder disasterRelief = false := by
  refine ⟨(garrison_assistance_eligible_iff14 _ _ _).mpr ⟨hNec, hPurp⟩, ?_⟩
  simp [garrisonAssistanceRequested14]

/-- An active qualifying garrison-assistance request under Article 14(3)
requires an HKSAR Government request to the CPG together with necessity and at
least one statutory purpose (public order or disaster relief). -/
theorem garrison_assistance_requires_request_necessity_and_purpose
    (hksarGovAskedCPG whenNecessary publicOrder disasterRelief : Bool) :
    garrisonAssistanceRequested14 hksarGovAskedCPG whenNecessary publicOrder disasterRelief = true ↔
      hksarGovAskedCPG = true ∧
      whenNecessary = true ∧
      (publicOrder = true ∨ disasterRelief = true) := by
  simp [garrisonAssistanceRequested14, mayRequestGarrisonAssistance14,
    Bool.and_eq_true, Bool.or_eq_true]

/-- Without an HKSAR request, necessity, or a covered purpose (public order or
disaster relief), no active qualifying garrison-assistance request exists under
Article 14(3). -/
theorem garrison_assistance_blocked_if_unrequested_or_unnecessary_or_other_purpose
    (hksarGovAskedCPG whenNecessary publicOrder disasterRelief : Bool)
    (h : hksarGovAskedCPG = false ∨ whenNecessary = false ∨
      (publicOrder = false ∧ disasterRelief = false)) :
    garrisonAssistanceRequested14 hksarGovAskedCPG whenNecessary publicOrder disasterRelief = false := by
  rcases h with hReq | hNec | ⟨hPub, hDis⟩
  · simp [garrisonAssistanceRequested14, hReq]
  · simp [garrisonAssistanceRequested14, mayRequestGarrisonAssistance14, hNec]
  · simp [garrisonAssistanceRequested14, mayRequestGarrisonAssistance14, hPub, hDis]

/-! ## Article 18 · laws in force, Annex III, and emergency national laws · 在香港特區實行的法律、附件三及緊急狀態

Paired statutory text (`Article 18`, `Cap. A101`, `BL18`, 1 July 1997 edition):
- EN: "Article 18 The laws in force in the Hong Kong Special Administrative Region shall be this Law, the laws previously in force in Hong Kong as provided for in Article 8 of this Law, and the laws enacted by the legislature of the Region. National laws shall not be applied in the Hong Kong Special Administrative Region except for those listed in Annex III to this Law. The laws listed therein shall be applied locally by way of promulgation or legislation by the Region. The Standing Committee of the National People’s Congress may add to or delete from the list of laws in Annex III after consulting its Committee for the Basic Law of the Hong Kong Special Administrative Region and the government of the Region. Laws listed in Annex III to this Law shall be confined to those relating to defence and foreign affairs as well as other matters outside the limits of the autonomy of the Region as specified by this Law. In the event that the Standing Committee of the National People’s Congress decides to declare a state of war or, by reason of turmoil within the Hong Kong Special Administrative Region which endangers national unity or security and is beyond the control of the government of the Region, decides that the Region is in a state of emergency, the Central People’s Government may issue an order applying the relevant national laws in the Region."
- ZH: 「第十八條 在香港特別行政區實行的法律為本法以及本法第八條規定的香港原有法律和香港特別行政區立法機關制定的法律。 全國性法律除列於本法附件三者外，不在香港特別行政區實施。凡列於本法附件三之法律，由香港特別行政區在當地公布或立法實施。 全國人民代表大會常務委員會在徵詢其所屬的香港特別行政區基本法委員會和香港特別行政區政府的意見後，可對列於本法附件三的法律作出增減，任何列入附件三的法律，限於有關國防、外交和其他按本法規定不屬於香港特別行政區自治範圍的法律。 全國人民代表大會常務委員會決定宣布戰爭狀態或因香港特別行政區內發生香港特別行政區政府不能控制的危及國家統一或安全的動亂而決定香港特別行政區進入緊急狀態，中央人民政府可發布命令將有關全國性法律在香港特別行政區實施。」

Post-1997 Annex III listing changes (`Instruments 1–5`) and local
implementation records are tracked separately in `HKLaw.CharterAnnexIII`.
-/

inductive LocalApplicationMethod where
  | promulgation
  | legislation
  deriving Repr, DecidableEq

/-- Local promulgation or legislation implementing an Annex III national law,
tracking separately whether the local measure is effective. -/
structure LocalImplementation18 where
  method : LocalApplicationMethod
  effectiveLocally : Bool
  deriving Repr, DecidableEq

def localImplementationEffective18 : Option LocalImplementation18 → Bool
  | none => false
  | some impl => impl.effectiveLocally

inductive NationalLawSubject where
  | defence
  | foreignAffairs
  | outsideAutonomyLimits
  | withinAutonomyLimits
  deriving Repr, DecidableEq

/-- Article 18(4) emergency trigger basis. Turmoil emergencies require all
three statutory conditions: turmoil within the HKSAR, endangering national
unity or security, and beyond the control of the HKSAR Government. -/
inductive EmergencyBasis where
  | none
  | stateOfWarDeclaredByNPCSC
  | turmoilEmergencyDeclaredByNPCSC
      (turmoilWithinHKSAR endangersUnityOrSecurity beyondHKSARControl : Bool)
  deriving Repr, DecidableEq

structure AnnexIIIAmendmentFacts where
  subject : NationalLawSubject
  consultedBasicLawCommittee : Bool
  consultedHKSARGovernment : Bool
  deriving Repr, DecidableEq

structure NationalLawApplicationFacts where
  listedInAnnexIII : Bool
  subject : NationalLawSubject
  localImplementation : Option LocalImplementation18
  emergencyBasis : EmergencyBasis
  cpgOrderIssued : Bool
  relevantLawCoveredByCPGOrder : Bool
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

/-- Valid deletion from Annex III: both consultations completed (no subject-scope
restriction applies to deletions under Article 18(3)). -/
def annexIIIDeletionValid18
    (consultedBasicLawCommittee consultedHKSARGovernment : Bool) : Bool :=
  annexIIIConsultationMet18 consultedBasicLawCommittee consultedHKSARGovernment

/-- Emergency trigger by the NPCSC under Article 18(4). -/
def emergencyTriggered18 : EmergencyBasis → Bool
  | .none => false
  | .stateOfWarDeclaredByNPCSC => true
  | .turmoilEmergencyDeclaredByNPCSC turmoilWithinHKSAR endangersUnityOrSecurity beyondHKSARControl =>
    turmoilWithinHKSAR && endangersUnityOrSecurity && beyondHKSARControl

/-- Ordinary Annex III route under Article 18(2)–(3): listed, eligible subject,
and locally implemented by an effective promulgation or enactment. -/
def annexIIIApplied18 (f : NationalLawApplicationFacts) : Bool :=
  f.listedInAnnexIII &&
  annexIIISubjectEligible18 f.subject &&
  localImplementationEffective18 f.localImplementation

/-- Emergency order route under Article 18(4): NPCSC declaration of war or
qualifying turmoil emergency, a CPG order issued, and the relevant national law
covered by that order. -/
def emergencyOrderApplied18 (f : NationalLawApplicationFacts) : Bool :=
  emergencyTriggered18 f.emergencyBasis &&
  f.cpgOrderIssued &&
  f.relevantLawCoveredByCPGOrder

/-- Whether a national law satisfies Article 18(2)–(4) to apply in the HKSAR. -/
def nationalLawApplies18 (f : NationalLawApplicationFacts) : Bool :=
  annexIIIApplied18 f || emergencyOrderApplied18 f

/-- Input for the full Article 18(1)–(4) law-in-force dispatch. Pre-1997
continuity delegates to `HKLaw.ConstitutionalReview.maintainedUnaltered8_160`,
and local enactments delegate to `HKLaw.ConstitutionalReview.operativeForEvent17`.
Local repeal or expiry outside Articles 8, 17 and 160 is outside this model. -/
inductive LawInForceInput where
  | basicLaw
  | previouslyInForceArt8 (facts : ConstitutionalReview.Pre1997LawFacts)
  | enactedByLegislature (facts : ConstitutionalReview.EnactedLaw17)
      (eventTick returnTick : Nat) (eventCoveredByLocalLawRetroactivity : Bool)
  | nationalLaw (facts : NationalLawApplicationFacts)
  deriving Repr, DecidableEq

/-- Unified Article 18(1)–(4) gate without unconditionally admitting pre-1997
laws or local enactments. -/
def lawInForce18 : LawInForceInput → Bool
  | .basicLaw => true
  | .previouslyInForceArt8 f => ConstitutionalReview.maintainedUnaltered8_160 f
  | .enactedByLegislature f eventTick returnTick covered =>
    ConstitutionalReview.operativeForEvent17 f eventTick returnTick covered
  | .nationalLaw f => nationalLawApplies18 f

/-- Consistent with `ConstitutionalReview.declaration1997_blocks_adoption_and_maintenance`,
a pre-1997 law declared contravening at 1997 is never in force under Article 18(1). -/
theorem pre1997_declared_contravening_not_in_force18
    (f : ConstitutionalReview.Pre1997LawFacts)
    (declared : f.declaredContraveningAt1997 = true) :
    lawInForce18 (.previouslyInForceArt8 f) = false :=
  (ConstitutionalReview.declaration1997_blocks_adoption_and_maintenance f declared).2

/-- Consistent with `ConstitutionalReview.discovered_conflict_triggers_160_and_bars_maintenance8`,
an adopted pre-1997 law later discovered contravening is not maintained
unaltered under Article 18(1). -/
theorem pre1997_discovered_conflict_not_in_force18
    (f : ConstitutionalReview.Pre1997LawFacts)
    (adopted : ConstitutionalReview.adoptedAtEstablishment160_1 f = true)
    (discovered : f.laterDiscoveredContravening = true) :
    lawInForce18 (.previouslyInForceArt8 f) = false :=
  (ConstitutionalReview.discovered_conflict_triggers_160_and_bars_maintenance8
    f adopted discovered).2

/-- Consistent with `ConstitutionalReview.reporting_does_not_affect_entry_into_force`,
record reporting under Article 17(2) does not change whether a local enactment
is in force under Article 18(1). -/
theorem enacted_reporting_does_not_change_in_force18
    (f : ConstitutionalReview.EnactedLaw17)
    (eventTick returnTick : Nat) (covered : Bool) :
    lawInForce18 (.enactedByLegislature { f with reportedForRecord := false }
        eventTick returnTick covered) =
      lawInForce18 (.enactedByLegislature { f with reportedForRecord := true }
        eventTick returnTick covered) := rfl

/-- Consistent with Article 17(3), a validly returned local enactment is not in
force under Article 18(1) at or after `returnTick`. -/
theorem enacted_returned_not_in_force_from_return18
    (f : ConstitutionalReview.EnactedLaw17)
    (eventTick returnTick : Nat) (covered : Bool)
    (ret : ConstitutionalReview.validReturn17_3 f = true)
    (hAtOrAfter : returnTick ≤ eventTick) :
    lawInForce18 (.enactedByLegislature f eventTick returnTick covered) = false := by
  unfold lawInForce18 ConstitutionalReview.operativeForEvent17
  cases hEnt : ConstitutionalReview.enteredIntoForceAt17_2 f eventTick <;>
    simp [ret, hAtOrAfter]

/-- Outside an emergency, Annex III membership alone without local
implementation never makes a national law apply. -/
theorem national_law_listing_alone_insufficient18
    (f : NationalLawApplicationFacts)
    (hNoImpl : f.localImplementation = none)
    (hNoEmerg : emergencyTriggered18 f.emergencyBasis = false) :
    nationalLawApplies18 f = false := by
  simp [nationalLawApplies18, annexIIIApplied18, emergencyOrderApplied18,
    localImplementationEffective18, hNoImpl, hNoEmerg]

/-- Outside an emergency, a local promulgation or enactment that is not yet
effective locally does not make an Annex III law apply. -/
theorem national_law_ineffective_local_impl_insufficient18
    (f : NationalLawApplicationFacts) (impl : LocalImplementation18)
    (hImpl : f.localImplementation = some impl)
    (hNotEff : impl.effectiveLocally = false)
    (hNoEmerg : emergencyTriggered18 f.emergencyBasis = false) :
    nationalLawApplies18 f = false := by
  simp [nationalLawApplies18, annexIIIApplied18, emergencyOrderApplied18,
    localImplementationEffective18, hImpl, hNotEff, hNoEmerg]

/-- A turmoil emergency under Article 18(4) fails whenever any one of the three
statutory criteria (within HKSAR, endangers unity/security, beyond HKSAR
control) is absent. -/
theorem turmoil_emergency_requires_all_three_conditions18
    (turmoilWithinHKSAR endangersUnityOrSecurity beyondHKSARControl : Bool)
    (h : turmoilWithinHKSAR = false ∨ endangersUnityOrSecurity = false ∨
      beyondHKSARControl = false) :
    emergencyTriggered18 (.turmoilEmergencyDeclaredByNPCSC
      turmoilWithinHKSAR endangersUnityOrSecurity beyondHKSARControl) = false := by
  rcases h with hw | he | hb
  · simp [emergencyTriggered18, hw]
  · simp [emergencyTriggered18, he]
  · simp [emergencyTriggered18, hb]

/-- An unlisted national law cannot apply even during war or emergency unless
the CPG both issues an order and covers that relevant national law in the order. -/
theorem emergency_requires_cpg_order_and_coverage18
    (f : NationalLawApplicationFacts)
    (hNotListed : f.listedInAnnexIII = false)
    (h : f.cpgOrderIssued = false ∨ f.relevantLawCoveredByCPGOrder = false) :
    nationalLawApplies18 f = false := by
  rcases h with hOrd | hCov
  · simp [nationalLawApplies18, annexIIIApplied18, emergencyOrderApplied18, hNotListed, hOrd]
  · simp [nationalLawApplies18, annexIIIApplied18, emergencyOrderApplied18, hNotListed, hCov]

/-- Asymmetry between Articles 18(2)–(3) and 18(4): a valid emergency order
applies a relevant national law even when it is unlisted, lacks local
implementation, and falls within HKSAR autonomy limits. -/
theorem emergency_order_bypasses_annexIII_subject_limit18
    (f : NationalLawApplicationFacts)
    (hEmerg : emergencyOrderApplied18 f = true) :
    nationalLawApplies18
      { f with
        listedInAnnexIII := false
        subject := .withinAutonomyLimits
        localImplementation := none } = true := by
  simp [nationalLawApplies18, emergencyOrderApplied18] at hEmerg ⊢
  exact Or.inr hEmerg

/-- Subject-scope asymmetry in Article 18(3): adding a law to Annex III
requires both consultations AND a subject outside autonomy limits, whereas
deleting from Annex III requires the consultations only. -/
theorem annexIII_addition_vs_deletion_asymmetry18
    (subj : NationalLawSubject) (cBLC cGov : Bool) :
    (annexIIIAdditionValid18 ⟨subj, cBLC, cGov⟩ = true ↔
      annexIIIDeletionValid18 cBLC cGov = true ∧ annexIIISubjectEligible18 subj = true) ∧
    (cBLC = true → cGov = true →
      annexIIIDeletionValid18 cBLC cGov = true ∧
      annexIIIAdditionValid18 ⟨.withinAutonomyLimits, cBLC, cGov⟩ = false) ∧
    (annexIIIDeletionValid18 cBLC cGov = false →
      annexIIIAdditionValid18 ⟨subj, cBLC, cGov⟩ = false) := by
  refine ⟨?_, ?_, ?_⟩
  · simp [annexIIIAdditionValid18, annexIIIDeletionValid18, Bool.and_eq_true]
  · intro hBLC hGov
    simp [annexIIIAdditionValid18, annexIIIDeletionValid18,
      annexIIIConsultationMet18, annexIIISubjectEligible18, hBLC, hGov]
  · intro hDel
    simp only [annexIIIDeletionValid18] at hDel
    simp [annexIIIAdditionValid18, hDel]

/-- Outside an emergency order, a national law applies only via an eligible,
locally effective Annex III listing. -/
theorem national_law_applies_outside_emergency_requires_annexIII18
    (f : NationalLawApplicationFacts)
    (hNoOrder : emergencyOrderApplied18 f = false)
    (hApplies : nationalLawApplies18 f = true) :
    f.listedInAnnexIII = true ∧
    annexIIISubjectEligible18 f.subject = true ∧
    localImplementationEffective18 f.localImplementation = true := by
  simp [nationalLawApplies18, hNoOrder, annexIIIApplied18, Bool.and_eq_true, and_assoc] at hApplies
  exact hApplies

/-! ## Article 19 · independent judicial power and act-of-state certificate · 獨立司法權及國家行為證明文件

Paired statutory text (`Article 19`, `Cap. A101`, `BL19`, 1 July 1997 edition):
- EN: "Article 19 The Hong Kong Special Administrative Region shall be vested with independent judicial power, including that of final adjudication. The courts of the Hong Kong Special Administrative Region shall have jurisdiction over all cases in the Region, except that the restrictions on their jurisdiction imposed by the legal system and principles previously in force in Hong Kong shall be maintained. The courts of the Hong Kong Special Administrative Region shall have no jurisdiction over acts of state such as defence and foreign affairs. The courts of the Region shall obtain a certificate from the Chief Executive on questions of fact concerning acts of state such as defence and foreign affairs whenever such questions arise in the adjudication of cases. This certificate shall be binding on the courts. Before issuing such a certificate, the Chief Executive shall obtain a certifying document from the Central People’s Government."
- ZH: 「第十九條 香港特別行政區享有獨立的司法權和終審權。 香港特別行政區法院除繼續保持香港原有法律制度和原則對法院審判權所作的限制外，對香港特別行政區所有的案件均有審判權。 香港特別行政區法院對國防、外交等國家行為無管轄權。香港特別行政區法院在審理案件中遇有涉及國防、外交等國家行為的事實問題，應取得行政長官就該等問題發出的證明文件，上述文件對法院有約束力。行政長官在發出證明文件前，須取得中央人民政府的證明書。」

The 2011 NPCSC Interpretation on state immunity (`Instrument 24`) is an
external post-1997 instrument modeled separately in `HKLaw.CharterRights`.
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

/-- Jurisdiction determination under Article 19(2)–(3). -/
def courtJurisdiction19 : CaseCategory → JurisdictionDecision
  | .ordinaryCase => .exercisesJurisdiction
  | .priorRestrictionBarred => .barredByPriorRestriction
  | .actOfStateDefence | .actOfStateForeignAffairs | .actOfStateOther =>
    .noJurisdictionActOfState

/-- Caller-supplied facts for the Article 19(3) certificate sequence, separating
whether the court is adjudicating a case from whether a question of fact
concerning an act of state has arisen. -/
structure ActOfStateQuestionFacts where
  adjudicatingCase : Bool
  questionOfFactOnActOfState : Bool
  cpgCertifyingDocumentObtained : Bool
  ceCertificateIssued : Bool
  deriving Repr, DecidableEq

/-- Distinct states of the Article 19(3) Chief Executive certificate sequence. -/
inductive ActOfStateCertificateStatus where
  | notTriggered
  | awaitingCPGCertifyingDocument
  | issuedWithoutCPGCertifyingDocument
  | awaitingCECertificate
  | bindingOnCourts
  deriving Repr, DecidableEq

/-- Mandatory Chief Executive certificate sequence under Article 19(3):
when a question of fact concerning an act of state arises in the adjudication
of a case, the CE must obtain a certifying document from the CPG before issuing
a certificate that binds the courts. -/
def actOfStateCertificateStatus19 (f : ActOfStateQuestionFacts) : ActOfStateCertificateStatus :=
  if !(f.adjudicatingCase && f.questionOfFactOnActOfState) then
    .notTriggered
  else if !f.cpgCertifyingDocumentObtained then
    if f.ceCertificateIssued then
      .issuedWithoutCPGCertifyingDocument
    else
      .awaitingCPGCertifyingDocument
  else if !f.ceCertificateIssued then
    .awaitingCECertificate
  else
    .bindingOnCourts

/-- Under Article 19(3), HKSAR courts have no jurisdiction over any act of
state category. -/
theorem court_jurisdiction_act_of_state_barred19 (cat : CaseCategory)
    (h : cat = .actOfStateDefence ∨ cat = .actOfStateForeignAffairs ∨ cat = .actOfStateOther) :
    courtJurisdiction19 cat = .noJurisdictionActOfState := by
  rcases h with rfl | rfl | rfl <;> rfl

/-- The Article 19(3) certificate duty is not triggered unless the court is
both adjudicating a case and facing a question of fact on an act of state. -/
theorem certificate_not_triggered_without_both19 (f : ActOfStateQuestionFacts)
    (h : f.adjudicatingCase = false ∨ f.questionOfFactOnActOfState = false) :
    actOfStateCertificateStatus19 f = .notTriggered := by
  rcases h with hAdj | hQ
  · simp [actOfStateCertificateStatus19, hAdj]
  · simp [actOfStateCertificateStatus19, hQ]

/-- Without a certifying document from the CPG, no status in the Article 19(3)
sequence can bind the courts. -/
theorem certificate_without_cpg_document_never_binds19 (f : ActOfStateQuestionFacts)
    (hNoCPG : f.cpgCertifyingDocumentObtained = false) :
    actOfStateCertificateStatus19 f ≠ .bindingOnCourts := by
  cases f with
  | mk adj q cpg ce =>
    simp only at hNoCPG
    subst hNoCPG
    cases adj <;> cases q <;> cases ce <;> simp [actOfStateCertificateStatus19]

/-- A Chief Executive certificate purported to be issued without first
obtaining a CPG certifying document yields a distinct defective state that is
not binding on the courts. -/
theorem premature_ce_certificate_distinct_from_binding19 (f : ActOfStateQuestionFacts)
    (hAdj : f.adjudicatingCase = true)
    (hQ : f.questionOfFactOnActOfState = true)
    (hNoCPG : f.cpgCertifyingDocumentObtained = false)
    (hCE : f.ceCertificateIssued = true) :
    actOfStateCertificateStatus19 f = .issuedWithoutCPGCertifyingDocument ∧
    actOfStateCertificateStatus19 f ≠ .bindingOnCourts := by
  simp [actOfStateCertificateStatus19, hAdj, hQ, hNoCPG, hCE]

/-- An Article 19(3) certificate binds the courts iff a question of fact on an
act of state arises in adjudication, the CE obtained a CPG certifying document,
and the CE issued the certificate. -/
theorem act_of_state_certificate_binding_iff19 (f : ActOfStateQuestionFacts) :
    actOfStateCertificateStatus19 f = .bindingOnCourts ↔
      f.adjudicatingCase = true ∧
      f.questionOfFactOnActOfState = true ∧
      f.cpgCertifyingDocumentObtained = true ∧
      f.ceCertificateIssued = true := by
  cases f with
  | mk adj q cpg ce =>
    cases adj <;> cases q <;> cases cpg <;> cases ce <;>
      simp [actOfStateCertificateStatus19]

/-! ## Article 23 · HKSAR enactment of national security laws on its own · 自行立法維護國家安全

Paired statutory text (`Article 23`, `Cap. A101`, `BL23`, 1 July 1997 edition):
- EN: "Article 23 The Hong Kong Special Administrative Region shall enact laws on its own to prohibit any act of treason, secession, sedition, subversion against the Central People’s Government, or theft of state secrets, to prohibit foreign political organizations or bodies from conducting political activities in the Region, and to prohibit political organizations or bodies of the Region from establishing ties with foreign political organizations or bodies."
- ZH: 「第二十三條 香港特別行政區應自行立法禁止任何叛國、分裂國家、煽動叛亂、顛覆中央人民政府及竊取國家機密的行為，禁止外國的政治性組織或團體在香港特別行政區進行政治活動，禁止香港特別行政區的政治性組織或團體與外國的政治性組織或團體建立聯繫。」

This models only the seven categories in the 1 July 1997 text of Article 23.
Post-1997 enactments (such as the 2024 Safeguarding National Security
Ordinance) are external instruments not evaluated here.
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

theorem article23_categories_nodup_and_length :
    allArticle23Categories.Nodup ∧ allArticle23Categories.length = 7 := by
  decide

/-- Enactment by the HKSAR on its own is necessary under Article 23 even when
all seven categories are otherwise covered. -/
theorem article23_requires_local_enactment (c : LocalSecurityCoverage)
    (h : c.enactedByHKSAROnItsOwn = false) :
    satisfiesArticle23 c = false := by
  simp [satisfiesArticle23, h]

/-- Omitting any single one of the seven enumerated categories defeats
Article 23 coverage regardless of local enactment and all other categories. -/
theorem article23_missing_category_defeats_compliance
    (c : LocalSecurityCoverage) (cat : Article23Category)
    (h : c.coversCategory cat = false) :
    satisfiesArticle23 c = false := by
  have hmem : cat ∈ allArticle23Categories := by
    cases cat <;> simp [allArticle23Categories]
  cases hEq : satisfiesArticle23 c with
  | false => rfl
  | true =>
    simp only [satisfiesArticle23, Bool.and_eq_true, List.all_eq_true] at hEq
    have hc := hEq.2 cat hmem
    rw [h] at hc
    cases hc

/-- Article 23 completeness characterization: satisfaction holds iff enacted
by the HKSAR on its own and every one of the seven enumerated categories is
covered. -/
theorem article23_complete_iff (c : LocalSecurityCoverage) :
    satisfiesArticle23 c = true ↔
      c.enactedByHKSAROnItsOwn = true ∧
      ∀ cat : Article23Category, c.coversCategory cat = true := by
  constructor
  · intro h
    simp only [satisfiesArticle23, Bool.and_eq_true, List.all_eq_true] at h
    refine ⟨h.1, ?_⟩
    intro cat
    cases cat <;> exact h.2 _ (by simp [allArticle23Categories])
  · rintro ⟨hown, hall⟩
    simp only [satisfiesArticle23, Bool.and_eq_true, List.all_eq_true]
    exact ⟨hown, fun cat _ => hall cat⟩

end HKLaw.ConstitutionalFoundations
