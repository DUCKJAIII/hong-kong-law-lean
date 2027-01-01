import HKLaw.ExposureLimits

/-! Smoke checks and axiom verification for `HKLaw.ExposureLimits`. -/
open HKLaw

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

example : ExposureLimits.historyHits155S.length = 9 := by decide +kernel
example : ExposureLimits.screenDeemedRule6 .rule102 true .s87A .consolidated = some ⟨.rule23, .consolidated, 20190701⟩ := by decide
example : ExposureLimits.screenDeemedRule6 .rule102 true .s87A .unconsolidatedAndConsolidated = some ⟨.rule23, .unconsolidatedAndConsolidated, 20190701⟩ := by decide
example : ExposureLimits.screenDeemedRule6 .rule102 true .s87A .unconsolidated = none := by decide
example : ExposureLimits.screen103 .express87A_2_a true false true true (some 20190930) = .deemedRule24_1Valid true := by decide
example : ExposureLimits.screen103 .express87A_2_a true false true false (some 20190930) = .deemedRule24_1Valid false := by decide
example : ExposureLimits.screen103 .deemedVia87A_3 true false true true none = .unknownCompletionDate true := by decide
example : ExposureLimits.screen103 .express87A_2_a true false true true (some 20190931) = .invalidOrOutOfWindowDate := by decide
example : ExposureLimits.screen122 true true false 20190930 = .activeDeemedRule92_1 false := by decide
example : ExposureLimits.screen122 true true true 20190630 = .beforeBelrCommencement := by decide
#print axioms HKLaw.ExposureLimits.cap155S_history_captured
#print axioms HKLaw.ExposureLimits.cap155S_batch002_partition
#print axioms HKLaw.ExposureLimits.double_83_and_parent_edition_paths
#print axioms HKLaw.ExposureLimits.prefix_strip_collides_on_s83
#print axioms HKLaw.ExposureLimits.screenDeemedRule6_iff
#print axioms HKLaw.ExposureLimits.screenDeemedRule6_boundaries
#print axioms HKLaw.ExposureLimits.bare_s79A_target_cannot_route
#print axioms HKLaw.ExposureLimits.both_87A_3_sources_qualify103
#print axioms HKLaw.ExposureLimits.screen103_valid_iff
#print axioms HKLaw.ExposureLimits.screen103_preheld_bars_further_acquisition
#print axioms HKLaw.ExposureLimits.screen103_boundaries
#print axioms HKLaw.ExposureLimits.screen122_active_iff
#print axioms HKLaw.ExposureLimits.screen122_sunset
#print axioms HKLaw.ExposureLimits.screen122_boundaries
