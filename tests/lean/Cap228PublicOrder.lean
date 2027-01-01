import HKLaw

/-! Smoke checks and axiom verification for `HKLaw.Cap228PublicOrder`. -/
open HKLaw.Cap228PublicOrder

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

private def intentWeaponOnly : S17Intent :=
  ⟨some false, some true, some false, some false⟩
private def intentRestraintOnly : S17Intent :=
  ⟨some true, some false, some false, some false⟩
private def intentAccessOnly : S17Intent :=
  ⟨some false, some false, some true, some false⟩
private def intentUnrelatedOnly : S17Intent :=
  ⟨some false, some false, some false, some true⟩
private def intentUnknownAccess : S17Intent :=
  ⟨some false, some false, none, some false⟩

-- s. 17: category-matched intent per HKSAR v Chan Chun Kit [2022] HKCFA 15 at [81]-[84]
example : evalS17 ⟨some true, .offensiveWeapon, intentWeaponOnly, some false⟩ = some true := by decide
-- Unrelated unlawful purpose (e.g. possessing crowbar, handcuffs, or offensive weapon for unrelated unlawful purpose) -> some false
example : evalS17 ⟨some true, .crowbar, intentUnrelatedOnly, some false⟩ = some false := by decide
example : evalS17 ⟨some true, .handcuffs, intentUnrelatedOnly, some false⟩ = some false := by decide
example : evalS17 ⟨some true, .offensiveWeapon, intentUnrelatedOnly, some false⟩ = some false := by decide
-- Cross-category mismatch (e.g. crowbar with restraint intent but not unlawful-access intent) -> some false
example : evalS17 ⟨some true, .crowbar, intentRestraintOnly, some false⟩ = some false := by decide
example : evalS17 ⟨some true, .crowbar, intentAccessOnly, some false⟩ = some true := by decide
example : evalS17 ⟨some true, .otherInstrument none, intentAccessOnly, some false⟩ = none := by decide
example : evalS17 ⟨some true, .handcuffs, intentRestraintOnly, some true⟩ = some false := by decide
example : evalS17 ⟨some true, .crowbar, intentUnknownAccess, some false⟩ = none := by decide
example : evalS17 ⟨some true, .wristRestraint, intentRestraintOnly, some false⟩ = some true := by decide
example : evalS17 ⟨some true, .otherPhysicalRestraint (some false), intentRestraintOnly, some false⟩ = some false := by decide

-- s. 19: simulated bomb — possession/custody/control, public-place test, dual defences
example : evalS19 ⟨some false, some true, some false, some true, some false, some false⟩ = some true := by decide
example : evalS19 ⟨some true, some false, some false, some true, some false, some true⟩ = some false := by decide
example : evalS19 ⟨some true, some false, some false, some true, some true, none⟩ = some false := by decide
example : evalS19 ⟨some true, some false, some false, none, some false, some false⟩ = none := by decide
example : evalS19 ⟨some false, some false, some true, some true, some false, none⟩ = none := by decide

-- s. 22: false pretence and s. 22(2) presumption restricted strictly to pretending to be a public officer
example : s22NotOfficerPresumed .pretendingToBePublicOfficer none = some true := by decide
example : s22NotOfficerPresumed .pretendingAbleToProcureOfficer none = none := by decide
example : s22NotOfficerPresumed .pretendingAbleToProcureOfficer (some false) = none := by decide
example : evalS22 ⟨some true, some false, some true, .asPublicOfficer none, some false⟩ = some true := by decide
example : evalS22 ⟨some true, some false, some true, .asPublicOfficer (some true), some false⟩ = some false := by decide
-- Separate s. 22(1) limb: pretending to be able to procure an officer requires affirmative falsity (no s. 22(2) presumption)
example : evalS22 ⟨some false, some true, some true, .ableToInfluence (some true) (some true), some false⟩ = some true := by decide
example : evalS22 ⟨some false, some true, some true, .ableToInfluence (some true) none, some false⟩ = none := by decide
example : evalS22 ⟨some false, some true, some true, .ableToInfluence (some true) (some false), some false⟩ = some false := by decide
example : evalS22 ⟨some true, some false, some true, .ableToInfluence (some false) (some true), some false⟩ = some false := by decide

