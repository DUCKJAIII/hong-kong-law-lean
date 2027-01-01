import HKLaw

/-! Smoke checks and kernel verification for `HKLaw.Tier3DCivilOrdLedger`. -/
open HKLaw.Tier3DCivilOrdLedger

set_option maxRecDepth 8192
set_option maxHeartbeats 8000000

#guard tier3DFastTree.contains "4" == true
#guard tier3DFastTree.contains "91" == true
#guard tier3DFastTree.contains "132" == true
#guard tier3DFastTree.contains "450" == true
#guard tier3DFastTree.contains "511" == true
#guard tier3DFastTree.contains "66" == true
#guard tier3DFastTree.contains "128" == false
#guard tier3DFastTree.contains "112" == false
#guard tier3DFastTree.contains "1B" == false
#guard tier3DFastTree.contains "nonexistent" == false

#guard isTier3DChapter "511" == true
#guard isTier3DChapter "132" == true
#guard isTier3DChapter "128" == false
#guard tier3DAppointments.length == 8
#guard tier3DQualifications.length == 27
#guard tier3DCrossOverlapChapters == ["511"]

#print axioms HKLaw.Tier3DCivilOrdLedger.reg3D_half1_verified
#print axioms HKLaw.Tier3DCivilOrdLedger.reg3D_half2_verified
#print axioms HKLaw.Tier3DCivilOrdLedger.tier3D_summary_verified
#print axioms HKLaw.Tier3DCivilOrdLedger.tier3D_shared_classification_and_zero_fines
#print axioms HKLaw.Tier3DCivilOrdLedger.registry_partition_3D_totals
#print axioms HKLaw.Tier3DCivilOrdLedger.tier3D_appointments_and_qualifications_totals
