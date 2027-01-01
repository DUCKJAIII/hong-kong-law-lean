import HKLaw.RomanLabelCodec

/-!
# Non-canonical temporal-label contrasts · 非標準時間識別碼對比

Encodes all 179 non-canonical `temporal_label` rows (41 chapters; weighted count
184: `en = 72`, `zh-Hant = 112`) from `results/findings.tsv` (7 December 2026
HKeL release `a06088fd2679d2bf48262ac6`), after removing the 2,572 canonical
lowercase Roman-to-Arabic rows via the shared `HKLaw.RomanLabelCodec` round-trip
codec (`2,751` total rows, `103` chapters; weighted total `2,799`: `en = 1,353`,
`zh-Hant = 1,446` in `results/findings.json`). Observed `'l'` and `'50'` rows
are XML contrasts consistent with lowercase Roman numeral encoding `50 = "l"`.

本模組收錄 `results/findings.tsv` 全部 `temporal_label` 條目（`2,751` 行，
涵蓋 `103` 章；依 `count` 加權為 `2,799`：`en` `1,353`、`zh-Hant` `1,446`）之中，
透過共用編解碼器 `HKLaw.RomanLabelCodec` 剔除 `2,572` 行標準小寫羅馬數字對應阿拉伯數字後
所餘的全部 `179` 行非標準對比（`41` 章；加權總數 `184`：`en` `72`、`zh-Hant` `112`）。

Caveat / 注意：This is screening output from `scripts/findings.py`, not a
finding of legal defects. Under Cap. 1 s. 10B, both official languages are
equally authentic and neither receives mechanical priority. No verbatim
statutory text is reproduced, and no source text is modified.
-/

namespace HKLaw.TemporalLabelAnomalies

open HKLaw.RomanLabelCodec

set_option maxRecDepth 8192
set_option maxHeartbeats 8000000

inductive Language where
  | en
  | zhHant
  deriving Repr, DecidableEq, BEq

inductive AnomalyKind where
  | uppercaseRoman
  | romanPlusLetter
  | caseDifference
  | droppedLetterSuffix
  | commaJoined
  | numericShift
  | letterShift
  | identicalRaw
  | other
  deriving Repr, DecidableEq, BEq

def allAnomalyKinds : List AnomalyKind := [
  .uppercaseRoman,
  .romanPlusLetter,
  .caseDifference,
  .droppedLetterSuffix,
  .commaJoined,
  .numericShift,
  .letterShift,
  .identicalRaw,
  .other]

inductive TemporalKind where
  | canonicalRoman (value : Nat)
  | zeroVsEmpty
  | anomaly (kind : AnomalyKind)
  | invalidInput
  deriving Repr, DecidableEq, BEq

structure Row where
  chapter : String
  language : Language
  location : String
  observed : String
  comparison : String
  rowCount : Nat
  deriving Repr, DecidableEq, BEq

/-- Format `1..3999` via shared `HKLaw.RomanLabelCodec.natToRoman?` (`""` outside range). -/
def intToRoman (n : Nat) : String :=
  (RomanLabelCodec.natToRoman? n).getD ""

/-- Strict canonical lowercase Roman numeral parser shared with `HKLaw.TemporalLabelRoman`. -/
abbrev parseCanonicalRoman? (s : String) : Option Nat :=
  RomanLabelCodec.romanToNat? s

/-- True iff `s` is a canonical lowercase Roman temporal identifier in `1..3999`. -/
def isValidTemporalId (s : String) : Bool :=
  (parseCanonicalRoman? s).isSome

def isLowerAscii (c : Char) : Bool := 'a' ≤ c && c ≤ 'z'
def isUpperAscii (c : Char) : Bool := 'A' ≤ c && c ≤ 'Z'
def isDigitAscii (c : Char) : Bool := '0' ≤ c && c ≤ '9'

def isAllLowerAlpha (s : String) : Bool :=
  !s.isEmpty && s.toList.all isLowerAscii

def isAllUpperAlpha (s : String) : Bool :=
  !s.isEmpty && s.toList.all isUpperAscii

/-- Canonical positive decimal integer (no leading zeros, rejects `""` and `"0"`). -/
def isPosIntCanonical (s : String) : Bool :=
  match s.toList with
  | [] => false
  | c :: rest => '1' ≤ c && c ≤ '9' && rest.all isDigitAscii

private def toLowerAsciiChar (c : Char) : Char :=
  if isUpperAscii c then Char.ofNat (c.toNat + 32) else c

def toLowerAscii (s : String) : String :=
  String.ofList (s.toList.map toLowerAsciiChar)

private def splitDigitsAndSuffix : List Char → List Char × List Char
  | [] => ([], [])
  | c :: rest =>
    if isDigitAscii c then
      let (ds, suf) := splitDigitsAndSuffix rest
      (c :: ds, suf)
    else
      ([], c :: rest)

