import HKLaw.Days

/-!
# Conditional rule forms in paired Hong Kong legislative texts

The two operands come from independently scanned sources at one aligned location.
Matching words do not resolve a question of meaning. Conditions, exceptions,
authority, purpose and proof of the facts are independent inputs. These are
small models of a specified reading of one clause. They do not assess a person.
See docs/NORMS.md for the grammar, counterexamples and source limitations.
-/
namespace HKLaw.Norms

inductive Form where
  | duty | ban | power | right | fiction | offence | means | includes | excludes
  deriving Repr, DecidableEq, BEq, Inhabited

inductive Age where
  | below (years : Nat)
  | reached (years : Nat)
  deriving Repr, DecidableEq, BEq, Inhabited

def Age.test : Age → Nat → Bool
  | .below n, x => decide (x < n)
  | .reached n, x => decide (n ≤ x)

/-- An English or Chinese projection. Multiple hits for a single family are withheld. -/
structure Operands where
  form : Option Form := none
  days : Option Nat := none
  age : Option Age := none
  deriving Repr, DecidableEq, Inhabited

def agree {α : Type} [DecidableEq α] (l r : Option α) : Option α :=
  if l = r then l else none

theorem agreed {α : Type} [DecidableEq α] (l r : Option α) (x : α) :
    agree l r = some x ↔ l = some x ∧ r = some x := by
  unfold agree
  split <;> simp_all <;> grind

theorem symmetric {α : Type} [DecidableEq α] (l r : Option α) :
    agree l r = agree r l := by
  by_cases h : l = r
  · simp [h]
  · simp [agree, h, Ne.symm h]

def pair (a b : Operands) : Operands :=
  ⟨agree a.form b.form, agree a.days b.days, agree a.age b.age⟩

theorem either_order (a b : Operands) : pair a b = pair b a := by
  unfold pair
  rw [symmetric a.form b.form, symmetric a.days b.days, symmetric a.age b.age]

def Operands.nonempty (r : Operands) : Bool :=
  r.form.isSome || r.days.isSome || r.age.isSome

/-- An assertion of the legal reading is separate from finding a text pattern.
True for conditions means ALL required conditions, not only those in one sentence. -/
structure Review where
  versionAndAuthority : Option Bool := none
  readingConfirmed : Option Bool := none
  preconditions : Option Bool := none
  exceptionApplies : Option Bool := none
  deriving Repr

def Review.cleared (r : Review) : Bool :=
  r.versionAndAuthority == some true && r.readingConfirmed == some true &&
  r.preconditions == some true && r.exceptionApplies == some false

theorem cleared_iff (r : Review) :
    r.cleared = true ↔ r.versionAndAuthority = some true ∧ r.readingConfirmed = some true ∧
      r.preconditions = some true ∧ r.exceptionApplies = some false := by
  simp [Review.cleared, and_assoc]

inductive Consequence where
  | required | forbidden | empowered | entitled | deemed | offenceElements
  deriving Repr, DecidableEq, BEq, Inhabited

/-- The fact supplied for this clause's action is deliberately absent here.
For example, having a power does not mean that it has been exercised. -/
def consequence (r : Review) (xs : Operands) : Option Consequence :=
  if !r.cleared then none else
    match xs.form with
    | some .duty => some .required
    | some .ban => some .forbidden
    | some .power => some .empowered
    | some .right => some .entitled
    | some .fiction => some .deemed
    | some .offence => some .offenceElements
    | _ => none

/-- Test performance only of this particular duty or prohibition. The fact
must already include the precise person, act, object and time. -/
def conforms (r : Review) (xs : Operands) (performed : Option Bool) : Option Bool :=
  match consequence r xs with
  | some .required => performed
  | some .forbidden => performed.map (!·)
  | _ => none

theorem no_inference_from_missing_review (xs : Operands) : consequence {} xs = none := rfl

theorem cannot_treat_power_as_duty (r : Review) (x : Operands) (f : Option Bool)
    (h : x.form = some .power) : conforms r x f = none := by
  simp [conforms, consequence, h]

