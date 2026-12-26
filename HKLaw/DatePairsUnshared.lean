import HKLaw.DatePairs

/-!
# Unshared bilingual date-pair review cases · 中英日期序列未能配對的覆核個案

Derived from `results/date-pairs.json` for Hong Kong e-Legislation release
`a06088fd2679d2bf48262ac6`.

Source credit: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK.
The Government of the Hong Kong Special Administrative Region and relevant
organisations retain intellectual property rights in the data.

資料來源：律政司「電子版香港法例」（經 DATA.GOV.HK 發布）。香港特別行政區
政府及有關機構保留資料的知識產權。
-/

namespace HKLaw.DatePairsUnshared

open HKLaw.Charter (validDate)
open HKLaw.DatePairs

/-- Snapshot release identifier recorded in `results/date-pairs.json`. -/
def releaseId : String := "a06088fd2679d2bf48262ac6"

/-- Whether a paired date sequence came from provision body text or an editorial note.
    日期序列出自條文正文（`body`）或編者註釋（`note`）。 -/
inductive Channel where
  | body
  | note
  deriving DecidableEq, BEq, Repr

/-- Summary comparison counts for one channel from `results/date-pairs.json`.
    單一渠道的日期序列比較統計。 -/
structure ChannelCounts where
  chineseOnly : Nat
  different : Nat
  englishOnly : Nat
  multiplicity : Nat
  reordered : Nat
  same : Nat
  subset : Nat
  deriving DecidableEq, Repr

def ChannelCounts.total (c : ChannelCounts) : Nat :=
  c.chineseOnly + c.different + c.englishOnly + c.multiplicity + c.reordered + c.same + c.subset

/-- Body-channel comparison counts (`comparisons.body`). -/
def bodyCounts : ChannelCounts :=
  { chineseOnly := 2
    different := 4
    englishOnly := 3
    multiplicity := 14
    reordered := 50
    same := 2236
    subset := 1 }

/-- Note-channel comparison counts (`comparisons.note`). -/
def noteCounts : ChannelCounts :=
  { chineseOnly := 4
    different := 3
    englishOnly := 8
    multiplicity := 0
    reordered := 2
    same := 1137
    subset := 0 }

/-- One `contextual_review` record from `results/date-pairs.json` with all fields preserved.
    `contextual_review` 的單一覆核個案紀錄，保留全部欄位。 -/
structure UnsharedCase where
  chapter : String
  address : String
  source : String
  channel : Channel
  control : String
  question : Context
  enUnmatched : List Nat
  tcUnmatched : List Nat
  deriving DecidableEq, Repr

def UnsharedCase.key (r : UnsharedCase) : String × String × String × Channel :=
  (r.chapter, r.address, r.source, r.channel)

/-- All 7 `contextual_review` unshared bilingual date-sequence pairs.
    全部 7 宗未能配對的中英日期序列覆核個案。 -/
def contextualReview : List UnsharedCase := [
  { chapter := "282", address := "s55", source := "s55_7", channel := .note,
    control := "doubleDagger", question := .editorial,
    enUnmatched := [19970101], tcUnmatched := [19970701] },
  { chapter := "386", address := "s7", source := "s7_2_a", channel := .note,
    control := "asterisk", question := .editorial,
    enUnmatched := [19910101], tcUnmatched := [19910901] },
  { chapter := "413H", address := "s16_1", source := "s16_1", channel := .body,
    control := "exclusiveVersusInclusive", question := .interval,
    enUnmatched := [20020701], tcUnmatched := [20020630] },
  { chapter := "413H", address := "s19B_1", source := "s19B_1", channel := .body,
    control := "exclusiveVersusInclusive", question := .interval,
    enUnmatched := [20020701], tcUnmatched := [20020630] },
  { chapter := "50A", address := "s38_4", source := "s38_4", channel := .body,
    control := "readWith38_3", question := .body,
    enUnmatched := [20020101], tcUnmatched := [20010101] },
  { chapter := "558N", address := "s2", source := "s2", channel := .body,
    control := "annexXV", question := .sharedYear,
    enUnmatched := [19771004], tcUnmatched := [19770926] },
  { chapter := "60A", address := "s6H", source := "s6H_2", channel := .note,
    control := "asterisk", question := .editorial,
    enUnmatched := [20030505], tcUnmatched := [20030530] }
]

/-- Outcome of attempting to select an enacted date from an unshared bilingual pair.
    從未能配對的雙語日期個案中選取生效／制定日期的結果。 -/
inductive SelectionOutcome where
  | selectedEn (date : Nat)
  | selectedTc (date : Nat)
  | withheldUnverifiedSource
  | withheldNoVerifiedSide
  | invalidDate
  deriving DecidableEq, Repr

/-- Select neither English nor Chinese unmatched date unless the enacted source
    is affirmatively verified (`some true`) and an explicit side is supplied.
    除非制定文本來源已獲核實（`some true`）並指明核實文本，否則不自動選取任何日期。 -/
