import HKLaw

/-! Smoke checks and axiom verification for `HKLaw.Cap59SafetyTraining`. -/
open HKLaw.Cap59SafetyTraining

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

-- s. 6BA(6) expiry: bounds, defaults, invalid dates, unchecked, and leap day 29 Feb
example : resolveExpiry6BA6 false 20240501 .unspecifiedInCertificate = .noCertificate := by
  decide +kernel
example : resolveExpiry6BA6 true 20240230 .unspecifiedInCertificate = .invalidIssueDay := by
  decide +kernel
example : resolveExpiry6BA6 true 20240501 .unknownUnchecked = .unknownUnchecked := by
  decide +kernel
example : resolveExpiry6BA6 true 20240501 .unspecifiedInCertificate = .expiredOn 20270501 := by
  decide +kernel
example : resolveExpiry6BA6 true 20240501 (.specifiedDay 20240430) =
    .invalidSpecifiedDay .beforeIssueDay := by
  decide +kernel
example : resolveExpiry6BA6 true 20240501 (.specifiedDay 20250430) =
    .invalidSpecifiedDay .beforeOneYear := by
  decide +kernel
example : resolveExpiry6BA6 true 20240501 (.specifiedDay 20250501) = .expiredOn 20250501 := by
  decide +kernel
example : resolveExpiry6BA6 true 20240501 (.specifiedDay 20270501) = .expiredOn 20270501 := by
  decide +kernel
example : resolveExpiry6BA6 true 20240501 (.specifiedDay 20270502) =
    .invalidSpecifiedDay .afterThreeYears := by
  decide +kernel
example : resolveExpiry6BA6 true 20240501 (.specifiedDay 20260229) =
    .invalidSpecifiedDay .invalidCalendarDate := by
  decide +kernel
example : resolveExpiry6BA6 true 20240229 .unspecifiedInCertificate none =
    .needsMonthEndFallback 20240229 36 := by
  decide +kernel
example : resolveExpiry6BA6 true 20240229 .unspecifiedInCertificate (some true) =
    .expiredOn 20270228 := by
  decide +kernel
example : resolveExpiry6BA6 true 20240229 (.specifiedDay 20250228) (some true) =
    .expiredOn 20250228 := by
  decide +kernel

-- s. 6BA(5) appointed day, grace period, invalid dates, contradictory states, prior cert gate
example : mayEmploy6BA5 0 (.existingBeforeAppointedDay (some false)) =
    .invalidFacts .invalidToday := by
  decide +kernel
example : mayEmploy6BA5 20019999 (.existingBeforeAppointedDay (some false)) =
    .invalidFacts .invalidToday := by
  decide +kernel
example : mayEmploy6BA5 20010430 (.existingBeforeAppointedDay (some false)) =
    .notYetOperative := by
  decide +kernel
example : mayEmploy6BA5 20010501 (.existingBeforeAppointedDay (some false)) = .allowed := by
  decide +kernel
example : mayEmploy6BA5 20010515 (.existingBeforeAppointedDay none) = .allowed := by
  decide +kernel
example : mayEmploy6BA5 20010601 (.existingBeforeAppointedDay (some false)) = .allowed := by
  decide +kernel
example : mayEmploy6BA5 20010602 (.existingBeforeAppointedDay (some false)) = .prohibited := by
  decide +kernel
example : mayEmploy6BA5 20261226 (.existingBeforeAppointedDay (some false)) = .prohibited := by
  decide +kernel
example : mayEmploy6BA5 20010430 (.newHireOnOrAfterAppointedDay 20010430 (some false)) =
    .invalidFacts .hireBeforeAppointedDay := by
  decide +kernel
example : mayEmploy6BA5 20010501 (.newHireOnOrAfterAppointedDay 20010501 (some false)) =
    .prohibited := by
  decide +kernel
example : mayEmploy6BA5 20010501 (.newHireOnOrAfterAppointedDay 20010501 none) =
    .unknown .missingCertificateStatus := by
  decide +kernel
