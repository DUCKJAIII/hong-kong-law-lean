import HKLaw.Charter
import HKLaw.CorporateData
import HKLaw.NormData

/-!
# Change of company name by special resolution

Sections 3, 100, 101 and 107 of Cap. 622. The registration branches below
test s. 100 in particular. A name clearing that section has not necessarily
met the other requirements for registration. See docs/COMPANY-NAME.md.
-/
namespace HKLaw.CompanyName
open HKLaw.Charter HKLaw.Norms

def priorName : Guard :=
  .all [.fact "part17ARegistration", .fact "registeredNonHKCompanyImmediatelyBefore",
        .either (.fact "sameCorporateNameImmediatelyBefore") (.fact "sameApprovedNameImmediatelyBefore")]

def automaticBar : Guard :=
  .any [.both (.fact "sameAsIndexedName") (.neg priorName),
        .fact "sameAsStatutoryBodyName", .fact "registrarConsidersUseCriminal",
        .fact "registrarConsidersOffensive", .fact "registrarConsidersContraryToPublicInterest"]

def approvalNeeded : Guard :=
  .any [.fact "registrarSeesLikelyCentralOrHKGovernmentConnection",
        .fact "containsExpressionInCurrentOrder101", .fact "sameNameAsDirection108Or109Or771",
        .both (.fact "sameNameAsFormerDirection22Or22A") (.atLeast "formerDirectionDate" 20101210)]

def barred : Guard :=
  .either automaticBar (.both approvalNeeded (.neg (.fact "registrarPriorApproval")))

private def actorConduct : Guard :=
  .any [.fact "individualAuthorised", .fact "individualPermitted", .fact "individualParticipated"]

private def direct : Guard :=
  .both (.either (.fact "officerOfCompany") (.fact "shadowDirectorOfCompany")) actorConduct

private def indirect : Guard :=
  .all [.either (.fact "officerOfIntermediary") (.fact "shadowDirectorOfIntermediary"),
        .either (.fact "bodyCorporateOfficerOfCompany") (.fact "bodyCorporateShadowDirectorOfCompany"),
        .any [.fact "intermediaryAuthorised", .fact "intermediaryPermitted", .fact "intermediaryParticipated"],
        actorConduct]

def rules : List Rule := [
  ⟨3, "responsible-direct", "Person directly connected to the company", .definition,
    "Qualify under section 3(2) for this contravention or failure",
    .both (.fact "coveredResponsiblePersonProvision") direct, .no⟩,
  ⟨3, "responsible-intermediary", "Person connected through the same body corporate", .definition,
    "Qualify under section 3(3) for this contravention or failure",
    .both (.fact "coveredResponsiblePersonProvision") indirect, .no⟩,
  ⟨100, "bar", "Company", .prohibition,
    "Register using the name within section 100(1)", automaticBar, .no⟩,
  ⟨100, "index-carveout", "Company registering under Part 17A", .status,
    "Disapply only the identical index name restriction", priorName, .no⟩,
  ⟨100, "prior-approval", "Company", .prohibition,
    "Register using the name within section 100(2)", approvalNeeded, .fact "registrarPriorApproval"⟩,
  ⟨101, "specify", "Financial Secretary", .power,
    "Specify words or expressions by order for section 100(2)(b)",
    .fact "orderPublishedInGazette", .no⟩,
  ⟨107, "special-resolution", "Company", .power,
    "Use the special resolution procedure to change its name", .fact "coveredCompany", .no⟩,
  ⟨107, "deliver", "Company", .duty,
    "Deliver a specified-form notice of the change to the Registrar for registration within 15 days after passage",
    .fact "validNameChangeSpecialResolutionPassed", .no⟩,
  ⟨107, "replace-entry", "Registrar", .duty,
    "Enter the new name in place of the old name in the Companies Register",
    .fact "receivedNoticeUnder107Two", barred⟩,
  ⟨107, "issue", "Registrar", .duty,
    "Issue the company a certificate of change of name", .fact "receivedNoticeUnder107Two", barred⟩,
  ⟨107, "effective", "Change of name", .status,
    "Take effect on the date the certificate of change of name is issued",
    .fact "certificateOfChangeIssued", .no⟩,
  ⟨107, "continuity", "Company", .status,
    "Retain rights and obligations without the change itself impairing proceedings by or against the company",
    .fact "nameChangedUnder107", .no⟩,
  ⟨107, "litigation", "Person conducting proceedings", .power,
    "Use the new company name to start or continue those proceedings",
    .both (.fact "nameChangedUnder107") (.fact "couldBringOrContinueProceedingsUnderFormerName"), .no⟩,
  ⟨107, "company-contravention", "Company", .status,
    "Meet the company branch of the section 107(6) offence provision",
    .fact "companyContravened107Two", .no⟩,
  ⟨107, "responsible-contravention", "Responsible person", .status,
    "Meet the person branch of the section 107(6) offence provision",
    .both (.fact "companyContravened107Two") (.either direct indirect), .no⟩,
  ⟨107, "continuing", "Company or responsible person", .status,
    "Meet the separate continuing-offence condition for the daily rate",
    .all [.fact "companyContravened107Two", .either (.fact "companyItself") (.either direct indirect),
          .fact "offenceContinuesForRelevantDay"], .no⟩
]