def selectEnactedDate
    (row : UnsharedCase)
    (enactedSourceVerified : Option Bool)
    (verifiedSide : Option Side) : SelectionOutcome :=
  match enactedSourceVerified with
  | some true =>
    match verifiedSide with
    | some .en =>
      match row.enUnmatched with
      | [d] => if validDate d then .selectedEn d else .invalidDate
      | _ => .withheldNoVerifiedSide
    | some .tc =>
      match row.tcUnmatched with
      | [d] => if validDate d then .selectedTc d else .invalidDate
      | _ => .withheldNoVerifiedSide
    | none => .withheldNoVerifiedSide
  | none | some false => .withheldUnverifiedSource

/-- Body and note counts sum to `2310 + 1154 = 3464` and agree across every
    category with `HKLaw.DatePairs.Snapshot.totals`.
    正文（2310）與註釋（1154）合計 3464，並與 `DatePairs.Snapshot.totals` 逐類吻合。 -/
theorem date_comparison_totals :
    bodyCounts.total = 2310 ∧
    noteCounts.total = 1154 ∧
    bodyCounts.total + noteCounts.total = 3464 ∧
    bodyCounts.same + noteCounts.same = 3373 ∧
    bodyCounts.reordered + noteCounts.reordered = 52 ∧
    bodyCounts.multiplicity + noteCounts.multiplicity = 14 ∧
    bodyCounts.englishOnly + noteCounts.englishOnly = 11 ∧
    bodyCounts.chineseOnly + noteCounts.chineseOnly = 6 ∧
    bodyCounts.subset + noteCounts.subset = 1 ∧
    bodyCounts.different + noteCounts.different = 7 ∧
    (Snapshot.batches.map subtotal).foldl Counts.add {} =
      ⟨1612, bodyCounts.total, noteCounts.total, 4447, 4447,
       bodyCounts.same + noteCounts.same,
       bodyCounts.reordered + noteCounts.reordered,
       bodyCounts.multiplicity + noteCounts.multiplicity,
       bodyCounts.englishOnly + noteCounts.englishOnly,
       bodyCounts.chineseOnly + noteCounts.chineseOnly,
       bodyCounts.subset + noteCounts.subset,
       bodyCounts.different + noteCounts.different,
       0⟩ := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · decide
  · decide
  · decide
  · decide
  · decide
  · decide
  · decide
  · decide
  · decide
  · decide
  · exact Snapshot.totals

/-- All 7 `contextual_review` cases are present with exact body/note split (4 body, 3 note),
    duplicate-free `(chapter, address, source, channel)` keys, valid Gregorian dates,
    and exact alignment with `HKLaw.DatePairs.Snapshot.questions`.
    全部 7 宗覆核個案齊備（正文 4 宗、註釋 3 宗），識別鍵無重複，並與
    `DatePairs.Snapshot.questions` 一致。 -/
theorem contextual_review_totals :
    contextualReview.length = 7 ∧
    (contextualReview.filter (fun r => r.channel == .body)).length = 4 ∧
    (contextualReview.filter (fun r => r.channel == .note)).length = 3 ∧
    (contextualReview.map UnsharedCase.key).Nodup ∧
    contextualReview.all (fun r =>
      r.enUnmatched.all validDate && r.tcUnmatched.all validDate) = true ∧
    contextualReview.map (fun r =>
      match r.enUnmatched, r.tcUnmatched with
      | [e], [t] => some (⟨r.chapter, r.address, r.question, e, t⟩ : Question)
      | _, _ => none) = Snapshot.questions.map some := by
  decide +kernel

/-- Neither the English nor the Chinese unmatched date can be auto-selected when
    `enactedSourceVerified` is `none` or `some false`.
    當 `enactedSourceVerified` 為 `none` 或 `some false` 時，不得自動選取英文本或中文本日期。 -/
theorem unmatched_date_requires_verified_source
    (row : UnsharedCase) (verified : Option Bool) (side : Option Side)
    (h : verified = none ∨ verified = some false) :
    selectEnactedDate row verified side = .withheldUnverifiedSource ∧
    ∀ d, selectEnactedDate row verified side ≠ .selectedEn d ∧
         selectEnactedDate row verified side ≠ .selectedTc d := by
  rcases h with rfl | rfl
  · exact ⟨rfl, fun _ => ⟨by simp [selectEnactedDate], by simp [selectEnactedDate]⟩⟩
  · exact ⟨rfl, fun _ => ⟨by simp [selectEnactedDate], by simp [selectEnactedDate]⟩⟩

/-- Even with `enactedSourceVerified = some true`, omitting the verified side
    still withholds automatic selection.
    即使制定文本來源已核實，若未指明核實文本，仍不得自動選取。 -/
theorem verified_source_still_requires_side (row : UnsharedCase) :
    selectEnactedDate row (some true) none = .withheldNoVerifiedSide := rfl

end HKLaw.DatePairsUnshared
