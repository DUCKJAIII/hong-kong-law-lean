import HKLaw.Addresses
import HKLaw.Renumbering

/-!
# Which Hong Kong provision is the reference about?

Cap. 1 ss. 2, 3, 15, 17, 18 and 31. Inputs concern one paired citation
group in the 7 December 2026 evidence. A candidate is an address to consult.
See docs/CITATION-SCOPE.md for the facts not determined by that evidence.
-/

namespace HKLaw.CitationScope

open HKLaw.Addresses

inductive Source where
  | ordinance
  | subsidiary
  | listedOrdinance  -- only A305, A405 and A601 in this release
  deriving Repr, DecidableEq

inductive Form where
  | provision   -- e.g. section 5(1), rule 2
  | subdivision -- e.g. subsection (1)(a), subrule (3)
  deriving Repr, DecidableEq

inductive Relation where
  | differentProvision | sameProvision | identicalKey
  deriving Repr, DecidableEq

inductive Basis where
  | s17_2 | s17_3 | s31_2 | s31_3
  deriving Repr, DecidableEq

/-- Prefer the provision specific to subsidiary legislation for that class.
Section 3 includes qualifying subsidiary legislation within Ordinance. -/
def basis : Source → Form → Basis
  | .subsidiary, .provision => .s31_2
  | .subsidiary, .subdivision => .s31_3
  | _, .provision => .s17_2
  | _, .subdivision => .s17_3

inductive Direction where
  | ordinary
  | outsideInstrument -- reviewed cue to look elsewhere
  | schedule
  | amendment
  | pastText
  | university        -- Cap. 444 s. 3(4)
  | ehealth           -- Cap. 625 ss. 5(3), 26P
  | roadTraffic       -- Cap. 109 s. 46AA(6)(a), expressly Cap. 374
  | amendsCapOne      -- 6 of 2024 ss. 122–123
  deriving Repr, DecidableEq

inductive Path where
  | exact | printedAlternative | unverified | statusHold
  deriving Repr, DecidableEq

/-- A flag means supplementary review is essential. A clear flag does
not positively establish any statutory premise. -/
structure Checks where
  surrounding : Bool
  time : Bool
  repeated : Bool
  note : Bool
  reusedNumber : Bool
  deriving Repr, DecidableEq

structure Profile where
  source : Source
  form : Form
  relation : Relation
  direction : Direction
  path : Path
  checks : Checks
  deriving Repr, DecidableEq

structure Group where
  hit : Hit
  en : State
  tc : State
  profile : Profile
  deriving Repr

/-- Section 18(2) is limited to a reference added under (1). XML names
alone cannot prove that a note is one of the three excluded categories. -/
inductive Material where
  | unknown | operative | comparativeNote18_1 | marginalNote | sectionHeading
  deriving Repr, DecidableEq

def excludedBy18 : Material → Bool
  | .comparativeNote18_1 | .marginalNote | .sectionHeading => true
  | _ => false

/-- Affirmative facts about the legally relevant context. In particular
the two tests concerning accompanying numbers have different domains. -/
structure Accompaniment where
  otherOrdinanceTitle : Option Bool := none
  otherSubsidiaryTitle : Option Bool := none
  anySectionNumber : Option Bool := none
  otherSubsidiaryProvisionNumber : Option Bool := none
  deriving Repr

def eitherTitle (a b : Option Bool) : Option Bool :=
  match a, b with
  | some true, _ | _, some true => some true
  | some false, some false => some false
  | _, _ => none

/-- Is the disqualifying accompaniment for this specific default present?
For s. 17(2) apply the s. 3 meaning of Ordinance to the title question. -/
def accompanied (b : Basis) (q : Accompaniment) : Option Bool :=
  match b with
  | .s17_2 | .s31_2 => eitherTitle q.otherOrdinanceTitle q.otherSubsidiaryTitle
  | .s17_3 => q.anySectionNumber
  | .s31_3 => q.otherSubsidiaryProvisionNumber

