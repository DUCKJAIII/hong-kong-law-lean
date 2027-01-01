import HKLaw.CoverageUnpaired

/-! Smoke checks and axiom verification for `HKLaw.CoverageUnpaired`. -/
open HKLaw

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

example : CoverageUnpaired.entries.length = 169 := by decide +kernel
example : CoverageUnpaired.countBySide .en = 164 := by decide +kernel
example : CoverageUnpaired.countBySide .zhHant = 5 := by decide +kernel
example : CoverageUnpaired.countByReview .titleIndicatesEnglishOnly = 139 := by decide +kernel
example : CoverageUnpaired.countByReview .checkStatus = 28 := by decide +kernel
example : CoverageUnpaired.countByReview .reusedXmlLabel = 2 := by decide +kernel
example :
    ⟨"139B", "s5A", .en, 63, .reusedXmlLabel⟩ ∈ CoverageUnpaired.reusedXmlLabelEntries := by
  rw [CoverageUnpaired.reused_xml_label_witnesses]
  simp
example :
    ⟨"622", "s403", .en, 4458, .reusedXmlLabel⟩ ∈ CoverageUnpaired.reusedXmlLabelEntries := by
  rw [CoverageUnpaired.reused_xml_label_witnesses]
  simp
example :
    ⟨"155L", "s283", .zhHant, 8014, .checkStatus⟩ ∈ CoverageUnpaired.zhHantEntries := by
  rw [CoverageUnpaired.zh_hant_witnesses]
  simp
example : CoverageUnpaired.forChapter "1014A" = [] := by decide +kernel
example : CoverageUnpaired.LanguageSide.ofTag? "zh-HK" = none := by decide
example : CoverageUnpaired.OtherSideReview.ofTag? "label_absent" = none := by decide
example : CoverageUnpaired.inspectsOppositeNode .titleIndicatesEnglishOnly = false := by decide
example : CoverageUnpaired.inspectsOppositeNode .checkStatus = true := by decide
example : CoverageUnpaired.inspectsOppositeNode .reusedXmlLabel = true := by decide

#print axioms HKLaw.CoverageUnpaired.entries_length
#print axioms HKLaw.CoverageUnpaired.entries_nodup
#print axioms HKLaw.CoverageUnpaired.positions_nodup
#print axioms HKLaw.CoverageUnpaired.unique_chapters_count
#print axioms HKLaw.CoverageUnpaired.side_counts
#print axioms HKLaw.CoverageUnpaired.review_counts
#print axioms HKLaw.CoverageUnpaired.side_review_crosstab
#print axioms HKLaw.CoverageUnpaired.screen_stage_counts
#print axioms HKLaw.CoverageUnpaired.reused_xml_label_witnesses
#print axioms HKLaw.CoverageUnpaired.zh_hant_witnesses
#print axioms HKLaw.CoverageUnpaired.positions_positive
#print axioms HKLaw.CoverageUnpaired.chapter_and_section_nonempty
#print axioms HKLaw.CoverageUnpaired.en_only_title_has_en_side
#print axioms HKLaw.CoverageUnpaired.zh_hant_requires_status_check
#print axioms HKLaw.CoverageUnpaired.en_only_title_chapters
#print axioms HKLaw.CoverageUnpaired.status_check_chapters
#print axioms HKLaw.CoverageUnpaired.review_chapter_partition
#print axioms HKLaw.CoverageUnpaired.side_passing_screen_not_uniform
#print axioms HKLaw.CoverageUnpaired.cap155L_spans_both_sides
#print axioms HKLaw.CoverageUnpaired.tag_roundtrip_side
#print axioms HKLaw.CoverageUnpaired.tag_roundtrip_review
#print axioms HKLaw.CoverageUnpaired.screen_stage_partitions_review
