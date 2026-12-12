import HKLaw.Current
import HKLaw.Incorporation

/-!
# Context cues for statutory references · 條文引用的文意線索

An automatic cue is an observation. Testing a ground or consequence reading
requires a separate choice of interpretation. See docs/ROLE-SCAN.md.
-/

namespace HKLaw.RoleScan

inductive Cue where
  | history | definition | conditions | consequence | quantity | procedure | mixed | unresolved
  deriving Repr, DecidableEq

inductive Channel where
  | tagged | plain
  deriving Repr, DecidableEq

/-- Analytical labels for comparison with the manually proposed readings. -/
def Cue.proposal : Cue → Role
  | .conditions => .ground
  | .consequence => .consequence
  | .definition => .definition
  | .procedure => .procedure
  | .mixed => .mixed
  | .history | .quantity | .unresolved => .review

/-- The final input represents independent acceptance of the proposed reading. -/
def hypothesis (en tc : Cue) (accepted : Bool) : Option Reading :=
  if accepted && decide (en = tc) then en.proposal.reading? else none

theorem automatic_only (en tc : Cue) : hypothesis en tc false = none := by
  simp [hypothesis]

theorem disagreement {en tc : Cue} (h : en ≠ tc) (accepted : Bool) :
    hypothesis en tc accepted = none := by
  simp [hypothesis, h]

theorem ground_iff (en tc : Cue) (accepted : Bool) :
    hypothesis en tc accepted = some .ground ↔
      accepted = true ∧ en = .conditions ∧ tc = .conditions := by
  cases en <;> cases tc <;> cases accepted <;> decide

theorem consequence_iff (en tc : Cue) (accepted : Bool) :
    hypothesis en tc accepted = some .consequence ↔
      accepted = true ∧ en = .consequence ∧ tc = .consequence := by
  cases en <;> cases tc <;> cases accepted <;> decide

/-- A location in the scanner's bounded text projection. The hash is supplied by Python. -/
structure Locator where
  cue : Cue
  channel : Channel
  block : Nat
  offset : Nat
  digest : String
  deriving Repr, DecidableEq

structure Example where
  chapter : String
  source : String
  target : String
  en : Locator
  tc : Locator
  deriving Repr, DecidableEq

def Example.reading (e : Example) (accepted : Bool) :=
  hypothesis e.en.cue e.tc.cue accepted

structure Counts where
  tagged : Nat
  plain : Nat
  history : Nat
  definition : Nat
  conditions : Nat
  consequence : Nat
  quantity : Nat
  procedure : Nat
  mixed : Nat
  unresolved : Nat
  deriving Repr, DecidableEq

def Counts.zero : Counts := ⟨0, 0, 0, 0, 0, 0, 0, 0, 0, 0⟩

def Counts.plus (a b : Counts) : Counts :=
  ⟨a.tagged + b.tagged, a.plain + b.plain, a.history + b.history,
   a.definition + b.definition, a.conditions + b.conditions, a.consequence + b.consequence,
   a.quantity + b.quantity, a.procedure + b.procedure,
   a.mixed + b.mixed, a.unresolved + b.unresolved⟩

def sum (rows : List Counts) : Counts := rows.foldr Counts.plus Counts.zero

def Counts.accounted (c : Counts) : Bool :=
  c.history ≤ c.tagged &&
    c.history + c.definition + c.conditions + c.consequence + c.quantity + c.procedure +
      c.mixed + c.unresolved == c.tagged + c.plain

structure Row where
  chapter : String
  language : SourceText.Language
  counts : Counts
  deriving Repr, DecidableEq

def Row.matchesEdition (r : Row) (d : Current.Document) : Bool :=
  r.chapter == d.edition.chapter && decide (r.language = d.language) &&
    r.counts.tagged == d.total && r.counts.accounted

/-- One partition check and one reconciliation against the linked inventory per edition. -/
structure Batch where
  inventory : Current.Block
  rows : List Row
  totals : Counts
  checked : rows.length = inventory.rows.length ∧
    ((rows.zip inventory.rows).all fun p => p.1.matchesEdition p.2) = true ∧
    sum (rows.map Row.counts) = totals

theorem matches_for_each (b : Batch) (r : Row) (d : Current.Document)
    (h : (r, d) ∈ b.rows.zip b.inventory.rows) :
    r.matchesEdition d = true :=
  List.all_eq_true.mp b.checked.2.1 (r, d) h

end HKLaw.RoleScan
