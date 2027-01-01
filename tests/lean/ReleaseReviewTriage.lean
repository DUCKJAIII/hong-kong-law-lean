import HKLaw

/-! Smoke checks and axiom verification for `HKLaw.ReleaseReviewTriage`. -/
open HKLaw
open HKLaw.ReleaseReviewTriage

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

-- Cap. 372 s. 40(1)-(3) date, validity, snapshot-ceiling, limb, and re-suspension boundaries.
example : concessionSuspensionScreen 00010101 ⟨.s40_1_a, false, false, 20071202, none⟩ =
    some .beforeMergerS40NotEngaged := by decide
example : concessionSuspensionScreen 20071201 ⟨.s40_1_a, false, false, 20071202, none⟩ =
    some .beforeMergerS40NotEngaged := by decide
example : concessionSuspensionScreen 20071202 ⟨.s40_1_a, false, true, 20071202, some 20071101⟩ =
    some .concessionNotActive := by decide
example : concessionSuspensionScreen 20071202 ⟨.s40_1_a, true, false, 20071202, none⟩ =
    some .suspendedDuringConcession := by decide
example : concessionSuspensionScreen 20071202 ⟨.s40_1_a, true, true, 20071202, none⟩ =
    some .franchiseExceptionS40_2 := by decide
example : concessionSuspensionScreen 20071202 ⟨.s40_1_a, true, false, 20071202, some 20071201⟩ =
    some .savingS40_3 := by decide
example : concessionSuspensionScreen 20071202 ⟨.s40_1_a, true, false, 20071202, some 20071202⟩ =
    some .suspendedDuringConcession := by decide

-- Right accruing under s. 40(1)(a) while s. 40(2) disapplied suspension (20150715),
-- then assessed after re-suspension (relevantSuspensionDay = 20150901, day = 20151001).
example : concessionSuspensionScreen 20150715 ⟨.s40_1_a, true, true, 20071202, none⟩ =
    some .franchiseExceptionS40_2 := by decide
example : concessionSuspensionScreen 20151001 ⟨.s40_1_a, true, false, 20150901, some 20150715⟩ =
    some .savingS40_3 := by decide
example : concessionSuspensionScreen 20151001 ⟨.s40_1_a, true, false, 20150901, some 20150915⟩ =
    some .suspendedDuringConcession := by decide

-- `s40_1_b` and `s40_1_c` remain anchored to `20071202` and preserve pre-merger savings.
example : concessionSuspensionScreen 20071202 ⟨.s40_1_b, true, true, 20071202, none⟩ =
    some .suspendedDuringConcession := by decide
example : concessionSuspensionScreen 20071202 ⟨.s40_1_b, true, true, 20071202, some 20071130⟩ =
    some .savingS40_3 := by decide
example : concessionSuspensionScreen 20071202 ⟨.s40_1_c, true, true, 20071202, none⟩ =
    some .suspendedDuringConcession := by decide
example : concessionSuspensionScreen 20071202 ⟨.s40_1_c, true, true, 20071202, some 20071130⟩ =
    some .savingS40_3 := by decide
example : concessionSuspensionScreen 20260229 ⟨.s40_1_a, true, false, 20071202, none⟩ = none := by decide
example : concessionSuspensionScreen 20261207 ⟨.s40_1_a, true, false, 20071202, none⟩ =
    some .suspendedDuringConcession := by decide
example : concessionSuspensionScreen 20261208 ⟨.s40_1_a, true, false, 20071202, none⟩ = none := by decide

-- Repair gating via `HKLaw.Links.trial` retaining full verified `Links.Link` (edition + occurrence).
example :
    routeForRedirect "594B" "594D" .zhHant .chapterUnlisted
      (some ⟨Links.toll, { Links.verifiedInputs with targetConfirmedInBoth := false },
        Links.toll.observed, Links.toll.peer⟩) = .manualHistoricCheck "594B" "594D" := by decide
example :
    routeForRedirect "594B" "594D" .zhHant .chapterUnlisted
      (some ⟨Links.toll, Links.verifiedInputs, Links.toll.observed, Links.toll.peer⟩) =
      .verifiedHrefRepair { Links.toll.observed with href := "/hk/cap594B/s4D" } := by decide

