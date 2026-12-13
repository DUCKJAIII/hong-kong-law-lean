import HKLaw.CivilDate

/-!
# Cap. 151 s. 26N and the two dated suspension orders

https://www.elegislation.gov.hk/hk/cap151/s26N
https://www.elegislation.gov.hk/hk/cap151B/s2
https://www.elegislation.gov.hk/hk/cap151C/s2

An enabling power, an effective order and a chronological inference are
separate. The XML status attribute supplies none of them. See docs/SOCIETIES.md.
-/
namespace HKLaw.Societies

open HKLaw.Charter (conj disj validDate)

inductive Provision where
  | s26A | s26B | s26C
  deriving Repr, DecidableEq, BEq

inductive Change where
  | suspendC | reviveC | suspendAB
  deriving Repr, DecidableEq, BEq

/-- The offices as expressed in the dated principal Ordinance. -/
inductive Maker where
  | chiefExecutiveInCouncil | chiefExecutive
  deriving Repr, DecidableEq

/-- One application under s. 26C made while that section was in operation. -/
structure Application where
  determined : Option Bool := none
  withdrawn : Option Bool := none
  deriving Repr, Inhabited

structure Docket where
  applications : List Application := []
  /-- A positive assertion covering every relevant application. -/
  complete : Bool := false
  deriving Repr, Inhabited

def Docket.clear (d : Docket) : Option Bool :=
  d.applications.foldr (fun a rest => conj (disj a.determined a.withdrawn) rest)
    (if d.complete then some true else none)

/-- The expressed office and application conditions of s. 26N. Even a
    successful test does not establish that anyone actually made an order. -/
def permitted (maker : Maker) (change : Change) (cOperating : Option Bool)
    (d : Docket := {}) : Option Bool :=
  match maker, change with
  | .chiefExecutiveInCouncil, .suspendC | .chiefExecutiveInCouncil, .reviveC => some true
  | .chiefExecutive, .suspendAB => conj (cOperating.map (!·)) d.clear
  | _, _ => some false

/-- Within the s. 26N mechanism the joint suspension of A and B cannot
    outlast revival of C. No assertion about unrelated legal mechanisms. -/
inductive Phase where
  | allRunning | cStopped | allStopped
  deriving Repr, DecidableEq

def Phase.operating (phase : Phase) (p : Provision) : Bool :=
  match phase, p with
  | .allRunning, _ => true
  | .allStopped, _ | .cStopped, .s26C => false
  | .cStopped, _ => true

/-- Apply one independently established effective order. An AB suspension
    while C operates conflicts with s. 26N(3), so replay cannot proceed. -/
def Phase.step (phase : Phase) (order : Change) : Option Phase :=
  match phase, order with
  | _, .reviveC => some .allRunning
  | .allRunning, .suspendC => some .cStopped
  | _, .suspendC => some phase
  | .allRunning, .suspendAB => none
  | _, .suspendAB => some .allStopped

/-- A proposed exercise under the dated wording. An affirmative result for
    permission alone cannot change the phase. A missing or inconsistent
    exercise record cannot supply a new phase. -/
def exercise (phase : Phase) (maker : Maker) (change : Change)
    (effective : Option Bool) (d : Docket := {}) : Option Phase :=
  match effective with
  | some false => some phase
  | none => none
  | some true =>
    if permitted maker change (some (phase.operating .s26C)) d == some true
    then phase.step change else none

/-- Effective dates only, not the making, tabling or XML version dates. -/
structure Order where
  effectiveDate : Nat
  change : Change
  /-- Independent confirmation of the order, its effect and its legal basis. -/
  confirmed : Option Bool := none
  deriving Repr, DecidableEq

-- Checked by scripts/societies.py from the bilingual instruments.
def cap151B : Order := ⟨19910401, .suspendC, some true⟩
def cap151C : Order := ⟨19910816, .suspendAB, some true⟩
def snapshot : Nat := 20261207

def cessation : Provision → Nat
  | .s26C => cap151B.effectiveDate
  | .s26A | .s26B => cap151C.effectiveDate

private def anchors (initial : Phase) : Option Phase := do
  guard (cap151B.confirmed == some true && cap151C.confirmed == some true)
  let first ← initial.step cap151B.change
  first.step cap151C.change

/-- The two confirmed actions together give the same phase for any prior
    phase, assuming no intervening change. No pre-April phase is inferred. -/
theorem anchored (initial : Phase) : anchors initial = some .allStopped := by
  cases initial <;> decide +kernel

private def within (day : Nat) := validDate day && decide (day ≤ snapshot)

private def ordered : Nat → List Order → Bool
  | _, [] => true
  | last, x :: xs =>
    within x.effectiveDate && decide (last < x.effectiveDate) && ordered x.effectiveDate xs

/-- Later means after the two anchored orders. Future entries in this
    chronological list have no effect on the earlier state. -/
private def replay (day : Nat) (phase : Phase) : List Order → Option Phase
  | [] => some phase
  | x :: xs => do
    if day < x.effectiveDate then return phase
    guard (x.confirmed == some true)
    let next ← phase.step x.change
    replay day next xs

/-- True means in operation in the s. 26N model, false means suspended.
    A recorded cessation date directly supports its own transition. Extending
    a state to a later date requires positive evidence of complete order
    history through that date, beginning with Cap. 151B, including absence
    of intervening changes before Cap. 151C. The XML snapshot never supplies
    that completeness assertion. Dates are Hong Kong YYYYMMDD. -/
