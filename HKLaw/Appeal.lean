import HKLaw.Charter
import HKLaw.NormData

/-!
# Cap. 115, Part VIIC. A reference period with an express late-filing route

https://www.elegislation.gov.hk/hk/cap115/s37ZR
https://www.elegislation.gov.hk/hk/cap115/s37ZS
https://www.elegislation.gov.hk/hk/cap115/s37ZT

This is a conditional model of ss. 37ZR–37ZT, with limited references to
ss. 37ZTA, 37ZU, 37ZV and Schedule 1A s. 8. It gives no dates for a real
person and makes no assessment of credibility, legal merits or finality.
-/
namespace HKLaw.Appeal

open HKLaw.Charter (conj disj)
open HKLaw.Norms

theorem source :
    (Snapshot.appealNotice.positions[4]?).map (fun p =>
      (p.chapter, p.path, p.englishEdition, p.englishPosition, p.chinesePosition)) =
      some ("115", "s37ZS_1", 777, 1273, 1278) ∧
    Snapshot.appealNotice.reading.form = some .duty ∧
    Snapshot.appealNotice.reading.days = some 14 :=
  ⟨Snapshot.appealNotice_location, by decide +kernel⟩

/-- The first four are the decisions listed in s. 37ZR. A proposed revocation
    and an actual decision of the Board are deliberately different controls. -/
inductive Decision where
  | noReopening37ZE4 | noReopening37ZG5 | rejection37ZI1b | officerRevocation37ZL1
  | proposedRevocation37ZL2 | boardRevocation37ZM | other
  deriving Repr, DecidableEq

def Decision.listed : Decision → Bool
  | .noReopening37ZE4 | .noReopening37ZG5 | .rejection37ZI1b | .officerRevocation37ZL1 => true
  | _ => false

structure Scope where
  /-- Includes checking ss. 37ZZ, Schedules 4 and 5 and any applicable displacement. -/
  versionAndAuthority : Option Bool := none
  readingConfirmed : Option Bool := none
  decision : Option Decision := none
  byOfficerInRespectOfPerson : Option Bool := none
  aggrieved : Option Bool := none
  wishesToAppeal : Option Bool := none
  /-- Effective withdrawal of a prior appeal against this decision under s. 37ZTA(2). -/
  priorWithdrawal : Option Bool := none
  /-- A contrary intention displacing the general Cap. 1 s. 71 computation. -/
  contraryIntention : Option Bool := none
  deriving Repr, Inhabited

def Scope.standing (s : Scope) : Option Bool :=
  conj (s.decision.map Decision.listed) (conj s.byOfficerInRespectOfPerson s.aggrieved)

/-- Review of the ordinary reference period. The Board's separate late
    decision is downstream, so it cannot be a premise for computing this period. -/
def Scope.review (s : Scope) : Review :=
  ⟨s.versionAndAuthority, s.readingConfirmed, conj s.standing s.wishesToAppeal, s.priorWithdrawal⟩

/-- Offset zero is the act of personal service, leaving or posting the
    decision notice. Kind of working day must be established independently. -/
structure DayEvidence where
  working : Option Bool := none
  calendar : Option Days.Day := none
  deriving Repr, Inhabited

inductive Method where
  | personal
  | left
  | post (contraryEvidence : Option Bool)
  deriving Repr, DecidableEq

structure Service where
  /-- The correct decision notice, recipient, manner and place under s. 37ZV(1). -/
  covered : Option Bool := none
  method : Option Method := none
  deriving Repr, Inhabited

private def workingOffset : Nat → List DayEvidence → Option Nat
  | 0, _ => some 0
  | _ + 1, [] => none
  | n + 1, day :: rest => do
    let work ← day.working
    (workingOffset (if work then n else n+1) rest).map Nat.succ

/-- Section 37ZV(2)–(3). Personal service and leaving have conclusive
    presumptions. Posting requires the absence of evidence to the contrary. -/