private def hasRomanLetterSplit (stemRev : List Char) : List Char → String → Bool
  | [], _ => false
  | c :: rest, cmp =>
    let curMatch :=
      if stemRev.isEmpty then false
      else
        let suf := c :: rest
        if !suf.all isLowerAscii then false
        else
          match parseCanonicalRoman? (String.ofList stemRev.reverse) with
          | some n => cmp == (toString n ++ String.ofList suf)
          | none => false
    curMatch || hasRomanLetterSplit (c :: stemRev) rest cmp

/-- True when `observed` is a canonical lowercase Roman stem followed by lowercase
ASCII letters and `comparison` replaces the stem with its Arabic value (e.g. `"ia"` vs `"1a"`). -/
def isRomanPlusLetterPair (observed comparison : String) : Bool :=
  hasRomanLetterSplit [] observed.toList comparison

/-- True when `observed` is a canonical positive decimal integer followed by uppercase
ASCII letters and `comparison` drops the letter suffix (e.g. `"1A"` vs `"1"`). -/
def isDroppedLetterSuffixPair (observed comparison : String) : Bool :=
  let (ds, suf) := splitDigitsAndSuffix observed.toList
  let num := String.ofList ds
  isPosIntCanonical num && isAllUpperAlpha (String.ofList suf) && comparison == num

/-- Pure disjoint classifier for non-canonical `(observed, comparison)` pairs. -/
def classifyAnomaly (observed comparison : String) : AnomalyKind :=
  if observed == comparison then
    .identicalRaw
  else if observed.toList.contains ',' then
    .commaJoined
  else if isAllUpperAlpha observed &&
      (match parseCanonicalRoman? (toLowerAscii observed) with
       | some n => comparison == toString n
       | none => false) then
    .uppercaseRoman
  else if toLowerAscii observed == toLowerAscii comparison then
    .caseDifference
  else if isRomanPlusLetterPair observed comparison then
    .romanPlusLetter
  else if isDroppedLetterSuffixPair observed comparison then
    .droppedLetterSuffix
  else if isPosIntCanonical observed && isPosIntCanonical comparison then
    .numericShift
  else if (isAllLowerAlpha observed && isAllLowerAlpha comparison) ||
      (isAllUpperAlpha observed && isAllUpperAlpha comparison) then
    .letterShift
  else
    .other

/-- Fail-closed classifier over raw `(observed, comparison)` label pairs.
Returns `.zeroVsEmpty` strictly for `("0", "")`, `.invalidInput` when either
side is otherwise empty, `.canonicalRoman n` strictly for canonical lowercase
Roman numerals matching `toString n`, and `.anomaly k` otherwise. -/
def classifyTemporalPair (observed comparison : String) : TemporalKind :=
  if observed == "0" && comparison == "" then
    .zeroVsEmpty
  else if observed.isEmpty || comparison.isEmpty then
    .invalidInput
  else
    match parseCanonicalRoman? observed with
    | some n =>
      if comparison == toString n then .canonicalRoman n
      else .anomaly (classifyAnomaly observed comparison)
    | none =>
      .anomaly (classifyAnomaly observed comparison)

def isCanonicalTemporalPair (observed comparison : String) : Bool :=
  match classifyTemporalPair observed comparison with
  | .canonicalRoman _ => true
  | _ => false

def isAnomalyRow (r : Row) : Bool :=
  match classifyTemporalPair r.observed r.comparison with
  | .anomaly _ => true
  | _ => false

def totalWeighted (rs : List Row) : Nat :=
  rs.foldl (fun acc r => acc + r.rowCount) 0

def anomalyKindCount (k : AnomalyKind) (rs : List Row) : Nat :=
  (rs.filter fun r => classifyTemporalPair r.observed r.comparison == .anomaly k).length

def anomalyKindWeighted (k : AnomalyKind) (rs : List Row) : Nat :=
  totalWeighted (rs.filter fun r => classifyTemporalPair r.observed r.comparison == .anomaly k)

