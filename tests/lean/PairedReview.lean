import HKLaw

/-! Smoke checks and axiom verification for `HKLaw.PairedReview`. -/
open HKLaw

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

example : PairedReview.reviewed.length = 10 := by decide
example : PairedReview.cap7HistoricalScreen ⟨true, none, some true⟩ = .unresolved := by decide

#print axioms HKLaw.PairedReview.reviewed_totals
#print axioms HKLaw.PairedReview.glyph_direction_not_uniform
#print axioms HKLaw.PairedReview.cap7_missing_1985_text_stays_unresolved
