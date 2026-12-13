import Std

/-!
# Cap. 1, ss. 2(1) and 71 · Computation of time

A forward calculation on evidence supplied by the caller. For a period in
days the first entry is the day AFTER the event. For an act on a specified
day the first entry is that day. See docs/DAYS.md for the distinct offsets,
statutory meanings, sources and the preconditions for using the calculation.
-/

namespace HKLaw.Days

inductive Venue where
  | ordinary
  | courtOffice
  deriving Repr, DecidableEq, BEq

/-- A known calendar day. An empty record asserts that all five flags are false.
Use none in guarded when the evidence for a day is incomplete. -/
structure Day where
  saturday : Bool := false
  holiday : Bool := false
  gale : Bool := false
  blackRain : Bool := false
  closed : Bool := false
  deriving Repr, DecidableEq, BEq, Inhabited

/-- Section 71(1)(b)–(d), (1A) and (2). A warning in force for even part
of the day suffices. The extra closure is specific to the relevant office. -/
def excluded (v : Venue) (d : Day) : Bool :=
  d.holiday || d.gale || d.blackRain ||
    (v == .courtOffice && (d.saturday || d.closed))

def shortLimit : Venue → Nat
  | .ordinary => 6
  | .courtOffice => 7

/-- The short-period test uses the ORIGINAL duration, never the remaining days.
For longer periods, only the last day rolls. The recursion consumes one
calendar day even when that day cannot be counted. -/
private def scan (v : Venue) (short : Bool) : Nat → List Day → Option Nat
  | _, [] => none
  | 0, _ :: _ => none
  | 1, d :: ds =>
    if excluded v d then (scan v short 1 ds).map Nat.succ else some 1
  | n + 2, d :: ds =>
    if short && excluded v d then (scan v short (n + 2) ds).map Nat.succ
    else (scan v short (n + 1) ds).map Nat.succ

/-- For an act or proceeding directed or allowed within n days of an event.
Day 1 is the first day after the event under s. 71(1)(a). Zero duration and
insufficient calendar coverage return none. This function assumes scope. -/
def deadline (v : Venue) (n : Nat) (days : List Day) : Option Nat :=
  scan v (decide (n ≤ shortLimit v)) n days

/-- Section 71(1)(c) or (1A)(b). Start with the specified day itself.
Return the number of days forward, zero when no extension is necessary. -/
def specifiedDay (v : Venue) (days : List Day) : Option Nat :=
  (deadline v 1 days).map Nat.pred

/-- Cap. 1 itself, another Ordinance in force, or an instrument made or
issued under such an Ordinance. Supply facts about the actual provision. -/
structure Scope where
  coveredSource : Option Bool := none
  contraryIntention : Option Bool := none
  directedOrAllowed : Option Bool := none
  venue : Option Venue := none
  deriving Repr, DecidableEq

inductive Request where
  | withinDays (n : Nat)
  | onSpecifiedDay
  deriving Repr, DecidableEq

/-- Do not silently skip a gap and thereby change every subsequent offset. -/
def knownPrefix : List (Option Day) → List Day
  | [] | none :: _ => []
  | some d :: ds => d :: knownPrefix ds

/-- Return an offset only with a confirmed source, no contrary intention,
an act or proceeding directed or allowed on the stated basis and a known
venue. A gap after the answer does not disturb that answer. -/
def guarded (s : Scope) (r : Request) (days : List (Option Day)) : Option Nat :=
  match s.coveredSource, s.contraryIntention, s.directedOrAllowed, s.venue with
  | some true, some false, some true, some v =>
    match r with
    | .withinDays n => deadline v n (knownPrefix days)
    | .onSpecifiedDay => specifiedDay v (knownPrefix days)
  | _, _, _, _ => none

theorem contraryIntentionStops (s : Scope) (r : Request) (ds : List (Option Day))
    (h : s.contraryIntention = some true) : guarded s r ds = none := by
  simp [guarded, h]