/-- At this paired address the two observations include a duty and a 15-day period. -/
theorem notice_operands :
    Snapshot.changeNotice.reading.form = some .duty ∧
    Snapshot.changeNotice.reading.days = some 15 := by decide +kernel

/-- An ordinary filing at the Companies Registry is not a court office act.
The caller establishes the event, source, reading, exceptions and s. 2 context. -/
def noticeEnd (review : Review) (contrary : Option Bool)
    (calendar : List (Option Days.Day)) : Option Nat :=
  lastDay review Snapshot.changeNotice.reading ⟨some true, contrary, some true, some .ordinary⟩ calendar

/-- Delivery of the first legally sufficient notice, or positive evidence of
its absence through the end of a specified day. The time unit is the number
of civil days since passage. This model leaves same-day timing to review. -/
inductive Filing where
  | firstValid (offset : Nat)
  | absentThrough (endOfDay : Nat)
  | unknown
  deriving DecidableEq, Repr

def missed (deadline : Option Nat) (filing : Filing) : Option Bool :=
  match deadline, filing with
  | some (d+1), .firstValid (k+1) => some (decide (d < k))
  | some (d+1), .absentThrough n => if n > d then some true else none
  | _, _ => none

def lateNotice (review : Review) (contrary : Option Bool) (calendar : List (Option Days.Day))
    (filing : Filing) : Option Bool := missed (noticeEnd review contrary calendar) filing

theorem timing (n k : Nat) :
    missed (some (n+1)) (.firstValid (k+1)) = some true ↔ n < k := by simp [missed]

theorem short_record (d k : Nat) (h : k < d) : missed (some d) (.absentThrough k) = none := by
  cases d <;> simp [missed] <;> omega

theorem context_required (r : Review) (ds : List (Option Days.Day)) (filing : Filing) :
    lateNotice r none ds filing = none := by
  unfold lateNotice noticeEnd lastDay
  rw [notice_operands.2]
  cases r.cleared <;> rfl

theorem contrary_intention (r : Review) (ds : List (Option Days.Day)) (filing : Filing) :
    lateNotice r (some true) ds filing = none := by
  unfold lateNotice noticeEnd
  rw [no_date_if_displaced _ _ _ rfl]
  rfl

/-- Holiday and warning assumptions are hypothetical calendar evidence. -/
def shifted : List (Option Days.Day) :=
  List.replicate 14 (some default) ++ [some {holiday := true}, some {blackRain := true}, some default]

theorem two_day_roll :
    noticeEnd hypothetical (some false) shifted = some 17 ∧
    lateNotice hypothetical (some false) shifted (.firstValid 17) = some false ∧
    lateNotice hypothetical (some false) shifted (.firstValid 18) = some true ∧
    lateNotice hypothetical (some false) shifted (.absentThrough 16) = none ∧
    lateNotice hypothetical (some false) shifted (.absentThrough 17) = some true := by
  decide +kernel

