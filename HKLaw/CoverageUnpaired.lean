/-!
# Unpaired coverage screening rows · 僅一邊通過篩查的條號記錄

Encodes all 169 one-sided main-section records from
`results/coverage-unpaired.tsv` (produced by `scripts/coverage_index.py` for
the 7 December 2026 HKeL release `a06088fd2679d2bf48262ac6`). See
`docs/COVERAGE.md`.

Each row records a main-section key that passed the operational structural
screen on one language side while failing or being excluded on the other.
These rows are screening output for further inspection, not claims of missing
statutory text or legal defect, and neither language receives mechanical
priority. In particular:

* `titleIndicatesEnglishOnly` (`139` rows across `5` chapters) reflects a
  chapter-title cue on the other edition (`只有英文文本` / `只有英文本`).
  In `scripts/coverage_index.py`, `other_side` checks this title cue before
  inspecting opposite-edition `<section>` nodes. It is an automated
  screen-stage label, not a waiver of review: `docs/COVERAGE.md` still
  requires checking language, notes, status, and identifiers on one-sided rows.
* `checkStatus` (`28` rows across `7` chapters, including all `5` `zh-Hant`
  rows) is emitted after inspecting the opposite-edition `<section>` node and
  marks a status or scope mismatch.
* `reusedXmlLabel` (`2` rows: Cap. `139B` s. `5A` at position `63`, and
  Cap. `622` s. `403` at position `4458`) is emitted after inspecting the
  opposite-edition `<section>` nodes and marks a duplicated XML section label.

`scripts/coverage_index.py` also has `label_absent`, `check_printed_label`, and
`check_enclosing_scope` branches; none occur in this snapshot, so
`OtherSideReview` models only the three observed tags.

單邊通過篩查只屬覆核線索，不等於條文缺失或法律缺陷，亦不機械優先任何一種語文。
即使標題顯示只有英文文本，仍須按 `docs/COVERAGE.md` 核對語文、註記、狀態及識別碼。
-/

namespace HKLaw.CoverageUnpaired

/-- Language side that passed the main-section structural screen. -/
inductive LanguageSide where
  | en
  | zhHant
  deriving Repr, DecidableEq, BEq

/-- Observed screening category explaining why the opposite language side did not pair. -/
inductive OtherSideReview where
  | titleIndicatesEnglishOnly
  | checkStatus
  | reusedXmlLabel
  deriving Repr, DecidableEq, BEq

/-- Automated stage in `scripts/coverage_index.py`'s `other_side` screen that
produced the category. Title cues short-circuit before `<section>` node
inspection; neither stage waives the manual checks described in
`docs/COVERAGE.md` (language, notes, status, and identifiers). -/
inductive ScreenStage where
  | editionTitleCue
  | oppositeSectionNode
  deriving Repr, DecidableEq, BEq

def allSides : List LanguageSide :=
  [.en, .zhHant]

def allReviews : List OtherSideReview :=
  [.titleIndicatesEnglishOnly, .checkStatus, .reusedXmlLabel]

def LanguageSide.toTag : LanguageSide → String
  | .en => "en"
  | .zhHant => "zh-Hant"

def LanguageSide.ofTag? : String → Option LanguageSide
  | "en" => some .en
  | "zh-Hant" => some .zhHant
  | _ => none

def OtherSideReview.toTag : OtherSideReview → String
  | .titleIndicatesEnglishOnly => "title_indicates_english_only"
  | .checkStatus => "check_status"
  | .reusedXmlLabel => "reused_xml_label"

def OtherSideReview.ofTag? : String → Option OtherSideReview
  | "title_indicates_english_only" => some .titleIndicatesEnglishOnly
  | "check_status" => some .checkStatus
  | "reused_xml_label" => some .reusedXmlLabel
  | _ => none

/-- Automated screen stage reached in `scripts/coverage_index.py`'s `other_side`
function, which matches chapter titles before inspecting `<section>` nodes. -/
def screenStage : OtherSideReview → ScreenStage
  | .titleIndicatesEnglishOnly => .editionTitleCue
  | .checkStatus => .oppositeSectionNode
  | .reusedXmlLabel => .oppositeSectionNode

