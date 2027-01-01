import HKLaw.EditionData
import HKLaw.RegistryData

/-!
# Ten main-section label differences · 十宗主體條文編號集合差異

Formalises all `10` rows of `results/findings.tsv` with
`check = "different_main_sections"` from the 7 December 2026 HKeL release
(`a06088fd2679d2bf48262ac6`), matching `main_section_label_differences = 10`
and `grouped_review_items.different_main_sections = 10` in
`results/findings.json`.

每筆紀錄均直接連結至凍結的 `HKLaw.Registry.Snapshot` 目錄項與
`HKLaw.Current.Snapshot` 雙語文件摘要（不重複建立 `Edition` 或 `Document` 結構），
並依 `scripts/findings.py` 與 `scripts/scan.py` 的集合差規則（僅比較符合
`^s[0-9]+[A-Z]{0,5}$` 的主體 `section` 節點 `temporalId`）區分三類差異：

* `6` 宗僅英文含 `s0` 標記（`Cap. 112`、`155L`、`155Q`、`41`、`478`、`478J`）；
* `2` 宗僅中文含 `s0` 標記（`Cap. 123N`、`369BD`）；
* `2` 宗僅英文含完整主體條文集合（`Cap. 235`：`s1`–`s20`；`Cap. 315`：`s1`–`s4`）。

Screening caveats (篩查限制):
* `s0` is an omission-marker asymmetry across the two XML files, not proof of
  missing operative text or a legal defect (`legal_defect_count` in
  `results/findings.json` is `null`). Under Cap. 1 s. 10B, the English and
  Chinese texts of an Ordinance are equally authentic; an unmatched `s0`
  marker does not privilege either language.
* Equal total `section` counts do not imply equal `temporalId` label sets
  (`Cap. 478J` records `25` main-body sections in both languages yet carries an
  English-only `s0`).
* `Cap. 112` is `pencilMarked = some true` (`coverage.tsv`: `main_en = 0`,
  `main_tc = 0`, `paired_main = 0`).
* `Cap. 235` and `Cap. 315` are `NoLongerInEffect` (`status = .ceased`,
  `statusCode = some 12`, version `1997-07-01`), so they are excluded from
  `status_code = 1` cross-reference checks even though `different_main_sections`
  flags them.

Official bilingual texts (HKeL / 電子版香港法例；因各章節不在 `contribute/sample/`
內，本模組不引用任何法例原文):
* Cap. 41: https://www.elegislation.gov.hk/hk/cap41!en · https://www.elegislation.gov.hk/hk/cap41!zh-Hant-HK
* Cap. 112: https://www.elegislation.gov.hk/hk/cap112!en · https://www.elegislation.gov.hk/hk/cap112!zh-Hant-HK
* Cap. 123N: https://www.elegislation.gov.hk/hk/cap123N!en · https://www.elegislation.gov.hk/hk/cap123N!zh-Hant-HK
* Cap. 155L: https://www.elegislation.gov.hk/hk/cap155L!en · https://www.elegislation.gov.hk/hk/cap155L!zh-Hant-HK
* Cap. 155Q: https://www.elegislation.gov.hk/hk/cap155Q!en · https://www.elegislation.gov.hk/hk/cap155Q!zh-Hant-HK
* Cap. 235: https://www.elegislation.gov.hk/hk/cap235!en · https://www.elegislation.gov.hk/hk/cap235!zh-Hant-HK
* Cap. 315: https://www.elegislation.gov.hk/hk/cap315!en · https://www.elegislation.gov.hk/hk/cap315!zh-Hant-HK
* Cap. 369BD: https://www.elegislation.gov.hk/hk/cap369BD!en · https://www.elegislation.gov.hk/hk/cap369BD!zh-Hant-HK
* Cap. 478: https://www.elegislation.gov.hk/hk/cap478!en · https://www.elegislation.gov.hk/hk/cap478!zh-Hant-HK
* Cap. 478J: https://www.elegislation.gov.hk/hk/cap478J!en · https://www.elegislation.gov.hk/hk/cap478J!zh-Hant-HK
-/

namespace HKLaw.MainSectionDifferences

open HKLaw.Current

set_option maxRecDepth 4096
set_option maxHeartbeats 4000000

