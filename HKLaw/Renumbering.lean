import HKLaw.Timeline

/-!
# Hong Kong section histories on 7 December 2026

The data block collapses paired notes on the same movement. The model routes a
reader to relevant texts. It does not amend a citation or infer legal identity
from current occupancy. Sources and external premises are in docs/RENUMBERING.md.
-/

namespace HKLaw.Renumbering

structure Address where
  chapter : Nat
  label : String
  deriving Repr, DecidableEq, BEq

inductive Event where
  | igco     -- 89 of 1993 s. 27, repeal and re-enactment
  | adoption -- 28 of 2004 s. 31, renumbering
  | schools  -- 5 of 2008 s. 3, renumbering
  deriving Repr, DecidableEq, BEq

inductive FormerStatus where
  | operational  -- independent bilingual addition evidence at the old number
  | repealed     -- a repealed entry remains
  | absent       -- no matching s-numbered section
  deriving Repr, DecidableEq, BEq

structure Move where
  former : Address
  destination : Address
  event : Event
  formerStatus : FormerStatus
  deriving Repr, DecidableEq, BEq

-- BEGIN generated moves
def moves : List Move := [
  ⟨⟨1, "s100"⟩, ⟨2, "s40B"⟩, .igco, .repealed⟩,
  ⟨⟨1, "s82"⟩, ⟨221, "s101C"⟩, .igco, .operational⟩,
  ⟨⟨1, "s83"⟩, ⟨221, "s101D"⟩, .igco, .operational⟩,
  ⟨⟨1, "s84"⟩, ⟨221, "s101E"⟩, .igco, .operational⟩,
  ⟨⟨1, "s85"⟩, ⟨23, "s29"⟩, .igco, .operational⟩,
  ⟨⟨1, "s86"⟩, ⟨221, "s101F"⟩, .igco, .operational⟩,
  ⟨⟨1, "s87"⟩, ⟨221, "s101G"⟩, .igco, .operational⟩,
  ⟨⟨1, "s88"⟩, ⟨221, "s101H"⟩, .igco, .operational⟩,
  ⟨⟨1, "s88A"⟩, ⟨1, "s100A"⟩, .igco, .absent⟩,
  ⟨⟨1, "s89"⟩, ⟨221, "s14A"⟩, .igco, .operational⟩,
  ⟨⟨1, "s90"⟩, ⟨221, "s101I"⟩, .igco, .operational⟩,
  ⟨⟨1, "s91"⟩, ⟨8, "s19AA"⟩, .igco, .repealed⟩,
  ⟨⟨1, "s91A"⟩, ⟨221, "s14B"⟩, .igco, .repealed⟩,
  ⟨⟨1, "s93"⟩, ⟨2, "s17A"⟩, .igco, .repealed⟩,
  ⟨⟨1, "s94"⟩, ⟨2, "s17B"⟩, .igco, .repealed⟩,
  ⟨⟨1, "s95"⟩, ⟨2, "s18A"⟩, .igco, .repealed⟩,
  ⟨⟨1, "s96"⟩, ⟨2, "s39A"⟩, .igco, .repealed⟩,
  ⟨⟨1, "s97"⟩, ⟨2, "s17C"⟩, .igco, .repealed⟩,
  ⟨⟨290, "s25"⟩, ⟨290, "s33"⟩, .adoption, .operational⟩,
  ⟨⟨1117, "s10"⟩, ⟨1117, "s24"⟩, .schools, .operational⟩,
  ⟨⟨1117, "s12"⟩, ⟨1117, "s25"⟩, .schools, .operational⟩,
  ⟨⟨1117, "s13"⟩, ⟨1117, "s26"⟩, .schools, .operational⟩,
  ⟨⟨1117, "s14"⟩, ⟨1117, "s28"⟩, .schools, .operational⟩,
  ⟨⟨1117, "s5"⟩, ⟨1117, "s18"⟩, .schools, .operational⟩,
  ⟨⟨1117, "s6"⟩, ⟨1117, "s19"⟩, .schools, .operational⟩,
  ⟨⟨1117, "s8"⟩, ⟨1117, "s23"⟩, .schools, .operational⟩]
-- END generated moves

/-- The old number may have been filled with unrelated text. A hit here
only retrieves a movement reported in the paired notes. -/
def history (a : Address) : Option Move := moves.find? (fun m => m.former == a)

/-- Structural lookup restricted to the former numbers in this projection. -/
def occupied (m : Move) : Option Address :=
  if m.formerStatus = .operational then some m.former else none

def snapshot : Nat := 20261207

/-- The day of the change, not the first day of the present XML version.
Leave the exact commencement of 89 of 1993 s. 27 open. -/
def Event.commencement : Event → Option Nat
  | .adoption => some 20060125
  | .schools => some 20080418
  | .igco => none

/-- A comparison to the change alone says nothing about other amendments
before or after it. For the undated event a researcher can supply independent
commencement evidence. It cannot override either known date. -/
def started (event : Event) (day : Nat) (externalStart : Option Nat := none) : Option Bool := do
  let first ← event.commencement.orElse (fun _ => externalStart)
  if Timeline.validDay first && Timeline.validDay day && first ≤ snapshot && day ≤ snapshot
    then some (decide (first ≤ day))
    else none

inductive Referent where
  | unresolved
  | currentEntry
  | earlierProvision
  deriving Repr, DecidableEq, BEq

/-- External premises about the particular reference. Re-enactment models
only the Cap. 1 s. 15(2) route, subject to s. 2(1). The notes alone establish
none of these premises. Omit the authority if one of its facts is unknown. -/
inductive Authority where
  | unverified
  | renumbering (particularReferenceCovered : Bool)
  | reenactment (repealAndReenactmentProved inOtherOrdinance contraryIntention : Bool)
  deriving Repr, DecidableEq

