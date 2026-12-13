import Std

/-!
# A single bilingual exchange of numeric labels

The input is a pair of sequences of selected HKLM ref texts, still including
their headings, wrappers and whitespace. XML selection and edition identity
are checked separately by scripts/exchange.py. A signature preserves case
and parentheses. It does not assert which instrument or provision is meant.
-/

namespace HKLaw.Exchange

abbrev Signature := List Char

private def blank (c : Char) : Bool :=
  c == ' ' || c == '\n' || c == '\t' || c == '\r'

private def english (head : Signature) : Bool :=
  head ∈ ["section".toList, "sections".toList, "regulation".toList, "regulations".toList,
          "rule".toList, "rules".toList, "article".toList, "articles".toList]

/-- Strip only the label forms needed by the pinned fragment set. -/
private def unwrap (s : Signature) : Signature :=
  let cs := s.dropWhile blank
  let body := if (cs.head?.map Char.isAlpha).getD false then
      let (head, tail) := cs.span Char.isAlpha
      let lower := match head with
        | c :: rest => c.toLower :: rest
        | [] => []
      if english lower && (tail.head?.map blank).getD false then tail else []
    else cs
  let compact := body.filter (fun c => !blank c)
  let front := match compact with
    | '第' :: more => more
    | _ => compact
  match front.getLast? with
  | some '條' | some '款' => front.dropLast
  | _ => front

/-- A series of non-empty alphanumeric parenthesized components. -/
private def suffixes : Nat → Signature → Bool
  | _, [] => true
  | fuel + 1, '(' :: tail =>
    let (token, rest) := tail.span Char.isAlphanum
    match rest with
    | ')' :: more => !token.isEmpty && token.length ≤ 10 && suffixes fuel more
    | _ => false
  | _, _ => false

private def valid (cs : Signature) : Bool :=
  match cs with
  | '(' :: _ => suffixes 6 cs
  | c :: _ =>
    let (letters, rest) := (cs.dropWhile Char.isDigit).span Char.isUpper
    c.isDigit && letters.length ≤ 5 && suffixes 5 rest
  | [] => false

/-- Parse a selected label. Fail rather than silently dropping a malformed input. -/
def signature (raw : String) : Option Signature :=
  let cs := unwrap raw.toList
  if valid cs then some cs else none

/-- Each right occurrence can cancel just one matching left occurrence. -/
def residual (left right : List Signature) : List Signature := right.foldl List.erase left

theorem residual_count (a : Signature) (left right : List Signature) :
    (residual left right).count a = left.count a - right.count a := by
  induction right generalizing left with
  | nil => simp [residual]
  | cons b bs ih =>
    change (residual (left.erase b) bs).count a = _
    rw [ih, List.count_erase, List.count_cons]
    omega

theorem residual_order (a : Signature) {en en' tc tc' : List Signature}
    (left : en.Perm en') (right : tc.Perm tc') :
    (residual en tc).count a = (residual en' tc').count a := by
  rw [residual_count, residual_count, left.count_eq a, right.count_eq a]

def unmatched (en tc : List Signature) : Option (Signature × Signature) :=
  match residual en tc, residual tc en with
  | [a], [b] => some (a, b)
  | _, _ => none

/-- Every successful result has exactly one excess copy on each indicated
side and no other multiplicity difference. -/
theorem unmatched_counts {en tc : List Signature} {a b : Signature}
    (h : unmatched en tc = some (a, b)) (s : Signature) :
    en.count s - tc.count s = (if a == s then 1 else 0) ∧
    tc.count s - en.count s = (if b == s then 1 else 0) := by
  unfold unmatched at h
  split at h
  · rename_i x y hx hy
    simp only [Option.some.injEq, Prod.mk.injEq] at h
    obtain ⟨rfl, rfl⟩ := h
    rw [← residual_count, ← residual_count, hx, hy, List.count_singleton, List.count_singleton]
    exact ⟨rfl, rfl⟩
  · contradiction

theorem unmatched_distinct {en tc : List Signature} {a b : Signature}
    (h : unmatched en tc = some (a, b)) : a ≠ b := by
  rintro rfl
  have counts := unmatched_counts h a
  simp at counts
  omega

def exchange (englishLabels chineseLabels : List String) : Option (Signature × Signature) := do
  let en ← englishLabels.mapM signature
  let tc ← chineseLabels.mapM signature
  unmatched en tc

/-- The two expected labels are conclusions checked against the entire pair,
not arguments supplied to the matching algorithm. -/
structure Witness where
  chapter : String
  version : String
  temporalId : String
  level : String
  en : List String
  tc : List String
  observed : String
  comparison : String
  checked : exchange en tc = some (observed.toList, comparison.toList)

theorem examples :
    exchange ["section 27A(3)"] ["第27(3)條"] = some ("27A(3)".toList, "27(3)".toList) ∧
    exchange ["section 64", "section 481(1)"] ["第483(1)條", "第64條"] =
      some ("481(1)".toList, "483(1)".toList) := by decide +kernel

theorem controls :
    exchange ["sections\n   3(3)", "(4)"] ["第3(3)", "4條"] = some ("(4)".toList, "4".toList) ∧
    exchange ["rule 5(l)", "5(l)", "5(1)"] ["第5(1)條", "5(l)", "5(1)"] =
      some ("5(l)".toList, "5(1)".toList) ∧
    exchange ["1", "2"] ["2", "1"] = none ∧
    exchange ["1", "1"] ["2", "2"] = none ∧
    exchange ["1"] ["1", "2"] = none ∧
    exchange ["section 1(a"] ["2"] = none := by decide +kernel

end HKLaw.Exchange
