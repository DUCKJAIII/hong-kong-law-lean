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
example : ConstitutionalReview.operativeForEvent17 ⟨true, some 5, false, true, true, .returnWholeLaw, false⟩ 10 20 = true := by decide
example : ConstitutionalReview.operativeForEvent17 ⟨true, some 5, false, true, true, .returnWholeLaw, true⟩ 10 20 = false := by decide
example : ConstitutionalReview.operativeForEvent17 ⟨true, some 15, false, true, true, .returnWholeLaw, false⟩ 10 20 = false := by decide
example : ConstitutionalReview.mustSeekInterpretation158_3 ⟨false, .centralRegionRelationship, .finalUnappealable, true, true⟩ = false := by decide
example : ConstitutionalReview.mustSeekInterpretation158_3 ⟨true, .centralRegionRelationship, .finalUnappealable, true, true⟩ = true := by decide
example : ConstitutionalReview.governingRuleForCase158_3 ⟨true, true, true, false, false⟩ true = .standingCommitteeReading := by decide
example : ConstitutionalReview.governingRuleForCase158_3 ⟨true, true, true, false, true⟩ true = .courtPriorOrderProtected := by decide
example : Timeline.listingCount 20171104 = some 13 := by decide +kernel
example : Timeline.anthemOrdinanceStarted 20171104 = some false := by decide
example : Companies.labels 766 = some [.s291, .s291A] := by decide +kernel
example : Continuity.notice114 (some 20140302) none none none = .preserveOld := by decide
example : Continuity.notice114 none (some true) (some true) (some true) = .needsReview := by decide
example : Incorporation.amount8A1 .consequence ⟨false, false, true⟩ 0 = some 0 := by decide
example : Employment.firstFourPass 960 1020 1020 1080 = false := by decide
example : Wages.topUpCents 0 1 71 = 1 := by decide
example : Annex.memberPass ⟨40, 50, 20, 50⟩ = false := by decide
example : Annex.governmentPass ⟨40, 50, 20, 50⟩ = true := by decide

#print axioms HKLaw.Reading.differ_iff
#print axioms HKLaw.Annex.seventy_one_guarantees_split
#print axioms HKLaw.Constitution.condition_import_blocks_every_vacancy
#print axioms HKLaw.Continuity.corresponding_only_with_evidence
#print axioms HKLaw.Definitions.grounded_unique
#print axioms HKLaw.Employment.firstFourPass_iff
#print axioms HKLaw.Wages.topUpCents_iff
#print axioms HKLaw.Catalogue.headings_complete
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
#print axioms HKLaw.ConstitutionalReview.declaration1997_blocks_adoption_and_maintenance
#print axioms HKLaw.ConstitutionalReview.discovered_conflict_triggers_160_and_bars_maintenance8
#print axioms HKLaw.ConstitutionalReview.return17_3_requires_local_enactment
#print axioms HKLaw.ConstitutionalReview.standing_committee_cannot_amend17_3
#print axioms HKLaw.ConstitutionalReview.return17_3_immediate_and_non_retroactive_by_default
#print axioms HKLaw.ConstitutionalReview.statutory_prescription_alone_insufficient39_2
#print axioms HKLaw.ConstitutionalReview.autonomy_topic_never_requires_referral158_2
#print axioms HKLaw.ConstitutionalReview.non_adjudication_appealable_or_non_determinative_needs_no_referral158_3
#print axioms HKLaw.ConstitutionalReview.ng_siu_tung_order_and_party_boundaries
#print axioms HKLaw.Addresses.Snapshot.address_totals
#print axioms HKLaw.Addresses.Snapshot.count_noExactKey
#print axioms HKLaw.Current.Snapshot.totals
#print axioms HKLaw.DefinitionChecks.cap1005_s2_group1_checked
#print axioms HKLaw.DefinitionChecks.cap57_s2_1_group3_checked
#print axioms HKLaw.Paired.no_existence_only_selector
#print axioms HKLaw.Records.unresolved_citation
#print axioms HKLaw.Stale.captured
#print axioms HKLaw.Stale.same_words_different_edition
#print axioms HKLaw.RoleScan.Snapshot.same_inventory
#print axioms HKLaw.RoleScan.Snapshot.combined_counts
#print axioms HKLaw.Provisions.holds_iff
#print axioms HKLaw.Provisions.ordinary_path_iff
#print axioms HKLaw.Provisions.review_persists
#print axioms HKLaw.Fines.Snapshot.total
#print axioms HKLaw.Fines.separateScales
#print axioms HKLaw.Links.only_destination
#print axioms HKLaw.Links.no_repeat
