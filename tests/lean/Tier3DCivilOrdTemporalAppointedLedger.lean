import HKLaw

/-! Smoke checks and axiom verification for `HKLaw.Tier3DCivilOrdTemporalAppointedLedger`. -/
open HKLaw.Tier3DCivilOrdTemporalAppointedLedger

set_option maxRecDepth 8192
set_option maxHeartbeats 12000000

-- Positive, negative, and boundary checks using the StrTree indexes (no snapshot row literals).
#guard flagship3BTree.contains "32" == true
#guard flagship3BTree.contains "622" == true
#guard flagship3BTree.contains "652" == false
#guard fineTree.contains "57" == true
#guard fineTree.contains "622" == true
#guard fineTree.contains "652" == false
#guard tier3DTree.contains "652" == true
#guard tier3DTree.contains "1154" == true
#guard tier3DTree.contains "89" == true
#guard tier3DTree.contains "99" == true
#guard tier3DTree.contains "32" == false
#guard tier3DTree.contains "57" == false
#guard tier3DTree.contains "622" == false
#guard tier3DTree.contains "" == false
#guard tier3DTree.contains "9999" == false
#guard enc "32" != enc "320"
#guard enc "" == 0
#guard dedupAdj ["1", "1", "2", "2", "2", "1"] == ["1", "2", "1"]
#guard expectedSummary.temporal.profileUnresolved == 0
#guard expectedSummary.temporal.profileWeatherSaturday == 6
#guard expectedSummary.temporal.profileWeather == 2
#guard expectedSummary.rules.externalIssuer == 0
#guard expectedSummary.rules.outboundFrom3D == 0
#guard expectedSummary.compMatrix.both + expectedSummary.compMatrix.temporalOnly +
  expectedSummary.compMatrix.ruleOnly + expectedSummary.compMatrix.neither == 341
#guard expectedSummary.allRuleMatrix.both + expectedSummary.allRuleMatrix.temporalOnly +
  expectedSummary.allRuleMatrix.ruleOnly + expectedSummary.allRuleMatrix.neither == 341

-- Exact 1-to-1 axiom checks for every public theorem in the module.
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.encBytes_injective
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.enc_injective
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.mem_dedupAdj_iff
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.StrTree.containsKey_iff_memKey
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.StrTree.memKey_insertKey
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.StrTree.bst_insertKey
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.StrTree.bst_ofList
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.StrTree.ofList_contains_iff
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.StrTree.ofList_contains_eq_list_contains
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.StrTree.allDistinct_sound
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.fineTree_contains_eq_hasFine
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.flagship3BTree_contains_eq
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.tier3DChapters_eq_filter
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.tier3DTree_contains_eq_isTier3D
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.summary_verified
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.flagship3B_nodup_and_inEffect
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.tier3D_partition_counts
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.tier3D_disjoint_from_flagship_and_fines
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.temporal_3d_totals
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.temporal_3d_unit_split
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.temporal_3d_origin_split
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.temporal_3d_profile_and_route_split
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.temporal_3d_all_rows_valid
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.appointed_3d_header_counts
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.appointed_3d_rule_source_and_target_counts
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.appointed_3d_route_splits
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.tier3d_coverage_matrix_comparison
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.tier3d_coverage_matrix_all_rules

#guard HKLaw.OrdinanceTierClassification.classifyChapter "128" == .t3CFineSnapshotOrdinance
#guard HKLaw.OrdinanceTierClassification.classifyChapter "511" == .t3DNoFineSnapshotOrdinance
#guard HKLaw.OrdinanceTierClassification.classifyChapter "132" == .t3DNoFineSnapshotOrdinance
#guard HKLaw.OrdinanceTierClassification.classifyChapter "9999" == .unlisted
#print axioms HKLaw.Tier3DCivilOrdTemporalAppointedLedger.tier3D_shared_classifier_controls