/-- Whether `scripts/coverage_index.py` reached opposite-edition `<section>`
node inspection. Returning `false` means the edition-title cue matched first;
per `docs/COVERAGE.md`, one-sided rows still require checking language, notes,
status, and identifiers. -/
def inspectsOppositeNode (r : OtherSideReview) : Bool :=
  screenStage r == .oppositeSectionNode

structure UnpairedEntry where
  chapter : String
  sectionKey : String
  sidePassingScreen : LanguageSide
  position : Nat
  otherSideReview : OtherSideReview
  deriving Repr, DecidableEq, BEq

def entries : List UnpairedEntry := [
  ⟨"102A", "s46A", .zhHant, 283, .checkStatus⟩,
  ⟨"10B", "s1", .en, 3, .titleIndicatesEnglishOnly⟩,
  ⟨"10B", "s2", .en, 4, .titleIndicatesEnglishOnly⟩,
  ⟨"10C", "s1", .en, 3, .titleIndicatesEnglishOnly⟩,
  ⟨"10C", "s2", .en, 4, .titleIndicatesEnglishOnly⟩,
  ⟨"117", "s2A", .en, 73, .checkStatus⟩,
  ⟨"117", "s67", .en, 2509, .checkStatus⟩,
  ⟨"139B", "s5A", .en, 63, .reusedXmlLabel⟩,
  ⟨"155L", "s184", .en, 4886, .checkStatus⟩,
  ⟨"155L", "s185", .en, 4887, .checkStatus⟩,
  ⟨"155L", "s186", .en, 4888, .checkStatus⟩,
  ⟨"155L", "s187", .en, 4889, .checkStatus⟩,
  ⟨"155L", "s188", .en, 4890, .checkStatus⟩,
  ⟨"155L", "s189", .en, 4891, .checkStatus⟩,
  ⟨"155L", "s190", .en, 4892, .checkStatus⟩,
  ⟨"155L", "s191", .en, 4893, .checkStatus⟩,
  ⟨"155L", "s192", .en, 4894, .checkStatus⟩,
  ⟨"155L", "s193", .en, 4895, .checkStatus⟩,
  ⟨"155L", "s194", .en, 4896, .checkStatus⟩,
  ⟨"155L", "s283", .zhHant, 8014, .checkStatus⟩,
  ⟨"155L", "s346", .en, 8911, .checkStatus⟩,
  ⟨"155L", "s347", .en, 8912, .checkStatus⟩,
  ⟨"155L", "s348", .en, 8913, .checkStatus⟩,
  ⟨"155L", "s349", .en, 8914, .checkStatus⟩,
  ⟨"155L", "s350", .en, 8915, .checkStatus⟩,
  ⟨"155L", "s351", .en, 8917, .checkStatus⟩,
  ⟨"155L", "s352", .en, 8918, .checkStatus⟩,
  ⟨"155L", "s353", .en, 8919, .checkStatus⟩,
  ⟨"155L", "s70AAD", .en, 2808, .checkStatus⟩,
  ⟨"172A", "s168", .zhHant, 394, .checkStatus⟩,
  ⟨"359A", "s14", .zhHant, 72, .checkStatus⟩,
  ⟨"448C", "s1", .en, 3, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s10", .en, 139, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s100", .en, 1355, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s101", .en, 1362, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s102", .en, 1363, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s11", .en, 153, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s12", .en, 185, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s13", .en, 205, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s14", .en, 222, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s14A", .en, 232, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s15", .en, 237, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s16", .en, 248, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s17", .en, 254, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s18", .en, 256, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s19", .en, 281, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s2", .en, 6, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s20", .en, 335, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s20A", .en, 373, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s21", .en, 377, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s22", .en, 378, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s23", .en, 395, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s24", .en, 403, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s25", .en, 405, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s26", .en, 424, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s27", .en, 434, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s28", .en, 442, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s29", .en, 461, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s3", .en, 21, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s30", .en, 477, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s31", .en, 503, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s31A", .en, 516, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s32", .en, 524, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s33", .en, 535, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s33A", .en, 538, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s34", .en, 539, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s35", .en, 564, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s36", .en, 584, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s36A", .en, 591, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s36B", .en, 599, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s36C", .en, 605, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s36D", .en, 611, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s37", .en, 617, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s37A", .en, 637, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s38", .en, 641, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s39", .en, 651, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s4", .en, 32, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s40", .en, 668, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s41", .en, 687, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s42", .en, 704, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s43", .en, 710, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s44", .en, 725, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s45", .en, 736, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s46", .en, 740, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s47", .en, 766, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s48", .en, 767, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s49", .en, 768, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s5", .en, 71, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s50", .en, 776, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s51", .en, 779, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s52", .en, 780, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s53", .en, 782, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s54", .en, 793, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s55", .en, 806, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s56", .en, 809, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s57", .en, 816, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s58", .en, 820, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s59", .en, 823, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s6", .en, 78, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s60", .en, 841, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s61", .en, 842, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s62", .en, 847, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s63", .en, 852, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s64", .en, 863, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s64A", .en, 872, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s64B", .en, 879, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s65", .en, 880, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s66", .en, 901, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s67", .en, 916, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s68", .en, 920, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s68A", .en, 931, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s68B", .en, 938, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s69", .en, 939, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s7", .en, 82, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s70", .en, 956, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s71", .en, 967, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s72", .en, 990, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s73", .en, 991, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s74", .en, 1018, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s75", .en, 1026, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s76", .en, 1046, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s77", .en, 1051, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s78", .en, 1052, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s79", .en, 1053, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s7A", .en, 95, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s8", .en, 98, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s80", .en, 1059, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s81", .en, 1066, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s82", .en, 1069, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s82A", .en, 1088, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s82B", .en, 1090, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s82C", .en, 1104, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s82D", .en, 1108, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s83", .en, 1110, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s84", .en, 1111, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s85", .en, 1114, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s86", .en, 1124, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s87", .en, 1146, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s88", .en, 1154, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s89", .en, 1159, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s9", .en, 118, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s90", .en, 1160, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s91", .en, 1161, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s92", .en, 1168, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s93", .en, 1175, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s94", .en, 1176, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s95", .en, 1182, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s96", .en, 1183, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s97", .en, 1188, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s98", .en, 1199, .titleIndicatesEnglishOnly⟩,
  ⟨"448C", "s99", .en, 1352, .titleIndicatesEnglishOnly⟩,
  ⟨"448D", "s1", .en, 3, .titleIndicatesEnglishOnly⟩,
  ⟨"448D", "s2", .en, 4, .titleIndicatesEnglishOnly⟩,
  ⟨"448D", "s3", .en, 12, .titleIndicatesEnglishOnly⟩,
  ⟨"448D", "s4", .en, 13, .titleIndicatesEnglishOnly⟩,
  ⟨"448D", "s4A", .en, 22, .titleIndicatesEnglishOnly⟩,
  ⟨"448D", "s6", .en, 24, .titleIndicatesEnglishOnly⟩,
  ⟨"528B", "s1", .en, 3, .titleIndicatesEnglishOnly⟩,
  ⟨"528B", "s2", .en, 4, .titleIndicatesEnglishOnly⟩,
  ⟨"528B", "s3", .en, 7, .titleIndicatesEnglishOnly⟩,
  ⟨"528B", "s4", .en, 9, .titleIndicatesEnglishOnly⟩,
  ⟨"528B", "s5", .en, 12, .titleIndicatesEnglishOnly⟩,
  ⟨"528B", "s6", .en, 13, .titleIndicatesEnglishOnly⟩,
  ⟨"528B", "s7", .en, 25, .titleIndicatesEnglishOnly⟩,
  ⟨"528B", "s8", .en, 29, .titleIndicatesEnglishOnly⟩,
  ⟨"528B", "s9", .en, 30, .titleIndicatesEnglishOnly⟩,
  ⟨"586A", "s1", .zhHant, 4, .checkStatus⟩,
  ⟨"609", "s81", .en, 558, .checkStatus⟩,
  ⟨"622", "s403", .en, 4458, .reusedXmlLabel⟩]

