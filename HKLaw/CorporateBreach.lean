import HKLaw.Charter
import HKLaw.Fines

/-!
# Cap. 622, s. 3 and a family of company contravention clauses

https://www.elegislation.gov.hk/hk/cap622/s3
https://www.elegislation.gov.hk/hk/cap622/s107

Each call concerns one target and one alleged contravention. Check applicability
and all qualifications of the duty before supplying a breach. The result tests
the stated conditions only. It determines neither guilt nor a sentence.
-/
namespace HKLaw.CorporateBreach

open HKLaw.Charter (conj disj)

/-- Both the role and the conduct refer to the same entity and event. -/
structure Role where
  officer : Option Bool := none
  shadowDirector : Option Bool := none
  deriving Repr, Inhabited

def Role.holds (r : Role) := disj r.officer r.shadowDirector

structure Conduct where
  authorizes : Option Bool := none
  permits : Option Bool := none
  participates : Option Bool := none
  deriving Repr, Inhabited

def Conduct.holds (c : Conduct) := disj c.authorizes (disj c.permits c.participates)

/-- Section 3(3)(a)–(b). Keep the two links and the conduct of one and
    the same body corporate together. Do not pool evidence across bodies. -/
structure BodyRoute where
  personAtBody : Role := {}
  bodyAtCompany : Role := {}
  bodyAct : Conduct := {}
  deriving Repr, Inhabited

def BodyRoute.holds (b : BodyRoute) :=
  conj b.personAtBody.holds (conj b.bodyAtCompany.holds b.bodyAct.holds)

structure Evidence where
  personAtCompany : Role := {}
  personAct : Conduct := {}
  bodies : List BodyRoute := []
  /-- Set only if no unexamined body-corporate route remains. -/
  bodiesComplete : Bool := false
  deriving Repr, Inhabited

/-- Section 3(2) or (3). The person's own conduct is necessary on both routes. -/
def responsible (e : Evidence) : Option Bool :=
  let viaBody := e.bodies.foldr (fun b rest => disj b.holds rest)
    (if e.bodiesComplete then some false else none)
  conj e.personAct.holds (disj e.personAtCompany.holds viaBody)

inductive Party where
  | company
  | person (evidence : Evidence)
  deriving Repr, Inhabited

/-- A passive clause refers to a contravention of the specified requirement,
    without rewriting it as an express duty on a named actor. -/
inductive Voice where
  | active | passive
  deriving Repr, DecidableEq, BEq

structure Clause where
  anchor : String
  source : String
  targets : List String
  voice : Voice
  level : Nat
  daily : Option Nat
  deriving Repr, DecidableEq, BEq

/-- A level identifier and a conditional daily rate in HKD, never a total.
    No daily limb in the source gives a false continuingTrigger even if the
    facts supplied include an ongoing failure. -/
structure Result where
  trigger : Option Bool
  level : Option Nat
  daily : Option Nat
  continuingTrigger : Option Bool
  deriving Repr, DecidableEq

/-- One independently established contravention of one cited alternative.
    An officer's acts cannot be transferred from one target to another. -/
def Clause.assess (r : Clause) (breach : Option Bool) (party : Party)
    (continuing : Option Bool := none) : Result :=
  let trigger := match party with
    | .company => breach
    | .person e => conj breach (responsible e)
  let further := if r.daily.isSome then conj trigger continuing else some false
  ⟨trigger, if trigger == some true then some r.level else none,
    if further == some true then r.daily else none, further⟩

/-- Resolve the local citation before evaluating it. The outer none means
    an unrecognised link. Inner none values indicate missing facts. -/
def assess? (rules : List Clause) (source target : String) (breach : Option Bool)
    (party : Party) (continuing : Option Bool := none) : Option Result := do
  let [r] := rules.filter (·.source == source) | none
  guard (r.targets.contains target)
  return r.assess breach party continuing

/-- A structural check on the generated local addresses and the independently
    extracted paired level. Bilingual wording is checked by the XML replay. -/
def Clause.check (r : Clause) (witness : Option HKLaw.Fines.Occurrence) : Bool :=
  match witness with
  | none => false
  | some w =>
    let stem := r.anchor ++ "_"
    !r.anchor.isEmpty && stem.toList.isPrefixOf r.source.toList &&
    !r.targets.isEmpty && r.targets.eraseDups == r.targets &&
    r.targets.all (fun t => stem.toList.isPrefixOf t.toList && t != r.source &&
      !(r.source ++ "_").toList.isPrefixOf t.toList) &&
    w.chapter == "622" && w.version == "2026-11-16" && w.source == r.source &&
    w.ordinal == 1 && decide (w.cue = .liability) && w.level == r.level &&
    HKLaw.Fines.amount r.level == some w.hkd &&
    (match r.daily with
      | none => true
      | some d => d > 0 && (w.flags == "continuing" || w.flags == "continuing,qualification"))

