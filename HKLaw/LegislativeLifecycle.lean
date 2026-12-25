import HKLaw.Catalogue
import HKLaw.Constitution

/-!
# Term limits, provisional appropriations, enactment and full Article 79 gates

The predicates below test only the stated constitutional conditions in
Articles 46, 51, 53(2), 69, 70, 76 and 79(1)–(7) of the Basic Law. How a
remainder term under the 27 April 2005 Standing Committee interpretation of
Article 53(2) is counted, and whether a sentence meets the English ("one month
or more") and Chinese ("一個月以上") wording in Article 79(6), are inputs
supplied explicitly by the caller.
Text and pinpoints: https://www.basiclaw.gov.hk/en/basiclaw/chapter4.html
and https://www.basiclaw.gov.hk/tc/basiclaw/chapter4.html
-/

namespace HKLaw.LegislativeLifecycle
open Constitution

/-! ## Articles 46 and 53(2) · five-year term, consecutive-term cap and six-month vacancy window -/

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

/-! ## Article 51 · sitting provisional applications vs. post-dissolution short-term appropriations -/

structure Appropriation51 where
  budgetRefusedByLegCo : Bool
  appropriationAlreadyApproved : Bool
  legcoAlreadyDissolved : Bool
  priorToNewLegCoElection : Bool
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
a.legcoAlreadyDissolved`), that the new Council has not yet been elected, and
that expenditure stays within the previous fiscal year's level. -/
def mayApproveUnilateralShortTerm51_2 (a : Appropriation51) : Bool :=
  !a.appropriationAlreadyApproved &&
    a.legcoAlreadyDissolved &&
    a.priorToNewLegCoElection &&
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

theorem no_unilateral_short_term_above_prior_year51 (a : Appropriation51)
    (excess : a.previousFiscalYearExpenditure < a.proposedExpenditure) :
    mayApproveUnilateralShortTerm51_2 a = false := by
  have notWithin : ¬ a.proposedExpenditure ≤ a.previousFiscalYearExpenditure :=
    Nat.not_le_of_gt excess
  simp [mayApproveUnilateralShortTerm51_2, notWithin]

/-! ## Articles 69 and 70 · first-term duration exception and three-month reconstitution clock -/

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

/-! ## Article 76 · signature and promulgation both required for a passed bill to take effect -/

def billTakesEffect76 (passedByLegCo signedByCE promulgatedByCE : Bool) : Bool :=
  passedByLegCo && signedByCE && promulgatedByCE

theorem signature_without_promulgation_not_effective76 (passed : Bool) :
    billTakesEffect76 passed true false = false ∧
    billTakesEffect76 passed false true = false := by
  cases passed <;> exact ⟨rfl, rfl⟩

/-- Even when a returned bill is re-passed by two-thirds of all members under
Article 49, refusal of signature leaves Article 76 unsatisfied (routing the
impasse to Articles 50 and 52 rather than self-executing commencement). -/
theorem repassed_bill_without_signature_not_effective76 (f : BillFacts)
    (refused : f.refusedSignature = true) (promulgated : Bool) :
    billTakesEffect76 (twoThirds f.allMembers f.votedForAgain) (!f.refusedSignature)
      promulgated = false := by
  simp [billTakesEffect76, refused]

/-! ## Article 79(1)–(7) · all seven disqualification grounds and plenary-vote boundary -/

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
