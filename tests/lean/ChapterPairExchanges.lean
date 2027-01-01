import HKLaw

/-! Smoke checks and axiom verification for `HKLaw.ChapterPairExchanges`. -/
open HKLaw
open HKLaw.ChapterPairExchanges

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

-- Exact findings.json aggregate record and Registry.Snapshot anchor check.
example : snapshotAggregates = ⟨3174, 10511, 10447, 2, 62, 2⟩ := by rfl
example : snapshotAggregates.chapterPairs =
    (Registry.total (Registry.Snapshot.parts.map Registry.Part.counts)).records :=
  aggregates_chapter_pairs_eq_registry_total
example : snapshotAggregates.singleExchanges = singleExchanges.length := by decide +kernel
example : (singleExchanges.map fun x => (x.sourceEdition.chapter, x.temporalId, x.corroboratingNode)) =
    [("112", "s14A_4", "s357_3"), ("117", "s29B_11_a", "s1")] := by decide +kernel

-- Positive bilingual substitution checks (opposite directions).
example :
    screenChapterSubstitution cap112_s14A_4 "112" "622" .en
      (some Links.verifiedInputs) Links.revenue.observed Links.revenue.peer =
      .conditionalTrial { Links.revenue.observed with href := "/hk/cap622" } := by decide +kernel

example :
    screenChapterSubstitution cap117_s29B_11_a "117" "177" .tc
      (some Links.verifiedInputs) Links.stamp.observed Links.stamp.peer =
      .conditionalTrial { Links.stamp.observed with href := "/hk/cap177" } := by decide +kernel

-- Negative boundary checks: opposite language rejected.
example :
    screenChapterSubstitution cap112_s14A_4 "112" "622" .tc
      (some Links.verifiedInputs) Links.revenue.observed Links.revenue.peer =
      .rejected .languageMismatch := by decide +kernel

example :
    screenChapterSubstitution cap117_s29B_11_a "117" "177" .en
      (some Links.verifiedInputs) Links.stamp.observed Links.stamp.peer =
      .rejected .languageMismatch := by decide +kernel

-- Negative boundary checks: wrong source chapter rejected.
example :
    screenChapterSubstitution cap112_s14A_4 "117" "622" .en
      (some Links.verifiedInputs) Links.revenue.observed Links.revenue.peer =
      .rejected .sourceMismatch := by decide +kernel

example :
    screenChapterSubstitution cap117_s29B_11_a "112" "177" .tc
      (some Links.verifiedInputs) Links.stamp.observed Links.stamp.peer =
      .rejected .sourceMismatch := by decide +kernel

-- Negative boundary checks: wrong target chapter rejected.
example :
    screenChapterSubstitution cap112_s14A_4 "112" "32" .en
      (some Links.verifiedInputs) Links.revenue.observed Links.revenue.peer =
      .rejected .targetMismatch := by decide +kernel

example :
    screenChapterSubstitution cap117_s29B_11_a "117" "77" .tc
      (some Links.verifiedInputs) Links.stamp.observed Links.stamp.peer =
      .rejected .targetMismatch := by decide +kernel

-- Negative boundary checks: prefix/suffix near-misses rejected.
example :
    screenChapterSubstitution cap117_s29B_11_a "117" "7" .tc
      (some Links.verifiedInputs) Links.stamp.observed Links.stamp.peer =
      .rejected .targetMismatch := by decide +kernel

example :
    screenChapterSubstitution cap117_s29B_11_a "117" "17" .tc
      (some Links.verifiedInputs) Links.stamp.observed Links.stamp.peer =
      .rejected .targetMismatch := by decide +kernel

example :
    screenChapterSubstitution cap112_s14A_4 "112" "32A" .en
      (some Links.verifiedInputs) Links.revenue.observed Links.revenue.peer =
      .rejected .targetMismatch := by decide +kernel

example :
    screenChapterSubstitution cap112_s14A_4 "112" "62" .en
      (some Links.verifiedInputs) Links.revenue.observed Links.revenue.peer =
      .rejected .targetMismatch := by decide +kernel

