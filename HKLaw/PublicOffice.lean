import HKLaw.Catalogue
import HKLaw.Constitution

/-!
# Executive Council, judicial, civil-service and oath gates in Chapter IV

The predicates below test only the stated constitutional conditions in
Articles 55, 56, 90(1), 92, 99, 101 and 104 of the Basic Law. They do not
confer office, adjudicate professional competence, or assess separate
requirements imposed by local ordinances or civil-service regulations.
Text and pinpoints: https://www.basiclaw.gov.hk/en/basiclaw/chapter4.html
and https://www.basiclaw.gov.hk/tc/basiclaw/chapter4.html
-/

namespace HKLaw.PublicOffice
open Constitution

/-! ## Article 55 · Executive Council pool, personal status and term cap · 行政會議成員委任、資格與任期上限

Paired statutory text (`Cap. A101`, `BL55`, 1 July 1997 edition):
- EN: "Members of the Executive Council of the Hong Kong Special Administrative
  Region shall be appointed by the Chief Executive from among the principal
  officials of the executive authorities, members of the Legislative Council and
  public figures. Their appointment or removal shall be decided by the Chief
  Executive. The term of office of members of the Executive Council shall not
  extend beyond the expiry of the term of office of the Chief Executive who
  appoints them. Members of the Executive Council of the Hong Kong Special
  Administrative Region shall be Chinese citizens who are permanent residents of
  the Region with no right of abode in any foreign country. The Chief Executive
  may, as he or she deems necessary, invite other persons concerned to sit in on
  meetings of the Council."
- ZH: 「香港特別行政區行政會議的成員由行政長官從行政機關的主要官員、立法會議員和社會人士中委任，
  其任免由行政長官決定。行政會議成員的任期應不超過委任他的行政長官的任期。香港特別行政區行政會議
  成員由在外國無居留權的香港特別行政區永久性居民中的中國公民擔任。行政長官認為必要時可邀請有關
  人士列席會議。」
-/

inductive ExCoSource55 where
  | principalOfficial
  | legcoMember
  | publicFigure
  deriving Repr, DecidableEq, BEq

/-- Article 55(2) applies the shared nationality and permanent-residence test
without an age floor or a 15- or 20-year continuous-residence threshold. -/
def excoPersonal55 (p : Facts) : Bool :=
  sharedStatus p

/-- Article 55(1). Dates or abstract time ticks satisfy `memberStart < memberEnd`.
The member's term cannot outlast the term of the appointing Chief Executive. -/
def excoAppointment55 (p : Facts) (_pool : ExCoSource55) (appointedByCE : Bool)
    (memberStart memberEnd appointingCEEnd : Nat) : Bool :=
  appointedByCE && excoPersonal55 p &&
    decide (memberStart < memberEnd ∧ memberEnd ≤ appointingCEEnd)

/-- Article 55(3) allows the Chief Executive, as deemed necessary, to invite
other persons concerned to sit in on meetings without making them members under
Article 55(1)–(2). -/
def maySitIn55_3 (invitedByCE deemedNecessary personConcerned : Bool) : Bool :=
  invitedByCE && deemedNecessary && personConcerned

theorem principalOfficial61_implies_exco55 {p : Facts}
    (h : principalOfficial61 p = true) : excoPersonal55 p = true := by
  simp only [principalOfficial61, excoPersonal55, Bool.and_eq_true] at h ⊢
  exact h.1

theorem chiefExecutive44_implies_exco55 {p : Facts}
    (h : chiefExecutive44 p = true) : excoPersonal55 p = true :=
  principalOfficial61_implies_exco55 (article44_implies_article61 h)

theorem exco_qualification_chain_strict :
    let adultNewPR : Facts := ⟨true, true, false, 25, 7⟩
    let fifteenYearPR : Facts := ⟨true, true, false, 35, 15⟩
    let fortyTwentyPR : Facts := ⟨true, true, false, 40, 20⟩
    excoPersonal55 adultNewPR = true ∧
    principalOfficial61 adultNewPR = false ∧
    principalOfficial61 fifteenYearPR = true ∧
    chiefExecutive44 fifteenYearPR = false ∧
    chiefExecutive44 fortyTwentyPR = true := by decide

