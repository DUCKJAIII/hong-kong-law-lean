import HKLaw

/-! Smoke tests against the public import and examples used in the project guides. -/
open HKLaw

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

example : Catalogue.articleNumbers.length = 160 := by decide +kernel
example : resolve (.constitution 31) = .external := by decide
example : resolve (.article 31) = .indexed := by decide
example : Catalogue.readingFor 53 (.article 45) = none := by decide +kernel
example : Catalogue.readingFor 53 (.paragraph 53 1) = some .consequence := by decide +kernel
example : evaluateRole .procedure true true = none := by decide
example : Constitution.actingOffice .vacant false true false = some .finance := by decide
example : Constitution.localProposal159 36 24 90 60 false = false := by decide
example : Constitution.localProposal159 36 24 90 60 true = true := by decide
example : LegislativeLifecycle.timelyVacancySelection53_2 .vacant true 6 = true := by decide
example : LegislativeLifecycle.timelyVacancySelection53_2 .shortInability true 2 = false := by decide
example : LegislativeLifecycle.mayApproveUnilateralShortTerm51_2 ⟨true, false, true, true, 500, 500⟩ = true := by decide
example : LegislativeLifecycle.mayApproveUnilateralShortTerm51_2 ⟨true, true, true, true, 500, 500⟩ = false := by decide
example : LegislativeLifecycle.legcoTermYears69 0 = none := by decide
example : LegislativeLifecycle.legcoTermYears69 1 = some 2 := by decide
example : LegislativeLifecycle.legcoTermYears69 2 = some 4 := by decide
example : LegislativeLifecycle.timelyReconstitution70 true true 3 = true := by decide
example : LegislativeLifecycle.timelyReconstitution70 true true 4 = false := by decide
example : LegislativeLifecycle.billTakesEffect76 true true false = false := by decide
example : LegislativeLifecycle.presidentMustDeclare79 ⟨false, false, 0, false, false, false, true, false, false, false, false, 90, 0, 0, false, 0, 0⟩ = false := by decide
example : LegislativeLifecycle.presidentMustDeclare79 ⟨false, false, 0, false, false, false, true, true, false, false, false, 90, 0, 0, false, 0, 0⟩ = true := by decide
example : Timeline.listingCount 20171104 = some 13 := by decide +kernel
example : Timeline.anthemOrdinanceStarted 20171104 = some false := by decide
example : Companies.labels 766 = some [.s291, .s291A] := by decide +kernel
example : Continuity.notice114 (some 20140302) none none none = .preserveOld := by decide
example : Continuity.notice114 none (some true) (some true) (some true) = .needsReview := by decide
example : PublicOffice.excoAppointment55 ⟨true, true, false, 28, 7⟩ .legcoMember true 20220701 20270630 20270630 = true := by decide
example : PublicOffice.excoAppointment55 ⟨true, true, false, 28, 7⟩ .legcoMember true 20220701 20270701 20270630 = false := by decide
example : PublicOffice.maySitIn55_3 true true false = false := by decide
example : PublicOffice.maySitIn55_3 true true true = true := by decide
example : PublicOffice.compliesWith56 ⟨.introduceBill, ⟨false, false, false⟩, true, true, false, false⟩ = false := by decide
example : PublicOffice.compliesWith56 ⟨.introduceBill, ⟨false, false, false⟩, true, true, false, true⟩ = true := by decide
example : PublicOffice.judicialPersonalEligible90_92 .otherCFA ⟨false, false, true, 60, 0⟩ true = true := by decide
example : PublicOffice.judicialPersonalEligible90_92 .chiefJustice ⟨false, false, true, 60, 0⟩ true = false := by decide
example : PublicOffice.assumptionComplies104 (.judicial .otherCFA) ⟨true, true, true, false⟩ = false := by decide
example : PublicOffice.assumptionComplies104 (.judicial .otherCFA) ⟨true, true, true, true⟩ = true := by decide
example : Incorporation.amount8A1 .consequence ⟨false, false, true⟩ 0 = some 0 := by decide
example : Employment.firstFourPass 960 1020 1020 1080 = false := by decide
example : Wages.topUpCents 0 1 71 = 1 := by decide
example : Annex.memberPass ⟨40, 50, 20, 50⟩ = false := by decide
example : Annex.governmentPass ⟨40, 50, 20, 50⟩ = true := by decide
example : Inactive.tally .staleCandidate = (2, 2) := by decide
example : Inactive.tally .partialTarget = (18, 18) := by decide
example : Inactive.status622_s27 1 true = some .operational := by decide
example : Inactive.status622_s27 3 true = some .deferred := by decide
example : Inactive.screen105F ⟨.dlcs, some false, some true, some false⟩ = .outsideScope552_8_2 := by decide
example : Inactive.applicationWindow549_s90_5 20000815 = some false := by decide
example : Inactive.applicationWindow549_s90_5 20000816 = some true := by decide
example : Inactive.status549_s90 7 true (some 20000816) = some .protectedPriorPractice90_7 := by decide
example : Inactive.status549_s90 7 false (some 20000816) = some .unprotectedOrExpired90_7 := by decide
example : Inactive.status549_s90 5 = Inactive.status549_s90 5 false (some 20261207) := by decide
example : Inactive.status549_s90 7 true = Inactive.status549_s90 7 true (some 20261207) := by decide
example : Inactive.status549_s90 7 false = Inactive.status549_s90 7 false (some 20261207) := by decide

