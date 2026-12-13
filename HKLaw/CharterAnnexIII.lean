import HKLaw.CharterRights
import HKLaw.CivilDate
import HKLaw.Timeline

/-!
# Annex III · listing changes and local evidence under Basic Law Article 18

The article field is a **project index**, including one deleted entry.
The end-of-day ledger covers the original six items and Instruments 1–5.
A listing, the start of a local measure and its operation in a case are
different questions. See docs/CHARTER-ANNEX-III.md for sources and conflicts.

https://www.basiclaw.gov.hk/tc/basiclaw/annex3.html
https://www.basiclaw.gov.hk/tc/basiclaw/national-laws.html
-/
namespace HKLaw.Charter
namespace AnnexThree

/-- Origin of a listing. The number in `decision` is the Bureau's
instrument number. The HKeL reference is recorded separately. -/
inductive Origin where
  | original (point : Nat)
  | decision (instrument : Nat) (point : Nat)
  deriving DecidableEq, Repr

def Origin.location : Origin → String
  | .original n => "A101 Annex III item " ++ toString n
  | .decision 1 n => "A102 I(" ++ toString n ++ ")"
  | .decision 2 _ => "A103"
  | .decision 3 _ => "A109"
  | .decision 4 _ => "A116"
  | .decision 5 _ => "A117"
  | .decision n _ => "Instrument " ++ toString n

inductive Method where
  | promulgation
  | legislation
  deriving DecidableEq, Repr

/-- Minute of the day in Hong Kong, where there is a specific clock boundary.
A missing minute means the model has day-level information only. -/
structure Start where
  method : Method
  citation : String
  date : Nat
  minute : Option Nat := none
  deriving DecidableEq, Repr

inductive Evidence where
  | measure (start : Start)
  | checkRequired
  | deletion (citation : String)
  deriving DecidableEq, Repr

structure Item where
  index : Nat
  title : String
  listing : Data.Listing
  origin : Origin
  evidence : Evidence
  deriving DecidableEq, Repr

private def promulgated (ref : String) (day : Nat) (minute : Option Nat := none) : Evidence :=
  .measure ⟨.promulgation, ref, day, minute⟩

private def enacted (ref : String) (day : Nat) : Evidence :=
  .measure ⟨.legislation, ref, day, none⟩

/-- Reviewed against A101's Annex III note, the separate decisions, and
the operative words and schedules of the local instruments. A403 is signed
2 July 1997 but expressly gives 1 July 1997 as the date of application. -/
def items : List Item := [
  ⟨1, "Capital, calendar, anthem and flag resolution", ⟨.capital, 19970701, none⟩,
    .original 1, promulgated "A402 Schedule 1" 19970701⟩,
  ⟨2, "National Day resolution", ⟨.nationalDay, 19970701, none⟩,
    .original 2, promulgated "A402 Schedule 2" 19970701⟩,
  ⟨3, "Original national emblem order and attachments", ⟨.emblemOrder, 19970701, some 19970701⟩,
    .original 3, .deletion "A102 II"⟩,
  ⟨4, "Declaration on the territorial sea", ⟨.seaDeclaration, 19970701, none⟩,
    .original 4, promulgated "A402 Schedule 3" 19970701⟩,
  ⟨5, "Nationality Law", ⟨.nationality, 19970701, none⟩,
    .original 5, promulgated "A402 Schedule 4" 19970701⟩,
  ⟨6, "Diplomatic privileges and immunities regulations", ⟨.diplomats, 19970701, none⟩,
    .original 6, promulgated "A402 Schedule 5" 19970701⟩,
  ⟨7, "National Flag Law", ⟨.flag, 19970701, none⟩,
    .decision 1 1, enacted "A401" 19970701⟩,
  ⟨8, "Consular privileges and immunities regulations", ⟨.consuls, 19970701, none⟩,
    .decision 1 2, promulgated "A403 Schedule 3" 19970701⟩,
  ⟨9, "National Emblem Law", ⟨.emblem, 19970701, none⟩,
    .decision 1 3, enacted "A401" 19970701⟩,
  ⟨10, "Territorial Sea and Contiguous Zone Law", ⟨.territorialSea, 19970701, none⟩,
    .decision 1 4, promulgated "A403 Schedule 1" 19970701⟩,
  ⟨11, "Hong Kong Garrison Law", ⟨.garrison, 19970701, none⟩,
    .decision 1 5, promulgated "A403 Schedule 2" 19970701⟩,
  ⟨12, "Exclusive Economic Zone and Continental Shelf Law", ⟨.economicZone, 19981104, none⟩,
    .decision 2 1, promulgated "A404 Schedule" 19981224⟩,
  ⟨13, "Judicial immunity for foreign central bank property", ⟨.bankImmunity, 20051027, none⟩,
    .decision 3 1, .checkRequired⟩,
  ⟨14, "National Anthem Law", ⟨.anthem, 20171104, none⟩,
    .decision 4 1, enacted "A405" 20200612⟩,
  ⟨15, "Hong Kong National Security Law", ⟨.security, 20200630, none⟩,
    .decision 5 1, promulgated "A302 Schedule" 20200630 (some 1380)⟩
]

