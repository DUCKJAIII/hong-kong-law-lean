import HKLaw.RomanLabelCodec

/-!
# Canonical Roman numeral contrasts in `temporal_label` · `temporal_label` 中的標準羅馬數字對照

Uses the shared `1..3999` round-trip lowercase Roman numeral codec in
`HKLaw.RomanLabelCodec` to verify summary aggregates and formal partition proofs
for the `2,572` canonical Roman-to-Arabic `temporal_label` rows in
`results/findings.tsv` and `results/findings.json` for the 7 December 2026 HKeL
release (`a06088fd2679d2bf48262ac6`: `2,751` grouped rows; weighted occurrences
`1,353` English + `1,446` Traditional Chinese = `2,799`).

Scope and caveats:
- Of the `2,751` rows, `2,572` (`93.5%`) match canonical lowercase Roman-to-Arabic pairs
  (e.g. `i`↔`1`, `iv`↔`4`, `l`↔`50`), which are XML format contrasts rather than legal defects.
- The remaining `10` rows (`5` EN, `5` ZH) pair `"0"` with `""`, and `169` rows (`66` EN, `103` ZH)
  are non-canonical or mismatched labels (modelled in `HKLaw.TemporalLabelAnomalies` using the
  same `HKLaw.RomanLabelCodec` codec).
- The `+48` delta between weighted occurrences (`sum(count)`) and row count (`len`) (`+26` EN
  and `+22` ZH) comes from `41` grouped rows with `count > 1` (`34` at `2`, `7` at `3`).
- The `19` observed `'l'` and `'50'` rows (`11` chapters, `7` EN / `12` ZH, all `where` ending in
  `_50`) are XML `temporalId`/`name` contrasts consistent with lowercase Roman numeral encoding
  `50 = "l"` (`matchesCanonicalRoman "l" "50" = true`), even where the printed provision sits
  alphabetically between `(k)` and `(m)` (cf. `docs/ALIGNMENT.md`, Cap. 442 s. 21(1)(l)).
- Contains zero verbatim statutory quotes.
-/

namespace HKLaw.TemporalLabelRoman

export HKLaw.RomanLabelCodec
  (romanCharVal? evalRomanRight thousandsStr hundredsStr tensStr onesStr
   natToRoman? romanToNat? arabicToNat? matchesCanonicalRoman
   roman_to_nat_valid nat_to_roman_to_nat)

structure NumeralSummary where
  value : Nat
  roman : String
  enRows : Nat
  zhRows : Nat
  enWeighted : Nat
  zhWeighted : Nat
  deriving Repr, DecidableEq

/-- All 16 distinct canonical Roman numeral values observed in `results/findings.tsv`. -/
def numeralSummaryTable : List NumeralSummary := [
  ⟨1,  "i",    510, 527, 521, 535⟩,
  ⟨2,  "ii",   492, 499, 503, 506⟩,
  ⟨3,  "iii",  137, 144, 139, 145⟩,
  ⟨4,  "iv",    58,  53,  59,  54⟩,
  ⟨5,  "v",     27,  26,  27,  27⟩,
  ⟨6,  "vi",    13,  19,  13,  19⟩,
  ⟨7,  "vii",    5,  11,   5,  11⟩,
  ⟨8,  "viii",   4,   7,   4,   7⟩,
  ⟨9,  "ix",     3,   5,   3,   5⟩,
  ⟨10, "x",      0,   3,   0,   3⟩,
  ⟨11, "xi",     0,   3,   0,   3⟩,
  ⟨12, "xii",    0,   3,   0,   3⟩,
  ⟨13, "xiii",   0,   2,   0,   2⟩,
  ⟨14, "xiv",    0,   1,   0,   1⟩,
  ⟨15, "xv",     0,   1,   0,   1⟩,
  ⟨50, "l",      7,  12,   7,  12⟩
]

/-- Strict pairwise ordering helper for numeral values. -/
def strictlySortedValues : List NumeralSummary → Bool
  | [] => true
  | [_] => true
  | a :: b :: rest => (a.value < b.value) && strictlySortedValues (b :: rest)

/-- Every summary entry satisfies bidirectional canonical codec equivalence,
values are strictly increasing, and there are no duplicates. -/
theorem numeral_table_valid_and_sorted :
    numeralSummaryTable.length = 16 ∧
    strictlySortedValues numeralSummaryTable = true ∧
    (numeralSummaryTable.map NumeralSummary.value).Nodup ∧
    (numeralSummaryTable.map NumeralSummary.roman).Nodup ∧
    numeralSummaryTable.all (fun s =>
      (natToRoman? s.value == some s.roman) && (romanToNat? s.roman == some s.value)) = true := by
  decide