def atDate (p : Provision) (day : Nat) (completeThrough : Option Nat := none)
    (later : List Order := []) : Option Bool := do
  guard (within day && completeThrough.all within && ordered cap151C.effectiveDate later)
  guard (day ≥ cessation p)
  if day == cessation p then return false
  let last ← completeThrough
  guard (day ≤ last)
  if day < cap151C.effectiveDate then return false  -- only C has a baseline
  let base ← anchors .allRunning  -- independent of initial choice by anchored
  let phase ← replay day base later
  return phase.operating p

private theorem conjTrue (a b : Option Bool) :
    conj a b = some true ↔ a = some true ∧ b = some true := by
  rcases a with _ | (_ | _) <;> rcases b with _ | (_ | _) <;> decide

private theorem disjTrue (a b : Option Bool) :
    disj a b = some true ↔ a = some true ∨ b = some true := by
  rcases a with _ | (_ | _) <;> rcases b with _ | (_ | _) <;> decide

theorem allApplications (d : Docket) :
    d.clear = some true ↔ d.complete = true ∧
      ∀ a ∈ d.applications, a.determined = some true ∨ a.withdrawn = some true := by
  rcases d with ⟨apps, complete⟩
  unfold Docket.clear
  induction apps with
  | nil => cases complete <;> simp
  | cons a xs ih =>
    simp only [List.foldr_cons, conjTrue, disjTrue, ih, List.forall_mem_cons]
    exact and_left_comm

theorem powerToSuspendAB (d : Docket) (c : Option Bool) :
    permitted .chiefExecutive .suspendAB c d = some true ↔
    c = some false ∧ d.complete = true ∧
      ∀ a ∈ d.applications, a.determined = some true ∨ a.withdrawn = some true := by
  rcases c with _ | (_ | _) <;> simp [permitted, conjTrue, allApplications]

theorem revivalRestoresAll (phase : Phase) (p : Provision) :
    (phase.step .reviveC).map (·.operating p) = some true := by cases p <;> rfl

theorem jointState (phase : Phase) :
    phase.operating .s26A = phase.operating .s26B := by cases phase <;> rfl

theorem noChangeWithoutOrder (phase : Phase) (maker : Maker) (change : Change) (d : Docket) :
    exercise phase maker change (some false) d = some phase := rfl

theorem missingHistory (p : Provision) (day : Nat) (later : List Order)
    (h : day ≠ cessation p) : atDate p day none later = none := by
  simp [atDate, h]

theorem historicalBoundaries :
    atDate .s26C 19910331 (some snapshot) = none ∧
    atDate .s26C 19910401 = some false ∧
    atDate .s26C 19910402 = none ∧
    atDate .s26C 19910402 (some 19910402) = some false ∧
    atDate .s26A 19910815 (some snapshot) = none ∧
    atDate .s26A 19910816 = some false ∧
    atDate .s26B 19910816 = some false ∧
    atDate .s26C 19910816 = none ∧
    atDate .s26C snapshot = none ∧
    atDate .s26B snapshot (some snapshot) = some false := by decide +kernel

theorem permissionControls :
    permitted .chiefExecutive .suspendAB (some false) = none ∧
    permitted .chiefExecutive .suspendAB (some false) { complete := true } = some true ∧
    permitted .chiefExecutive .suspendAB (some false)
      { applications := [⟨some true, none⟩, ⟨some false, some true⟩], complete := true } = some true ∧
    permitted .chiefExecutive .suspendAB (some false)
      { applications := [⟨some false, some false⟩] } = some false ∧
    permitted .chiefExecutive .suspendAB none { complete := true } = none ∧
    permitted .chiefExecutiveInCouncil .suspendAB (some false) { complete := true } = some false ∧
    permitted .chiefExecutive .reviveC (some false) = some false ∧
    exercise .cStopped .chiefExecutive .suspendAB (some true)
      { applications := [⟨none, some true⟩], complete := true } = some .allStopped ∧
    exercise .allRunning .chiefExecutive .suspendAB (some true) { complete := true } = none := by
  decide +kernel

-- These are invented transition tests, never claims of later real orders.
private def scenarios : List Order :=
  [⟨20000229, .reviveC, some true⟩, ⟨20010410, .suspendC, some true⟩,
   ⟨20010412, .suspendAB, some true⟩]

theorem subsequentHistory :
    atDate .s26A 20000228 (some snapshot) scenarios = some false ∧
    atDate .s26A 20000229 (some snapshot) scenarios = some true ∧
    atDate .s26C 20000229 (some snapshot) scenarios = some true ∧
    atDate .s26C 20010410 (some snapshot) scenarios = some false ∧
    atDate .s26B 20010410 (some snapshot) scenarios = some true ∧
    atDate .s26B 20010412 (some snapshot) scenarios = some false ∧
    atDate .s26C 20010412 (some 20010411) scenarios = none := by decide +kernel

theorem invalidEvidence :
    atDate .s26C 20010229 (some snapshot) = none ∧
    atDate .s26C 19910401 (some 19910229) = none ∧
    atDate .s26B 20261208 (some 20261208) = none ∧
    atDate .s26A 20010412 (some 20010431) = none ∧
    atDate .s26C 20010412 (some snapshot) [⟨20010229, .reviveC, some true⟩] = none ∧
    atDate .s26C 20010412 (some snapshot) [⟨20010228, .reviveC, none⟩] = none ∧
    atDate .s26A 20010412 (some snapshot) scenarios.reverse = none ∧
    atDate .s26A 20010412 (some snapshot)
      [⟨20000229, .reviveC, some true⟩, ⟨20000229, .suspendC, some true⟩] = none ∧
    atDate .s26B 20010412 (some snapshot)
      [⟨20000229, .reviveC, some true⟩, ⟨20000301, .suspendAB, some true⟩] = none := by
  decide +kernel

end HKLaw.Societies
