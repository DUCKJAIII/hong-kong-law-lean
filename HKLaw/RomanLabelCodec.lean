import Std

/-!
# Shared canonical lowercase Roman numeral codec · 共用標準小寫羅馬數字雙向編解碼器

Shared round-trip lowercase Roman numeral encoder/decoder (`1..3999`) and canonical
Arabic decimal parser used by the `temporal_label` Tier 2 screening modules (`#51`
for the `179` non-canonical contrast rows and `#52` for the `2,572` canonical
Roman-to-Arabic format rows across the `2,751` `temporal_label` rows in
`results/findings.tsv`, 7 December 2026 HKeL release `a06088fd2679d2bf48262ac6`).

* Source portal: Department of Justice, Hong Kong e-Legislation (`https://www.elegislation.gov.hk/`)
  via DATA.GOV.HK. Source intellectual property rights remain with the HKSAR Government
  and relevant organisations.
* Observed `'l'` ↔ `"50"` pairs (`19` rows across `11` chapters in `results/findings.tsv`,
  all `where` suffixes ending in `_50`) are XML `temporalId`/`name` contrasts consistent
  with lowercase Roman numeral encoding `50 = "l"` (`matchesCanonicalRoman "l" "50" = true`),
  even when the printed paragraph sits alphabetically between `(k)` and `(m)` (cf.
  `docs/ALIGNMENT.md`, `Cap. 442` s. 21(1)(l)).
* Under Cap. 1 s. 10B (`https://www.elegislation.gov.hk/hk/cap1/s10B`), both official
  languages are equally authentic; format contrasts in XML identifiers are not legal defects.
* Contains zero verbatim statutory quotations.
-/

namespace HKLaw.RomanLabelCodec

/-- Value of a canonical lowercase Roman numeral character. -/
def romanCharVal? : Char → Option Nat
  | 'i' => some 1
  | 'v' => some 5
  | 'x' => some 10
  | 'l' => some 50
  | 'c' => some 100
  | 'd' => some 500
  | 'm' => some 1000
  | _   => none

/-- Right-to-left subtractive Roman numeral accumulator `(prev, total)`. -/
def evalRomanRight : Nat → Nat → List Char → Option (Nat × Nat)
  | prev, total, [] => some (prev, total)
  | prev, total, c :: cs =>
    match romanCharVal? c with
    | none => none
    | some v =>
      if v < prev then
        evalRomanRight prev (total - v) cs
      else
        evalRomanRight v (total + v) cs

/-- Canonical lowercase Roman string for thousands digit `0..3`. -/
def thousandsStr : Nat → String
  | 1 => "m"
  | 2 => "mm"
  | 3 => "mmm"
  | _ => ""

/-- Canonical lowercase Roman string for hundreds digit `0..9`. -/
def hundredsStr : Nat → String
  | 1 => "c"
  | 2 => "cc"
  | 3 => "ccc"
  | 4 => "cd"
  | 5 => "d"
  | 6 => "dc"
  | 7 => "dcc"
  | 8 => "dccc"
  | 9 => "cm"
  | _ => ""

/-- Canonical lowercase Roman string for tens digit `0..9`. -/
def tensStr : Nat → String
  | 1 => "x"
  | 2 => "xx"
  | 3 => "xxx"
  | 4 => "xl"
  | 5 => "l"
  | 6 => "lx"
  | 7 => "lxx"
  | 8 => "lxxx"
  | 9 => "xc"
  | _ => ""

/-- Canonical lowercase Roman string for ones digit `0..9`. -/
def onesStr : Nat → String
  | 1 => "i"
  | 2 => "ii"
  | 3 => "iii"
  | 4 => "iv"
  | 5 => "v"
  | 6 => "vi"
  | 7 => "vii"
  | 8 => "viii"
  | 9 => "ix"
  | _ => ""

/-- Encode `1..3999` as canonical lowercase Roman numeral; `none` outside range. -/
def natToRoman? (n : Nat) : Option String :=
  if 1 ≤ n ∧ n ≤ 3999 then
    some (thousandsStr (n / 1000) ++ hundredsStr (n / 100 % 10) ++
          tensStr (n / 10 % 10) ++ onesStr (n % 10))
  else
    none

/-- Strict canonical lowercase Roman numeral decoder (`1..3999`).
Rejects empty strings, uppercase letters, whitespace, malformed repeats (`"iiii"`,
`"vv"`), and invalid subtractive pairs (`"ic"`) by round-tripping through `natToRoman?`. -/
def romanToNat? (s : String) : Option Nat :=
  match evalRomanRight 0 0 s.toList.reverse with
  | none => none
  | some (_, n) =>
    if natToRoman? n == some s then some n else none

