import Std

/-!
# Flat statutory lists in paired Hong Kong legislation

Items are whole propositions labelled (a), (b), etc. They may have their own
internal logic. Only the outer connective and one reviewed legal frame are
evaluated here. See docs/CLAUSE-LISTS.md for scope, assumptions and examples.
-/
namespace HKLaw.ClauseLists

inductive English where
  | must | shall | appliesIf | mayRefuseIf | offenceIf
  deriving Repr, DecidableEq

inductive Chinese where
  | xu | shiYong | keJuJue | keJuJueAny | jiShuFanZui
  deriving Repr, DecidableEq

inductive Frame where
  | checklist | applicability | refusal | elements
  deriving Repr, DecidableEq

inductive Link where
  | all | any
  deriving Repr, DecidableEq

def English.reading : English → Frame
  | .must | .shall => .checklist
  | .appliesIf => .applicability
  | .mayRefuseIf => .refusal
  | .offenceIf => .elements

def Chinese.reading : Chinese → Frame
  | .xu => .checklist
  | .shiYong => .applicability
  | .keJuJue | .keJuJueAny => .refusal
  | .jiShuFanZui => .elements

/-- Exact suffixes after the text normalization described in the evidence notes. -/
def pairedLink (en tc : String) : Option Link :=
  if en = "; and" ∧ tc = ";及" then some .all
  else if en = "; or" ∧ tc = ";或" then some .any
  else none

theorem all_evidence (en tc : String) :
    pairedLink en tc = some .all ↔ en = "; and" ∧ tc = ";及" := by
  unfold pairedLink
  split <;> simp_all

theorem any_evidence (en tc : String) :
    pairedLink en tc = some .any ↔ en = "; or" ∧ tc = ";或" := by
  unfold pairedLink
  split <;> simp_all

structure Location where
  chapter : String
  version : String
  printed : String
  deriving Repr, DecidableEq

structure Row where
  loc : Location
  /-- First the introductory block, then the lettered paragraphs. -/
  enPositions : List Nat
  tcPositions : List Nat
  en : English
  tc : Chinese
  linkEN : String
  linkTC : String
  deriving Repr, DecidableEq

structure Reading where
  frame : Frame
  link : Link
  deriving Repr, DecidableEq

def Row.letters (r : Row) : List Char :=
  "abcdefgh".toList.take (r.enPositions.length - 1)

def Row.reading (r : Row) : Option Reading := do
  guard (r.enPositions.length = r.tcPositions.length ∧
    3 ≤ r.enPositions.length ∧ r.enPositions.length ≤ 9 ∧
    (0 :: r.enPositions).Pairwise (· < ·) ∧ (0 :: r.tcPositions).Pairwise (· < ·))
  guard (r.en.reading = r.tc.reading)
  let link ← pairedLink r.linkEN r.linkTC
  guard ((r.en.reading = .checklist → link = .all) ∧ (r.en.reading = .refusal → link = .any))
  return ⟨r.en.reading, link⟩

/-- Unknown facts are not false. The empty list is unsupported. -/
def combine (link : Link) (xs : List (Option Bool)) : Option Bool :=
  if xs = [] then none else
    match link with
    | .all => if some false ∈ xs then some false else if none ∈ xs then none else some true
    | .any => if some true ∈ xs then some true else if none ∈ xs then none else some false

theorem one_failure (xs : List (Option Bool)) :
    combine .all xs = some false ↔ some false ∈ xs := by
  by_cases h : xs = []
  · simp [h, combine]
  · by_cases hf : some false ∈ xs <;> simp [combine, h, hf]

theorem one_success (xs : List (Option Bool)) :
    combine .any xs = some true ↔ some true ∈ xs := by
  by_cases h : xs = []
  · simp [h, combine]
  · by_cases ht : some true ∈ xs <;> simp [combine, h, ht]

theorem all_required (xs : List (Option Bool)) :
    combine .all xs = some true ↔ xs ≠ [] ∧ ∀ x ∈ xs, x = some true := by
  simp only [combine]
  split
  · simp_all
  · split
    · rename_i hf
      constructor
      · intro h; contradiction
      · intro h
        have := h.2 _ hf
        contradiction
    · split
      · rename_i hn
        constructor
        · intro h; contradiction
        · intro h
          have := h.2 _ hn
          contradiction
      · constructor
        · intro _
          refine ⟨by assumption, ?_⟩
          intro x hx
          cases x with
          | none => contradiction
          | some b => cases b <;> simp_all
        · intro _; rfl

theorem incomplete_any (xs : List (Option Bool)) (missing : none ∈ xs)
    (noWitness : some true ∉ xs) : combine .any xs = none := by
  simp [combine, noWitness, missing]

