import Std

/-!
# Local subsection references in the historical Companies Ordinance

A group is one source subsection with a nonempty collection of matches
in at least one language. Each language keeps repeated target labels.
Python verifies that the source section has precisely the consecutive
labels 1 through 'last' in both renderings before exporting a group.
Nothing here decides which text, if any, should govern a fact pattern.
-/

namespace HKLaw.Subsections

structure Group where
  sectionNo : Nat
  last : Nat
  source : Nat
  en : List Nat
  tc : List Nat
  deriving Repr, DecidableEq

def Group.valid (g : Group) : Bool :=
  decide (1 ≤ g.sectionNo ∧ g.sectionNo ≤ 921 ∧ 1 ≤ g.source ∧ g.source ≤ g.last) &&
    (g.en ++ g.tc).all fun n => decide (1 ≤ n ∧ n ≤ g.last)

/-- The size and two occurrence totals are checked along with each group.
Keeping blocks small bounds the cost of each kernel reduction. -/
structure Block where
  rows : List Group
  count : Nat
  enTotal : Nat
  tcTotal : Nat
  checked : rows.all Group.valid = true
  sizes : rows.length = count ∧
    (rows.map (fun r => r.en.length)).sum = enTotal ∧
    (rows.map (fun r => r.tc.length)).sum = tcTotal

theorem target_in_range (b : Block) (g : Group) (row : g ∈ b.rows)
    (n : Nat) (mentioned : n ∈ g.en ++ g.tc) : 1 ≤ n ∧ n ≤ g.last := by
  have checked := List.all_eq_true.mp b.checked g row
  simp only [Group.valid, Bool.and_eq_true] at checked
  exact of_decide_eq_true (List.all_eq_true.mp checked.2 n mentioned)

/-- A count of zero is distinct from unknown coverage. Here the consecutive
index is known. A label above the maximum, even in one language, fails. -/
example : Group.valid ⟨4, 6, 2, [4, 5], [4, 7]⟩ = false := by decide
example : Group.valid ⟨4, 6, 2, [4, 0], [4, 5]⟩ = false := by decide
example : Group.valid ⟨4, 6, 2, [4, 5], [4, 5]⟩ = true := by decide

/-- A discrepancy in extracted numbers can coexist with in-range targets.
This reflects the raw section 303(1) rendering. See docs/SUBSECTIONS.md. -/
theorem mismatch_can_pass :
    let g : Group := ⟨303, 5, 1, [4], [3, 4]⟩
    g.valid = true ∧ g.en ≠ g.tc := by decide

end HKLaw.Subsections