example : mayEmploy6BA5 20260501 (.midEmploymentExpiry 20240101 20230415 false 20260415 (some false)) =
    .invalidFacts .noPriorValidCertification := by
  decide +kernel
example : mayEmploy6BA5 20260420 (.midEmploymentExpiry 20240101 20230415 true 20260415 none) =
    .allowed := by
  decide +kernel
example : mayEmploy6BA5 20260515 (.midEmploymentExpiry 20240101 20230415 true 20260415 (some false)) =
    .allowed := by
  decide +kernel
example : mayEmploy6BA5 20260516 (.midEmploymentExpiry 20240101 20230415 true 20260415 (some false)) =
    .prohibited := by
  decide +kernel
example : mayEmploy6BA5 20240131 (.midEmploymentExpiry 20220101 20210131 true 20240131 (some false)) none =
    .allowed := by
  decide +kernel
example : mayEmploy6BA5 20240229 (.midEmploymentExpiry 20220101 20210131 true 20240131 (some false)) none =
    .unknown .needsMonthEndFallback := by
  decide +kernel
example : mayEmploy6BA5 20240229 (.midEmploymentExpiry 20220101 20210131 true 20240131 (some false))
    (some true) = .allowed := by
  decide +kernel
example : mayEmploy6BA5 20240301 (.midEmploymentExpiry 20220101 20210131 true 20240131 (some false))
    (some true) = .prohibited := by
  decide +kernel

-- s. 6BA(8)(b) 18-month register retention and EN .fromDay / ZH .after boundary divergence
example : registerRetention6BA8b 20240115 20250714 = .removalProhibited 20250715 := by
  decide +kernel
example : registerRetention6BA8b 20240115 20250715 = .originDivergenceReview 20250715 := by
  decide +kernel
example : registerRetention6BA8b 20240115 20250716 = .removalNotBarredBy8b 20250715 := by
  decide +kernel
example : registerRetention6BA8b 20240831 20260228 none = .needsMonthEndFallback := by
  decide +kernel
example : registerRetention6BA8b 20240831 20260228 (some true) =
    .originDivergenceReview 20260228 := by
  decide +kernel
example : registerRetention6BA8b 20010430 20010501 = .beforeAppointedDay := by
  decide +kernel

-- Post-hire certificate issue: queried on hiring day before certificate issue -> .prohibited
example : mayEmploy6BA5 20240101 (.midEmploymentExpiry 20240101 20240115 true 20270115 none) =
    .prohibited := by
  decide +kernel
example : mayEmploy6BA5 20240115 (.midEmploymentExpiry 20240101 20240115 true 20270115 none) =
    .allowed := by
  decide +kernel

-- s. 6BA(9)–(11) replacement gates: duty to apply vs replacement issued after leaving employment
example : dutyToApply6BA9 ⟨true, true, true, false, none, false, 20280115⟩ = true := by
  decide +kernel
example : dutyToApply6BA9 ⟨true, true, false, false, none, false, 20280115⟩ = false := by
  decide +kernel
example : replacementOutcome ⟨true, true, true, false, some true, true, 20280115⟩ =
    .awaitingApplication := by
  decide +kernel
example : replacementOutcome ⟨true, true, false, false, none, false, 20280115⟩ =
    .noDutyToApplyAfterCessation := by
  decide +kernel
-- Applied while employed, left before issue:
example : replacementOutcome ⟨true, true, false, true, some true, false, 20280115⟩ =
    .dutyToIssuePendingIssue 20280115 := by
  decide +kernel
example : replacementExpiry ⟨true, true, false, true, some true, false, 20280115⟩ = none := by
  decide +kernel
example : replacementExpiry ⟨true, true, false, true, some true, true, 20280115⟩ =
    some 20280115 := by
  decide +kernel

-- s. 6BA(12)–(16) and (19)
example : assessOffence (.employ12 (some true) (some true) (some false)) = .liable 6 100000 := by
  decide +kernel