/-- Parse a canonical non-empty Arabic decimal numeral (rejecting multi-digit leading zero). -/
def arabicToNat? (s : String) : Option Nat :=
  match s.toList with
  | [] => none
  | ['0'] => some 0
  | '0' :: _ => none
  | cs =>
    if cs.all Char.isDigit then
      some (cs.foldl (fun acc c => acc * 10 + (c.toNat - '0'.toNat)) 0)
    else
      none

/-- `true` iff `obs` is a canonical lowercase Roman numeral (`1..3999`),
`cmp` is a canonical Arabic numeral, and both denote the same integer. -/
def matchesCanonicalRoman (obs cmp : String) : Bool :=
  match romanToNat? obs, arabicToNat? cmp with
  | some r, some a => r == a
  | _, _ => false

/-- Symmetric check accepting `(roman, arabic)` in either column order. -/
def matchesCanonicalRomanEither (a b : String) : Bool :=
  matchesCanonicalRoman a b || matchesCanonicalRoman b a

/-- Every accepted canonical Roman numeral round-trips cleanly and lies in `1..3999`. -/
theorem roman_to_nat_valid (s : String) (n : Nat)
    (h : romanToNat? s = some n) :
    natToRoman? n = some s ∧ 1 ≤ n ∧ n ≤ 3999 := by
  unfold romanToNat? at h
  cases he : evalRomanRight 0 0 s.toList.reverse with
  | none =>
    simp [he] at h
  | some pair =>
    rcases pair with ⟨prev, val⟩
    simp [he] at h
    rcases h with ⟨hcanon, rfl⟩
    refine ⟨hcanon, ?_⟩
    unfold natToRoman? at hcanon
    split at hcanon
    · assumption
    · cases hcanon

private theorem eval_roman_right_append (a b : List Char) (p t : Nat) :
    evalRomanRight p t (a ++ b) =
      match evalRomanRight p t a with
      | none => none
      | some (p', t') => evalRomanRight p' t' b := by
  induction a generalizing p t with
  | nil => simp [evalRomanRight]
  | cons c cs ih =>
    simp only [List.cons_append, evalRomanRight]
    cases romanCharVal? c with
    | none => rfl
    | some v =>
      by_cases hv : v < p
      · simp [hv, ih]
      · simp [hv, ih]

private theorem eval_ones_spec (o : Nat) (ho : o < 10) :
    ∃ p, p ≤ 10 ∧ evalRomanRight 0 0 (onesStr o).toList.reverse = some (p, o) := by
  match o with
  | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 =>
    simp [onesStr, evalRomanRight, romanCharVal?]
  | n + 10 => omega

