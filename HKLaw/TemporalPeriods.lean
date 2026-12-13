import HKLaw.AppointedDays
import HKLaw.Days

/-!
# Calendar periods and expressly defined working days

Use only with a reviewed construction and actual event. YYYYMMDD is a
representation of a local date, never an elapsed number of days. See
docs/TEMPORAL-PERIODS.md for source controls and incomplete coverage.
-/

namespace HKLaw.TemporalPeriods
open HKLaw.Charter (validDate)
open HKLaw.AppointedDays (nextDate)
open HKLaw.Days (Day Venue)

/-- Shift the month once. Iterating a clamped one-month step could drift
from the original day number after a short intervening month. -/
private def targetMonth (anchor months : Nat) : Nat × Nat :=
  let i := (anchor / 100 % 100 - 1) + months
  (anchor / 10000 + i / 12, i % 12 + 1)

private def pack (year month day : Nat) : Option Nat :=
  let d := year * 10000 + month * 100 + day
  if validDate d then some d else none

/-- Last date of a positive period of calendar months after the event
under the corresponding-date construction. A missing day number is
unresolved unless month-end fallback is expressly confirmed.
No s. 71 extension, expiry instant or other qualification is inferred. -/
def calendarEnd (anchor months : Nat) (ifMissing : Option Bool := none) : Option Nat :=
  if !validDate anchor || months == 0 then none else
  let (y, m) := targetMonth anchor months
  let ending := Timeline.monthDays y m
  let day := anchor % 100
  if day ≤ ending then pack y m day
  else if ifMissing == some true then pack y m ending else none

/-- Special *one-month* computation under Cap. 57 s. 6(4). Its inclusive
start can be a notice day or the day employment begins. This operation
does not decide which notice obligation or probation rule applies. -/
def employmentMonth (anchor : Nat) : Option Nat := do
  guard (validDate anchor)
  let firstYear := anchor / 10000
  let firstMonth := anchor / 100 % 100
  let day := anchor % 100
  let (y, m) := targetMonth anchor 1
  let last := Timeline.monthDays y m
  let currentLast := Timeline.monthDays firstYear firstMonth
  if day = 1 then pack firstYear firstMonth currentLast
  else if day = currentLast ∨ last < day then pack y m last
  else pack y m (day - 1)

/-- Advance one checked civil day at a time. -/
def afterDays (anchor : Nat) : Nat → Option Nat
  | 0 => if validDate anchor then some anchor else none
  | n + 1 => (afterDays anchor n).bind nextDate

inductive Unit where
  | day | week | month | business | working | workDay | officeDay
  deriving Repr, DecidableEq, BEq

inductive Wording where
  | within | byDay | atExpiry | beforeExpiry | posted
  deriving Repr, DecidableEq, BEq

inductive Origin where
  | after | fromDay | inclusive
  deriving Repr, DecidableEq, BEq

structure Period where
  n : Nat
  unit : Unit
  wording : Wording
  origin : Origin
  deriving Repr, DecidableEq, BEq

inductive Route where
  | after | startReview | ordinal | review
  deriving Repr, DecidableEq, BEq

/-- Only the upper date is common to a "by" and "within" comparison.
A business day can also be printed as 工作日. The definition still needs
separate review even when these lexical classes line up. -/
def classify (en tc : Period) : Route :=
  if en.wording == .posted || tc.wording == .posted then
    if en.wording == tc.wording && en.unit == .day && tc.unit == .day &&
        en.origin == .after && tc.origin == .inclusive && tc.n == en.n + 1 then .ordinal
    else .review
  else
    let compatible :=
      en.unit == tc.unit || (en.unit == .working && tc.unit == .workDay) ||
      (en.unit == .business && (tc.unit == .workDay || tc.unit == .officeDay))
    let relation := en.wording == tc.wording || (en.wording == .byDay && tc.wording == .within)
    if !compatible || en.n != tc.n || !relation then .review
    else if en.origin == .after && tc.origin == .after then .after else .startReview

inductive Profile where
  | ordinary | unresolved | weather | saturday | weatherSaturday
  deriving Repr, DecidableEq, BEq

/-- Gate the reviewed dictionary by both unit and statutory reach. -/
def dictionary (chapter part : String) (u : Unit) : Profile × String :=
  match u with
  | .business =>
    match chapter with
    | "571" => (.weatherSaturday, "sch1_P1_s1")
    | "615" => (.weather, "sch1_P2_s1")
    | _ => (.unresolved, "-")
  | .working =>
    match chapter with
    | "132CL" | "511C" | "511D" => (.weather, "s2")
    | "295G" => (.saturday, "s2_1")
    | "548D" => (.weather, "s2_1")
    | "621" => (.weatherSaturday, "s2_1")
    | "652" =>
      match part with
      | "P3" => (.weatherSaturday, "s22_1")
      | "P4" => (.weather, "s58")
      | _ => (.unresolved, "-")
    | _ => (.unresolved, "-")
  | _ => (.ordinary, "-")