-- s. 22 penalty gate: withheld spelling control returns none unless verified
example : s22Penalty? none = none := by decide
example : s22Penalty? (some false) = none := by decide
example : s22Penalty? (some true) = some ⟨1, 2000, 6, .fineOrImprisonment⟩ := by decide

-- s. 23: resisting/obstructing public officer, other person, or assisting person
example : evalS23 ⟨some true, some false, .publicOfficer (some true), some true, some false⟩ = some true := by decide
example : evalS23 ⟨some true, some false, .publicOfficer (some false), some true, some false⟩ = some false := by decide
example : evalS23 ⟨some true, some false, .publicOfficer none, some true, some false⟩ = none := by decide
example : evalS23 ⟨some false, some true, .otherPerson (some true), some true, some false⟩ = some true := by decide
example : evalS23 ⟨some false, some true, .otherPerson none, some true, some false⟩ = none := by decide
example : evalS23 ⟨some true, some false, .assistingPerson (some true) (some false), some true, some false⟩ = some false := by decide
example : evalS23 ⟨some true, some false, .assistingPerson (some false) (some true), some true, some false⟩ = some false := by decide
example : evalS23 ⟨some true, some false, .assistingPerson none (some true), some true, some false⟩ = none := by decide
example : evalS23 ⟨some true, some false, .publicOfficer (some true), some true, some true⟩ = some false := by decide

-- s. 27: power to apprehend and bilingual separation of possible vs actual police handover
private def appOk : S27ApprehendFacts :=
  ⟨some true, some true, .servantOfOwner (some true), some false⟩
example : evalS27Apprehend ⟨some true, some true, .ownerOfProperty (some true), some false⟩ = some true := by decide
-- Handover not yet possible and not yet delivered -> detention permitted
example : evalS27Detain appOk ⟨some false, some false⟩ = some true := by decide
example : screenS27Detention appOk ⟨some false, some false⟩ = .detentionPermittedPendingPossibleHandover := by decide
-- Handover possible while actual handover is still pending -> continued holding barred, must deliver now
example : evalS27Detain appOk ⟨some true, some false⟩ = some false := by decide
example : screenS27Detention appOk ⟨some true, some false⟩ = .handoverPossibleMustDeliverNow := by decide
-- Actual handover into police custody completed -> custodyTransferredToPolice
example : evalS27Detain appOk ⟨some true, some true⟩ = some false := by decide
example : screenS27Detention appOk ⟨some true, some true⟩ = .custodyTransferredToPolice := by decide
example : evalS27Apprehend ⟨some true, none, .ownerOfProperty (some true), some false⟩ = none := by decide
example : evalS27Apprehend ⟨some true, some true, .ownerOfProperty (some true), some true⟩ = some false := by decide

-- s. 34: no double punishment and uncompensated hurt/damage
example : evalS34Indictment ⟨some true, some false⟩ = some true := by decide
example : evalS34Indictment ⟨some true, some true⟩ = some false := by decide
example : evalS34Indictment ⟨some false, some false⟩ = some false := by decide
example : evalS34Indictment ⟨none, some false⟩ = none := by decide
example : evalS34CivilAction ⟨some true, some false⟩ = some true := by decide
example : evalS34CivilAction ⟨some true, some true⟩ = some false := by decide
example : evalS34CivilAction ⟨some true, none⟩ = none := by decide

