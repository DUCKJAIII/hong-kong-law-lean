import HKLaw.Charter

/-!
# Does a phrase point to the provision or to a wider text?

Two grammatical projections, positional comparisons and a separate review step
under Cap. 1 ss. 10A and 10B. A wider word alone establishes no wider legal
effect. The dated anchors and exclusions are described in docs/LOCAL-SCOPE.md.
-/
namespace HKLaw.LocalScope

inductive Word where
  | ordinance | «section» | subsection | part | division | subdivision | paragraph | subparagraph
  | schedule | rule | subrule | regulation | subregulation | rules | regulations
  | order | notice | instrument
  deriving Repr, DecidableEq, BEq, Inhabited

inductive Context where
  | plain | numbered | distributed | otherOrdinance
  deriving Repr, DecidableEq, BEq, Inhabited

inductive Route where
  | same | localNumber | collectiveOrSingle | layout | contrast
  | numbered | distributed | otherOrdinance
  deriving Repr, DecidableEq, BEq, Inhabited

structure Pair where
  subsidiary : Bool
  en : Word
  tc : Word
  context : Context
  caution : Bool
  deriving Repr, DecidableEq, Inhabited

def Pair.route (p : Pair) : Route :=
  match p.context with
  | .numbered => .numbered
  | .distributed => .distributed
  | .otherOrdinance => .otherOrdinance
  | .plain =>
    if p.en = p.tc then .same
    else if (p.en = .rule ∧ p.tc = .rules) ∨ (p.en = .regulation ∧ p.tc = .regulations) then
      .collectiveOrSingle
    else if !p.subsidiary then .contrast
    else match p.en, p.tc with
    | .rule, .section | .regulation, .section | .subrule, .subsection
    | .subregulation, .subsection => .localNumber
    | .section, .subparagraph | .paragraph, .subsection | .paragraph, .section
    | .subparagraph, .paragraph | .subparagraph, .subsection => .layout
    | _, _ => .contrast

def Route.queue : Route → Bool
  | .contrast | .numbered | .distributed | .otherOrdinance => true
  | _ => false

structure Group where
  phrase : Pair
  reported : Route
  size : Nat
  verified : phrase.route = reported ∧ 0 < size

structure Occurrence where
  chapter : String
  printed : String
  block : String
  enPos : Nat
  tcPos : Nat
  pair : Pair
  deriving Repr, DecidableEq, Inhabited

/-- An enclosing unit needs a key unique within this edition. For example use
"Pt12.Div2", not "Div2" if divisions are renumbered in each Part. An absent,
empty or ambiguous label cannot witness either location. -/
structure Place where
  chapter : String
  enclosing : List (Word × String)
  deriving Repr

def Occurrence.sourceSection (x : Occurrence) : String :=
  String.ofList (x.printed.toList.takeWhile (· != '_'))

def Place.key (x : Place) (w : Word) : Option String :=
  match (x.enclosing.filter (·.1 == w)).map Prod.snd with
  | [k] => if k.isEmpty then none else some k
  | _ => none

/-- This asks only about a containment hypothesis in one instrument.
Interpretation extending an Ordinance to subsidiary legislation is separate. -/
def reaches (w : Word) (origin test : Place) : Option Bool := do
  if origin.chapter.isEmpty || test.chapter.isEmpty || origin.chapter != test.chapter then none
  else if w = .ordinance then some true
  else return (← origin.key w) == (← test.key w)

structure Results where
  en : Option Bool
  tc : Option Bool
  deriving Repr, DecidableEq, Inhabited

def Results.apart (x : Results) : Bool :=
  match x.en, x.tc with
  | some b, some c => b != c
  | _, _ => false

theorem both_known (x : Results) :
    x.apart = true ↔ x.en = some true ∧ x.tc = some false ∨
                     x.en = some false ∧ x.tc = some true := by
  rcases x with ⟨a,b⟩
  cases a with
  | none => simp [Results.apart]
  | some a =>
    cases b with
    | none => simp [Results.apart]
    | some b => cases a <;> cases b <;> decide

/-- Only plain main Ordinance readings get an automatic *positional* test.
There is no literal form-to-scope conversion for the other routes. -/
def probe (x : Occurrence) (origin test : Place) : Results :=
  if origin.key .section = some x.sourceSection ∧ x.chapter = origin.chapter ∧
      x.pair.subsidiary = false ∧ x.pair.context = .plain ∧
      x.pair.route ≠ .collectiveOrSingle then
    ⟨reaches x.pair.en origin test, reaches x.pair.tc origin test⟩
  else ⟨none,none⟩