-- Negative boundary checks: path/language-tag smuggling and invalid chapter codes rejected.
example :
    screenChapterSubstitution cap112_s14A_4 "112" "594B/s4D" .en
      (some Links.verifiedInputs) Links.revenue.observed Links.revenue.peer =
      .rejected .invalidChapterCode := by decide +kernel

example :
    screenChapterSubstitution cap112_s14A_4 "112" "622/s357_3" .en
      (some Links.verifiedInputs) Links.revenue.observed Links.revenue.peer =
      .rejected .invalidChapterCode := by decide +kernel

example :
    screenChapterSubstitution cap112_s14A_4 "112" "622!en" .en
      (some Links.verifiedInputs) Links.revenue.observed Links.revenue.peer =
      .rejected .invalidChapterCode := by decide +kernel

example :
    screenChapterSubstitution cap112_s14A_4 "112" "" .en
      (some Links.verifiedInputs) Links.revenue.observed Links.revenue.peer =
      .rejected .invalidChapterCode := by decide +kernel

example :
    screenChapterSubstitution cap112_s14A_4 "112" "622a" .en
      (some Links.verifiedInputs) Links.revenue.observed Links.revenue.peer =
      .rejected .invalidChapterCode := by decide +kernel

-- Negative boundary checks: missing checks (`none`) and occurrence-count boundaries rejected.
example :
    screenChapterSubstitution cap112_s14A_4 "112" "622" .en
      none Links.revenue.observed Links.revenue.peer =
      .rejected .trialFailed := by decide +kernel

example :
    screenChapterSubstitution cap112_s14A_4 "112" "622" .en
      (some { Links.verifiedInputs with sourceCount := 0 })
      Links.revenue.observed Links.revenue.peer =
      .rejected .trialFailed := by decide +kernel

example :
    screenChapterSubstitution cap117_s29B_11_a "117" "177" .tc
      (some { Links.verifiedInputs with peerCount := 2 })
      Links.stamp.observed Links.stamp.peer =
      .rejected .trialFailed := by decide +kernel

-- Negative boundary checks: unverified flags / label mismatch / repeat rejected.
example :
    screenChapterSubstitution cap112_s14A_4 "112" "622" .en
      (some { Links.verifiedInputs with editionsVerified := false })
      Links.revenue.observed Links.revenue.peer =
      .rejected .trialFailed := by decide +kernel

example :
    screenChapterSubstitution cap117_s29B_11_a "117" "177" .tc
      (some { Links.verifiedInputs with targetConfirmedInBoth := false })
      Links.stamp.observed Links.stamp.peer =
      .rejected .trialFailed := by decide +kernel

example :
    screenChapterSubstitution cap112_s14A_4 "112" "622" .en
      (some Links.verifiedInputs) { Links.revenue.observed with label := "Cap. 32" } Links.revenue.peer =
      .rejected .trialFailed := by decide +kernel

example :
    screenChapterSubstitution cap117_s29B_11_a "117" "177" .tc
      (some Links.verifiedInputs) { Links.stamp.observed with href := "/hk/cap177" } Links.stamp.peer =
      .rejected .trialFailed := by decide +kernel

-- Negative boundary check: cross-candidate link spoofing rejected.
example :
    screenChapterSubstitution cap112_s14A_4 "112" "622" .en
      (some Links.verifiedInputs) Links.stamp.observed Links.stamp.peer =
      .rejected .trialFailed := by decide +kernel

-- Negative syntax checks for validators.
example : isValidChapterCode "A305C" = true := by decide +kernel
example : isValidChapterCode "622a" = false := by decide +kernel
example : isValidAddress "s357_3" = true := by decide +kernel
example : isValidAddress "s1" = true := by decide +kernel
example : isValidAddress "s1_abcdefghijkl" = true := by decide +kernel
example : isValidAddress "s1_abcdefghijklm" = false := by decide +kernel
example : isValidAddress "s1_" = false := by decide +kernel
example : isValidAddress "s1__2" = false := by decide +kernel
example : isValidAddress "s1ABCDEF" = false := by decide +kernel
example : isValidAddress "sch2A" = false := by decide +kernel