theorem incomplete_all (xs : List (Option Bool)) (missing : none ∈ xs)
    (noFailure : some false ∉ xs) : combine .all xs = none := by
  simp [combine, noFailure, missing]

/-- One fact file concerns one event, actor and provision. An absent letter
means unknown. Do not use false for a paragraph still awaiting review. -/
structure Review where
  source : Option Location := none
  caseKey : String := ""
  versionAndAuthority : Option Bool := none
  readingConfirmed : Option Bool := none
  sharedConditions : Option Bool := none
  exceptionApplies : Option Bool := none
  /-- Verify an inclusive reading before applying the alternative test. -/
  inclusiveAlternatives : Option Bool := none
  items : List (Char × Bool) := []
  deriving Repr

inductive Outcome where
  | unknown | outside | excepted
  | checklistMet | checklistMissed
  | notTriggered | applies | mayRefuse | elements
  deriving Repr, DecidableEq

/-- For a checklist we test the specified contents or performances.
For conditions we test a route to a result, never its converse. -/
def conclude (frame : Frame) (value : Option Bool) : Outcome :=
  match frame, value with
  | _, none => .unknown
  | .checklist, some true => .checklistMet
  | .checklist, some false => .checklistMissed
  | _, some false => .notTriggered
  | .applicability, some true => .applies
  | .refusal, some true => .mayRefuse
  | .elements, some true => .elements

/-- Missing answers are allowed. Foreign or duplicate labels invalidate the input. -/
def answers (letters : List Char) (facts : List (Char × Bool)) : Option (List (Option Bool)) := do
  let keys := facts.map Prod.fst
  guard (keys.Nodup ∧ keys.all (fun k => letters.contains k) = true)
  return letters.map fun k => facts.lookup k

def applyReading (letters : List Char) (plan : Reading) (r : Review) : Outcome :=
  if plan.link = .any ∧ r.inclusiveAlternatives ≠ some true then .unknown
  else
    match answers letters r.items with
    | none => .unknown
    | some values => conclude plan.frame (combine plan.link values)

def evaluate (row : Row) (r : Review) : Outcome :=
  if r.source ≠ some row.loc ∨ r.caseKey = "" ∨ r.readingConfirmed ≠ some true then .unknown
  else
    match row.reading, r.versionAndAuthority, r.sharedConditions, r.exceptionApplies with
    | some plan, some true, some true, some false => applyReading row.letters plan r
    | some _, some true, some true, some true => .excepted
    | some _, some _, some _, some _ => .outside
    | _, _, _, _ => .unknown

theorem no_default (row : Row) : evaluate row {} = .unknown := by
  simp [evaluate]

theorem unresolved_exception (row : Row) (r : Review) (h : r.exceptionApplies = none) :
    evaluate row r = .unknown := by
  simp [evaluate, h]

theorem unchecked_alternatives (letters : List Char) (f : Frame) (r : Review)
    (h : r.inclusiveAlternatives ≠ some true) :
    applyReading letters ⟨f, .any⟩ r = .unknown := by
  simp [applyReading, h]

theorem refusal_needs_grounds (row : Row) (r : Review) (h : evaluate row r = .mayRefuse) :
    r.source = some row.loc ∧ r.versionAndAuthority = some true ∧
    r.sharedConditions = some true ∧ r.exceptionApplies = some false ∧
    r.inclusiveAlternatives = some true ∧ row.reading = some ⟨.refusal, .any⟩ ∧
    ∃ xs, answers row.letters r.items = some xs ∧ some true ∈ xs := by
  unfold evaluate at h
  split at h
  · contradiction
  · rename_i ready
    simp [not_or] at ready
    split at h
    · rename_i plan shape edition shared exception
      refine ⟨ready.1, edition, shared, exception, ?_⟩
      unfold applyReading at h
      split at h
      · contradiction
      · rename_i link
        split at h
        · contradiction
        · rename_i xs provided
          have hx : plan.frame = .refusal ∧ combine plan.link xs = some true := by
            cases ef : plan.frame <;> cases ev : combine plan.link xs with
            | none => simp [ef, ev, conclude] at h
            | some b => cases b <;> simp_all [conclude]
          obtain ⟨kind, ok⟩ := hx
          have disj : plan.link = .any := by
            unfold Row.reading at shape
            simp [guard, Option.bind_eq_some_iff] at shape
            grind
          have same : plan = ⟨.refusal, .any⟩ := by cases plan; simp_all
          exact ⟨by grind, shape.trans (congrArg some same), xs, provided, (one_success xs).mp (disj ▸ ok)⟩
    · contradiction
    · contradiction
    · contradiction

end HKLaw.ClauseLists