structure Row where
  chapter : String
  version : Nat
  part : String
  printed : String
  temporalId : String
  block : String
  en : Period
  tc : Period
  profile : Profile
  definition : String
  route : Route
  deriving Repr

def Row.valid (r : Row) : Bool :=
  validDate r.version && !r.chapter.isEmpty && !r.printed.isEmpty && !r.temporalId.isEmpty &&
  (r.block == "content" || r.block == "leadIn" || r.block == "continued") &&
  decide (0 < r.en.n ∧ r.en.n < 1000 ∧ 0 < r.tc.n ∧ r.tc.n < 1000) &&
  r.route == classify r.en r.tc &&
  (r.profile, r.definition) == dictionary r.chapter r.part r.en.unit

/-- Which days qualify under the *reviewed express definition alone*?
Weather means both statutory warnings. Other exclusions and the
interaction with general rules must have been resolved separately. -/
def qualifies (profile : Profile) (d : Day) : Option Bool :=
  match profile with
  | .weather => some (!(d.holiday || d.gale || d.blackRain))
  | .saturday => some (!(d.holiday || d.saturday))
  | .weatherSaturday => some (!(d.holiday || d.saturday || d.gale || d.blackRain))
  | _ => none

/-- A dated observation. Missing facts are unknown. A supplied empty Day
is an affirmative statement that every flag (including Saturday) is false. -/
structure Observation where
  date : Nat
  facts : Option Day := none
  deriving Repr

/-- Gregorian weekday congruence with Sunday numbered zero. The caller
still supplies an authoritative Hong Kong holiday and warning calendar. -/
private def isSaturday (d : Nat) : Bool :=
  let m := d / 100 % 100
  let y := d / 10000 - (if m < 3 then 1 else 0)
  let adjustment := [0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4][m - 1]?.getD 0
  (y + y / 4 - y / 100 + y / 400 + adjustment + d % 100) % 7 == 6

/-- Stop on the first gap, duplicate, invalid day, unknown flag set or
inconsistent Saturday. Later evidence cannot be silently shifted back. -/
def consecutive (first : Nat) : List Observation → List Day
  | [] => []
  | x :: xs =>
    match x.facts with
    | none => []
    | some facts =>
      if validDate first && first == x.date && facts.saturday == isSaturday first then
        facts :: consecutive ((nextDate first).getD 0) xs
      else []

/-- Count only qualifying days throughout an explicitly defined period. -/
def workingOffset (profile : Profile) : Nat → List Day → Option Nat
  | _, [] | 0, _ => none
  | n + 1, d :: ds =>
    match qualifies profile d with
    | none => none
    | some false => (workingOffset profile (n + 1) ds).map Nat.succ
    | some true => if n = 0 then some 1 else (workingOffset profile n ds).map Nat.succ

structure Review where
  chapter : String
  version : Nat
  provision : String
  applicableAndCommenced : Option Bool := none
  eventAndConditions : Option Bool := none
  exceptionsAndExtensions : Option Bool := none
  noDisplacingRule : Option Bool := none
  eventDayExcluded : Option Bool := none
  actOrProceeding : Option Bool := none
  venue : Option Venue := none
  weekMeansSevenDays : Option Bool := none
  correspondingDate : Option Bool := none
  monthEndIfMissing : Option Bool := none
  localDefinitionControls : Option Bool := none
  postalCalendarOffset : Option Bool := none
  deriving Repr

def Review.confirmed (x : Review) (r : Row) : Bool :=
  x.chapter == r.chapter && x.version == r.version && x.provision == r.printed &&
  x.applicableAndCommenced == some true && x.eventAndConditions == some true &&
  x.exceptionsAndExtensions == some true && x.noDisplacingRule == some true &&
  x.eventDayExcluded == some true

/-- For ordinary long periods only the proposed last day and any following
excluded days are required. For short periods count from the day after
the event using Cap. 1 s. 71, in the venue selected for this case. -/
def roll (v : Venue) (proposed : Nat) (observations : List Observation) : Option Nat := do
  let offset ← Days.specifiedDay v (consecutive proposed observations)
  afterDays proposed offset

def dayLimit (v : Venue) (anchor count : Nat) (obs : List Observation) : Option Nat := do
  guard (count != 0)
  if count ≤ Days.shortLimit v then
    let offset ← Days.deadline v count (consecutive (← nextDate anchor) obs)
    afterDays anchor offset
  else roll v (← afterDays anchor count) obs

