import HKLaw.AddressData
import HKLaw.Timeline

/-!
# Six missing addresses and a positive control

See docs/STALE.md for the bilingual texts, amendments and scope of each
interpretation. Snapshot membership checks the extracted observations.
The printed hierarchies and legislative histories are separate inputs.
-/

namespace HKLaw.Stale
open HKLaw.Addresses
open HKLaw.Addresses.Snapshot

inductive Example where
  | bailTime | bailReview | costsAward | costsRecovery | absence | railway
  deriving Repr, DecidableEq

/-- Literal numbered paths as captured by the bilingual scan. -/
def hit : Example → Hit
  | .bailTime      => ⟨"227", "s122_4", "s119_a", 1⟩
  | .bailReview    => ⟨"227", "s122_6", "s119_a", 1⟩
  | .costsAward    => ⟨"227", "s8A_6", "s69_1", 1⟩
  | .costsRecovery => ⟨"227", "s8A_6", "s69_2", 1⟩
  | .absence       => ⟨"234A", "s254_a_iii", "s239_k_i", 1⟩
  | .railway       => ⟨"372", "s24", "s10_1_c", 1⟩

theorem captured (e : Example) :
    batch003.result = .noExactKey ∧ hit e ∈ batch003.rows := by
  cases e <;> decide +kernel

def control : Hit := ⟨"234A", "s248_b_iii", "s239_1_k_i", 1⟩

theorem control_exists :
    batch067.result = .bothOperational ∧ control ∈ batch067.rows := by
  decide +kernel

private def insertLevel : List Char → Option (List Char)
  | [] => none
  | '_' :: rest => some ('_' :: '1' :: '_' :: rest)
  | c :: rest => (insertLevel rest).map (c :: ·)

/-- For well-formed scanner keys, attempt a single insertion immediately
after the section label. Every other component is preserved. -/
def insertOne (label : String) : Option String :=
  (insertLevel label.toList).map String.ofList

/-- Small hand-checked projection of the current printed hierarchy. Only
the levels needed to test the proposed insertions are included. -/
def printed : Example → List String
  | .bailTime | .bailReview => ["s119", "s119_1", "s119_1_a", "s119_1_b"]
  | .absence => ["s239", "s239_1", "s239_1_k", "s239_1_k_i", "s239_1_k_ii", "s239_2"]
  | .costsAward | .costsRecovery => ["s69"]  -- repeal marker only
  | .railway => ["s10", "s10_1", "s10_2"]

def fullerPath (e : Example) : Option String := do
  let proposed ← insertOne (hit e).target
  if proposed ∈ printed e then some proposed else none

theorem fullerPath_mem (e : Example) (key : String) (h : fullerPath e = some key) :
    key ∈ printed e := by
  unfold fullerPath at h
  cases hi : insertOne (hit e).target with
  | none => simp [hi] at h
  | some k =>
    by_cases hk : k ∈ printed e
    · simp [hi, hk] at h
      exact h ▸ hk
    · simp [hi, hk] at h

theorem insertions :
    fullerPath .bailTime = some "s119_1_a" ∧
    fullerPath .bailReview = some "s119_1_a" ∧
    fullerPath .absence = some control.target ∧
    fullerPath .costsAward = none ∧ fullerPath .costsRecovery = none ∧
    fullerPath .railway = none := by decide

/-- Same failed exact lookup, different editorial questions. A fuller
pinpoint is a candidate for a reader, never an automatic change of law. -/
inductive Review where
  | fullerPinpoint (key : String)
  | checkCostsTransition
  | identifyHistoricScheme
  | unresolved
  deriving Repr, DecidableEq

def review (e : Example) : Review :=
  match fullerPath e with
  | some key => .fullerPinpoint key
  | none =>
    match e with
    | .costsAward | .costsRecovery => .checkCostsTransition
    | .railway => .identifyHistoricScheme
    | _ => .unresolved

theorem review_depends_on_context :
    ¬ ∃ f : Result → Review, ∀ e, f batch003.result = review e := by
  rintro ⟨f, hf⟩
  have clash : review .costsAward = review .railway :=
    (hf .costsAward).symm.trans (hf .railway)
  exact (by decide : review .costsAward ≠ review .railway) clash

/-! ## Cap. 227 s. 8A(5)–(6) and Cap. 492 ss. 14(1), 25 -/

/-- Facts found by the decision maker. The last field represents the
statutory finding of exceptional circumstances making compliance inequitable. -/
structure NoticeFacts where
  servedUnder1 : Bool
  broughtUnder3 : Bool
  exceptional : Bool
  deriving Repr

def costsOrder8A (facts : NoticeFacts) : Bool :=
  facts.servedUnder1 && facts.broughtUnder3 && !facts.exceptional

/-- Screen for s. 14(1) alone. Assume criminal proceedings, a single
identified offence and the original commencement date of 17 January 1997.
The caller supplies proof of an award to the prosecutor under Part III.
No conclusion on other recovery mechanisms follows from a negative result. -/
def section14Screen (offenceDay : Nat) (prosecutorAwardPartIII : Bool) : Option Bool :=
  if Timeline.validDay offenceDay && offenceDay ≤ 20261207 then
    some (decide (19970117 ≤ offenceDay) && prosecutorAwardPartIII)
  else none

theorem transition_controls :
    section14Screen 19970116 true = some false ∧
    section14Screen 19970117 true = some true ∧
    section14Screen 19970117 false = some false ∧
    section14Screen 19970229 true = none ∧
    section14Screen 20261208 true = none := by decide

/-- Even on a fixed eligible date, a lookup seeing only the s. 8A facts
cannot recover the result for both values of the independent Part III
premise. Both example records are synthetic. -/
theorem award_does_not_settle_recovery :
    ¬ ∃ f : NoticeFacts → Option Bool, ∀ facts, costsOrder8A facts = true →
      ∀ partIII, f facts = section14Screen 20260101 partIII := by
  rintro ⟨f, hf⟩
  have same := hf ⟨true, true, false⟩ (by decide)
  have clash := (same true).symm.trans (same false)
  exact (by decide : section14Screen 20260101 true ≠ section14Screen 20260101 false) clash

theorem exceptional_circumstances (served brought : Bool) :
    costsOrder8A ⟨served, brought, true⟩ = false := by
  simp [costsOrder8A]

/-! ## Cap. 372 s. 24 and Second Schedule Part I s. 4(a) -/

inductive Edition where
  | archived | currentSnapshot
  deriving Repr, DecidableEq

/-- A projection of former and current s. 10(1), confined to this scheme.
The historical source identifies the scheme existing on the appointed day. -/
def schemeDate (edition : Edition) (key : String) : Option Nat :=
  match edition with
  | .archived => if key = "s10_1_c" then some 19830201 else none
  | .currentSnapshot => none

theorem same_words_different_edition :
    schemeDate .archived (hit .railway).target = some 19830201 ∧
    schemeDate .currentSnapshot (hit .railway).target = none ∧
    "s10_1" ∈ printed .railway ∧ (hit .railway).target ∉ printed .railway := by
  decide

end HKLaw.Stale