private def batch0 : List Row := [
  ⟨"102A", .en, "s25_2A_b", "a", "b", 1⟩,
  ⟨"102A", .en, "s35_1_a", "0", "", 1⟩,
  ⟨"102A", .en, "s35_1_b", "0", "", 1⟩,
  ⟨"102A", .zhHant, "s2_6", "5", "6", 1⟩,
  ⟨"109B", .zhHant, "s23_1", "1A", "1", 1⟩,
  ⟨"112", .zhHant, "s68AA_4_c", "b", "c", 1⟩,
  ⟨"112", .zhHant, "s69A_1", "a", "1", 1⟩,
  ⟨"112", .zhHant, "s9A_1_1_A_1", "I", "1", 1⟩,
  ⟨"112", .zhHant, "s9A_1_1_A_2", "II", "2", 1⟩,
  ⟨"123", .en, "s11_3AA", "3aa", "3AA", 1⟩,
  ⟨"123", .en, "s3_11AA", "11aa", "11AA", 1⟩,
  ⟨"123", .en, "s3_11AB", "11ab", "11AB", 1⟩,
  ⟨"123", .en, "s3_11B", "11b", "11B", 1⟩,
  ⟨"123", .en, "s3_11C", "11c", "11C", 1⟩,
  ⟨"123", .en, "s3_13A", "13a", "13A", 1⟩,
  ⟨"123", .en, "s3_5CB", "5cb", "5CB", 1⟩,
  ⟨"123", .en, "s3_5FA", "5fa", "5FA", 1⟩,
  ⟨"123", .en, "s3_5GB", "5gb", "5GB", 1⟩,
  ⟨"123", .en, "s3_7AA", "7aa", "7AA", 1⟩,
  ⟨"123", .en, "s3_9AA", "9aa", "9AA", 1⟩,
  ⟨"123", .zhHant, "s11_3AA", "3aa", "3AA", 1⟩,
  ⟨"123", .zhHant, "s38_1_1a", "ia", "1a", 1⟩,
  ⟨"123", .zhHant, "s38_1_1b", "ib", "1b", 1⟩,
  ⟨"123", .zhHant, "s38_1_a_2a", "iia", "2a", 1⟩,
  ⟨"123", .zhHant, "s38_1_a_2b", "iib", "2b", 1⟩,
  ⟨"123", .zhHant, "s38_1_ke_1a", "ia", "1a", 1⟩,
  ⟨"123", .zhHant, "s38_1_ke_1b", "ib", "1b", 1⟩,
  ⟨"123", .zhHant, "s38_1_ke_1c", "ic", "1c", 1⟩,
  ⟨"123", .zhHant, "s3_11A", "11a", "11A", 1⟩,
  ⟨"123", .zhHant, "s3_11AA", "11aa", "11AA", 1⟩,
  ⟨"123", .zhHant, "s3_11AB", "11ab", "11AB", 1⟩,
  ⟨"123", .zhHant, "s3_11B", "11b", "11B", 1⟩,
  ⟨"123", .zhHant, "s3_11C", "11c", "11C", 1⟩,
  ⟨"123", .zhHant, "s3_13A", "13a", "13A", 1⟩,
  ⟨"123", .zhHant, "s3_3A", "3a", "3A", 1⟩,
  ⟨"123", .zhHant, "s3_3B", "3b", "3B", 1⟩,
  ⟨"123", .zhHant, "s3_3C", "3c", "3C", 1⟩,
  ⟨"123", .zhHant, "s3_5A", "5a", "5A", 1⟩,
  ⟨"123", .zhHant, "s3_5B", "5b", "5B", 1⟩,
  ⟨"123", .zhHant, "s3_5C", "5c", "5C", 1⟩,
  ⟨"123", .zhHant, "s3_5CA", "5ca", "5CA", 1⟩,
  ⟨"123", .zhHant, "s3_5CB", "5cb", "5CB", 1⟩,
  ⟨"123", .zhHant, "s3_5D", "5d", "5D", 1⟩,
  ⟨"123", .zhHant, "s3_5E", "5e", "5E", 1⟩,
  ⟨"123", .zhHant, "s3_5F", "5f", "5F", 1⟩]

