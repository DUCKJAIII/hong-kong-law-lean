import Std

/-!
# Where does "the Ordinance" point in subsidiary legislation?

Cap. 1, ss. 2 and 31. This is a conservative default for evidence of one
conferring Ordinance. Captions can contain several different powers or cite
another subsidiary instrument. They are not proof that the power exists,
was validly exercised, or is still the governing power. See docs/AUTHORITY.md.
-/
namespace HKLaw.Authority

structure Address where
  chapter : String
  path : String
  deriving Repr, DecidableEq, BEq, Inhabited

inductive Route where
  | reviewSource | noCaption | reviewCaption | labelsDiffer | reviewLink
  | linkConflict | reviewAuthority | reviewTarget | aligned
  deriving Repr, DecidableEq, BEq, Inhabited

/-- The labels retain the printed child path. A link may stop at the section. -/
structure Caption where
  count : Nat
  label : Option Address
  link : Option Address
  deriving Repr, DecidableEq, Inhabited

/-- The top section must pass the main-body screen. A printed match can
survive a reused or different temporalId lower down the hierarchy. -/
inductive PathCheck where
  | noSection | sectionOnly | byPrint | byBoth
  deriving Repr, DecidableEq, BEq, Inhabited

def PathCheck.hasSection (p : PathCheck) : Bool := p != .noSection

def PathCheck.usable (p : PathCheck) (idReview : Option Bool) : Bool :=
  match p with
  | .byBoth => true
  | .byPrint => idReview == some true
  | _ => false

structure Instrument where
  chapter : String
  parent : String
  screened : Bool
  english : Caption
  chinese : Caption
  ordinaryParent : Bool
  basis : PathCheck
  deriving Repr, DecidableEq, Inhabited

def Address.head (a : Address) : Address :=
  ⟨a.chapter, String.ofList (a.path.toList.takeWhile (· != '_'))⟩

def Instrument.route (i : Instrument) : Route := Id.run do
  if !i.screened then return .reviewSource
  if i.english.count == 0 && i.chinese.count == 0 then return .noCaption
  if i.english.count != 1 || i.chinese.count != 1 then return .reviewCaption
  let some a := i.english.label | return .reviewCaption
  let some b := i.chinese.label | return .reviewCaption
  if a != b then return .labelsDiffer
  let some x := i.english.link | return .reviewLink
  let some y := i.chinese.link | return .reviewLink
  if x != a.head || y != a.head then return .linkConflict
  if a.chapter != i.parent || !i.ordinaryParent then return .reviewAuthority
  if !i.basis.hasSection then return .reviewTarget
  return .aligned

/-- No default from evidence of the parent number alone. -/
def Instrument.offeredParent (i : Instrument) : Option String :=
  if i.route = .aligned then some i.parent else none

theorem offered_iff (i : Instrument) (p : String) :
    i.offeredParent = some p ↔ i.route = .aligned ∧ i.parent = p := by
  unfold Instrument.offeredParent
  split <;> simp_all

structure Mention where
  source : Address
  enPosition : Nat
  tcPosition : Nat
  provision : String
  target : PathCheck
  deriving Repr, DecidableEq, Inhabited

/-- Only a chapter choice and the printed path. A child may need further
verification even when the heading has been found. -/
def suggest (i : Instrument) (m : Mention) : Option Address :=
  if i.chapter = m.source.chapter ∧ m.target.hasSection = true ∧ i.route = .aligned
  then some ⟨i.parent, m.provision⟩ else none

structure Review where
  /-- The source is in scope under s. 2, with the relevant provision operative. -/
  operativeSource : Option Bool := none
  contraryIntention : Option Bool := none
  /-- Independent authority for the precise power, including amendments or savings. -/
  confirmedPower : Option Address := none
  /-- The two words actually refer to the Ordinance within s. 31(1). -/
  genericReference : Option Bool := none
  /-- Exact target, version and every printed child confirmed in context. -/
  confirmedTarget : Option Address := none
  /-- Differences between displayed numbers and structural keys reviewed. -/
  identifierReview : Option Bool := none
  deriving Repr, DecidableEq, Inhabited

def Verified (i : Instrument) (m : Mention) (r : Review) (a power : Address) : Prop :=
  suggest i m = some a ∧ i.english.label = some power ∧ i.chinese.label = some power ∧
  power.chapter = a.chapter ∧ r.operativeSource = some true ∧ r.contraryIntention = some false ∧
  r.genericReference = some true ∧ r.confirmedPower = some power ∧ r.confirmedTarget = some a ∧
  i.basis.usable r.identifierReview = true ∧ m.target.usable r.identifierReview = true

/-- Under this reading the authority supplies the chapter. The printed
reference supplies a potentially quite different provision within it. -/
def resolve (i : Instrument) (m : Mention) (r : Review) : Option Address := do
  let a ← suggest i m
  let power ← i.english.label
  if i.chinese.label = some power ∧ power.chapter = a.chapter ∧
    r.operativeSource = some true ∧ r.contraryIntention = some false ∧
    r.genericReference = some true ∧ r.confirmedPower = some power ∧ r.confirmedTarget = some a ∧
    i.basis.usable r.identifierReview = true ∧ m.target.usable r.identifierReview = true
  then some a else none

theorem resolves_iff (i : Instrument) (m : Mention) (r : Review) (a : Address) :
    resolve i m r = some a ↔ ∃ power, Verified i m r a power := by
  unfold resolve Verified
  cases h : suggest i m <;> cases e : i.english.label <;> simp
  grind

