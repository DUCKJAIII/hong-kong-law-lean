import HKLaw.Timeline

/-!
# Following old citations · 廢除、重訂及保留條文

A missing link in today's XML cannot determine how an enactment applied
to a particular transaction. These checks are for the specified Hong Kong
transitions. They never rewrite an arbitrary reference to an old number.

* Cap. 1 ss.2, 15, 23, 25, 36
* Cap. 622 ss.920–921, Schedule 11 ss.102, 107, 129, 132
* https://www.cr.gov.hk/en/companies_ordinance/docs/schedule11-e.pdf
* https://www.cr.gov.hk/en/companies_ordinance/docs/reference-table_02-e.pdf
* See docs/CONTINUITY.md for the exact triggers and primary sources.
-/

namespace HKLaw.Continuity

inductive Result where
  | preserveOld
  | corresponding
  | needsReview
  deriving Repr, DecidableEq, BEq

/-- Tri-state evidence records. These are already reviewed legal predicates.
The purpose is to enforce conservative ordering, not to infer re-enactment
from a destination table. -/
structure Evidence where
  specificSavingApplies : Option Bool
  repealedAndReenacted : Option Bool
  contextPermits : Option Bool
  temporalAndPurposeFit : Option Bool
  deriving Repr, DecidableEq

/-- A screening model of the old-to-new direction in Cap. 622 s.921.
A specific modification with its own instructions requires its own rule. -/
def screen921 (facts : Evidence) : Result :=
  match facts.specificSavingApplies with
  | some true => .preserveOld
  | none => .needsReview
  | some false =>
    if facts.repealedAndReenacted == some true &&
       facts.contextPermits == some true &&
       facts.temporalAndPurposeFit == some true then .corresponding
    else .needsReview

theorem specific_saving_first (r c t : Option Bool) :
    screen921 ⟨some true, r, c, t⟩ = .preserveOld := rfl

theorem unresolved_saving_stops_fallback (r c t : Option Bool) :
    screen921 ⟨none, r, c, t⟩ = .needsReview := rfl

theorem corresponding_only_with_evidence (f : Evidence) :
    screen921 f = .corresponding ↔
      f.specificSavingApplies = some false ∧ f.repealedAndReenacted = some true ∧
      f.contextPermits = some true ∧ f.temporalAndPurposeFit = some true := by
  rcases f with ⟨save, reenact, contextOK, periodOK⟩
  cases save with
  | none => simp [screen921]
  | some b =>
    cases b <;> simp [screen921, and_assoc]

/-- Commencement of the specified provisions only, not every part of Cap. 622. -/
def switchDate : Nat := 20140303

/-- Whether the triggering event preceded commencement. None is unknown.
For a meeting under Sch. 11 s.102(1) the event is notice, not the meeting.
For s.129(5) it is the old s.291AA(1) application, not dissolution. -/
def beforeSwitch (eventDate : Option Nat) : Option Bool :=
  eventDate.bind fun d =>
    if Timeline.covered d then some (decide (d < switchDate)) else none

theorem before_switch_examples :
    beforeSwitch (some 20140302) = some true ∧
    beforeSwitch (some 20140303) = some false ∧
    beforeSwitch (some 20140229) = none ∧
    beforeSwitch none = none := by decide

/-- Registry table, p.13. These are section-level search leads. -/
def destinations (old : Nat) : List Nat :=
  match old with
  | 111 => [576, 610, 612]
  | 113 => [566, 567, 568]
  | 114 => [571]
  | _ => []

def uniqueCandidate (old : Nat) : Option Nat :=
  match destinations old with
  | [n] => some n
  | _ => none

theorem split_is_not_automatic :
    uniqueCandidate 111 = none ∧ uniqueCandidate 113 = none ∧
    uniqueCandidate 114 = some 571 := by decide

/-- Old s.114 on notice periods. A unique table entry by itself does not
override a specific saving or establish the remaining elements of s.921. -/
def notice114 (noticeDate : Option Nat) (reenacted contextOK fits : Option Bool) : Result :=
  screen921 ⟨beforeSwitch noticeDate, reenacted, contextOK, fits⟩

theorem same_number_different_notice_dates :
    notice114 (some 20140302) (some true) (some true) (some true) = .preserveOld ∧
    notice114 (some 20140303) (some true) (some true) (some true) = .corresponding ∧
    notice114 (some 20140303) none (some true) (some true) = .needsReview := by decide

theorem saved_notice_wins (noticeDate : Nat) (known : Timeline.covered noticeDate = true)
    (early : noticeDate < switchDate) (r c t : Option Bool) :
    notice114 (some noticeDate) r c t = .preserveOld := by
  simp [notice114, beforeSwitch, known, early, screen921]

/-- Cap. 622 Sch. 11 s.107(2). Only meetings in the stated s.78(1) class.
The preserved text of s.111(6)(a) is itself modified under s.107(3). -/
inductive Meeting where
  | accountsUnder78
  | subsequentToThoseAccounts
  | otherOrUnclear
  deriving Repr, DecidableEq

inductive MeetingRule where
  | old111SpecifiedParts
  | new610
  | review
  deriving Repr, DecidableEq

def meeting107 : Meeting → MeetingRule
  | .accountsUnder78 => .old111SpecifiedParts
  | .subsequentToThoseAccounts => .new610
  | .otherOrUnclear => .review

theorem single_replacement_unsound :
    ¬ ∃ rule : MeetingRule, ∀ meeting : Meeting, meeting107 meeting = rule := by
  rintro ⟨rule, h⟩
  have distinct : meeting107 .accountsUnder78 ≠ meeting107 .subsequentToThoseAccounts :=
    by decide
  exact distinct ((h .accountsUnder78).trans (h .subsequentToThoseAccounts).symm)

/-- Cap. 622 Sch. 11 s.132. Only the specified pending registration and
the two references in Part III of the former Eighth Schedule are covered. -/
inductive PendingReference where
  | application333_1
  | paragraphA333AA_2_c
  | paragraphAA333
  deriving Repr, DecidableEq

inductive NewReference where
  | application776_2
  | certificate777_4_a
  | registration776
  deriving Repr, DecidableEq

def pending132 (pendingAtSwitch : Option Bool) (old : PendingReference) : Option NewReference :=
  match pendingAtSwitch with
  | some true =>
    some (match old with
      | .application333_1 => .application776_2
      | .paragraphA333AA_2_c => .certificate777_4_a
      | .paragraphAA333 => .registration776)
  | _ => none

theorem pending_required (p : Option Bool) (old : PendingReference) :
    (pending132 p old).isSome = true ↔ p = some true := by
  cases p with
  | none => simp [pending132]
  | some b => cases b <;> simp [pending132]

theorem pending_redirects :
    pending132 (some true) .application333_1 = some .application776_2 ∧
    pending132 (some true) .paragraphA333AA_2_c = some .certificate777_4_a ∧
    pending132 (some true) .paragraphAA333 = some .registration776 := by decide

end HKLaw.Continuity
