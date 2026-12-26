import Std

/-!
# Edition metadata contrasts · 版本中繼資料差異

See `REPORT.md` §1 and `results/findings.tsv` for the 77 field-level metadata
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
language, with one edition (`Cap. 372C`, `zh-Hant`) appearing in both sets.
These observations concern only the downloaded release XML metadata and do not
by themselves alter any operative statutory text.
-/

namespace HKLaw.EditionMetadataAnomalies

/-- Kind of metadata contrast recorded in `results/findings.tsv`.
中繼資料差異類別。 -/
inductive MetadataCheck where
  | docNumber
  | identifier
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

/-- All 77 metadata-contrast rows (`docNumber`: 37, `identifier`: 37,
`root_language`: 3) across 39 distinct `(chapter, language)` editions from
`results/findings.tsv` (release `a06088fd2679d2bf48262ac6`). -/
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

/-- Editions appearing in both `docNumber` and `rootLanguage` contrasts.
同時出現於 `docNumber` 及 `rootLanguage` 差異集合的版本。 -/
def bothDocNumberAndRootLanguage : List (String × String) :=
  (docsOf .docNumber).filter fun pair => pair ∈ docsOf .rootLanguage

/-- Distinct embedded XML `docNumber` strings observed across `docNumber` rows. -/
def docNumberObserved : List String :=
  (rowsOf .docNumber).foldl (fun acc r =>
    if r.observed ∈ acc then acc else acc ++ [r.observed]) []

/-- Whether `(chapter, language)` has any recorded metadata contrast in `rows`. -/
def hasContrast (chapter language : String) : Bool :=
  rows.any fun r => r.chapter == chapter && r.language == language

/-- Summary counts matching `REPORT.md` §1 and `results/findings.tsv`.
總數驗證：共 77 筆記錄（`docNumber` 37、`identifier` 37、`rootLanguage` 3），
涉及 39 個不重複 `(chapter, language)` 版本，其中 1 個同時出現於兩集合。 -/
theorem metadata_totals :
    rows.length = 77 ∧
    (rowsOf .docNumber).length = 37 ∧
    (rowsOf .identifier).length = 37 ∧
    (rowsOf .rootLanguage).length = 3 ∧
    distinctDocs.length = 39 ∧
    bothDocNumberAndRootLanguage.length = 1 := by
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

/-- Witness: `Cap. 372C` (`zh-Hant`) is the single edition appearing in both
`docNumber` and `rootLanguage` contrasts (and also carries `!en` in its
`identifier`). -/
theorem cap372C_zh_dual_contrast :
    bothDocNumberAndRootLanguage = [("372C", "zh-Hant")] ∧
    (⟨"372C", "zh-Hant", .docNumber, "47C", "372C"⟩ ∈ rows) ∧
    (⟨"372C", "zh-Hant", .identifier, "/hk/cap47C!en", "372C"⟩ ∈ rows) ∧
    (⟨"372C", "zh-Hant", .rootLanguage, "en", "zh-Hant"⟩ ∈ rows) := by
  decide +kernel

/-- Every `docNumber` contrast row has an embedded value strictly different
from the authoritative catalogue chapter label. -/
theorem docNumber_observed_ne_comparison :
    ∀ r ∈ rows, r.check = .docNumber → r.observed ≠ r.comparison := by
  decide +kernel

/-- Impossibility proof · 不可能定理: no function inspecting only the embedded
XML `docNumber` string can map every observed `docNumber` to the authoritative
catalogue chapter label while preserving self-labelled chapters (such as
`"61H"`). -/
theorem embedded_doc_number_cannot_identify_chapter :
    ¬ ∃ resolve : String → String,
      (∀ r ∈ rows, r.check = .docNumber → resolve r.observed = r.comparison) ∧
      (∀ c ∈ docNumberObserved, resolve c = c) := by
  rintro ⟨resolve, hrows, hself⟩
  have hmem : (⟨"61I", "en", .docNumber, "61H", "61I"⟩ : MetadataRow) ∈ rows := by
    decide +kernel
  have hobs : ("61H" : String) ∈ docNumberObserved := by
    decide +kernel
  have h1 : resolve "61H" = "61I" := hrows _ hmem rfl
  have h2 : resolve "61H" = "61H" := hself "61H" hobs
  have hcontra : ("61I" : String) = "61H" := h1.symm.trans h2
  exact (by decide : ("61I" : String) ≠ "61H") hcontra

/-- Gate for database joins · 資料庫連結閘門.
Requires explicit confirmation from the authoritative catalogue list
(`catalogueConfirmed = true`) before permitting a join on `chapter`. Any
edition with a recorded metadata contrast in `rows` is also blocked until
`contrastResolved = true`. -/
def editionJoinGate (chapter language : String)
    (catalogueConfirmed : Bool) (contrastResolved : Bool := false) : Option String :=
  if !catalogueConfirmed then none
  else if hasContrast chapter language && !contrastResolved then none
  else some chapter

/-- Without authoritative catalogue confirmation, `editionJoinGate` blocks all
database joins. -/
theorem editionJoinGate_unconfirmed (chapter language : String)
    (contrastResolved : Bool) :
    editionJoinGate chapter language false contrastResolved = none := by
  simp [editionJoinGate]

/-- An edition with a recorded metadata contrast is blocked unless the contrast
has been explicitly resolved. -/
theorem editionJoinGate_unreviewed_contrast (chapter language : String)
    (h : hasContrast chapter language = true) :
    editionJoinGate chapter language true false = none := by
  simp [editionJoinGate, h]

/-- Exact acceptance condition for `editionJoinGate`. -/
theorem editionJoinGate_iff (chapter language out : String)
    (catalogueConfirmed contrastResolved : Bool) :
    editionJoinGate chapter language catalogueConfirmed contrastResolved = some out ↔
      catalogueConfirmed = true ∧
      (hasContrast chapter language = false ∨ contrastResolved = true) ∧
      out = chapter := by
  unfold editionJoinGate
  cases catalogueConfirmed <;> cases contrastResolved <;>
    cases h : hasContrast chapter language <;> simp [eq_comm]

end HKLaw.EditionMetadataAnomalies