/-- A guard against treating an expiry as an ordinary act deadline. -/
def Row.actLimit (r : Row) (x : Review) (anchor : Nat) (obs : List Observation) : Option Nat := do
  guard (r.valid && x.confirmed r && decide (r.route ≠ .review) && x.actOrProceeding == some true &&
         (r.en.wording == .within || r.en.wording == .byDay) && validDate anchor)
  let v ← x.venue
  match r.en.unit with
  | .day => dayLimit v anchor r.en.n obs
  | .week =>
    guard (x.weekMeansSevenDays == some true)
    dayLimit v anchor (7 * r.en.n) obs
  | .month =>
    guard (x.correspondingDate == some true)
    roll v (← calendarEnd anchor r.en.n x.monthEndIfMissing) obs
  | .working | .business =>
    guard (x.localDefinitionControls == some true && v == .ordinary)
    let offset ← workingOffset r.profile r.en.n (consecutive (← nextDate anchor) obs)
    afterDays anchor offset
  | _ => none

/-- Return only the last calendar date of the period under a verified
ordinary s. 71(1)(b) reading. The before/at distinction is retained on the
row. Expiry itself and any consequence at that instant require more facts. -/
def Row.expiryDate (r : Row) (x : Review) (anchor : Nat) (obs : List Observation) : Option Nat := do
  guard (r.valid && x.confirmed r && decide (r.route ≠ .review) && x.venue == some .ordinary &&
         (r.en.wording == .atExpiry || r.en.wording == .beforeExpiry) && validDate anchor)
  let endDay ← match r.en.unit with
    | .month => do
      guard (x.correspondingDate == some true)
      calendarEnd anchor r.en.n x.monthEndIfMissing
    | .week => do
      guard (x.weekMeansSevenDays == some true)
      afterDays anchor (7 * r.en.n)
    | .day => do
      -- A short period for an act would require counting intervening
      -- exclusions. Abstain in that case instead of using the end alone.
      guard (r.en.n > 6 || x.actOrProceeding == some false)
      afterDays anchor r.en.n
    | _ => none
  roll .ordinary endDay obs

/-- Posting day counted as day one on the Chinese side. These five offsets
are neither deontic periods nor deadlines for the next act. -/
def Row.postingDate (r : Row) (x : Review) (posted : Nat) : Option Nat := do
  guard (r.valid && x.confirmed r && r.route == .ordinal && x.postalCalendarOffset == some true)
  afterDays posted r.en.n

theorem ordinalAgreement (d n : Nat) : afterDays d ((n + 1) - 1) = afterDays d n := by simp

theorem calendarEndValid {a n endDay : Nat} {p : Option Bool}
    (h : calendarEnd a n p = some endDay) : validDate endDay = true := by
  simp only [calendarEnd, pack] at h
  split at h <;> simp_all
  split at h
  · split at h <;> simp_all
  · split at h
    · split at h <;> simp_all
    · contradiction

theorem impossibleWithoutAct (r : Row) (x : Review) (a : Nat) (ds : List Observation)
    (h : x.actOrProceeding = none) : r.actLimit x a ds = none := by
  simp [Row.actLimit, h, guard]

theorem withheld (r : Row) (x : Review) (a : Nat) (ds : List Observation)
    (h : r.route = .review) :
    r.actLimit x a ds = none ∧ r.expiryDate x a ds = none := by
  simp [Row.actLimit, Row.expiryDate, h, guard]

theorem noProfile (n : Nat) (days : List Day) :
    workingOffset .unresolved n days = none := by
  cases n <;> cases days <;> simp [workingOffset, qualifies]

theorem countedBounds {profile : Profile} {n k : Nat} {days : List Day}
    (h : workingOffset profile n days = some k) :
    0 < n ∧ n ≤ k ∧ k ≤ days.length := by
  induction days generalizing n k with
  | nil => simp [workingOffset] at h
  | cons d ds ih =>
    cases n with
    | zero => simp [workingOffset] at h
    | succ m =>
      simp only [workingOffset] at h
      simp only [List.length_cons]
      split at h
      · contradiction
      · simp at h
        obtain ⟨i, hv, rfl⟩ := h
        have := ih hv
        omega
      · split at h
        · simp at h
          omega
        · simp at h
          obtain ⟨i, hv, rfl⟩ := h
          have := ih hv
          omega

theorem calendarExamples :
    calendarEnd 20011206 18 = some 20030606 ∧
    calendarEnd 20240131 1 = none ∧ calendarEnd 20240131 1 (some true) = some 20240229 ∧
    calendarEnd 20240131 2 = some 20240331 ∧ calendarEnd 20230228 1 = some 20230328 ∧
    employmentMonth 20230228 = some 20230331 ∧ employmentMonth 20240101 = some 20240131 ∧
    employmentMonth 20240115 = some 20240214 ∧ employmentMonth 20240130 = some 20240229 ∧
    calendarEnd 20240229 12 (some true) = some 20250228 ∧ calendarEnd 20260229 1 = none ∧
    calendarEnd 20261231 0 = none ∧ calendarEnd 99991201 1 = none ∧
    afterDays 20240228 2 = some 20240301 ∧ afterDays 20261228 7 = some 20270104 := by
  decide +kernel

end HKLaw.TemporalPeriods
