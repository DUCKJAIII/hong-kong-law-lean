import Std

/-!
# Company records, Hong Kong Cap. 622

See docs/RECORDS.md for sources, commencement, and assumptions. These checks
separate personal delivery, corporate retention, location, notice, and access.
The two citations in s.619(6), specified record (b), are tested separately.
-/

namespace HKLaw.Records

inductive Actor where
  | director
  | member
  deriving Repr, DecidableEq

/-- Sections 483(1) and 617(1)–(2). The relevant meeting is a board meeting
for a director and a general meeting for a member. -/
structure Decision where
  actor : Actor
  privateCompany : Bool
  sole : Bool
  mayDecideAtMeeting : Bool
  sameEffect : Bool
  byWrittenResolution : Bool
  deriving Repr, DecidableEq

def mustProvide (d : Decision) : Bool :=
  (d.actor == .member || d.privateCompany) && d.sole && d.mayDecideAtMeeting &&
    d.sameEffect && !d.byWrittenResolution

theorem written_exception (d : Decision) :
    mustProvide { d with byWrittenResolution := true } = false := by
  simp [mustProvide]

theorem member_route (d : Decision) :
    mustProvide { d with actor := .member } =
      (d.sole && d.mayDecideAtMeeting && d.sameEffect && !d.byWrittenResolution) := by
  simp [mustProvide]

/-- Calendar entries are consecutive days starting one day after the triggering
event. The two holiday predicates are externally supplied under their own laws. -/
structure Day where
  publicHoliday : Bool := false
  generalHoliday : Bool := false
  gale : Bool := false
  blackRain : Bool := false
  deriving Repr, DecidableEq

def Day.openForLastDay (d : Day) : Bool := !(d.publicHoliday || d.gale || d.blackRain)
def Day.business (d : Day) : Bool := !(d.generalHoliday || d.gale || d.blackRain)

/-- Offset of the nth qualifying day. None means insufficient calendar data. -/
def nthDay (eligible : Day → Bool) : Nat → List Day → Option Nat
  | 0, _ => some 0
  | _ + 1, [] => none
  | n + 1, d :: ds =>
    (nthDay eligible (if eligible d then n else n + 1) ds).map Nat.succ

theorem nth_not_early (eligible : Day → Bool) (days : List Day) (n t : Nat)
    (h : nthDay eligible n days = some t) : n ≤ t := by
  induction days generalizing n t with
  | nil =>
    cases n with
    | zero => omega
    | succ k => simp [nthDay] at h
  | cons d ds ih =>
    cases n with
    | zero => omega
    | succ k =>
      simp only [nthDay, Option.map_eq_some_iff] at h
      obtain ⟨j, hj, rfl⟩ := h
      have bound := ih _ _ hj
      split at bound <;> omega

inductive Period where
  | singleDecision
  | locationNotice
  deriving Repr, DecidableEq

/-- Cap. 1 s.71(1)(a), (b) for ordinary 7-day and 15-day events.
Skip only the last day and following days if excluded. -/
def deadline (period : Period) (days : List Day) : Option Nat :=
  let before := match period with | .singleDecision => 6 | .locationNotice => 14
  (nthDay Day.openForLastDay 1 (days.drop before)).map (before + ·)

inductive Delivery where
  | noDutyHere
  | calendarIncomplete
  | byDay (offset : Nat)
  deriving Repr, DecidableEq

def provision (d : Decision) (days : List Day) : Delivery :=
  if mustProvide d then
    match deadline .singleDecision days with
    | some n => .byDay n
    | none => .calendarIncomplete
  else .noDutyHere

/-- A kind describes a qualifying record. Sole decisions require a record
provided in accordance with s.483(1), s.617(2), or the predecessor s.116BC(1)
as applicable. The fact of provision is separate from the duty to provide. -/
inductive Kind where
  | boardMinutes
  | directorsResolution
  | directorDecision
  | membersResolution
  | generalMinutes
  | memberDecision
  deriving Repr, DecidableEq

