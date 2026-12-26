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

-- [alignment-review]
section
example : AlignmentReview.auditSalaryScreen ⟨true, some true, true⟩ = .rejectCurrentSubstitution := by decide
example : AlignmentReview.auditSalaryScreen ⟨true, none, false⟩ = .needsPriorText := by decide

#print axioms HKLaw.AlignmentReview.alignment_partition
#print axioms HKLaw.AlignmentReview.review_covers_snapshot
#print axioms HKLaw.AlignmentReview.route_totals
#print axioms HKLaw.AlignmentReview.lookup_states_cannot_route
#print axioms HKLaw.AlignmentReview.cap122_current_substitution_rejected
end

-- [paired-review]
section
example : PairedReview.reviewed.length = 10 := by decide
example : PairedReview.cap7HistoricalScreen ⟨true, none, some true⟩ = .unresolved := by decide

#print axioms HKLaw.PairedReview.reviewed_totals
#print axioms HKLaw.PairedReview.glyph_direction_not_uniform
#print axioms HKLaw.PairedReview.cap7_missing_1985_text_stays_unresolved
end

-- [fine-anomalies]
section
example : FineAnomalies.withheldBothNonempty.length = 15 := by decide
example : FineAnomalies.verifiedSpellingAmount ⟨"602", "s42_5", "leve1 4", 4⟩ none = none := by decide

#print axioms HKLaw.FineAnomalies.withheld_totals
#print axioms HKLaw.FineAnomalies.every_withheld_pair_is_same_numeral_repetition
#print axioms HKLaw.FineAnomalies.cap155_double_cap221_1_to_6
#print axioms HKLaw.FineAnomalies.cap155_tiers_7_to_9_outside_cap221
#print axioms HKLaw.FineAnomalies.spelling_controls_totals
#print axioms HKLaw.FineAnomalies.unverified_spelling_withheld
end

-- [basic-law-batch5-external]
section
example : ExternalAffairs.passportEligible154 ⟨true, true, true, false⟩ = false := by decide
example : ExternalAffairs.orgParticipation152 ⟨.stateOnly, true, false, false⟩ = .outsideRoute := by decide

#print axioms HKLaw.ExternalAffairs.org152_state_only_requires_cpg_delegation
#print axioms HKLaw.ExternalAffairs.agreement153_views_required_for_extension
#print axioms HKLaw.ExternalAffairs.passport154_requires_all_three
#print axioms HKLaw.ExternalAffairs.consular157_distinguishes_diplomatic_ties
end

-- [basic-law-batch5-judicial]
section
example : JudicialGates.mayRemoveJudge89 ⟨.chiefJustice, .misbehaviour, 3, true, true⟩ = false := by decide
example : JudicialGates.mayRemoveJudge89 ⟨.chiefJustice, .misbehaviour, 5, true, true⟩ = true := by decide

#print axioms HKLaw.JudicialGates.criminal87_presumption_until_convicted
#print axioms HKLaw.JudicialGates.removal89_tribunal_size_distinction
#print axioms HKLaw.JudicialGates.appointment90_requires_endorsement_and_report
#print axioms HKLaw.JudicialGates.judicial_gates_non_collapsible
end

-- [basic-law-batch5-rights]
section
example : FundamentalRightsGates.restrictionPermitted39 ⟨true, false, true, true⟩ = false := by decide
example : FundamentalRightsGates.mayVoteAndStand26 ⟨false, true⟩ = false := by decide

#print axioms HKLaw.FundamentalRightsGates.vote26_requires_permanent_resident
#print axioms HKLaw.FundamentalRightsGates.art35_access_and_counsel_conjunction
#print axioms HKLaw.FundamentalRightsGates.restriction39_requires_law_and_covenants
#print axioms HKLaw.FundamentalRightsGates.art39_law_alone_insufficient
end

-- [cap57-employment-termination]
section
example : EmploymentTermination.lawfulTermination57 ⟨true, false, 12, none, none⟩ .cap59Subsection5bAlone = false := by decide
example : EmploymentTermination.statutoryPayment ⟨60, true, true, true⟩ = .none := by decide

#print axioms HKLaw.EmploymentTermination.cap59_6ba19_requires_cap57_route
#print axioms HKLaw.EmploymentTermination.probation_and_continuous_boundaries
#print axioms HKLaw.EmploymentTermination.no_double_recovery_and_s9_bar
#print axioms HKLaw.EmploymentTermination.severance_lsp_thresholds
end

