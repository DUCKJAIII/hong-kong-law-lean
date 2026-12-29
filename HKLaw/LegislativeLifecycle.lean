import HKLaw.Catalogue
import HKLaw.Constitution

/-!
# Term limits, provisional appropriations, enactment and full Article 79 gates · 任期限制、臨時撥款、法案生效及立法會議員喪失資格

The predicates below test only the stated constitutional conditions in
Articles 46, 51, 53(2), 69, 70, 76 and 79(1)–(7) of the Basic Law. How a
remainder term under the 27 April 2005 Standing Committee interpretation of
Article 53(2) is counted, whether dissolution is what prevents appropriation
approval and whether expenditure follows the previous fiscal year's level under
Article 51(2), whether a bill satisfies its separate commencement condition
after Article 76, and whether a sentence meets the English ("one month or more")
and Chinese ("一個月以上") wording in Article 79(6), are inputs supplied
explicitly by the caller.
Text and pinpoints: https://www.basiclaw.gov.hk/en/basiclaw/chapter4.html
and https://www.basiclaw.gov.hk/tc/basiclaw/chapter4.html
-/

namespace HKLaw.LegislativeLifecycle
open Constitution

/-! ## Articles 46 and 53(2) · five-year term, consecutive-term cap and six-month vacancy window · 行政長官任期、連任限制及缺位六個月內補選

Paired statutory text (`Cap. A101`, `BL46`, 1 July 1997 edition):
- EN: "The term of office of the Chief Executive of the Hong Kong Special
  Administrative Region shall be five years. He or she may serve for not more
  than two consecutive terms."
- ZH: 「香港特別行政區行政長官任期五年，可連任一次。」

Paired statutory text (`Cap. A101`, `BL53`, 1 July 1997 edition; editorial `#`
marker before the second paragraph refers to the 27 April 2005 NPCSC
interpretation, `A108`):
- EN: "If the Chief Executive of the Hong Kong Special Administrative Region is
  not able to discharge his or her duties for a short period, such duties shall
  temporarily be assumed by the Administrative Secretary, Financial Secretary or
  Secretary of Justice in this order of precedence. In the event that the office
  of Chief Executive becomes vacant, a new Chief Executive shall be selected
  within six months in accordance with the provisions of Article 45 of this Law.
  During the period of vacancy, his or her duties shall be assumed according to
  the provisions of the preceding paragraph."
- ZH: 「香港特別行政區行政長官短期不能履行職務時，由政務司長、財政司長、律政司長依次臨時代理其
  職務。行政長官缺位時，應在六個月內依本法第四十五條的規定產生新的行政長官。行政長官缺位期間的
  職務代理，依照上款規定辦理。」
-/

def ceFullTermYears46 : Nat := 5
def ceMaxConsecutiveTerms46 : Nat := 2
def ceVacancySelectionLimitMonths53_2 : Nat := 6

/-- Article 46: a candidate who has already served `consecutivePriorTerms`
immediately preceding terms may serve another consecutive term only when
`consecutivePriorTerms < 2` (可連任一次). -/
def eligibleConsecutiveCETerm46 (consecutivePriorTerms : Nat) : Bool :=
  decide (consecutivePriorTerms < ceMaxConsecutiveTerms46)

/-- Combined personal qualification (Article 44) and consecutive-term gate
(Article 46). -/
def eligibleChiefExecutive44_46 (p : Facts) (consecutivePriorTerms : Nat) : Bool :=
  chiefExecutive44 p && eligibleConsecutiveCETerm46 consecutivePriorTerms

/-- Article 53(2): upon a vacancy in the office of Chief Executive (`s = .vacant`),
a new Chief Executive shall be selected within six months in accordance with
Article 45. Short inability (`s = .shortInability`) invokes acting precedence
under Article 53(1) without triggering successor selection. -/
def timelyVacancySelection53_2 (s : Situation) (selectedUnderArticle45 : Bool)
    (monthsElapsedSinceVacancy : Nat) : Bool :=
  (s == .vacant) &&
    selectedUnderArticle45 &&
    decide (monthsElapsedSinceVacancy ≤ ceVacancySelectionLimitMonths53_2)

