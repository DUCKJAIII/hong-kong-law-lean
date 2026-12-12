import Std

/-!
# Three bilingual cross-reference comparisons

The inputs below are reviewed readings of the HKeL release identified in
docs/PAIRED.md. The witnesses concern the supplied paths and topic tags.
Neither language receives priority. No legal effect is inferred.
-/

namespace HKLaw.Paired

structure Address where
  chapter : Nat
  sectionNo : String
  subsection : Option Nat
  deriving Repr, DecidableEq

inductive Topic where
  | assessment
  | designation
  | boardRecords
  | soleDirector
  | service
  | withdrawal
  deriving Repr, DecidableEq

inductive Evidence where
  | present (topic : Topic)
  | absent
  | unknown
  deriving Repr, DecidableEq

/-- The only complete subsection inventory used here is Cap. 290 s. 27.
Missing entries in the rest of this selected evidence remain unknown. -/
def evidence : Address → Evidence
  | ⟨290, "27", some n⟩ =>
    if n ∈ [1, 2] then .present .assessment else .absent
  | ⟨290, "27A", some 3⟩ => .present .designation
  | ⟨622, "481", some 1⟩ => .present .boardRecords
  | ⟨622, "483", some 1⟩ => .present .soleDirector
  | ⟨240, "3", some 3⟩ => .present .service
  | ⟨240, "3", some 4⟩ => .present .service
  | ⟨240, "4", none⟩ => .present .withdrawal
  | _ => .unknown

structure Pair where
  en : Address
  tc : Address
  deriving Repr, DecidableEq

inductive Review where
  | unassessed
  | sameAddress
  | missingTarget
  | distinctTopics
  | distinctAddresses
  deriving Repr, DecidableEq

/-- Source alignment includes the definition, version and target instrument. -/
def review (aligned : Bool) (p : Pair) : Review :=
  if !aligned then .unassessed
  else match evidence p.en, evidence p.tc with
    | .unknown, _ | _, .unknown => .unassessed
    | .absent, _ | _, .absent => .missingTarget
    | .present a, .present b =>
      if p.en = p.tc then .sameAddress
      else if a = b then .distinctAddresses else .distinctTopics

/-- Cap. 290 s. 28(1)(b), designation of an accredited body. -/
def adoption : Pair := ⟨⟨290, "27A", some 3⟩, ⟨290, "27", some 3⟩⟩

theorem adoption_witness :
    evidence adoption.en = .present .designation ∧ evidence adoption.tc = .absent ∧
    review true adoption = .missingTarget := by decide

/-- Cap. 622 s. 619(6), specified record, paragraph (b). -/
def resolutions : Pair := ⟨⟨622, "481", some 1⟩, ⟨622, "483", some 1⟩⟩

theorem records_witness :
    evidence resolutions.en = .present .boardRecords ∧
    evidence resolutions.tc = .present .soleDirector ∧
    review true resolutions = .distinctTopics ∧
    review true ⟨resolutions.tc, resolutions.tc⟩ = .sameAddress := by decide

/-- Cap. 375 s. 2(2)(a)(i) cites Cap. 240. This comparison treats the
unparenthesized second number in Chinese as a separate section. -/
def notice : Pair := ⟨⟨240, "3", some 4⟩, ⟨240, "4", none⟩⟩

theorem service_witness :
    evidence notice.en = .present .service ∧ evidence notice.tc = .present .withdrawal ∧
    review true notice = .distinctTopics ∧
    review true ⟨notice.en, notice.en⟩ = .sameAddress ∧
    review true ⟨⟨240, "3", some 3⟩, notice.en⟩ = .distinctAddresses := by decide

theorem unaligned (p : Pair) : review false p = .unassessed := by rfl

theorem unknown_is_not_absence :
    review true ⟨adoption.en, ⟨290, "28", some 1⟩⟩ = .unassessed := by decide

/-- A lookup restricted to target existence loses the topic evidence. -/
def existsInSample (a : Address) : Bool :=
  match evidence a with
  | .present _ => true
  | _ => false

/-- A selector that sees only two existence bits cannot always choose the
board-record target, even when both addresses exist and exactly one matches.
The second pair is a synthetic reversal of the observed pair. -/
theorem no_existence_only_selector :
    ¬ ∃ choose : Bool → Bool → Bool,
      ∀ p : Pair, existsInSample p.en = true → existsInSample p.tc = true →
        evidence p.en ≠ evidence p.tc →
        (evidence p.en = .present .boardRecords ∨ evidence p.tc = .present .boardRecords) →
        (choose (existsInSample p.en) (existsInSample p.tc) = true ↔
          evidence p.en = .present .boardRecords) := by
  rintro ⟨choose, works⟩
  have en : choose true true = true :=
    (works resolutions rfl rfl (by decide) (by decide)).mpr rfl
  let reversed : Pair := ⟨resolutions.tc, resolutions.en⟩
  have wrong := (works reversed rfl rfl (by decide) (by decide)).mp en
  exact (by decide : evidence resolutions.tc ≠ .present .boardRecords) wrong

end HKLaw.Paired