/-- Observed categories among the 10 `different_main_sections` rows. -/
inductive DiffKind where
  | enOnlyZeroMarker
  | zhOnlyZeroMarker
  | enOnlySectionSet
  deriving Repr, DecidableEq, BEq

def allDiffKinds : List DiffKind :=
  [.enOnlyZeroMarker, .zhOnlyZeroMarker, .enOnlySectionSet]

/-- Language side carrying an unmatched `s0` omission marker. -/
inductive ZeroMarkerSide where
  | english
  | chinese
  deriving Repr, DecidableEq, BEq

/-- Full fail-closed classification result for arbitrary EN-only / ZH-only
main-section `temporalId` difference lists and edition-pair screens. -/
inductive MainSectionClassification where
  | symmetric
  | enOnlyZeroMarker
  | zhOnlyZeroMarker
  | enOnlySectionSet (count : Nat)
  | zhOnlySectionSet (count : Nat)
  | excludedEnglishOnlyTitle
  | mixedOrOther
  | unresolved
  deriving Repr, DecidableEq, BEq

private def isDigitsThenUpTo5Upper (cs : List Char) : Bool :=
  let digits := cs.takeWhile Char.isDigit
  let tail := cs.dropWhile Char.isDigit
  !digits.isEmpty && tail.length ≤ 5 && tail.all Char.isUpper

/-- Matches the `SECTION` grammar (`^s[0-9]+[A-Z]{0,5}$`) in `scripts/scan.py`,
while rejecting multi-character `0`-headed tokens (`s00`, `s01`, `s0A`) and
retaining the single-digit omission marker `s0`. -/
def isValidSectionLabel (s : String) : Bool :=
  match s.toList with
  | ['s', '0'] => true
  | 's' :: '0' :: _ :: _ => false
  | 's' :: rest => isDigitsThenUpTo5Upper rest
  | _ => false

private def hasDuplicates : List String → Bool
  | [] => false
  | x :: xs => xs.contains x || hasDuplicates xs

private def isStrictlySortedLex : List String → Bool
  | [] => true
  | [_] => true
  | a :: b :: rest => decide (a < b) && isStrictlySortedLex (b :: rest)

/-- Fail-closed classifier for the `(en - zh, zh - en)` set-difference pair
emitted by `scripts/findings.py`. Missing (`none`), invalid (including
leading-zero multi-char tokens such as `s00`, `s01`, `s0A`), duplicate, or
overlapping inputs return `.unresolved` rather than collapsing silently. -/
def classifyMainSectionDiff (enOnly zhOnly : Option (List String)) :
    MainSectionClassification :=
  match enOnly, zhOnly with
  | none, _ => .unresolved
  | _, none => .unresolved
  | some en, some zh =>
      if !(en.all isValidSectionLabel) || !(zh.all isValidSectionLabel) ||
          hasDuplicates en || hasDuplicates zh ||
          en.any (fun x => zh.contains x) then
        .unresolved
      else
        match en, zh with
        | [], [] => .symmetric
        | ["s0"], [] => .enOnlyZeroMarker
        | [], ["s0"] => .zhOnlyZeroMarker
        | _ :: _, [] =>
            if en.contains "s0" then .mixedOrOther else .enOnlySectionSet en.length
        | [], _ :: _ =>
            if zh.contains "s0" then .mixedOrOther else .zhOnlySectionSet zh.length
        | _ :: _, _ :: _ => .mixedOrOther

/-- Fail-closed edition-pair screen mirroring `scripts/findings.py:97-98, 173`
(for example, English-only placeholder chapters such as `Cap. 448C`). Returns
`.unresolved` when `chapter` or `versionDate` differ or when
`englishOnlyPlaceholder` is unknown (`none`), and `.excludedEnglishOnlyTitle`
when `englishOnlyPlaceholder = some true`. -/
def classifyEditionPairDiff
    (enEdition tcEdition : Edition)
    (englishOnlyPlaceholder : Option Bool)
    (enOnly zhOnly : Option (List String)) :
    MainSectionClassification :=
  if enEdition.chapter != tcEdition.chapter ||
      enEdition.versionDate != tcEdition.versionDate then
    .unresolved
  else
    match englishOnlyPlaceholder with
    | none => .unresolved
    | some true => .excludedEnglishOnlyTitle
    | some false => classifyMainSectionDiff enOnly zhOnly