def countBySide (s : LanguageSide) : Nat :=
  (entries.filter fun e => e.sidePassingScreen == s).length

def countByReview (r : OtherSideReview) : Nat :=
  (entries.filter fun e => e.otherSideReview == r).length

def countBySideAndReview (s : LanguageSide) (r : OtherSideReview) : Nat :=
  (entries.filter fun e => e.sidePassingScreen == s && e.otherSideReview == r).length

def forChapter (ch : String) : List UnpairedEntry :=
  entries.filter fun e => e.chapter == ch

def uniqueChapters : List String :=
  (entries.map UnpairedEntry.chapter).eraseDups

def reusedXmlLabelEntries : List UnpairedEntry :=
  entries.filter fun e => e.otherSideReview == .reusedXmlLabel

def enOnlyTitleEntries : List UnpairedEntry :=
  entries.filter fun e => e.otherSideReview == .titleIndicatesEnglishOnly

def statusCheckEntries : List UnpairedEntry :=
  entries.filter fun e => e.otherSideReview == .checkStatus

def zhHantEntries : List UnpairedEntry :=
  entries.filter fun e => e.sidePassingScreen == .zhHant

def oppositeNodeEntries : List UnpairedEntry :=
  entries.filter fun e => inspectsOppositeNode e.otherSideReview