-- [cap59-safety-training]
section
example : Cap59SafetyTraining.resolveExpiry6BA6 true none = .unknownUnchecked := by decide
example : Cap59SafetyTraining.mayEmploy6BA5 ⟨20010501, .newHireOnOrAfterAppointedDay, false, true⟩ = false := by decide

#print axioms HKLaw.Cap59SafetyTraining.unchecked_expiry_not_defaulted
#print axioms HKLaw.Cap59SafetyTraining.appointed_day_and_grace_boundaries
#print axioms HKLaw.Cap59SafetyTraining.replacement_preserves_original_expiry
#print axioms HKLaw.Cap59SafetyTraining.termination19_guards_cap57_employees
end

-- [cap1-subleg-vetting]
section
example : Cap1SublegVetting.amendableUnder34 ⟨true, 49, true, 0⟩ = true := by decide
example : Cap1SublegVetting.delegableUnder43 ⟨.hearAppeal, false⟩ = false := by decide

#print axioms HKLaw.Cap1SublegVetting.vetting34_extension_window
#print axioms HKLaw.Cap1SublegVetting.positive35_blocks_without_approval
#print axioms HKLaw.Cap1SublegVetting.repeal23_preserves_accrued_rights
#print axioms HKLaw.Cap1SublegVetting.delegation43_excludes_subleg_and_appeals
end

-- [renumbering-controls]
section
example : RenumberingControls.controlsOutsideMoves.length = 5 := by decide
example : (RenumberingControls.hostNotesByChapter.map Prod.snd).sum = 34 := by decide

#print axioms HKLaw.RenumberingControls.controls_outside_moves
#print axioms HKLaw.RenumberingControls.host_notes_match_move_pairs
#print axioms HKLaw.RenumberingControls.reused_additions_match_operational_former
#print axioms HKLaw.RenumberingControls.amendment_counts_match_moves
end

-- [local-scope-queue]
section
example : LocalScopeQueue.queued.length = 41 := by decide
example : (LocalScopeQueue.queued.filter (·.caution)).length = 2 := by decide

#print axioms HKLaw.LocalScopeQueue.queue_totals
#print axioms HKLaw.LocalScopeQueue.queue_by_type_and_route
#print axioms HKLaw.LocalScopeQueue.all_queued_routes_are_queueable
#print axioms HKLaw.LocalScopeQueue.surface_scope_words_cannot_decide_meaning
end

-- [wave2-edition-metadata]
section
#print axioms HKLaw.EditionMetadataAnomalies.metadata_totals
#print axioms HKLaw.EditionMetadataAnomalies.cap61I_carries_61H_internally
#print axioms HKLaw.EditionMetadataAnomalies.cap112CX_carries_112DA
#print axioms HKLaw.EditionMetadataAnomalies.cap372C_zh_dual_contrast
#print axioms HKLaw.EditionMetadataAnomalies.docNumber_observed_ne_comparison
#print axioms HKLaw.EditionMetadataAnomalies.embedded_doc_number_cannot_identify_chapter
#print axioms HKLaw.EditionMetadataAnomalies.editionJoinGate_unconfirmed
#print axioms HKLaw.EditionMetadataAnomalies.editionJoinGate_unreviewed_contrast
#print axioms HKLaw.EditionMetadataAnomalies.editionJoinGate_iff

section
open EditionMetadataAnomalies

example : editionJoinGate "61I" "en" false = none := by decide +kernel
example : editionJoinGate "61I" "en" true = none := by decide +kernel
example : editionJoinGate "61I" "en" true true = some "61I" := by decide +kernel
example : editionJoinGate "372C" "zh-Hant" true = none := by decide +kernel
example : editionJoinGate "1" "en" false = none := by decide +kernel
example : editionJoinGate "1" "en" true = some "1" := by decide +kernel
end
end

-- [wave2-date-pairs-unshared]
section
#print axioms HKLaw.DatePairsUnshared.date_comparison_totals
#print axioms HKLaw.DatePairsUnshared.contextual_review_totals
#print axioms HKLaw.DatePairsUnshared.unmatched_date_requires_verified_source
#print axioms HKLaw.DatePairsUnshared.verified_source_still_requires_side

section
open DatePairsUnshared