#print axioms HKLaw.Community.engaged_iff
#print axioms HKLaw.Community.no_scope_no_engagement
#print axioms HKLaw.Community.unresolved_exception
#print axioms HKLaw.Community.Examples.carry_checked
#print axioms HKLaw.Community.Examples.employerDemand_checked
#print axioms HKLaw.Community.Examples.officerDemand_checked
#print axioms HKLaw.Community.Examples.statement_checked
#print axioms HKLaw.Community.Examples.laterProduction_checked
#print axioms HKLaw.Community.Examples.applyAgain_checked
#print axioms HKLaw.Community.Examples.annualMeeting_checked
#print axioms HKLaw.Community.Examples.attendance_checked
#print axioms HKLaw.Community.Training.statement_iff
#print axioms HKLaw.Community.Training.missing_register_evidence
#print axioms HKLaw.Community.Training.statement_precludes_immediate
#print axioms HKLaw.Community.Training.later_iff
#print axioms HKLaw.Community.Training.later_precludes_immediate
#print axioms HKLaw.Community.Training.equivalent_for_carry
#print axioms HKLaw.Reading.differ_iff
#print axioms HKLaw.Annex.seventy_one_guarantees_split
#print axioms HKLaw.Constitution.condition_import_blocks_every_vacancy
#print axioms HKLaw.Continuity.corresponding_only_with_evidence
#print axioms HKLaw.Definitions.grounded_unique
#print axioms HKLaw.Employment.firstFourPass_iff
#print axioms HKLaw.Wages.topUpCents_iff
#print axioms HKLaw.Catalogue.headings_complete
#print axioms HKLaw.PublicOffice.exco_expires_with_appointing_ce
#print axioms HKLaw.PublicOffice.majority_rejection_requires_record
#print axioms HKLaw.PublicOffice.judicial_posts_completely_separated
#print axioms HKLaw.PublicOffice.citation_99_101_recorded_as_exceptionRule
#print axioms HKLaw.PublicOffice.reserved101_requires_sharedStatus
#print axioms HKLaw.PublicOffice.exception101_strictly_widens_general_and_bars_reserved
#print axioms HKLaw.PublicOffice.outside_recruitment_101_2_requires_outside_candidate
#print axioms HKLaw.PublicOffice.missing_either_pledge_fails_enumerated_roles
#print axioms HKLaw.Companies.paired
#print axioms HKLaw.Legislation.missing_cannot_choose
#print axioms HKLaw.Dormancy.unique_pair
#print axioms HKLaw.Subsections.target_in_range
#print axioms HKLaw.Subsections.Archive.source_and_occurrence_totals
#print axioms HKLaw.Subsections.Archive.reciprocal_5

