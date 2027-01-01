import HKLaw

/-! Smoke checks and axiom verification for `HKLaw.EmploymentTermination`. -/
open HKLaw HKLaw.EmploymentTermination

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

-- Cap. 57 s. 6(4) calendar-month notice end boundaries and inclusive day spans
example : oneMonthNoticeEnd 20260430 = some 20260531 := by decide +kernel
example : oneMonthNoticeSpanDays 20260430 = some 32 := by decide +kernel
example : oneMonthNoticeEnd 20250131 = some 20250228 := by decide
example : oneMonthNoticeSpanDays 20250201 = some 28 := by decide +kernel
example : oneMonthNoticeEnd 20240131 = some 20240229 := by decide
example : oneMonthNoticeSpanDays 20240201 = some 29 := by decide +kernel
example : oneMonthNoticeEnd 20230228 = some 20230331 := by decide
example : oneMonthNoticeEnd 20240228 = some 20240327 := by decide
example : oneMonthNoticeEnd 20250101 = some 20250131 := by decide
example : oneMonthNoticeSpanDays 20250101 = some 31 := by decide +kernel
example : oneMonthNoticeEnd 20250315 = some 20250414 := by decide
example : oneMonthNoticeEnd 20250230 = none := by decide

-- Cap. 57 s. 5(2): non-continuous contract proved > 1 month without signed writing -> deemed monthly, 32 days from 2026-04-30
example : classifyContractS5 false false true false = .nonContinuousDeemedMonthlyS5_2 := by decide
example : classifyContractS5 false false true true = .nonContinuousOther := by decide
example : minimumNoticeDaysAtAnchor ⟨.nonContinuousDeemedMonthlyS5_2, .none, none, none⟩ 20260430 = some 32 := by decide +kernel
example : minimumNoticeDaysAtAnchor ⟨.nonContinuousDeemedMonthlyS5_2, .none, some 3, none⟩ 20260430 = some 7 := by decide +kernel
example : employerCap57GateAtAnchor ⟨.nonContinuousDeemedMonthlyS5_2, .none, none, none⟩ 20260430 (.noticeOrPILON 31) false = some false := by decide +kernel
example : employerCap57GateAtAnchor ⟨.nonContinuousDeemedMonthlyS5_2, .none, none, none⟩ 20260430 (.noticeOrPILON 32) false = some true := by decide +kernel

-- Probation (ss. 6(3), 6(3A)), s. 5 deemed-monthly (ss. 6(2)(a)-(b)),
-- other continuous (s. 6(2)(c)), and non-continuous other boundaries
example : minimumNoticeDays ⟨.continuousDeemedMonthlyS5_1, .firstMonth, none, none⟩ 31 = some 0 := by decide
example : minimumNoticeDays ⟨.nonContinuousDeemedMonthlyS5_2, .firstMonth, some 30, none⟩ 32 = some 0 := by decide
example : minimumNoticeDays ⟨.continuousOther, .firstMonth, some 14, none⟩ 31 = some 0 := by decide
example : minimumNoticeDays ⟨.continuousDeemedMonthlyS5_1, .afterFirstMonth, none, none⟩ 31 = some 7 := by decide
example : minimumNoticeDays ⟨.continuousDeemedMonthlyS5_1, .afterFirstMonth, some 3, none⟩ 31 = some 7 := by decide
example : minimumNoticeDays ⟨.continuousDeemedMonthlyS5_1, .afterFirstMonth, some 14, none⟩ 31 = some 14 := by decide
example : minimumNoticeDays ⟨.continuousDeemedMonthlyS5_1, .none, none, none⟩ 28 = some 28 := by decide
example : minimumNoticeDays ⟨.continuousDeemedMonthlyS5_1, .none, none, none⟩ 32 = some 32 := by decide
example : minimumNoticeDays ⟨.continuousDeemedMonthlyS5_1, .none, some 3, none⟩ 31 = some 7 := by decide
example : minimumNoticeDays ⟨.continuousOther, .none, none, none⟩ 31 = none := by decide
example : minimumNoticeDays ⟨.continuousOther, .none, some 3, none⟩ 31 = some 7 := by decide
example : minimumNoticeDays ⟨.nonContinuousOther, .none, none, none⟩ 31 = none := by decide
example : minimumNoticeDays ⟨.nonContinuousOther, .none, some 0, none⟩ 31 = none := by decide
example : minimumNoticeDays ⟨.nonContinuousOther, .none, some 3, none⟩ 31 = some 3 := by decide

