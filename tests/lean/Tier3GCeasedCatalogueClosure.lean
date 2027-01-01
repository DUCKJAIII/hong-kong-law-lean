import HKLaw

/-! Smoke checks and kernel verification for `HKLaw.Tier3GCeasedCatalogueClosure`. -/
open HKLaw.Tier3GCeasedCatalogueClosure
open HKLaw.OrdinanceTierClassification

#guard classifyChapter "A111" == .t3GCeased
#guard classifyChapter "A113" == .t3GCeased
#guard classifyChapter "1B" == .t3GCeased
#guard classifyChapter "99999" == .unlisted

#print axioms HKLaw.Tier3GCeasedCatalogueClosure.tier3G_closure_summary_verified
#print axioms HKLaw.Tier3GCeasedCatalogueClosure.hkel_3174_catalogue_and_2272_authority_complete_closure
