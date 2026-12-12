import Std

/-!
# A reciprocal citation with an ordinary factual reading

2012 enacted text of Cap. 622 s.5(1)–(2), for Parts 9, 10 and 12.
https://www.cr.gov.hk/en/companies_ordinance/docs/part1-e.pdf#page=12

One route to an initial date only. Qualification (including ss.5(6)–(7)),
valid passage, delivery for registration and the declaration are assessed
facts. Excludes existing dormancy, transitional cases in ss.5(3)–(4) and
cessation in s.5(5). Days are comparable civil-day ordinals, not durations.
-/

namespace HKLaw.Dormancy

inductive Declaration where
  | deliveryDay
  | specifiedLater (day : Nat)
  | absent
  deriving Repr, DecidableEq

/-- The two routes in s.5(2)(a). A specified later day must be strictly later. -/
def declaredDay (delivery : Nat) : Declaration → Option Nat
  | .deliveryDay => some delivery
  | .specifiedLater day => if delivery < day then some day else none
  | .absent => none

theorem on_or_after {delivery day : Nat} {declaration : Declaration}
    (h : declaredDay delivery declaration = some day) : delivery ≤ day := by
  cases declaration with
  | deliveryDay =>
    simp [declaredDay] at h
    omega
  | specifiedLater d =>
    simp only [declaredDay] at h
    split at h
    · have equal : d = day := Option.some.inj h
      omega
    · contradiction
  | absent => simp [declaredDay] at h

/-- Given an actual delivery date, the resolution test in s.5(2) is
independent of any prior assumption about the company's dormant status. -/
structure Facts where
  qualified : Bool
  specialPassed : Bool
  directorsAuthorized : Bool
  delivery : Nat
  declaration : Declaration
  deriving Repr, DecidableEq

def resolutionDate (f : Facts) : Option Nat :=
  if f.directorsAuthorized then declaredDay f.delivery f.declaration else none

def startDate (f : Facts) : Option Nat :=
  if f.qualified && f.specialPassed then resolutionDate f else none

theorem start_not_before_delivery {f : Facts} {day : Nat}
    (h : startDate f = some day) : f.delivery ≤ day := by
  unfold startDate at h
  split at h
  · unfold resolutionDate at h
    split at h
    · exact on_or_after h
    · contradiction
  · contradiction

/-- Two equations corresponding to the two subsections. The reference back
to (1) identifies the purpose of the resolution in (2), not a new condition
that dormancy already exists. The interpretation is an explicit assumption. -/
def consistent (f : Facts) (resolution start : Option Nat) : Prop :=
  resolution = resolutionDate f ∧
  start = (if f.qualified && f.specialPassed then resolution else none)

theorem unique_pair (f : Facts) (r s : Option Nat) :
    consistent f r s ↔ r = resolutionDate f ∧ s = startDate f := by
  constructor
  · rintro ⟨hr, hs⟩
    subst r
    exact ⟨rfl, hs⟩
  · rintro ⟨hr, hs⟩
    subst r
    exact ⟨rfl, hs⟩

theorem solution_exists (f : Facts) :
    consistent f (resolutionDate f) (startDate f) := ⟨rfl, rfl⟩

example : startDate ⟨true, true, true, 10, .deliveryDay⟩ = some 10 := by decide
example : startDate ⟨true, true, true, 10, .specifiedLater 12⟩ = some 12 := by decide
example : startDate ⟨true, true, true, 10, .specifiedLater 9⟩ = none := by decide
example : startDate ⟨true, true, false, 10, .deliveryDay⟩ = none := by decide

end HKLaw.Dormancy