def findItem (id : Nat) : Option Item := items.find? (·.index == id)

/-- A list event is dated by the reviewed decision. Local starts form
separate events. No inference about the order of events within a day. -/
inductive Kind where
  | original
  | addition
  | removal
  | localStart (method : Method)
  deriving DecidableEq, Repr

structure Event where
  entry : Data.Entry
  kind : Kind
  date : Nat
  citation : String
  minute : Option Nat := none
  deriving DecidableEq, Repr

def Item.events (i : Item) : List Event :=
  let kind := match i.origin with
    | .original _ => Kind.original
    | .decision .. => Kind.addition
  let first : Event := ⟨i.listing.entry, kind, i.listing.added, i.origin.location, none⟩
  first :: match i.evidence, i.listing.removed with
  | .measure m, _ => [⟨i.listing.entry, .localStart m.method, m.date, m.citation, m.minute⟩]
  | .deletion ref, some last => [⟨i.listing.entry, .removal, last, ref, none⟩]
  | _, _ => []

def eventsOn (day : Nat) : Option (List Event) :=
  if Timeline.covered day then some ((items.flatMap Item.events).filter (·.date == day))
  else none

/-- Index numbers in the reviewed list at the end of the civil day. -/
def indicesAt (day : Nat) : Option (List Nat) :=
  if Timeline.covered day then
    some ((items.filter (fun i => Timeline.inList day i.listing)).map Item.index)
  else none

/-- Presence of a corroborating local instrument is a fact about our
source table. It is independent of the legal question at a particular time. -/
def indexByMethod (method : Method) : List Nat :=
  (items.filter (fun i =>
    match i.evidence with
    | .measure m => decide (m.method = method)
    | _ => false)).map Item.index

private def window (start : Nat) : Guard :=
  .both (.atLeast "eventDate" start) (.atMost "eventDate" Data.observedThrough)

private def startGate (m : Start) : Guard :=
  match m.minute with
  | none => .atLeast "eventDate" m.date
  | some boundary =>
    .either (.neg (.atMost "eventDate" m.date))
      (.all [.equalTo "eventDate" m.date, .atLeast "minuteOfDay" boundary,
             .atMost "minuteOfDay" 1439])

private def additionalEvidence : Guard :=
  .all [.fact "localInstrumentVerified", .fact "verifiedStartReached",
        .either (.fact "localPromulgationIdentified") (.fact "localEnactmentIdentified")]

private def methodLabel (step : Start) : String :=
  match step.method with
  | .promulgation => "Reached the local application date under the promulgation in " ++ step.citation
  | .legislation => "Reached commencement of the local implementing ordinance " ++ step.citation