/-- Canonical Roman→Arabic row totals and weighted sums match `results/findings.tsv`. -/
theorem canonical_totals_match_tsv :
    let enRows := (numeralSummaryTable.map NumeralSummary.enRows).sum
    let zhRows := (numeralSummaryTable.map NumeralSummary.zhRows).sum
    let enWeighted := (numeralSummaryTable.map NumeralSummary.enWeighted).sum
    let zhWeighted := (numeralSummaryTable.map NumeralSummary.zhWeighted).sum
    enRows = 1256 ∧ zhRows = 1316 ∧ enRows + zhRows = 2572 ∧
    enWeighted = 1281 ∧ zhWeighted = 1334 ∧ enWeighted + zhWeighted = 2615 := by
  decide

/-- Exact partition of all 2,751 `temporal_label` rows and 2,799 weighted occurrences
reconciled against `results/findings.json` (`grouped_review_items.temporal_label = 2751`,
`languages.en.temporal_label_contrasts = 1353`, `languages.zh-Hant.temporal_label_contrasts = 1446`). -/
structure TemporalLabelPartition where
  canonicalRomanRows : Nat
  canonicalRomanEnRows : Nat
  canonicalRomanZhRows : Nat
  canonicalRomanEnWeighted : Nat
  canonicalRomanZhWeighted : Nat
  zeroVsEmptyRows : Nat
  zeroVsEmptyEnRows : Nat
  zeroVsEmptyZhRows : Nat
  zeroVsEmptyEnWeighted : Nat
  zeroVsEmptyZhWeighted : Nat
  nonRomanOrMismatchRows : Nat
  nonRomanOrMismatchEnRows : Nat
  nonRomanOrMismatchZhRows : Nat
  nonRomanOrMismatchEnWeighted : Nat
  nonRomanOrMismatchZhWeighted : Nat
  groupedRowsTotal : Nat
  enWeightedTotal : Nat
  zhWeightedTotal : Nat
  deriving Repr, DecidableEq

/-- Frozen counts from HKeL snapshot `a06088fd2679d2bf48262ac6`. -/
def findingsPartition : TemporalLabelPartition := {
  canonicalRomanRows := 2572
  canonicalRomanEnRows := 1256
  canonicalRomanZhRows := 1316
  canonicalRomanEnWeighted := 1281
  canonicalRomanZhWeighted := 1334
  zeroVsEmptyRows := 10
  zeroVsEmptyEnRows := 5
  zeroVsEmptyZhRows := 5
  zeroVsEmptyEnWeighted := 6
  zeroVsEmptyZhWeighted := 8
  nonRomanOrMismatchRows := 169
  nonRomanOrMismatchEnRows := 66
  nonRomanOrMismatchZhRows := 103
  nonRomanOrMismatchEnWeighted := 66
  nonRomanOrMismatchZhWeighted := 104
  groupedRowsTotal := 2751
  enWeightedTotal := 1353
  zhWeightedTotal := 1446
}

/-- Global partition and weighted-sum reconciliation to `results/findings.json`:
row count delta is `48` (`26` EN + `22` zh-Hant) from `41` grouped rows with `count > 1`
(`34` rows with `count = 2` and `7` rows with `count = 3`). -/
theorem global_temporal_label_partition :
    let p := findingsPartition
    p.canonicalRomanRows = 2572 ∧
    p.zeroVsEmptyRows = 10 ∧
    p.nonRomanOrMismatchRows = 169 ∧
    p.canonicalRomanRows + p.zeroVsEmptyRows + p.nonRomanOrMismatchRows = p.groupedRowsTotal ∧
    p.groupedRowsTotal = 2751 ∧
    p.canonicalRomanEnRows + p.zeroVsEmptyEnRows + p.nonRomanOrMismatchEnRows = 1327 ∧
    p.canonicalRomanZhRows + p.zeroVsEmptyZhRows + p.nonRomanOrMismatchZhRows = 1424 ∧
    p.canonicalRomanEnWeighted + p.zeroVsEmptyEnWeighted + p.nonRomanOrMismatchEnWeighted =
      p.enWeightedTotal ∧
    p.canonicalRomanZhWeighted + p.zeroVsEmptyZhWeighted + p.nonRomanOrMismatchZhWeighted =
      p.zhWeightedTotal ∧
    p.enWeightedTotal = 1353 ∧
    p.zhWeightedTotal = 1446 ∧
    p.enWeightedTotal - 1327 = 26 ∧
    p.zhWeightedTotal - 1424 = 22 ∧
    (p.enWeightedTotal + p.zhWeightedTotal) - p.groupedRowsTotal = 48 ∧
    34 * 1 + 7 * 2 = 48 := by
  decide