-- Negative controls: mismatched target, mismatched language, and prefix collision (`"7"` vs `"77"`).
example :
    routeForRedirect "112" "250" .en .inactiveTarget
      (some ⟨Links.revenue, Links.verifiedInputs, Links.revenue.observed, Links.revenue.peer⟩) =
      .checkInactiveTarget "112" "250" := by decide
example :
    routeForRedirect "112" "32" .en .inactiveTarget
      (some ⟨Links.revenue, Links.verifiedInputs, Links.revenue.observed, Links.revenue.peer⟩) =
      .verifiedHrefRepair { Links.revenue.observed with href := "/hk/cap622" } := by decide
example :
    routeForRedirect "117" "77" .en .inactiveTarget
      (some ⟨Links.stamp, Links.verifiedInputs, Links.stamp.observed, Links.stamp.peer⟩) =
      .checkInactiveTarget "117" "77" := by decide
example :
    routeForRedirect "117" "77" .bilingual .inactiveTarget
      (some ⟨Links.stamp, Links.verifiedInputs, Links.stamp.observed, Links.stamp.peer⟩) =
      .checkInactiveTarget "117" "77" := by decide
example :
    routeForRedirect "117" "7" .zhHant .inactiveTarget
      (some ⟨Links.stamp, Links.verifiedInputs, Links.stamp.observed, Links.stamp.peer⟩) =
      .checkInactiveTarget "117" "7" := by decide
example : hrefMatchesTarget "/hk/cap77" "7" = false := by decide
example : hrefMatchesTarget "/hk/cap7/s1" "7" = true := by decide
example : hrefMatchesTarget "/hk/cap7" "" = false := by decide
example : hrefMatchesTarget "/hk/A303/s1" "A303" = true := by decide

-- Asymmetric `inactive_target` witnesses (`117 -> 77` zh-Hant-only vs `448C -> 369AC` en-only).
example : cap117To77.language = .zhHant ∧ cap117To77.targetStatusCode = 12 := by decide
example : cap448CTo369AC.language = .en ∧ cap448CTo369AC.targetStatusCode = 17 := by decide
example :
    routeForRedirect "117" "77" .zhHant .inactiveTarget
      (some ⟨Links.stamp, Links.verifiedInputs, Links.stamp.observed, Links.stamp.peer⟩) =
      .verifiedHrefRepair { Links.stamp.observed with href := "/hk/cap177" } := by decide
example :
    routeForRedirect "448C" "369AC" .en .inactiveTarget none =
      .checkInactiveTarget "448C" "369AC" := by decide

-- All six non-repair routes match the six `scripts/current.py` `FIX` actions.
example : routeForRedirect "10B" "10B" .bilingual .differentStructure none = .alignMainBody := by decide
example : routeForRedirect "1C" "372A" .en .suspendedTarget none = .checkSuspension "1C" "372A" := by decide
example : routeForRedirect "648" "585" .en .futureTarget none = .checkCommencement "648" "585" := by decide
example : routeForRedirect "1" "1" .en .filenameWithoutStamp none = .useSuppliedVersionDate := by decide

#print axioms HKLaw.ReleaseReviewTriage.triage_action_bijection
#print axioms HKLaw.ReleaseReviewTriage.release_review_totals
#print axioms HKLaw.ReleaseReviewTriage.inactive_target_asymmetric_split
#print axioms HKLaw.ReleaseReviewTriage.verified_repair_sound
#print axioms HKLaw.ReleaseReviewTriage.unlisted_chapter_requires_verified_repair
#print axioms HKLaw.ReleaseReviewTriage.cap594B_anchored_and_gated
#print axioms HKLaw.ReleaseReviewTriage.snapshot_mainbody_mismatches
#print axioms HKLaw.ReleaseReviewTriage.no_triage_code_only_inactive_classifier
#print axioms HKLaw.ReleaseReviewTriage.suspended_distinct_from_repeal
#print axioms HKLaw.ReleaseReviewTriage.suspended_pairs_anchored
#print axioms HKLaw.ReleaseReviewTriage.future_pairs_anchored
#print axioms HKLaw.ReleaseReviewTriage.concession_suspension_bounds
#print axioms HKLaw.ReleaseReviewTriage.s40_1_a_resuspension_saving_witness