def enOnlyTitleChapters : List String :=
  (enOnlyTitleEntries.map UnpairedEntry.chapter).eraseDups

def statusCheckChapters : List String :=
  (statusCheckEntries.map UnpairedEntry.chapter).eraseDups

def reusedXmlLabelChapters : List String :=
  (reusedXmlLabelEntries.map UnpairedEntry.chapter).eraseDups

theorem entries_length : entries.length = 169 := by
  decide +kernel

theorem entries_nodup :
    (entries.map fun e => (e.chapter, e.sectionKey)).Nodup := by
  decide +kernel

theorem positions_nodup :
    (entries.map fun e => (e.chapter, e.position)).Nodup := by
  decide +kernel

theorem unique_chapters_count : uniqueChapters.length = 14 := by
  decide +kernel

theorem side_counts :
    countBySide .en = 164 ∧
    countBySide .zhHant = 5 ∧
    countBySide .en + countBySide .zhHant = entries.length := by
  decide +kernel

theorem review_counts :
    countByReview .titleIndicatesEnglishOnly = 139 ∧
    countByReview .checkStatus = 28 ∧
    countByReview .reusedXmlLabel = 2 ∧
    countByReview .titleIndicatesEnglishOnly +
      countByReview .checkStatus +
      countByReview .reusedXmlLabel = entries.length := by
  decide +kernel

theorem side_review_crosstab :
    countBySideAndReview .en .titleIndicatesEnglishOnly = 139 ∧
    countBySideAndReview .en .checkStatus = 23 ∧
    countBySideAndReview .en .reusedXmlLabel = 2 ∧
    countBySideAndReview .zhHant .titleIndicatesEnglishOnly = 0 ∧
    countBySideAndReview .zhHant .checkStatus = 5 ∧
    countBySideAndReview .zhHant .reusedXmlLabel = 0 := by
  decide +kernel

theorem screen_stage_counts :
    enOnlyTitleEntries.length = 139 ∧
    oppositeNodeEntries.length = 30 ∧
    enOnlyTitleEntries.length + oppositeNodeEntries.length = entries.length := by
  decide +kernel

theorem reused_xml_label_witnesses :
    reusedXmlLabelEntries = [
      ⟨"139B", "s5A", .en, 63, .reusedXmlLabel⟩,
      ⟨"622", "s403", .en, 4458, .reusedXmlLabel⟩] := by
  decide +kernel

theorem zh_hant_witnesses :
    zhHantEntries = [
      ⟨"102A", "s46A", .zhHant, 283, .checkStatus⟩,
      ⟨"155L", "s283", .zhHant, 8014, .checkStatus⟩,
      ⟨"172A", "s168", .zhHant, 394, .checkStatus⟩,
      ⟨"359A", "s14", .zhHant, 72, .checkStatus⟩,
      ⟨"586A", "s1", .zhHant, 4, .checkStatus⟩] := by
  decide +kernel

theorem positions_positive : ∀ e ∈ entries, e.position > 0 := by
  decide +kernel

