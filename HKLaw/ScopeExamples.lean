import HKLaw.LocalScopeData
import HKLaw.Qualifications
import HKLaw.Fines

/-!
# What difference could a scope word make?

Hypothetical tests for actual paired provisions. Each position comes from the
two recorded structural paths. None of these experiments selects the controlling
construction of an authentic text. See docs/LOCAL-SCOPE.md.
-/
namespace HKLaw.LocalScope.Examples
open Snapshot HKLaw.Charter

/-- Entering a different Division while remaining in Part 12 changes which of
the two literal scopes reaches the occurrence. It need not change the meaning. -/
def definition625 (site : Place) : Results := probe cap622_s625_leadIn at622_s625 site

theorem crossing_divisions :
    at622_s625.key .part = some "P12" ∧ at622_s625.key .division = some "P12_D2" ∧
    at622_s628.key .division = some "P12_D2" ∧
    at622_s659.key .division = some "P12_D4" ∧
    definition625 at622_s628 = ⟨some true, some true⟩ ∧
    definition625 at622_s659 = ⟨some false, some true⟩ ∧
    definition625 at622_s619 = ⟨some false, some true⟩ ∧
    definition625 at522_s86 = ⟨none, none⟩ := by decide +kernel

/-- Is there a route to the s. 657 definition? This second test explicitly
includes the local definition in s. 619(6), with its own input. -/
def uses657 (site : Place) (ownDefinition625Equivalent : Option Bool) : Results :=
  let pair := definition625 site
  ⟨disj ownDefinition625Equivalent pair.en, disj ownDefinition625Equivalent pair.tc⟩

theorem local_definition :
    (definition625 at622_s619).apart = true ∧
    uses657 at622_s619 (some true) = ⟨some true,some true⟩ ∧
    uses657 at622_s659 none = ⟨none,some true⟩ ∧
    (uses657 at622_s659 (some false)).apart = true := by decide +kernel

/-- A missing enclosing Schedule leaves the Chinese literal test open.
It cannot establish that an instrument under Cap. 42 has no saving. -/
theorem no_enclosing_schedule :
    at514_s159.key .part = some "P19" ∧ at514_s159.key .schedule = none ∧
    probe cap514_s159_1_leadIn at514_s159 at514_s155 = ⟨some true,none⟩ ∧
    probe cap514_s159_2_leadIn at514_s159 at514_s155 = ⟨some true,some true⟩ ∧
    decideRoute cap514_s159_1_leadIn.pair {} = none := by decide +kernel

/-- Section 155 involves a correspondence question separate from the definition.
An affirmative result concerns only survival against the repeals by this
Ordinance, and effect as under the corresponding provision. -/
structure Patent where
  reviewedMeaningCovers42 : Option Bool
  preCommencementVersionConfirmed : Option Bool
  instrumentMadeOrThingDoneUnderOldLaw : Option Bool
  couldHaveBeenDoneUnderCorrespondingProvision : Option Bool
  deriving Repr

def saved155 (p : Patent) : Option Bool :=
  conj (conj p.reviewedMeaningCovers42 p.preCommencementVersionConfirmed)
    (conj p.instrumentMadeOrThingDoneUnderOldLaw p.couldHaveBeenDoneUnderCorrespondingProvision)

private theorem both (a b : Option Bool) : conj a b = some true ↔ a = some true ∧ b = some true := by
  cases a with
  | none => cases b with
    | none => decide
    | some x => cases x <;> decide
  | some x =>
    cases x <;> cases b with
    | none => decide
    | some y => cases y <;> decide

theorem needs_correspondence (p : Patent) (ok : saved155 p = some true) :
    p.reviewedMeaningCovers42 = some true ∧ p.preCommencementVersionConfirmed = some true ∧
    p.instrumentMadeOrThingDoneUnderOldLaw = some true ∧
    p.couldHaveBeenDoneUnderCorrespondingProvision = some true := by
  simpa only [saved155, both, and_assoc] using ok

theorem no_crosswalk_from_a_single_label :
    cap155S_s78_content.pair.route = .contrast ∧
    at155S_s78.key .division = some "P7_D6" ∧
    at155S_s78.key .subdivision = none ∧
    probe cap155S_s78_content at155S_s78 at155S_s78 = ⟨none,none⟩ ∧
    cap1161_s14_2_f_leadIn.pair.route = .numbered ∧
    cap542_s20U_2_b_i_content.pair.route = .distributed ∧
    probe cap511_s48_3_content at511_s47 at511_s47 = ⟨none,none⟩ := by decide +kernel

