import HKLaw.CivilDate

/-!
# Dates attached to provisions, classes and purposes

See docs/APPOINTED-DAYS.md. A date comparison is only one limb. The XML
version, the publication of a notice and the day it appoints play different
roles. All clocks are local civil dates, encoded as YYYYMMDD.
-/
namespace HKLaw.AppointedDays
open HKLaw.Charter (validDate)

inductive Instrument where
  | ordinance | subsidiary
  deriving Repr, DecidableEq, BEq

inductive Annotation where
  | bare | citation | mixed | star | absent | unpaired
  deriving Repr, DecidableEq, BEq

/-- An observation in a chapter heading, unavailable as a statutory rule. -/
structure Header where
  chapter : String
  law : Instrument
  version : Nat
  style : Annotation
  en : Option Nat
  tc : Option Nat
  deriving Repr

def sameDay (en tc : Option Nat) : Option Nat := do
  let d ← en
  if tc == some d && validDate d then some d else none

def Header.date (h : Header) : Option Nat := sameDay h.en h.tc

def Header.valid (h : Header) : Bool :=
  validDate h.version && !h.chapter.isEmpty &&
    match h.style with
    | .absent => h.en.isNone && h.tc.isNone
    | .unpaired => (h.en.isSome != h.tc.isSome) && validDate ((h.en.or h.tc).getD 0)
    | _ => h.date.isSome

inductive Route where
  | specified | deemed | following | gazette | proclamation | publication
  | dependency | expiry18 | earlier | postponable | expiry | saving
  | application | purpose | before | after | through | fromDay
  | extended | portEnd | portMidnight
  deriving Repr, DecidableEq, BEq

inductive Evidence where
  | clause | notice | comparison
  deriving Repr, DecidableEq, BEq

/-- For comparisons, the provision is the address of the marked text, the
limit its marker. A mark does not necessarily denote the chapter itself. -/
structure Scope where
  chapter : String
  version : Nat
  provision : String
  limit : String
  deriving Repr, DecidableEq, BEq

structure Rule where
  issuer : String
  law : Instrument
  version : Nat
  source : Evidence
  location : String
  route : Route
  target : Scope
  en : Option Nat
  tc : Option Nat
  deriving Repr

def Rule.anchor (r : Rule) : Option Nat := sameDay r.en r.tc

def Route.needsDate : Route → Bool
  | .dependency | .gazette | .proclamation | .expiry18 | .publication => true
  | _ => false

def Rule.valid (r : Rule) : Bool :=
  validDate r.version && validDate r.target.version &&
    !r.issuer.isEmpty && !r.location.isEmpty && !r.target.chapter.isEmpty &&
    !r.target.provision.isEmpty && !r.target.limit.isEmpty &&
    (if r.route.needsDate then r.en.isNone && r.tc.isNone else r.anchor.isSome) &&
    (match r.source with
     | .notice => r.law == .subsidiary && (r.route == .purpose || r.route == .application)
     | .comparison =>
        r.issuer == r.target.chapter && r.version == r.target.version &&
        (r.route == .before || r.route == .after || r.route == .through || r.route == .fromDay)
     | .clause => r.issuer == r.target.chapter && r.version == r.target.version &&
        r.route != .purpose && r.route != .application)

/-- Alternative dates need distinct evidence. In particular the day the
notice itself commenced cannot stand in for the day appointed by it. -/
inductive EvidenceDay where
  | missing
  | published (day : Nat)
  | appointed (day : Nat)
  | proclaimed (day : Nat)
  | linkedEvent (day : Nat)
  | eighteenMonthExpiry (day : Nat)
  | unchanged
  | revised (day : Nat)
  | extension (day : Nat)
  | termination (publishedEnd : Nat)
  | renewal (publishedEnd : Nat)
  deriving Repr, DecidableEq