/-- Independent s. 15 questions. A same-file match cannot settle the
statutory 'another' or 'other' relationships, including under s. 3(d). -/
structure OtherReference where
  anotherOrdinance : Option Bool := none
  referenceInOtherOrdinanceToRepealedProvision : Option Bool := none
  repealAndReenactment : Option Bool := none
  deriving Repr

structure Reading15 where
  includeAmendments : Option Bool
  followReenactment : Option Bool
  deriving Repr, DecidableEq

/-- Call only under s. 2 and the relevant context. The second limb permits
modifications and does not follow from renumbering alone. -/
def reading15 (r : OtherReference) : Reading15 :=
  ⟨r.anotherOrdinance, match r.referenceInOtherOrdinanceToRepealedProvision, r.repealAndReenactment with
    | some false, _ | _, some false => some false
    | some true, some true => some true
    | _, _ => none⟩

structure Facts where
  /-- s. 2 coverage, including in-force source and qualifying instrument. -/
  applies : Option Bool := none
  contraryIntention : Option Bool := none
  material : Material := .unknown
  accompanying : Accompaniment := {}
  other : OtherReference := {}
  /-- Verify the actual context, including competing scope and special law. -/
  scopeConfirmed : Bool := false
  /-- The dated version is the one sought. Check commencement and savings. -/
  snapshotConfirmed : Bool := false
  surroundingChecked : Bool := false
  temporalCueChecked : Bool := false
  allOccurrencesChecked : Bool := false
  noteEffectChecked : Bool := false
  currentOccupantConfirmed : Bool := false
  printedPairConfirmed : Bool := false
  deriving Repr

inductive Need where
  | application | intention | text | accompaniment | context | version
  | surrounding | temporalCue | multiplicity | note | occupant | printedPair
  deriving Repr, DecidableEq

inductive Decision where
  | need (premise : Need)
  | outsideScope
  | contraryIntention
  | excluded18
  | checkOther (reading : Reading15)
  | namedOther (chapter : Nat) (reading : Reading15)
  | reviewSchedule
  | reviewAmendment
  | reviewHistory
  | immediatelyBefore (date : Nat)
  | accompaniedReference (rule : Basis)
  | checkAddress
  | checkStatus
  | candidate (rule : Basis) (path : Path)
  deriving Repr, DecidableEq

/-- The first failed check is displayed. Further checks can still be needed. -/
def localDecision (p : Profile) (en tc : State) (f : Facts) : Decision :=
  let b := basis p.source p.form
  let c := p.checks
  let state := classify en tc
  if p.form = .subdivision ∧ p.relation = .differentProvision then .checkAddress
  else if p.relation = .identicalKey then .reviewHistory
  else if accompanied b f.accompanying = some true then .accompaniedReference b
  else if accompanied b f.accompanying = none then .need .accompaniment
  else if state = .checkStatus ∨ p.path = .statusHold then .checkStatus
  else if ¬ ((p.path = .exact ∧ state = .bothOperational) ∨
             (p.path = .printedAlternative ∧ state = .noExactKey)) then .checkAddress
  else if !f.scopeConfirmed then .need .context
  else if !f.snapshotConfirmed then .need .version
  else if c.surrounding && !f.surroundingChecked then .need .surrounding
  else if c.time && !f.temporalCueChecked then .need .temporalCue
  else if c.repeated && !f.allOccurrencesChecked then .need .multiplicity
  else if c.note && !f.noteEffectChecked then .need .note
  else if c.reusedNumber && !f.currentOccupantConfirmed then .need .occupant
  else if p.path = .printedAlternative ∧ f.printedPairConfirmed = false then .need .printedPair
  else .candidate b p.path