def Service.given (s : Service) (days : List DayEvidence) : Option Nat := do
  guard (s.covered == some true)
  match ← s.method with
  | .personal => return 0
  | .left | .post (some false) => workingOffset 2 days
  | .post _ => none

structure Window where
  given : Nat
  ordinaryEnd : Nat
  deriving Repr, DecidableEq

/-- Cap. 1 s. 71(2) does not list this Board as a court office. Calendar
    day one is the day after the decision notice was legally given. -/
def period (scope : Scope) (service : Service) (days : List DayEvidence) : Option Window := do
  let start ← service.given days
  let length ← lastDay scope.review Snapshot.appealNotice.reading
      ⟨some true, scope.contraryIntention, some true, some .ordinary⟩
      ((days.drop start).map DayEvidence.calendar)
  return ⟨start, start + length⟩

/-- A reported receipt of this notice by the Board. The timestamp for the
    filing assessment is independently established, not inferred from posting.
    Offset zero and all other offsets have the same origin as DayEvidence. -/
structure Notice where
  received : Option Bool := none
  filingOffset : Option Nat := none
  specifiedForm : Option Bool := none
  completed : Option Bool := none
  signed : Option Bool := none
  decisionCopy : Option Bool := none
  deriving Repr, Inhabited, DecidableEq

/-- Sections 37ZS(2)(a), (ab) and (3). The (b) copy requirement remains separate. -/
def Notice.formAndSignature (n : Notice) : Option Bool :=
  conj n.specifiedForm (conj n.completed n.signed)

def Notice.noAction (n : Notice) : Option Bool := n.formAndSignature.map (!·)

def Notice.compliant (n : Notice) : Option Bool := conj n.formAndSignature n.decisionCopy

/-- The unresolved same-day and pre-service cases need more than day offsets. -/
def afterPeriod (w : Option Window) (n : Notice) : Option Bool := do
  guard (n.received == some true)
  let span ← w
  let day ← n.filingOffset
  guard (span.given < day)
  return decide (span.ordinaryEnd < day)

/-- A closed assessment of the evidence in writing on all due diligence,
    after excluding the bare fact of non-compliant attempts under s. 37ZT(4).
    Use none where the evidential record is open. -/
inductive Diligence where
  | independentlySufficient | insufficient
  | attemptsOnly (first : Notice) (rest : List Notice)
  deriving Repr, DecidableEq

/-- When the entire record consists of attempts, apply s. 37ZT(4)
    independently to each one. An attempt surviving the exclusion still
    requires review. Its timing and decision-copy field cannot change this test. -/
def Diligence.support : Diligence → Option Bool
  | .independentlySufficient => some true
  | .insufficient => some false
  | .attemptsOnly first rest =>
    if (first :: rest).all (fun n => n.noAction == some true) then some false else none

structure Application where
  includedInNotice : Option Bool := none
  statementOfReasons : Option Bool := none
  allAvailableEvidenceReliedOn : Option Bool := none
  diligence : Option Diligence := none
  /-- Sufficient written evidence satisfying the Board on the causal limb. -/
  failureBecauseBeyondControl : Option Bool := none
  deriving Repr, Inhabited

def Application.bundle (a : Application) : Option Bool :=
  conj a.includedInNotice (conj a.statementOfReasons a.allAvailableEvidenceReliedOn)

/-- Section 37ZT(3) conditions only. Permission remains discretionary. -/
def Application.threshold (a : Application) : Option Bool :=
  conj (a.diligence.bind Diligence.support) a.failureBecauseBeyondControl

inductive DecisionOnTime where
  | allowed | refused
  deriving Repr, DecidableEq

/-- The Board's preliminary decision is a distinct observation. -/
structure ReviewRecord where
  preliminaryWithoutHearing : Option Bool := none
  confinedToStatementAndSupportingEvidence : Option Bool := none
  decision : Option DecisionOnTime := none
  deriving Repr, Inhabited