example : assessOffence (.employ12 (some true) (some true) (some true)) = .defenceEstablished := by
  decide +kernel
example : assessOffence (.falseStatement14 (some true) (some false)) = .liable 3 10000 := by
  decide +kernel
example : assessOffence (.officerProduction15 (some true) (some true)) = .defenceEstablished := by
  decide +kernel
example : assessOffence (.officerProduction15 (some true) (some false)) = .liable 3 10000 := by
  decide +kernel
example : assessOffence (.register16 (some true)) = .liable 4 25000 := by
  decide +kernel
example : classifyTermination19 (some false) (some false) = .outsideSection19 := by
  decide +kernel
example : classifyTermination19 (some true) (some false) = .barredFromSolely5bTermination := by
  decide +kernel
example : classifyTermination19 (some true) (some true) = .cap57RouteRequiredAndMet := by
  decide +kernel

#print axioms HKLaw.Cap59SafetyTraining.appointed_day_matches_snapshot
#print axioms HKLaw.Cap59SafetyTraining.temporal_periods_match_snapshot
#print axioms HKLaw.Cap59SafetyTraining.fines_match_snapshot
#print axioms HKLaw.Cap59SafetyTraining.expiry_no_certificate
#print axioms HKLaw.Cap59SafetyTraining.expiry_invalid_issue_day
#print axioms HKLaw.Cap59SafetyTraining.expiry_unchecked_not_defaulted
#print axioms HKLaw.Cap59SafetyTraining.expiry_default_uses_three_years
#print axioms HKLaw.Cap59SafetyTraining.expiry_specified_within_bounds
#print axioms HKLaw.Cap59SafetyTraining.employ_invalid_today_rejected
#print axioms HKLaw.Cap59SafetyTraining.resolve_cert_or_grace_unknown_within_grace
#print axioms HKLaw.Cap59SafetyTraining.employ_existing_unknown_within_grace_allowed
#print axioms HKLaw.Cap59SafetyTraining.employ_mid_expiry_unknown_within_grace_allowed
#print axioms HKLaw.Cap59SafetyTraining.employ_existing_grace_ends_after_june_2001
#print axioms HKLaw.Cap59SafetyTraining.employ_new_hire_before_appointed_day_rejected
#print axioms HKLaw.Cap59SafetyTraining.employ_new_hire_requires_cert
#print axioms HKLaw.Cap59SafetyTraining.employ_mid_expiry_requires_prior_cert
#print axioms HKLaw.Cap59SafetyTraining.retention_invalid_date_rejected
#print axioms HKLaw.Cap59SafetyTraining.retention_origin_divergence_on_boundary
#print axioms HKLaw.Cap59SafetyTraining.retention_prohibited_before_end
#print axioms HKLaw.Cap59SafetyTraining.retention_not_barred_after_end
#print axioms HKLaw.Cap59SafetyTraining.replacement_requires_application_and_issue
#print axioms HKLaw.Cap59SafetyTraining.replacement_expiry_preserves_original
#print axioms HKLaw.Cap59SafetyTraining.offence12_reasonable_belief_defence
#print axioms HKLaw.Cap59SafetyTraining.offence14_strict_on_unexpired_status
#print axioms HKLaw.Cap59SafetyTraining.offence15_reasonable_excuse_defence
#print axioms HKLaw.Cap59SafetyTraining.offence16_no_defence_when_contravened
#print axioms HKLaw.Cap59SafetyTraining.training_statement_precludes_s6ba14
#print axioms HKLaw.Cap59SafetyTraining.termination19_outside_when_not_cap57_employee
#print axioms HKLaw.Cap59SafetyTraining.termination19_barred_iff
#print axioms HKLaw.Cap59SafetyTraining.termination19_cap57_route_iff
#print axioms HKLaw.Cap59SafetyTraining.employ_mid_expiry_post_hire_issue_prohibited_before_issue
#print axioms HKLaw.Cap59SafetyTraining.replacement_survives_departure_after_application