theorem same_word (x : Occurrence) (o t : Place) (h : x.pair.en = x.pair.tc) :
    (probe x o t).apart = false := by
  unfold probe
  split
  · rw [h]
    cases reaches x.pair.tc o t with
    | none => rfl
    | some b => cases b <;> rfl
  · rfl

theorem enters_review (x : Occurrence) (o t : Place) (h : (probe x o t).apart = true) :
    x.pair.route = .contrast := by
  have diff : x.pair.en ≠ x.pair.tc := by
    intro same
    rw [same_word x o t same] at h
    contradiction
  unfold probe at h
  split at h
  · rename_i gate
    have other := gate.2.2.2.2
    simp [Pair.route,gate.2.2.1,gate.2.2.2.1,diff] at other ⊢
    grind
  · contradiction

/-- Reading a location in the same section always gives a different experiment
from moving the material event across a section boundary. -/
theorem section_limit (x : Occurrence) (o t : Place)
    (source : x.chapter = o.chapter) (kind : x.pair.subsidiary = false)
    (context : x.pair.context = .plain) (en : x.pair.en = .section)
    (tc : x.pair.tc = .ordinance) (cap : o.chapter = t.chapter)
    (present : o.chapter.isEmpty = false)
    (os : o.key .section = some x.sourceSection) (ts : t.key .section = some b) :
    (probe x o t).apart = true ↔ x.sourceSection ≠ b := by
  simp [probe, Pair.route, source, kind, context, en, tc, reaches, ← cap, present, os, ts, Results.apart]

/-- Any actual legal reading must be supported separately. The reviewed scope
can also be a contextual construction captured by neither literal projection. -/
inductive Decision where
  | shared | ordinary | reconciled
  deriving Repr, DecidableEq

structure Review where
  authenticPair : Option Bool := none
  issuerAndVersion : Option Bool := none
  inOperationForMatter : Option Bool := none
  editorialScopeChecked : Option Bool := none
  wholeProvisionsAligned : Option Bool := none
  comparisonShowsDifference : Option Bool := none
  ordinaryRulesLeaveDifference : Option Bool := none
  objectAndPurposeConsidered : Option Bool := none
  bestReconciliationSupported : Option Bool := none
  deriving Repr

def decideRoute (p : Pair) (r : Review) : Option Decision :=
  if r.authenticPair = some true ∧ r.issuerAndVersion = some true ∧
      r.inOperationForMatter = some true ∧ r.wholeProvisionsAligned = some true ∧
      (p.caution = true → r.editorialScopeChecked = some true) then
    if r.comparisonShowsDifference = some false then some .shared
    else if r.comparisonShowsDifference = some true ∧ r.ordinaryRulesLeaveDifference = some false then
      some .ordinary
    else if r.comparisonShowsDifference = some true ∧ r.ordinaryRulesLeaveDifference = some true ∧
      r.objectAndPurposeConsidered = some true ∧ r.bestReconciliationSupported = some true then
      some .reconciled
    else none
  else none

theorem no_shortcut (p : Pair) : decideRoute p {} = none := by rfl

theorem swap_words (p : Pair) (r : Review) :
    decideRoute {p with en := p.tc, tc := p.en} r = decideRoute p r := by rfl

theorem caution_stays (p : Pair) (r : Review) (h : p.caution = true)
    (missing : r.editorialScopeChecked ≠ some true) : decideRoute p r = none := by
  simp [decideRoute, h, missing]

theorem reconciliation (p : Pair) (r : Review) :
    decideRoute p r = some .reconciled ↔
      r.authenticPair = some true ∧ r.issuerAndVersion = some true ∧
      r.inOperationForMatter = some true ∧ r.wholeProvisionsAligned = some true ∧
      (p.caution = true → r.editorialScopeChecked = some true) ∧
      r.comparisonShowsDifference = some true ∧ r.ordinaryRulesLeaveDifference = some true ∧
      r.objectAndPurposeConsidered = some true ∧ r.bestReconciliationSupported = some true := by
  unfold decideRoute
  split <;> grind

end HKLaw.LocalScope