private def batch1 : List Row := [
  ⟨"123", .zhHant, "s3_5FA", "5fa", "5FA", 1⟩,
  ⟨"123", .zhHant, "s3_5G", "5g", "5G", 1⟩,
  ⟨"123", .zhHant, "s3_5GA", "5ga", "5GA", 1⟩,
  ⟨"123", .zhHant, "s3_5GB", "5gb", "5GB", 1⟩,
  ⟨"123", .zhHant, "s3_5H", "5h", "5H", 1⟩,
  ⟨"123", .zhHant, "s3_6A", "6a", "6A", 1⟩,
  ⟨"123", .zhHant, "s3_7A", "7a", "7A", 1⟩,
  ⟨"123", .zhHant, "s3_7AA", "7aa", "7AA", 1⟩,
  ⟨"123", .zhHant, "s3_7B", "7b", "7B", 1⟩,
  ⟨"123", .zhHant, "s3_7C", "7c", "7C", 1⟩,
  ⟨"123", .zhHant, "s3_9A", "9a", "9A", 1⟩,
  ⟨"123", .zhHant, "s3_9AA", "9aa", "9AA", 1⟩,
  ⟨"123", .zhHant, "s3_9B", "9b", "9B", 1⟩,
  ⟨"123", .zhHant, "s3_9C", "9c", "9C", 1⟩,
  ⟨"123", .zhHant, "s3_9D", "9d", "9D", 1⟩,
  ⟨"123", .zhHant, "s3_9E", "9e", "9E", 1⟩,
  ⟨"123A", .zhHant, "s33_1", "1A", "1", 1⟩,
  ⟨"138", .en, "s13_c", "7A", "c", 1⟩,
  ⟨"138", .en, "s3_d", "2", "d", 1⟩,
  ⟨"138", .zhHant, "s3_d", "2", "d", 1⟩,
  ⟨"13A", .zhHant, "s5_1A", "1a", "1A", 1⟩,
  ⟨"155", .zhHant, "s16_3A", "3A, 3B", "3A", 1⟩,
  ⟨"155L", .zhHant, "s228_3", "2", "3", 1⟩,
  ⟨"155L", .zhHant, "s228_4", "2", "4", 1⟩,
  ⟨"155L", .zhHant, "s228_5", "2", "5", 1⟩,
  ⟨"155M", .en, "s8_3", "1", "3", 1⟩,
  ⟨"155M", .en, "s8_4", "1", "4", 1⟩,
  ⟨"155Q", .en, "s78_1", "5", "1", 1⟩,
  ⟨"155Q", .en, "s78_2", "5", "2", 1⟩,
  ⟨"155Q", .en, "s78_3", "5", "3", 1⟩,
  ⟨"155Q", .en, "s79_1", "5", "1", 1⟩,
  ⟨"155Q", .en, "s79_2", "5", "2", 1⟩,
  ⟨"155Q", .en, "s79_3", "5", "3", 1⟩,
  ⟨"159", .en, "s7AD_4", "3", "4", 1⟩,
  ⟨"159", .en, "s7AE_3", "2", "3", 1⟩,
  ⟨"159", .en, "s7AE_4", "2", "4", 1⟩,
  ⟨"159", .en, "s7AI_1_c", "b", "c", 1⟩,
  ⟨"159", .en, "s7AI_1_d", "b", "d", 1⟩,
  ⟨"159", .en, "s7AP_1_a", "b", "a", 1⟩,
  ⟨"159", .zhHant, "s13_2", "2A", "2A", 1⟩,
  ⟨"159", .zhHant, "s7AD_4", "3", "4", 1⟩,
  ⟨"159", .zhHant, "s7AE_3", "2", "3", 1⟩,
  ⟨"159", .zhHant, "s7AE_4", "2", "4", 1⟩,
  ⟨"159", .zhHant, "s7AI_1_c", "b", "c", 1⟩,
  ⟨"159", .zhHant, "s7AI_1_d", "b", "d", 1⟩]

private def batch2 : List Row := [
  ⟨"159", .zhHant, "s7AP_1_a", "b", "a", 1⟩,
  ⟨"17A", .zhHant, "s74_3A", "3a", "3A", 1⟩,
  ⟨"201", .zhHant, "s4_2", "2A", "2", 1⟩,
  ⟨"228", .zhHant, "s37", "0", "b...c", 1⟩,
  ⟨"25", .zhHant, "s41_1", "1A", "1", 1⟩,
  ⟨"25", .zhHant, "s45_a", "d", "a", 1⟩,
  ⟨"25", .zhHant, "s45_b", "e", "b", 1⟩,
  ⟨"25", .zhHant, "s45_c", "f", "c", 1⟩,
  ⟨"279", .zhHant, "s21_1", "0", "", 1⟩,
  ⟨"279", .zhHant, "s30_1", "0", "", 1⟩,
  ⟨"32", .en, "s327_4_a_1_B", "A", "B", 1⟩,
  ⟨"32", .zhHant, "s180_1", "1A", "1", 1⟩,
  ⟨"32", .zhHant, "s202_2", "2A", "2", 1⟩,
  ⟨"32", .zhHant, "s270_2", "2A", "2", 1⟩,
  ⟨"369AY", .en, "s4A_1", "5", "1", 1⟩,
  ⟨"369AY", .en, "s4A_1_c", "b", "c", 1⟩,
  ⟨"369AY", .en, "s4A_2", "5", "2", 1⟩,
  ⟨"369AY", .en, "s4A_3", "5", "3", 1⟩,
  ⟨"369AY", .en, "s4A_4", "2", "4", 1⟩,
  ⟨"369AY", .zhHant, "s4A_1", "5", "1", 1⟩,
  ⟨"369AY", .zhHant, "s4A_1_c", "b", "c", 1⟩,
  ⟨"369AY", .zhHant, "s4A_2", "5", "2", 1⟩,
  ⟨"369AY", .zhHant, "s4A_3", "5", "3", 1⟩,
  ⟨"369AY", .zhHant, "s4A_4", "2", "4", 1⟩,
  ⟨"374B", .zhHant, "s5_1a", "ia", "1a", 1⟩,
  ⟨"383", .en, "s1_2", "1", "2", 1⟩,
  ⟨"383", .zhHant, "s8", "0", "", 3⟩,
  ⟨"4", .zhHant, "s37AA_1_b", "0", "b", 2⟩,
  ⟨"405", .zhHant, "s16_6_a_B_1", "I", "1", 1⟩,
  ⟨"405", .zhHant, "s16_6_a_B_2", "II", "2", 1⟩,
  ⟨"41", .en, "s4AAA_6_baab", "baa", "baab", 1⟩,
  ⟨"41", .zhHant, "s4AAA_6_baab", "baa", "baab", 1⟩,
  ⟨"413A", .en, "s23B_2", "2,3,4,5,6,7", "2", 1⟩,
  ⟨"444", .en, "s20", "0", "", 1⟩,
  ⟨"444", .zhHant, "s20", "0", "", 1⟩,
  ⟨"455", .zhHant, "s10_1A", "1a", "1A", 1⟩,
  ⟨"455", .zhHant, "s10_1B", "1b", "1B", 1⟩,
  ⟨"455", .zhHant, "s13_3A", "3a", "3A", 1⟩,
  ⟨"455", .zhHant, "s20_1A", "1a", "1A", 1⟩,
  ⟨"455", .zhHant, "s20_1B", "1b", "1B", 1⟩,
  ⟨"455", .zhHant, "s22_3A", "3a", "3A", 1⟩,
  ⟨"455", .zhHant, "s29_3A", "3a", "3A", 1⟩,
  ⟨"478J", .en, "s10_1_b", "b,c", "b", 1⟩,
  ⟨"478J", .zhHant, "s10_1_b", "b,c", "b", 1⟩,
  ⟨"478T", .en, "s11_c", "c,d,e,f", "c", 1⟩]

