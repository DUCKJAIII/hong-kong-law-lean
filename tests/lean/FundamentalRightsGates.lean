import HKLaw

/-! Smoke checks and axiom verification for `HKLaw.FundamentalRightsGates`. -/
open HKLaw
open HKLaw.FundamentalRightsGates

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

-- Art. 26: permanent resident eligible to vote but not to stand
example : mayVote26 ⟨true, true, false⟩ = true := by decide
example : mayStand26 ⟨true, true, false⟩ = false := by decide
example : mayVote26 ⟨false, true, true⟩ = false := by decide

-- Art. 28: reports whether any modelled prohibition is triggered
example : prohibitionTriggered28 ⟨false, false, false, false, false⟩ = false := by decide
example : prohibitionTriggered28 ⟨false, true, false, false, false⟩ = true := by decide
example : noProhibitionTriggered28 ⟨false, true, false, false, false⟩ = false := by decide

-- Art. 39(2): reuses ConstitutionalReview.screenRestriction39_2 and preserves .noRestrictionEngaged
example : screenRestriction39 ⟨false, false, false, false, false⟩ = .noRestrictionEngaged := by decide
example : screenRestriction39 ⟨true, true, false, true, true⟩ = .contravenesParagraph39_1 := by decide
example : screenRestriction39 ⟨true, true, true, true, true⟩ = .permitted := by decide

#print axioms HKLaw.FundamentalRightsGates.vote26_and_stand26_distinguished
#print axioms HKLaw.FundamentalRightsGates.art28_prohibition_triggered_iff
#print axioms HKLaw.FundamentalRightsGates.art35_first_paragraph_conjunction
#print axioms HKLaw.FundamentalRightsGates.restriction39_preserves_engagement_and_covenant_gates
#print axioms HKLaw.FundamentalRightsGates.restriction39_permitted_iff
