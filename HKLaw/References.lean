import HKLaw.Basic

/-!
# Two readings of a cross-reference · 法律原因引用與法律後果引用

These are analytical categories, not a presumption about Hong Kong law.
The imported result may be any value. An unavailable result here says
nothing about independent routes to that result. The editor supplies the
adaptation of facts to the target's requirements, including any exceptions.
See docs/REFERENCES.md for the provenance of each proposed reading.
-/

namespace HKLaw

inductive Reading where
  | ground
  | consequence
  deriving Repr, DecidableEq, BEq

/-- Other reference functions remain outside the two-way test. -/
def Role.reading? : Role → Option Reading
  | .ground => some .ground
  | .consequence => some .consequence
  | _ => none

namespace Reading

/-- Both readings require the source's own conditions. Only ground
incorporation additionally requires the target's conditions. -/
def permits (r : Reading) (source target : Bool) : Bool :=
  match r with
  | .ground => source && target
  | .consequence => source

def applyTo (r : Reading) (source target : Bool) (effect : α) : Option α :=
  if r.permits source target then some effect else none

theorem ground_implies_consequence (s t : Bool) (effect : α)
    (h : applyTo .ground s t effect = some effect) :
    applyTo .consequence s t effect = some effect := by
  cases s <;> cases t <;> simp_all [applyTo, permits]

/-- The exact fact pattern that distinguishes the two readings, for any result. -/
theorem differ_iff (s t : Bool) (effect : α) :
    applyTo .ground s t effect ≠ applyTo .consequence s t effect ↔
      s = true ∧ t = false := by
  cases s <;> cases t <;> simp [applyTo, permits]

/-- If the facts always satisfy the target whenever they satisfy the source,
observing results alone cannot identify which reading the drafter intended. -/
theorem agree_on_domain_iff (source target : α → Bool) (effect : β) :
    (∀ x, applyTo .ground (source x) (target x) effect =
      applyTo .consequence (source x) (target x) effect) ↔
    (∀ x, source x = true → target x = true) := by
  constructor
  · intro h x hs
    have he := h x
    cases ht : target x with
    | false => simp [applyTo, permits, hs, ht] at he
    | true => rfl
  · intro h x
    cases hs : source x with
    | false => simp [applyTo, permits]
    | true => simp [applyTo, permits, h x hs]

/-- If only selected target conditions are imported, the result lies between
the all-conditions and no-additional-conditions readings. -/
theorem partial_between (s retained omitted : Bool) :
    (permits .ground s (retained && omitted) = true →
      permits .ground s retained = true) ∧
    (permits .ground s retained = true →
      permits .consequence s (retained && omitted) = true) := by
  cases s <;> cases retained <;> cases omitted <;> decide

end Reading

/-- An absent reading is different from a failed trigger. -/
def evaluateRole (role : Role) (s t : Bool) : Option Bool :=
  role.reading?.map fun r => r.permits s t

theorem unresolved_iff (r : Role) (s t : Bool) :
    evaluateRole r s t = none ↔ r ≠ .ground ∧ r ≠ .consequence := by
  cases r <;> simp [evaluateRole, Role.reading?]

theorem failed_ground_is_a_result :
    evaluateRole .ground true false = some false ∧
    evaluateRole .consequence true false = some true := by decide

end HKLaw
