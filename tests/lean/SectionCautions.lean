import HKLaw.SectionCautions

/-! Smoke checks and axiom verification for `HKLaw.SectionCautions`. -/
open HKLaw

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

example : SectionCautions.rows.length = 246 := by decide +kernel
example : SectionCautions.uniqueChapters.length = 68 := by decide +kernel
example : SectionCautions.countByLanguage .en = 122 := by decide +kernel
example : SectionCautions.countByLanguage .zhHant = 124 := by decide +kernel
example :
    (SectionCautions.rows.filter fun r => r.cues == [.scope, .transition]).map
      (fun r => (r.chapter, r.language, r.sectionKey, SectionCautions.cuesLabel r.cues)) =
    [("282", .en, "s55", "scope+transition"),
     ("282", .zhHant, "s55", "scope+transition")] := by decide +kernel
example : SectionCautions.distinctSections.length = 127 := by decide +kernel
example : SectionCautions.bothLanguagesCount = 119 := by decide +kernel
example :
    SectionCautions.enOnlySections = [("179", "s20"), ("25", "s23"), ("4", "s21F")] := by
  decide +kernel
example :
    SectionCautions.zhOnlySections =
      [("369AM", "s83"), ("485G", "s4"), ("57", "s39"), ("89", "s19"), ("99", "s17")] := by
  decide +kernel
example : (SectionCautions.forChapter "282").length = 2 := by decide +kernel
example : SectionCautions.isSha256Hex "d73d405d962a2e2d860ba354a76dc3c308b9d677061d1778311751bc2b617a95" = true := by
  decide +kernel

-- Negative and boundary checks for `isSha256Hex` / `isLowerHexChar`.
example : ['A', 'B', 'C', 'D', 'E', 'F'].all (fun c => !SectionCautions.isLowerHexChar c) = true := by
  decide +kernel
example : ['/', ':', '`', 'g'].all (fun c => !SectionCautions.isLowerHexChar c) = true := by
  decide +kernel
example : SectionCautions.isSha256Hex "A73d405d962a2e2d860ba354a76dc3c308b9d677061d1778311751bc2b617a95" = false := by
  decide +kernel
example : SectionCautions.isSha256Hex "d73d405d962a2e2d860ba354a76dc3c308b9d677061d1778311751bc2b617a9F" = false := by
  decide +kernel
example : SectionCautions.isSha256Hex "/73d405d962a2e2d860ba354a76dc3c308b9d677061d1778311751bc2b617a95" = false := by
  decide +kernel
example : SectionCautions.isSha256Hex ":73d405d962a2e2d860ba354a76dc3c308b9d677061d1778311751bc2b617a95" = false := by
  decide +kernel
example : SectionCautions.isSha256Hex "`73d405d962a2e2d860ba354a76dc3c308b9d677061d1778311751bc2b617a95" = false := by
  decide +kernel
example : SectionCautions.isSha256Hex "g73d405d962a2e2d860ba354a76dc3c308b9d677061d1778311751bc2b617a95" = false := by
  decide +kernel
example : SectionCautions.isSha256Hex "d73d405d962a2e2d860ba354a76dc3c308b9d677061d1778311751bc2b617a9" = false := by
  decide +kernel
example : SectionCautions.isSha256Hex "d73d405d962a2e2d860ba354a76dc3c308b9d677061d1778311751bc2b617a950" = false := by
  decide +kernel
example : SectionCautions.isSha256Hex "-" = false := by
  decide +kernel

-- Negative checks for one-sided language coverage.
example : SectionCautions.hasLanguage ("4", "s21F") .zhHant = false := by decide +kernel
example : SectionCautions.hasLanguage ("57", "s39") .en = false := by decide +kernel

#print axioms HKLaw.SectionCautions.rows_length
#print axioms HKLaw.SectionCautions.chapter_count
#print axioms HKLaw.SectionCautions.language_counts
#print axioms HKLaw.SectionCautions.cue_combo_counts
#print axioms HKLaw.SectionCautions.individual_cue_counts
#print axioms HKLaw.SectionCautions.all_cues_nonempty
#print axioms HKLaw.SectionCautions.all_hashes_sha256_hex
#print axioms HKLaw.SectionCautions.all_hashes_len_64
#print axioms HKLaw.SectionCautions.all_hashes_lowercase_hex
#print axioms HKLaw.SectionCautions.rows_nodup
#print axioms HKLaw.SectionCautions.edition_position_nodup
#print axioms HKLaw.SectionCautions.chapter_language_section_nodup
#print axioms HKLaw.SectionCautions.all_positions_positive
#print axioms HKLaw.SectionCautions.edition_parity
#print axioms HKLaw.SectionCautions.distinct_sections_and_both_languages
#print axioms HKLaw.SectionCautions.distinct_sections_align_inventory
#print axioms HKLaw.SectionCautions.evidence_agrees_with_languages
#print axioms HKLaw.SectionCautions.en_only_and_zh_only_witnesses
#print axioms HKLaw.SectionCautions.cues_cannot_determine_qualification_review