theorem citation_53_45_recorded_as_procedure :
    (Data.citations.find? fun c => c.source == 53 && c.target == .article 45) =
      some ⟨53, .article 45, 1, 1, .procedure⟩ := by decide +kernel

theorem third_consecutive_ce_term_barred46 {n : Nat} (twoOrMore : 2 ≤ n) :
    eligibleConsecutiveCETerm46 n = false := by
  unfold eligibleConsecutiveCETerm46 ceMaxConsecutiveTerms46
  have notUnder : ¬ n < 2 := Nat.not_lt_of_ge twoOrMore
  simp [notUnder]

theorem consecutive_cap_boundaries46 :
    eligibleConsecutiveCETerm46 0 = true ∧
    eligibleConsecutiveCETerm46 1 = true ∧
    eligibleConsecutiveCETerm46 2 = false := by decide

theorem vacancy_selection_requires_vacancy_and_art45 (months : Nat) :
    timelyVacancySelection53_2 .shortInability true months = false ∧
    timelyVacancySelection53_2 .inOffice true months = false ∧
    timelyVacancySelection53_2 .vacant false months = false := by
  exact ⟨rfl, rfl, rfl⟩

theorem vacancy_window_exceeded53_2 (art45 : Bool) {months : Nat} (late : 6 < months) :
    timelyVacancySelection53_2 .vacant art45 months = false := by
  unfold timelyVacancySelection53_2 ceVacancySelectionLimitMonths53_2
  have over : ¬ months ≤ 6 := Nat.not_le_of_gt late
  simp [over]

/-! ## Article 51 · sitting provisional applications vs. post-dissolution short-term appropriations · 財政預算案未獲批准時之臨時撥款及解散後短期撥款

Paired statutory text (`Cap. A101`, `BL51`, 1 July 1997 edition):
- EN: "If the Legislative Council of the Hong Kong Special Administrative Region
  refuses to pass the budget introduced by the government, the Chief Executive
  may apply to the Legislative Council for provisional appropriations. If
  appropriation of public funds cannot be approved because the Legislative
  Council has already been dissolved, the Chief Executive may, prior to the
  election of the new Legislative Council, approve provisional short-term
  appropriations according to the level of expenditure of the previous fiscal
  year."
- ZH: 「香港特別行政區立法會如拒絕批准政府提出的財政預算案，行政長官可向立法會申請臨時撥款。
  如果由於立法會已被解散而不能批准撥款，行政長官可在選出新的立法會前的一段時期內，按上一財政
  年度的開支標準，批准臨時短期撥款。」
-/

structure Appropriation51 where
  budgetRefusedByLegCo : Bool
  appropriationAlreadyApproved : Bool
  legcoAlreadyDissolved : Bool
  dissolutionPreventsApproval : Bool
  priorToNewLegCoElection : Bool
  basedOnPreviousFiscalYearLevel : Bool
  proposedExpenditure : Nat
  previousFiscalYearExpenditure : Nat
  deriving Repr, DecidableEq

/-- Article 51, first sentence: when the sitting Council refuses to pass the
budget introduced by the government (leaving appropriation unapproved), the
Chief Executive may apply to the Council for provisional appropriations. -/
def mayApplyToLegCoProvisional51_1 (a : Appropriation51) : Bool :=
  a.budgetRefusedByLegCo &&
    !a.appropriationAlreadyApproved &&
    !a.legcoAlreadyDissolved

/-- Article 51, second sentence: unilateral approval of provisional short-term
appropriations requires that appropriation of public funds cannot be approved
because the Council has already been dissolved (`!a.appropriationAlreadyApproved &&
a.legcoAlreadyDissolved && a.dissolutionPreventsApproval`), that the new Council
has not yet been elected, and that expenditure is explicitly based on and within
the previous fiscal year's level. -/
def mayApproveUnilateralShortTerm51_2 (a : Appropriation51) : Bool :=
  !a.appropriationAlreadyApproved &&
    a.legcoAlreadyDissolved &&
    a.dissolutionPreventsApproval &&
    a.priorToNewLegCoElection &&
    a.basedOnPreviousFiscalYearLevel &&
    decide (a.proposedExpenditure ≤ a.previousFiscalYearExpenditure)