def Authority.supports (a : Authority) (event : Event) : Bool :=
  match a, event with
  | .reenactment proved other contrary, .igco => proved && other && !contrary
  | .renumbering applies, .adoption | .renumbering applies, .schools => applies
  | _, _ => false

structure Context where
  referent : Referent := .unresolved
  authority : Authority := .unverified
  /-- Check savings, special provisions and the relevant version independently. -/
  transitionClear : Bool := false
  externalStart : Option Nat := none
  deriving Repr

/-- A destination to consult in the relevant edition. No return value in
this module authorizes changing printed wording or carrying over a suffix. -/
def consult (m : Move) (day : Nat) (ctx : Context) : Option Address :=
  if decide (ctx.referent = .earlierProvision) && ctx.authority.supports m.event &&
      ctx.transitionClear && started m.event day ctx.externalStart == some true
    then some m.destination
    else none

theorem consult_iff (m : Move) (day : Nat) (ctx : Context) (a : Address) :
    consult m day ctx = some a ↔
      ctx.referent = .earlierProvision ∧ ctx.authority.supports m.event = true ∧
      ctx.transitionClear = true ∧ started m.event day ctx.externalStart = some true ∧
      m.destination = a := by
  simp [consult, and_assoc]

theorem no_authority (m : Move) (day : Nat) (ctx : Context) :
    consult m day {ctx with authority := .unverified} = none := by
  cases e : m.event <;> simp [consult, Authority.supports, e]

theorem no_known_start (m : Move) (day : Nat) (ctx : Context)
    (h : started m.event day ctx.externalStart = none) :
    consult m day ctx = none := by
  simp [consult, h]

theorem no_current_redirect (m : Move) (day : Nat) (ctx : Context) :
    consult m day {ctx with referent := .currentEntry} = none := by
  simp [consult]

/-- A number-only function cannot both retain a reused current address
and follow the earlier text. This holds for any distinct occupied pair. -/
theorem no_context_free_resolution (m : Move) (live : m.formerStatus = .operational)
    (distinct : m.former ≠ m.destination) :
    ¬ ∃ f : Address → Option Address,
        f m.former = occupied m ∧ f m.former = some m.destination := by
  rintro ⟨f, h₁, h₂⟩
  apply distinct
  simpa [occupied, live] using h₁.symm.trans h₂

/-- Two paired notes for each renumbering, one per re-enactment. -/
def notePairs (m : Move) : Nat := if m.event == .igco then 1 else 2

theorem scope :
    moves.length = 26 ∧ (moves.map notePairs).sum = 34 ∧
    (moves.filter (·.event == .igco)).length = 18 ∧
    (moves.filter (fun m => m.former.chapter != m.destination.chapter)).length = 17 ∧
    (moves.filter (·.formerStatus == .operational)).length = 17 ∧
    (moves.filter (·.formerStatus == .repealed)).length = 8 ∧
    (moves.filter (·.formerStatus == .absent)).length = 1 := by decide

set_option maxHeartbeats 1500000 in
theorem paired_addresses :
    moves.all (fun m => m.former != m.destination && history m.former == some m) = true ∧
    (moves.map Move.destination).eraseDups.length = moves.length := by decide

def school : Move := ⟨⟨1117, "s5"⟩, ⟨1117, "s18"⟩, .schools, .operational⟩
def adoption : Move := ⟨⟨290, "s25"⟩, ⟨290, "s33"⟩, .adoption, .operational⟩

private def confirmed : Context :=
  { referent := .earlierProvision, authority := .renumbering true, transitionClear := true }

theorem adoption_boundary :
    history ⟨290, "s25"⟩ = some adoption ∧ occupied adoption = some ⟨290, "s25"⟩ ∧
    consult adoption 20060124 confirmed = none ∧
    consult adoption 20060125 confirmed = some ⟨290, "s33"⟩ := by decide

theorem school_boundary :
    history ⟨1117, "s5"⟩ = some school ∧ occupied school = some ⟨1117, "s5"⟩ ∧
    consult school 20080417 confirmed = none ∧
    consult school 20080418 confirmed = some ⟨1117, "s18"⟩ ∧
    consult school snapshot {confirmed with referent := .currentEntry} = none ∧
    consult school snapshot {confirmed with transitionClear := false} = none ∧
    consult school snapshot {confirmed with authority := .reenactment true true false} = none := by decide

theorem board_counterexample :
    ¬ ∃ f : Address → Option Address,
        f school.former = occupied school ∧ f school.former = some school.destination :=
  no_context_free_resolution school (by decide) (by decide)

theorem chronology_controls :
    started .schools 20080417 (some 19670217) = some false ∧
    started .igco snapshot = none ∧ started .adoption 20060229 = none ∧
    started .schools 20261208 = none := by decide

theorem reenactment_route (proved other contrary : Bool) :
    (Authority.reenactment proved other contrary).supports .igco = true ↔
      proved = true ∧ other = true ∧ contrary = false := by
  simp [Authority.supports, and_assoc]

theorem former_numbers :
    history ⟨1, "s82"⟩ = some ⟨⟨1, "s82"⟩, ⟨221, "s101C"⟩, .igco, .operational⟩ ∧
    history ⟨1, "s91"⟩ = some ⟨⟨1, "s91"⟩, ⟨8, "s19AA"⟩, .igco, .repealed⟩ ∧
    history ⟨1, "s88A"⟩ = some ⟨⟨1, "s88A"⟩, ⟨1, "s100A"⟩, .igco, .absent⟩ ∧
    history ⟨1, "s81"⟩ = none ∧ history ⟨1, "s92"⟩ = none ∧
    history ⟨599, "s17"⟩ = none := by decide

end HKLaw.Renumbering
