import HKLaw

/-! Smoke checks and axiom verification for `HKLaw.LocalScopeQueue`. -/
open HKLaw.LocalScope HKLaw.LocalScope.Snapshot HKLaw.LocalScopeQueue

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

-- Boundary and counterexample checks anchored to `Snapshot.queue`.
example : queue.length = 41 := by decide +kernel
example : groupSum false .contrast + groupSum true .contrast = 36 := by decide +kernel
example : otherOrdinanceScreen ⟨true, none, none, none, none⟩ = .parentReferenceUnverified := by decide
example : otherOrdinanceScreen ⟨true, none, some false, some true, some true⟩ = .parentReferenceUnverified := by
  decide
example : otherOrdinanceScreen ⟨true, some false, none, some true, some true⟩ = .parentReferenceUnverified := by
  decide
example : otherOrdinanceScreen ⟨true, some true, some true, none, none⟩ = .parentReferenceUnverified := by
  decide
-- Failed local-term alignment leaves the pair for manual review unless genuine contrast evidence is confirmed.
example : otherOrdinanceScreen ⟨true, some true, some true, some false, none⟩ = .needsManualReview := by
  decide
example : otherOrdinanceScreen ⟨true, some true, some true, some false, some false⟩ = .needsManualReview := by
  decide
example : otherOrdinanceScreen ⟨true, some true, some false, some true, some false⟩ = .needsManualReview := by
  decide
example : otherOrdinanceScreen ⟨true, some true, some false, some true, some true⟩ = .genuineLocalContrast := by
  decide
example : otherOrdinanceScreen ⟨true, some true, some true, some false, some true⟩ = .genuineLocalContrast := by
  decide
example : otherOrdinanceScreen ⟨true, some true, some true, some true, some false⟩ = .alignedParentReference := by
  decide
example : numberedRefScreen ⟨"2", "2", some "2", some true⟩ = .matchesSubsection := by decide
example : numberedRefScreen ⟨"2A", "2A", some "2A", some true⟩ = .matchesSubsection := by decide
example : numberedRefScreen ⟨"3", "2", some "2", some true⟩ = .subsectionMismatch := by decide
example : numberedRefScreen ⟨"2", "2", some "3", some true⟩ = .subsectionMismatch := by decide
example : numberedRefScreen ⟨"2", "2", none, some false⟩ = .unresolved := by decide
example : numberedRefScreen ⟨"2", "2", some "2", none⟩ = .unresolved := by decide
example : probe cap1161_s14_2_f_leadIn cap21MainPlace cap21SchedPartIPlace = ⟨none, none⟩ := by
  decide +kernel
example : probe cap162C_s12_1_content cap21MainPlace cap21SchedPartIPlace = ⟨none, none⟩ := by
  decide +kernel
example : probe cap542_s20U_2_b_i_content cap21MainPlace cap21SchedPartIPlace = ⟨none, none⟩ := by
  decide +kernel
example : probe cap21_s7_3_c_content cap21CollidingPlace cap21SchedPartIPlace = ⟨none, none⟩ := by
  decide +kernel
example : probe cap21_s7_3_c_content cap21MainPlace cap21SchedPartIPlace = ⟨some true, some false⟩ := by
  decide +kernel

-- Axiom checks for every main theorem in `HKLaw.LocalScopeQueue`.
#print axioms HKLaw.LocalScopeQueue.queue_invariants
#print axioms HKLaw.LocalScopeQueue.matched_cues_with_caution_eq
#print axioms HKLaw.LocalScopeQueue.ordinance_breakdown
#print axioms HKLaw.LocalScopeQueue.subsidiary_breakdown
#print axioms HKLaw.LocalScopeQueue.queue_by_type_and_route
#print axioms HKLaw.LocalScopeQueue.type_totals_sum
#print axioms HKLaw.LocalScopeQueue.no_uniform_wider_side_section_ordinance
#print axioms HKLaw.LocalScopeQueue.no_uniform_wider_side_part_division
#print axioms HKLaw.LocalScopeQueue.no_uniform_wider_side_in_queue
#print axioms HKLaw.LocalScopeQueue.probe_none_of_subsidiary_or_nonplain
#print axioms HKLaw.LocalScopeQueue.non_ordinance_contrast_queue_count
#print axioms HKLaw.LocalScopeQueue.non_ordinance_contrast_all_blocked_by_probe
#print axioms HKLaw.LocalScopeQueue.otherOrdinance_rows_eq
#print axioms HKLaw.LocalScopeQueue.failed_local_alignment_needs_manual_review
#print axioms HKLaw.LocalScopeQueue.other_ordinance_genuine_contrast_requires_evidence
#print axioms HKLaw.LocalScopeQueue.other_ordinance_requires_all_three_checks
#print axioms HKLaw.LocalScopeQueue.numbered_rows_eq
#print axioms HKLaw.LocalScopeQueue.numbered_ref_screen_cases
#print axioms HKLaw.LocalScopeQueue.cap21_section7_space_screen
