import HKLaw.Data

/-!
# Dated observations, not a consolidator

Civil dates are YYYYMMDD integers, not day counts. Boundaries are inclusive
at the start of the local date. Each observation is an end-of-day snapshot.
Annex III tracks listing decisions, not the local force of the listed laws.
Sources: data/timeline.json and docs/SOURCES.md.
-/

namespace HKLaw.Timeline
open Data

def leap (year : Nat) : Bool :=
  decide (year % 4 = 0 ∧ (year % 100 ≠ 0 ∨ year % 400 = 0))

def monthDays (year month : Nat) : Nat :=
  match month with
  | 2 => if leap year then 29 else 28
  | 4 | 6 | 9 | 11 => 30
  | 1 | 3 | 5 | 7 | 8 | 10 | 12 => 31
  | _ => 0

def validDay (day : Nat) : Bool :=
  let year := day / 10000
  let month := day / 100 % 100
  let n := day % 100
  decide (1 ≤ year ∧ year ≤ 9999 ∧ 1 ≤ n ∧ n ≤ monthDays year month)

def covered (day : Nat) : Bool := validDay day && decide (day ≤ observedThrough)

inductive Phase where
  | beforePromulgation
  | awaitingCommencement
  | originalAnnexes
  | amendmentsRecorded
  | revisedAnnexes
  deriving Repr, DecidableEq, BEq

/-- The 2010 event records approval/recording for the 2012 arrangements.
It does not change the membership of an already constituted Council. -/
def phase (day : Nat) : Option Phase :=
  if !covered day then none
  else if day < 19900404 then some .beforePromulgation
  else if day < 19970701 then some .awaitingCommencement
  else if day < 20100828 then some .originalAnnexes
  else if day < 20210331 then some .amendmentsRecorded
  else some .revisedAnnexes

def inList (day : Nat) (law : Listing) : Bool :=
  decide (law.added ≤ day) &&
    match law.removed with
    | none => true
    | some last => decide (day < last)

/-- The original list and Instrument 1 are applied on the same date.
An empty result before commencement differs from an unknown date. -/
def annexIII (day : Nat) : Option (List Entry) :=
  if covered day then some ((listing.filter (inList day)).map Listing.entry) else none

def listingCount (day : Nat) : Option Nat := (annexIII day).map List.length

/-- Separate the list decision, local legislation and the Council term. -/
def anthemOrdinanceStarted (day : Nat) : Option Bool :=
  if covered day then some (decide (20200612 ≤ day)) else none

def seventhTermStarted (day : Nat) : Option Bool :=
  if covered day then some (decide (20220101 ≤ day)) else none

theorem date_controls :
    validDay 20000229 = true ∧ validDay 19000229 = false ∧
    validDay 20240229 = true ∧ validDay 20230229 = false ∧
    validDay 20260431 = false ∧ validDay 20261301 = false ∧
    validDay 20260500 = false := by decide

theorem refused_outside_snapshot (day : Nat) (h : observedThrough < day) :
    phase day = none ∧ annexIII day = none := by
  have invalid : ¬ day ≤ observedThrough := by omega
  simp [phase, annexIII, covered, invalid]

theorem commencement_boundary :
    phase 19900403 = some .beforePromulgation ∧
    phase 19900404 = some .awaitingCommencement ∧
    phase 19970630 = some .awaitingCommencement ∧
    phase 19970701 = some .originalAnnexes := by decide

theorem revision_boundary :
    phase 20100827 = some .originalAnnexes ∧ phase 20100828 = some .amendmentsRecorded ∧
    phase 20210330 = some .amendmentsRecorded ∧ phase 20210331 = some .revisedAnnexes ∧
    seventhTermStarted 20210331 = some false ∧
    seventhTermStarted 20220101 = some true := by decide

theorem revised_iff (day : Nat) (h : covered day = true) :
    phase day = some .revisedAnnexes ↔ 20210331 ≤ day := by
  by_cases early : day < 19900404
  · simp [phase, h, early] <;> omega
  by_cases waiting : day < 19970701
  · simp [phase, h, early, waiting] <;> omega
  by_cases original : day < 20100828
  · simp [phase, h, early, waiting, original] <;> omega
  by_cases amended : day < 20210331 <;>
    simp [phase, h, early, waiting, original, amended] <;> omega

theorem distinct_list_labels : (listing.map Listing.entry).Nodup := by decide +kernel

theorem list_changes :
    [19970630, 19970701, 19981103, 19981104, 20051026, 20051027,
     20171103, 20171104, 20200629, 20200630, observedThrough].map listingCount =
    [some 0, some 10, some 10, some 11, some 11, some 12,
     some 12, some 13, some 13, some 14, some 14] := by decide +kernel

theorem original_order_never_survives (day : Nat) :
    inList day ⟨.emblemOrder, 19970701, some 19970701⟩ = false := by
  simp [inList] <;> omega

/-- The dated ledger has no other deletion. The records active at one
end-of-day stay active at later observed dates. This is a property of these
records alone. The Standing Committee may change the list under Article 18. -/
theorem listing_monotone_recorded :
    (listing.all fun record =>
      match record.removed with
      | none => true
      | some stop => decide (stop ≤ record.added)) = true := by decide +kernel

theorem listing_persists (record : Listing) (member : record ∈ listing)
    {d e : Nat} (later : d ≤ e) (active : inList d record = true) :
    inList e record = true := by
  have stable := List.all_eq_true.mp listing_monotone_recorded record member
  cases hr : record.removed with
  | none =>
    have added : record.added ≤ d := by simpa [inList, hr] using active
    have stillAdded := Nat.le_trans added later
    simp [inList, hr, stillAdded]
  | some stop =>
    have removed : stop ≤ record.added := by simpa [hr] using stable
    have bounds : record.added ≤ d ∧ d < stop := by
      simpa [inList, hr] using active
    exact False.elim (Nat.not_lt_of_ge (Nat.le_trans removed bounds.1) bounds.2)

theorem listing_distinct_from_commencement :
    (annexIII 20171104).map (fun laws => laws.contains .anthem) = some true ∧
    anthemOrdinanceStarted 20171104 = some false ∧
    anthemOrdinanceStarted 20200611 = some false ∧
    anthemOrdinanceStarted 20200612 = some true := by decide +kernel

end HKLaw.Timeline
