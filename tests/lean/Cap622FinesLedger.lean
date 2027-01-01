import HKLaw.Cap622FinesLedger

/-! Smoke checks and axiom verification for `HKLaw.Cap622FinesLedger`. -/
open HKLaw

set_option maxRecDepth 8192
set_option maxHeartbeats 2000000

example : Cap622FinesLedger.cap622FineRows.length = 239 := by decide +kernel
example : (Cap622FinesLedger.findBySource "s107_6").map Fines.Occurrence.hkd = some 10000 := by
  decide +kernel
example : (Cap622FinesLedger.findBySource "s218_4").map Fines.Occurrence.flags =
    some "continuing" := by decide +kernel
example : (Cap622FinesLedger.findCorporateClause "s218_4").bind CorporateBreach.Clause.daily =
    none := by decide +kernel
example : Cap622FinesLedger.flagTokens "-" = [] := by decide
example : Cap622FinesLedger.flagTokens "continuing,qualification" =
    ["continuing", "qualification"] := by decide
example : Cap622FinesLedger.hasFlag "continuing" "continuing,qualification" = true := by decide
example : Cap622FinesLedger.hasFlag "custody" "continuing,qualification" = false := by decide

#print axioms HKLaw.Cap622FinesLedger.cap622_batch_counts
#print axioms HKLaw.Cap622FinesLedger.adjacent_batches_exclude_cap622
#print axioms HKLaw.Cap622FinesLedger.cap622_rows_chapter
#print axioms HKLaw.Cap622FinesLedger.cap622_version_and_ordinal
#print axioms HKLaw.Cap622FinesLedger.cap622_sources_nodup
#print axioms HKLaw.Cap622FinesLedger.cap622_source_ordinal_nodup
#print axioms HKLaw.Cap622FinesLedger.cap622_schedule8_agreement
#print axioms HKLaw.Cap622FinesLedger.cap622_level_bounds
#print axioms HKLaw.Cap622FinesLedger.cap622_level_distribution
#print axioms HKLaw.Cap622FinesLedger.cap622_cue_partition
#print axioms HKLaw.Cap622FinesLedger.findBySource_mem
#print axioms HKLaw.Cap622FinesLedger.findBySource_source
#print axioms HKLaw.Cap622FinesLedger.findBySource_complete
#print axioms HKLaw.Cap622FinesLedger.findCorporateClause_mem
#print axioms HKLaw.Cap622FinesLedger.corporate_all_checked_sound
#print axioms HKLaw.Cap622FinesLedger.corporate_rules_reconcile
#print axioms HKLaw.Cap622FinesLedger.corporate_coverage_partition
#print axioms HKLaw.Cap622FinesLedger.partition_level_distributions
#print axioms HKLaw.Cap622FinesLedger.daily_implies_continuing_flag
#print axioms HKLaw.Cap622FinesLedger.continuing_flag_without_daily_counterexamples
#print axioms HKLaw.Cap622FinesLedger.corporate_clauses_exclude_custody_mode_rulemaking
#print axioms HKLaw.Cap622FinesLedger.cap622_flag_tokens_known
#print axioms HKLaw.Cap622FinesLedger.cap622_flag_token_counts
#print axioms HKLaw.Cap622FinesLedger.cap622_flag_combo_partition
#print axioms HKLaw.Cap622FinesLedger.cap622_rulemaking_only_context_l5