private theorem conjTrue (x y : Option Bool) :
    conj x y = some true ↔ x = some true ∧ y = some true := by
  rcases x with _ | (_ | _) <;> rcases y with _ | (_ | _) <;> decide

private theorem disjTrue (x y : Option Bool) :
    disj x y = some true ↔ x = some true ∨ y = some true := by
  rcases x with _ | (_ | _) <;> rcases y with _ | (_ | _) <;> decide

private theorem bodyWitness (bs : List BodyRoute) (complete : Bool) :
    bs.foldr (fun b rest => disj b.holds rest) (if complete then some false else none) =
      some true ↔ ∃ b ∈ bs, b.holds = some true := by
  induction bs with
  | nil => cases complete <;> simp
  | cons b bs ih => simp [disjTrue, ih]

/-- A successful personal branch needs the contravention, this person's
    conduct, and either their own office or a single fully witnessed body. -/
theorem personTrigger (r : Clause) (e : Evidence) (b c : Option Bool) :
    (r.assess b (.person e) c).trigger = some true ↔
    b = some true ∧ e.personAct.holds = some true ∧
    (e.personAtCompany.holds = some true ∨
      ∃ route ∈ e.bodies, route.personAtBody.holds = some true ∧
        route.bodyAtCompany.holds = some true ∧ route.bodyAct.holds = some true) := by
  simp only [Clause.assess, responsible, conjTrue, disjTrue, bodyWitness]
  simp only [BodyRoute.holds, conjTrue]

theorem personalConductNecessary (e : Evidence) (h : responsible e = some true) :
    e.personAct.holds = some true := by
  unfold responsible at h
  exact ((conjTrue _ _).mp h).1

theorem noContravention (r : Clause) (p : Party) (c : Option Bool) :
    (r.assess (some false) p c).trigger = some false := by
  cases p <;> rfl

theorem withoutPersonalConduct (r : Clause) (e : Evidence) (b c : Option Bool)
    (h : e.personAct.holds = some false) :
    r.assess b (.person e) c = ⟨some false, none, none, some false⟩ := by
  have bad : responsible e = some false := by unfold responsible; rw [h]; rfl
  rcases b with _ | (_ | _) <;> cases h' : r.daily <;>
    simp [Clause.assess, bad, h', conj]

theorem dailyRequiresContinuance (r : Clause) (b : Option Bool) (p : Party)
    (c : Option Bool) (d : Nat) (h : (r.assess b p c).daily = some d) :
    (r.assess b p c).trigger = some true ∧ c = some true ∧ r.daily = some d := by
  cases hr : r.daily with
  | none => simp [Clause.assess, hr] at h
  | some n =>
    simp [Clause.assess, hr, conjTrue] at h
    exact ⟨h.1.1, h.1.2, congrArg some h.2⟩

-- No positive or negative finding from a job title alone.
example : responsible {
    personAtCompany.officer := some true } = none := by decide

-- A direct shadow director who participated, even without evidence of permission.
example : responsible {
    personAtCompany.shadowDirector := some true,
    personAct.participates := some true } = some true := by decide

-- A complete indirect route. Neither missing direct evidence nor missing
-- evidence on other bodies defeats a witnessed route.
example : responsible {
    personAct.permits := some true, bodies := [
    { personAtBody.officer := some true, bodyAtCompany.shadowDirector := some true,
      bodyAct.authorizes := some true }] } = some true := by decide

-- An exhaustive list rules out further routes. These distinct bodies do
-- not jointly witness the links and conduct of a single body.
example : responsible {
    personAtCompany := ⟨some false, some false⟩,
    personAct.permits := some true, bodiesComplete := true, bodies := [
      { personAtBody.officer := some true, bodyAtCompany.officer := some true,
        bodyAct := ⟨some false, some false, some false⟩ },
      { personAtBody := ⟨some false, some false⟩,
        bodyAtCompany.officer := some true, bodyAct.authorizes := some true }] } =
    some false := by decide

example : responsible {
    personAtCompany := ⟨some false, some false⟩,
    personAct.authorizes := some true } = none := by decide

end HKLaw.CorporateBreach