example : employerCap57Gate ⟨.continuousDeemedMonthlyS5_1, .none, none, none⟩ 31 .summaryDismissalS9 true = false := by decide
example : employerCap57Gate
    ⟨.continuousDeemedMonthlyS5_1, .none, none, some .misconductInconsistentWithDueFaithfulDischarge⟩
    31 .summaryDismissalS9 false = true := by decide

-- Severance & LSP: s. 9 entitlement vs actual use + visible bilingual question
example : statutoryPayment ⟨23, .redundancy31B, false, false⟩ = .none := by decide
example : statutoryPayment ⟨24, .redundancy31B, false, false⟩ = .severance31B := by decide
example : statutoryPayment ⟨24, .redundancy31B, false, true⟩ = .severance31B := by decide
example : statutoryPayment ⟨24, .redundancy31B, true, false⟩ = .severance31B := by decide
example : screenS31Forfeiture ⟨24, .redundancy31B, true, false⟩ =
    .entitledButDismissedWithNoticeOrPILONBilingualQuestion := by decide
example : statutoryPayment ⟨24, .redundancy31B, true, true⟩ = .none := by decide
example : statutoryPayment ⟨24, .layOff31B, true, true⟩ = .severance31B := by decide
example : statutoryPayment ⟨24, .fixedTermExpiryRedundancy, true, true⟩ = .severance31B := by decide

example : statutoryPayment ⟨59, .dismissalOther, false, false⟩ = .none := by decide
example : statutoryPayment ⟨60, .dismissalOther, false, false⟩ = .longService31R := by decide
example : statutoryPayment ⟨60, .dismissalOther, false, true⟩ = .longService31R := by decide
example : statutoryPayment ⟨60, .dismissalOther, true, false⟩ = .longService31R := by decide
example : screenS31Forfeiture ⟨60, .dismissalOther, true, false⟩ =
    .entitledButDismissedWithNoticeOrPILONBilingualQuestion := by decide
example : statutoryPayment ⟨60, .dismissalOther, true, true⟩ = .none := by decide
example : statutoryPayment ⟨60, .fixedTermExpiryNonRedundancy, true, true⟩ = .longService31R := by decide
example : statutoryPayment ⟨60, .resignationIllHealth, true, true⟩ = .longService31R := by decide
example : statutoryPayment ⟨60, .death31RA, true, true⟩ = .longService31R := by decide
example : statutoryPayment ⟨60, .resignationAge65Plus, true, true⟩ = .longService31R := by decide

-- Axiom checks for every theorem in HKLaw.EmploymentTermination
#print axioms HKLaw.EmploymentTermination.one_month_notice_end_eq
#print axioms HKLaw.EmploymentTermination.cap59_6ba19_neutral
#print axioms HKLaw.EmploymentTermination.non_continuous_s5_2_april_30_2026_32_days
#print axioms HKLaw.EmploymentTermination.first_month_probation_overrides_agreed
#print axioms HKLaw.EmploymentTermination.after_first_month_seven_day_floor
#print axioms HKLaw.EmploymentTermination.s5_deemed_or_continuous_agreed_seven_day_floor
#print axioms HKLaw.EmploymentTermination.non_continuous_other_no_zero_leak
#print axioms HKLaw.EmploymentTermination.unagreed_non_s5_no_statutory_default
#print axioms HKLaw.EmploymentTermination.unagreed_non_s5_notice_gate_false
#print axioms HKLaw.EmploymentTermination.severance_lsp_mutually_exclusive
#print axioms HKLaw.EmploymentTermination.severance_24_month_iff
#print axioms HKLaw.EmploymentTermination.lsp_60_month_iff
#print axioms HKLaw.EmploymentTermination.s31c1_forfeiture_bars_severance
#print axioms HKLaw.EmploymentTermination.s31s1_forfeiture_bars_lsp
#print axioms HKLaw.EmploymentTermination.s9_entitlement_distinguished_from_actual_use
#print axioms HKLaw.EmploymentTermination.s9_entitled_and_exercised_bars_both
#print axioms HKLaw.EmploymentTermination.non_dismissal_events_not_forfeited_by_s9
#print axioms HKLaw.EmploymentTermination.s31s1_does_not_apply_to_death_or_age65
#print axioms HKLaw.EmploymentTermination.death_and_age65_not_forfeited_by_s9
#print axioms HKLaw.EmploymentTermination.statutory_payment_eq_severance_iff
#print axioms HKLaw.EmploymentTermination.statutory_payment_eq_lsp_iff
