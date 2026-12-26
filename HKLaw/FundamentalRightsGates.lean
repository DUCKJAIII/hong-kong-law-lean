import Std

/-!
# Fundamental rights gates in Basic Law Chapter III · 基本法第三章居民基本權利門檻

Models constitutional gates in Articles 25, 26, 28, 35, 39(2), and 40 of the
Basic Law (`Cap. A101`, 1 July 1997 edition):
https://www.basiclaw.gov.hk/en/basiclaw/chapter3.html
https://www.basiclaw.gov.hk/tc/basiclaw/chapter3.html

Substantive proportionality, ICCPR/ICESCR/ILO compatibility, and whether a
right is a "lawful traditional right" under Article 40 are external inputs.
-/

namespace HKLaw.FundamentalRightsGates

/-! ## Article 26 · right to vote and stand for election -/

structure ElectoralRightsFacts26 where
  permanentResident : Bool
  qualifiesInAccordanceWithLaw : Bool
  deriving Repr, DecidableEq

def mayVoteAndStand26 (f : ElectoralRightsFacts26) : Bool :=
  f.permanentResident && f.qualifiesInAccordanceWithLaw

theorem vote26_requires_permanent_resident :
    mayVoteAndStand26 ⟨false, true⟩ = false ∧
    mayVoteAndStand26 ⟨true, false⟩ = false ∧
    mayVoteAndStand26 ⟨true, true⟩ = true := by
  decide

/-! ## Article 28 · freedom of the person -/

structure LibertyFacts28 where
  arbitraryOrUnlawful : Bool
  torture : Bool
  arbitraryDeprivationOfLife : Bool
  deriving Repr, DecidableEq

def permittedUnder28 (f : LibertyFacts28) : Bool :=
  !f.arbitraryOrUnlawful && !f.torture && !f.arbitraryDeprivationOfLife

/-! ## Article 35 · confidential legal advice, access to courts, choice of lawyers -/

structure AccessToJusticeFacts35 where
  confidentialLegalAdviceAvailable : Bool
  accessToCourtsAvailable : Bool
  choiceOfLawyersAvailable : Bool
  judicialRemediesAvailable : Bool
  deriving Repr, DecidableEq

def accessSatisfied35 (f : AccessToJusticeFacts35) : Bool :=
  f.confidentialLegalAdviceAvailable && f.accessToCourtsAvailable &&
  f.choiceOfLawyersAvailable && f.judicialRemediesAvailable

theorem art35_access_and_counsel_conjunction (f : AccessToJusticeFacts35) :
    accessSatisfied35 f = true ↔
      f.confidentialLegalAdviceAvailable = true ∧
      f.accessToCourtsAvailable = true ∧
      f.choiceOfLawyersAvailable = true ∧
      f.judicialRemediesAvailable = true := by
  rcases f with ⟨a, b, c, d⟩
  cases a <;> cases b <;> cases c <;> cases d <;> decide

/-! ## Article 39(2) · dual restriction gate (prescribed by law + international covenants) -/

structure RestrictionFacts39 where
  prescribedByLaw : Bool
  compliesWithICCPRAsApplied : Bool
  compliesWithICESCRAsApplied : Bool
  compliesWithILOAsApplied : Bool
  deriving Repr, DecidableEq

def restrictionPermitted39 (f : RestrictionFacts39) : Bool :=
  f.prescribedByLaw && f.compliesWithICCPRAsApplied &&
  f.compliesWithICESCRAsApplied && f.compliesWithILOAsApplied

theorem restriction39_requires_law_and_covenants (f : RestrictionFacts39) :
    restrictionPermitted39 f = true ↔
      f.prescribedByLaw = true ∧
      f.compliesWithICCPRAsApplied = true ∧
      f.compliesWithICESCRAsApplied = true ∧
      f.compliesWithILOAsApplied = true := by
  rcases f with ⟨l, c1, c2, c3⟩
  cases l <;> cases c1 <;> cases c2 <;> cases c3 <;> decide

/-- Being prescribed by law alone is insufficient under Article 39(2) if any
applicable international covenant protection is contravened. -/
theorem art39_law_alone_insufficient :
    restrictionPermitted39 ⟨true, false, true, true⟩ = false ∧
    restrictionPermitted39 ⟨true, true, false, true⟩ = false ∧
    restrictionPermitted39 ⟨true, true, true, false⟩ = false ∧
    restrictionPermitted39 ⟨false, true, true, true⟩ = false ∧
    restrictionPermitted39 ⟨true, true, true, true⟩ = true := by
  decide

/-! ## Article 40 · lawful traditional rights of indigenous inhabitants of the New Territories -/

structure IndigenousRightFacts40 where
  indigenousInhabitantOfNT : Bool
  externallyFoundLawfulTraditional : Bool
  deriving Repr, DecidableEq

def protectedUnder40 (f : IndigenousRightFacts40) : Bool :=
  f.indigenousInhabitantOfNT && f.externallyFoundLawfulTraditional

end HKLaw.FundamentalRightsGates