theorem ordinaryExclusionAlsoClosesCourt (d : Day)
    (h : excluded .ordinary d = true) : excluded .courtOffice d = true := by
  have ht : (Venue.ordinary == Venue.courtOffice) = false := by decide
  simp [excluded, ht] at h ⊢
  exact Or.inl h

private theorem scanBounds (v : Venue) (short : Bool) (ds : List Day) (n k : Nat)
    (h : scan v short n ds = some k) : 0 < n ∧ n ≤ k ∧ k ≤ ds.length := by
  induction ds generalizing n k with
  | nil => simp [scan] at h
  | cons d ds ih =>
    simp only [List.length_cons]
    match n with
    | 0 => simp [scan] at h
    | 1 =>
      by_cases hd : excluded v d = true
      · simp [scan, hd] at h
        obtain ⟨i, hi, rfl⟩ := h
        have := ih 1 i hi
        omega
      · simp [scan, hd] at h
        omega
    | n + 2 =>
      simp only [scan] at h
      split at h
      · simp at h
        obtain ⟨i, hi, rfl⟩ := h
        have := ih (n + 2) i hi
        omega
      · simp at h
        obtain ⟨i, hi, rfl⟩ := h
        have := ih (n + 1) i hi
        omega

/-- No positive day count is shortened and the answer lies inside the evidence. -/
theorem deadlineBounds {v : Venue} {n k : Nat} {ds : List Day}
    (h : deadline v n ds = some k) : 0 < n ∧ n ≤ k ∧ k ≤ ds.length :=
  scanBounds v _ ds n k h

private theorem scanClear (v : Venue) (short : Bool) (n : Nat) :
    scan v short (n + 1) (List.replicate (n + 1) {}) = some (n + 1) := by
  induction n with
  | zero => simp [scan, excluded]
  | succ n ih =>
    rw [List.replicate_succ, scan]
    simp [excluded, ih]

/-- Every positive duration ends on its nominal day on a clear calendar. -/
theorem deadlineClear (v : Venue) (n : Nat) :
    deadline v (n + 1) (List.replicate (n + 1) {}) = some (n + 1) :=
  scanClear v _ n

theorem specifiedClear (v : Venue) (d : Day) (ds : List Day) (h : excluded v d = false) :
    specifiedDay v (d :: ds) = some 0 := by
  simp [specifiedDay, deadline, scan, h]

theorem specifiedRoll (v : Venue) (d : Day) (ds : List Day) (h : excluded v d = true) :
    specifiedDay v (d :: ds) = deadline v 1 ds := by
  simp only [specifiedDay, deadline, scan, h, ite_true]
  cases scan v (decide (1 ≤ shortLimit v)) 1 ds <;> rfl

/-- An excluded first day consumes time but no part of a short allowance. -/
theorem shortExclusion (v : Venue) (n : Nat) (d : Day) (ds : List Day)
    (short : n + 1 ≤ shortLimit v) (h : excluded v d = true) :
    deadline v (n + 1) (d :: ds) = (deadline v (n + 1) ds).map Nat.succ := by
  cases n <;> simp [deadline, scan, short, h]

/-- In contrast, changing the flags on an interior day of a long period
cannot move the result. Here the first day is necessarily interior. -/
theorem longInterior (v : Venue) (n : Nat) (d e : Day) (ds : List Day)
    (long : shortLimit v < n + 2) :
    deadline v (n + 2) (d :: ds) = deadline v (n + 2) (e :: ds) := by
  simp [deadline, scan, Nat.not_le_of_lt long]