theorem two_routes_in_51_are_mutually_exclusive (a : Appropriation51) :
    (mayApplyToLegCoProvisional51_1 a && mayApproveUnilateralShortTerm51_2 a) = false := by
  cases h : a.legcoAlreadyDissolved <;>
    simp [mayApplyToLegCoProvisional51_1, mayApproveUnilateralShortTerm51_2, h]

theorem no_unilateral_short_term_when_already_approved51 (a : Appropriation51)
    (approved : a.appropriationAlreadyApproved = true) :
    mayApproveUnilateralShortTerm51_2 a = false := by
  simp [mayApproveUnilateralShortTerm51_2, approved]

theorem no_unilateral_short_term_without_dissolution51 (a : Appropriation51)
    (sitting : a.legcoAlreadyDissolved = false) :
    mayApproveUnilateralShortTerm51_2 a = false := by
  simp [mayApproveUnilateralShortTerm51_2, sitting]

theorem no_unilateral_short_term_unless_dissolution_prevents_approval51 (a : Appropriation51)
    (notCausedByDissolution : a.dissolutionPreventsApproval = false) :
    mayApproveUnilateralShortTerm51_2 a = false := by
  simp [mayApproveUnilateralShortTerm51_2, notCausedByDissolution]

theorem no_unilateral_short_term_without_prior_year_basis51 (a : Appropriation51)
    (notPriorYearBasis : a.basedOnPreviousFiscalYearLevel = false) :
    mayApproveUnilateralShortTerm51_2 a = false := by
  simp [mayApproveUnilateralShortTerm51_2, notPriorYearBasis]

theorem no_unilateral_short_term_above_prior_year51 (a : Appropriation51)
    (excess : a.previousFiscalYearExpenditure < a.proposedExpenditure) :
    mayApproveUnilateralShortTerm51_2 a = false := by
  have notWithin : ¬ a.proposedExpenditure ≤ a.previousFiscalYearExpenditure :=
    Nat.not_le_of_gt excess
  simp [mayApproveUnilateralShortTerm51_2, notWithin]

/-! ## Articles 69 and 70 · first-term duration exception and three-month reconstitution clock · 立法會每屆任期及解散後三個月內重行選舉

Paired statutory text (`Cap. A101`, `BL69`, 1 July 1997 edition):
- EN: "The term of office of the Legislative Council of the Hong Kong Special
  Administrative Region shall be four years, except the first term which shall
  be two years."
- ZH: 「香港特別行政區立法會除第一屆任期為兩年外，每屆任期四年。」

Paired statutory text (`Cap. A101`, `BL70`, 1 July 1997 edition):
- EN: "If the Legislative Council of the Hong Kong Special Administrative Region
  is dissolved by the Chief Executive in accordance with the provisions of this
  Law, it must, within three months, be reconstituted by election in accordance
  with Article 68 of this Law."
- ZH: 「香港特別行政區立法會如經行政長官依本法規定解散，須於三個月內依本法第六十八條的規定，
  重行選舉產生。」
-/

/-- Article 69: the first term is two years and every subsequent term is four
years (`0` is rejected as `none`). -/
def legcoTermYears69 (termNumber : Nat) : Option Nat :=
  match termNumber with
  | 0 => none
  | 1 => some 2
  | _ + 2 => some 4

/-- Article 70: following lawful dissolution, the Legislative Council must be
reconstituted by election in accordance with Article 68 within three months. -/
def timelyReconstitution70 (dissolvedInAccordanceWithBasicLaw
    electedUnderArticle68 : Bool) (monthsSinceDissolution : Nat) : Bool :=
  dissolvedInAccordanceWithBasicLaw &&
    electedUnderArticle68 &&
    decide (monthsSinceDissolution ≤ 3)

theorem citation_70_68_recorded_as_procedure :
    (Data.citations.find? fun c => c.source == 70 && c.target == .article 68) =
      some ⟨70, .article 68, 1, 1, .procedure⟩ := by decide +kernel