theorem duty_requires_both_texts (a b : Operands) (r : Review) :
    consequence r (pair a b) = some .required ↔
    r.cleared = true ∧ a.form = some .duty ∧ b.form = some .duty := by
  rw [← agreed a.form b.form Form.duty]
  simp only [consequence, pair]
  cases r.cleared <;> cases agree a.form b.form with
  | none => decide
  | some f => cases f <;> decide

/-- The right side of an exhaustive definition is tested in both directions.
For inclusion and exclusion only a positive instance supplies information.
More complex clauses must remain unconfirmed. -/
def membership (r : Review) (x : Operands) (rhs : Option Bool) : Option Bool :=
  if !r.cleared then none else
    match x.form, rhs with
    | some .means, t => t
    | some .includes, some true => some true
    | some .excludes, some true => some false
    | _, _ => none

theorem open_definition (r : Review) (x : Operands)
    (h : x.form = some .includes ∨ x.form = some .excludes) :
    membership r x (some false) = none := by
  rcases h with h | h <;> simp [membership, h]

theorem age_partition (years age : Nat) :
    (Age.below years).test age = !(Age.reached years).test age := by
  by_cases h : age < years
  · simp [Age.test, h, Nat.not_le_of_gt h]
  · simp [Age.test, h, Nat.le_of_not_lt h]

/-- Evaluates the comparator alone. The caller must establish whose completed
years, the relevant date and the legal function of the comparison. -/
def ageOperand (r : Review) (x : Operands) (years : Option Nat) : Option Bool := do
  if !r.cleared then none else return (← x.age).test (← years)

/-- Only after confirming that the entire definition is the age condition. -/
def ageDefinition (r : Review) (x : Operands) (years : Option Nat)
    (onlyAge : Option Bool) : Option Bool :=
  if onlyAge == some true then membership r x (ageOperand r x years) else none

/-- The day after the triggering event is at index 1. Do not borrow a court
calendar unless the applicable venue is in fact a covered court office. -/
def lastDay (r : Review) (x : Operands) (s : Days.Scope)
    (calendar : List (Option Days.Day)) : Option Nat := do
  if !r.cleared then none else
    Days.guarded s (.withinDays (← x.days)) calendar

theorem no_date_by_default (x : Operands) (s : Days.Scope) (ds : List (Option Days.Day)) :
    lastDay {} x s ds = none := rfl

theorem no_date_on_disagreement (a b : Operands) (h : a.days ≠ b.days)
    (r : Review) (s : Days.Scope) (ds : List (Option Days.Day)) :
    lastDay r (pair a b) s ds = none := by
  simp [lastDay, pair, agree, h]

theorem no_date_if_displaced (x : Operands) (r : Review) (s : Days.Scope)
    (h : s.contraryIntention = some true) (ds : List (Option Days.Day)) :
    lastDay r x s ds = none := by
  cases x with
  | mk f n a => cases n <;> simp [lastDay, Days.contraryIntentionStops s _ _ h]

/-- Synthetic preconditions for exercising the algebra, not source findings. -/
def hypothetical : Review := ⟨some true, some true, some true, some false⟩

theorem adult_minor (age : Nat) :
    let a : Operands := ⟨some .means, none, some (.reached 18)⟩
    let m : Operands := ⟨some .means, none, some (.below 18)⟩
    ageDefinition hypothetical a (some age) (some true) = some (decide (18 ≤ age)) ∧
    ageDefinition hypothetical m (some age) (some true) = some (decide (age < 18)) :=
  ⟨rfl, rfl⟩

example :
    let delivery : Operands := ⟨some .duty, some 15, none⟩
    let s : Days.Scope := ⟨some true, some false, some true, some .ordinary⟩
    let days := List.replicate 14 (some ({} : Days.Day)) ++ [some { holiday := true }, some default]
    lastDay hypothetical delivery s days = some 16 ∧
    conforms hypothetical delivery none = none := by decide

end HKLaw.Norms
