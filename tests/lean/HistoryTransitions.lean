import HKLaw.HistoryTransitions

/-! Smoke checks and axiom verification for `HKLaw.HistoryTransitions`. -/
open HKLaw

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

example : HistoryTransitions.remainingHistoryHits.length = 5 := by decide +kernel
example : HistoryTransitions.screenCap131_29_13 20230815 true true .wholePlanUnder8_1_a false false = .governedByPreAmended9_s29_6 := by decide
example : HistoryTransitions.screenCap131_29_13 20230815 true false .wholePlanUnder8_1_a false false = .preTransitionDecisionAlreadyCompleted := by decide
example : HistoryTransitions.screenCap131_29_13 20230815 false false .partialPlanUnder8_1_b true false = .complyPreAmended8_1ASubmittedPart := by decide
example : HistoryTransitions.screen588B 20220915 .section20T false true false true false = .outsidePreExistingPieScope := by decide
example : HistoryTransitions.screen588B 20220915 .section20T true true false true false = .section16_2_and_3 .old20T_4_and_5 := by decide
example : HistoryTransitions.classifyCap591Epoch .collapsedSubsectionRange .document 20070630 = none := by decide
example : HistoryTransitions.classifyCap591Epoch .collapsedSubsectionRange .document 20070701 = some .future := by decide
example : HistoryTransitions.cap591LawApplies 20100101 (some ⟨20200101, 20200101, false⟩) = some true := by decide
example : HistoryTransitions.cap591LawApplies 20100101 (some ⟨20200101, 20200101, true⟩) = some false := by decide
example : HistoryTransitions.cap591LawApplies 20200101 (some ⟨20200101, 20200101, false⟩) = some false := by decide
example : HistoryTransitions.cap591LawApplies 20261201 (some ⟨20261115, 20270101, false⟩) = some true := by decide
example : HistoryTransitions.cap591LawApplies 20261201 (some ⟨20261115, 20270101, true⟩) = some false := by decide
example : HistoryTransitions.screenCap131_29_13 20230901 false false .partialPlanUnder8_1_b true false = .outsideSection29 := by decide
example : HistoryTransitions.screen588B 20221001 .section20T true true false true false = .postTransitionMatter := by decide
#print axioms HKLaw.HistoryTransitions.remaining_history_captured
#print axioms HKLaw.HistoryTransitions.history_corpus_partition
#print axioms HKLaw.HistoryTransitions.cap131_edition_paths
#print axioms HKLaw.HistoryTransitions.cap131_s29_6_requires_pending_decision
#print axioms HKLaw.HistoryTransitions.screenCap131_submitted_part_iff
#print axioms HKLaw.HistoryTransitions.unsubmitted_part_isolation
#print axioms HKLaw.HistoryTransitions.cap588_and_588B_edition_paths
#print axioms HKLaw.HistoryTransitions.screen588B_s16_2_iff
#print axioms HKLaw.HistoryTransitions.screen588B_s17_iff
#print axioms HKLaw.HistoryTransitions.ground_date_alone_cannot_split_16_and_17
#print axioms HKLaw.HistoryTransitions.spent_omission_scope_dichotomy
#print axioms HKLaw.HistoryTransitions.editorial_omission_invariance
#print axioms HKLaw.HistoryTransitions.cap591_non_retrospective_future_exception_preserves_prior_query
#print axioms HKLaw.HistoryTransitions.cap591_and_599_boundaries