private def batch3 : List Row := [
  ⟨"541D", .zhHant, "s103_3A", "3a", "3A", 1⟩,
  ⟨"541D", .zhHant, "s31_3A", "3a", "3A", 1⟩,
  ⟨"541D", .zhHant, "s39_1A", "1a", "1A", 1⟩,
  ⟨"541J", .en, "s72_1_b", "b,c", "b", 1⟩,
  ⟨"541J", .en, "s72_1_h", "h,i", "h", 1⟩,
  ⟨"541J", .en, "s72_1_l", "l,m", "l", 1⟩,
  ⟨"541J", .zhHant, "s72_1_b", "b,c", "b", 1⟩,
  ⟨"541J", .zhHant, "s72_1_h", "h,i", "h", 1⟩,
  ⟨"541J", .zhHant, "s72_1_l", "l,m", "l", 1⟩,
  ⟨"541K", .en, "s27_1", "1, 2, 3, 4, 5, 6, 7, 8", "1", 1⟩,
  ⟨"541K", .en, "s27_10", "10, 11", "10", 1⟩,
  ⟨"541K", .zhHant, "s27_1", "1, 2, 3, 4, 5, 6, 7, 8", "1", 1⟩,
  ⟨"562", .en, "s6_1", "1A", "1", 1⟩,
  ⟨"562", .zhHant, "s6_1", "1A", "1", 1⟩,
  ⟨"569E", .zhHant, "s10_1A", "1a", "1A", 1⟩,
  ⟨"57", .en, "s41F_4_a", "0", "", 2⟩,
  ⟨"57", .zhHant, "s41F_4_a", "0", "", 2⟩,
  ⟨"57", .zhHant, "s52_1", "1A", "1", 1⟩,
  ⟨"57", .zhHant, "s52_2", "2A", "2", 1⟩,
  ⟨"57", .zhHant, "s52_2", "2B", "2", 1⟩,
  ⟨"57", .zhHant, "s52_2", "2C", "2", 1⟩,
  ⟨"571", .en, "s196_6", "6A", "6", 1⟩,
  ⟨"571", .zhHant, "s196_6", "6A", "6", 1⟩,
  ⟨"571AL", .en, "s13_2A", "1", "2A", 1⟩,
  ⟨"571AL", .en, "s25A_2", "2A", "2", 1⟩,
  ⟨"571AL", .en, "s25A_2_b", "a", "b", 1⟩,
  ⟨"571AL", .en, "s25B_2", "2A", "2", 1⟩,
  ⟨"571AL", .en, "s25B_2_b", "a", "b", 1⟩,
  ⟨"571AL", .en, "s25B_3", "2A", "3", 1⟩,
  ⟨"571AL", .en, "s25B_3_b", "a", "b", 1⟩,
  ⟨"571AL", .en, "s25B_3_c", "a", "c", 1⟩,
  ⟨"571AL", .en, "s25B_4", "1", "4", 1⟩,
  ⟨"571AL", .en, "s25B_5", "2A", "5", 1⟩,
  ⟨"571AL", .en, "s25B_5_b", "a", "b", 1⟩,
  ⟨"571AL", .en, "s25B_5_c", "a", "c", 1⟩,
  ⟨"571AL", .en, "s25B_6", "1", "6", 1⟩,
  ⟨"571AL", .en, "s25B_7", "2A", "7", 1⟩,
  ⟨"571AL", .en, "s25B_7_b", "a", "b", 1⟩,
  ⟨"571AL", .en, "s25_1A", "2A", "1A", 1⟩,
  ⟨"571AL", .en, "s25_1A_b", "a", "b", 1⟩,
  ⟨"576", .en, "s22_2A", "2a", "2A", 1⟩,
  ⟨"585", .en, "s102_1", "0", "", 1⟩,
  ⟨"622", .en, "s655_7", "6", "7", 1⟩,
  ⟨"91A", .en, "s8_4_b_8", "vii", "8", 1⟩]