private def routes (i : Item) (start : Guard) (label : String) : List Rule :=
  let active := window i.listing.added
  let reached := Guard.both active start
  [⟨i.index, "listed", i.title, .status,
    "In the reviewed end-of-day list under " ++ i.origin.location, active, .no⟩,
   ⟨i.index, "local-start", i.title, .status, label, reached, .no⟩,
   ⟨i.index, "ordinary-route", i.title, .procedure,
    "Article 18 ordinary route supported for the provision and case on the supplied evidence",
    .all [reached, .fact "measureCoversProvision", .fact "operativeForCase"], .no⟩]

def Item.readings (i : Item) : List Rule :=
  match i.evidence with
  | .measure m => routes i (startGate m) (methodLabel m)
  | .checkRequired => routes i additionalEvidence
      "Independent evidence identifies a local instrument and establishes its start by the relevant time"
  | .deletion ref =>
    match i.listing.removed with
    | some stop => [⟨i.index, "removed", i.title, .status,
        "Deleted from the list under " ++ ref, window stop, .no⟩]
    | none => []

end AnnexThree

/-- The IDs are the 15 dated project entries, including the original order
deleted on the first day. They are not official post-amendment item numbers. -/
def annexIII : List Rule := AnnexThree.items.flatMap AnnexThree.Item.readings

namespace AnnexThree

/-- Invalid dates and observations later than the snapshot cannot decide a case.
The optional time is measured in minutes since local midnight. -/
def runAt (index : Nat) (slug : String) (day : Nat) (minute : Option Nat := none)
    (facts : List (String × Bool) := []) : Option Outcome := do
  let r ← lookup annexIII index slug
  if !validNumber "AnnexIII" "eventDate" day ||
      minute.any (fun m => !validNumber "AnnexIII" "minuteOfDay" m) then return .unknown
  return r.eval {
    facts
    numbers := ("eventDate", day) :: minute.toList.map (fun m => ("minuteOfDay", m)) }

/-- Supply the end-of-day membership fact alone to the actual Article 18
readings. No implementation fact follows from a listing. -/
def article18Facts (day : Nat) (law : Data.Entry) : World :=
  match Timeline.annexIII day with
  | none => {}
  | some entries => { facts := [("listedInAnnexThree", entries.contains law), ("nationalLaw", true)] }

set_option maxRecDepth 8192
set_option maxHeartbeats 2500000

theorem transcription :
    items.map Item.listing = Data.listing ∧
    items.map Item.index = List.range' 1 15 ∧
    (annexIII.map Rule.article).eraseDups = List.range' 1 15 := by decide +kernel

theorem datedEvidence :
    (items.flatMap Item.events).all (fun e => Timeline.covered e.date) = true ∧
    (items.all fun i => match i.evidence with
      | .measure m => decide (i.listing.added ≤ m.date ∧ i.listing.removed = none)
      | .checkRequired => i.listing.entry == .bankImmunity
      | .deletion _ => i.listing.removed.isSome) = true := by decide +kernel

theorem snapshot :
    indicesAt Data.observedThrough = some [1, 2, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15] ∧
    indexByMethod .promulgation = [1, 2, 4, 5, 6, 8, 10, 11, 12, 15] ∧
    indexByMethod .legislation = [7, 9, 14] := by decide +kernel

theorem postSnapshot {day : Nat} (h : Data.observedThrough < day) :
    eventsOn day = none ∧ indicesAt day = none := by
  have uncovered : Timeline.covered day = false := by
    simp [Timeline.covered, Nat.not_le_of_gt h]
  simp [eventsOn, indicesAt, uncovered]