theorem exco_expires_with_appointing_ce {p : Facts} {pool : ExCoSource55}
    {appointed : Bool} {s e ceEnd : Nat}
    (h : excoAppointment55 p pool appointed s e ceEnd = true) :
    e ≤ ceEnd := by
  simp only [excoAppointment55, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.2.2

theorem sitIn55_needs_no_sharedStatus (p : Facts) :
    excoPersonal55 { p with chineseCitizen := false } = false ∧
    maySitIn55_3 true true true = true ∧
    maySitIn55_3 true true false = false := by
  simp [excoPersonal55, sharedStatus, maySitIn55_3]

/-! ## Article 56 · mandatory consultation, three carve-outs and record duty · 徵詢行政會議意見、三項例外及記錄理由

Paired statutory text (`Cap. A101`, `BL56`, 1 July 1997 edition):
- EN: "The Executive Council of the Hong Kong Special Administrative Region
  shall be presided over by the Chief Executive. Except for the appointment,
  removal and disciplining of officials and the adoption of measures in
  emergencies, the Chief Executive shall consult the Executive Council before
  making important policy decisions, introducing bills to the Legislative
  Council, making subordinate legislation, or dissolving the Legislative
  Council. If the Chief Executive does not accept a majority opinion of the
  Executive Council, he or she shall put the specific reasons on record."
- ZH: 「香港特別行政區行政會議由行政長官主持。行政長官在作出重要決策、向立法會提交法案、制定附屬
  法規和解散立法會前，須徵詢行政會議的意見，但人事任免、紀律制裁和緊急情況下採取的措施除外。行政
  長官如不採納行政會議多數成員的意見，應將具體理由記錄在案。」
-/

inductive Action56 where
  | importantPolicy
  | introduceBill
  | makeSubordinateLegislation
  | dissolveLegCo
  deriving Repr, DecidableEq, BEq

structure CarveOut56 where
  appointmentOrRemovalOfOfficials : Bool
  discipliningOfOfficials : Bool
  emergencyMeasure : Bool
  deriving Repr, DecidableEq

def CarveOut56.any (c : CarveOut56) : Bool :=
  c.appointmentOrRemovalOfOfficials || c.discipliningOfOfficials || c.emergencyMeasure

/-- Article 56(2) requires prior consultation on the four listed actions
unless one of the three express carve-outs applies. -/
def mustConsultExCo56 (_act : Action56) (c : CarveOut56) : Bool :=
  !c.any

structure Decision56 where
  action : Action56
  carveOut : CarveOut56
  consultedExCo : Bool
  majorityOpinionFormed : Bool
  acceptedMajorityOpinion : Bool
  specificReasonsRecorded : Bool
  deriving Repr, DecidableEq

/-- Article 56(2) and (3) combined: consult whenever mandatory, and put
specific reasons on record whenever an Executive Council majority opinion
is not accepted. -/
def compliesWith56 (d : Decision56) : Bool :=
  (!mustConsultExCo56 d.action d.carveOut || d.consultedExCo) &&
    (!(d.consultedExCo && d.majorityOpinionFormed && !d.acceptedMajorityOpinion) ||
      d.specificReasonsRecorded)

theorem carveOut_relieves_consultation_duty (act : Action56) (c : CarveOut56)
    (exempt : c.any = true) :
    mustConsultExCo56 act c = false := by
  simp [mustConsultExCo56, exempt]

theorem majority_rejection_requires_record (d : Decision56)
    (consulted : d.consultedExCo = true)
    (majority : d.majorityOpinionFormed = true)
    (rejected : d.acceptedMajorityOpinion = false)
    (unrecorded : d.specificReasonsRecorded = false) :
    compliesWith56 d = false := by
  simp [compliesWith56, consulted, majority, rejected, unrecorded]

/-- On the Article 49 → 50 ground-incorporation dissolution route, Article 50
independently requires Executive Council consultation unconditionally. -/
theorem dissolution50_ground_consults_exco {f : BillFacts}
    (h : dissolutionRoute .ground f = true) :
    f.executiveCouncilConsulted = true :=
  (ground_needs_both_consultations h).2

/-! ## Articles 89, 90(1)–(2) and 92 · four distinct judicial regimes · 四類司法職位的任免與資格區分

Paired statutory text (`Cap. A101`, `BL89`, `BL90` and `BL92`, 1 July 1997 edition):
- EN (`Article 89`): "A judge of a court of the Hong Kong Special Administrative
  Region may only be removed for inability to discharge his or her duties, or
  for misbehaviour, by the Chief Executive on the recommendation of a tribunal
  appointed by the Chief Justice of the Court of Final Appeal and consisting of
  not fewer than three local judges. The Chief Justice of the Court of Final
  Appeal of the Hong Kong Special Administrative Region may be investigated only
  for inability to discharge his or her duties, or for misbehaviour, by a
  tribunal appointed by the Chief Executive and consisting of not fewer than
  five local judges and may be removed by the Chief Executive on the
  recommendation of the tribunal and in accordance with the procedures
  prescribed in this Law."
- ZH (`第八十九條`): 「香港特別行政區法院的法官只有在無力履行職責或行為不檢的情況下，行政長官才可
  根據終審法院首席法官任命的不少於三名當地法官組成的審議庭的建議，予以免職。香港特別行政區終審
  法院的首席法官只有在無力履行職責或行為不檢的情況下，行政長官才可任命不少於五名當地法官組成的
  審議庭進行審議，並可根據其建議，依照本法規定的程序，予以免職。」
- EN (`Article 90`): "The Chief Justice of the Court of Final Appeal and the
  Chief Judge of the High Court of the Hong Kong Special Administrative Region
  shall be Chinese citizens who are permanent residents of the Region with no
  right of abode in any foreign country. In the case of the appointment or
  removal of judges of the Court of Final Appeal and the Chief Judge of the High
  Court of the Hong Kong Special Administrative Region, the Chief Executive
  shall, in addition to following the procedures prescribed in Articles 88 and
  89 of this Law, obtain the endorsement of the Legislative Council and report
  such appointment or removal to the Standing Committee of the National People’s
  Congress for the record."
- ZH (`第九十條`): 「香港特別行政區終審法院和高等法院的首席法官，應由在外國無居留權的香港特別
  行政區永久性居民中的中國公民擔任。除本法第八十八條和第八十九條規定的程序外，香港特別行政區終審
  法院的法官和高等法院首席法官的任命或免職，還須由行政長官徵得立法會同意，並報全國人民代表大會
  常務委員會備案。」
- EN (`Article 92`): "Judges and other members of the judiciary of the Hong Kong
  Special Administrative Region shall be chosen on the basis of their judicial
  and professional qualities and may be recruited from other common law
  jurisdictions."
- ZH (`第九十二條`): 「香港特別行政區的法官和其他司法人員，應根據其本人的司法和專業才能選用，並可
  從其他普通法適用地區聘用。」
-/

/-- Article 90(1) imposes the Chinese-citizen / permanent-resident /
no-foreign-abode requirement on the two Chief Judges only. -/
def requiresSharedStatus90_1 : JudicialPost → Bool
  | .chiefJustice | .highCourtChiefJudge => true
  | .otherCFA | .otherJudge => false

/-- Eligibility on personal status and Article 92 judicial/professional
qualities, including common-law recruitment where Article 90(1) allows it. -/
def judicialPersonalEligible90_92 (post : JudicialPost) (p : Facts)
    (judicialAndProfessionalQualities : Bool) : Bool :=
  judicialAndProfessionalQualities &&
    (!requiresSharedStatus90_1 post || sharedStatus p)

/-- Full procedural and status signature across Articles 89, 90(1) and 90(2):
whether a 4-judge tribunal fails Article 89's 5-judge floor, whether
Article 90(1) restricts nationality, and whether Article 90(2) requires
Legislative Council endorsement and NPCSC reporting for the record. -/
def judicialRegimeSignature (post : JudicialPost) : Bool × Bool × Bool :=
  (!tribunalSize89 post 4, requiresSharedStatus90_1 post, needsEndorsement90 post)

/-- Every constructor of `JudicialPost` has a distinct constitutional
signature under Articles 89, 90(1) and 90(2). -/
theorem judicial_posts_completely_separated {a b : JudicialPost}
    (h : judicialRegimeSignature a = judicialRegimeSignature b) : a = b := by
  cases a <;> cases b <;> first | rfl | cases h

/-- Under Articles 90 and 92, a qualified jurist from another common-law
jurisdiction without Chinese citizenship satisfies personal eligibility for
other Court of Final Appeal posts and other judicial posts, is barred from
the two Chief Judge posts by Article 90(1), and still requires Article 90(2)
endorsement when appointed to the Court of Final Appeal. -/
theorem otherCFA_common_law_split :
    let overseasJurist : Facts := ⟨false, false, true, 58, 0⟩
    judicialPersonalEligible90_92 .chiefJustice overseasJurist true = false ∧
    judicialPersonalEligible90_92 .highCourtChiefJudge overseasJurist true = false ∧
    judicialPersonalEligible90_92 .otherCFA overseasJurist true = true ∧
    judicialPersonalEligible90_92 .otherJudge overseasJurist true = true ∧
    needsEndorsement90 .otherCFA = true ∧
    needsEndorsement90 .otherJudge = false := by decide

/-! ## Articles 99 → 101 · permanent-residence rule and foreign-national carve-outs · 公務人員永久性居民原則與外籍例外

Paired statutory text (`Cap. A101`, `BL99` and `BL101`, 1 July 1997 edition):
- EN (`Article 99`): "Public servants serving in all government departments of
  the Hong Kong Special Administrative Region must be permanent residents of the
  Region, except where otherwise provided for in Article 101 of this Law
  regarding public servants of foreign nationalities and except for those below
  a certain rank as prescribed by law. Public servants must be dedicated to
  their duties and be responsible to the Government of the Hong Kong Special
  Administrative Region."
- ZH (`第九十九條`): 「在香港特別行政區政府各部門任職的公務人員必須是香港特別行政區永久性居民。
  本法第一百零一條對外籍公務人員另有規定者或法律規定某一職級以下者不在此限。公務人員必須盡忠
  職守，對香港特別行政區政府負責。」
- EN (`Article 101`): "The Government of the Hong Kong Special Administrative
  Region may employ British and other foreign nationals previously serving in
  the public service in Hong Kong, or those holding permanent identity cards of
  the Region, to serve as public servants in government departments at all
  levels, but only Chinese citizens among permanent residents of the Region with
  no right of abode in any foreign country may fill the following posts: the
  Secretaries and Deputy Secretaries of Departments, Directors of Bureaux,
  Commissioner Against Corruption, Director of Audit, Commissioner of Police,
  Director of Immigration and Commissioner of Customs and Excise. The Government
  of the Hong Kong Special Administrative Region may also employ British and
  other foreign nationals as advisers to government departments and, when
  required, may recruit qualified candidates from outside the Region to fill
  professional and technical posts in government departments. These foreign
  nationals shall be employed only in their individual capacities and shall be
  responsible to the government of the Region."
- ZH (`第一百零一條`): 「香港特別行政區政府可任用原香港公務人員中的或持有香港特別行政區永久性居民
  身份證的英籍和其他外籍人士擔任政府部門的各級公務人員，但下列各職級的官員必須由在外國無居留權
  的香港特別行政區永久性居民中的中國公民擔任：各司司長、副司長，各局局長，廉政專員，審計署署長，
  警務處處長，入境事務處處長，海關關長。香港特別行政區政府還可聘請英籍和其他外籍人士擔任政府
  部門的顧問，必要時並可從香港特別行政區以外聘請合格人員擔任政府部門的專門和技術職務。上述外籍
  人士只能以個人身份受聘，對香港特別行政區政府負責。」
-/

/-- The eight post categories expressly reserved in Article 101(1). -/
inductive ReservedPost101 where
  | departmentSecretary
  | deputyDepartmentSecretary
  | bureauDirector
  | commissionerAgainstCorruption
  | directorOfAudit
  | commissionerOfPolice
  | directorOfImmigration
  | commissionerOfCustomsAndExcise
  deriving Repr, DecidableEq, BEq

inductive PublicServiceRole where
  | reserved (post : ReservedPost101)
  | generalDepartment
  | departmentAdviser
  | professionalOrTechnical
  deriving Repr, DecidableEq, BEq

structure PublicServiceCandidate where
  status : Facts
  belowPrescribedRank99 : Bool
  foreignNational : Bool
  previouslyServedInHKPublicService : Bool
  holdsHKPermanentIdentityCard : Bool
  employedInIndividualCapacity : Bool
  responsibleToHKSARGovernment : Bool
  outsideRecruitmentRequired : Bool
  recruitedFromOutsideHK : Bool
  qualifiedForTechnicalPost : Bool
  deriving Repr, DecidableEq

/-- The baseline permanent-residence gate in Article 99(1) if read without
the Article 101 foreign-national exception. -/
def baseline99Only (c : PublicServiceCandidate) : Bool :=
  c.status.permanentResident || c.belowPrescribedRank99

/-- Article 101(1) carve-out for British and other foreign nationals serving
in departmental posts outside the eight reserved categories. -/
def foreignCarveOut101_1 (c : PublicServiceCandidate) : Bool :=
  c.foreignNational && !c.status.chineseCitizen &&
    (c.previouslyServedInHKPublicService || c.holdsHKPermanentIdentityCard)

/-- Article 101(2) personal-capacity and accountability condition on foreign
advisers and outside professional or technical recruits. -/
def individualAccountability101_2 (c : PublicServiceCandidate) : Bool :=
  (!c.foreignNational || c.employedInIndividualCapacity) &&
    c.responsibleToHKSARGovernment

/-- Combined Articles 99 and 101 eligibility gate by role category. -/
def eligible99_101 (role : PublicServiceRole) (c : PublicServiceCandidate) : Bool :=
  match role with
  | .reserved _ =>
    sharedStatus c.status && c.responsibleToHKSARGovernment
  | .generalDepartment =>
    (baseline99Only c || foreignCarveOut101_1 c) && c.responsibleToHKSARGovernment
  | .departmentAdviser =>
    individualAccountability101_2 c
  | .professionalOrTechnical =>
    c.qualifiedForTechnicalPost &&
      (baseline99Only c || foreignCarveOut101_1 c ||
        (c.outsideRecruitmentRequired && c.recruitedFromOutsideHK &&
          individualAccountability101_2 c)) &&
      c.responsibleToHKSARGovernment

theorem citation_99_101_recorded_as_exceptionRule :
    (Data.citations.find? fun c => c.source == 99 && c.target == .article 101) =
      some ⟨99, .article 101, 1, 1, .exceptionRule⟩ ∧
    evaluateRole .exceptionRule true false = none := by decide +kernel

theorem reserved101_requires_sharedStatus (post : ReservedPost101)
    {c : PublicServiceCandidate}
    (h : eligible99_101 (.reserved post) c = true) :
    sharedStatus c.status = true := by
  simp only [eligible99_101, Bool.and_eq_true] at h
  exact h.1

theorem baseline99_implies_general_eligible {c : PublicServiceCandidate}
    (resp : c.responsibleToHKSARGovernment = true)
    (h : baseline99Only c = true) :
    eligible99_101 .generalDepartment c = true := by
  simp [eligible99_101, h, resp]

/-- A foreign national who previously served in the pre-1997 Hong Kong public
service without permanent-resident status passes the non-reserved departmental
gate exclusively via Article 101(1), while remaining barred from all eight
reserved posts. -/
theorem exception101_strictly_widens_general_and_bars_reserved :
    let pre1997ForeignOfficer : PublicServiceCandidate :=
      { status := ⟨false, false, true, 52, 5⟩
        belowPrescribedRank99 := false
        foreignNational := true
        previouslyServedInHKPublicService := true
        holdsHKPermanentIdentityCard := false
        employedInIndividualCapacity := true
        responsibleToHKSARGovernment := true
        outsideRecruitmentRequired := false
        recruitedFromOutsideHK := false
        qualifiedForTechnicalPost := false }
    baseline99Only pre1997ForeignOfficer = false ∧
    eligible99_101 .generalDepartment pre1997ForeignOfficer = true ∧
    (∀ post : ReservedPost101,
      eligible99_101 (.reserved post) pre1997ForeignOfficer = false) := by
  refine ⟨by decide, by decide, ?_⟩
  intro post
  cases post <;> decide

theorem foreign_adviser_requires_individual_capacity (c : PublicServiceCandidate)
    (foreign : c.foreignNational = true)
    (notIndividual : c.employedInIndividualCapacity = false) :
    eligible99_101 .departmentAdviser c = false := by
  simp [eligible99_101, individualAccountability101_2, foreign, notIndividual]

/-- Under Article 101(2), the outside-recruitment route for professional and
technical posts requires that the candidate be recruited from outside Hong Kong:
changing only `recruitedFromOutsideHK` flips eligibility from `true` to `false`. -/
theorem outside_recruitment_101_2_requires_outside_candidate :
    let outsideRecruit : PublicServiceCandidate :=
      { status := ⟨false, false, true, 38, 0⟩
        belowPrescribedRank99 := false
        foreignNational := true
        previouslyServedInHKPublicService := false
        holdsHKPermanentIdentityCard := false
        employedInIndividualCapacity := true
        responsibleToHKSARGovernment := true
        outsideRecruitmentRequired := true
        recruitedFromOutsideHK := true
        qualifiedForTechnicalPost := true }
    let localCandidate := { outsideRecruit with recruitedFromOutsideHK := false }
    eligible99_101 .professionalOrTechnical outsideRecruit = true ∧
    eligible99_101 .professionalOrTechnical localCandidate = false := by
  decide

/-! ## Article 104 · assumption-of-office oath scope and dual pledge gate · 就職宣誓範圍與雙重誓言要求

Paired statutory text (`Cap. A101`, `BL104`, 1 July 1997 edition):
- EN: "When assuming office, the Chief Executive, principal officials, members
  of the Executive Council and of the Legislative Council, judges of the courts
  at all levels and other members of the judiciary in the Hong Kong Special
  Administrative Region must, in accordance with law, swear to uphold the Basic
  Law of the Hong Kong Special Administrative Region of the People’s Republic of
  China and swear allegiance to the Hong Kong Special Administrative Region of
  the People’s Republic of China."
- ZH: 「香港特別行政區行政長官、主要官員、行政會議成員、立法會議員、各級法院法官和其他司法人員在
  就職時必須依法宣誓擁護中華人民共和國香港特別行政區基本法，效忠中華人民共和國香港特別行政區。」
-/

inductive Office104 where
  | chiefExecutive
  | principalOfficial
  | executiveCouncilMember
  | legislativeCouncilMember
  | judgeOrJudicialOfficer
  deriving Repr, DecidableEq, BEq

/-- Unifies the Chapter IV roles modelled above to test whether Article 104
itself enumerates the position. Separate statutory or administrative oaths
outside Article 104 are not assessed here. -/
inductive ChapterIVRole where
  | chiefExecutive
  | principalOfficial
  | executiveCouncilMember
  | executiveCouncilSitIn55_3
  | legislativeCouncilMember
  | judicial (post : JudicialPost)
  | judiciaryOtherOfficer
  | nonPrincipalDepartmentServant
  | departmentAdviser101_2
  deriving Repr, DecidableEq, BEq

def article104Category? : ChapterIVRole → Option Office104
  | .chiefExecutive => some .chiefExecutive
  | .principalOfficial => some .principalOfficial
  | .executiveCouncilMember => some .executiveCouncilMember
  | .legislativeCouncilMember => some .legislativeCouncilMember
  | .judicial _ | .judiciaryOtherOfficer => some .judgeOrJudicialOfficer
  | .executiveCouncilSitIn55_3
  | .nonPrincipalDepartmentServant
  | .departmentAdviser101_2 => none

structure OathFacts104 where
  takenWhenAssumingOffice : Bool
  inAccordanceWithLaw : Bool
  upholdsBasicLaw : Bool
  allegianceToHKSAROfPRC : Bool
  deriving Repr, DecidableEq

def validOath104 (o : OathFacts104) : Bool :=
  o.takenWhenAssumingOffice && o.inAccordanceWithLaw &&
    o.upholdsBasicLaw && o.allegianceToHKSAROfPRC

def assumptionComplies104 (role : ChapterIVRole) (o : OathFacts104) : Bool :=
  match article104Category? role with
  | some _ => validOath104 o
  | none => true

theorem validOath104_iff (o : OathFacts104) :
    validOath104 o = true ↔
      o.takenWhenAssumingOffice = true ∧
      o.inAccordanceWithLaw = true ∧
      o.upholdsBasicLaw = true ∧
      o.allegianceToHKSAROfPRC = true := by
  rcases o with ⟨assuming, lawful, uphold, allegiance⟩
  cases assuming <;> cases lawful <;> cases uphold <;> cases allegiance <;> decide

theorem every_judicial_post_requires_oath104 (post : JudicialPost) (o : OathFacts104) :
    article104Category? (.judicial post) = some .judgeOrJudicialOfficer ∧
    assumptionComplies104 (.judicial post) o = validOath104 o := by
  cases post <;> exact ⟨rfl, rfl⟩

theorem missing_either_pledge_fails_enumerated_roles (role : ChapterIVRole)
    (cat : Office104) (listed : article104Category? role = some cat)
    (o : OathFacts104)
    (missing : o.upholdsBasicLaw = false ∨ o.allegianceToHKSAROfPRC = false) :
    assumptionComplies104 role o = false := by
  rcases missing with hUp | hAl
  · simp [assumptionComplies104, listed, validOath104, hUp]
  · simp [assumptionComplies104, listed, validOath104, hAl]

theorem sitIn55_and_adviser101_outside_article104_enumeration :
    article104Category? .executiveCouncilSitIn55_3 = none ∧
    article104Category? .departmentAdviser101_2 = none ∧
    article104Category? .executiveCouncilMember = some .executiveCouncilMember ∧
    article104Category? .principalOfficial = some .principalOfficial := by decide

end HKLaw.PublicOffice