/-- One `different_main_sections` review row linked directly to frozen
`HKLaw.Registry.Snapshot` and `HKLaw.Current.Snapshot` entries plus the
paired coverage counts from `results/coverage.tsv`. -/
structure Row where
  edition : Edition
  enDoc : Document
  tcDoc : Document
  kind : DiffKind
  enOnlyLabels : List String
  zhOnlyLabels : List String
  mainEnCoverage : Nat
  mainTcCoverage : Nat
  pairedMain : Nat
  deriving Repr, DecidableEq

def Row.chapter (r : Row) : String := r.edition.chapter

def Row.isListed (r : Row) : Prop := r.edition ∈ Registry.Snapshot.catalogue

def Row.markerSide (r : Row) : Option ZeroMarkerSide :=
  match r.kind with
  | .enOnlyZeroMarker => some .english
  | .zhOnlyZeroMarker => some .chinese
  | .enOnlySectionSet => none

def Row.expectedClassification (r : Row) : MainSectionClassification :=
  match r.kind with
  | .enOnlyZeroMarker => .enOnlyZeroMarker
  | .zhOnlyZeroMarker => .zhOnlyZeroMarker
  | .enOnlySectionSet => .enOnlySectionSet r.enOnlyLabels.length

def cap112 : Row where
  edition := Registry.Snapshot.part014.rows[28]'(by decide)
  enDoc := Snapshot.block0014.rows[18]'(by decide)
  tcDoc := Snapshot.block0014.rows[19]'(by decide)
  kind := .enOnlyZeroMarker
  enOnlyLabels := ["s0"]
  zhOnlyLabels := []
  mainEnCoverage := 0
  mainTcCoverage := 0
  pairedMain := 0

def cap123N : Row where
  edition := Registry.Snapshot.part020.rows[22]'(by decide)
  enDoc := Snapshot.block0030.rows[10]'(by decide)
  tcDoc := Snapshot.block0030.rows[11]'(by decide)
  kind := .zhOnlyZeroMarker
  enOnlyLabels := []
  zhOnlyLabels := ["s0"]
  mainEnCoverage := 96
  mainTcCoverage := 96
  pairedMain := 96

def cap155L : Row where
  edition := Registry.Snapshot.part026.rows[21]'(by decide)
  enDoc := Snapshot.block0042.rows[28]'(by decide)
  tcDoc := Snapshot.block0042.rows[29]'(by decide)
  kind := .enOnlyZeroMarker
  enOnlyLabels := ["s0"]
  zhOnlyLabels := []
  mainEnCoverage := 595
  mainTcCoverage := 576
  pairedMain := 575

def cap155Q : Row where
  edition := Registry.Snapshot.part026.rows[26]'(by decide)
  enDoc := Snapshot.block0043.rows[6]'(by decide)
  tcDoc := Snapshot.block0043.rows[7]'(by decide)
  kind := .enOnlyZeroMarker
  enOnlyLabels := ["s0"]
  zhOnlyLabels := []
  mainEnCoverage := 86
  mainTcCoverage := 86
  pairedMain := 86

def cap235 : Row where
  edition := Registry.Snapshot.part036.rows[5]'(by decide)
  enDoc := Snapshot.block0063.rows[0]'(by decide)
  tcDoc := Snapshot.block0063.rows[1]'(by decide)
  kind := .enOnlySectionSet
  enOnlyLabels := [
    "s1", "s10", "s11", "s12", "s13", "s14", "s15", "s16", "s17", "s18",
    "s19", "s2", "s20", "s3", "s4", "s5", "s6", "s7", "s8", "s9"
  ]
  zhOnlyLabels := []
  mainEnCoverage := 0
  mainTcCoverage := 0
  pairedMain := 0

def cap315 : Row where
  edition := Registry.Snapshot.part046.rows[29]'(by decide)
  enDoc := Snapshot.block0087.rows[14]'(by decide)
  tcDoc := Snapshot.block0087.rows[15]'(by decide)
  kind := .enOnlySectionSet
  enOnlyLabels := ["s1", "s2", "s3", "s4"]
  zhOnlyLabels := []
  mainEnCoverage := 0
  mainTcCoverage := 0
  pairedMain := 0

def cap369BD : Row where
  edition := Registry.Snapshot.part057.rows[30]'(by decide)
  enDoc := Snapshot.block0109.rows[6]'(by decide)
  tcDoc := Snapshot.block0109.rows[7]'(by decide)
  kind := .zhOnlyZeroMarker
  enOnlyLabels := []
  zhOnlyLabels := ["s0"]
  mainEnCoverage := 75
  mainTcCoverage := 75
  pairedMain := 75