theorem membershipAlone (d : Nat) (law : Data.Entry) :
    run rights 18 "ordinary-route" (article18Facts d law) ≠ some .engaged := by
  unfold article18Facts
  cases Timeline.annexIII d with
  | none =>
    change run rights 18 "ordinary-route" {} ≠ some .engaged
    decide
  | some entries =>
    change some (outcome (conj (some (entries.contains law)) none) (some false)) ≠ some Outcome.engaged
    cases entries.contains law <;> decide

/-- For observed days, an end-of-day listing engages the constitutional
implementation duty. This does not establish that the step has been taken. -/
theorem listedDuty {day : Nat} {laws : List Data.Entry} (law : Data.Entry)
    (h : Timeline.annexIII day = some laws) :
    run rights 18 "local-implementation" (article18Facts day law) = some .engaged ↔
      laws.contains law = true := by
  unfold article18Facts
  rw [h]
  change some (outcome (some (laws.contains law)) (some false)) = some Outcome.engaged ↔ _
  cases laws.contains law <;> decide

theorem sameDayChange :
    indicesAt 19970630 = some [] ∧
    indicesAt 19970701 = some [1, 2, 4, 5, 6, 7, 8, 9, 10, 11] ∧
    runAt 3 "removed" 19970701 = some .engaged ∧
    runAt 9 "listed" 19970701 = some .engaged ∧
    runAt 9 "local-start" 19970701 = some .engaged := by decide +kernel

theorem continentalShelf :
    eventsOn 19981104 = some [⟨.economicZone, .addition, 19981104, "A103", none⟩] ∧
    runAt 12 "listed" 19981104 = some .engaged ∧
    runAt 12 "local-start" 19981223 = some .outside ∧
    runAt 12 "local-start" 19981224 = some .engaged ∧
    runAt 12 "ordinary-route" 19981224 = some .unknown := by decide +kernel

theorem nationalAnthem :
    runAt 14 "listed" 20171104 = some .engaged ∧
    runAt 14 "local-start" 20200611 = some .outside ∧
    runAt 14 "local-start" 20200612 = some .engaged ∧
    run rights 18 "local-implementation" (article18Facts 20171104 .anthem) = some .engaged ∧
    run rights 18 "ordinary-route" (article18Facts 20171104 .anthem) = some .unknown := by
  decide +kernel

theorem clockBoundary :
    runAt 15 "listed" 20200630 = some .engaged ∧
    runAt 15 "local-start" 20200630 = some .unknown ∧
    runAt 15 "local-start" 20200630 (some 1379) = some .outside ∧
    runAt 15 "local-start" 20200630 (some 1380) = some .engaged ∧
    runAt 15 "local-start" 20200701 = some .engaged ∧
    runAt 15 "local-start" 20200701 (some 1440) = some .unknown := by decide +kernel

/-- The positive branch here is hypothetical. It is not a source claim. -/
theorem centralBankOpen :
    runAt 13 "listed" 20051026 = some .outside ∧
    runAt 13 "listed" 20051027 = some .engaged ∧
    runAt 13 "local-start" Data.observedThrough = some .unknown ∧
    runAt 13 "local-start" Data.observedThrough none
      [("localInstrumentVerified", true), ("verifiedStartReached", true)] = some .unknown ∧
    runAt 13 "local-start" Data.observedThrough none
      [("localInstrumentVerified", true), ("verifiedStartReached", true),
       ("localEnactmentIdentified", true)] = some .engaged := by decide +kernel

theorem scopeAndTime :
    runAt 8 "ordinary-route" 20200431 = some .unknown ∧
    runAt 8 "ordinary-route" (Data.observedThrough + 1) = some .unknown ∧
    runAt 8 "ordinary-route" 20010101 none [("measureCoversProvision", false)] = some .outside ∧
    runAt 8 "ordinary-route" 20010101 none [("measureCoversProvision", true)] = some .unknown ∧
    runAt 8 "ordinary-route" 20010101 none
      [("measureCoversProvision", true), ("operativeForCase", true)] = some .engaged := by decide +kernel

end AnnexThree
end HKLaw.Charter
