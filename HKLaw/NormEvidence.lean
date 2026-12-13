import HKLaw.Norms

/-!
# Conditional operations at specific paired positions

The compact groups in NormData share identical English and Chinese operand
sets respectively. Each group has a kernel-checked equality for the result,
including components that must be withheld, and a checked number of locations.
The native join verifies the source coordinates separately. A textual operand
and a legal conclusion have different types.
-/
namespace HKLaw.Norms

structure Location where
  chapter : String
  path : String
  englishEdition : Nat
  englishPosition : Nat
  chinesePosition : Nat
  deriving Repr

/-- Chinese follows English in the pinned serial order. -/
def Location.chineseEdition (p : Location) : Nat := p.englishEdition + 1

structure Group where
  en : Operands
  tc : Operands
  reading : Operands
  positions : List Location
  size : Nat
  supported : pair en tc = reading ∧ reading.nonempty = true
  counted : positions.length = size ∧ 0 < size

theorem Group.both_forms (g : Group) (f : Form) :
    g.reading.form = some f ↔ g.en.form = some f ∧ g.tc.form = some f := by
  rw [← g.supported.1]
  exact agreed _ _ _

theorem Group.both_ages (g : Group) (a : Age) :
    g.reading.age = some a ↔ g.en.age = some a ∧ g.tc.age = some a := by
  rw [← g.supported.1]
  exact agreed _ _ _

theorem Group.both_periods (g : Group) (n : Nat) :
    g.reading.days = some n ↔ g.en.days = some n ∧ g.tc.days = some n := by
  rw [← g.supported.1]
  exact agreed _ _ _

theorem counted_locations (gs : List Group) :
    (gs.flatMap Group.positions).length = (gs.map Group.size).sum := by
  induction gs with
  | nil => rfl
  | cons g tail ih => simp [g.counted.1, ih]

structure Instance where
  location : Location
  reading : Operands
  deriving Repr

def matching (gs : List Group) (chapter path : String) : List Instance :=
  gs.flatMap fun g =>
    g.positions.filterMap fun p =>
      if p.chapter == chapter && p.path == path then some ⟨p, g.reading⟩ else none

/-- Use a unique location only. A definition's digest is part of its path. -/
def atAddress (gs : List Group) (chapter path : String) : Option Instance :=
  match matching gs chapter path with
  | [item] => some item
  | _ => none

end HKLaw.Norms