-- Axiom audit for every public theorem in HKLaw.ChapterPairExchanges.
#print axioms HKLaw.ChapterPairExchanges.aggregates_chapter_pairs_eq_registry_total
#print axioms HKLaw.ChapterPairExchanges.aggregates_partition
#print axioms HKLaw.ChapterPairExchanges.single_exchanges_match_findings_and_links
#print axioms HKLaw.ChapterPairExchanges.single_exchanges_registry_anchored
#print axioms HKLaw.ChapterPairExchanges.opposite_language_directions
#print axioms HKLaw.ChapterPairExchanges.no_uniform_language_direction_for_chapter_pairs
#print axioms HKLaw.ChapterPairExchanges.mem_catalogue_of_lookup_in_part
#print axioms HKLaw.ChapterPairExchanges.registry_source_editions_match
#print axioms HKLaw.ChapterPairExchanges.registry_target_statuses
#print axioms HKLaw.ChapterPairExchanges.cap112_targets_same_status_pair
#print axioms HKLaw.ChapterPairExchanges.no_status_only_selector_for_cap112
-- Negative boundary checks: changed corroboratingNode, changed Edition, or changed Anchor rejected.
example :
    screenChapterSubstitution { cap112_s14A_4 with corroboratingNode := "s999" } "112" "622" .en
      (some Links.verifiedInputs) Links.revenue.observed Links.revenue.peer =
      .rejected .unrecognizedFrozenCase := by decide +kernel

example :
    screenChapterSubstitution { cap117_s29B_11_a with corroboratingNode := "s357_3" } "117" "177" .tc
      (some Links.verifiedInputs) Links.stamp.observed Links.stamp.peer =
      .rejected .unrecognizedFrozenCase := by decide +kernel

example :
    screenChapterSubstitution
      { cap112_s14A_4 with sourceEdition := { edition112 with versionDate := "2020-01-01T00:00:00" } }
      "112" "622" .en (some Links.verifiedInputs) Links.revenue.observed Links.revenue.peer =
      .rejected .unrecognizedFrozenCase := by decide +kernel

example :
    screenChapterSubstitution
      { cap112_s14A_4 with
        candidate :=
          { Links.revenue with
            observed :=
              { Links.revenue.observed with
                anchor := { Links.revenue.observed.anchor with container := "content" } } } }
      "112" "622" .en (some Links.verifiedInputs) Links.revenue.observed Links.revenue.peer =
      .rejected .unrecognizedFrozenCase := by decide +kernel

example :
    screenFrozenCase .revenue112 "112" "622" .en
      (some Links.verifiedInputs) Links.revenue.observed Links.revenue.peer =
      .conditionalTrial { Links.revenue.observed with href := "/hk/cap622" } := by decide +kernel

#print axioms HKLaw.ChapterPairExchanges.frozen_case_id_mem
#print axioms HKLaw.ChapterPairExchanges.screen_conditional_trial_sound
#print axioms HKLaw.ChapterPairExchanges.screen_rejects_unrecognized_frozen_case
#print axioms HKLaw.ChapterPairExchanges.screen_rejects_invalid_chapter_code
#print axioms HKLaw.ChapterPairExchanges.screen_rejects_wrong_source
#print axioms HKLaw.ChapterPairExchanges.screen_rejects_wrong_language
#print axioms HKLaw.ChapterPairExchanges.screen_rejects_wrong_target
#print axioms HKLaw.ChapterPairExchanges.screen_rejects_unverified_repair
#print axioms HKLaw.ChapterPairExchanges.screen_never_yields_conditional_trial_unverified
#print axioms HKLaw.ChapterPairExchanges.screen_no_repeat
#print axioms HKLaw.ChapterPairExchanges.screen_positive_witnesses
