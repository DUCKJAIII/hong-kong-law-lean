import HKLaw.FineAnomalies

/-! Smoke checks and axiom verification for `HKLaw.FineAnomalies`. -/
open HKLaw

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

example : FineAnomalies.withheldBothNonempty.length = 15 := by decide
example : FineAnomalies.verifiedSpellingAmount ⟨"602", "s42_5", "leve1 4", 4⟩ none = none := by decide

#print axioms HKLaw.FineAnomalies.withheld_totals
#print axioms HKLaw.FineAnomalies.every_withheld_pair_is_same_numeral_repetition
#print axioms HKLaw.FineAnomalies.cap155_double_cap221_1_to_6
#print axioms HKLaw.FineAnomalies.cap155_tiers_7_to_9_outside_cap221
#print axioms HKLaw.FineAnomalies.spelling_controls_totals
#print axioms HKLaw.FineAnomalies.unverified_spelling_withheld