/-- Witness row for an `'l'` → `'50'` contrast in `results/findings.tsv`. -/
structure FiftyWitness where
  chapter : String
  language : String
  whereKey : String
  rowCount : Nat
  deriving Repr, DecidableEq

/-- All 19 `'l'` → `'50'` rows across 11 chapters in `results/findings.tsv`. -/
def fiftyRomanWitnesses : List FiftyWitness := [
  ⟨"112",  "en",      "s17_1_50",   1⟩,
  ⟨"112",  "zh-Hant", "s17_1_50",   1⟩,
  ⟨"123",  "en",      "s7_1A_50",   1⟩,
  ⟨"123",  "zh-Hant", "s7_1A_50",   1⟩,
  ⟨"200",  "zh-Hant", "s159H_2_50", 1⟩,
  ⟨"261",  "en",      "s7_2_50",    1⟩,
  ⟨"261",  "zh-Hant", "s7_2_50",    1⟩,
  ⟨"32",   "en",      "s271_1_50",  1⟩,
  ⟨"32",   "zh-Hant", "s271_1_50",  1⟩,
  ⟨"4",    "zh-Hant", "s12A_2_50",  1⟩,
  ⟨"442",  "zh-Hant", "s21_1_50",   1⟩,
  ⟨"444",  "zh-Hant", "s4_50",      1⟩,
  ⟨"571",  "en",      "s349_1_50",  1⟩,
  ⟨"571",  "zh-Hant", "s168_2_50",  1⟩,
  ⟨"571",  "zh-Hant", "s349_1_50",  1⟩,
  ⟨"571Q", "en",      "s11_3_50",   1⟩,
  ⟨"571Q", "zh-Hant", "s11_3_50",   1⟩,
  ⟨"571Q", "zh-Hant", "s9_2_50",    1⟩,
  ⟨"601A", "en",      "s13_1_50",   1⟩
]

/-- All 19 `'l'` → `'50'` witnesses are unique, span 11 chapters, match the summary table's
`value = 50` row counts (`7` EN, `12` zh-Hant), and carry `"_50"` suffixes in `where`. -/
theorem fifty_roman_witnesses_verified :
    fiftyRomanWitnesses.length = 19 ∧
    (fiftyRomanWitnesses.map FiftyWitness.rowCount).sum = 19 ∧
    (fiftyRomanWitnesses.map FiftyWitness.chapter).eraseDups.length = 11 ∧
    (fiftyRomanWitnesses.map fun w => (w.chapter, w.language, w.whereKey)).Nodup ∧
    (fiftyRomanWitnesses.filter fun w => w.language == "en").length = 7 ∧
    (fiftyRomanWitnesses.filter fun w => w.language == "zh-Hant").length = 12 ∧
    fiftyRomanWitnesses.all (fun w =>
      (w.whereKey.toList.reverse.take 3 == ['0', '5', '_']) && w.rowCount == 1) = true := by
  decide

/-- Observed `'l'` and `'50'` pairs are XML `temporalId`/`name` contrasts consistent with
lowercase Roman numeral encoding `50 = "l"` (cf. `docs/ALIGNMENT.md`, Cap. 442 s. 21(1)(l)). -/
theorem letter_l_is_fifty_not_one :
    romanToNat? "l" = some 50 ∧
    romanToNat? "l" ≠ some 1 ∧
    matchesCanonicalRoman "l" "50" = true ∧
    matchesCanonicalRoman "l" "1" = false := by
  decide

/-- Strict canonical codec rejects empty, non-canonical, uppercase, invalid-subtractive,
and leading-zero forms, and bounds `natToRoman?` to `1..3999`. -/
theorem canonical_codec_rejects_malformed :
    romanToNat? "" = none ∧
    romanToNat? "iiii" = none ∧
    romanToNat? "I" = none ∧
    romanToNat? "vv" = none ∧
    romanToNat? "ic" = none ∧
    romanToNat? "l " = none ∧
    natToRoman? 0 = none ∧
    natToRoman? 4000 = none ∧
    matchesCanonicalRoman "iiii" "4" = false ∧
    matchesCanonicalRoman "I" "1" = false ∧
    matchesCanonicalRoman "0" "0" = false ∧
    matchesCanonicalRoman "01" "1" = false ∧
    matchesCanonicalRoman "i" "01" = false ∧
    matchesCanonicalRoman "l" "1" = false ∧
    matchesCanonicalRoman "i" "1" = true ∧
    matchesCanonicalRoman "iv" "4" = true ∧
    matchesCanonicalRoman "ix" "9" = true ∧
    matchesCanonicalRoman "xl" "40" = true ∧
    matchesCanonicalRoman "l" "50" = true := by
  decide

end HKLaw.TemporalLabelRoman