private theorem eval_tens_spec (t p acc : Nat) (ht : t < 10) (hp : p ≤ 10) :
    ∃ p', p' ≤ 100 ∧
      evalRomanRight p acc (tensStr t).toList.reverse = some (p', acc + 10 * t) := by
  match t with
  | 0 => exact ⟨p, by omega, by simp [tensStr, evalRomanRight]⟩
  | 1 => exact ⟨10, by omega, by simp [tensStr, evalRomanRight, romanCharVal?]; omega⟩
  | 2 => exact ⟨10, by omega, by simp [tensStr, evalRomanRight, romanCharVal?]; split <;> omega⟩
  | 3 => exact ⟨10, by omega, by simp [tensStr, evalRomanRight, romanCharVal?]; split <;> omega⟩
  | 4 => exact ⟨50, by omega, by simp [tensStr, evalRomanRight, romanCharVal?]; split <;> omega⟩
  | 5 => exact ⟨50, by omega, by simp [tensStr, evalRomanRight, romanCharVal?]; omega⟩
  | 6 => exact ⟨50, by omega, by simp [tensStr, evalRomanRight, romanCharVal?]; split <;> omega⟩
  | 7 => exact ⟨50, by omega, by simp [tensStr, evalRomanRight, romanCharVal?]; split <;> omega⟩
  | 8 => exact ⟨50, by omega, by simp [tensStr, evalRomanRight, romanCharVal?]; split <;> omega⟩
  | 9 => exact ⟨100, by omega, by simp [tensStr, evalRomanRight, romanCharVal?]; split <;> omega⟩
  | n + 10 => omega

private theorem eval_hundreds_spec (h p acc : Nat) (hh : h < 10) (hp : p ≤ 100) :
    ∃ p', p' ≤ 1000 ∧
      evalRomanRight p acc (hundredsStr h).toList.reverse = some (p', acc + 100 * h) := by
  match h with
  | 0 => exact ⟨p, by omega, by simp [hundredsStr, evalRomanRight]⟩
  | 1 => exact ⟨100, by omega, by simp [hundredsStr, evalRomanRight, romanCharVal?]; omega⟩
  | 2 => exact ⟨100, by omega, by simp [hundredsStr, evalRomanRight, romanCharVal?]; split <;> omega⟩
  | 3 => exact ⟨100, by omega, by simp [hundredsStr, evalRomanRight, romanCharVal?]; split <;> omega⟩
  | 4 => exact ⟨500, by omega, by simp [hundredsStr, evalRomanRight, romanCharVal?]; split <;> omega⟩
  | 5 => exact ⟨500, by omega, by simp [hundredsStr, evalRomanRight, romanCharVal?]; omega⟩
  | 6 => exact ⟨500, by omega, by simp [hundredsStr, evalRomanRight, romanCharVal?]; split <;> omega⟩
  | 7 => exact ⟨500, by omega, by simp [hundredsStr, evalRomanRight, romanCharVal?]; split <;> omega⟩
  | 8 => exact ⟨500, by omega, by simp [hundredsStr, evalRomanRight, romanCharVal?]; split <;> omega⟩
  | 9 => exact ⟨1000, by omega, by simp [hundredsStr, evalRomanRight, romanCharVal?]; split <;> omega⟩
  | n + 10 => omega

private theorem eval_thousands_spec (k p acc : Nat) (hk : k < 4) (hp : p ≤ 1000) :
    ∃ p', evalRomanRight p acc (thousandsStr k).toList.reverse = some (p', acc + 1000 * k) := by
  match k with
  | 0 => exact ⟨p, by simp [thousandsStr, evalRomanRight]⟩
  | 1 => exact ⟨1000, by simp [thousandsStr, evalRomanRight, romanCharVal?]; omega⟩
  | 2 => exact ⟨1000, by simp [thousandsStr, evalRomanRight, romanCharVal?]; split <;> omega⟩
  | 3 => exact ⟨1000, by simp [thousandsStr, evalRomanRight, romanCharVal?]; split <;> omega⟩
  | n + 4 => omega

/-- Every integer in `1..3999` encodes to a canonical lowercase Roman numeral that decodes back. -/
theorem nat_to_roman_to_nat (n : Nat) (hlo : 1 ≤ n) (hhi : n ≤ 3999) :
    ∃ r, natToRoman? n = some r ∧ romanToNat? r = some n := by
  let k := n / 1000
  let h := n / 100 % 10
  let t := n / 10 % 10
  let o := n % 10
  let r := thousandsStr k ++ hundredsStr h ++ tensStr t ++ onesStr o
  refine ⟨r, ?_, ?_⟩
  · simp [natToRoman?, hlo, hhi, r, k, h, t, o]
  · have hrev : r.toList.reverse =
        (onesStr o).toList.reverse ++ (tensStr t).toList.reverse ++
        (hundredsStr h).toList.reverse ++ (thousandsStr k).toList.reverse := by
      simp [r, String.toList_append, List.reverse_append, List.append_assoc]
    obtain ⟨po, hpo, ho⟩ := eval_ones_spec o (by omega)
    obtain ⟨pt, hpt, ht⟩ := eval_tens_spec t po o (by omega) hpo
    obtain ⟨ph, hph, hh⟩ := eval_hundreds_spec h pt (o + 10 * t) (by omega) hpt
    obtain ⟨pk, hk⟩ := eval_thousands_spec k ph (o + 10 * t + 100 * h) (by omega) hph
    have heval : evalRomanRight 0 0 r.toList.reverse = some (pk, n) := by
      rw [hrev]
      simp only [eval_roman_right_append, ho, ht, hh, hk]
      congr 2
      omega
    have henc : natToRoman? n = some r := by
      simp [natToRoman?, hlo, hhi, r, k, h, t, o]
    simp [romanToNat?, heval, henc]

/-- Canonical controls (including observed `'l'` ↔ `"50"` XML contrast) and malformed rejections. -/
theorem roman_codec_controls :
    matchesCanonicalRoman "i" "1" = true ∧
    matchesCanonicalRoman "iv" "4" = true ∧
    matchesCanonicalRoman "xiv" "14" = true ∧
    matchesCanonicalRoman "l" "50" = true ∧
    matchesCanonicalRoman "mmmcmxcix" "3999" = true ∧
    romanToNat? "" = none ∧
    romanToNat? "I" = none ∧
    romanToNat? "iiii" = none ∧
    romanToNat? "vv" = none ∧
    romanToNat? "ic" = none ∧
    natToRoman? 0 = none ∧
    natToRoman? 4000 = none ∧
    arabicToNat? "0" = some 0 ∧
    arabicToNat? "01" = none ∧
    arabicToNat? "" = none := by
  decide +kernel

end HKLaw.RomanLabelCodec
