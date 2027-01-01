import HKLaw.DatePairsUnshared

/-! Smoke checks, boundary counterexamples, and axiom verification for `HKLaw.DatePairsUnshared`. -/
open HKLaw
open HKLaw.DatePairsUnshared

set_option maxRecDepth 8192
set_option maxHeartbeats 8000000

private def bodyRow (en tc : List Nat) : UnsharedCase :=
  { chapter := "50A", address := "s38_4", source := "s38_4", channel := .body,
    control := "readWith38_3", question := .body, enUnmatched := en, tcUnmatched := tc }

private def intervalRow : UnsharedCase :=
  { chapter := "413H", address := "s16_1", source := "s16_1", channel := .body,
    control := "exclusiveVersusInclusive", question := .interval,
    enUnmatched := [20020701], tcUnmatched := [20020630] }

private def sharedYearRow : UnsharedCase :=
  { chapter := "558N", address := "s2", source := "s2", channel := .body,
    control := "annexXV", question := .sharedYear,
    enUnmatched := [19771004], tcUnmatched := [19770926] }

private def editorialRow : UnsharedCase :=
  { chapter := "282", address := "s55", source := "s55_7", channel := .note,
    control := "doubleDagger", question := .editorial,
    enUnmatched := [19970101], tcUnmatched := [19970701] }

-- Dataset invariants
example : releaseId = "a06088fd2679d2bf48262ac6" := rfl
example : legalDateSelected = false := rfl
example : contextualReview.length = 7 := by decide

-- Interval control (Cap. 413H ss. 16(1), 19B(1)): never returns < 2002-07-01 or 2002-07-01
example : selectEnactedDate intervalRow (some true) (some .en) (some 20020701) (some true) =
    .withheldIntervalControl := rfl
example : selectEnactedDate intervalRow (some true) (some .tc) (some 20020630) (some true) =
    .withheldIntervalControl := rfl

-- Same-year endpoint control (Cap. 558N s. 2): never picks by side
example : selectEnactedDate sharedYearRow (some true) (some .en) (some 19771004) (some true) =
    .withheldSharedYearControl := rfl
example : selectEnactedDate sharedYearRow (some true) (some .tc) (some 19770926) (some true) =
    .withheldSharedYearControl := rfl

-- Editorial note regimes (Caps. 282 s. 55(7), 386 s. 7(2)(a), 60A reg. 6H(2)):
-- never select a note side; require valid external Gazette appointedDay
example : selectEnactedDate editorialRow (some true) (some .en) none (some true) =
    .withheldNeedsGazetteAppointment := rfl
example : selectEnactedDate editorialRow (some true) (some .tc) (some 19970101) none =
    .appointedFromGazette 19970101 := rfl
example : selectEnactedDate editorialRow (some true) (some .en) (some 19970229) none =
    .invalidDate := by decide +kernel
example : selectEnactedDate
    { chapter := "386", address := "s7", source := "s7_2_a", channel := .note,
      control := "asterisk", question := .editorial,
      enUnmatched := [19910101], tcUnmatched := [19910901] }
    (some true) (some .en) none none = .withheldNeedsGazetteAppointment := rfl
example : selectEnactedDate
    { chapter := "60A", address := "s6H", source := "s6H_2", channel := .note,
      control := "asterisk", question := .editorial,
      enUnmatched := [20030505], tcUnmatched := [20030530] }
    (some true) (some .tc) (some 20030530) none = .appointedFromGazette 20030530 := rfl

-- Body regime (Cap. 50A s. 38(4)): requires Cap. 1 s. 10B reconciliation + side + valid singleton
example : selectEnactedDate (bodyRow [20020101] [20010101]) (some true) (some .en) none none =
    .withheldNeedsCap1S10BReconciliation := rfl
example : selectEnactedDate (bodyRow [20020101] [20010101]) (some true) (some .tc) none (some false) =
    .withheldNeedsCap1S10BReconciliation := rfl
example : selectEnactedDate (bodyRow [20020101] [20010101]) (some true) none none (some true) =
    .withheldNoVerifiedSide := rfl
example : selectEnactedDate (bodyRow [20020101] [20010101]) (some true) (some .en) none (some true) =
    .selectedEn 20020101 := by decide +kernel
example : selectEnactedDate (bodyRow [20020101] [20010101]) (some true) (some .tc) none (some true) =
    .selectedTc 20010101 := by decide +kernel

-- Boundary counterexamples: invalidDate, empty list, and multi-token list
example : selectEnactedDate (bodyRow [19000229] [20010101]) (some true) (some .en) none (some true) =
    .invalidDate := by decide +kernel
example : selectEnactedDate (bodyRow [] [20010101]) (some true) (some .en) none (some true) =
    .withheldNonSingletonTokens := rfl
example : selectEnactedDate (bodyRow [20020101, 20020601] [20010101]) (some true) (some .en) none (some true) =
    .withheldNonSingletonTokens := rfl
example : selectEnactedDate (bodyRow [] [20010101]) (some true) (some .en) none (some true) ≠
    .withheldNoVerifiedSide := by decide
example : selectEnactedDate (bodyRow [20020101, 20020601] [20010101]) (some true) (some .en) none (some true) ≠
    .withheldNoVerifiedSide := by decide
example : selectEnactedDate (bodyRow [20020101] []) (some true) (some .tc) none (some true) =
    .withheldNonSingletonTokens := rfl
example : selectEnactedDate (bodyRow [20020101] [20010101, 20010601]) (some true) (some .tc) none (some true) =
    .withheldNonSingletonTokens := rfl

-- Cap. 50A s. 38(3) 1999-2001 bar remains independently engaged
example : DatePairs.Examination.paragraph3 DatePairs.Examination.student = some true := by
  decide +kernel

-- Axiom checks on every main theorem
#print axioms HKLaw.DatePairsUnshared.channel_counts_partition_group
#print axioms HKLaw.DatePairsUnshared.body_note_counts_match_snapshot
#print axioms HKLaw.DatePairsUnshared.contextual_review_totals
#print axioms HKLaw.DatePairsUnshared.channel_source_address_invariant
#print axioms HKLaw.DatePairsUnshared.unmatched_date_requires_verified_source
#print axioms HKLaw.DatePairsUnshared.interval_control_never_selected
#print axioms HKLaw.DatePairsUnshared.shared_year_control_never_selected
#print axioms HKLaw.DatePairsUnshared.editorial_note_never_selects_side
#print axioms HKLaw.DatePairsUnshared.body_requires_cap1_s10b_reconciliation
#print axioms HKLaw.DatePairsUnshared.body_reconciled_still_requires_side
#print axioms HKLaw.DatePairsUnshared.non_singleton_tokens_withheld_distinctly
#print axioms HKLaw.DatePairsUnshared.no_contextual_review_date_auto_selected
#print axioms HKLaw.DatePairsUnshared.cap413h_interval_bound_equivalence
#print axioms HKLaw.DatePairsUnshared.cap558n_shared_year_control
#print axioms HKLaw.DatePairsUnshared.cap50a_s38_3_independent_bar