theorem no_default (i : Instrument) (m : Mention) : resolve i m {} = none := by
  cases h : resolve i m {} with
  | none => rfl
  | some a =>
    obtain ⟨p, _, _, _, _, impossible, _⟩ := (resolves_iff ..).mp h
    contradiction

theorem section_alone (i : Instrument) (m : Mention) (r : Review)
    (missing : i.basis = .sectionOnly ∨ m.target = .sectionOnly) : resolve i m r = none := by
  cases h : resolve i m r with
  | none => rfl
  | some a =>
    obtain ⟨_, _, _, _, _, _, _, _, _, _, x, y⟩ := (resolves_iff ..).mp h
    rcases missing with hx|hy
    · simp [hx, PathCheck.usable] at x
    · simp [hy, PathCheck.usable] at y

theorem key_review (i : Instrument) (m : Mention) (r : Review) (a : Address)
    (h : resolve i m r = some a) (ambiguous : i.basis = .byPrint ∨ m.target = .byPrint) :
    r.identifierReview = some true := by
  obtain ⟨_, _, _, _, _, _, _, _, _, _, x, y⟩ := (resolves_iff ..).mp h
  rcases ambiguous with hx|hy
  · simpa [hx, PathCheck.usable] using x
  · simpa [hy, PathCheck.usable] using y

theorem destination_chapter (i : Instrument) (m : Mention) (r : Review) (a : Address)
    (h : resolve i m r = some a) :
    i.chapter = m.source.chapter ∧ i.route = .aligned ∧ a = ⟨i.parent, m.provision⟩ := by
  obtain ⟨_, ha, _⟩ := (resolves_iff ..).mp h
  unfold suggest at ha
  split at ha <;> simp_all

/-- Sections 31(2) and 31(3) have different scope tests. The caller supplies
a typed, printed path and affirmative evidence of context. -/
inductive Local where
  | provision (number : String) (otherInstrumentTitle : Option Bool)
  | subdivision (suffix : String) (anotherProvisionNumber : Option Bool)
  deriving Repr

def localReading (instrument enclosing : String) (context : Option Bool)
    (contrary : Option Bool) (ref : Local) : Option Address :=
  if context != some true || contrary != some false then none
  else match ref with
    | .provision n (some false) => some ⟨instrument, n⟩
    | .subdivision suffix (some false) => some ⟨instrument, enclosing ++ "_" ++ suffix⟩
    | _ => none

theorem local_scope (c s n : String) :
    localReading c s (some true) (some false) (.provision n (some true)) = none ∧
    localReading c s (some true) (some false) (.subdivision n none) = none ∧
    localReading c s (some true) (some false) (.subdivision n (some false)) =
      some ⟨c, s ++ "_" ++ n⟩ := by exact ⟨rfl, rfl, rfl⟩

/-- Both hrefs can agree on a real but different section. A proposed
in-memory change for this single notice needs additional evidence. -/
structure Corroboration where
  bilingualEditionChecked : Bool
  printedProvisionChecked : Bool
  authorityIndependentlyChecked : Bool
  deriving Repr, DecidableEq

def checkNotice (i : Instrument) (c : Corroboration) : Option Instrument :=
  if i.chapter = "171B" ∧ i.route = .linkConflict ∧
      i.english.label = some ⟨"171A", "s4A"⟩ ∧ i.chinese.label = i.english.label ∧
      i.english.link = some ⟨"171", "s4A"⟩ ∧ i.chinese.link = i.english.link ∧
      c.bilingualEditionChecked ∧ c.printedProvisionChecked ∧ c.authorityIndependentlyChecked then
    some {i with english.link := i.english.label, chinese.link := i.chinese.label}
  else none

theorem preserves_labels {i j : Instrument} {c : Corroboration} (h : checkNotice i c = some j) :
    j.english.label = i.english.label ∧ j.chinese.label = i.chinese.label ∧
    j.english.link = i.english.label ∧ j.chinese.link = i.chinese.label ∧
    j.chapter = i.chapter ∧ j.parent = i.parent := by
  unfold checkNotice at h
  split at h
  · simp only [Option.some.injEq] at h
    subst j
    exact ⟨rfl,rfl,rfl,rfl,rfl,rfl⟩
  · contradiction

structure Checked where
  instrument : Instrument
  reported : Route
  mentions : List (Mention × Option Address)
  deriving Inhabited

def Checked.valid (r : Checked) : Bool :=
  decide (r.instrument.route = r.reported) &&
  r.mentions.all fun (m,a) =>
    m.source.chapter == r.instrument.chapter && decide (0 < m.enPosition ∧ 0 < m.tcPosition) &&
    decide (suggest r.instrument m = a)

structure Batch where
  rows : List Checked
  verified : rows.all Checked.valid = true
  size : Nat
  mentions : Nat
  candidates : Nat
  count : rows.length = size ∧ (rows.map (·.mentions.length)).sum = mentions ∧
    (rows.map (fun r => (r.mentions.filter (·.2.isSome)).length)).sum = candidates

theorem Batch.reproduced (b : Batch) (row : Checked) (h : row ∈ b.rows) :
    row.instrument.route = row.reported := by
  have valid := List.all_eq_true.mp b.verified row h
  exact of_decide_eq_true (Bool.and_eq_true _ _ |>.mp valid).1

end HKLaw.Authority