def ReviewRecord.procedure (r : ReviewRecord) : Option Bool :=
  conj r.preliminaryWithoutHearing r.confinedToStatementAndSupportingEvidence

inductive Route where
  | unresolved
  | noAction
  | missingCopy
  | withinPeriod
  | incompleteApplication
  | lateUnresolved
  | lateAllowed
  | lateRefused
  deriving Repr, DecidableEq, BEq

/-- Reconstruct only supported outcomes. A refusal needs an actual decision.
    A positive reconstruction also needs evidence of the s. 37ZT(1) package
    and the s. 37ZT(3) threshold. A gap does not set aside a real decision. -/
def lateRoute (a : Application) (r : ReviewRecord) : Route :=
  match r.decision with
  | none => if a.bundle == some false then .incompleteApplication else .lateUnresolved
  | some .refused =>
    if r.procedure == some true && a.includedInNotice == some true
    then .lateRefused else .lateUnresolved
  | some .allowed =>
    if r.procedure == some true && a.bundle == some true && a.threshold == some true
    then .lateAllowed else .lateUnresolved

/-- The complete-copy requirement is not given the statutory (3) bar.
    A defective form calls for (4) even when the filing offset is missing. -/
def route (scope : Scope) (n : Notice) (late : Option Bool)
    (a : Application) (r : ReviewRecord) : Route :=
  if !scope.review.cleared || n.received != some true then .unresolved else
  match n.formAndSignature, n.decisionCopy with
  | some false, _ => .noAction
  | some true, some false => .missingCopy
  | some true, some true =>
    match late with
    | some false =>
      -- A late-filing decision about the same notice conflicts with this
      -- chronology. Preserve the calculation but withhold the route.
      if r.decision.isSome then .unresolved else .withinPeriod
    | some true => lateRoute a r
    | none => .unresolved
  | _, _ => .unresolved

inductive WrittenNotice where
  | specifyDefectAndNoFurtherAction
  | informOfAllowance
  | refuseAsOutOfTimeWithReasons
  deriving Repr, DecidableEq

/-- Indicated written communication on the supported branch, ss. 37ZS(4),
    37ZT(5) and (6). No prediction about whether a notice was actually sent. -/
def Route.written : Route → Option WrittenNotice
  | .noAction => some .specifyDefectAndNoFurtherAction
  | .lateAllowed => some .informOfAllowance
  | .lateRefused => some .refuseAsOutOfTimeWithReasons
  | _ => none

inductive DirectorCopy where
  | promptlyAfterReceipt | promptlyAfterAllowance | noDutyOnRefusal
  deriving Repr, DecidableEq

/-- Schedule 1A s. 8. Promptly means as soon as practicable. -/
def Route.forDirector : Route → Option DirectorCopy
  | .withinPeriod => some .promptlyAfterReceipt
  | .lateAllowed => some .promptlyAfterAllowance
  | .lateRefused => some .noDutyOnRefusal
  | _ => none

structure Assessment where
  window : Option Window
  afterOrdinaryPeriod : Option Bool
  route : Route
  deriving Repr, DecidableEq

def assess (scope : Scope) (service : Service) (days : List DayEvidence) (n : Notice)
    (a : Application := {}) (r : ReviewRecord := {}) : Assessment :=
  let w := period scope service days
  let late := afterPeriod w n
  ⟨w, late, route scope n late a r⟩

theorem clockDisplaced (s : Scope) (service : Service) (days : List DayEvidence)
    (h : s.contraryIntention = some true) : period s service days = none := by
  have displaced (ds : List (Option Days.Day)) :
      lastDay s.review Snapshot.appealNotice.reading
        ⟨some true, s.contraryIntention, some true, some .ordinary⟩ ds = none :=
    no_date_if_displaced _ _ _ h ds
  simp [period, displaced]

theorem copySeparate (n : Notice) (copy : Option Bool) :
    ({ n with decisionCopy := copy }).noAction = n.noAction := rfl