/-- Only the change of day. No calendar arithmetic on encoded date integers. -/
def nextDate (d : Nat) : Option Nat := do
  guard (validDate d)
  let y := d / 10000
  let m := d / 100 % 100
  let n := d % 100
  let t := if n < Timeline.monthDays y m then d + 1
           else if m < 12 then y * 10000 + (m + 1) * 100 + 1
           else (y + 1) * 10000 + 101
  guard (validDate t)
  return t

private def checked (n : Nat) : Option Nat :=
  if validDate n then some n else none

/-- At expiry or savings the anchor is the named midnight date. The *day*
of that midnight remains unresolved at whole-day precision. -/
def Rule.boundary (r : Rule) (other : EvidenceDay := .missing) : Option Nat := do
  guard r.valid
  match r.route, other with
  | .gazette, .appointed d | .proclamation, .proclaimed d | .publication, .published d
  | .dependency, .linkedEvent d | .expiry18, .eighteenMonthExpiry d => checked d
  | .earlier, .unchanged | .postponable, .unchanged
  | .portEnd, .unchanged | .portMidnight, .unchanged => r.anchor
  | .portEnd, .termination d | .portMidnight, .termination d =>
      if d < (← r.anchor) then checked d else none
  | .portEnd, .renewal d | .portMidnight, .renewal d =>
      if (← r.anchor) < d then checked d else none
  | .extended, .extension d =>
      -- Cap. 538 s. 2(3). The checked note identifies both resolutions.
      if r.issuer == "538" && r.location == "s2_2" && d == 19980228 then checked d else none
  | .earlier, .extension d => if (← r.anchor) < d then checked d else none
  | .earlier, .revised d => if d < (← r.anchor) then checked d else none
  | .postponable, .revised d => if (← r.anchor) < d then checked d else none
  | .following, .missing => nextDate (← r.anchor)
  | .specified, .missing | .deemed, .missing | .expiry, .missing | .saving, .missing
  | .purpose, .missing | .application, .missing | .before, .missing | .after, .missing
  | .through, .missing | .fromDay, .missing => r.anchor
  | _, _ => none

/-- Explicit review of this particular historical question. An affirmative
answer is required to **each** gate. These inputs are not inferred from
current XML status or from a date in the release. -/
structure Review where
  versionsApplicable : Option Bool := none
  exactProvisionAndPurpose : Option Bool := none
  authorityAndPublication : Option Bool := none
  conditionsAndExceptions : Option Bool := none
  allOtherChangesChecked : Option Bool := none
  deriving Repr

def Review.ready (x : Review) : Bool :=
  x.versionsApplicable == some true && x.exactProvisionAndPurpose == some true &&
  x.authorityAndPublication == some true && x.conditionsAndExceptions == some true &&
  x.allOtherChangesChecked == some true

/-- Truth of a single temporal predicate. For an unqualified "after the
commencement" the opening instant and a later event that same day need not
coincide. Do not guess from day precision. -/
def test (route : Route) (d on : Nat) : Option Bool :=
  if !(validDate d && validDate on) then none
  else match route with
    | .before => some (decide (d < on))
    | .through => some (decide (d ≤ on))
    | .portEnd => some (decide (on < d))
    | .after | .expiry | .saving | .extended | .portMidnight =>
        if d = on then none else some (decide (on < d))
    | _ => some (decide (on ≤ d))

/-- For 'earlier', true means the cessation threshold has been reached.
For 'saving', it means the post-expiry timing limb has been met, subject
to the narrowly specified relation to pre-expiry events. -/
def Rule.assess (r : Rule) (scope : Scope) (review : Review) (event : Nat)
    (other : EvidenceDay := .missing) : Option Bool :=
  if review.ready && r.target == scope then (r.boundary other).bind (test r.route event)
  else none

/-! ## Cap. 1, sections 2(1), 20 and 28

Separate the publication default from a designated other day. For notified
days, distinguish different provisions from different purposes of the same
provision. A negative response in 'expressSplit' concerns only the language
of these two general sections. It cannot resolve any independent power.
-/
inductive Split where
  | provision | purpose
  deriving Repr, DecidableEq

