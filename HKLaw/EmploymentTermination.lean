import Std

/-!
# Employment Ordinance termination and statutory payment gates · 僱傭條例終止合約與法定款項

Models `Cap. 57` (`ss. 6, 7, 9, 31B, 31R`) termination routes and statutory
benefit thresholds, plus the explicit interface with `Cap. 59 s. 6BA(19)`.
https://www.elegislation.gov.hk/hk/cap57/s6
https://www.elegislation.gov.hk/hk/cap57/s9
https://www.elegislation.gov.hk/hk/cap59/s6BA

All factual determinations (continuous contract, probation, misconduct/cause,
and redundancy) are supplied explicitly by the caller.
-/

namespace HKLaw.EmploymentTermination

/-! ## Sections 6–7 · notice and payment in lieu of notice (PILON) -/

inductive TerminationMode where
  | noticeOrPILON (daysGiven : Nat)
  | summaryDismissal
  | cap59Subsection5bAlone
  deriving Repr, DecidableEq

inductive SummaryGround9 where
  | wilfulDisobedience
  | misconduct
  | fraudOrDishonesty
  | habitualNeglect
  | commonLawGround
  deriving Repr, DecidableEq

structure ContractProfile where
  continuousContract : Bool
  onProbation : Bool
  completedMonths : Nat
  agreedNoticeDays : Option Nat
  summaryGround : Option SummaryGround9
  deriving Repr, DecidableEq

/-- Minimum statutory notice days under Cap. 57 s. 6 (simplified whole-day model:
1 month represented as 30 days where no agreed period is specified). -/
def minimumNoticeDays (p : ContractProfile) : Nat :=
  if p.onProbation then
    if p.completedMonths = 0 then 0
    else match p.agreedNoticeDays with
      | some d => max d 7
      | none => 7
  else if p.continuousContract then
    match p.agreedNoticeDays with
    | some d => max d 7
    | none => 30
  else
    p.agreedNoticeDays.getD 0

def lawfulTermination57 (p : ContractProfile) (m : TerminationMode) : Bool :=
  match m with
  | .noticeOrPILON days => decide (minimumNoticeDays p ≤ days)
  | .summaryDismissal => p.summaryGround.isSome
  | .cap59Subsection5bAlone => false

theorem cap59_6ba19_requires_cap57_route (p : ContractProfile) :
    lawfulTermination57 p .cap59Subsection5bAlone = false := rfl

theorem probation_and_continuous_boundaries :
    minimumNoticeDays ⟨true, true, 0, none, none⟩ = 0 ∧
    minimumNoticeDays ⟨true, true, 1, none, none⟩ = 7 ∧
    minimumNoticeDays ⟨true, true, 2, some 3, none⟩ = 7 ∧
    minimumNoticeDays ⟨true, false, 12, none, none⟩ = 30 ∧
    minimumNoticeDays ⟨true, false, 12, some 3, none⟩ = 7 ∧
    lawfulTermination57 ⟨true, false, 12, none, none⟩ (.noticeOrPILON 29) = false ∧
    lawfulTermination57 ⟨true, false, 12, none, none⟩ (.noticeOrPILON 30) = true ∧
    lawfulTermination57 ⟨true, false, 12, none, none⟩ .summaryDismissal = false ∧
    lawfulTermination57 ⟨true, false, 12, none, some .misconduct⟩ .summaryDismissal = true := by
  decide

/-! ## Sections 31B and 31R · severance vs long service payment (non-double-recovery) -/

structure BenefitFacts where
  continuousMonths : Nat
  dismissedByReasonOfRedundancy : Bool
  qualifyingLSPEvent : Bool
  summaryDismissedUnderS9 : Bool
  deriving Repr, DecidableEq

inductive StatutoryPayment where
  | severance31B
  | longService31R
  | none
  deriving Repr, DecidableEq

/-- Simplified entitlement gate ensuring severance payment (≥ 24 months) and
long service payment (≥ 60 months) are mutually exclusive and excluded on s. 9
summary dismissal. -/
def statutoryPayment (f : BenefitFacts) : StatutoryPayment :=
  if f.summaryDismissedUnderS9 then .none
  else if f.dismissedByReasonOfRedundancy && decide (24 ≤ f.continuousMonths) then .severance31B
  else if f.qualifyingLSPEvent && decide (60 ≤ f.continuousMonths) then .longService31R
  else .none

theorem no_double_recovery_and_s9_bar (f : BenefitFacts) :
    (f.summaryDismissedUnderS9 = true → statutoryPayment f = .none) ∧
    (statutoryPayment f = .severance31B → statutoryPayment f ≠ .longService31R) := by
  constructor
  · intro h; simp [statutoryPayment, h]
  · intro h; rw [h]; decide

theorem severance_lsp_thresholds :
    statutoryPayment ⟨23, true, false, false⟩ = .none ∧
    statutoryPayment ⟨24, true, false, false⟩ = .severance31B ∧
    statutoryPayment ⟨59, false, true, false⟩ = .none ∧
    statutoryPayment ⟨60, false, true, false⟩ = .longService31R ∧
    statutoryPayment ⟨60, true, true, false⟩ = .severance31B ∧
    statutoryPayment ⟨60, true, true, true⟩ = .none := by
  decide

end HKLaw.EmploymentTermination