theorem chapter_and_section_nonempty :
    ∀ e ∈ entries, e.chapter.isEmpty = false ∧ e.sectionKey.isEmpty = false := by
  decide +kernel

theorem en_only_title_has_en_side :
    ∀ e ∈ entries,
      e.otherSideReview = .titleIndicatesEnglishOnly →
      e.sidePassingScreen = .en := by
  decide +kernel

theorem zh_hant_requires_status_check :
    ∀ e ∈ entries,
      e.sidePassingScreen = .zhHant →
      e.otherSideReview = .checkStatus := by
  decide +kernel

theorem en_only_title_chapters :
    enOnlyTitleChapters = ["10B", "10C", "448C", "448D", "528B"] ∧
    ["10B", "10C", "448C", "448D", "528B"].map (fun c => (forChapter c).length) =
      [2, 2, 120, 6, 9] ∧
    (∀ e ∈ entries,
      e.otherSideReview = .titleIndicatesEnglishOnly ↔
        e.chapter ∈ ["10B", "10C", "448C", "448D", "528B"]) := by
  decide +kernel

theorem status_check_chapters :
    statusCheckChapters = ["102A", "117", "155L", "172A", "359A", "586A", "609"] ∧
    statusCheckChapters.length = 7 := by
  decide +kernel

theorem review_chapter_partition :
    enOnlyTitleChapters.length = 5 ∧
    statusCheckChapters.length = 7 ∧
    reusedXmlLabelChapters.length = 2 ∧
    enOnlyTitleChapters.length +
      statusCheckChapters.length +
      reusedXmlLabelChapters.length = uniqueChapters.length ∧
    (∀ c ∈ enOnlyTitleChapters,
      c ∉ statusCheckChapters ∧ c ∉ reusedXmlLabelChapters) ∧
    (∀ c ∈ statusCheckChapters, c ∉ reusedXmlLabelChapters) ∧
    (∀ c ∈ uniqueChapters,
      c ∈ enOnlyTitleChapters ∨
      c ∈ statusCheckChapters ∨
      c ∈ reusedXmlLabelChapters) := by
  decide +kernel

/-- Neither language side is the sole side passing the structural screen,
nor is the asymmetry confined to one direction within Cap. 155L. -/
theorem side_passing_screen_not_uniform :
    ¬ ∃ side : LanguageSide, ∀ e ∈ entries, e.sidePassingScreen = side := by
  rintro ⟨side, h⟩
  have hm1 : ⟨"139B", "s5A", .en, 63, .reusedXmlLabel⟩ ∈ reusedXmlLabelEntries := by
    rw [reused_xml_label_witnesses]
    simp
  have hm2 : ⟨"155L", "s283", .zhHant, 8014, .checkStatus⟩ ∈ zhHantEntries := by
    rw [zh_hant_witnesses]
    simp
  have h1 : LanguageSide.en = side :=
    h ⟨"139B", "s5A", .en, 63, .reusedXmlLabel⟩ (List.mem_filter.mp hm1).1
  have h2 : LanguageSide.zhHant = side :=
    h ⟨"155L", "s283", .zhHant, 8014, .checkStatus⟩ (List.mem_filter.mp hm2).1
  have clash : LanguageSide.en = LanguageSide.zhHant := h1.trans h2.symm
  exact (by decide : LanguageSide.en ≠ LanguageSide.zhHant) clash

theorem cap155L_spans_both_sides :
    (forChapter "155L").length = 21 ∧
    ((forChapter "155L").filter fun e => e.sidePassingScreen == .en).length = 20 ∧
    ((forChapter "155L").filter fun e => e.sidePassingScreen == .zhHant).length = 1 := by
  decide +kernel

theorem tag_roundtrip_side (s : LanguageSide) :
    LanguageSide.ofTag? s.toTag = some s := by
  cases s <;> rfl

theorem tag_roundtrip_review (r : OtherSideReview) :
    OtherSideReview.ofTag? r.toTag = some r := by
  cases r <;> rfl

theorem screen_stage_partitions_review (r : OtherSideReview) :
    inspectsOppositeNode r = true ↔
      r = .checkStatus ∨ r = .reusedXmlLabel := by
  cases r <;> decide

end HKLaw.CoverageUnpaired