theorem receiptBar (s : Scope) (n : Notice) (late : Option Bool)
    (a : Application) (r : ReviewRecord)
    (hs : s.review.cleared = true) (hn : n.received = some true)
    (h : n.formAndSignature = some false) : route s n late a r = .noAction := by
  simp [route, hs, hn, h]

theorem allowanceIff (a : Application) (r : ReviewRecord) :
    lateRoute a r = .lateAllowed ↔
    r.decision = some .allowed ∧ r.procedure = some true ∧ a.bundle = some true ∧
      a.threshold = some true := by
  rcases h : r.decision with _ | (_ | _) <;> simp [lateRoute, h, and_assoc] <;> split <;> simp

theorem excludedAttempts (a : Application) (r : ReviewRecord) (first : Notice) (rest : List Notice)
    (h : a.diligence = some (.attemptsOnly first rest))
    (badAttempts : ∀ n ∈ first :: rest, n.noAction = some true) : lateRoute a r ≠ .lateAllowed := by
  intro yes
  have threshold := (allowanceIff a r).mp yes
  have unsupported : Diligence.support (.attemptsOnly first rest) = some false := by
    have : (first :: rest).all (fun n => n.noAction == some true) = true := by
      apply List.all_eq_true.mpr
      exact fun n hn => by simp [badAttempts n hn]
    simp only [Diligence.support, this, ite_true]
  have bad : a.threshold = some false := by
    simp only [Application.threshold, h, Option.bind_some, unsupported]
    rfl
  simp [bad] at threshold

/-- No positive exception can be reconstructed from evidence alone. -/
theorem needsDecision (scope : Scope) (n : Notice) (late : Option Bool)
    (a : Application) (r : ReviewRecord)
    (h : route scope n late a r = .lateAllowed) :
    late = some true ∧ r.decision = some .allowed ∧ a.threshold = some true := by
  unfold route at h
  split at h
  · contradiction
  · split at h <;> try contradiction
    split at h <;> try contradiction
    · split at h <;> contradiction
    · have e := (allowanceIff a r).mp h
      exact ⟨rfl, e.1, e.2.2.2⟩

-- All following records are synthetic, including the calendars.
namespace Examples

def covered : Scope :=
  ⟨some true, some true, some .rejection37ZI1b, some true, some true, some true,
    some false, some false⟩

def direct : Service := ⟨some true, some .personal⟩

def day (d : Days.Day := {}) : DayEvidence := { calendar := some d }

def plain : List DayEvidence := List.replicate 14 (day {})

def filed (offset : Nat) : Notice :=
  ⟨some true, some offset, some true, some true, some true, some true⟩

def application : Application :=
  ⟨some true, some true, some true, some .independentlySufficient, some true⟩

def allowance : ReviewRecord := ⟨some true, some true, some .allowed⟩
def refusal : ReviewRecord := ⟨some true, some true, some .refused⟩

theorem listedDecisions :
    [Decision.noReopening37ZE4, .noReopening37ZG5, .rejection37ZI1b, .officerRevocation37ZL1,
      .proposedRevocation37ZL2, .boardRevocation37ZM, .other].map Decision.listed =
      [true, true, true, true, false, false, false] ∧
    period { covered with aggrieved := none } direct plain = none ∧
    period { covered with priorWithdrawal := some true } direct plain = none ∧
    period { covered with versionAndAuthority := some false } direct plain = none ∧
    period { covered with decision := some .proposedRevocation37ZL2 } direct plain = none := by
  decide +kernel

/-- A non-working day followed by two working days. The next fourteen
    ordinary days begin only after the deemed day of giving. -/
def serviceDays : List DayEvidence :=
  [{ working := some false }, { working := some true }, { working := some true }] ++ plain