def Kind.under618 : Kind → Bool
  | .membersResolution | .generalMinutes | .memberDecision => true
  | _ => false

/-- Actual civil dates, encoded YYYYMMDD for comparisons only. For a resolution
use its passage date, for minutes the meeting date and for a decision its date. -/
structure Record where
  kind : Kind
  event : Nat
  created : Nat
  deriving Repr, DecidableEq

inductive Retention where
  | checkTransition
  | excludedBy481_4
  | yearsFrom (years event : Nat)
  deriving Repr, DecidableEq

/-- Sections 481(1), (2), (4), 483(3), 618(1)–(2). The ten years are a minimum. -/
def retention (r : Record) : Retention :=
  if r.kind = .directorsResolution ∧ r.event < 20190201 then .excludedBy481_4
  else if r.event < 20140303 then .checkTransition
  else .yearsFrom 10 r.event

/-- The two qualification judgements for s.619(6)(b) are external inputs.
None means that the corresponding test has not been established. -/
structure CitationFacts where
  per481 : Option Bool := none
  per483 : Option Bool := none
  deriving Repr, DecidableEq

def reconcile (f : CitationFacts) : Option Bool :=
  if f.per481 = f.per483 then f.per481 else none

/-- Applicability of s.619 to this record. A single applicable category is
assumed. If another category independently applies, test that route as well. -/
def specified (r : Record) (f : CitationFacts) : Option Bool :=
  if r.kind.under618 then some true
  else if r.event < 20190201 then some false
  else if r.kind = .directorsResolution then reconcile f
  else some true

theorem unresolved_citation (r : Record) (f : CitationFacts)
    (category : r.kind = .directorsResolution) (commenced : 20190201 ≤ r.event)
    (different : f.per481 ≠ f.per483) :
    specified r f = none ∧ retention r = .yearsFrom 10 r.event := by
  have modern : ¬ r.event < 20140303 := by omega
  simp [specified, retention, category, Kind.under618, Nat.not_lt.mpr commenced,
        modern, reconcile, different]

inductive Place where
  | registeredOffice
  | otherHongKong
  | outsideHongKong
  deriving Repr, DecidableEq

inductive Move where
  | unchanged
  | officeAddressOnly
  | otherChange
  deriving Repr, DecidableEq

structure Storage where
  place : Place
  alwaysAtOffice : Bool
  under119AImmediatelyBefore : Bool := false
  continuedFor618AtSamePlace : Bool := false
  move : Move := .unchanged
  deriving Repr, DecidableEq

/-- Section 619(4) applies to the first-place notice in subsection (2). -/
def firstException (r : Record) (s : Storage) : Bool :=
  if 20140303 ≤ r.created then s.alwaysAtOffice && s.place == .registeredOffice
  else r.kind.under618 && s.under119AImmediatelyBefore && s.continuedFor618AtSamePlace

inductive Location where
  | checkReading
  | outside619
  | assessed (placeAllowed firstNotice changeNotice : Bool)
  deriving Repr, DecidableEq

/-- Section 619(1)–(4) and Cap. 622I s.3. The two notices have different
triggers. These tests do not count how many forms must be filed. -/
def location (r : Record) (f : CitationFacts) (s : Storage) : Location :=
  match specified r f with
  | none => .checkReading
  | some false => .outside619
  | some true =>
    .assessed (s.place != .outsideHongKong) (!firstException r s) (s.move == .otherChange)

theorem member_location (r : Record) (f : CitationFacts) (s : Storage)
    (h : r.kind.under618 = true) :
    location r f s =
      .assessed (s.place != .outsideHongKong) (!firstException r s) (s.move == .otherChange) := by
  simp [location, specified, h]

/-- Section 620(1), Cap. 622I ss.4–5. An oral or written request to the
company identifies the record type and either the date made or period covered. -/
structure Inspection where
  member : Bool
  requestedOrallyOrInWriting : Bool
  identifiedType : Bool
  identifiedDate : Bool
  identifiedPeriod : Bool
  deriving Repr, DecidableEq

