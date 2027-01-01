import HKLaw

/-! Smoke checks and kernel verification for `HKLaw.Tier3ENonFineSublegLedger`. -/
open HKLaw.Tier3ENonFineSublegLedger

set_option maxRecDepth 8192
set_option maxHeartbeats 8000000

#guard isTier3ENonFineChapter "372A" == true
#guard isTier3ENonFineChapter "138A" == true
#guard isTier3ENonFineChapter "221D" == true
#guard isTier3ENonFineChapter "139B" == false
#guard isTier3ENonFineChapter "128" == false
#guard isTier3ENonFineChapter "9999" == false

#print axioms HKLaw.Tier3ENonFineSublegLedger.tier3E_nonfine_summary_verified
#print axioms HKLaw.Tier3ENonFineSublegLedger.tier3E_active_subsidiary_1578_and_global_closures
