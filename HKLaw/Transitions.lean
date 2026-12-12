import HKLaw.Timeline

/-!
# Following a Hong Kong instrument across a change of citation

The evidence for each direct link is in docs/REARRANGED.md. These hand-entered
facts concern one rearrangement and six replacement resolutions. Dates are
Hong Kong civil dates (YYYYMMDD). The extract closes on 7 December 2026.
-/

namespace HKLaw.Transitions

def inSnapshot (day : Nat) : Bool :=
  Timeline.validDay day && decide (day ≤ 20261207)

/-! ## Cap. 341B → 609B, then repeal under Cap. 609C r. 14 -/

/-- Cap. 609 s. 110 at commencement on 1 June 2011. The input concerns
one identified part of subsidiary legislation made under the old Ordinance.
The caller assesses compatibility separately for each part. -/
def continues110 (inForceAtStart compatiblePart : Bool) : Bool :=
  inForceAtStart && compatiblePart

theorem continues110_iff (live compatible : Bool) :
    continues110 live compatible = true ↔ live = true ∧ compatible = true := by
  simp [continues110]

/-- An actual r. 3 appointment on the previous Board. Supply the first day
outside its term and independent evidence of its status immediately before
the 2013 repeal. Assume no other termination during the period queried. -/
structure Appointment where
  made : Nat
  endExclusive : Nat
  liveBeforeRepeal : Bool
  deriving Repr

inductive Saving where
  | schedule3section4
  | rule15
  | neither
  deriving Repr, DecidableEq, BEq

/-- Which of the two savings supports membership on this date? Before
2 December 2013 we test Cap. 609 Sch. 3 s. 4. From that day we test
Cap. 609C r. 15 as amended by L.N. 179 of 2013. Membership by a fresh
appointment is outside the question. `none` means an out-of-scope query. -/
def boardSaving (a : Appointment) (day : Nat) : Option Saving :=
  if !inSnapshot day || !Timeline.validDay a.made || !Timeline.validDay a.endExclusive ||
      a.endExclusive ≤ a.made || day < 20110601 then none
  else if a.endExclusive ≤ day then some .neither
  else if day < 20131202 then
    some (if a.made < 20110601 then .schedule3section4 else .neither)
  else
    some (if a.made < 20131202 && a.liveBeforeRepeal then .rule15 else .neither)

theorem rule15_bounds (a : Appointment) (day : Nat)
    (h : boardSaving a day = some .rule15) :
    a.liveBeforeRepeal = true ∧ a.made < 20131202 ∧
    20131202 ≤ day ∧ day < a.endExclusive := by
  unfold boardSaving at h
  split at h
  · contradiction
  split at h
  · contradiction
  split at h
  · split at h <;> contradiction
  split at h
  · rename_i test
    simp at test
    exact ⟨test.2, test.1, by omega, by omega⟩
  · contradiction

/-- Synthetic facts. Requiring the 2011 saving as an extra condition in
2013 would exclude this 2012 appointee. -/
def exampleMember : Appointment := ⟨20120101, 20140101, true⟩

theorem later_member :
    boardSaving exampleMember 20131201 = some .neither ∧
    boardSaving exampleMember 20131202 = some .rule15 ∧
    boardSaving { exampleMember with liveBeforeRepeal := false } 20131202 = some .neither ∧
    boardSaving exampleMember 20140101 = some .neither ∧
    boardSaving ⟨20110531, 20130601, false⟩ 20110601 = some .schedule3section4 ∧
    boardSaving ⟨20110601, 20130601, false⟩ 20110601 = some .neither := by decide

/-! ## Six catalogue entries with status 19 -/

inductive Former where
  | cap61D | cap61E | cap61F | cap61H | cap61I | cap237B
  deriving Repr, DecidableEq, BEq

inductive Successor where
  | cap61E | cap61G | cap61H | cap61I | cap61J | cap237C
  deriving Repr, DecidableEq, BEq

