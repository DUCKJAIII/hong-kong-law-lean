import Std

/-!
# Cap. 59 s. 6BA mandatory safety training lifecycle · 第 59 章第 6BA 條強制安全訓練

Composes `Cap. 59 s. 6BA(1)–(19)` (28 April 2023 edition) together with the
appointed-day notice `Cap. 59AH` (`1 May 2001`).
https://www.elegislation.gov.hk/hk/cap59/s6BA

All calendar computations use integer `YYYYMMDD` dates and leave external
reasonableness/satisfaction findings as explicit inputs.
-/

namespace HKLaw.Cap59SafetyTraining

def appointedDay59AH : Nat := 20010501

/-! ## Subsections (2)–(3) · course recognition and earlier attendance -/

inductive NoticeKind where
  | gazetteNotice
  | otherPublishedWrittenNotice
  deriving Repr, DecidableEq

structure RecognitionFacts where
  notice : Option NoticeKind
  attendedBeforeRecognition : Bool
  noticeProvidesOtherwise : Bool
  deriving Repr, DecidableEq

def courseRecognized (r : RecognitionFacts) : Bool :=
  r.notice.isSome

def preRecognitionCertificateEquivalent (r : RecognitionFacts) : Bool :=
  r.notice.isSome && r.attendedBeforeRecognition && !r.noticeProvidesOtherwise

/-! ## Subsection (6) · certificate expiry distinguishing unchecked vs absent -/

inductive ExpiryResult where
  | specifiedDay (yyyymmdd : Nat)
  | defaultThreeYears
  | unknownUnchecked
  | noCertificate
  deriving Repr, DecidableEq

def resolveExpiry6BA6 (certificateIssued : Bool) (specifiedDay : Option (Option Nat)) : ExpiryResult :=
  if !certificateIssued then .noCertificate
  else match specifiedDay with
    | none => .unknownUnchecked
    | some none => .defaultThreeYears
    | some (some d) => .specifiedDay d

theorem unchecked_expiry_not_defaulted :
    resolveExpiry6BA6 true none = .unknownUnchecked ∧
    resolveExpiry6BA6 true (some none) = .defaultThreeYears ∧
    resolveExpiry6BA6 true (some (some 20260501)) = .specifiedDay 20260501 ∧
    resolveExpiry6BA6 false none = .noCertificate := by
  decide

/-! ## Subsection (5) · hiring prohibition vs 1-month continuation grace period -/

inductive EmploymentKind where
  | newHireOnOrAfterAppointedDay
  | existingBeforeAppointedDay
  | midEmploymentExpiry
  deriving Repr, DecidableEq

structure ComplianceFacts5 where
  today : Nat
  kind : EmploymentKind
  hasUnexpiredCertificate : Bool
  withinOneMonthGrace : Bool
  deriving Repr, DecidableEq

def mayEmploy6BA5 (f : ComplianceFacts5) : Bool :=
  if f.today < appointedDay59AH then true
  else if f.hasUnexpiredCertificate then true
  else match f.kind with
    | .newHireOnOrAfterAppointedDay => false
    | .existingBeforeAppointedDay | .midEmploymentExpiry => f.withinOneMonthGrace

theorem appointed_day_and_grace_boundaries :
    mayEmploy6BA5 ⟨20010430, .newHireOnOrAfterAppointedDay, false, false⟩ = true ∧
    mayEmploy6BA5 ⟨20010501, .newHireOnOrAfterAppointedDay, false, true⟩ = false ∧
    mayEmploy6BA5 ⟨20010501, .existingBeforeAppointedDay, false, true⟩ = true ∧
    mayEmploy6BA5 ⟨20010501, .existingBeforeAppointedDay, false, false⟩ = false ∧
    mayEmploy6BA5 ⟨20261226, .midEmploymentExpiry, false, true⟩ = true ∧
    mayEmploy6BA5 ⟨20261226, .midEmploymentExpiry, false, false⟩ = false := by
  decide

/-! ## Subsections (9)–(11) · replacement preserves original expiry -/

structure ReplacementFacts where
  unexpired : Bool
  lostDefacedOrDestroyed : Bool
  ceasedEmployment : Bool
  commissionerSatisfied : Option Bool
  originalExpiry : Nat
  deriving Repr, DecidableEq

inductive ReplacementOutcome where
  | dutyToReplaceSameExpiry (expiry : Nat)
  | awaitingSatisfaction
  | notRequiredOrDenied
  deriving Repr, DecidableEq

def replacementOutcome (f : ReplacementFacts) : ReplacementOutcome :=
  if !f.unexpired || !f.lostDefacedOrDestroyed || f.ceasedEmployment then .notRequiredOrDenied
  else match f.commissionerSatisfied with
    | some true => .dutyToReplaceSameExpiry f.originalExpiry
    | some false => .notRequiredOrDenied
    | none => .awaitingSatisfaction

theorem replacement_preserves_original_expiry :
    replacementOutcome ⟨true, true, false, some true, 20280115⟩ =
      .dutyToReplaceSameExpiry 20280115 ∧
    replacementOutcome ⟨true, true, false, none, 20280115⟩ = .awaitingSatisfaction ∧
    replacementOutcome ⟨true, true, true, some true, 20280115⟩ = .notRequiredOrDenied ∧
    replacementOutcome ⟨false, true, false, some true, 20280115⟩ = .notRequiredOrDenied := by
  decide

/-! ## Subsections (13), (15) and (19) · defences and Cap. 57 guard -/

def proprietorDefence13 (believed : Bool) (reasonableToBelieve : Bool) : Bool :=
  believed && reasonableToBelieve

def workerExcuseDefence15 (reasonableExcuse : Bool) : Bool :=
  reasonableExcuse

def mayTerminateContractSolelyUnder5b (employeeUnderCap57s2 : Bool) (inAccordanceWithCap57 : Bool) : Bool :=
  !employeeUnderCap57s2 || inAccordanceWithCap57

theorem termination19_guards_cap57_employees :
    mayTerminateContractSolelyUnder5b true false = false ∧
    mayTerminateContractSolelyUnder5b true true = true ∧
    mayTerminateContractSolelyUnder5b false false = true := by
  decide

end HKLaw.Cap59SafetyTraining
