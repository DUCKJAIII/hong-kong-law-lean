import HKLaw

/-! Smoke checks and exact axiom verification for `HKLaw.Tier3COffenceOrdTemporalQualLedger`. -/
open HKLaw.Tier3COffenceOrdTemporalQualLedger

set_option maxRecDepth 8192
set_option maxHeartbeats 12000000

-- Positive membership checks (3C ordinances with fine rows outside flagship3B)
#guard isCohort3C "1" = true
#guard isCohort3C "128" = true
#guard isCohort3C "511" = false
#guard isCohort3C "132" = false
#guard isCohort3C "354" = true
#guard isCohort3C "621" = true
#guard isCohort3C "509" = true
#guard isCohort3C "104" = true

-- Negative / boundary checks: flagship 3B ordinances (with and without fines)
#guard isCohort3C "59" = false
#guard isCohort3C "622" = false
#guard isCohort3C "32" = false
#guard isCohort3C "155" = false
#guard isCohort3C "608" = false

-- Negative / boundary checks: subsidiary legislation and non-existent chapters
#guard isCohort3C "354E" = false
#guard isCohort3C "102A" = false
#guard isCohort3C "99999" = false
#guard isCohort3C "" = false

-- StrTree and strKey sanity checks
#guard (StrTree.ofList ["b", "a", "c", "a"]).size = 3
#guard (StrTree.ofList ["b", "a", "c"]).contains "b" = true
#guard (StrTree.ofList ["b", "a", "c"]).contains "d" = false
#guard strKey "102A" != strKey "102B"
#guard dedupAdj ["1", "1", "2", "1", "1"] = ["1", "2", "1"]

-- Snapshot cross-check guards
#guard cohort3CChapters.length = 352
#guard temporal3CStats.rows = 897
#guard header3CStats.rows = 352
#guard rule3CStats.targeted = 126
#guard qual3CStats.rows = 71
#guard overlap3CStats.inAny + overlap3CStats.inNone = 352

-- Exact 1-to-1 #print axioms for EVERY public theorem in Tier3COffenceOrdTemporalQualLedger
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.encodeBytes_inj
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.strKey_inj
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.StrTree.containsKey_iff_mem
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.StrTree.contains_iff_mem
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.StrTree.contains_eq_list
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.StrTree.size_eq_toList_length
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.StrTree.toList_nodup
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.StrTree.ofSortedPairsFuel_toList
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.StrTree.mem_ofList
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.dedupAdj_contains
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.trees_valid
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.cohort3C_partition
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.temporal3C_summary
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.temporal3C_overview
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.temporal3C_units_and_origins
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.temporal3C_profiles_and_routes
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.temporal3C_wording_split
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.temporal3C_flagged_rows
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.appointed3C_headers
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.appointed3C_rules_summary
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.appointed3C_rules_totals
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.appointed3C_comparison_routes
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.appointed3C_all_routes
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.appointed3C_external_notices_cap354
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.qual3C_summary
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.qual3C_overview
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.qual3C_kinds
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.qual3C_evidence_and_review
#print axioms HKLaw.Tier3COffenceOrdTemporalQualLedger.cross3C_coverage_overlap
