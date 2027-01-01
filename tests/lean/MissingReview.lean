import HKLaw.MissingReview

/-! Smoke checks and axiom verification for `HKLaw.MissingReview`. -/
open HKLaw

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

example : MissingReview.reviewed.length = 400 := by decide +kernel
example : MissingReview.routeTally .printedPath = (197, 206) := by decide +kernel
example : MissingReview.screenCap541B_2A_4 true true true true (some 20260504) = .postponedToWorkingDay 20260504 := by decide
example : MissingReview.screenCap541B_2A_4 true false true true (some 20260504) = .formerMissingDayAndMonth := by decide
example : MissingReview.screenCap541B_2A_4 true true false true (some 20260504) = .outsideTable1OrDifferentDates := by decide
example : MissingReview.selectSbmFormula false .group2aCryptoAsset .deltaBucketCapital_281I_2_e = none := by decide
example : MissingReview.selectSbmFormula true .group2aCryptoAsset .deltaBucketCapital_281I_2_e = some .formula32 := by decide
example : MissingReview.bilingualSplitItems.length = 3 := by decide +kernel
example : MissingReview.corruptedS2_3Items.length = 4 := by decide +kernel
#print axioms HKLaw.MissingReview.noExactKey_block_partition
#print axioms HKLaw.MissingReview.reviewed_covers_noExactKey
#print axioms HKLaw.MissingReview.route_totals_and_printed_gate
#print axioms HKLaw.MissingReview.layout_partition
#print axioms HKLaw.MissingReview.layout_edition_paths
#print axioms HKLaw.MissingReview.cap541B_s2A_4_a_requires_day_and_month
#print axioms HKLaw.MissingReview.cap541B_rollover_boundaries
#print axioms HKLaw.MissingReview.crypto2a_trading_book_substitutes_and_banking_book_excluded
#print axioms HKLaw.MissingReview.schedule_exact_and_main_body_collision
#print axioms HKLaw.MissingReview.cap112_schedule16E_paths
#print axioms HKLaw.MissingReview.schedule_scope_required_for_cap112_80_2Z
#print axioms HKLaw.MissingReview.printedPath_xml_anomalies
#print axioms HKLaw.MissingReview.no_single_xml_key_for_cap514_s113
#print axioms HKLaw.MissingReview.no_single_xml_key_for_cap514_s113