theorem separateClocks :
    period covered direct plain = some ⟨0, 14⟩ ∧
    period covered ⟨some true, some .left⟩ serviceDays = some ⟨3, 17⟩ ∧
    period covered ⟨some true, some (.post (some false))⟩ serviceDays = some ⟨3, 17⟩ ∧
    period covered ⟨some true, some (.post (some true))⟩ serviceDays = none ∧
    period covered ⟨some true, some (.post none)⟩ serviceDays = none ∧
    period covered ⟨some true, some .left⟩ plain = none ∧
    period covered ⟨none, some .personal⟩ plain = none := by decide +kernel

/-- Day 1 is a holiday, day 14 a warning day, day 15 a holiday and day 16
    clear. The holiday inside the original fourteen still consumes time. -/
def shifted : List DayEvidence :=
  [day { holiday := true }] ++ List.replicate 12 (day {}) ++
    [day { blackRain := true }, day { holiday := true }, day {}]

theorem calendarLimits :
    period covered direct shifted = some ⟨0, 16⟩ ∧
    (assess covered direct shifted (filed 15)).route = .withinPeriod ∧
    (assess covered direct shifted (filed 17)).route = .lateUnresolved ∧
    period covered direct (List.replicate 13 (day {}) ++ [day { saturday := true }]) =
      some ⟨0, 14⟩ ∧
    period covered direct ({} :: plain) = none ∧
    period { covered with contraryIntention := none } direct plain = none ∧
    (assess covered direct plain (filed 0)).route = .unresolved ∧
    (assess covered direct plain {}).route = .unresolved := by decide +kernel

theorem fourteenthAndLater :
    (assess covered direct plain (filed 14)).route = .withinPeriod ∧
    (assess covered direct plain (filed 14) application refusal).route = .unresolved ∧
    (assess covered direct plain (filed 15) application).route = .lateUnresolved ∧
    (assess covered direct plain (filed 15) application allowance).route = .lateAllowed ∧
    (assess covered direct plain (filed 15) application refusal).route = .lateRefused ∧
    (assess covered direct plain (filed 15) { application with statementOfReasons := some false }).route
      = .incompleteApplication ∧
    (assess covered direct plain (filed 15) { application with allAvailableEvidenceReliedOn := none }
      allowance).route = .lateUnresolved ∧
    (assess covered direct plain (filed 15) application
      { allowance with preliminaryWithoutHearing := some false }).route = .lateUnresolved ∧
    (assess covered direct plain (filed 15) application
      { allowance with confinedToStatementAndSupportingEvidence := none }).route = .lateUnresolved := by
  decide +kernel

def unsigned (d : Nat) := { filed d with signed := some false }
def noCopy := { filed 15 with decisionCopy := some false }

theorem differentDefects :
    (assess covered direct [] (unsigned 4)).route.written = some .specifyDefectAndNoFurtherAction ∧
    (assess covered direct plain noCopy).route = .missingCopy ∧
    noCopy.noAction = some false ∧ noCopy.compliant = some false ∧
    (Diligence.attemptsOnly (unsigned 4) [unsigned 18]).support = some false ∧
    (Diligence.attemptsOnly (unsigned 4) [noCopy]).support = none ∧
    (assess covered direct plain (filed 19)
      { application with diligence := some (.attemptsOnly (unsigned 4) [unsigned 18]) }
      allowance).route = .lateUnresolved ∧
    (assess covered direct plain (filed 19)
      { application with failureBecauseBeyondControl := some false }
      allowance).route = .lateUnresolved := by decide +kernel

theorem afterDecision :
    Route.withinPeriod.forDirector = some .promptlyAfterReceipt ∧
    Route.lateUnresolved.forDirector = none ∧
    Route.lateAllowed.written = some .informOfAllowance ∧
    Route.lateAllowed.forDirector = some .promptlyAfterAllowance ∧
    Route.lateRefused.written = some .refuseAsOutOfTimeWithReasons ∧
    Route.lateRefused.forDirector = some .noDutyOnRefusal := by decide +kernel

end Examples
end HKLaw.Appeal
