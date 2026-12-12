import HKLaw.Current

/-!
# A conservative structural screen for every edition

Each structural record has a stable identity within one audit, even when its
printed number or XML label is absent or duplicated. The paths below tell a
reviewer what evidence is needed. An operational path never establishes that
a provision applied to a given event. See docs/PROVISIONS.md.
-/
namespace HKLaw.Provisions

inductive Scope where
  | unmarked | operationalPath | checkStatus | checkEdition
  deriving DecidableEq, Repr, Inhabited

inductive Mark where
  | absent | operational | pending | suspended | repealed | omitted
  | expiredSpent | superseded | other
  deriving DecidableEq, Repr

def start (e : Current.Edition) : Scope :=
  if e.latest == some true && e.status == .inEffect && e.statusCode == some 1 &&
      e.pencilMarked == some false then .unmarked else .checkEdition

/-- A child marker cannot silently override an ancestor's review flag. -/
def descend (context : Scope) (marker : Mark) : Scope :=
  match context with
  | .checkEdition | .checkStatus => context
  | _ =>
    match marker with
    | .absent => context
    | .operational => .operationalPath
    | _ => .checkStatus

theorem absent (s : Scope) : descend s .absent = s := by cases s <;> rfl

theorem review_persists (s : Scope) (marks : List Mark)
    (h : s = .checkEdition ∨ s = .checkStatus) : marks.foldl descend s = s := by
  rcases h with rfl | rfl <;> induction marks <;> simp_all [descend]

theorem ordinary_path_iff (marks : List Mark) :
    marks.foldl descend .unmarked = .operationalPath ↔
      .operational ∈ marks ∧ ∀ m ∈ marks, m = .absent ∨ m = .operational := by
  have already (ms : List Mark) :
      ms.foldl descend .operationalPath = .operationalPath ↔
        ∀ m ∈ ms, m = .absent ∨ m = .operational := by
    induction ms with
    | nil => simp
    | cons m ms ih =>
      cases m <;> simp [descend, ih, review_persists .checkStatus ms (Or.inr rfl)]
  induction marks with
  | nil => simp
  | cons m ms ih =>
    cases m <;> simp [descend, ih, already, review_persists .checkStatus ms (Or.inr rfl)]

structure Node where
  edition : Nat
  position : Nat
  parent : Nat
  kind : String
  temporalId : String
  mark : Mark
  scope : Scope
  deriving Repr

def Node.key (n : Node) : Nat × Nat := (n.edition, n.position)

theorem distinct_siblings (a b : Node) (different : a.position ≠ b.position) :
    a.key ≠ b.key := fun eq => different (congrArg Prod.snd eq)

/-- Date, parties, subject and a potential exception must come from a legal
reading of this exact proposition. None represents an unanswered question. -/
structure Evidence where
  versionAndCommencement : Option Bool
  withinScope : Option Bool
  trigger : Option Bool
  exceptionApplies : Option Bool
  deriving Repr

/-- A separate review must clear a status or missing-marker path. The default
review applies to the latest text only. A saving can require a different version. -/
inductive Reading where
  | latest
  | specificallyReviewed
  | savedEarlierText
  | unresolved
  deriving Repr, DecidableEq

inductive Decision where
  | inspectHistory
  | needEvidence
  | conditionsFail
  | conditionsHold
  deriving DecidableEq, Repr

def screen (s : Scope) (reading : Reading) (facts : Evidence) : Decision :=
  if reading = .savedEarlierText then .inspectHistory
  else if reading = .unresolved ∨ (reading = .latest ∧ s ≠ .operationalPath) then .needEvidence
  else match facts with
    | ⟨some true, some true, some true, some false⟩ => .conditionsHold
    | ⟨some _, some _, some _, some _⟩ => .conditionsFail
    | _ => .needEvidence

theorem holds_iff (s : Scope) (r : Reading) (f : Evidence) :
    screen s r f = .conditionsHold ↔
      (r = .specificallyReviewed ∨ (r = .latest ∧ s = .operationalPath)) ∧
      f.versionAndCommencement = some true ∧ f.withinScope = some true ∧
      f.trigger = some true ∧ f.exceptionApplies = some false := by
  rcases f with ⟨v, w, t, x⟩
  simp only [screen]
  split
  · rename_i h
    simp [h]
  · split
    · rename_i h
      rcases h with h | ⟨h, h'⟩
      · simp [h]
      · simp [h, h']
    · rename_i h₁ h₂
      have ok : r = .specificallyReviewed ∨ (r = .latest ∧ s = .operationalPath) := by
        cases r <;> simp_all
      simp only [ok, true_and]
      split <;> simp_all <;> grind

theorem saved_needs_earlier_text (s : Scope) (f : Evidence) :
    screen s .savedEarlierText f = .inspectHistory := by rfl

theorem incomplete_reading (s : Scope) (f : Evidence) :
    screen s .unresolved f = .needEvidence := by simp [screen]

example : screen .operationalPath .latest ⟨some true, some true, some true, none⟩ =
    .needEvidence := by decide

example : screen .checkStatus .latest ⟨some true, some true, some true, some false⟩ =
    .needEvidence := by decide

end HKLaw.Provisions
