import HKLaw

/-! Smoke checks and axiom verification for `HKLaw.JudicialGates`. -/
open HKLaw
open HKLaw.JudicialGates

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

-- Art. 82: requires both need to invite and a judge from another common-law jurisdiction
example : cfaInvitePermitted82 ⟨true, true⟩ = true := by decide
example : cfaInvitePermitted82 ⟨true, false⟩ = false := by decide
example : cfaInvitePermitted82 ⟨false, true⟩ = false := by decide

-- Art. 87(2): lawful arrest and conviction on the specific checked charge
example : guaranteesRespected87_2 ⟨true, true, false, false, true⟩ = false := by decide
example : guaranteesRespected87_2 ⟨true, true, false, true, false⟩ = true := by decide
example : guaranteesRespected87_2 ⟨false, false, false, false, false⟩ = true := by decide

-- Arts. 89 & 90(2): tribunal appointing authority, size, JudicialPost endorsement, record report
example : mayRemoveJudge89_90 ⟨.chiefJustice, .misbehaviour, .chiefExecutive, 3, true, true, true, true⟩ = false := by decide
example : mayRemoveJudge89_90 ⟨.chiefJustice, .misbehaviour, .chiefJusticeCFA, 5, true, true, true, true⟩ = false := by decide
example : mayRemoveJudge89_90 ⟨.chiefJustice, .misbehaviour, .chiefExecutive, 5, true, true, true, false⟩ = true := by decide
example : appointmentEffective88_90 ⟨.highCourtChiefJudge, true, false, true, true⟩ = false := by decide
example : appointmentEffective88_90 ⟨.otherJudge, true, false, true, false⟩ = true := by decide

#print axioms HKLaw.JudicialGates.cfa82_requires_need_and_other_common_law_judge
#print axioms HKLaw.JudicialGates.criminal87_2_lawful_arrest_and_charge_specific_conviction
#print axioms HKLaw.JudicialGates.removal89_90_checks_appointer_size_and_endorsement
#print axioms HKLaw.JudicialGates.appointment90_endorsement_by_post_and_record_separation
#print axioms HKLaw.JudicialGates.judicial_gates_non_collapsible
