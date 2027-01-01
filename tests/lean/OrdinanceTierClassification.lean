import HKLaw.OrdinanceTierLists
import HKLaw.OrdinanceTierClassification

#print axioms HKLaw.OrdinanceTierClassification.StrTree.contains_iff_mem_top
#print axioms HKLaw.OrdinanceTierClassification.base_verified
#print axioms HKLaw.OrdinanceTierClassification.half1_verified
#print axioms HKLaw.OrdinanceTierClassification.half2_verified
#print axioms HKLaw.OrdinanceTierClassification.trees_strictly_bounded
#print axioms HKLaw.OrdinanceTierClassification.boundary_chapter_controls
#print axioms HKLaw.OrdinanceTierClassification.full_catalogue_tier_partition

#guard HKLaw.OrdinanceTierLists.tier3CChaptersAscii.length == 352
#guard HKLaw.OrdinanceTierLists.tier3DChaptersAscii.length == 341
#guard HKLaw.OrdinanceTierLists.tier3EFineChaptersAscii.length == 402
#guard HKLaw.OrdinanceTierLists.tier3ENonFineChaptersAscii.length == 1176
#guard HKLaw.OrdinanceTierLists.tier3AChaptersReg.length == 60
#print axioms HKLaw.OrdinanceTierLists.ascii_ordinance_lists_eq_shared
#print axioms HKLaw.OrdinanceTierLists.fine_ascii_partition_exact