/-- (Effective date, immediate replacement). For example, the 2024
instrument still directly replaced 61H even after its own replacement. -/
def direct : Former → Nat × Successor
  | .cap61D  => (20130524, .cap61E)
  | .cap61E  => (20210723, .cap61G)
  | .cap61F  => (20210723, .cap61H)
  | .cap61H  => (20240510, .cap61I)
  | .cap61I  => (20260515, .cap61J)
  | .cap237B => (20260101, .cap237C)

/-- Even within code 19 under Cap. 61 a date cannot identify the successor.
The Bond Fund and Capital Works Reserve Fund changed on the same day. -/
theorem date_alone_insufficient :
    ¬ ∃ f : Nat → Successor, ∀ old, f (direct old).1 = (direct old).2 := by
  rintro ⟨f, hf⟩
  have bond : f 20210723 = .cap61G := hf .cap61E
  have works : f 20210723 = .cap61H := hf .cap61F
  have impossible := bond.symm.trans works
  contradiction

/-- Para. (a) of each resolution. Maximum outstanding principal at any time
in HK$ billions or equivalent. The two funds have separate limits. -/
inductive Fund where
  | bond | capitalWorksReserve
  deriving Repr, DecidableEq, BEq

def limitBillions (fund : Fund) (day : Nat) : Option Nat :=
  if !inSnapshot day || day < (direct .cap61E).1 then none
  else match fund with
    | .bond => some 300
    | .capitalWorksReserve =>
      if day < (direct .cap61H).1 then some 200
      else if day < (direct .cap61I).1 then some 500
      else some 900

theorem limits_at_change :
    limitBillions .bond 20210722 = none ∧
    limitBillions .bond 20210723 = some 300 ∧
    limitBillions .capitalWorksReserve 20210723 = some 200 ∧
    limitBillions .capitalWorksReserve 20240509 = some 200 ∧
    limitBillions .capitalWorksReserve 20240510 = some 500 ∧
    limitBillions .capitalWorksReserve 20260514 = some 500 ∧
    limitBillions .capitalWorksReserve 20260515 = some 900 ∧
    limitBillions .bond 20260515 = some 300 ∧
    limitBillions .bond 20260229 = none ∧
    limitBillions .capitalWorksReserve 20261208 = none := by decide

/-- Exact labels listed in L.N. 186 of 2025 para. (a), Cap. 237 only.
Use the date of the applicable text. This does not choose that date for
a pending case or infer liability from a reference to a section. -/
inductive Address237 where
  | sectionNo (n : Nat)
  | subsectionNo (n k : Nat)
  deriving Repr, DecidableEq, BEq

def listed237 : Address237 → Bool
  | .sectionNo n => decide (4 ≤ n ∧ n ≤ 10)
  | .subsectionNo n k => decide (n = 11 ∧ k = 1)

def fixedPenalty237C (day : Nat) (target : Address237) : Option Nat :=
  if inSnapshot day && (direct .cap237B).1 ≤ day && listed237 target then some 400
  else none

theorem fixedPenalty237C_iff (day : Nat) (target : Address237) :
    fixedPenalty237C day target = some 400 ↔
      inSnapshot day = true ∧ 20260101 ≤ day ∧ listed237 target = true := by
  simp [fixedPenalty237C, direct, and_assoc]
  intro _ _
  exact decide_eq_true_iff

theorem penalty_boundaries :
    fixedPenalty237C 20251231 (.sectionNo 4) = none ∧
    fixedPenalty237C 20260101 (.sectionNo 4) = some 400 ∧
    fixedPenalty237C 20260101 (.sectionNo 10) = some 400 ∧
    fixedPenalty237C 20260101 (.sectionNo 11) = none ∧
    fixedPenalty237C 20260101 (.subsectionNo 11 1) = some 400 ∧
    fixedPenalty237C 20260101 (.subsectionNo 11 2) = none ∧
    fixedPenalty237C 20261208 (.subsectionNo 11 1) = none := by decide

end HKLaw.Transitions
