import HKLaw

/-! Boundary checks and axiom verification for `HKLaw.ConstitutionalFoundations`. -/
open HKLaw
open HKLaw.ConstitutionalFoundations

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

private def samplePre1997 : ConstitutionalReview.Pre1997LawFacts :=
  ⟨.ordinance, true, false, false, false, false⟩

private def sampleEnacted : ConstitutionalReview.EnactedLaw17 :=
  ⟨true, some 10, true, true, true, .returnWholeLaw, false⟩

private def fullSecurityCoverage : LocalSecurityCoverage :=
  ⟨true, true, true, true, true, true, true, true⟩

-- Citation anchors in HKLaw.Data
example : resolve (.annex 3) = .indexed ∧
    (Data.citations.find? fun c => c.source == 18 && c.target == .annex 3) =
      some ⟨18, .annex 3, 3, 4, .mixed⟩ := by decide
example : resolve (.article 18) = .indexed ∧
    (Data.citations.find? fun c => c.source == 84 && c.target == .article 18) =
      some ⟨84, .article 18, 1, 1, .scope⟩ := by decide

-- Articles 1, 2, 12, 13 and 14: autonomy, authority separation, garrison, and assistance
example : constitutionalStatusValid ⟨true, true, true, true⟩ = true := by decide
example : constitutionalStatusValid ⟨false, true, true, true⟩ = false := by decide
example : constitutionalStatusValid ⟨true, true, false, true⟩ = false := by decide
example : responsibleAuthority .foreignAffairs = .cpg ∧
    responsibleAuthority .defence = .cpg ∧
    responsibleAuthority .publicOrder = .hksarGovernment ∧
    responsibleAuthority .externalAffairsAuthorized = .hksarAuthorizedByCPG := by decide
example : garrisonComplies14 ⟨false, true, true, true⟩ = true := by decide
example : garrisonComplies14 ⟨true, true, true, true⟩ = false := by decide
example : garrisonComplies14 ⟨false, true, false, true⟩ = false := by decide
example : garrisonComplies14 ⟨false, true, true, false⟩ = false := by decide
-- Article 14(3): eligibility to request (`mayRequestGarrisonAssistance14`) vs request made (`garrisonAssistanceRequested14`)
example : mayRequestGarrisonAssistance14 true true false = true := by decide
example : mayRequestGarrisonAssistance14 true false true = true := by decide
example : mayRequestGarrisonAssistance14 false true true = false := by decide
example : mayRequestGarrisonAssistance14 true false false = false := by decide
example : garrisonAssistanceRequested14 true true true false = true := by decide
example : garrisonAssistanceRequested14 true true false true = true := by decide
example : garrisonAssistanceRequested14 false true true false = false := by decide
example : garrisonAssistanceRequested14 true false true true = false := by decide
example : garrisonAssistanceRequested14 true true false false = false := by decide

-- Article 18(1): Basic Law, Art. 8/160 pre-1997 laws, and Art. 17(2)-(3) local enactments
example : lawInForce18 .basicLaw = true := by decide
example : lawInForce18 (.previouslyInForceArt8 samplePre1997) = true := by decide
example : lawInForce18 (.previouslyInForceArt8
    { samplePre1997 with declaredContraveningAt1997 := true }) = false := by decide
example : lawInForce18 (.previouslyInForceArt8
    { samplePre1997 with laterDiscoveredContravening := true }) = false := by decide
example : lawInForce18 (.previouslyInForceArt8
    { samplePre1997 with amendedOrRepealedByLegCo := true }) = false := by decide
example : lawInForce18 (.enactedByLegislature sampleEnacted 9 20 false) = false := by decide
example : lawInForce18 (.enactedByLegislature sampleEnacted 15 20 false) = true := by decide
example : lawInForce18 (.enactedByLegislature sampleEnacted 20 20 false) = false := by decide
example : lawInForce18 (.enactedByLegislature
    { sampleEnacted with reportedForRecord := false } 15 20 false) = true := by decide
example : lawInForce18 (.enactedByLegislature
    { sampleEnacted with hkLawMakesInvalidationRetroactive := true } 15 20 false) = true := by decide