def cap41 : Row where
  edition := Registry.Snapshot.part005.rows[17]'(by decide)
  enDoc := Snapshot.block0120.rows[2]'(by decide)
  tcDoc := Snapshot.block0120.rows[3]'(by decide)
  kind := .enOnlyZeroMarker
  enOnlyLabels := ["s0"]
  zhOnlyLabels := []
  mainEnCoverage := 388
  mainTcCoverage := 388
  pairedMain := 388

def cap478 : Row where
  edition := Registry.Snapshot.part068.rows[14]'(by decide)
  enDoc := Snapshot.block0134.rows[12]'(by decide)
  tcDoc := Snapshot.block0134.rows[13]'(by decide)
  kind := .enOnlyZeroMarker
  enOnlyLabels := ["s0"]
  zhOnlyLabels := []
  mainEnCoverage := 157
  mainTcCoverage := 157
  pairedMain := 157

def cap478J : Row where
  edition := Registry.Snapshot.part068.rows[24]'(by decide)
  enDoc := Snapshot.block0135.rows[24]'(by decide)
  tcDoc := Snapshot.block0135.rows[25]'(by decide)
  kind := .enOnlyZeroMarker
  enOnlyLabels := ["s0"]
  zhOnlyLabels := []
  mainEnCoverage := 20
  mainTcCoverage := 20
  pairedMain := 20

/-- All 10 `different_main_sections` rows in `results/findings.tsv` order. -/
def rows : List Row := [
  cap112, cap123N, cap155L, cap155Q, cap235,
  cap315, cap369BD, cap41, cap478, cap478J
]

def zeroMarkerRows : List Row :=
  rows.filter fun r => r.kind == .enOnlyZeroMarker || r.kind == .zhOnlyZeroMarker

def sectionSetRows : List Row :=
  rows.filter fun r => r.kind == .enOnlySectionSet

def kindCount (k : DiffKind) : Nat :=
  (rows.filter fun r => r.kind == k).length

def findingsJsonCount : Nat := 10

/-- Matches `legal_defect_count: null` in `results/findings.json`. -/
def legalDefectCount : Option Nat := none

theorem rows_total_and_nodup :
    rows.length = findingsJsonCount ∧
    (rows.map Row.chapter).Nodup ∧
    allDiffKinds.map kindCount = [6, 2, 2] ∧
    (allDiffKinds.map kindCount).sum = findingsJsonCount := by
  decide +kernel

private theorem mem_catalogue_of_part {p : Registry.Part} {e : Edition}
    (hp : p ∈ Registry.Snapshot.parts) (he : e ∈ p.rows) :
    e ∈ Registry.Snapshot.catalogue := by
  unfold Registry.Snapshot.catalogue
  exact List.mem_flatMap.mpr ⟨p, hp, he⟩

/-- Every chapter in `rows` is listed verbatim in `HKLaw.Registry.Snapshot.catalogue`. -/
theorem all_rows_listed_in_registry :
    ∀ r ∈ rows, r.isListed := by
  intro r hr
  simp only [rows, List.mem_cons, List.not_mem_nil, or_false] at hr
  rcases hr with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · exact mem_catalogue_of_part (by simp [Registry.Snapshot.parts]) (List.getElem_mem ..)
  · exact mem_catalogue_of_part (by simp [Registry.Snapshot.parts]) (List.getElem_mem ..)
  · exact mem_catalogue_of_part (by simp [Registry.Snapshot.parts]) (List.getElem_mem ..)
  · exact mem_catalogue_of_part (by simp [Registry.Snapshot.parts]) (List.getElem_mem ..)
  · exact mem_catalogue_of_part (by simp [Registry.Snapshot.parts]) (List.getElem_mem ..)
  · exact mem_catalogue_of_part (by simp [Registry.Snapshot.parts]) (List.getElem_mem ..)
  · exact mem_catalogue_of_part (by simp [Registry.Snapshot.parts]) (List.getElem_mem ..)
  · exact mem_catalogue_of_part (by simp [Registry.Snapshot.parts]) (List.getElem_mem ..)
  · exact mem_catalogue_of_part (by simp [Registry.Snapshot.parts]) (List.getElem_mem ..)
  · exact mem_catalogue_of_part (by simp [Registry.Snapshot.parts]) (List.getElem_mem ..)