/-- No input is inferred from an earlier successful same-file lookup. A
specific date or other-instrument direction takes priority over this lookup. -/
def assess (p : Profile) (en tc : State) (f : Facts) : Decision :=
  if f.applies = none then .need .application
  else if f.applies = some false then .outsideScope
  else if f.contraryIntention = none then .need .intention
  else if f.contraryIntention = some true then .contraryIntention
  else if f.material = .unknown then .need .text
  else if excludedBy18 f.material then .excluded18
  else match p.direction with
    | .ordinary => localDecision p en tc f
    | .outsideInstrument => .checkOther (reading15 f.other)
    | .roadTraffic => .namedOther 374 (reading15 f.other)
    | .amendsCapOne => .namedOther 1 (reading15 f.other)
    | .schedule => .reviewSchedule
    | .amendment => .reviewAmendment
    | .pastText => .reviewHistory
    | .university => .immediatelyBefore 20160527
    | .ehealth => .immediatelyBefore 20251201

def Group.evaluate (g : Group) (f : Facts) : Decision :=
  assess g.profile g.en g.tc f

/-- Consult the separate section history when the reference actually
identifies an earlier provision. Never attach a current subsection suffix. -/
def Group.earlierSection (g : Group) (day : Nat) (ctx : Renumbering.Context) :
    Option Renumbering.Address := do
  if !g.profile.checks.reusedNumber then none else
    let cap ← g.hit.chapter.toNat?
    let sectionKey ← (g.hit.target.splitOn "_").head?
    let move ← Renumbering.history ⟨cap, sectionKey⟩
    Renumbering.consult move day ctx

/-- Synthetic input for sensitivity checks, never a claim about an actual
group. The recorded non-local cases and structural vetoes still take priority. -/
def allChecks : Facts := {
  applies := some true, contraryIntention := some false, material := .operative
  accompanying := ⟨some false, some false, some false, some false⟩
  scopeConfirmed := true, snapshotConfirmed := true
  surroundingChecked := true, temporalCueChecked := true, allOccurrencesChecked := true
  noteEffectChecked := true, currentOccupantConfirmed := true, printedPairConfirmed := true }

def basicChecks : Facts := {
  applies := some true, contraryIntention := some false, material := .operative
  accompanying := ⟨some false, some false, some false, some false⟩
  scopeConfirmed := true, snapshotConfirmed := true }

def Decision.isCandidate : Decision → Bool
  | .candidate _ _ => true
  | _ => false

theorem missing_facts (g : Group) : g.evaluate {} = .need .application := by rfl

theorem contrary_overrides (g : Group) (f : Facts) :
    g.evaluate {f with applies := some true, contraryIntention := some true} =
      .contraryIntention := by rfl

theorem notes_excluded (g : Group) (m : Material) (h : excludedBy18 m = true) :
    g.evaluate {allChecks with material := m} = .excluded18 := by
  cases m <;> first | rfl | contradiction

theorem no_reenactment_without_evidence (r : OtherReference) :
    (reading15 r).followReenactment = some true ↔
    r.referenceInOtherOrdinanceToRepealedProvision = some true ∧
    r.repealAndReenactment = some true := by
  rcases r with ⟨another, first, second⟩
  cases first <;> cases second <;> simp [reading15] <;>
    split <;> simp_all

theorem no_default_for_different_sections (p : Profile) (en tc : State) (f : Facts)
    (h : p.form = .subdivision) (k : p.relation = .differentProvision) :
    localDecision p en tc f = .checkAddress := by
  simp [localDecision, h, k]

private theorem branch (q : Prop) [Decidable q] (x y : Decision) (b : Basis) (p : Path) :
    (if q then x else y) = .candidate b p ↔
    (q ∧ x = .candidate b p) ∨ (¬ q ∧ y = .candidate b p) := by
  by_cases h : q <;> simp [h]

theorem candidate_requires_checks (p : Profile) (en tc : State) (f : Facts) (b : Basis) (path : Path)
    (h : localDecision p en tc f = .candidate b path) :
    f.scopeConfirmed = true ∧ f.snapshotConfirmed = true ∧
    accompanied b f.accompanying = some false ∧
    ((path = .exact ∧ classify en tc = .bothOperational) ∨
      (path = .printedAlternative ∧ classify en tc = .noExactKey ∧ f.printedPairConfirmed = true)) := by
  simp only [localDecision, branch] at h
  simp at h
  rcases h with ⟨_, _, noTrue, noNone, _, shape, scope, date, _, _, _, _, _, checked, rfl, rfl⟩
  refine ⟨scope, date, ?_, ?_⟩
  · cases e : accompanied (basis p.source p.form) f.accompanying with
    | none => contradiction
    | some v => cases v <;> first | rfl | contradiction
  · by_cases exactKey : p.path = .exact ∧ classify en tc = .bothOperational
    · exact Or.inl exactKey
    · have h' := shape (fun p h => exactKey ⟨p, h⟩)
      exact Or.inr ⟨h'.1, h'.2, checked h'.1⟩