/-- This route is confined to failure to deliver a valid notice in time.
Even a known missed deadline needs an independent conclusion on contravention.
An apparent conflict, missing evidence or a different legal theory is withheld. -/
def lateBreach (late confirmed : Option Bool) : Option Bool :=
  match late, confirmed with
  | some true, known => known
  | some false, some false => some false
  | _, _ => none

theorem lateBreach_iff (late confirmed : Option Bool) :
    lateBreach late confirmed = some true ↔ late = some true ∧ confirmed = some true := by
  rcases late with _ | (_ | _) <;> rcases confirmed with _ | (_ | _) <;> decide

def route107 (review : Review) (contrary : Option Bool) (calendar : List (Option Days.Day))
    (filing : Filing) (confirmed : Option Bool) (party : CorporateBreach.Party)
    (continuing : Option Bool := none) : CorporateBreach.Result :=
  CorporateBreach.for107 (lateBreach (lateNotice review contrary calendar filing) confirmed)
    party continuing

theorem companyTrigger (review : Review) (contrary : Option Bool)
    (calendar : List (Option Days.Day)) (filing : Filing) (confirmed continuing : Option Bool) :
    (route107 review contrary calendar filing confirmed .company continuing).trigger = some true ↔
      lateNotice review contrary calendar filing = some true ∧ confirmed = some true :=
  lateBreach_iff _ _

theorem routedLate (review : Review) (contrary : Option Bool)
    (ds : List (Option Days.Day)) (f : Filing) (confirmed c : Option Bool) (p : CorporateBreach.Party) :
    CorporateBreach.assess? CorporateBreach.rules "s107_6" "s107_2"
      (lateBreach (lateNotice review contrary ds f) confirmed) p c =
        some (route107 review contrary ds f confirmed p c) :=
  CorporateBreach.routed107 _ _ _

theorem separateEvidence :
    let check := fun f confirmation p c =>
      route107 hypothetical (some false) shifted f confirmation p c
    (check (.firstValid 18) none .company (some true)).trigger = none ∧
    (check (.firstValid 17) (some true) .company none).trigger = none ∧
    (check (.absentThrough 16) (some true) .company none).trigger = none ∧
    (check (.absentThrough 17) (some true) .company none) =
      ⟨some true, some 3, none, none⟩ ∧
    (check (.absentThrough 18) (some true) .company (some true)) =
      ⟨some true, some 3, some 300, some true⟩ ∧
    (check (.absentThrough 18) (some true)
      (.person {personAtCompany.officer := some true}) (some true)).level = none := by
  decide +kernel

theorem approval_is_not_general :
    let w : World := { facts := [("receivedNoticeUnder107Two", true), ("registrarPriorApproval", true),
        ("sameAsStatutoryBodyName", true)] }
    run rules 107 "issue" w = some .excluded ∧
    run rules 107 "effective" w = some .unknown ∧
    run rules 107 "deliver" w = some .unknown := by decide +kernel

theorem date_of_direction :
    let w : World := { facts := [("sameNameAsFormerDirection22Or22A", true), ("registrarPriorApproval", false),
        ("sameNameAsDirection108Or109Or771", false), ("containsExpressionInCurrentOrder101", false),
        ("registrarSeesLikelyCentralOrHKGovernmentConnection", false)] }
    run rules 100 "prior-approval" {w with numbers := [("formerDirectionDate", 20101209)]} = some .outside ∧
    run rules 100 "prior-approval" {w with numbers := [("formerDirectionDate", 20101210)]} = some .engaged := by
  decide +kernel

theorem adult_and_minor (age : Nat) :
    ageDefinition hypothetical Snapshot.adult.reading (some age) (some true) = some (decide (18 ≤ age)) ∧
    ageDefinition hypothetical Snapshot.minor.reading (some age) (some true) = some (decide (age < 18)) :=
  ⟨rfl, rfl⟩

end HKLaw.CompanyName