namespace Designs

/-- Cap. 522 s. 86(1)–(2). Stamping an article concerns the representation
element. An untrue claim of registration in respect of that article is separate.
The predicates below concern the same person, article, design and occasion. -/
structure Facts where
  lawApplies : Option Bool := none
  designApplied : Option Bool := none
  disposedForValue : Option Bool := none
  otherRepresentationOfRegistration : Option Bool := none
  bearsEitherRegistrationWord : Option Bool := none
  otherAppliedIndicationExpressOrImplied : Option Bool := none
  registeredInRespectOfArticle : Option Bool := none
  deriving Repr

def deemedRepresentation (f : Facts) : Option Bool :=
  conj f.disposedForValue (disj f.bearsEitherRegistrationWord f.otherAppliedIndicationExpressOrImplied)

def preliminary (f : Facts) : Option Bool :=
  conj (conj f.lawApplies f.designApplied)
    (conj f.disposedForValue
      (conj (disj f.otherRepresentationOfRegistration (deemedRepresentation f))
        (f.registeredInRespectOfArticle.map (!·))))

theorem mark_is_insufficient (f : Facts) (ok : preliminary f = some true) :
    f.lawApplies = some true ∧ f.designApplied = some true ∧
    f.disposedForValue = some true ∧ f.registeredInRespectOfArticle = some false := by
  simp only [preliminary,both] at ok
  rcases ok with ⟨⟨a,b⟩,c,_,d⟩
  exact ⟨a,b,c,by cases h : f.registeredInRespectOfArticle with
                   | none => simp [h] at d
                   | some x => cases x <;> simp_all⟩

/-- The question is whether the accused's proof would bring this express
defence into play in proceedings for the charged offence, given each scope.
A false result says nothing about other defences, culpability or sentence. -/
def defence (charge : Place) (proceedings dueDiligenceProved : Option Bool) : Results :=
  let scope := probe cap522_s86_3_content at522_s86 charge
  let premise := conj proceedings dueDiligenceProved
  ⟨conj premise scope.en, conj premise scope.tc⟩

theorem another_charge (p d : Option Bool) :
    (defence at522_s87 p d).apart = true ↔ p = some true ∧ d = some true := by
  rw [← both]
  unfold defence
  change (Results.mk (conj (conj p d) (some false)) (conj (conj p d) (some true))).apart = true ↔ _
  cases conj p d with
  | none => decide
  | some b => cases b <;> decide

def marked : Facts := {
  lawApplies := some true, designApplied := some true, disposedForValue := some true,
  otherRepresentationOfRegistration := some false, bearsEitherRegistrationWord := some true }

theorem different_questions :
    deemedRepresentation marked = some true ∧ preliminary marked = none ∧
    preliminary {marked with registeredInRespectOfArticle := some true} = some false ∧
    preliminary {marked with registeredInRespectOfArticle := some false} = some true ∧
    preliminary {marked with registeredInRespectOfArticle := some false, disposedForValue := some false} =
      some false ∧
    defence at522_s86 (some true) (some true) = ⟨some true, some true⟩ ∧
    defence at522_s85 (some true) (some true) = ⟨some false, some true⟩ ∧
    defence at522_s87 (some true) (some true) = ⟨some false, some true⟩ ∧
    defence at522_s87 (some true) none = ⟨some false,none⟩ ∧
    HKLaw.Fines.amount 3 = some 10000 ∧ HKLaw.Fines.amount 4 = some 25000 := by decide +kernel

end Designs

open HKLaw.Qualifications.Estate

def ordinaryReview : Review := {
  authenticPair := some true, issuerAndVersion := some true, inOperationForMatter := some true,
  wholeProvisionsAligned := some true, comparisonShowsDifference := some true,
  ordinaryRulesLeaveDifference := some false }

theorem estate_agreements :
    cap511_s47_3_content.pair.route = .same ∧ cap511_s48_3_content.pair.route = .contrast ∧
    cap511_s48_3_content.pair.caution = true ∧
    decideRoute cap511_s48_3_content.pair ordinaryReview = none ∧
    decideRoute cap511_s48_3_content.pair {ordinaryReview with editorialScopeChecked := some true} =
      some .ordinary ∧
    for45 exampleHome onlyElsewhere .section48 = .outside ∧
    for45 exampleHome onlyElsewhere .ordinance = .engaged .notProperlyExecutedFor45 ∧
    commonResult exampleHome onlyElsewhere = .unknown := by decide +kernel

end HKLaw.LocalScope.Examples