theorem candidate_is_operative (g : Group) (f : Facts) (b : Basis) (path : Path)
    (h : g.evaluate f = .candidate b path) :
    f.applies = some true ∧ f.contraryIntention = some false ∧ f.material = .operative ∧
    g.profile.direction = .ordinary ∧ localDecision g.profile g.en g.tc f = .candidate b path := by
  simp only [Group.evaluate, assess, branch] at h
  simp at h
  rcases h with ⟨coverage, yes, known, no, material, valid, target⟩
  refine ⟨?_, ?_, ?_, ?_⟩
  · cases a : f.applies with
    | none => contradiction
    | some v => cases v <;> first | rfl | contradiction
  · cases a : f.contraryIntention with
    | none => contradiction
    | some v => cases v <;> first | rfl | contradiction
  · cases a : f.material <;> simp_all [excludedBy18]
  · cases a : g.profile.direction <;> simp_all

/-- A proved one-for-one join to the original blocks. Build actual Group
values on demand, without duplicating 22,639 chapter/source/target triples. -/
structure Batch where
  block : Block
  profiles : List Profile
  aligned : profiles.length = block.count

def Batch.groups (b : Batch) : List Group :=
  b.block.rows.zipWith (fun hit p => ⟨hit, b.block.en, b.block.tc, p⟩) b.profiles

theorem Batch.every_hit (b : Batch) : b.groups.length = b.block.rows.length := by
  simp [Batch.groups, List.length_zipWith, b.aligned, b.block.checked.1]

def Batch.evaluate (b : Batch) (f : Facts) : List (Hit × Decision) :=
  b.groups.map fun g => (g.hit, g.evaluate f)

theorem Batch.every_outcome (b : Batch) (f : Facts) :
    (b.evaluate f).length = b.block.count := by
  simp [Batch.evaluate, b.every_hit, b.block.checked.1]

def Batch.candidates (b : Batch) (f : Facts) : Nat :=
  b.profiles.countP fun p => (assess p b.block.en b.block.tc f).isCandidate

private theorem decisions_count (rows : List Hit) (ps : List Profile) (en tc : State) (f : Facts)
    (lengths : rows.length = ps.length) :
    ((rows.zipWith (fun h p => Group.mk h en tc p) ps).map
      (fun g => (g.hit, g.evaluate f))).countP (fun x => x.2.isCandidate) =
      ps.countP (fun p => (assess p en tc f).isCandidate) := by
  induction rows generalizing ps with
  | nil => cases ps <;> simp_all
  | cons hit rows ih =>
    cases ps with
    | nil => simp at lengths
    | cons p rest =>
      simp only [List.length_cons, Nat.succ.injEq] at lengths
      simp only [List.zipWith_cons_cons, List.map_cons, List.countP_cons, ih rest lengths]
      rfl

theorem Batch.candidates_count_outcomes (b : Batch) (f : Facts) :
    (b.evaluate f).countP (fun x => x.2.isCandidate) = b.candidates f :=
  decisions_count b.block.rows b.profiles b.block.en b.block.tc f
    (b.block.checked.1.trans b.aligned.symm)

structure Checked where
  batch : Batch
  basicCount : Nat
  extendedCount : Nat
  evaluated : batch.candidates basicChecks = basicCount ∧
              batch.candidates allChecks = extendedCount

def Checked.lookup (c : Checked) (chapter source target : String) : Option Group :=
  c.batch.groups.find? fun g =>
    g.hit.chapter == chapter && g.hit.source == source && g.hit.target == target

end HKLaw.CitationScope