#print axioms HKLaw.Cap228PublicOrder.infoRefines_refl
#print axioms HKLaw.Cap228PublicOrder.infoRefines_trans
#print axioms HKLaw.Cap228PublicOrder.neg_mono
#print axioms HKLaw.Cap228PublicOrder.conj_eq_some_true
#print axioms HKLaw.Cap228PublicOrder.disj_eq_some_true
#print axioms HKLaw.Cap228PublicOrder.disj_eq_some_false
#print axioms HKLaw.Cap228PublicOrder.conj_some_false_left
#print axioms HKLaw.Cap228PublicOrder.conj_some_false_right
#print axioms HKLaw.Cap228PublicOrder.disj_some_true_left
#print axioms HKLaw.Cap228PublicOrder.disj_some_true_right
#print axioms HKLaw.Cap228PublicOrder.neg_eq_some_true
#print axioms HKLaw.Cap228PublicOrder.unlessTrue_eq_some_true
#print axioms HKLaw.Cap228PublicOrder.conj_mono
#print axioms HKLaw.Cap228PublicOrder.disj_mono
#print axioms HKLaw.Cap228PublicOrder.unlessTrue_mono
#print axioms HKLaw.Cap228PublicOrder.lawfulAuthorityShield_blocks
#print axioms HKLaw.Cap228PublicOrder.lawfulAuthorityShield_unknown
#print axioms HKLaw.Cap228PublicOrder.lawfulAuthorityShield_mono
#print axioms HKLaw.Cap228PublicOrder.cap228_public_order_batch010_anchored
#print axioms HKLaw.Cap228PublicOrder.fine_mode_distinction
#print axioms HKLaw.Cap228PublicOrder.s17_engaged_iff
#print axioms HKLaw.Cap228PublicOrder.s17_unrelated_unlawful_purpose_insufficient
#print axioms HKLaw.Cap228PublicOrder.s17_lawful_authority_shields
#print axioms HKLaw.Cap228PublicOrder.s17_named_items_need_no_fit_proof
#print axioms HKLaw.Cap228PublicOrder.s17_mono
#print axioms HKLaw.Cap228PublicOrder.s19_engaged_iff
#print axioms HKLaw.Cap228PublicOrder.s19_either_defence_shields
#print axioms HKLaw.Cap228PublicOrder.s19_any_possession_mode_suffices
#print axioms HKLaw.Cap228PublicOrder.s19_lawful_authority_idempotent
#print axioms HKLaw.Cap228PublicOrder.s19_mono
#print axioms HKLaw.Cap228PublicOrder.s22_2_presumption_restricted_to_pretending_to_be_officer
#print axioms HKLaw.Cap228PublicOrder.s22_presumption_non_monotone
#print axioms HKLaw.Cap228PublicOrder.s22_as_officer_rebuttal_shields
#print axioms HKLaw.Cap228PublicOrder.s22_influence_requires_actual_falsity_and_duty
#print axioms HKLaw.Cap228PublicOrder.s22_mono_fixed_falsity
#print axioms HKLaw.Cap228PublicOrder.s22_spelling_control_behavior
#print axioms HKLaw.Cap228PublicOrder.s23_engaged_iff
#print axioms HKLaw.Cap228PublicOrder.s23_lawful_authority_shields
#print axioms HKLaw.Cap228PublicOrder.s23_other_person_requires_lawful_engagement
#print axioms HKLaw.Cap228PublicOrder.s23_assisting_person_requires_lawful_assistance
#print axioms HKLaw.Cap228PublicOrder.s23_ultra_vires_and_unverified_principal
#print axioms HKLaw.Cap228PublicOrder.s23_mono
#print axioms HKLaw.Cap228PublicOrder.s27_apprehend_iff
#print axioms HKLaw.Cap228PublicOrder.s27_handover_possible_vs_actual_delivery
#print axioms HKLaw.Cap228PublicOrder.s27_detain_ceases_on_police_delivery
#print axioms HKLaw.Cap228PublicOrder.s27_lawful_authority_bars_apprehension
#print axioms HKLaw.Cap228PublicOrder.s27_mono
#print axioms HKLaw.Cap228PublicOrder.s34_no_double_punishment
#print axioms HKLaw.Cap228PublicOrder.s34_indictment_requires_summary_offence_unpunished
#print axioms HKLaw.Cap228PublicOrder.s34_civil_action_requires_uncompensated_hurt
#print axioms HKLaw.Cap228PublicOrder.s34_mono