theorem first_term_uniquely_two_years69 (n : Nat) :
    (legcoTermYears69 n = some 2 ↔ n = 1) ∧
    (legcoTermYears69 n = some 4 ↔ 2 ≤ n) := by
  cases n with
  | zero => simp [legcoTermYears69]
  | succ k =>
    cases k with
    | zero => simp [legcoTermYears69]
    | succ m =>
      simp only [legcoTermYears69, Option.some.injEq, true_iff]
      omega

theorem reconstitution_after_three_months_fails70 (d e : Bool) {months : Nat}
    (late : 3 < months) :
    timelyReconstitution70 d e months = false := by
  have over : ¬ months ≤ 3 := Nat.not_le_of_gt late
  simp [timelyReconstitution70, over]

/-! ## Article 76 · signature and promulgation both required for a passed bill to take effect · 法案經簽署與公布方能生效

Paired statutory text (`Cap. A101`, `BL76`, 1 July 1997 edition):
- EN: "A bill passed by the Legislative Council of the Hong Kong Special
  Administrative Region may take effect only after it is signed and promulgated
  by the Chief Executive."
- ZH: 「香港特別行政區立法會通過的法案，須經行政長官簽署、公布，方能生效。」
-/

/-- Article 76: whether a passed bill satisfies the signature and promulgation
conditions required before it may take effect. Commencement is checked
separately. -/
def billArt76ConditionsMet (passedByLegCo signedByCE promulgatedByCE : Bool) : Bool :=
  passedByLegCo && signedByCE && promulgatedByCE

/-- Article 76 together with a separate commencement check: a passed bill takes
effect only after signature and promulgation by the Chief Executive are met and
the separate commencement condition holds. -/
def billTakesEffect76 (passedByLegCo signedByCE promulgatedByCE
    commencementMet : Bool) : Bool :=
  billArt76ConditionsMet passedByLegCo signedByCE promulgatedByCE && commencementMet

theorem art76_conditions_met_without_commencement :
    billArt76ConditionsMet true true true = true ∧
    billTakesEffect76 true true true false = false ∧
    billTakesEffect76 true true true true = true := by decide

theorem signature_without_promulgation_not_effective76 (passed commencement : Bool) :
    billArt76ConditionsMet passed true false = false ∧
    billArt76ConditionsMet passed false true = false ∧
    billTakesEffect76 passed true false commencement = false ∧
    billTakesEffect76 passed false true commencement = false := by
  cases passed <;> cases commencement <;> exact ⟨rfl, rfl, rfl, rfl⟩

/-- Even when a returned bill is re-passed by two-thirds of all members under
Article 49, refusal of signature leaves Article 76 unsatisfied (routing the
impasse to Articles 50 and 52 rather than self-executing commencement). -/
theorem repassed_bill_without_signature_not_effective76 (f : BillFacts)
    (refused : f.refusedSignature = true) (promulgated commencement : Bool) :
    billTakesEffect76 (twoThirds f.allMembers f.votedForAgain) (!f.refusedSignature)
      promulgated commencement = false := by
  simp [billTakesEffect76, billArt76ConditionsMet, refused]

/-! ## Article 79(1)–(7) · all seven disqualification grounds and plenary-vote boundary · 立法會議員喪失資格之七項情況及三分之二出席表決門檻

Paired statutory text (`Cap. A101`, `BL79`, 1 July 1997 edition):
- EN: "The President of the Legislative Council of the Hong Kong Special
  Administrative Region shall declare that a member of the Council is no longer
  qualified for the office under any of the following circumstances: (1) When he
  or she loses the ability to discharge his or her duties as a result of serious
  illness or other reasons; (2) When he or she, with no valid reason, is absent
  from meetings for three consecutive months without the consent of the
  President of the Legislative Council; (3) When he or she loses or renounces
  his or her status as a permanent resident of the Region; (4) When he or she
  accepts a government appointment and becomes a public servant; (5) When he or
  she is bankrupt or fails to comply with a court order to repay debts; (6) When
  he or she is convicted and sentenced to imprisonment for one month or more for a
  criminal offence committed within or outside the Region and is relieved of his
  or her duties by a motion passed by two-thirds of the members of the
  Legislative Council present; and (7) When he or she is censured for
  misbehaviour or breach of oath by a vote of two-thirds of the members of the
  Legislative Council present."