def freeInspection (kind : Kind) (q : Inspection) : Bool :=
  kind.under618 && q.member && q.requestedOrallyOrInWriting && q.identifiedType &&
    (q.identifiedDate || q.identifiedPeriod)

/-- Cap. 622I s.7(1). Test only a restriction on business-hours access.
Reasonableness is assessed separately. -/
def permittedRestriction (byResolution reasonable : Bool) (minutesPerDay : Nat) : Bool :=
  byResolution && reasonable && decide (120 ≤ minutesPerDay)

/-- Cap. 622I s.12(2). Count a requested part of a page as a page.
Delivery is the assessed reasonable cost. All monetary amounts are HK cents. -/
def prescribedFee (pages delivery : Nat) : Nat := 500 * pages + delivery

/-- Cap. 622 s.657(5)(b) permits a lesser charge or waiver. -/
def withinFee (pages delivery charge : Nat) : Bool :=
  decide (charge ≤ prescribedFee pages delivery)

theorem one_more_page (pages delivery : Nat) :
    prescribedFee (pages + 1) delivery = prescribedFee pages delivery + 500 := by
  simp [prescribedFee, Nat.mul_add]
  omega

/-- Cap. 622I s.11. A paid request under s.620(2) for a non-register record.
Days are ordinal numbers. The calendar starts the day after the later receipt.
Fee waivers and discounts are separate from this full-payment timing route. -/
structure CopyRequest where
  member : Bool
  requestReceived : Nat
  fullPaymentReceived : Nat
  deriving Repr, DecidableEq

inductive CopyPlan where
  | noRightHere
  | calendarIncomplete
  | due (day : Nat)
  deriving Repr, DecidableEq

def copyPlan (kind : Kind) (q : CopyRequest) (days : List Day) : CopyPlan :=
  if kind.under618 && q.member then
    match nthDay Day.business 10 days with
    | none => .calendarIncomplete
    | some n => .due (max q.requestReceived q.fullPaymentReceived + n)
  else .noRightHere

/-- Cap. 622I s.11(2)–(3) tests a requested format only.
The electronic exception does not decide the underlying copy entitlement. -/
inductive Format where
  | paper
  | electronic
  deriving Repr, DecidableEq

def requiredFormat (request : Format) (paperOnly : Bool) : Option Format :=
  if request = .electronic ∧ paperOnly then none else some request

/-- Sections 482, 483(2), 621. A signature here means that the document
purports to bear it. This models only the initial statutory evidence route.
It leaves rebuttal, appointments and unrelated evidential rules open. -/
inductive Signature where
  | meetingChair
  | nextMeetingChair
  | director
  | secretary
  | otherOrNone
  deriving Repr, DecidableEq

inductive Evidence where
  | minutes
  | resolution
  | sufficientForDecision
  | checkFurther
  deriving Repr, DecidableEq

def initialEvidence (k : Kind) (complies : Bool) (signature : Signature) : Evidence :=
  if !complies then .checkFurther
  else match k, signature with
    | .boardMinutes, .meetingChair | .boardMinutes, .nextMeetingChair
    | .generalMinutes, .meetingChair | .generalMinutes, .nextMeetingChair => .minutes
    | .membersResolution, .director | .membersResolution, .secretary => .resolution
    | .directorDecision, _ | .memberDecision, _ => .sufficientForDecision
    | _, _ => .checkFurther

private def ordinary : Day := {}
private def storm : Day := { blackRain := true }
private def holiday : Day := { publicHoliday := true, generalHoliday := true }

theorem decision_examples :
    let d : Decision := ⟨.director, true, true, true, true, false⟩
    let cal := holiday :: List.replicate 5 ordinary ++ [storm, holiday, ordinary]
    provision d cal = .byDay 9 ∧
    provision { d with privateCompany := false } cal = .noDutyHere ∧
    provision { d with actor := .member, privateCompany := false } cal = .byDay 9 ∧
    provision d (List.replicate 6 ordinary) = .calendarIncomplete ∧
    deadline .locationNotice (List.replicate 15 ordinary) = some 15 := by decide

