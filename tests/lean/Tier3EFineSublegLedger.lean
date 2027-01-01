import HKLaw

/-! Smoke checks and kernel verification for `HKLaw.Tier3EFineSublegLedger`. -/
open HKLaw.Tier3EFineSublegLedger

set_option maxRecDepth 8192
set_option maxHeartbeats 8000000

#guard isTier3EFineChapter "139B" == true
#guard isTier3EFineChapter "295G" == true
#guard isTier3EFineChapter "548F" == true
#guard isTier3EFineChapter "372A" == false
#guard isTier3EFineChapter "128" == false
#guard isTier3EFineChapter "9999" == false
#guard topDensity3EChapters.all (fun p => isTier3EFineChapter p.1) == true

#print axioms HKLaw.Tier3EFineSublegLedger.tier3E_fines_closure_verified
#print axioms HKLaw.Tier3EFineSublegLedger.tier3E_cross_ledgers_verified
#print axioms HKLaw.Tier3EFineSublegLedger.global_fines_5812_closure
#print axioms HKLaw.Tier3EFineSublegLedger.tier3E_parent_authority_qual_temporal_summary
