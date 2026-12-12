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

/-! ## Article 55 · Executive Council pool, personal status and term cap -/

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

/-- Article 55(3) allows the Chief Executive to invite other persons concerned
to sit in on meetings without making them members under Article 55(1)–(2). -/
def maySitIn55_3 (invitedByCE deemedNecessary : Bool) : Bool :=
  invitedByCE && deemedNecessary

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
    maySitIn55_3 true true = true := by
  simp [excoPersonal55, sharedStatus, maySitIn55_3]

/-! ## Article 56 · mandatory consultation, three carve-outs and record duty -/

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

/-! ## Articles 90(1)–(2) and 92 · four distinct judicial regimes -/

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

/-! ## Articles 99 → 101 · permanent-residence rule and foreign-national carve-outs -/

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
        (c.outsideRecruitmentRequired && individualAccountability101_2 c)) &&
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

/-! ## Article 104 · assumption-of-office oath scope and dual pledge gate -/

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
