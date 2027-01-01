import HKLaw

/-! Smoke checks and kernel verification for `HKLaw.Tier3COffenceOrdAppointmentsLedger`. -/
open HKLaw.Tier3COffenceOrdAppointmentsLedger

set_option maxRecDepth 8192
set_option maxHeartbeats 8000000

#guard sourcePrefix "s5_2A" == "s5"
#guard sourcePrefix "s63" == "s63"
#guard sourcePrefix "" == ""
#guard isoDatePrefix "2026-07-31T00:00:00" == "2026-07-31"
#guard matchesStemFast "s5" "s5_2A" == true
#guard matchesStemFast "s5" "s5" == true
#guard matchesStemFast "s5" "s50" == false

#guard classifyChapter "128" == .t3CFineSnapshotOrdinance
#guard classifyChapter "261" == .t3CFineSnapshotOrdinance
#guard classifyChapter "583" == .t3CFineSnapshotOrdinance
#guard classifyChapter "41" == .t3BFlagshipOrdinance
#guard classifyChapter "66" == .t3DNoFineSnapshotOrdinance
#guard classifyChapter "511" == .t3DNoFineSnapshotOrdinance
#guard classifyChapter "132" == .t3DNoFineSnapshotOrdinance
#guard classifyChapter "A111" == .t3GCeased
#guard classifyChapter "9999" == .unlisted

#guard apptChapters.length == 88
#guard tier3CRows.length == 91
#guard tier3CChapters.length == 70
#guard rowsInChapter3C "583" == 5
#guard rowsInChapter3C "1132" == 4
#guard rowsInChapter3C "261" == 1
#guard rowsInChapter3C "128" == 0

#print axioms HKLaw.Tier3COffenceOrdAppointmentsLedger.appt_partition_eq_shared
#print axioms HKLaw.Tier3COffenceOrdAppointmentsLedger.tier3C_appointments_summary_exact
#print axioms HKLaw.Tier3COffenceOrdAppointmentsLedger.full_catalogue_classifier_cap128_and_unlisted
#print axioms HKLaw.Tier3COffenceOrdAppointmentsLedger.global_tier_partition
#print axioms HKLaw.Tier3COffenceOrdAppointmentsLedger.tier3C_mandate_modal_object_hint_maxYears
#print axioms HKLaw.Tier3COffenceOrdAppointmentsLedger.tier3C_edition_parity_disjointness_and_fine_profile