- ZH: 「香港特別行政區立法會議員如有下列情況之一，由立法會主席宣告其喪失立法會議員的資格：
  (一) 因嚴重疾病或其他情況無力履行職務； (二) 未得到立法會主席的同意，連續三個月不出席會議而
  無合理解釋者； (三) 喪失或放棄香港特別行政區永久性居民的身份； (四) 接受政府的委任而出任公務
  人員； (五) 破產或經法庭裁定償還債務而不履行； (六) 在香港特別行政區區內或區外被判犯有刑事
  罪行，判處監禁一個月以上，並經立法會出席會議的議員三分之二通過解除其職務； (七) 行為不檢或
  違反誓言而經立法會出席會議的議員三分之二通過譴責。」
-/

structure MemberFacts79 where
  unableToDischargeDuties79_1 : Bool
  seriousIllnessOrOtherCause79_1 : Bool
  consecutiveMonthsAbsent : Nat
  hasValidReasonForAbsence : Bool
  presidentConsentedToAbsence : Bool
  lostOrRenouncedPR79_3 : Bool
  acceptedGovernmentAppointment79_4 : Bool
  becamePublicServant79_4 : Bool
  bankruptOrDefaultedDebtOrder79_5 : Bool
  convictedCriminalOffenceHereOrElsewhere79_6 : Bool
  sentencedQualifyingImprisonment79_6 : Bool
  totalMembers : Nat
  presentAtReliefVote : Nat
  yesAtReliefVote : Nat
  misbehaviourOrBreachOfOath79_7 : Bool
  presentAtCensureVote : Nat
  yesAtCensureVote : Nat
  deriving Repr, DecidableEq

/-- Article 79(1): inability to discharge duties requires both loss of capacity
to discharge the office and serious illness or other qualifying reasons. -/
def incapacityGround79_1 (m : MemberFacts79) : Bool :=
  m.unableToDischargeDuties79_1 && m.seriousIllnessOrOtherCause79_1

/-- Article 79(2): three consecutive months' absence triggers declaration only
when there is neither a valid reason nor the President's consent. -/
def absentWithoutConsentOrReason79_2 (m : MemberFacts79) : Bool :=
  decide (3 ≤ m.consecutiveMonthsAbsent) &&
    !m.hasValidReasonForAbsence &&
    !m.presidentConsentedToAbsence

/-- Article 79(4): requires both accepting a government appointment and
becoming a public servant (unpaid advisory appointments alone do not suffice). -/
def publicServiceGround79_4 (m : MemberFacts79) : Bool :=
  m.acceptedGovernmentAppointment79_4 && m.becamePublicServant79_4

def nonVoteGround79_1_to_5 (m : MemberFacts79) : Bool :=
  incapacityGround79_1 m ||
    absentWithoutConsentOrReason79_2 m ||
    m.lostOrRenouncedPR79_3 ||
    publicServiceGround79_4 m ||
    m.bankruptOrDefaultedDebtOrder79_5

/-- Article 79(6): requires criminal conviction within or outside the Region,
qualifying imprisonment sentence, and a quorum-backed two-thirds relief motion
of members present. -/
def convictionReliefGround79_6 (m : MemberFacts79) : Bool :=
  m.convictedCriminalOffenceHereOrElsewhere79_6 &&
    m.sentencedQualifyingImprisonment79_6 &&
    vote79 m.totalMembers m.presentAtReliefVote m.yesAtReliefVote

def censureGround79_7 (m : MemberFacts79) : Bool :=
  m.misbehaviourOrBreachOfOath79_7 &&
    vote79 m.totalMembers m.presentAtCensureVote m.yesAtCensureVote

/-- Full Article 79(1)–(7) gate on the President's declaration obligation. -/
def presidentMustDeclare79 (m : MemberFacts79) : Bool :=
  nonVoteGround79_1_to_5 m ||
    convictionReliefGround79_6 m ||
    censureGround79_7 m