example : lawInForce18 (.enactedByLegislature
    { sampleEnacted with hkLawMakesInvalidationRetroactive := true } 15 20 true) = false := by decide

-- Article 18(2)-(4): Annex III, local implementation effectiveness, emergency order & coverage
example : lawInForce18 (.nationalLaw
    ⟨true, .defence, some ⟨.promulgation, true⟩, .none, false, false⟩) = true := by decide
example : lawInForce18 (.nationalLaw
    ⟨true, .foreignAffairs, some ⟨.legislation, false⟩, .none, false, false⟩) = false := by decide
example : lawInForce18 (.nationalLaw
    ⟨true, .withinAutonomyLimits, some ⟨.legislation, true⟩, .none, false, false⟩) = false := by decide
example : lawInForce18 (.nationalLaw
    ⟨true, .foreignAffairs, none, .none, false, false⟩) = false := by decide
example : lawInForce18 (.nationalLaw
    ⟨false, .withinAutonomyLimits, none,
      .turmoilEmergencyDeclaredByNPCSC true true true, true, true⟩) = true := by decide
example : lawInForce18 (.nationalLaw
    ⟨false, .withinAutonomyLimits, none,
      .turmoilEmergencyDeclaredByNPCSC false true true, true, true⟩) = false := by decide
example : lawInForce18 (.nationalLaw
    ⟨false, .withinAutonomyLimits, none,
      .turmoilEmergencyDeclaredByNPCSC true false true, true, true⟩) = false := by decide
example : lawInForce18 (.nationalLaw
    ⟨false, .withinAutonomyLimits, none,
      .turmoilEmergencyDeclaredByNPCSC true true false, true, true⟩) = false := by decide
example : lawInForce18 (.nationalLaw
    ⟨false, .withinAutonomyLimits, none, .stateOfWarDeclaredByNPCSC, false, true⟩) = false := by decide
example : lawInForce18 (.nationalLaw
    ⟨false, .withinAutonomyLimits, none, .stateOfWarDeclaredByNPCSC, true, false⟩) = false := by decide
example : annexIIIAdditionValid18 ⟨.withinAutonomyLimits, true, true⟩ = false := by decide
example : annexIIIAdditionValid18 ⟨.outsideAutonomyLimits, true, false⟩ = false := by decide
example : annexIIIDeletionValid18 true true = true := by decide
example : annexIIIDeletionValid18 true false = false := by decide

-- Article 19(2)-(3): jurisdiction and all five certificate states
example : courtJurisdiction19 .ordinaryCase = .exercisesJurisdiction := by decide
example : courtJurisdiction19 .priorRestrictionBarred = .barredByPriorRestriction := by decide
example : courtJurisdiction19 .actOfStateDefence = .noJurisdictionActOfState := by decide
example : courtJurisdiction19 .actOfStateForeignAffairs = .noJurisdictionActOfState := by decide
example : courtJurisdiction19 .actOfStateOther = .noJurisdictionActOfState := by decide
example : actOfStateCertificateStatus19 ⟨false, true, true, true⟩ = .notTriggered := by decide
example : actOfStateCertificateStatus19 ⟨true, false, true, true⟩ = .notTriggered := by decide
example : actOfStateCertificateStatus19 ⟨true, true, false, false⟩ = .awaitingCPGCertifyingDocument := by decide
example : actOfStateCertificateStatus19 ⟨true, true, false, true⟩ = .issuedWithoutCPGCertifyingDocument := by decide
example : actOfStateCertificateStatus19 ⟨true, true, false, true⟩ ≠ .bindingOnCourts := by decide
example : actOfStateCertificateStatus19 ⟨true, true, true, false⟩ = .awaitingCECertificate := by decide
example : actOfStateCertificateStatus19 ⟨true, true, true, true⟩ = .bindingOnCourts := by decide

