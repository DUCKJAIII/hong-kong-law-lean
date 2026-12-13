import HKLaw.Basic

/-!
# Conditional readings of the Basic Law

The combinations use strong Kleene logic. A missing observation stays unknown.
A rule's effect labels the conclusion of that reading. Its evaluation tests the
premises, without deciding that the rule is legally controlling, or that a duty
was carried out. The article and the slug together identify a reading.
-/
namespace HKLaw.Charter

inductive Mode where
  | status | duty | power | prohibition | right | principle | procedure | definition | objective
  deriving Repr, DecidableEq, BEq, Inhabited

structure World where
  facts : List (String × Bool) := []
  numbers : List (String × Nat) := []
  deriving Repr, Inhabited

/-- Ambiguous inputs are rejected by the command-line reader. At the library
boundary a repeated key cannot by itself establish an observation either. -/
def unique? {α : Type} (xs : List (String × α)) (k : String) : Option α :=
  match xs.filter (·.1 == k) with
  | [(_, x)] => some x
  | _ => none

inductive Guard where
  | yes | no | fact (k : String)
  | neg (a : Guard)
  | both (a b : Guard)
  | either (a b : Guard)
  | atLeast (k : String) (n : Nat)
  | atMost (k : String) (n : Nat)
  | equalTo (k : String) (n : Nat)
  | share (count total : String) (p q : Nat)
  | atMostShare (count total : String) (p q : Nat)
  | majority (count total : String)
  | sumEq (total : String) (parts : List String)
  deriving Repr, Inhabited

def Guard.all (gs : List Guard) : Guard := gs.foldr .both .yes
def Guard.any (gs : List Guard) : Guard := gs.foldr .either .no

def conj : Option Bool → Option Bool → Option Bool
  | some false, _ | _, some false => some false
  | some true, some true => some true
  | _, _ => none

def disj : Option Bool → Option Bool → Option Bool
  | some true, _ | _, some true => some true
  | some false, some false => some false
  | _, _ => none

/-- The input count is a subset of the denominator. Ill-formed counts or
fractions give no answer. Products avoid decimal rounding at a boundary. -/
def ratio (n d : Option Nat) (p q : Nat) (test : Nat → Nat → Bool) : Option Bool := do
  let x ← n
  let y ← d
  if 0 < y ∧ x ≤ y ∧ 0 < q ∧ p ≤ q then some (test (x * q) (y * p)) else none

def sumKnown (w : World) : List String → Option Nat
  | [] => some 0
  | k :: ks => do return (← unique? w.numbers k) + (← sumKnown w ks)

def equalKnown (a b : Option Nat) : Option Bool := do return (← a) == (← b)

def Guard.eval (g : Guard) (w : World) : Option Bool :=
  match g with
  | .yes => some true
  | .no => some false
  | .fact k => unique? w.facts k
  | .neg a => (a.eval w).map (!·)
  | .both a b => conj (a.eval w) (b.eval w)
  | .either a b => disj (a.eval w) (b.eval w)
  | .atLeast k n => (unique? w.numbers k).map (fun x => decide (n ≤ x))
  | .atMost k n => (unique? w.numbers k).map (fun x => decide (x ≤ n))
  | .equalTo k n => (unique? w.numbers k).map (· == n)
  | .share n d p q =>
    ratio (unique? w.numbers n) (unique? w.numbers d) p q (fun x y => decide (x ≥ y))
  | .atMostShare n d p q =>
    ratio (unique? w.numbers n) (unique? w.numbers d) p q (fun x y => decide (x ≤ y))
  | .majority n d =>
    ratio (unique? w.numbers n) (unique? w.numbers d) 1 2 (fun x y => decide (x > y))
  | .sumEq total parts => equalKnown (unique? w.numbers total) (sumKnown w parts)

structure Rule where
  article : Nat
  slug : String
  actor : String
  mode : Mode
  action : String
  trigger : Guard
  exception : Guard
  deriving Repr, Inhabited

inductive Outcome where
  | engaged | excluded | outside | unknown
  deriving Repr, DecidableEq, BEq, Inhabited

def outcome : Option Bool → Option Bool → Outcome
  | some false, _ => .outside
  | some true, some true => .excluded
  | some true, some false => .engaged
  | _, _ => .unknown

def Rule.eval (r : Rule) (w : World) : Outcome :=
  outcome (r.trigger.eval w) (r.exception.eval w)

def lookup (rs : List Rule) (article : Nat) (slug : String) : Option Rule :=
  rs.find? fun r => r.article == article && r.slug == slug

def run (rs : List Rule) (article : Nat) (slug : String) (w : World) : Option Outcome :=
  (lookup rs article slug).map (·.eval w)

theorem engaged_iff (r : Rule) (w : World) :
    r.eval w = .engaged ↔ r.trigger.eval w = some true ∧ r.exception.eval w = some false := by
  unfold Rule.eval
  cases r.trigger.eval w with
  | none => simp [outcome]
  | some b => cases b <;> cases r.exception.eval w with
    | none => simp [outcome]
    | some c => cases c <;> simp [outcome]

theorem open_exception (r : Rule) (w : World)
    (a : r.trigger.eval w = some true) (b : r.exception.eval w = none) :
    r.eval w = .unknown := by simp [Rule.eval, a, b, outcome]

theorem impossible_ratio (n d p q : Nat) (f : Nat → Nat → Bool) (h : d < n ∨ d = 0) :
    ratio (some n) (some d) p q f = none := by
  rcases h with h | rfl
  · simp [ratio, Nat.not_le_of_gt h]
  · simp [ratio]

end HKLaw.Charter
