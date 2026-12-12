import Std

/-!
# What a cycle does and does not show · 循環引用的界限

These Boolean equations are logical counterexamples, not translations of
any Hong Kong definition. Each uses a two-way dependency. The statutory
terms and the lexical graph are documented in docs/DEFINITIONS.md.
-/

namespace HKLaw.Definitions

/-- Merely repeating each other can leave two models. -/
def mutualReuse (a b : Bool) : Prop := a = b ∧ b = a

theorem two_consistent_readings :
    mutualReuse false false ∧ mutualReuse true true :=
  ⟨⟨rfl, rfl⟩, ⟨rfl, rfl⟩⟩

/-- An outside fact can determine both terms without breaking the cycle.
Compare two different outside facts, each with the same dependency graph. -/
def grounded (evidence a b : Bool) : Prop :=
  a = (evidence || b) ∧ b = (evidence && a)

theorem grounded_iff (fact a b : Bool) :
    grounded fact a b ↔ a = fact ∧ b = fact := by
  cases fact <;> cases a <;> cases b <;> simp [grounded]

theorem grounded_unique {fact a b c d : Bool}
    (one : grounded fact a b) (two : grounded fact c d) : a = c ∧ b = d := by
  rw [grounded_iff] at one two
  exact ⟨one.1.trans two.1.symm, one.2.trans two.2.symm⟩

/-- Negative dependence can produce a different outcome on the same graph. -/
theorem negative_cycle_impossible (a b : Bool) : ¬ (a = !b ∧ b = a) := by
  cases a <;> cases b <;> decide

/-- A missing fact is represented separately from evidence of absence. -/
def observed (evidence : Option Bool) : Option (Bool × Bool) :=
  evidence.map fun e => (e, e)

theorem unknown_distinguished :
    observed none ≠ observed (some false) ∧ observed none ≠ observed (some true) := by decide

end HKLaw.Definitions