example : bodyCounts.total = 2310 ∧ noteCounts.total = 1154 ∧
    bodyCounts.total + noteCounts.total = 3464 := by decide

example : contextualReview.length = 7 ∧
    (contextualReview.filter (fun r => r.channel == .body)).length = 4 ∧
    (contextualReview.filter (fun r => r.channel == .note)).length = 3 := by decide

private def sampleUnshared : UnsharedCase :=
  { chapter := "50A", address := "s38_4", source := "s38_4", channel := .body,
    control := "readWith38_3", question := .body,
    enUnmatched := [20020101], tcUnmatched := [20010101] }

example : selectEnactedDate sampleUnshared none (some .en) = .withheldUnverifiedSource ∧
    selectEnactedDate sampleUnshared (some false) (some .tc) = .withheldUnverifiedSource ∧
    selectEnactedDate sampleUnshared (some true) none = .withheldNoVerifiedSide ∧
    selectEnactedDate sampleUnshared (some true) (some .en) = .selectedEn 20020101 ∧
    selectEnactedDate sampleUnshared (some true) (some .tc) = .selectedTc 20010101 := by decide
end
end

-- [wave2-temporal-gaps]
section
#print axioms HKLaw.TemporalPeriodGaps.temporal_partition_totals
#print axioms HKLaw.TemporalPeriodGaps.unresolved_day_profile_blocks_deadline
#print axioms HKLaw.TemporalPeriodGaps.held_route_blocks_limits
#print axioms HKLaw.TemporalPeriodGaps.cap20_s8_is_held

section
open TemporalPeriodGaps

example : profileCounts.total = 2785 ∧ routeCounts.total = 2785 ∧
    englishUnitCounts.total = 2785 := by decide

example : heldLocations.length = 13 ∧ profileCounts.unresolved = 75 ∧
    unconditionalDeadlines = 0 := by decide

example : evaluateDayPeriodDeadline .business none = .withheldNoDayDefinition ∧
    evaluateDayPeriodDeadline .working none = .withheldNoDayDefinition ∧
    evaluateDayPeriodDeadline .business (some .unresolved) = .withheldNoDayDefinition ∧
    evaluateDayPeriodDeadline .working (some .weather) = .eligible .weather ∧
    evaluateDayPeriodDeadline .day none = .notBusinessOrWorkingDay := by decide
end
end

-- [wave2-corporate-withheld]
section
example : CorporateWithheld.matchedCount = 52 := by decide +kernel
example : CorporateWithheld.withheldCount = 148 := by decide +kernel
example : CorporateWithheld.classifyPair .match .match = .paired := by decide
example : CorporateWithheld.classifyPair .qualification .absent = .requiresManualReading := by decide
example : CorporateWithheld.classifyPair .wording .wording = .requiresManualReading := by decide
#print axioms HKLaw.CorporateWithheld.corporate_screen_partition
#print axioms HKLaw.CorporateWithheld.rules_match_summary
#print axioms HKLaw.CorporateWithheld.withheld_key_is_not_acquittal
#print axioms HKLaw.CorporateWithheld.no_bucket_is_acquittal
#print axioms HKLaw.CorporateWithheld.all_withheld_buckets_manual
#print axioms HKLaw.CorporateWithheld.rare_witnesses_manual
end

-- [wave2-release-triage]
section
example : ReleaseReviewTriage.totalRows = 719 := by decide
example : ReleaseReviewTriage.cap594BUnlisted.chapter = "594B" := by decide
example : ReleaseReviewTriage.cap594BUnlisted.target = "594D" := by decide
example : ReleaseReviewTriage.routeForRedirect "594B" "594D" .chapterUnlisted =
    .manualHistoricCheck "594B" "594D" := by decide
#print axioms HKLaw.ReleaseReviewTriage.release_review_totals
#print axioms HKLaw.ReleaseReviewTriage.unlisted_chapter_not_auto_redirected
#print axioms HKLaw.ReleaseReviewTriage.cap594B_not_auto_redirected
#print axioms HKLaw.ReleaseReviewTriage.suspended_distinct_from_repeal
#print axioms HKLaw.ReleaseReviewTriage.suspended_pairs_checked
end

-- [wave3-bl-foundations]
section
example : HKLaw.ConstitutionalFoundations.responsibleAuthority .foreignAffairs = .cpg ∧
    HKLaw.ConstitutionalFoundations.responsibleAuthority .publicOrder = .hksar := by decide