#print axioms HKLaw.SourceText.Document.chunks_length
#print axioms HKLaw.Current.suspended_route
#print axioms HKLaw.Current.no_link_warnings_iff
#print axioms HKLaw.Registry.part_length
#print axioms HKLaw.Registry.Snapshot.catalogue_totals
#print axioms HKLaw.Registry.Snapshot.cap_372B_route
#print axioms HKLaw.Corrections.designs
#print axioms HKLaw.Corrections.matrimonial
#print axioms HKLaw.Corrections.memorandum
#print axioms HKLaw.Transitions.date_alone_insufficient
#print axioms HKLaw.Transitions.rule15_bounds
#print axioms HKLaw.Transitions.later_member
#print axioms HKLaw.Transitions.fixedPenalty237C_iff
#print axioms HKLaw.LegislativeLifecycle.citation_53_45_recorded_as_procedure
#print axioms HKLaw.LegislativeLifecycle.third_consecutive_ce_term_barred46
#print axioms HKLaw.LegislativeLifecycle.consecutive_cap_boundaries46
#print axioms HKLaw.LegislativeLifecycle.vacancy_selection_requires_vacancy_and_art45
#print axioms HKLaw.LegislativeLifecycle.vacancy_window_exceeded53_2
#print axioms HKLaw.LegislativeLifecycle.two_routes_in_51_are_mutually_exclusive
#print axioms HKLaw.LegislativeLifecycle.no_unilateral_short_term_when_already_approved51
#print axioms HKLaw.LegislativeLifecycle.no_unilateral_short_term_without_dissolution51
#print axioms HKLaw.LegislativeLifecycle.no_unilateral_short_term_above_prior_year51
#print axioms HKLaw.LegislativeLifecycle.citation_70_68_recorded_as_procedure
#print axioms HKLaw.LegislativeLifecycle.first_term_uniquely_two_years69
#print axioms HKLaw.LegislativeLifecycle.reconstitution_after_three_months_fails70
#print axioms HKLaw.LegislativeLifecycle.signature_without_promulgation_not_effective76
#print axioms HKLaw.LegislativeLifecycle.repassed_bill_without_signature_not_effective76
#print axioms HKLaw.LegislativeLifecycle.compound_grounds_79_1_4_6_require_both_limbs
#print axioms HKLaw.LegislativeLifecycle.consent_or_valid_reason_blocks_79_2
#print axioms HKLaw.LegislativeLifecycle.non_vote_grounds_need_no_plenary_division79
#print axioms HKLaw.LegislativeLifecycle.grounds_6_and_7_require_two_thirds_present
#print axioms HKLaw.LegislativeLifecycle.no_vote_free_screen_for_79_6_and_7
#print axioms HKLaw.Addresses.Snapshot.address_totals
#print axioms HKLaw.Addresses.Snapshot.count_noExactKey
#print axioms HKLaw.Current.Snapshot.totals
#print axioms HKLaw.DefinitionChecks.cap1005_s2_group1_checked
#print axioms HKLaw.DefinitionChecks.cap57_s2_1_group3_checked
#print axioms HKLaw.Paired.no_existence_only_selector
#print axioms HKLaw.Records.unresolved_citation
#print axioms HKLaw.Stale.captured
#print axioms HKLaw.Stale.same_words_different_edition
#print axioms HKLaw.Inactive.checkStatus_partition
#print axioms HKLaw.Inactive.review_covers_snapshot
#print axioms HKLaw.Inactive.decision_totals
#print axioms HKLaw.Inactive.status_tag_cannot_route
#print axioms HKLaw.Inactive.officeholder_does_not_resolve_105F
#print axioms HKLaw.Inactive.section_pending_tag_misclassifies_s27
#print axioms HKLaw.Inactive.outside_scope_105F_distinct_from_missing
#print axioms HKLaw.Inactive.cap549_s90_contrasts
#print axioms HKLaw.RoleScan.Snapshot.same_inventory
#print axioms HKLaw.RoleScan.Snapshot.combined_counts
#print axioms HKLaw.Provisions.holds_iff
#print axioms HKLaw.Provisions.ordinary_path_iff
#print axioms HKLaw.Provisions.review_persists
#print axioms HKLaw.Fines.Snapshot.total
#print axioms HKLaw.Fines.separateScales
#print axioms HKLaw.Links.only_destination
#print axioms HKLaw.Links.no_repeat
#print axioms HKLaw.Charter.basicLaw_ids
#print axioms HKLaw.Charter.represented_iff
#print axioms HKLaw.Charter.Rule.stable
#print axioms HKLaw.Charter.engaged_iff
#print axioms HKLaw.Charter.article24_union_without_residual_finding
#print axioms HKLaw.Charter.EconomyExamples.earlier_reasoning_is_not_the_order
#print axioms HKLaw.Charter.EconomyExamples.earlier_order_scope
#print axioms HKLaw.Charter.EconomyExamples.holding_and_assessment
#print axioms HKLaw.Charter.InterpretationExamples.restoration_overrides_default
#print axioms HKLaw.Charter.InterpretationExamples.scrutiny_period
#print axioms HKLaw.Charter.direct_requires_public_respondent
#print axioms HKLaw.Days.deadlineEndsClear
#print axioms HKLaw.Days.deadlineBounds
#print axioms HKLaw.Norms.cannot_treat_power_as_duty
#print axioms HKLaw.Norms.duty_requires_both_texts
#print axioms HKLaw.Norms.no_date_on_disagreement
#print axioms HKLaw.Norms.Group.both_periods
#print axioms HKLaw.Norms.Snapshot.total
#print axioms HKLaw.Norms.Snapshot.changeNotice_location
#print axioms HKLaw.Norms.Snapshot.appealNotice_location
#print axioms HKLaw.CompanyName.two_day_roll
#print axioms HKLaw.CompanyName.adult_and_minor
#print axioms HKLaw.Exchange.Snapshot.totals
#print axioms HKLaw.Exchange.Snapshot.cap290_s28_1_b
#print axioms HKLaw.Charter.AnnexChecks.paragraphNumbers
#print axioms HKLaw.Charter.AnnexChecks.allSubsectorRows
#print axioms HKLaw.Charter.AnnexChecks.splitAgreement
#print axioms HKLaw.Charter.AnnexChecks.ceNumericalAgreement
#print axioms HKLaw.Charter.dateChecks
#print axioms HKLaw.CorporateBreach.allChecked
#print axioms HKLaw.CorporateBreach.dailyRequiresContinuance
#print axioms HKLaw.CompanyName.companyTrigger
#print axioms HKLaw.CompanyName.routedLate
#print axioms HKLaw.CompanyName.separateEvidence
#print axioms HKLaw.Charter.AnnexThree.transcription
#print axioms HKLaw.Charter.AnnexThree.membershipAlone
#print axioms HKLaw.Charter.AnnexThree.clockBoundary
#print axioms HKLaw.Charter.AnnexThree.centralBankOpen
#print axioms HKLaw.Charter.AnnexThree.listedDuty
#print axioms HKLaw.Appointments.every_condition_met
#print axioms HKLaw.Appointments.power_requires_review
#print axioms HKLaw.Appointments.other_proposal_not_carried
#print axioms HKLaw.CorporateBreach.personTrigger
#print axioms HKLaw.Societies.powerToSuspendAB
#print axioms HKLaw.Societies.revivalRestoresAll
#print axioms HKLaw.Societies.missingHistory
#print axioms HKLaw.Renumbering.no_context_free_resolution
#print axioms HKLaw.Renumbering.consult_iff
#print axioms HKLaw.Renumbering.paired_addresses
#print axioms HKLaw.Appeal.Examples.fourteenthAndLater
#print axioms HKLaw.Appeal.allowanceIff
#print axioms HKLaw.Authority.Snapshot.totals
#print axioms HKLaw.Authority.resolves_iff
#print axioms HKLaw.Authority.section_alone
#print axioms HKLaw.Authority.key_review
#print axioms HKLaw.Authority.Examples.two_matching_links
#print axioms HKLaw.Authority.Examples.change_links_only
#print axioms HKLaw.Authority.Examples.chater
#print axioms HKLaw.Authority.Examples.reusedKey
#print axioms HKLaw.ClauseLists.Snapshot.totals
#print axioms HKLaw.ClauseLists.Snapshot.affidavit_contents
#print axioms HKLaw.ClauseLists.Snapshot.refusal_is_conditional
#print axioms HKLaw.ClauseLists.Snapshot.spectrum_boundaries
#print axioms HKLaw.CitationScope.Snapshot.every_group
#print axioms HKLaw.CitationScope.Snapshot.scenario_counts
#print axioms HKLaw.CitationScope.candidate_requires_checks
#print axioms HKLaw.Qualifications.reviewed
#print axioms HKLaw.Qualifications.Saving.dateCandidatesDiffer
#print axioms HKLaw.Qualifications.Transfer.noNewRight
#print axioms HKLaw.Qualifications.Estate.differentReadings
#print axioms HKLaw.LocalScope.Snapshot.totals
#print axioms HKLaw.LocalScope.Snapshot.every_queued_group
#print axioms HKLaw.LocalScope.section_limit
#print axioms HKLaw.LocalScope.reconciliation
#print axioms HKLaw.LocalScope.Examples.crossing_divisions
#print axioms HKLaw.LocalScope.Examples.no_enclosing_schedule
#print axioms HKLaw.LocalScope.Examples.Designs.another_charge
#print axioms HKLaw.LocalScope.Examples.estate_agreements
#print axioms HKLaw.AppointedDays.Snapshot.headers_valid
#print axioms HKLaw.AppointedDays.Snapshot.rules_valid
#print axioms HKLaw.AppointedDays.Snapshot.noticeAndTarget
#print axioms HKLaw.DatePairs.Snapshot.totals
#print axioms HKLaw.DefinitionScope.Snapshot.totals
#print axioms HKLaw.DefinitionScope.Snapshot.five_holds
#print axioms HKLaw.DefinitionScope.Snapshot.eleven_exclusions

