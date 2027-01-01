import HKLaw.EditionData
import HKLaw.SourceText

/-!
# Edition metadata contrasts · 版本中繼資料差異

See `REPORT.md` §1 and `results/findings.tsv` for the 78 field-level metadata
observations across 39 distinct `(chapter, language)` editions in the
7 December 2026 Hong Kong e-Legislation snapshot (`a06088fd2679d2bf48262ac6`).

Source credit · 資料來源：Hong Kong e-Legislation
(https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-current),
Department of Justice via DATA.GOV.HK. The Government of the Hong Kong Special
Administrative Region and relevant organisations retain intellectual property
rights in the data (https://data.gov.hk/en/terms-and-conditions). Independent
research; no official endorsement or legal advice.

In 37 editions the embedded XML `docNumber` and `identifier` disagree with the
authoritative catalogue chapter label after accounting for instrument naming.
Three editions carry a root XML language tag that differs from the listed
language, and one edition (`Cap. 372C`, `zh-Hant`) also carries a differing
`main_language` declaration (`en`). That same edition appears in all four
check sets. These observations concern only the downloaded release XML metadata
and do not by themselves alter any operative statutory text.
-/

namespace HKLaw.EditionMetadataAnomalies

/-- Kind of metadata contrast recorded in `results/findings.tsv`.
中繼資料差異類別。 -/
inductive MetadataCheck where
  | docNumber
  | identifier
  | mainLanguage
  | rootLanguage
  deriving Repr, DecidableEq, BEq

/-- One metadata-contrast row extracted verbatim from `results/findings.tsv`.
從 `results/findings.tsv` 擷取的單筆中繼資料差異記錄。 -/
structure MetadataRow where
  chapter : String
  language : String
  check : MetadataCheck
  observed : String
  comparison : String
  deriving Repr, DecidableEq

/-- All 78 metadata-contrast rows (`docNumber`: 37, `identifier`: 37,
`main_language`: 1, `root_language`: 3) across 39 distinct `(chapter, language)`
editions (`en`: 20, `zh-Hant`: 19) from `results/findings.tsv`
(release `a06088fd2679d2bf48262ac6`). -/
def rows : List MetadataRow := [
  ⟨"112CX", "en", .docNumber, "112DA", "112CX"⟩,
  ⟨"112CX", "en", .identifier, "/hk/cap112DA!en", "112CX"⟩,
  ⟨"112CX", "zh-Hant", .docNumber, "112DA", "112CX"⟩,
  ⟨"112CX", "zh-Hant", .identifier, "/hk/cap112DA!zh-Hant-HK", "112CX"⟩,
  ⟨"112CY", "en", .docNumber, "112DB", "112CY"⟩,
  ⟨"112CY", "en", .identifier, "/hk/cap112DB!en", "112CY"⟩,
  ⟨"112CY", "zh-Hant", .docNumber, "112DB", "112CY"⟩,
  ⟨"112CY", "zh-Hant", .identifier, "/hk/cap112DB!zh-Hant-HK", "112CY"⟩,
  ⟨"112CZ", "en", .docNumber, "112DC", "112CZ"⟩,
  ⟨"112CZ", "en", .identifier, "/hk/cap112DC!en", "112CZ"⟩,
  ⟨"112CZ", "zh-Hant", .docNumber, "112DC", "112CZ"⟩,
  ⟨"112CZ", "zh-Hant", .identifier, "/hk/cap112DC!zh-Hant-HK", "112CZ"⟩,
  ⟨"372C", "en", .docNumber, "47C", "372C"⟩,
  ⟨"372C", "en", .identifier, "/hk/cap47C!en", "372C"⟩,
  ⟨"372C", "zh-Hant", .docNumber, "47C", "372C"⟩,
  ⟨"372C", "zh-Hant", .identifier, "/hk/cap47C!en", "372C"⟩,
  ⟨"372C", "zh-Hant", .mainLanguage, "en", "zh-Hant"⟩,
  ⟨"372C", "zh-Hant", .rootLanguage, "en", "zh-Hant"⟩,
  ⟨"537CJ", "en", .docNumber, "537CK", "537CJ"⟩,
  ⟨"537CJ", "en", .identifier, "/hk/cap537CK!en", "537CJ"⟩,
  ⟨"588B", "zh-Hant", .docNumber, "91", "588B"⟩,
  ⟨"588B", "zh-Hant", .identifier, "/hk/cap91!zh-Hant-HK", "588B"⟩,
  ⟨"61I", "en", .docNumber, "61H", "61I"⟩,
  ⟨"61I", "en", .identifier, "/hk/cap61H!en", "61I"⟩,
  ⟨"61I", "zh-Hant", .docNumber, "61H", "61I"⟩,
  ⟨"61I", "zh-Hant", .identifier, "/hk/cap61H!zh-Hant-HK", "61I"⟩,
  ⟨"626", "en", .docNumber, "397", "626"⟩,
  ⟨"626", "en", .identifier, "/hk/cap397!en", "626"⟩,
  ⟨"626", "zh-Hant", .docNumber, "397", "626"⟩,
  ⟨"626", "zh-Hant", .identifier, "/hk/cap397!zh-Hant-HK", "626"⟩,
  ⟨"627", "en", .docNumber, "115B", "627"⟩,
  ⟨"627", "en", .identifier, "/hk/cap115B!en", "627"⟩,
  ⟨"627", "zh-Hant", .docNumber, "115B", "627"⟩,
  ⟨"627", "zh-Hant", .identifier, "/hk/cap115B!zh-Hant-HK", "627"⟩,
  ⟨"628", "en", .docNumber, "155L", "628"⟩,
  ⟨"628", "en", .identifier, "/hk/cap155L!en", "628"⟩,
  ⟨"628", "zh-Hant", .docNumber, "155L", "628"⟩,
  ⟨"628", "zh-Hant", .identifier, "/hk/cap155L!zh-Hant-HK", "628"⟩,
  ⟨"633", "en", .docNumber, "459A", "633"⟩,
  ⟨"633", "en", .identifier, "/hk/cap459A!en", "633"⟩,
  ⟨"633", "zh-Hant", .docNumber, "459A", "633"⟩,
  ⟨"633", "zh-Hant", .identifier, "/hk/cap459A!zh-Hant-HK", "633"⟩,
  ⟨"633D", "en", .docNumber, "633C", "633D"⟩,
  ⟨"633D", "en", .identifier, "/hk/cap633C!en", "633D"⟩,
  ⟨"633D", "zh-Hant", .docNumber, "633C", "633D"⟩,
  ⟨"633D", "zh-Hant", .identifier, "/hk/cap633C!zh-Hant-HK", "633D"⟩,
  ⟨"634", "en", .docNumber, "218G", "634"⟩,
  ⟨"634", "en", .identifier, "/hk/cap218G!en", "634"⟩,
  ⟨"634", "zh-Hant", .docNumber, "218G", "634"⟩,
  ⟨"634", "zh-Hant", .identifier, "/hk/cap218G!zh-Hant-HK", "634"⟩,
  ⟨"640", "en", .docNumber, "442", "640"⟩,
  ⟨"640", "en", .identifier, "/hk/cap442!en", "640"⟩,
  ⟨"640", "zh-Hant", .docNumber, "442", "640"⟩,
  ⟨"640", "zh-Hant", .identifier, "/hk/cap442!zh-Hant-HK", "640"⟩,
  ⟨"642", "en", .docNumber, "A604", "642"⟩,
  ⟨"642", "en", .identifier, "/hk/capA604!en", "642"⟩,
  ⟨"642", "zh-Hant", .docNumber, "A604", "642"⟩,
  ⟨"642", "zh-Hant", .identifier, "/hk/capA604!zh-Hant-HK", "642"⟩,
  ⟨"643", "en", .docNumber, "A603", "643"⟩,
  ⟨"643", "en", .identifier, "/hk/capA603!en", "643"⟩,
  ⟨"643", "zh-Hant", .docNumber, "A603", "643"⟩,
  ⟨"643", "zh-Hant", .identifier, "/hk/capA603!zh-Hant-HK", "643"⟩,
  ⟨"647", "en", .docNumber, "240A", "647"⟩,
  ⟨"647", "en", .identifier, "/hk/cap240A!en", "647"⟩,
  ⟨"647", "zh-Hant", .docNumber, "240A", "647"⟩,
  ⟨"647", "zh-Hant", .identifier, "/hk/cap240A!zh-Hant-HK", "647"⟩,
  ⟨"656", "en", .docNumber, "155", "656"⟩,
  ⟨"656", "en", .identifier, "/hk/cap155!en", "656"⟩,
  ⟨"656", "zh-Hant", .docNumber, "155", "656"⟩,
  ⟨"656", "zh-Hant", .identifier, "/hk/cap155!zh-Hant-HK", "656"⟩,
  ⟨"A106", "zh-Hant", .rootLanguage, "en", "zh-Hant"⟩,
  ⟨"A302", "en", .docNumber, "A406", "A302"⟩,
  ⟨"A302", "en", .identifier, "/hk/capA406!en", "A302"⟩,
  ⟨"A305", "en", .docNumber, "4127", "A305"⟩,
  ⟨"A305", "en", .identifier, "/hk/cap4127!en", "A305"⟩,
  ⟨"A305", "zh-Hant", .docNumber, "4127", "A305"⟩,
  ⟨"A305", "zh-Hant", .identifier, "/hk/cap4127!zh-Hant-HK", "A305"⟩,
  ⟨"A7", "en", .rootLanguage, "zh-Hant-HK", "en"⟩
]

/-- Rows filtered by metadata check kind. 按差異類別篩選。 -/
def rowsOf (chk : MetadataCheck) : List MetadataRow :=
  rows.filter fun r => r.check == chk

/-- Rows filtered by edition language code and check kind.
按版本語言及差異類別篩選。 -/
def rowsOfLangCheck (lang : String) (chk : MetadataCheck) : List MetadataRow :=
  rows.filter fun r => r.language == lang && r.check == chk

/-- Distinct `(chapter, language)` document pairs appearing in `rows`.
出現於 `rows` 的不重複 `(chapter, language)` 版本。 -/
def distinctDocs : List (String × String) :=
  rows.foldl (fun acc r =>
    let pair := (r.chapter, r.language)
    if pair ∈ acc then acc else acc ++ [pair]) []

/-- Distinct `(chapter, language)` editions recorded under a given check.
指定檢查類別下的不重複版本。 -/
def docsOf (chk : MetadataCheck) : List (String × String) :=
  (rowsOf chk).foldl (fun acc r =>
    let pair := (r.chapter, r.language)
    if pair ∈ acc then acc else acc ++ [pair]) []

/-- Distinct `(chapter, language)` editions recorded for a given language code.
指定語言的不重複版本。 -/
def docsOfLanguage (lang : String) : List (String × String) :=
  distinctDocs.filter fun pair => pair.2 == lang

/-- Editions appearing in both `docNumber` and `rootLanguage` contrasts.
同時出現於 `docNumber` 及 `rootLanguage` 差異集合的版本。 -/
def bothDocNumberAndRootLanguage : List (String × String) :=
  (docsOf .docNumber).filter fun pair => pair ∈ docsOf .rootLanguage

/-- Distinct embedded XML `docNumber` strings observed across `docNumber` rows. -/
def docNumberObserved : List String :=
  (rowsOf .docNumber).foldl (fun acc r =>
    if r.observed ∈ acc then acc else acc ++ [r.observed]) []

/-- The 4 embedded XML `docNumber` strings from `docNumber` contrast rows that
do not appear as catalogue chapters in `HKLaw.Current.Snapshot.blocks`. -/
def unlistedObservedDocNumbers : List String :=
  ["4127", "A406", "A603", "A604"]

/-- The 16 embedded XML `docNumber` strings from `docNumber` contrast rows that
do appear as catalogue chapters in `HKLaw.Current.Snapshot.blocks`. -/
def listedObservedDocNumbers : List String :=
  docNumberObserved.filter fun c => c ∉ unlistedObservedDocNumbers

/-- Convert `SourceText.Language` to the language code in `results/findings.tsv`. -/
def languageCode : SourceText.Language → String
  | .english => "en"
  | .traditionalChinese => "zh-Hant"

/-- Whether `chapter` has at least one edition row in
`HKLaw.Current.Snapshot.blocks`. -/
def isListedInSnapshot (chapter : String) : Bool :=
  HKLaw.Current.Snapshot.blocks.any fun b =>
    b.rows.any fun d => d.edition.chapter == chapter

/-- Whether `chapter` has any `.docNumber` contrast row in `rows`. -/
def hasDocNumberContrast (chapter : String) : Bool :=
  rows.any fun r => r.check == .docNumber && r.chapter == chapter

/-- Whether `chapter` is listed in `HKLaw.Current.Snapshot.blocks` and has no
`.docNumber` contrast row in `rows`. -/
def isListedWithoutDocNumberContrast (chapter : String) : Bool :=
  isListedInSnapshot chapter && !hasDocNumberContrast chapter

/-- Whether `(chapter, lang)` has any recorded metadata contrast in `rows`. -/
def hasContrast (chapter : String) (lang : SourceText.Language) : Bool :=
  let code := languageCode lang
  rows.any fun r => r.chapter == chapter && r.language == code

/-- Whether `chapter` appears as the observed embedded XML `docNumber` of any
`.docNumber` contrast row across all languages (a collision target such as
`Cap. 61H` from `Cap. 61I`). -/
def isObservedDocNumberCollision (chapter : String) : Bool :=
  rows.any fun r => r.check == .docNumber && r.observed == chapter

/-- Summary counts matching `REPORT.md` §1, `results/findings.tsv`, and
`results/findings.json`.
總數驗證：共 78 筆不重複記錄（`docNumber` 37、`identifier` 37、
`mainLanguage` 1、`rootLanguage` 3），涉及 39 個不重複 `(chapter, language)`
版本（英文 20、繁體中文 19），且 `docNumber` 與 `identifier` 涵蓋完全相同的版本集合。 -/
theorem metadata_totals :
    rows.length = 78 ∧
    rows.Nodup ∧
    (rowsOf .docNumber).length = 37 ∧
    (rowsOf .identifier).length = 37 ∧
    (rowsOf .mainLanguage).length = 1 ∧
    (rowsOf .rootLanguage).length = 3 ∧
    distinctDocs.length = 39 ∧
    (docsOfLanguage "en").length = 20 ∧
    (docsOfLanguage "zh-Hant").length = 19 ∧
    bothDocNumberAndRootLanguage.length = 1 ∧
    docsOf .docNumber = docsOf .identifier := by
  decide +kernel

/-- Per-language per-check counts matching `results/findings.json`.
按語言及檢查類別核對 `results/findings.json` 統計。 -/
theorem per_language_check_counts :
    (rowsOfLangCheck "en" .docNumber).length = 19 ∧
    (rowsOfLangCheck "en" .identifier).length = 19 ∧
    (rowsOfLangCheck "en" .mainLanguage).length = 0 ∧
    (rowsOfLangCheck "en" .rootLanguage).length = 1 ∧
    (rowsOfLangCheck "zh-Hant" .docNumber).length = 18 ∧
    (rowsOfLangCheck "zh-Hant" .identifier).length = 18 ∧
    (rowsOfLangCheck "zh-Hant" .mainLanguage).length = 1 ∧
    (rowsOfLangCheck "zh-Hant" .rootLanguage).length = 2 := by
  decide +kernel

/-- Witness matching `REPORT.md` §1: both English and Traditional Chinese
editions of `Cap. 61I` carry `61H` internally in `docNumber` and `identifier`.
見 `REPORT.md` §1：第 61I 章中英文本內部均載有 `61H`。 -/
theorem cap61I_carries_61H_internally :
    (⟨"61I", "en", .docNumber, "61H", "61I"⟩ ∈ rows) ∧
    (⟨"61I", "en", .identifier, "/hk/cap61H!en", "61I"⟩ ∈ rows) ∧
    (⟨"61I", "zh-Hant", .docNumber, "61H", "61I"⟩ ∈ rows) ∧
    (⟨"61I", "zh-Hant", .identifier, "/hk/cap61H!zh-Hant-HK", "61I"⟩ ∈ rows) := by
  decide +kernel

/-- Witness: both English and Traditional Chinese editions of `Cap. 112CX`
carry `112DA` internally in `docNumber` and `identifier`.
見 `results/findings.tsv`：第 112CX 章中英文本內部均載有 `112DA`。 -/
theorem cap112CX_carries_112DA :
    (⟨"112CX", "en", .docNumber, "112DA", "112CX"⟩ ∈ rows) ∧
    (⟨"112CX", "en", .identifier, "/hk/cap112DA!en", "112CX"⟩ ∈ rows) ∧
    (⟨"112CX", "zh-Hant", .docNumber, "112DA", "112CX"⟩ ∈ rows) ∧
    (⟨"112CX", "zh-Hant", .identifier, "/hk/cap112DA!zh-Hant-HK", "112CX"⟩ ∈ rows) := by
  decide +kernel

/-- Witness: `Cap. 372C` (`zh-Hant`) is the single edition appearing in all
four contrast sets (`docNumber`, `identifier`, `mainLanguage`, and
`rootLanguage`). -/
theorem cap372C_zh_quad_contrast :
    bothDocNumberAndRootLanguage = [("372C", "zh-Hant")] ∧
    docsOf .mainLanguage = [("372C", "zh-Hant")] ∧
    (⟨"372C", "zh-Hant", .docNumber, "47C", "372C"⟩ ∈ rows) ∧
    (⟨"372C", "zh-Hant", .identifier, "/hk/cap47C!en", "372C"⟩ ∈ rows) ∧
    (⟨"372C", "zh-Hant", .mainLanguage, "en", "zh-Hant"⟩ ∈ rows) ∧
    (⟨"372C", "zh-Hant", .rootLanguage, "en", "zh-Hant"⟩ ∈ rows) := by
  decide +kernel

/-- Every `docNumber` contrast row has an embedded value strictly different
from the authoritative catalogue chapter label. -/
theorem doc_number_observed_ne_comparison :
    ∀ r ∈ rows, r.check = .docNumber → r.observed ≠ r.comparison := by
  decide +kernel

/-- Membership in any block of `HKLaw.Current.Snapshot.blocks` witnesses
catalogue listing without scanning all 199 blocks. -/
theorem mem_snapshot_block_listed {b : HKLaw.Current.Block}
    (hb : b ∈ HKLaw.Current.Snapshot.blocks) {d : HKLaw.Current.Document}
    (hd : d ∈ b.rows) : isListedInSnapshot d.edition.chapter = true := by
  unfold isListedInSnapshot
  rw [List.any_eq_true]
  refine ⟨b, hb, ?_⟩
  rw [List.any_eq_true]
  exact ⟨d, hd, by simp⟩

/-- Both `Cap. 61H` and `Cap. 61I` appear as distinct catalogue chapters in
`HKLaw.Current.Snapshot.block0182`, while `Cap. 61H` has no `.docNumber`
contrast row and `Cap. 61I` embeds `"61H"`. -/
theorem cap61H_and_cap61I_catalogue_collision :
    isListedInSnapshot "61H" = true ∧
    isListedInSnapshot "61I" = true ∧
    hasDocNumberContrast "61H" = false ∧
    hasDocNumberContrast "61I" = true ∧
    (⟨"61I", "en", .docNumber, "61H", "61I"⟩ ∈ rows) ∧
    (⟨"61I", "zh-Hant", .docNumber, "61H", "61I"⟩ ∈ rows) := by
  have hb : HKLaw.Current.Snapshot.block0182 ∈ HKLaw.Current.Snapshot.blocks := by
    unfold HKLaw.Current.Snapshot.blocks
    repeat (first | exact List.Mem.head _ | apply List.Mem.tail)
  have h61H_doc : ∃ d ∈ HKLaw.Current.Snapshot.block0182.rows, d.edition.chapter = "61H" := by
    decide +kernel
  have h61I_doc : ∃ d ∈ HKLaw.Current.Snapshot.block0182.rows, d.edition.chapter = "61I" := by
    decide +kernel
  rcases h61H_doc with ⟨dH, hdH, hcH⟩
  rcases h61I_doc with ⟨dI, hdI, hcI⟩
  have h61H_listed : isListedInSnapshot "61H" = true := by
    rw [← hcH]; exact mem_snapshot_block_listed hb hdH
  have h61I_listed : isListedInSnapshot "61I" = true := by
    rw [← hcI]; exact mem_snapshot_block_listed hb hdI
  refine ⟨h61H_listed, h61I_listed, ?_, ?_, ?_, ?_⟩ <;> decide +kernel

/-- Partition of the 20 distinct embedded `docNumber` strings: 16 are listed
catalogue chapters in `HKLaw.Current.Snapshot.blocks` without `.docNumber`
contrast, and 4 (`"4127"`, `"A406"`, `"A603"`, `"A604"`) are excluded as
unlisted in `HKLaw.Current.Snapshot.blocks`. -/
theorem observed_doc_number_partition :
    docNumberObserved.length = 20 ∧
    listedObservedDocNumbers.length = 16 ∧
    unlistedObservedDocNumbers.length = 4 ∧
    (∀ c ∈ listedObservedDocNumbers, isListedInSnapshot c = true ∧ hasDocNumberContrast c = false) ∧
    (∀ c ∈ unlistedObservedDocNumbers, isListedInSnapshot c = false) := by
  decide +kernel

/-- Impossibility proof · 不可能定理: no function inspecting only the embedded
XML `docNumber` string can map every observed `docNumber` to the authoritative
catalogue chapter label while preserving listed catalogue chapters that lack a
`.docNumber` contrast (such as `Cap. 61H`, which shares embedded `"61H"` with
`Cap. 61I` in `HKLaw.Current.Snapshot.block0182`). -/
theorem embedded_doc_number_cannot_identify_chapter :
    ¬ ∃ resolve : String → String,
      (∀ r ∈ rows, r.check = .docNumber → resolve r.observed = r.comparison) ∧
      (∀ c, isListedWithoutDocNumberContrast c = true → resolve c = c) := by
  rintro ⟨resolve, hrows, hself⟩
  have hcoll := cap61H_and_cap61I_catalogue_collision
  have hclean : isListedWithoutDocNumberContrast "61H" = true := by
    simp [isListedWithoutDocNumberContrast, hcoll.1, hcoll.2.2.1]
  have h1 : resolve "61H" = "61I" := hrows _ hcoll.2.2.2.2.1 rfl
  have h2 : resolve "61H" = "61H" := hself "61H" hclean
  have hcontra : ("61I" : String) = "61H" := h1.symm.trans h2
  exact (by decide : ("61I" : String) ≠ "61H") hcontra

/-- Verified edition key confirmed against `HKLaw.Current.Snapshot.blocks`. -/
structure EditionJoinKey where
  chapter : String
  language : SourceText.Language
  versionDate : String
  digest : SourceText.Fingerprint
  deriving Repr, DecidableEq

/-- Whether an exact `(chapter, lang, versionDate, digest)` edition row exists
in `HKLaw.Current.Snapshot.blocks`. -/
def isExactEditionInSnapshot
    (chapter : String) (lang : SourceText.Language)
    (versionDate : String) (digest : SourceText.Fingerprint) : Bool :=
  HKLaw.Current.Snapshot.blocks.any fun b =>
    b.rows.any fun d =>
      d.edition.chapter == chapter &&
      d.language == lang &&
      d.edition.versionDate == versionDate &&
      d.digest == digest

/-- Any exact edition match in `HKLaw.Current.Snapshot.blocks` entails chapter
listing in `isListedInSnapshot`. -/
theorem exact_edition_implies_listed
    {chapter : String} {lang : SourceText.Language}
    {versionDate : String} {digest : SourceText.Fingerprint}
    (h : isExactEditionInSnapshot chapter lang versionDate digest = true) :
    isListedInSnapshot chapter = true := by
  unfold isExactEditionInSnapshot at h
  rcases List.any_eq_true.mp h with ⟨b, hb, hrow⟩
  rcases List.any_eq_true.mp hrow with ⟨d, hd, hfields⟩
  simp only [Bool.and_eq_true, beq_iff_eq] at hfields
  rw [← hfields.1.1.1]
  exact mem_snapshot_block_listed hb hd

/-- Gate for edition-level database joins · 版本資料庫連結閘門.
Accepts a join on `(catalogueChapter, lang, versionDate, digest)` only when:
1. the edition is confirmed against the authoritative catalogue
   (`catalogueConfirmed = true`) and matches an exact `(chapter, language,
   versionDate, digest)` document in `HKLaw.Current.Snapshot.blocks`;
2. the embedded XML language declarations agree with `lang`
   (`embeddedLangOk = true`);
3. the embedded XML `docNumber` equals `catalogueChapter`; and
4. neither `(catalogueChapter, lang)` has a recorded metadata contrast nor is
   `catalogueChapter` an observed embedded `docNumber` collision target in any
   language (such as `Cap. 61H` from `Cap. 61I`), unless
   `contrastResolved = true`. -/
def editionJoinGate
    (catalogueChapter : String)
    (lang : SourceText.Language)
    (versionDate : String)
    (digest : SourceText.Fingerprint)
    (embeddedDocNumber : String)
    (embeddedLangOk catalogueConfirmed contrastResolved : Bool) :
    Option EditionJoinKey :=
  if !catalogueConfirmed ||
     !isExactEditionInSnapshot catalogueChapter lang versionDate digest then none
  else if !embeddedLangOk then none
  else if embeddedDocNumber != catalogueChapter then none
  else if (hasContrast catalogueChapter lang ||
           isObservedDocNumberCollision catalogueChapter) && !contrastResolved then none
  else some ⟨catalogueChapter, lang, versionDate, digest⟩

/-- Without authoritative catalogue confirmation, `editionJoinGate` blocks all
database joins. -/
theorem edition_join_gate_unconfirmed
    (catalogueChapter : String) (lang : SourceText.Language)
    (versionDate : String) (digest : SourceText.Fingerprint)
    (embeddedDocNumber : String) (embeddedLangOk contrastResolved : Bool) :
    editionJoinGate catalogueChapter lang versionDate digest embeddedDocNumber
      embeddedLangOk false contrastResolved = none := by
  simp [editionJoinGate]

/-- Any version date or SHA-256 digest mismatch against the snapshot record for
`(catalogueChapter, lang)` is blocked by `editionJoinGate`. -/
theorem edition_join_gate_version_or_digest_mismatch
    (catalogueChapter : String) (lang : SourceText.Language)
    (versionDate : String) (digest : SourceText.Fingerprint)
    (embeddedDocNumber : String)
    (embeddedLangOk catalogueConfirmed contrastResolved : Bool)
    (h : isExactEditionInSnapshot catalogueChapter lang versionDate digest = false) :
    editionJoinGate catalogueChapter lang versionDate digest embeddedDocNumber
      embeddedLangOk catalogueConfirmed contrastResolved = none := by
  simp [editionJoinGate, h]

/-- A chapter absent from `HKLaw.Current.Snapshot.blocks` is blocked by
`editionJoinGate` regardless of version, digest, confirmation, language,
`docNumber`, or review flags. -/
theorem edition_join_gate_unlisted
    (catalogueChapter : String) (lang : SourceText.Language)
    (versionDate : String) (digest : SourceText.Fingerprint)
    (embeddedDocNumber : String)
    (embeddedLangOk catalogueConfirmed contrastResolved : Bool)
    (h : isListedInSnapshot catalogueChapter = false) :
    editionJoinGate catalogueChapter lang versionDate digest embeddedDocNumber
      embeddedLangOk catalogueConfirmed contrastResolved = none := by
  have hexact : isExactEditionInSnapshot catalogueChapter lang versionDate digest = false := by
    cases hx : isExactEditionInSnapshot catalogueChapter lang versionDate digest with
    | false => rfl
    | true =>
      have hl := exact_edition_implies_listed hx
      rw [h] at hl
      cases hl
  exact edition_join_gate_version_or_digest_mismatch catalogueChapter lang versionDate digest
    embeddedDocNumber embeddedLangOk catalogueConfirmed contrastResolved hexact

/-- When embedded language declarations do not match `lang`, `editionJoinGate`
blocks the join. -/
theorem edition_join_gate_bad_language
    (catalogueChapter : String) (lang : SourceText.Language)
    (versionDate : String) (digest : SourceText.Fingerprint)
    (embeddedDocNumber : String) (catalogueConfirmed contrastResolved : Bool) :
    editionJoinGate catalogueChapter lang versionDate digest embeddedDocNumber
      false catalogueConfirmed contrastResolved = none := by
  cases catalogueConfirmed <;>
    cases isExactEditionInSnapshot catalogueChapter lang versionDate digest <;>
    simp [editionJoinGate]

/-- When the embedded `docNumber` disagrees with `catalogueChapter`,
`editionJoinGate` blocks the join regardless of `contrastResolved`. -/
theorem edition_join_gate_doc_number_mismatch
    (catalogueChapter : String) (lang : SourceText.Language)
    (versionDate : String) (digest : SourceText.Fingerprint)
    (embeddedDocNumber : String)
    (embeddedLangOk catalogueConfirmed contrastResolved : Bool)
    (h : embeddedDocNumber ≠ catalogueChapter) :
    editionJoinGate catalogueChapter lang versionDate digest embeddedDocNumber
      embeddedLangOk catalogueConfirmed contrastResolved = none := by
  cases catalogueConfirmed <;>
    cases isExactEditionInSnapshot catalogueChapter lang versionDate digest <;>
    cases embeddedLangOk <;> simp [editionJoinGate, h]

/-- An edition with a recorded metadata contrast is blocked unless the contrast
has been explicitly resolved. -/
theorem edition_join_gate_unreviewed_contrast
    (catalogueChapter : String) (lang : SourceText.Language)
    (versionDate : String) (digest : SourceText.Fingerprint)
    (embeddedDocNumber : String)
    (embeddedLangOk catalogueConfirmed : Bool)
    (h : hasContrast catalogueChapter lang = true) :
    editionJoinGate catalogueChapter lang versionDate digest embeddedDocNumber
      embeddedLangOk catalogueConfirmed false = none := by
  cases catalogueConfirmed <;>
    cases isExactEditionInSnapshot catalogueChapter lang versionDate digest <;>
    cases embeddedLangOk <;>
    cases hd : (embeddedDocNumber != catalogueChapter) <;>
    simp [editionJoinGate, h, hd]

/-- A chapter targeted by an observed `.docNumber` collision in any language
(e.g. `Cap. 61H` from `Cap. 61I`) is blocked unless `contrastResolved = true`. -/
theorem edition_join_gate_unreviewed_collision
    (catalogueChapter : String) (lang : SourceText.Language)
    (versionDate : String) (digest : SourceText.Fingerprint)
    (embeddedDocNumber : String)
    (embeddedLangOk catalogueConfirmed : Bool)
    (h : isObservedDocNumberCollision catalogueChapter = true) :
    editionJoinGate catalogueChapter lang versionDate digest embeddedDocNumber
      embeddedLangOk catalogueConfirmed false = none := by
  cases catalogueConfirmed <;>
    cases isExactEditionInSnapshot catalogueChapter lang versionDate digest <;>
    cases embeddedLangOk <;>
    cases hd : (embeddedDocNumber != catalogueChapter) <;>
    simp [editionJoinGate, h, hd]

def cap1Version : String := "2026-07-31T00:00:00"
def cap1EnDigest : SourceText.Fingerprint :=
  ⟨"86616e6ddf268c716fb5a26467a5cb1cb35821a6fb1f3b14b7ede31dd4c589da"⟩
def cap1ZhDigest : SourceText.Fingerprint :=
  ⟨"ae411d7571f9f3865a1b6651d12d0a3e5e8b6491fdc89503d4ac6455ead74e2b"⟩

def cap61HVersion : String := "2024-05-10T00:00:00"
def cap61HEnDigest : SourceText.Fingerprint :=
  ⟨"84a4aad0ea6ca9d853affc9d9b154e70bad82203d3a6a47cf7024061f834ef34"⟩
def cap61HZhDigest : SourceText.Fingerprint :=
  ⟨"975461fbffbd135b7fca827f4002dff1f62fadbab78fc1ea41ca16c6378af5c0"⟩

def cap61IVersion : String := "2026-05-15T00:00:00"
def cap61IEnDigest : SourceText.Fingerprint :=
  ⟨"2da0562853c56460f60a0a479bf0c2cf3b0de310cbdab41f8f8c008bc507fa16"⟩
def cap61IZhDigest : SourceText.Fingerprint :=
  ⟨"ac3fa9add0bb4187548a40ef87082040476f8258571869838e68e39c58b358bf"⟩

/-- Exact edition verification separates `Cap. 1` from a stale version or
cross-language SHA-256 digest swap, and blocks `Cap. 61I`'s `2026-05-15` edition
and digest from joining onto `Cap. 61H` even when `contrastResolved = true`. -/
theorem cap61I_embedded_61H_blocked :
    editionJoinGate "61H" .english cap61HVersion cap61HEnDigest "61H" true true false = none ∧
    editionJoinGate "61H" .traditionalChinese cap61HVersion cap61HZhDigest "61H" true true false = none ∧
    editionJoinGate "61H" .english cap61IVersion cap61IEnDigest "61H" true true true = none ∧
    editionJoinGate "61H" .english cap61HVersion cap61IEnDigest "61H" true true true = none ∧
    editionJoinGate "61I" .english cap61IVersion cap61IEnDigest "61H" true true true = none ∧
    editionJoinGate "61I" .traditionalChinese cap61IVersion cap61IZhDigest "61H" true true true = none ∧
    editionJoinGate "1" .english cap1Version cap1EnDigest "1" true true false =
      some ⟨"1", .english, cap1Version, cap1EnDigest⟩ ∧
    editionJoinGate "1" .english "2025-01-01T00:00:00" cap1EnDigest "1" true true false = none ∧
    editionJoinGate "1" .english cap1Version cap1ZhDigest "1" true true false = none := by
  decide +kernel

/-- Unlisted `"A604"` (embedded in `Cap. 642`) cannot join under any
combination of version, digest, language, embedded `docNumber`, confirmation, or
review flags. -/
theorem unlisted_capA604_blocked
    (lang : SourceText.Language) (versionDate : String)
    (digest : SourceText.Fingerprint) (embeddedDocNumber : String)
    (embeddedLangOk catalogueConfirmed contrastResolved : Bool) :
    editionJoinGate "A604" lang versionDate digest embeddedDocNumber
      embeddedLangOk catalogueConfirmed contrastResolved = none :=
  edition_join_gate_unlisted "A604" lang versionDate digest embeddedDocNumber
    embeddedLangOk catalogueConfirmed contrastResolved
    (observed_doc_number_partition.2.2.2.2 "A604" (by decide +kernel))

/-- Exact acceptance condition for `editionJoinGate`. -/
theorem edition_join_gate_iff
    (catalogueChapter : String) (lang : SourceText.Language)
    (versionDate : String) (digest : SourceText.Fingerprint)
    (out : EditionJoinKey) (embeddedDocNumber : String)
    (embeddedLangOk catalogueConfirmed contrastResolved : Bool) :
    editionJoinGate catalogueChapter lang versionDate digest embeddedDocNumber
      embeddedLangOk catalogueConfirmed contrastResolved = some out ↔
      catalogueConfirmed = true ∧
      isExactEditionInSnapshot catalogueChapter lang versionDate digest = true ∧
      embeddedLangOk = true ∧
      embeddedDocNumber = catalogueChapter ∧
      ((hasContrast catalogueChapter lang = false ∧
        isObservedDocNumberCollision catalogueChapter = false) ∨
       contrastResolved = true) ∧
      out = ⟨catalogueChapter, lang, versionDate, digest⟩ := by
  unfold editionJoinGate
  cases catalogueConfirmed <;>
    cases hexact : isExactEditionInSnapshot catalogueChapter lang versionDate digest <;>
    cases embeddedLangOk <;> cases contrastResolved
  all_goals try simp
  · by_cases hd : embeddedDocNumber = catalogueChapter
    · cases hc : hasContrast catalogueChapter lang <;>
        cases hcol : isObservedDocNumberCollision catalogueChapter <;>
        simp [hd]
      exact ⟨fun h => h.symm, fun h => h.symm⟩
    · simp [hd]
  · by_cases hd : embeddedDocNumber = catalogueChapter
    · simp [hd]
      exact ⟨fun h => h.symm, fun h => h.symm⟩
    · simp [hd]

end HKLaw.EditionMetadataAnomalies