/-- All 179 non-canonical `temporal_label` rows in exact `results/findings.tsv` order. -/
def rows : List Row :=
  batch0 ++ batch1 ++ batch2 ++ batch3

/-- Key tuple used for uniqueness verification (`chapter`, `language`, `location`, `observed`, `comparison`). -/
def rowKey (r : Row) : String × Language × String × String × String :=
  (r.chapter, r.language, r.location, r.observed, r.comparison)

/-- Shorter key tuple (`chapter`, `language`, `location`, `observed`) that is also unique across all 179 rows. -/
def shortKey (r : Row) : String × Language × String × String :=
  (r.chapter, r.language, r.location, r.observed)

private def isUniqueBy {α β : Type} [DecidableEq β] (f : α → β) : List α → Bool
  | [] => true
  | x :: xs => !(xs.any (fun y => f y == f x)) && isUniqueBy f xs

private theorem nodup_of_isUniqueBy {α β : Type} [DecidableEq β] (f : α → β) :
    ∀ xs : List α, isUniqueBy f xs = true → (xs.map f).Nodup
  | [], _ => List.nodup_nil
  | x :: xs, h => by
    simp only [isUniqueBy, Bool.and_eq_true, Bool.not_eq_true', List.any_eq_false, beq_iff_eq] at h
    have hnd : (xs.map f).Nodup := nodup_of_isUniqueBy f xs h.2
    refine List.nodup_cons.mpr ⟨?_, hnd⟩
    intro hmem
    rcases List.mem_map.mp hmem with ⟨y, hy, hfy⟩
    have hne : f y ≠ f x := by
      have := h.1 y hy
      simpa using this
    exact hne hfy


/-- `parseCanonicalRoman?` always returns a value in `1..3999` whose canonical
formatting equals the exact input string (delegated to `RomanLabelCodec.roman_to_nat_valid`). -/
theorem parse_canonical_roundtrip (s : String) (n : Nat)
    (h : parseCanonicalRoman? s = some n) :
    intToRoman n = s ∧ 1 ≤ n ∧ n ≤ 3999 := by
  obtain ⟨henc, hlo, hhi⟩ := RomanLabelCodec.roman_to_nat_valid s n h
  exact ⟨by simp [intToRoman, henc], hlo, hhi⟩

theorem zero_vs_empty_iff (obs cmp : String) :
    classifyTemporalPair obs cmp = .zeroVsEmpty ↔ obs = "0" ∧ cmp = "" := by
  unfold classifyTemporalPair
  split
  · rename_i hz
    simp only [Bool.and_eq_true, beq_iff_eq] at hz
    exact ⟨fun _ => hz, fun _ => rfl⟩
  · rename_i hz
    constructor
    · intro h
      split at h
      · cases h
      · cases hp : parseCanonicalRoman? obs with
        | none => rw [hp] at h; cases h
        | some n =>
          rw [hp] at h
          dsimp only at h
          split at h <;> cases h
    · rintro ⟨rfl, rfl⟩
      simp at hz

/-- Exact characterization of `.invalidInput`. -/
theorem invalid_input_iff (obs cmp : String) :
    classifyTemporalPair obs cmp = .invalidInput ↔ obs = "" ∨ (cmp = "" ∧ obs ≠ "0") := by
  unfold classifyTemporalPair
  split
  · rename_i hz
    simp only [Bool.and_eq_true, beq_iff_eq] at hz
    rcases hz with ⟨rfl, rfl⟩
    simp
  · rename_i hz
    simp only [Bool.and_eq_true, beq_iff_eq, not_and] at hz
    split
    · rename_i he
      simp only [Bool.or_eq_true, String.isEmpty_iff] at he
      constructor
      · intro _
        rcases he with rfl | rfl
        · exact Or.inl rfl
        · exact Or.inr ⟨rfl, fun ho => hz ho rfl⟩
      · intro _; rfl
    · rename_i he
      simp only [Bool.or_eq_true, String.isEmpty_iff, not_or] at he
      constructor
      · intro h
        cases hp : parseCanonicalRoman? obs with
        | none => rw [hp] at h; cases h
        | some n =>
          rw [hp] at h
          dsimp only at h
          split at h <;> cases h
      · rintro (ho | ⟨hc, _⟩)
        · exact absurd ho he.1
        · exact absurd hc he.2

private theorem nat_toString_ne_empty (n : Nat) : toString n ≠ "" := by
  have h : (Nat.toDigits 10 n).isEmpty = false := by
    unfold Nat.toDigits
    have hne : ∀ fuel d (acc : List Char), acc ≠ [] ∨ fuel ≠ 0 →
        Nat.toDigitsCore 10 fuel d acc ≠ [] := by
      intro fuel
      induction fuel with
      | zero =>
        intro d acc h0
        simp only [Nat.toDigitsCore]
        exact h0.resolve_right (by omega)
      | succ f ih =>
        intro d acc _
        unfold Nat.toDigitsCore
        dsimp only
        by_cases hdiv : d / 10 = 0
        · simp [hdiv]
        · simp [hdiv]
          exact ih (d / 10) _ (Or.inl (List.cons_ne_nil _ _))
    exact List.isEmpty_eq_false_iff.mpr (hne (n + 1) n [] (Or.inr (by omega)))
  intro hts
  have hlist : Nat.toDigits 10 n = [] := by
    have : toString n = String.ofList (Nat.toDigits 10 n) := rfl
    rw [this] at hts
    have := congrArg String.toList hts
    simp at this
  simp [hlist] at h

/-- Exact characterization of `.canonicalRoman`. -/
theorem canonical_roman_iff (obs cmp : String) (n : Nat) :
    classifyTemporalPair obs cmp = .canonicalRoman n ↔
      parseCanonicalRoman? obs = some n ∧ cmp = toString n := by
  unfold classifyTemporalPair
  split
  · rename_i hz
    simp only [Bool.and_eq_true, beq_iff_eq] at hz
    rcases hz with ⟨rfl, rfl⟩
    constructor
    · intro h; cases h
    · rintro ⟨hp, _⟩
      have h0 : parseCanonicalRoman? "0" = none := by decide
      rw [h0] at hp; cases hp
  · rename_i hz
    split
    · rename_i he
      simp only [Bool.or_eq_true, String.isEmpty_iff] at he
      constructor
      · intro h; cases h
      · rintro ⟨hp, hc⟩
        rcases he with ho | hce
        · rw [ho] at hp
          have h0 : parseCanonicalRoman? "" = none := by decide
          rw [h0] at hp; cases hp
        · rw [hce] at hc
          exact absurd hc.symm (nat_toString_ne_empty n)
    · rename_i he
      cases hp : parseCanonicalRoman? obs with
      | none => simp
      | some m =>
        dsimp only
        by_cases hc : (cmp == toString m) = true
        · rw [ite_eq_left hc]
          have hcm : cmp = toString m := beq_iff_eq.mp hc
          constructor
          · intro h; cases h; exact ⟨rfl, hcm⟩
          · rintro ⟨hm, _⟩; cases hm; rfl
        · rw [ite_eq_right hc]
          have hne : cmp ≠ toString m := by simpa using hc
          constructor
          · intro h; cases h
          · rintro ⟨hm, hcn⟩; cases hm; exact absurd hcn hne

private theorem rows_length_batches :
    batch0.length = 45 ∧ batch1.length = 45 ∧ batch2.length = 45 ∧ batch3.length = 44 := by
  decide +kernel

private theorem rows_unique_full : isUniqueBy rowKey rows = true := by
  decide +kernel

private theorem rows_unique_short : isUniqueBy shortKey rows = true := by
  decide +kernel

/-- Exact row count (`179`), unique chapter count (`41`), and uniqueness on both
the full 5-tuple key and the shorter `(chapter, language, location, observed)` key. -/
theorem rows_length_and_nodup :
    rows.length = 179 ∧
    (rows.map Row.chapter).eraseDups.length = 41 ∧
    (rows.map rowKey).Nodup ∧
    (rows.map shortKey).Nodup := by
  refine ⟨?_, ?_, nodup_of_isUniqueBy rowKey rows rows_unique_full,
    nodup_of_isUniqueBy shortKey rows rows_unique_short⟩
  · rcases rows_length_batches with ⟨h0, h1, h2, h3⟩
    simp [rows, List.length_append, h0, h1, h2, h3]
  · decide +kernel

/-- Exact row counts, `count`-weighted totals (`184`), and bilingual split matching
`results/findings.tsv` (`en`: 71 rows / 72 weighted; `zh-Hant`: 108 rows / 112 weighted). -/
theorem weighted_count_and_language_split :
    totalWeighted rows = 184 ∧
    (rows.filter fun r => r.language == .en).length = 71 ∧
    (rows.filter fun r => r.language == .zhHant).length = 108 ∧
    totalWeighted (rows.filter fun r => r.language == .en) = 72 ∧
    totalWeighted (rows.filter fun r => r.language == .zhHant) = 112 := by
  decide +kernel

/-- Exact counts across all 9 `AnomalyKind` constructors (summing to `169` rows / `170` weighted),
plus `10` `.zeroVsEmpty` rows (`14` weighted), `0` `.canonicalRoman`, and `0` `.invalidInput`. -/
theorem anomaly_kind_partition :
    allAnomalyKinds.map (fun k => anomalyKindCount k rows) =
      [4, 8, 59, 17, 14, 30, 24, 1, 12] ∧
    allAnomalyKinds.map (fun k => anomalyKindWeighted k rows) =
      [4, 8, 59, 17, 14, 30, 24, 1, 13] ∧
    (allAnomalyKinds.map (fun k => anomalyKindCount k rows)).sum = 169 ∧
    (allAnomalyKinds.map (fun k => anomalyKindWeighted k rows)).sum = 170 ∧
    (rows.filter fun r => isCanonicalTemporalPair r.observed r.comparison).length = 0 ∧
    (rows.filter fun r => classifyTemporalPair r.observed r.comparison == .invalidInput).length = 0 := by
  decide +kernel

/-- Exactly 10 rows compare `"0"` against `""` (`count`-weighted total: `14`). -/
theorem zero_vs_empty_count_eq_ten :
    (rows.filter fun r => r.observed == "0" && r.comparison == "").length = 10 ∧
    (rows.filter fun r => classifyTemporalPair r.observed r.comparison == .zeroVsEmpty).length = 10 ∧
    totalWeighted (rows.filter fun r => classifyTemporalPair r.observed r.comparison == .zeroVsEmpty) = 14 := by
  decide +kernel

private theorem all_rows_not_canonical_bool :
    rows.all (fun r => !isCanonicalTemporalPair r.observed r.comparison) = true := by
  decide +kernel

/-- None of the 179 embedded rows classifies as a canonical lowercase Roman-to-Arabic pair. -/
theorem all_rows_classify_non_canonical :
    ∀ r ∈ rows, ∀ n : Nat, classifyTemporalPair r.observed r.comparison ≠ .canonicalRoman n := by
  intro r hr n hcan
  have h := List.all_eq_true.mp all_rows_not_canonical_bool r hr
  simp [isCanonicalTemporalPair, hcan] at h

/-- Non-canonical anomalies occur in both English and Traditional Chinese editions,
so neither side can be treated as uniformly clean. -/
theorem both_languages_have_anomalies :
    (∃ r ∈ rows, r.language = .en ∧ ∃ k, classifyTemporalPair r.observed r.comparison = .anomaly k) ∧
    (∃ r ∈ rows, r.language = .zhHant ∧ ∃ k, classifyTemporalPair r.observed r.comparison = .anomaly k) := by
  have hen : (⟨"102A", .en, "s25_2A_b", "a", "b", 1⟩ : Row) ∈ rows := by
    simp [rows, batch0]
  have hzh : (⟨"112", .zhHant, "s9A_1_1_A_1", "I", "1", 1⟩ : Row) ∈ rows := by
    simp [rows, batch0]
  exact ⟨⟨_, hen, rfl, .letterShift, by decide⟩,
    ⟨_, hzh, rfl, .uppercaseRoman, by decide⟩⟩

/-- Key positive and negative boundary contrasts for `classifyTemporalPair` and `parseCanonicalRoman?`. -/
theorem positive_and_negative_contrasts :
    classifyTemporalPair "i" "1" = .canonicalRoman 1 ∧
    classifyTemporalPair "iv" "4" = .canonicalRoman 4 ∧
    classifyTemporalPair "l" "50" = .canonicalRoman 50 ∧
    classifyTemporalPair "I" "1" = .anomaly .uppercaseRoman ∧
    classifyTemporalPair "iiii" "4" = .anomaly .other ∧
    classifyTemporalPair "vii" "8" = .anomaly .other ∧
    classifyTemporalPair "0" "" = .zeroVsEmpty ∧
    classifyTemporalPair "01" "1" = .anomaly .other ∧
    classifyTemporalPair "3a" "3A" = .anomaly .caseDifference ∧
    classifyTemporalPair "ia" "1a" = .anomaly .romanPlusLetter ∧
    classifyTemporalPair "1A" "1" = .anomaly .droppedLetterSuffix ∧
    classifyTemporalPair "b,c" "b" = .anomaly .commaJoined ∧
    classifyTemporalPair "2" "4" = .anomaly .numericShift ∧
    classifyTemporalPair "a" "b" = .anomaly .letterShift ∧
    classifyTemporalPair "2A" "2A" = .anomaly .identicalRaw ∧
    classifyTemporalPair "" "" = .invalidInput ∧
    parseCanonicalRoman? "iiii" = none ∧
    parseCanonicalRoman? "I" = none ∧
    parseCanonicalRoman? "" = none ∧
    parseCanonicalRoman? "l" = some 50 := by
  decide

end HKLaw.TemporalLabelAnomalies