/-- Both bilingual `Document` snapshots on every row carry the exact same
`Edition` record as `Registry.Snapshot`, with matching language tags. -/
theorem document_metadata_aligned :
    rows.all (fun r =>
      r.enDoc.edition == r.edition &&
      r.tcDoc.edition == r.edition &&
      r.enDoc.language == .english &&
      r.tcDoc.language == .traditionalChinese) = true := by
  decide +kernel

/-- Instrument-kind split (`5` ordinances, `5` subsidiary legislation),
status-code split (`8` in-effect code `1`, `2` ceased code `12`), and the
single pencil-marked chapter (`Cap. 112`). -/
theorem status_and_pencil_profile :
    (rows.filter fun r => r.edition.kind == .ordinance).length = 5 ∧
    (rows.filter fun r => r.edition.kind == .subsidiary).length = 5 ∧
    (rows.filter fun r => r.edition.pencilMarked == some true).map Row.chapter = ["112"] ∧
    cap112.mainEnCoverage = 0 ∧
    cap112.mainTcCoverage = 0 ∧
    cap112.pairedMain = 0 ∧
    zeroMarkerRows.all (fun r =>
      r.edition.status == .inEffect && r.edition.statusCode == some 1) = true ∧
    sectionSetRows.all (fun r =>
      r.edition.status == .ceased &&
      r.edition.statusCode == some 12 &&
      r.edition.versionDate == "1997-07-01T00:00:00" &&
      r.tcDoc.mainBody.sections == 0 &&
      r.enDoc.mainBody.sections == r.enOnlyLabels.length &&
      r.pairedMain == 0) = true := by
  decide +kernel

/-- Exact `results/coverage.tsv` parity across all `10` rows
(`chapter`, `main_en`, `main_tc`, `paired_main`). -/
theorem coverage_tsv_exact_parity :
    rows.map (fun r => (r.chapter, r.mainEnCoverage, r.mainTcCoverage, r.pairedMain)) = [
      ("112", 0, 0, 0),
      ("123N", 96, 96, 96),
      ("155L", 595, 576, 575),
      ("155Q", 86, 86, 86),
      ("235", 0, 0, 0),
      ("315", 0, 0, 0),
      ("369BD", 75, 75, 75),
      ("41", 388, 388, 388),
      ("478", 157, 157, 157),
      ("478J", 20, 20, 20)
    ] := by
  decide +kernel

/-- Universal cross-snapshot coverage bounds against `EditionData`, plus
zeroed coverage for pencil-marked or non-code-`1` editions. -/
theorem coverage_bounds_and_gating :
    ∀ r ∈ rows,
      r.pairedMain ≤ r.mainEnCoverage ∧
      r.pairedMain ≤ r.mainTcCoverage ∧
      r.mainEnCoverage ≤ r.enDoc.mainBody.sections ∧
      r.mainTcCoverage ≤ r.tcDoc.mainBody.sections ∧
      ((r.edition.pencilMarked == some true || r.edition.statusCode != some 1) →
        r.mainEnCoverage = 0 ∧ r.mainTcCoverage = 0 ∧ r.pairedMain = 0) := by
  have h : rows.all (fun r =>
      decide (r.pairedMain ≤ r.mainEnCoverage) &&
      decide (r.pairedMain ≤ r.mainTcCoverage) &&
      decide (r.mainEnCoverage ≤ r.enDoc.mainBody.sections) &&
      decide (r.mainTcCoverage ≤ r.tcDoc.mainBody.sections) &&
      (!(r.edition.pencilMarked == some true || r.edition.statusCode != some 1) ||
        (r.mainEnCoverage == 0 && r.mainTcCoverage == 0 && r.pairedMain == 0))) = true := by
    decide +kernel
  intro r hr
  have hrow := List.all_eq_true.mp h r hr
  simp only [Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true', decide_eq_true_eq,
    beq_iff_eq] at hrow
  rcases hrow with ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩
  refine ⟨h1, h2, h3, h4, ?_⟩
  intro hgate
  rcases h5 with hfalse | hzero
  · simp [hfalse] at hgate
  · exact ⟨hzero.1.1, hzero.1.2, hzero.2⟩