-- Article 23: complete local coverage passes; non-local or any missing category fails
example : satisfiesArticle23 fullSecurityCoverage = true := by decide
example : satisfiesArticle23 { fullSecurityCoverage with enactedByHKSAROnItsOwn := false } = false := by decide
example : satisfiesArticle23 { fullSecurityCoverage with prohibitsTreason := false } = false := by decide
example : satisfiesArticle23 { fullSecurityCoverage with prohibitsSecession := false } = false := by decide
example : satisfiesArticle23 { fullSecurityCoverage with prohibitsSedition := false } = false := by decide
example : satisfiesArticle23 { fullSecurityCoverage with prohibitsSubversionAgainstCPG := false } = false := by decide
example : satisfiesArticle23 { fullSecurityCoverage with prohibitsTheftOfStateSecrets := false } = false := by decide
example : satisfiesArticle23 { fullSecurityCoverage with prohibitsForeignPoliticalActivities := false } = false := by decide
example : satisfiesArticle23 { fullSecurityCoverage with prohibitsTiesWithForeignPoliticalOrgs := false } = false := by decide

#print axioms HKLaw.ConstitutionalFoundations.citation_18_annex3_recorded_as_mixed
#print axioms HKLaw.ConstitutionalFoundations.citation_84_18_recorded_as_scope
#print axioms HKLaw.ConstitutionalFoundations.citation_18_8_consistent_with_review
#print axioms HKLaw.ConstitutionalFoundations.authority_body_cpg_iff
#print axioms HKLaw.ConstitutionalFoundations.authority_body_hksar_separation
#print axioms HKLaw.ConstitutionalFoundations.constitutional_status_valid_iff
#print axioms HKLaw.ConstitutionalFoundations.garrison_compliance_requires_all_four
#print axioms HKLaw.ConstitutionalFoundations.garrison_assistance_eligible_iff14
#print axioms HKLaw.ConstitutionalFoundations.garrison_assistance_eligible_before_request14
#print axioms HKLaw.ConstitutionalFoundations.garrison_assistance_requires_request_necessity_and_purpose
#print axioms HKLaw.ConstitutionalFoundations.garrison_assistance_blocked_if_unrequested_or_unnecessary_or_other_purpose
#print axioms HKLaw.ConstitutionalFoundations.pre1997_declared_contravening_not_in_force18
#print axioms HKLaw.ConstitutionalFoundations.pre1997_discovered_conflict_not_in_force18
#print axioms HKLaw.ConstitutionalFoundations.enacted_reporting_does_not_change_in_force18
#print axioms HKLaw.ConstitutionalFoundations.enacted_returned_not_in_force_from_return18
#print axioms HKLaw.ConstitutionalFoundations.national_law_listing_alone_insufficient18
#print axioms HKLaw.ConstitutionalFoundations.national_law_ineffective_local_impl_insufficient18
#print axioms HKLaw.ConstitutionalFoundations.turmoil_emergency_requires_all_three_conditions18
#print axioms HKLaw.ConstitutionalFoundations.emergency_requires_cpg_order_and_coverage18
#print axioms HKLaw.ConstitutionalFoundations.emergency_order_bypasses_annexIII_subject_limit18
#print axioms HKLaw.ConstitutionalFoundations.annexIII_addition_vs_deletion_asymmetry18
#print axioms HKLaw.ConstitutionalFoundations.national_law_applies_outside_emergency_requires_annexIII18
#print axioms HKLaw.ConstitutionalFoundations.court_jurisdiction_act_of_state_barred19
#print axioms HKLaw.ConstitutionalFoundations.certificate_not_triggered_without_both19
#print axioms HKLaw.ConstitutionalFoundations.certificate_without_cpg_document_never_binds19
#print axioms HKLaw.ConstitutionalFoundations.premature_ce_certificate_distinct_from_binding19
#print axioms HKLaw.ConstitutionalFoundations.act_of_state_certificate_binding_iff19
#print axioms HKLaw.ConstitutionalFoundations.article23_categories_nodup_and_length
#print axioms HKLaw.ConstitutionalFoundations.article23_requires_local_enactment
#print axioms HKLaw.ConstitutionalFoundations.article23_missing_category_defeats_compliance
#print axioms HKLaw.ConstitutionalFoundations.article23_complete_iff