#print axioms HKLaw.TemporalPeriods.Snapshot.checked
#print axioms HKLaw.TemporalPeriods.calendarEndValid
#print axioms HKLaw.TemporalPeriods.countedBounds
#print axioms HKLaw.TemporalPeriods.withheld

section
open TemporalPeriods TemporalPeriods.Snapshot

-- Artificial facts for one provision, never a record about a person.
private def periodFacts (r : Row) : Review :=
  { chapter := r.chapter, version := r.version, provision := r.printed,
    applicableAndCommenced := some true, eventAndConditions := some true,
    exceptionsAndExtensions := some true, noDisplacingRule := some true,
    eventDayExcluded := some true, venue := some .ordinary, actOrProceeding := some true,
    correspondingDate := some true, localDefinitionControls := some true,
    postalCalendarOffset := some true }

private def weekend : List Observation :=
  [⟨20261212, some { saturday := true }⟩, ⟨20261213, some { holiday := true }⟩,
   ⟨20261214, some {}⟩]

example : cap652_s30_2.actLimit (periodFacts cap652_s30_2) 20261211 weekend = some 20261214 ∧
    cap652_s30_2.actLimit (periodFacts cap652_s59_5_e) 20261211 weekend = none ∧
    cap652_s30_2.actLimit (periodFacts cap652_s30_2) 20261211 weekend.tail = none ∧
    workingOffset cap652_s59_5_e.profile 1 (consecutive 20261212 weekend) = some 1 ∧
    consecutive 20261212 [⟨20261212, some {}⟩] = [] := by decide +kernel

example : cap159M_s8A_6.postingDate (periodFacts cap159M_s8A_6) 20240228 = some 20240301 ∧
    cap159M_s8A_6.actLimit (periodFacts cap159M_s8A_6) 20240228 weekend = none ∧
    cap20_s8.expiryDate (periodFacts cap20_s8) 20261205 weekend = none ∧
    cap622_s107_2.actLimit (periodFacts cap622_s107_2) 20261127 weekend = some 20261212 ∧
    cap59_s6BA_5_b_i.expiryDate (periodFacts cap59_s6BA_5_b_i) 20010501
      [⟨20010601, some {}⟩] = some 20010601 := by decide +kernel
end
