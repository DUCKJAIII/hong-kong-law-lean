import HKLaw

/-! Smoke checks and axiom verification for `HKLaw.Cap228CourtRecording`. -/
open HKLaw
open HKLaw.Cap228CourtRecording

-- Static Schedule [s. 7] premises: Part 1 whole buildings, Part 2 floor ranges, G/F, M1/F, M2/F.
example : isCourtPremises (.part1 1) = some true := by decide
example : isCourtPremises (.part1 11) = some true := by decide
example : isCourtPremises (.part1 12) = some false := by decide
example : isCourtPremises (.part2 12 (some (.floor 3))) = some true := by decide
example : isCourtPremises (.part2 12 (some (.floor 2))) = some false := by decide
example : isCourtPremises (.part2 13 (some (.floor 12))) = some true := by decide
example : isCourtPremises (.part2 14 (some .m1)) = some true := by decide
example : isCourtPremises (.part2 14 (some .m2)) = some true := by decide
example : isCourtPremises (.part2 14 (some .gf)) = some false := by decide
example : isCourtPremises (.part2 14 (some (.floor 13))) = some false := by decide
example : isCourtPremises (.part2 14 (some (.floor 14))) = some false := by decide
example : isCourtPremises (.part2 14 (some (.floor 15))) = some true := by decide
example : isCourtPremises (.part2 14 (some (.floor 26))) = some true := by decide
example : isCourtPremises (.part2 14 none) = none := by decide
example : isCourtPremises (.part2 99 none) = some false := by decide

-- Dynamic courtroom under s. 7(8)(b) and s. 7(9), including a room on an unlisted Part 2 floor.
example : isCourtPremises (.part2 12 (some (.floor 2)) ⟨some true, some false⟩) = some true := by decide
example : isCourtPremises (.part2 12 (some (.floor 2)) ⟨some false, some true⟩) = some true := by decide
example : isCourtPremises (.part2 14 (some (.floor 14)) ⟨some true, none⟩) = some true := by decide
example : isCourtPremises (.part2 14 (some (.floor 14)) ⟨none, some true⟩) = some true := by decide
example : isCourtPremises (.part2 14 (some (.floor 14)) ⟨none, some false⟩) = none := by decide
example : isCourtPremises (.otherPlace ⟨some true, none⟩) = some true := by decide
example : isCourtPremises (.otherPlace ⟨some false, none⟩) = none := by decide
example : isCourtPremises (.otherPlace ⟨some false, some false⟩) = some false := by decide

-- s. 7(1) recording: real-time transmission without storage qualifies; written text notes do not.
private def s7_1Trigger : S7_1Input :=
  ⟨.part1 2, some true, some true, some false, .realTimeAudioVisual, some false⟩

example : qualifiesAsRecord .writtenTextNotes (some true) = false := by decide
example : isCourtRecording (.part1 2) (some true) .realTimeAudioVisual (some false) = some true := by decide
example : isCourtRecording (.part1 2) (some true) .writtenTextNotes (some true) = some false := by decide
example : s7_1Elements s7_1Trigger = some true := by decide
example : s7_1Elements { s7_1Trigger with medium := .writtenTextNotes } = some false := by decide
example : s7_1Elements { s7_1Trigger with lawfulAuthority := some true } = some false := by decide
example : s7_1Elements { s7_1Trigger with premises := .part2 14 none } = none := by decide
example : s7_1Elements { s7_1Trigger with intentional := some false } = some false := by decide

-- s. 7(2) vs s. 7(3) mens rea separation, shared isCourtRecording gate, and published item scope.
private def pubUnauthorized : PublishInput :=
  ⟨.part1 1, some true, .image, some true, some false, .reproduction,
    some true, some false, some true, some false⟩

private def pubAuthorized : PublishInput :=
  ⟨.part1 1, some true, .audio, some true, some true, .originalRecording,
    some true, some false, some false, some true⟩

example : publishCoversItem .unrelatedTextSummary = false := by decide
example : s7_2Elements pubUnauthorized = some true := by decide
example : s7_2Elements { pubUnauthorized with recordingMedium := .writtenTextNotes } = some false := by decide
example : s7_2Elements { pubUnauthorized with item := .unrelatedTextSummary } = some false := by decide
example : s7_2Elements { pubUnauthorized with targetsPremisesOrPerson := none } = none := by decide
example : s7_3Elements pubUnauthorized = some false := by decide
example : s7_3Elements pubAuthorized = some true := by decide
example : s7_3Elements { pubAuthorized with targetsPremisesOrPerson := some false } = some false := by decide
example : s7_2Elements pubAuthorized = some false := by decide
example : s7_3Elements { pubAuthorized with knowsOrRecklessNoAuthorityToPublish := some false } = some false := by decide
example : s7_3Elements { pubAuthorized with knowsOrRecklessNoAuthorityToPublish := none } = none := by decide

-- s. 7(5)–(6) reasonable excuse: unknown prosecution disproof keeps outcome unknown.
example : s7Outcome (s7_1Elements s7_1Trigger) ⟨some true, some false⟩ = .excluded := by decide
example : s7Outcome (s7_1Elements s7_1Trigger) ⟨some true, some true⟩ = .engaged := by decide
example : s7Outcome (s7_1Elements s7_1Trigger) ⟨some true, none⟩ = .unknown := by decide
example : s7Outcome (s7_1Elements s7_1Trigger) ⟨some false, none⟩ = .engaged := by decide

