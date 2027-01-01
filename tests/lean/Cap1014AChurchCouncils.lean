import HKLaw.Cap1014AChurchCouncils

/-! Smoke checks and kernel dependency verification for `HKLaw.Cap1014AChurchCouncils`. -/
open HKLaw.Cap1014AChurchCouncils

-- Composition, deferred seat resolution, 1/5 co-option cap, and 6-month absence vacancy.
example : layRepresentativeEligible (some true) (some false) (some true) = some true := by decide
example : layRepresentativeEligible (some true) (some true) (some true) = some false := by decide
example : operativeLayRepresentativeSeats 10 (some (2026, 15)) 2026 = 10 := by decide
example : operativeLayRepresentativeSeats 10 (some (2026, 15)) 2027 = 15 := by decide
example : coOptionWithinOneFifth 10 2 = true := by decide
example : coOptionWithinOneFifth 9 2 = false := by decide
example : vacatesOfficeMidTerm false false false 5 = false := by decide
example : vacatesOfficeMidTerm false false false 6 = true := by decide

-- Clergyman approval, sub-regulation dual proviso, monument/alteration dual consent, and reg. 15(2).
example : clergymanAppointmentOrDismissalValid (some true) (some true) = some true := by decide
example : clergymanAppointmentOrDismissalValid (some true) none = none := by decide
example : councilSubRegulationValid (some true) (some true) (some true) (some false) = some false := by decide
example : monumentOrAlterationPermitted true (some true) (some true) (some true) = some true := by decide
example : monumentOrAlterationPermitted false (some true) (some false) (some true) = some true := by decide
example : bishopMustConveneSpecialMeeting 5 8 0 100 (some true) = .engaged := by decide
example : bishopMustConveneSpecialMeeting 4 8 10 100 (some true) = .engaged := by decide
example : bishopMustConveneSpecialMeeting 4 8 9 100 (some true) = .outside := by decide

-- Electoral roll, annual meeting (31 May, 15-elector quorum, clerical vote rule), and 7-day appeal.
example : qualifiedElector 18 (some true) (some false) (some false) (some true) = some true := by decide
example : qualifiedElector 17 (some true) (some false) (some false) (some true) = some false := by decide
example : electoralRollScheduleCompliant 28 14 14 30 = true := by decide
example : annualChurchMeetingQuorumAndDateOk 5 31 15 (some true) = some true := by decide
example : annualChurchMeetingQuorumAndDateOk 5 31 14 (some true) = some false := by decide
example : pollRequiredAtAnnualElection 6 5 3 = true := by decide
example : pollRequiredAtAnnualElection 6 5 2 = false := by decide
example : electoralAppealValidlyDecided (some true) 7 2 = some true := by decide
example : electoralAppealValidlyDecided (some true) 8 2 = some false := by decide
example : electoralAppealValidlyDecided (some true) 5 1 = some false := by decide

-- Appendix ordinary (1/3 quorum, 3/4 non-agenda override) vs emergency r. 7 meetings.
example : annualCouncilMeetingCountCompliant 4 = true := by decide
example : requisitionersMayConveneMeeting 4 12 8 false = true := by decide
example : requisitionersMayConveneMeeting 4 12 7 false = false := by decide
example : canTransactCouncilBusiness (.ordinary 10 7 12) 4 false 3 = true := by decide
example : canTransactCouncilBusiness (.ordinary 10 7 12) 4 false 2 = false := by decide
example : councilMotionCarried 5 4 none = some true := by decide
example : councilMotionCarried 4 4 (some true) = some true := by decide

#print axioms unconsented_candidate_ineligible
#print axioms same_year_seat_alteration_deferred
#print axioms following_year_seat_alteration_active
#print axioms coOption_over_one_fifth_barred
#print axioms six_month_absence_vacates
#print axioms clergyman_action_invalid_without_bishop_written_approval
#print axioms property_work_barred_without_prior_bishop_written_consent
#print axioms property_work_barred_without_trustee_delegation
#print axioms june_annual_meeting_out_of_time
#print axioms under15_electors_fails_annual_quorum
#print axioms clerical_chairman_barred_from_ordinary_council_election_vote
#print axioms appeal_after_seven_days_barred
#print axioms single_commission_member_cannot_decide_appeal
#print axioms emergency_meeting_bars_unlisted_business_even_if_unanimous
#print axioms ordinary_vs_emergency_quorum_contrast
#print axioms tie_resolved_by_chairman_casting_vote
#print axioms cap1014A_snapshots_verified