theorem compound_grounds_79_1_4_6_require_both_limbs :
    let base : MemberFacts79 :=
      ⟨false, false, 0, false, false, false, false, false, false, false, false, 90, 60, 40, false, 0, 0⟩
    presidentMustDeclare79 { base with unableToDischargeDuties79_1 := true } = false ∧
    presidentMustDeclare79 { base with unableToDischargeDuties79_1 := true,
                                       seriousIllnessOrOtherCause79_1 := true } = true ∧
    presidentMustDeclare79 { base with acceptedGovernmentAppointment79_4 := true } = false ∧
    presidentMustDeclare79 { base with acceptedGovernmentAppointment79_4 := true,
                                       becamePublicServant79_4 := true } = true ∧
    presidentMustDeclare79 { base with convictedCriminalOffenceHereOrElsewhere79_6 := true } = false ∧
    presidentMustDeclare79 { base with convictedCriminalOffenceHereOrElsewhere79_6 := true,
                                       sentencedQualifyingImprisonment79_6 := true } = true := by
  decide

theorem consent_or_valid_reason_blocks_79_2 (m : MemberFacts79)
    (excused : m.consecutiveMonthsAbsent < 3 ∨
      m.hasValidReasonForAbsence = true ∨
      m.presidentConsentedToAbsence = true) :
    absentWithoutConsentOrReason79_2 m = false := by
  rcases excused with hShort | hReason | hConsent
  · have notThree : ¬ 3 ≤ m.consecutiveMonthsAbsent := Nat.not_le_of_gt hShort
    simp [absentWithoutConsentOrReason79_2, notThree]
  · simp [absentWithoutConsentOrReason79_2, hReason]
  · simp [absentWithoutConsentOrReason79_2, hConsent]

theorem non_vote_grounds_need_no_plenary_division79 (m : MemberFacts79)
    (triggered : nonVoteGround79_1_to_5 m = true) :
    presidentMustDeclare79
      { m with presentAtReliefVote := 0, yesAtReliefVote := 0,
               presentAtCensureVote := 0, yesAtCensureVote := 0 } = true := by
  have preserved :
      nonVoteGround79_1_to_5
        { m with presentAtReliefVote := 0, yesAtReliefVote := 0,
                 presentAtCensureVote := 0, yesAtCensureVote := 0 } = true :=
    triggered
  simp [presidentMustDeclare79, preserved]

/-- When grounds (1)–(5) are absent, neither conviction/sentence under 79(6)
nor misbehaviour/breach of oath under 79(7) suffices without a quorum-backed
two-thirds vote of members present. -/
theorem grounds_6_and_7_require_two_thirds_present (m : MemberFacts79)
    (no1to5 : nonVoteGround79_1_to_5 m = false)
    (noVote6 : vote79 m.totalMembers m.presentAtReliefVote m.yesAtReliefVote = false)
    (noVote7 : vote79 m.totalMembers m.presentAtCensureVote m.yesAtCensureVote = false) :
    presidentMustDeclare79 m = false := by
  simp [presidentMustDeclare79, no1to5, convictionReliefGround79_6,
    censureGround79_7, noVote6, noVote7]

/-- No predicate inspecting only the underlying conviction/sentence and
misbehaviour flags (without plenary attendance and vote counts) can match
Article 79(6) and (7). -/
theorem no_vote_free_screen_for_79_6_and_7 :
    ¬ ∃ screen : Bool → Bool → Bool → Bool,
      ∀ m : MemberFacts79, nonVoteGround79_1_to_5 m = false →
        screen m.convictedCriminalOffenceHereOrElsewhere79_6
          m.sentencedQualifyingImprisonment79_6
          m.misbehaviourOrBreachOfOath79_7 =
          presidentMustDeclare79 m := by
  rintro ⟨screen, h⟩
  let passed6 : MemberFacts79 :=
    ⟨false, false, 0, false, false, false, false, false, false, true, true, 90, 60, 40, false, 0, 0⟩
  let failed6 : MemberFacts79 :=
    ⟨false, false, 0, false, false, false, false, false, false, true, true, 90, 60, 39, false, 0, 0⟩
  have hPass := h passed6 rfl
  have hFail := h failed6 rfl
  have clash : presidentMustDeclare79 passed6 = presidentMustDeclare79 failed6 :=
    hPass.symm.trans hFail
  exact (by decide : presidentMustDeclare79 passed6 ≠
    presidentMustDeclare79 failed6) clash

end HKLaw.LegislativeLifecycle
