import HKLaw.AlignmentReview

/-! Smoke checks and axiom verification for `HKLaw.AlignmentReview`. -/
open HKLaw

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

example : AlignmentReview.auditSalaryScreen ⟨true, some true, true⟩ = .rejectCurrentSubstitution := by decide
example : AlignmentReview.auditSalaryScreen ⟨true, none, false⟩ = .needsPriorText := by decide

#print axioms HKLaw.AlignmentReview.alignment_partition
#print axioms HKLaw.AlignmentReview.review_covers_snapshot
#print axioms HKLaw.AlignmentReview.route_totals
#print axioms HKLaw.AlignmentReview.lookup_states_cannot_route
#print axioms HKLaw.AlignmentReview.cap122_current_substitution_rejected