theorem commencement_examples :
    let old : Record := ⟨.directorsResolution, 20190131, 20190201⟩
    let fresh := { old with event := 20190201 }
    let office : Storage := { place := .registeredOffice, alwaysAtOffice := true }
    let conflict : CitationFacts := ⟨some true, some false⟩
    retention old = .excludedBy481_4 ∧ location old conflict office = .outside619 ∧
    retention fresh = .yearsFrom 10 20190201 ∧ location fresh conflict office = .checkReading ∧
    location { fresh with kind := .boardMinutes } conflict office = .assessed true false false ∧
    location { fresh with kind := .directorDecision } conflict office = .assessed true false false := by
  decide

theorem location_examples :
    let r : Record := ⟨.generalMinutes, 20140302, 20140302⟩
    let s : Storage := ⟨.otherHongKong, false, true, true, .unchanged⟩
    location r {} s = .assessed true false false ∧
    location r {} { s with under119AImmediatelyBefore := false } = .assessed true true false ∧
    location { r with event := 20140303, created := 20140303 } {} s = .assessed true true false ∧
    location ⟨.generalMinutes, 20260501, 20260501⟩ {}
      ⟨.outsideHongKong, false, false, false, .otherChange⟩ = .assessed false true true ∧
    location ⟨.generalMinutes, 20260501, 20260501⟩ {}
      ⟨.registeredOffice, true, false, false, .officeAddressOnly⟩ = .assessed true false false := by
  decide

theorem member_access_examples :
    let q : Inspection := ⟨true, true, true, false, true⟩
    let order : CopyRequest := ⟨true, 100, 102⟩
    let days := [holiday, storm] ++ List.replicate 10 ordinary
    freeInspection .generalMinutes q = true ∧ freeInspection .boardMinutes q = false ∧
    permittedRestriction true true 119 = false ∧ permittedRestriction true true 120 = true ∧
    prescribedFee 3 200 = 1700 ∧ withinFee 3 200 0 = true ∧ withinFee 3 200 1701 = false ∧
    copyPlan .generalMinutes order days = .due 114 ∧
    copyPlan .membersResolution { order with requestReceived := 102, fullPaymentReceived := 100 }
      days = .due 114 ∧
    copyPlan .memberDecision order (days.take 11) = .calendarIncomplete ∧
    copyPlan .directorDecision order days = .noRightHere ∧
    requiredFormat .electronic true = none ∧ requiredFormat .paper true = some .paper := by
  decide

/-- A post-commencement, sole-member decision, recorded and supplied in
accordance with s.617(2). Its location is away from the registered office.
The two calendars begin after different events. -/
theorem member_record_lifecycle :
    let d : Decision := ⟨.member, false, true, true, true, false⟩
    let record : Record := ⟨.memberDecision, 20260501, 20260504⟩
    let storage : Storage := { place := .otherHongKong, alwaysAtOffice := false }
    let inspection : Inspection := ⟨true, true, true, true, false⟩
    provision d (List.replicate 7 ordinary) = .byDay 7 ∧
    retention record = .yearsFrom 10 20260501 ∧
    location record {} storage = .assessed true true false ∧
    deadline .locationNotice (List.replicate 14 ordinary ++ [storm, ordinary]) = some 16 ∧
    freeInspection record.kind inspection = true ∧
    initialEvidence record.kind true .otherOrNone = .sufficientForDecision := by decide

theorem signature_examples :
    initialEvidence .boardMinutes true .nextMeetingChair = .minutes ∧
    initialEvidence .generalMinutes true .meetingChair = .minutes ∧
    initialEvidence .generalMinutes true .secretary = .checkFurther ∧
    initialEvidence .membersResolution true .secretary = .resolution ∧
    initialEvidence .membersResolution false .director = .checkFurther ∧
    initialEvidence .directorsResolution true .director = .checkFurther := by decide

end HKLaw.Records