/-- Exact pinned label lists for `Cap. 315` and `Cap. 235`, and strict
canonical lexicographic ordering on every row matching `scripts/findings.py:175`. -/
theorem section_labels_pinned_and_sorted :
    cap315.enOnlyLabels = ["s1", "s2", "s3", "s4"] ∧
    cap315.zhOnlyLabels = [] ∧
    cap235.enOnlyLabels.length = 20 ∧
    (List.range' 1 20).all (fun n => cap235.enOnlyLabels.contains s!"s{n}") = true ∧
    cap235.zhOnlyLabels = [] ∧
    rows.all (fun r =>
      isStrictlySortedLex r.enOnlyLabels && isStrictlySortedLex r.zhOnlyLabels) = true := by
  decide +kernel

/-- Neither language uniformly holds the extra `s0` omission marker:
`Cap. 112` has `s0` on the English side only, while `Cap. 123N` has `s0` on
the Traditional Chinese side only. Consistent with the equal authenticity of
both official language texts under Cap. 1 s. 10B, neither language uniformly
accounts for the unmatched `s0` XML marker. -/
theorem no_uniform_language_holds_extra_zero_marker :
    ¬ ∃ side : ZeroMarkerSide, ∀ r ∈ zeroMarkerRows, r.markerSide = some side := by
  rintro ⟨side, h⟩
  have hEn : some ZeroMarkerSide.english = some side :=
    h cap112 (by decide +kernel)
  have hZh : some ZeroMarkerSide.chinese = some side :=
    h cap123N (by decide +kernel)
  have clash : ZeroMarkerSide.english = ZeroMarkerSide.chinese :=
    Option.some.inj (hEn.trans hZh.symm)
  exact (by decide : ZeroMarkerSide.english ≠ ZeroMarkerSide.chinese) clash

/-- Omission-marker rows (`s0` on exactly one side) and multi-section gap rows
(`Cap. 235` with `20` sections, `Cap. 315` with `4` sections, neither containing
`s0`) are disjoint categories. -/
theorem zero_marker_distinct_from_section_sets :
    zeroMarkerRows.length = 8 ∧
    sectionSetRows.length = 2 ∧
    zeroMarkerRows.all (fun r =>
      (r.enOnlyLabels == ["s0"] && r.zhOnlyLabels == []) ||
      (r.enOnlyLabels == [] && r.zhOnlyLabels == ["s0"])) = true ∧
    sectionSetRows.all (fun r =>
      !r.enOnlyLabels.contains "s0" &&
      !r.zhOnlyLabels.contains "s0" &&
      r.enOnlyLabels.length ≥ 4) = true ∧
    sectionSetRows.map (fun r => (r.chapter, r.enOnlyLabels.length)) =
      [("235", 20), ("315", 4)] := by
  decide +kernel

/-- Equal main-body `section` counts do not guarantee equal `temporalId` sets:
`Cap. 478J` has `25` sections in both languages yet carries an English-only `s0`. -/
theorem equal_section_counts_do_not_imply_equal_label_sets :
    cap478J.enDoc.mainBody.sections = 25 ∧
    cap478J.tcDoc.mainBody.sections = 25 ∧
    cap478J.enOnlyLabels = ["s0"] ∧
    cap478J.zhOnlyLabels = [] := by
  decide +kernel

/-- Both multi-section gap rows (`Cap. 235`, `Cap. 315`) fail the
`status_code = 1` eligibility gate used by downstream cross-reference checks,
while all `8` `s0` rows pass it. -/
theorem section_set_rows_not_code1_eligible :
    sectionSetRows.all (fun r => r.edition.statusCode != some 1) = true ∧
    zeroMarkerRows.all (fun r => r.edition.statusCode == some 1) = true := by
  decide +kernel

/-- Every row matches both `classifyMainSectionDiff` and the fail-closed
edition-pair screen `classifyEditionPairDiff` under `r.enDoc.edition`,
`r.tcDoc.edition`, and `englishOnlyPlaceholder = some false`. -/
theorem all_rows_classify_consistently :
    rows.all (fun r =>
      classifyMainSectionDiff (some r.enOnlyLabels) (some r.zhOnlyLabels) ==
        r.expectedClassification &&
      classifyEditionPairDiff r.enDoc.edition r.tcDoc.edition (some false)
        (some r.enOnlyLabels) (some r.zhOnlyLabels) ==
        r.expectedClassification) = true := by
  decide +kernel

/-- Fail-closed boundary properties of `classifyMainSectionDiff`, including
symmetric ZH-side checks, leading-zero rejection, and delimiter/scope near-misses. -/
theorem classify_fail_closed :
    (∀ rhs, classifyMainSectionDiff none rhs = .unresolved) ∧
    (∀ lhs, classifyMainSectionDiff lhs none = .unresolved) ∧
    classifyMainSectionDiff (some []) (some []) = .symmetric ∧
    classifyMainSectionDiff (some ["s0"]) (some []) = .enOnlyZeroMarker ∧
    classifyMainSectionDiff (some []) (some ["s0"]) = .zhOnlyZeroMarker ∧
    classifyMainSectionDiff (some ["s0"]) (some ["s0"]) = .unresolved ∧
    classifyMainSectionDiff (some [""]) (some []) = .unresolved ∧
    classifyMainSectionDiff (some []) (some [""]) = .unresolved ∧
    classifyMainSectionDiff (some ["s1a"]) (some []) = .unresolved ∧
    classifyMainSectionDiff (some []) (some ["s1a"]) = .unresolved ∧
    classifyMainSectionDiff (some ["s1", "s1"]) (some []) = .unresolved ∧
    classifyMainSectionDiff (some []) (some ["s1", "s1"]) = .unresolved ∧
    classifyMainSectionDiff (some ["s0", "s1"]) (some []) = .mixedOrOther ∧
    classifyMainSectionDiff (some []) (some ["s0", "s1"]) = .mixedOrOther ∧
    classifyMainSectionDiff (some ["s1"]) (some ["s2"]) = .mixedOrOther ∧
    classifyMainSectionDiff (some []) (some ["s1", "s2"]) = .zhOnlySectionSet 2 ∧
    classifyMainSectionDiff (some ["s00"]) (some []) = .unresolved ∧
    classifyMainSectionDiff (some ["s01"]) (some []) = .unresolved ∧
    classifyMainSectionDiff (some ["s0A"]) (some []) = .unresolved ∧
    classifyMainSectionDiff (some []) (some ["s01"]) = .unresolved ∧
    classifyMainSectionDiff (some ["s1_1"]) (some []) = .unresolved ∧
    classifyMainSectionDiff (some ["s32A_1"]) (some []) = .unresolved ∧
    classifyMainSectionDiff (some ["sch1_s1"]) (some []) = .unresolved ∧
    classifyMainSectionDiff (some ["S1"]) (some []) = .unresolved ∧
    classifyMainSectionDiff (some ["32"]) (some []) = .unresolved ∧
    classifyMainSectionDiff (some ["s32"]) (some ["s32A"]) = .mixedOrOther ∧
    classifyMainSectionDiff (some ["s32A"]) (some ["s32A"]) = .unresolved := by
  refine ⟨fun _ => rfl, fun lhs => by cases lhs <;> rfl, ?_⟩
  decide

/-- Fail-closed boundary properties of `classifyEditionPairDiff` for chapter
mismatches, `versionDate` mismatches, and English-only placeholder flags. -/
theorem classify_edition_pair_fail_closed :
    classifyEditionPairDiff cap41.enDoc.edition cap41.tcDoc.edition (some true)
      (some ["s0"]) (some []) = .excludedEnglishOnlyTitle ∧
    classifyEditionPairDiff cap41.enDoc.edition cap41.tcDoc.edition none
      (some ["s0"]) (some []) = .unresolved ∧
    classifyEditionPairDiff cap41.enDoc.edition
      { cap41.tcDoc.edition with versionDate := "2020-01-01T00:00:00" }
      (some false) (some ["s0"]) (some []) = .unresolved ∧
    classifyEditionPairDiff cap41.enDoc.edition
      { cap41.tcDoc.edition with chapter := "42" }
      (some false) (some ["s0"]) (some []) = .unresolved ∧
    classifyEditionPairDiff cap41.enDoc.edition
      { cap41.tcDoc.edition with versionDate := "2020-01-01T00:00:00" }
      (some true) (some ["s0"]) (some []) = .unresolved := by
  decide

theorem non_member_cap1_absent :
    "1" ∉ rows.map Row.chapter := by
  decide +kernel

end HKLaw.MainSectionDifferences
