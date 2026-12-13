import HKLaw.ContributionExamples

/-!
# Cap. 59 s. 6BA(7), conditional relationships among the worked readings

The worlds below refer to one person, undertaking, occasion, particular demand,
operative text and register, with shared meanings for identically named facts.
The conclusions concern routes within these readings only. In particular,
inability redirects review and does not establish compliance or an offence.
-/
namespace HKLaw.Community.Training
open Charter Examples

private theorem both_true (x y : Option Bool) :
    conj x y = some true ↔ x = some true ∧ y = some true := by
  cases x with
  | none => cases y with
    | none => decide
    | some b => cases b <;> decide
  | some a =>
    cases y with
    | none => cases a <;> decide
    | some b => cases a <;> cases b <;> decide

private theorem either_true (x y : Option Bool) :
    disj x y = some true ↔ x = some true ∨ y = some true := by
  cases x with
  | none => cases y with
    | none => decide
    | some b => cases b <;> decide
  | some a =>
    cases y with
    | none => cases a <;> decide
    | some b => cases a <;> cases b <;> decide

def observed (w : World) (k : String) : Prop := unique? w.facts k = some true
def absent (w : World) (k : String) : Prop := unique? w.facts k = some false
def opening (w : World) : Prop :=
  observed w "scope" ∧ observed w "day" ∧ observed w "employed" ∧
  observed w "issued" ∧ observed w "unexpired"

theorem carry_iff (w : World) :
    carry.eval w = .engaged ↔ opening w ∧ observed w "atWork" := by
  simp [engaged_iff, carry, Guard.all, Guard.eval, both_true, opening, observed, and_assoc]

theorem statement_iff (w : World) :
    statement.eval w = .engaged ↔ opening w ∧
      (observed w "owner" ∨ observed w "agent") ∧ observed w "unable" ∧ absent w "yesterday" := by
  simp [engaged_iff, statement, Guard.all, Guard.any, Guard.eval, both_true, either_true,
    opening, observed, absent, and_assoc]

theorem statement_precludes_immediate (w : World) (h : statement.eval w = .engaged) :
    employerDemand.eval w ≠ .engaged := by
  intro other
  have a : unique? w.facts "unable" = some true := ((statement_iff w).mp h).2.2.1
  have b : unique? w.facts "unable" = some false := ((engaged_iff _ _).mp other).2.2
  simp [a] at b

theorem missing_register_evidence (w : World) (h : unique? w.facts "yesterday" = none) :
    statement.eval w ≠ .engaged := by
  intro yes
  have b : unique? w.facts "yesterday" = some false := ((statement_iff w).mp yes).2.2.2
  simp [h] at b

theorem later_iff (w : World) :
    laterProduction.eval w = .engaged ↔ opening w ∧ observed w "officer" ∧ observed w "unable" ∧
      observed w "place" ∧ observed w "period" ∧ observed w "placeFair" ∧ observed w "periodFair" := by
  simp [engaged_iff, laterProduction, Guard.all, Guard.eval, both_true, opening, observed, and_assoc]

theorem later_precludes_immediate (w : World) (h : laterProduction.eval w = .engaged) :
    officerDemand.eval w ≠ .engaged := by
  intro other
  have a : unique? w.facts "unable" = some true := ((later_iff w).mp h).2.2.1
  have b : unique? w.facts "unable" = some false := ((engaged_iff _ _).mp other).2.2
  simp [a] at b

/-- The alternative document is an input only to the carry test.
Read `recognised` as recognised for this person and purpose under subsection (1). -/
def carryEvidence (certificate document recognised : Option Bool) : Option Bool :=
  disj certificate (conj document recognised)

theorem equivalent_for_carry (certificate document recognised : Option Bool) :
    carryEvidence certificate document recognised = some true ↔
    certificate = some true ∨ document = some true ∧ recognised = some true := by
  simp [carryEvidence, either_true, both_true]

theorem unknown_recognition :
    carryEvidence (some false) (some true) none = none := by decide +kernel

end HKLaw.Community.Training