example : HKLaw.ConstitutionalFoundations.lawInForce18 .nationalLaw
    (some ⟨true, .withinAutonomyLimits, some .legislation, .none, false⟩) = false := by decide
example : HKLaw.ConstitutionalFoundations.actOfStateCertificateStatus19
    ⟨true, false, true⟩ = .missingCPGCertifyingDocument := by decide
example : HKLaw.ConstitutionalFoundations.satisfiesArticle23
    ⟨true, true, true, true, true, true, true, true⟩ = true ∧
    HKLaw.ConstitutionalFoundations.satisfiesArticle23
    ⟨false, true, true, true, true, true, true, true⟩ = false := by decide

#print axioms HKLaw.ConstitutionalFoundations.autonomy_and_cpg_boundary
#print axioms HKLaw.ConstitutionalFoundations.annexIII_and_emergency18
#print axioms HKLaw.ConstitutionalFoundations.act_of_state_certificate19
#print axioms HKLaw.ConstitutionalFoundations.local_security_legislation23
end

-- [wave3-bl-social]
section
example :
    HKLaw.EducationCultureSocial.educationAutonomyComplies136_137
      ⟨.languageOfInstruction, true, true, true, true, true, true, false, true, true, true⟩ = true ∧
    HKLaw.EducationCultureSocial.religiousSchoolProtected137
      ⟨.systemAndAdministration, true, true, true, true, true, true, true, false, true, true⟩ = false := by
  decide

example :
    HKLaw.EducationCultureSocial.religiousNonSubordinationComplies141_148
      ⟨true, true, false, true, true, true, true, true⟩
      ⟨.religiousOrganization, true, true, true⟩ = true ∧
    HKLaw.EducationCultureSocial.religiousNonSubordinationComplies141_148
      ⟨true, true, false, true, true, true, true, true⟩
      ⟨.religiousOrganization, false, true, true⟩ = false := by
  decide

example :
    HKLaw.EducationCultureSocial.socialWelfarePolicyComplies145 ⟨true, true, true, true⟩ = true ∧
    HKLaw.EducationCultureSocial.socialWelfarePolicyComplies145 ⟨true, true, false, true⟩ = false := by
  decide

example :
    HKLaw.EducationCultureSocial.ngoOverseasTie149
      ⟨.sports, true, .internationalOrganization, true, true⟩ = .mayMaintainAndDevelopAsHKChina ∧
    HKLaw.EducationCultureSocial.ngoOverseasTie149
      ⟨.science, false, .foreignRegion, true, true⟩ = .outsideNgoScope := by
  decide

#print axioms HKLaw.EducationCultureSocial.education_autonomy136_137
#print axioms HKLaw.EducationCultureSocial.religious_non_subordination141_148
#print axioms HKLaw.EducationCultureSocial.social_welfare145
#print axioms HKLaw.EducationCultureSocial.ngo_overseas_ties149
end

-- [wave3-bl-amendment]
section
#print axioms HKLaw.AmendmentAndAnnexes.amendment_power_and_initiative159
#print axioms HKLaw.AmendmentAndAnnexes.amendment_basic_policies_floor159_4
#print axioms HKLaw.AmendmentAndAnnexes.annexIII_scope_and_consultation18_3
#print axioms HKLaw.AmendmentAndAnnexes.npc_vs_npcsc_competence_split

example :
    HKLaw.AmendmentAndAnnexes.hksarBillSubmissionMet159 ⟨36, 24, 90, 60, true, true⟩ = true ∧
    HKLaw.AmendmentAndAnnexes.hksarBillSubmissionMet159 ⟨36, 23, 90, 60, true, true⟩ = false ∧
    HKLaw.AmendmentAndAnnexes.amendmentPermissible159
      ⟨.npc, .stateCouncil, none, true, true⟩ = false ∧
    HKLaw.AmendmentAndAnnexes.annexIIIChangeValid18_3 ⟨.npcsc, .add, .defence, true, true⟩ = true ∧
    HKLaw.AmendmentAndAnnexes.annexIIIChangeValid18_3 ⟨.npcsc, .add, .withinAutonomy, true, true⟩ = false ∧
    HKLaw.AmendmentAndAnnexes.mustReferToNPCSC158_3 ⟨true, .cpgAffairs, true, true, false⟩ = true := by
  decide
end
