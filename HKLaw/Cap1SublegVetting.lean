import Std

/-!
# Cap. 1 subsidiary legislation vetting, repeal savings and delegation · 第 1 章附屬法例審議、保留及轉授

Models selected structural rules in the Interpretation and General Clauses
Ordinance (`Cap. 1`, 31 July 2026 edition):
- `s. 23`: effects of repeal (no revival; accrued rights/proceedings preserved)
- `s. 34`: negative vetting (`28`-day window, extendable by `21` days)
- `s. 35`: positive vetting (LegCo approval required before taking effect)
- `s. 43`: delegation excludes subsidiary legislation and appeals unless expressly authorized
https://www.elegislation.gov.hk/hk/cap1/s23
https://www.elegislation.gov.hk/hk/cap1/s34
https://www.elegislation.gov.hk/hk/cap1/s35
https://www.elegislation.gov.hk/hk/cap1/s43
-/

namespace HKLaw.Cap1SublegVetting

/-! ## Section 34 · negative vetting window -/

structure NegativeVettingFacts where
  laidOnLegCoTable : Bool
  daysSinceLaid : Nat
  extendedByResolution : Bool
  nextSittingCarryoverDays : Nat
  deriving Repr, DecidableEq

def vettingDeadlineDays34 (f : NegativeVettingFacts) : Nat :=
  if f.extendedByResolution then 28 + 21 + f.nextSittingCarryoverDays else 28

def amendableUnder34 (f : NegativeVettingFacts) : Bool :=
  f.laidOnLegCoTable && decide (f.daysSinceLaid ≤ vettingDeadlineDays34 f)

theorem vetting34_extension_window :
    amendableUnder34 ⟨true, 28, false, 0⟩ = true ∧
    amendableUnder34 ⟨true, 29, false, 0⟩ = false ∧
    amendableUnder34 ⟨true, 29, true, 0⟩ = true ∧
    amendableUnder34 ⟨true, 49, true, 0⟩ = true ∧
    amendableUnder34 ⟨true, 50, true, 0⟩ = false ∧
    amendableUnder34 ⟨false, 10, false, 0⟩ = false := by
  decide

/-! ## Section 35 · positive vetting approval gate -/

structure PositiveVettingFacts where
  subjectToLegCoApproval : Bool
  approvedByResolution : Bool
  publishedInGazette : Bool
  deriving Repr, DecidableEq

def sublegEffective35 (f : PositiveVettingFacts) : Bool :=
  f.publishedInGazette && (!f.subjectToLegCoApproval || f.approvedByResolution)

theorem positive35_blocks_without_approval :
    sublegEffective35 ⟨true, false, true⟩ = false ∧
    sublegEffective35 ⟨true, true, true⟩ = true ∧
    sublegEffective35 ⟨true, true, false⟩ = false ∧
    sublegEffective35 ⟨false, false, true⟩ = true := by
  decide

/-! ## Section 23 · effect of repeal savings -/

structure RepealSavingsFacts where
  rightOrLiabilityAccruedBeforeRepeal : Bool
  contraryIntentionAppears : Bool
  revivesUnenforcedProvision : Bool
  deriving Repr, DecidableEq

def rightSurvivesRepeal23 (f : RepealSavingsFacts) : Bool :=
  f.rightOrLiabilityAccruedBeforeRepeal && !f.contraryIntentionAppears

def revivalAllowed23 (f : RepealSavingsFacts) : Bool :=
  !f.revivesUnenforcedProvision || f.contraryIntentionAppears

theorem repeal23_preserves_accrued_rights :
    rightSurvivesRepeal23 ⟨true, false, true⟩ = true ∧
    rightSurvivesRepeal23 ⟨true, true, false⟩ = false ∧
    revivalAllowed23 ⟨true, false, true⟩ = false := by
  decide

/-! ## Section 43 · delegation exclusions -/

inductive PowerKind where
  | administrative
  | makeSubsidiaryLegislation
  | hearAppeal
  deriving Repr, DecidableEq

structure DelegationFacts43 where
  kind : PowerKind
  expresslyAuthorizedToDelegate : Bool
  deriving Repr, DecidableEq

def delegableUnder43 (f : DelegationFacts43) : Bool :=
  match f.kind with
  | .administrative => true
  | .makeSubsidiaryLegislation | .hearAppeal => f.expresslyAuthorizedToDelegate

theorem delegation43_excludes_subleg_and_appeals :
    delegableUnder43 ⟨.administrative, false⟩ = true ∧
    delegableUnder43 ⟨.makeSubsidiaryLegislation, false⟩ = false ∧
    delegableUnder43 ⟨.hearAppeal, false⟩ = false ∧
    delegableUnder43 ⟨.makeSubsidiaryLegislation, true⟩ = true ∧
    delegableUnder43 ⟨.hearAppeal, true⟩ = true := by
  decide

end HKLaw.Cap1SublegVetting