def expressSplit (law : Instrument) (split : Split) : Bool :=
  match law, split with
  | .subsidiary, .purpose => false
  | _, _ => true

inductive Basis where
  | unresolved
  | publicationDefault
  | other (day : Option Nat)
  deriving Repr

/-- Both ss. 20(2) and 28(3) use the beginning of the selected local day.
'publicationDefault' positively asserts that no other day is provided. -/
def startDay (review : Review) (contrary : Option Bool) (published : Nat)
    (basis : Basis) : Option Nat :=
  if review.ready && contrary == some false && validDate published then
    match basis with
    | .unresolved => none
    | .publicationDefault => some published
    | .other d => d.bind checked
  else none

inductive Change where
  | start | repeal
  deriving Repr, DecidableEq, BEq

structure Notified where
  change : Change
  target : Scope
  day : Nat
  deriving Repr

/-- Require one reviewed notice fixing the date for the requested effect.
An empty or conflicting record cannot silently activate the default. -/
def uniqueDay (notices : List Notified) (effect : Change) (scope : Scope) : Option Nat :=
  match notices.filter (fun n => n.change == effect && n.target == scope) with
  | [n] => checked n.day
  | _ => none

inductive EndEvidence where
  | unresolved
  | noApplicableRepeal
  | repealed (day : Nat)
  deriving Repr

inductive Phase where
  | beforeStart | fromStart | fromRepeal
  deriving Repr, DecidableEq

/-- A date position only. A repeal can preserve earlier effects under s. 23. -/
def phase (start : Option Nat) (ending : EndEvidence) (event : Nat) : Option Phase := do
  let d ← start
  guard (validDate d && validDate event)
  match ending with
  | .unresolved => none
  | .noApplicableRepeal => some (if event < d then .beforeStart else .fromStart)
  | .repealed t =>
    guard (validDate t && decide (d ≤ t))
    return if event < d then .beforeStart else if event < t then .fromStart else .fromRepeal

theorem unreviewed (r : Rule) (q : Scope) (x : Review) (d : Nat) (e : EvidenceDay)
    (h : x.ready = false) : r.assess q x d e = none := by
  simp [Rule.assess, h]

theorem differentScope (r : Rule) (q : Scope) (x : Review) (d : Nat) (e : EvidenceDay)
    (h : (r.target == q) = false) : r.assess q x d e = none := by
  simp [Rule.assess, h]

theorem noFallback (x : Review) (c : Option Bool) (d : Nat) :
    startDay x c d (.other none) = none ∧ startDay x c d .unresolved = none := by
  simp [startDay]

theorem default_iff (x : Review) (d : Nat) :
    startDay x (some false) d .publicationDefault = some d ↔
      x.ready = true ∧ validDate d = true := by
  simp [startDay]

theorem preceding (d on : Nat) (a : validDate d = true) (b : validDate on = true) :
    test .before d on = some true ↔ d < on := by simp [test, a, b]

theorem inclusive (d on : Nat) (a : validDate d = true) (b : validDate on = true) :
    test .fromDay d on = some true ↔ on ≤ d := by simp [test, a, b]

theorem fromRepeal_iff (d t event : Nat) (a : validDate d = true)
    (b : validDate t = true) (c : validDate event = true) (order : d ≤ t) :
    phase (some d) (.repealed t) event = some .fromRepeal ↔ t ≤ event := by
  by_cases first : event < d
  · simp [phase, a, b, c, order, first, guard]
    omega
  · simp [phase, a, b, c, order, first, guard]

theorem controls :
    nextDate 19970630 = some 19970701 ∧ nextDate 20000228 = some 20000229 ∧
    nextDate 19000228 = some 19000301 ∧ nextDate 20261231 = some 20270101 ∧
    nextDate 99991231 = none ∧ nextDate 20260229 = none ∧
    expressSplit .ordinance .purpose = true ∧ expressSplit .subsidiary .purpose = false ∧
    test .after 20261201 20261201 = none ∧ test .through 20261201 20261201 = some true := by
  decide +kernel

end HKLaw.AppointedDays
