import HKLaw.Charter

/-!
# One conditional proposition in its source context

The application fact `scope` includes identification, time, version and external
qualifications stated in the accompanying evidence. It is never inferred from the
catalogue. Observations and exclusions are specific to one reading and scenario.
-/
namespace HKLaw.Community
open Charter

structure Reading where
  chapter : String
  anchor : String
  edition : String
  pinpoint : String
  actor : String
  mode : Mode
  action : String
  condition : Guard
  exception : Guard
  deriving Repr, Inhabited

def Reading.eval (r : Reading) (w : World) : Outcome :=
  outcome (conj (unique? w.facts "scope") (r.condition.eval w)) (r.exception.eval w)

/-- This equivalence is uniform in all contributions and all observations. -/
theorem engaged_iff (r : Reading) (w : World) :
    r.eval w = .engaged ↔ unique? w.facts "scope" = some true ∧
      r.condition.eval w = some true ∧ r.exception.eval w = some false := by
  unfold Reading.eval
  cases unique? w.facts "scope" with
  | none => cases r.condition.eval w with
    | none => simp [conj, outcome]
    | some b => cases b <;> simp [conj, outcome]
  | some s =>
    cases s <;> cases r.condition.eval w with
    | none => simp [conj, outcome]
    | some b =>
      cases b <;> cases r.exception.eval w with
      | none => simp [conj, outcome]
      | some e => cases e <;> simp [conj, outcome]

theorem no_scope_no_engagement (r : Reading) (w : World) (h : unique? w.facts "scope" = none) :
    r.eval w ≠ .engaged := by
  intro yes
  have known := ((engaged_iff r w).mp yes).1
  simp [h] at known

theorem unresolved_exception (r : Reading) (w : World)
    (a : unique? w.facts "scope" = some true) (b : r.condition.eval w = some true)
    (c : r.exception.eval w = none) : r.eval w = .unknown := by
  simp [Reading.eval, a, b, c, conj, outcome]

end HKLaw.Community
