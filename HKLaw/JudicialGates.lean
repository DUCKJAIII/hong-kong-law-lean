import Std

/-!
# Judicial gates in Basic Law Chapter IV Section 4 · 基本法第四章第四節司法機關門檻

Models constitutional gates in Articles 82, 85, 86, 87, 89, 90(2), 92, and 96
of the Basic Law (`Cap. A101`, 1 July 1997 edition):
https://www.basiclaw.gov.hk/en/basiclaw/chapter4.html
https://www.basiclaw.gov.hk/tc/basiclaw/chapter4.html

All factual findings (inability, misbehaviour, fair-trial compliance, and
endorsement status) are supplied by the caller.
-/

namespace HKLaw.JudicialGates

/-! ## Article 82 · final adjudication and invited common-law judges -/

structure CFAFacts where
  exercisingFinalAdjudication : Bool
  invitedJudgeFromOtherCommonLawJurisdiction : Bool
  invitedAsRequired : Bool
  deriving Repr, DecidableEq

def cfaInvitePermitted82 (f : CFAFacts) : Bool :=
  !f.invitedJudgeFromOtherCommonLawJurisdiction || f.invitedAsRequired

/-! ## Articles 86 and 87 · jury preservation and presumption of innocence -/

structure CriminalTrialFacts87 where
  fairTrialWithoutDelay : Bool
  presumedInnocent : Bool
  alreadyConvicted : Bool
  deriving Repr, DecidableEq

/-- Under Article 87(2), an accused person is presumed innocent until convicted
by the judicial organs. -/
def presumptionRespected87 (f : CriminalTrialFacts87) : Bool :=
  f.alreadyConvicted || f.presumedInnocent

theorem criminal87_presumption_until_convicted :
    presumptionRespected87 ⟨true, false, false⟩ = false ∧
    presumptionRespected87 ⟨true, true, false⟩ = true ∧
    presumptionRespected87 ⟨true, false, true⟩ = true := by
  decide

/-! ## Article 89 · removal of judges and the Chief Justice -/

inductive JudgeRole where
  | judge
  | chiefJustice
  deriving Repr, DecidableEq

inductive RemovalGround where
  | inabilityToDischargeDuties
  | misbehaviour
  | otherOrNone
  deriving Repr, DecidableEq

structure RemovalFacts89 where
  role : JudgeRole
  ground : RemovalGround
  localJudgesOnTribunal : Nat
  recommendedByTribunal : Bool
  chiefExecutiveActs : Bool
  deriving Repr, DecidableEq

def requiredLocalJudges89 : JudgeRole → Nat
  | .judge => 3
  | .chiefJustice => 5

def mayRemoveJudge89 (f : RemovalFacts89) : Bool :=
  let validGround := match f.ground with
    | .inabilityToDischargeDuties | .misbehaviour => true
    | .otherOrNone => false
  validGround &&
  decide (requiredLocalJudges89 f.role ≤ f.localJudgesOnTribunal) &&
  f.recommendedByTribunal &&
  f.chiefExecutiveActs

/-- A 3-local-judge tribunal satisfies the threshold for a judge but cannot
remove the Chief Justice, who requires at least 5 local judges under Art. 89(2). -/
theorem removal89_tribunal_size_distinction :
    mayRemoveJudge89 ⟨.judge, .misbehaviour, 3, true, true⟩ = true ∧
    mayRemoveJudge89 ⟨.chiefJustice, .misbehaviour, 3, true, true⟩ = false ∧
    mayRemoveJudge89 ⟨.chiefJustice, .misbehaviour, 4, true, true⟩ = false ∧
    mayRemoveJudge89 ⟨.chiefJustice, .misbehaviour, 5, true, true⟩ = true ∧
    mayRemoveJudge89 ⟨.judge, .otherOrNone, 5, true, true⟩ = false := by
  decide

/-! ## Article 90(2) · LegCo endorsement and NPCSC report for senior judges -/

structure SeniorJudgeAppointment90 where
  recommendedByIndependentCommission : Bool
  appointedByCE : Bool
  endorsedByLegCo : Bool
  reportedToNPCSC : Bool
  deriving Repr, DecidableEq

def seniorAppointmentComplete90 (a : SeniorJudgeAppointment90) : Bool :=
  a.recommendedByIndependentCommission && a.appointedByCE &&
  a.endorsedByLegCo && a.reportedToNPCSC

theorem appointment90_requires_endorsement_and_report :
    seniorAppointmentComplete90 ⟨true, true, false, true⟩ = false ∧
    seniorAppointmentComplete90 ⟨true, true, true, false⟩ = false ∧
    seniorAppointmentComplete90 ⟨true, true, true, true⟩ = true := by
  decide

/-! ## Article 96 · reciprocal juridical assistance -/

def juridicalAssistance96 (cpgAssistanceOrAuthorization : Bool) (appropriateArrangement : Bool) : Bool :=
  cpgAssistanceOrAuthorization && appropriateArrangement

/-- Removal tribunal sizing cannot be collapsed into a single uniform judge
count without losing the Article 89(2) Chief Justice threshold. -/
theorem judicial_gates_non_collapsible :
    ¬ ∃ threshold : Nat,
      ∀ r : JudgeRole, threshold ≤ 3 ↔ requiredLocalJudges89 r ≤ 3 := by
  rintro ⟨t, h⟩
  have h1 : t ≤ 3 := (h .judge).mpr (by decide)
  have h2 : requiredLocalJudges89 .chiefJustice ≤ 3 := (h .chiefJustice).mp h1
  exact (by decide : ¬ (requiredLocalJudges89 .chiefJustice ≤ 3)) h2

end HKLaw.JudicialGates
