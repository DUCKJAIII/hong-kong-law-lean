import Std

/-!
# Same-file lookups of explicit numbered references

A status belongs to the matched HKLM node or its containing section. A label is
a lookup key. It need not be a legal reference within this chapter at all. The
scanner's input, numbered scope and vetoes are described in docs/ADDRESSES.md.
-/

namespace HKLaw.Addresses

inductive State where
  | operational | pending | suspended | repealed | omitted
  | missing | ambiguous | noStatus
  deriving DecidableEq, Repr

inductive Result where
  | bothOperational | noExactKey | notUnique | checkStatus | different
  deriving DecidableEq, Repr

def classify (en tc : State) : Result :=
  if en = tc then
    match en with
    | .operational => .bothOperational
    | .missing => .noExactKey
    | .ambiguous => .notUnique
    | _ => .checkStatus
  else .different

theorem different_iff (en tc : State) :
    classify en tc = .different ↔ en ≠ tc := by
  cases en <;> cases tc <;> decide

theorem missing_iff (en tc : State) :
    classify en tc = .noExactKey ↔ en = .missing ∧ tc = .missing := by
  cases en <;> cases tc <;> decide

theorem operational_iff (en tc : State) :
    classify en tc = .bothOperational ↔ en = .operational ∧ tc = .operational := by
  cases en <;> cases tc <;> decide

/-- An underscore-separated key preserves alphanumeric labels, including suffixes. -/
structure Hit where
  chapter : String
  source : String
  target : String
  occurrences : Nat
  deriving Repr, DecidableEq

/-- A block groups hits with equal lookup results in each edition. -/
structure Block where
  en : State
  tc : State
  rows : List Hit
  count : Nat
  mentions : Nat
  checked : rows.length = count ∧
    (rows.map Hit.occurrences).sum = mentions ∧
    rows.all (fun row => decide (0 < row.occurrences)) = true

def Block.result (b : Block) : Result := classify b.en b.tc

theorem hits_nonempty (b : Block) (r : Hit) (h : r ∈ b.rows) : 0 < r.occurrences :=
  of_decide_eq_true (List.all_eq_true.mp b.checked.2.2 r h)

def groups (blocks : List Block) (outcome : Result) : Nat :=
  (blocks.map fun b => if b.result = outcome then b.count else 0).sum

/-- Repeal and a failed exact-key lookup are different observations. -/
example : classify .repealed .repealed = .checkStatus ∧
    classify .repealed .repealed ≠ .noExactKey := by decide

end HKLaw.Addresses
