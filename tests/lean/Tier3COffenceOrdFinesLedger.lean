import HKLaw

/-! Smoke checks and kernel verification for `HKLaw.Tier3COffenceOrdFinesLedger`. -/
open HKLaw.Tier3COffenceOrdFinesLedger

set_option maxRecDepth 8192
set_option maxHeartbeats 8000000

#guard flagTokens "" == []
#guard flagTokens "-" == []
#guard flagTokens "," == []
#guard flagTokens ",," == []
#guard flagTokens "a,,b" == ["a", "b"]
#guard flagTokens ",custody,,mode," == ["custody", "mode"]
#guard flagTokens "custody,qualification" == ["custody", "qualification"]
#guard flagTokens "repeat" == ["repeat"]

#guard isTier3CChapter "128" == true
#guard isTier3CChapter "584" == true
#guard isTier3CChapter "618" == true
#guard isTier3CChapter "511" == false
#guard isTier3CChapter "132" == false
#guard isTier3CChapter "622" == false
#guard isTier3CChapter "295G" == false
#guard isTier3CChapter "99999" == false
#guard isTier3CChapter "" == false
#guard classifyChapter "128" == .t3CFineSnapshotOrdinance
#guard classifyChapter "511" == .t3DNoFineSnapshotOrdinance
#guard classifyChapter "132" == .t3DNoFineSnapshotOrdinance
#guard classifyChapter "99999" == .unlisted

#guard flagship3BChapters.length == 30
#guard fine3BChaptersCursor.length == 24
#guard fine3CChaptersCursor.length == 352
#guard topDensity3CChapters.length == 15
#guard topDensity3CChapters.all (fun p => isTier3CChapter p.1) == true

#print axioms HKLaw.Tier3COffenceOrdFinesLedger.fine3CChaptersCursor_eq_shared
#print axioms HKLaw.Tier3COffenceOrdFinesLedger.flagIndicatorTable_sound
#print axioms HKLaw.Tier3COffenceOrdFinesLedger.tier3C_ledger_summary_exact
#print axioms HKLaw.Tier3COffenceOrdFinesLedger.tier3C_shared_classification_controls
#print axioms HKLaw.Tier3COffenceOrdFinesLedger.tier3CFineRows_count_and_sumHkd
#print axioms HKLaw.Tier3COffenceOrdFinesLedger.tier3C_cue_and_level_matrix
#print axioms HKLaw.Tier3COffenceOrdFinesLedger.tier3C_ordinals_flags_and_density