-- s. 7A certificate proceeding gate, admissibility, presumption, rebuttal, and authority interaction.
private def certUnrebutted : S7ACertificate := ⟨true, true, true, true, true, true, true, some false⟩
example : s7APresumptionEffect certUnrebutted = .presumedSignedAndEvidenceOfFacts := by decide
example : s7ASpecifiedPermissionGiven certUnrebutted = some false := by decide
example : s7APresumptionEffect { certUnrebutted with inS7Proceeding := false } = .notAdmissible := by decide
example : s7APresumptionEffect { certUnrebutted with contraryProved := some true } = .rebutted := by decide
example : s7APresumptionEffect { certUnrebutted with contraryProved := none } = .unknownIfRebutted := by decide
example : s7APresumptionEffect { certUnrebutted with purportsSignedByOrForJA := false } = .notAdmissible := by decide
-- Certificate concerning a different person, act, or permission does not prove lack of specified permission at issue.
example : s7APresumptionEffect { certUnrebutted with matchesPersonAtIssue := false } =
    .presumedSignedAndEvidenceOfFacts := by decide
example : s7ASpecifiedPermissionGiven { certUnrebutted with matchesPersonAtIssue := false } = none := by decide
example : s7ASpecifiedPermissionGiven { certUnrebutted with matchesActAtIssue := false } = none := by decide
example : s7ASpecifiedPermissionGiven { certUnrebutted with matchesPermissionAtIssue := false } = none := by decide
example : assessS7WithCertificate (.part1 2) (some true) .realTimeAudioVisual (some false)
    (some true) { certUnrebutted with matchesPersonAtIssue := false } none ⟨some false, some true⟩ =
    .unknown := by decide
example : effectiveLawfulAuthority certUnrebutted none = none := by decide
example : effectiveLawfulAuthority certUnrebutted (some true) = some true := by decide
example : assessS7WithCertificate (.part1 2) (some true) .realTimeAudioVisual (some false)
    (some true) certUnrebutted (some false) ⟨some true, some false⟩ = .excluded := by decide

-- s. 34 provisos and s. 7(4) penalty link.
example : s34FurtherPunishmentSavingUnbarred ⟨some true, some false⟩ = some false := by decide
example : s34CivilActionSavingUnbarred ⟨some false, some true⟩ = some false := by decide
example : s34FurtherPunishmentSavingUnbarred ⟨none, some false⟩ = none := by decide
example : s7_4Penalty = ⟨true, 5, some 50000, 12⟩ := by decide

#print axioms HKLaw.Cap228CourtRecording.court_premises_static_part1_count
#print axioms HKLaw.Cap228CourtRecording.court_premises_static_part2_count
#print axioms HKLaw.Cap228CourtRecording.court_premises_static_total_count
#print axioms HKLaw.Cap228CourtRecording.part2_missing_floor_stays_unknown
#print axioms HKLaw.Cap228CourtRecording.dynamic_courtroom_disjunctive
#print axioms HKLaw.Cap228CourtRecording.dynamic_courtroom_unknown_iff
#print axioms HKLaw.Cap228CourtRecording.realtime_record_independent_of_storage
#print axioms HKLaw.Cap228CourtRecording.s7_1_lawful_authority_bars_offence
#print axioms HKLaw.Cap228CourtRecording.s7_2_lawful_authority_bars_offence
#print axioms HKLaw.Cap228CourtRecording.s7_3_lawful_authority_bars_offence
#print axioms HKLaw.Cap228CourtRecording.s7_2_and_s7_3_mens_rea_distinct
#print axioms HKLaw.Cap228CourtRecording.s7_6_reasonable_excuse_requires_both_limbs
#print axioms HKLaw.Cap228CourtRecording.s7_6_missing_prosecution_disproof_stays_unknown
#print axioms HKLaw.Cap228CourtRecording.s35_shields_independently_of_excuse
#print axioms HKLaw.Cap228CourtRecording.s7_offence_outcome_lawful_authority_and_excuse
#print axioms HKLaw.Cap228CourtRecording.s7A_requires_s7_proceeding
#print axioms HKLaw.Cap228CourtRecording.s7A_certificate_rebutted_by_contrary_proof
#print axioms HKLaw.Cap228CourtRecording.s7A_certificate_unknown_when_contrary_missing
#print axioms HKLaw.Cap228CourtRecording.s7A_unrebutted_keeps_absent_other_authority_unknown
#print axioms HKLaw.Cap228CourtRecording.s7A_unrebutted_does_not_override_other_lawful_authority
#print axioms HKLaw.Cap228CourtRecording.s7A_does_not_defeat_reasonable_excuse
#print axioms HKLaw.Cap228CourtRecording.fine_row_s7_4_matches_schedule8
#print axioms HKLaw.Cap228CourtRecording.s34_blocks_double_punishment
#print axioms HKLaw.Cap228CourtRecording.s34_blocks_duplicate_compensation
#print axioms HKLaw.Cap228CourtRecording.s34_preserves_unknown
#print axioms HKLaw.Cap228CourtRecording.part2_unlisted_floor_dynamic_courtroom
#print axioms HKLaw.Cap228CourtRecording.s7A_requires_person_act_and_permission_match