private theorem scanEnding (v : Venue) (short : Bool) (ds : List Day) (n k : Nat)
    (h : scan v short n ds = some k) :
    ∃ d, ds[k - 1]? = some d ∧ excluded v d = false := by
  induction ds generalizing n k with
  | nil => simp [scan] at h
  | cons d ds ih =>
    have step (m i : Nat) (hi : scan v short m ds = some i) :
        ∃ e, (d :: ds)[i + 1 - 1]? = some e ∧ excluded v e = false := by
      have := scanBounds v short ds m i hi
      obtain ⟨e, he, hclear⟩ := ih m i hi
      refine ⟨e, ?_, hclear⟩
      cases i with
      | zero => omega
      | succ i => exact he
    match n with
    | 0 => simp [scan] at h
    | 1 =>
      by_cases hd : excluded v d = true
      · simp [scan, hd] at h
        obtain ⟨i, hi, rfl⟩ := h
        exact step 1 i hi
      · simp [scan, hd] at h
        subst k
        exact ⟨d, rfl, Bool.eq_false_iff.mpr hd⟩
    | n + 2 =>
      simp only [scan] at h
      split at h <;> simp at h <;> obtain ⟨i, hi, rfl⟩ := h <;> exact step _ i hi

/-- The returned one-based offset always denotes a supplied, non-excluded day. -/
theorem deadlineEndsClear {v : Venue} {n k : Nat} {ds : List Day}
    (h : deadline v n ds = some k) :
    ∃ d, ds[k - 1]? = some d ∧ excluded v d = false :=
  scanEnding v _ ds n k h

/-! ## Boundary and missing-evidence checks

Synthetic sequences isolate individual flags. They do not name calendar dates.
-/

theorem sixSevenEight :
    let ds : List Day := { holiday := true } :: List.replicate 7 {}
    deadline .ordinary 6 ds = some 7 ∧
    deadline .ordinary 7 ds = some 7 ∧
    deadline .courtOffice 7 ds = some 8 ∧
    deadline .courtOffice 8 ds = some 8 := by decide

theorem venueDifference :
    let ds : List Day := [{ saturday := true }, { holiday := true }, { closed := true }, {}]
    deadline .ordinary 1 ds = some 1 ∧ deadline .courtOffice 1 ds = some 4 ∧
    specifiedDay .ordinary ds = some 0 ∧ specifiedDay .courtOffice ds = some 3 := by decide

theorem longPeriodAndWarnings :
    let ds : List Day := List.replicate 6 ({} : Day) ++
      [{ gale := true }, { blackRain := true }, { holiday := true, gale := true }, ({} : Day)]
    deadline .ordinary 7 ds = some 10 ∧ deadline .ordinary 7 (ds.take 9) = none ∧
    deadline .courtOffice 8 ds = some 10 ∧ deadline .courtOffice 0 ds = none := by decide

theorem shortPeriodContinuesSkipping :
    let ds : List Day := [{ gale := true }, {}, { blackRain := true, holiday := true }, {},
      { holiday := true }, {}]
    deadline .ordinary 3 ds = some 6 ∧
    deadline .ordinary 3 (ds.take 5) = none ∧ specifiedDay .ordinary ds = some 1 := by decide

theorem missingEvidence :
    let s : Scope := ⟨some true, some false, some true, some .ordinary⟩
    guarded s (.withinDays 1) [none, some {}] = none ∧
    guarded s (.withinDays 1) [some {}, none] = some 1 ∧
    guarded { s with contraryIntention := none } (.withinDays 1) [some {}] = none ∧
    guarded { s with venue := none } .onSpecifiedDay [some {}] = none ∧
    guarded { s with coveredSource := some false } .onSpecifiedDay [some {}] = none ∧
    guarded { s with directedOrAllowed := none } (.withinDays 1) [some {}] = none ∧
    guarded s .onSpecifiedDay [some { holiday := true }, none, some {}] = none := by decide

/-- 17–20 October 2026, given the published general holidays and assuming
no relevant warnings or additional closures. See docs/DAYS.md. -/
def octoberExample : List Day :=
  [{ saturday := true }, { holiday := true }, { holiday := true }, {}]

theorem octoberOffsets :
    deadline .ordinary 1 octoberExample = some 1 ∧ deadline .courtOffice 1 octoberExample = some 4 ∧
    specifiedDay .ordinary octoberExample = some 0 ∧ specifiedDay .courtOffice octoberExample = some 3 := by
  decide

end HKLaw.Days
