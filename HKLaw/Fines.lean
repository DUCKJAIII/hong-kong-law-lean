import Std

/-!
Criminal Procedure Ordinance (Cap. 221), ss. 101F, 101J, 113B–113C and Schedule 8.
https://www.elegislation.gov.hk/hk/cap221/s113B
https://www.elegislation.gov.hk/hk/cap221/s113C
https://www.elegislation.gov.hk/hk/cap221/sch8

Whole Hong Kong dollars. All legal applicability, exception, comparison and
date premises belong to the caller. See docs/FINES.md for the dated source.
-/
namespace HKLaw.Fines

/-- Schedule 8, in the edition used by this project. -/
def amount : Nat → Option Nat
  | 1 => some 2000
  | 2 => some 5000
  | 3 => some 10000
  | 4 => some 25000
  | 5 => some 50000
  | 6 => some 100000
  | _ => none

/-- A control from the Banking Ordinance, s. 132B and Thirteenth Schedule.
    https://www.elegislation.gov.hk/hk/cap155/sch13 -/
def bankTier : Nat → Option Nat
  | 1 => some 4000
  | 2 => some 10000
  | 3 => some 20000
  | 4 => some 50000
  | 5 => some 100000
  | 6 => some 200000
  | 7 => some 400000
  | 8 => some 1000000
  | 9 => some 2000000
  | _ => none

/-- Cap. 155 s. 101E(5)(b) and a Cap. 221 level cannot be aligned by numeral. -/
theorem separateScales : bankTier 5 = some 100000 ∧ amount 5 = some 50000 ∧
    bankTier 5 ≠ amount 5 := by decide

inductive Role where
  | offence
  | delegated
  deriving DecidableEq, Repr

/-- A positive finding of ordinary status requires checking every exclusion.
    If several apply, any one suffices to block conversion under s. 113C. -/
inductive Kind where
  | ordinary | daily | timeUnit | measureUnit | personsOrObjects | fixed | unresolved
  deriving DecidableEq, Repr

/-- Section 113C(1)–(3), including the upper limit and the table's lower bound. -/
def monetaryLevel (n : Nat) (kind : Kind) : Option Nat :=
  if kind != .ordinary then none
  else if n = 0 then none
  else if n ≤ 2000 then some 1
  else if n ≤ 5000 then some 2
  else if n ≤ 10000 then some 3
  else if n ≤ 25000 then some 4
  else if n ≤ 50000 then some 5
  else if n ≤ 100000 then some 6
  else none

theorem excluded (n : Nat) (k : Kind) (h : k ≠ .ordinary) :
    monetaryLevel n k = none := by
  simp [monetaryLevel, h]

theorem monetaryDomain (n : Nat) :
    (monetaryLevel n .ordinary).isSome = true ↔ 1 ≤ n ∧ n ≤ 100000 := by
  simp [monetaryLevel]
  repeat' split
  all_goals simp <;> omega

/-- For this pair of dated tables, every converted amount covers the input. -/
theorem conversionBounds {n v : Nat} (h : (monetaryLevel n .ordinary).bind amount = some v) :
    1 ≤ n ∧ n ≤ v ∧ v ≤ 100000 := by
  simp [monetaryLevel] at h
  repeat' split at h
  all_goals simp [amount] at h <;> omega

inductive Expression where
  | level (index : Nat)
  | money (hkd : Nat) (kind : Kind)
  deriving DecidableEq, Repr

def scale : Expression → Option Nat
  | .level i => amount i
  | .money n k => (monetaryLevel n k).bind amount

/-- Require separate confirmation of the relevant law, date, conditions and role.
    A result records a statutory scale value, never an adjudicated sentence. -/
def reviewed (term : Expression) (applicable : Bool) (role : Option Role) :
    Option (Role × Nat) := do
  guard applicable
  let r ← role
  let n ← scale term
  return (r, n)

/-- Section 101J, conditional on amendment between offence and conviction.
    The legal comparison of entire penalties is an external judgment. -/
def amended {α : Type} (atOffence revised : α) (lighter : Option Bool) : Option α :=
  match lighter with
  | some true => some revised
  | some false => some atOffence
  | none => none

theorem noRole (term : Expression) (ok : Bool) : reviewed term ok none = none := by
  cases ok <;> rfl

theorem noApplication (term : Expression) (role : Option Role) :
    reviewed term false role = none := rfl

/-- A wording cue is deliberately a different type from the legal role. -/
inductive Cue where
  | liability | prescription | context
  deriving DecidableEq, Repr

structure Occurrence where
  chapter : String
  version : String
  source : String
  ordinal : Nat
  level : Nat
  hkd : Nat
  cue : Cue
  flags : String
  deriving Repr

def consistent (r : Occurrence) : Bool :=
  decide (0 < r.ordinal ∧ amount r.level = some r.hkd)

structure Block where
  rows : List Occurrence
  count : Nat
  checked : rows.length = count ∧ rows.all consistent = true

theorem Block.sound (b : Block) (r : Occurrence) (h : r ∈ b.rows) :
    0 < r.ordinal ∧ amount r.level = some r.hkd := by
  have valid := List.all_eq_true.mp b.checked.2 r h
  exact of_decide_eq_true valid

example : reviewed (.level 5) true (some .delegated) = some (.delegated, 50000) := by decide
example : reviewed (.money 2001 .ordinary) true (some .offence) =
    some (.offence, 5000) := by decide
example : reviewed (.money 2001 .fixed) true (some .offence) = none := by decide
example : monetaryLevel 100001 .ordinary = none := by decide
example : amended 5000 2000 (some true) = some 2000 := by decide
example : amended 5000 10000 (some false) = some 5000 := by decide
example : amended 5000 10000 none = none := by decide
example : [2000, 2001, 5000, 5001, 10000, 10001, 25000, 25001, 50000, 50001, 100000].map
    (fun n => monetaryLevel n .ordinary) =
    [some 1, some 2, some 2, some 3, some 3, some 4, some 4, some 5, some 5, some 6, some 6] := by
  decide

end HKLaw.Fines
