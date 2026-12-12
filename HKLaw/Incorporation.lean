import HKLaw.References

/-!
# Two local ordinance examples · 《僱傭條例》第 39 及 8A 條

These are explicit hypotheses about particular parts of Cap. 57.
https://www.elegislation.gov.hk/hk/cap57
See docs/REFERENCES.md for limitations and bilingual notes.
-/

namespace HKLaw.Incorporation

/-! ## Section 39(2A) → (2) · the permission travels with its conditions

https://www.legco.gov.hk/yr20-21/english/bills/brief/b202103051_brf.pdf#page=10
The holiday required by s.39(4) stands in place of the statutory holiday.
The system does not derive s.39(4) status from a calendar.
-/

structure AlternativeHoliday where
  holidayUnder39_4 : Bool
  distanceDays : Nat
  statutoryOrSubstituted : Bool
  properNoticeMethod : Bool
  hoursBeforeEarlierDay : Nat
  deriving Repr, DecidableEq

/-- Absolute calendar-day separation and whole hours of advance notice before
the earlier of the two days. The mode and content of notice are an input. -/
def conditions39_2 (f : AlternativeHoliday) : Bool :=
  decide (1 ≤ f.distanceDays ∧ f.distanceDays ≤ 60 ∧ 48 ≤ f.hoursBeforeEarlierDay) &&
    !f.statutoryOrSubstituted && f.properNoticeMethod

def alternative39_2A (r : Reading) (f : AlternativeHoliday) : Bool :=
  r.permits f.holidayUnder39_4 (conditions39_2 f)

theorem timing_required {f : AlternativeHoliday}
    (h : alternative39_2A .ground f = true) :
    1 ≤ f.distanceDays ∧ f.distanceDays ≤ 60 ∧ 48 ≤ f.hoursBeforeEarlierDay := by
  simp only [alternative39_2A, Reading.permits, conditions39_2, Bool.and_eq_true,
    decide_eq_true_eq] at h
  exact h.2.1.1

theorem late_notice_changes_result (f : AlternativeHoliday)
    (covered : f.holidayUnder39_4 = true) (late : f.hoursBeforeEarlierDay < 48) :
    alternative39_2A .ground f = false ∧ alternative39_2A .consequence f = true := by
  have lacking : ¬48 ≤ f.hoursBeforeEarlierDay := by omega
  simp [alternative39_2A, Reading.permits, conditions39_2, covered, lacking]

theorem holiday_boundaries :
    alternative39_2A .ground ⟨true, 60, false, true, 48⟩ = true ∧
    alternative39_2A .ground ⟨true, 61, false, true, 48⟩ = false ∧
    alternative39_2A .ground ⟨true, 60, false, true, 47⟩ = false ∧
    alternative39_2A .ground ⟨true, 60, true, true, 48⟩ = false ∧
    alternative39_2A .ground ⟨true, 0, false, true, 48⟩ = false := by decide

/-! ## Section 8A(1) → section 7 · the hypothetical sum

https://www.legco.gov.hk/yr06-07/english/ord/ord007-07-e.pdf#page=4
The actual occurrence of a s.7 termination and the hypothetical quantum
under s.7 are intentionally separate. The caller supplies the quantum.
-/

/-- Facts for a completed termination. Exclude the separate s.8A(2) situation.
The last field records prior legal assessment of any exclusions, waivers or
other relevant provisions, including ss.9, 10 and 11(2). -/
structure Termination where
  compliedWith6 : Bool
  compliedWith7 : Bool
  within8A1Otherwise : Bool
  deriving Repr, DecidableEq

def trigger8A1 (f : Termination) : Bool :=
  !f.compliedWith6 && !f.compliedWith7 && f.within8A1Otherwise

/-- None means this path supplies no result. Some 0 is a distinct result. -/
def amount8A1 (r : Reading) (f : Termination) (hypothetical7 : Nat) : Option Nat :=
  r.applyTo (trigger8A1 f) f.compliedWith7 hypothetical7

theorem demanding_actual_section7_is_vacuous (f : Termination) (amount : Nat) :
    amount8A1 .ground f amount = none := by
  rcases f with ⟨a, b, c⟩
  cases a <;> cases b <;> cases c <;> rfl

theorem quantum_preserved (f : Termination) (amount : Nat) (h : trigger8A1 f = true) :
    amount8A1 .consequence f amount = some amount := by
  simp [amount8A1, Reading.applyTo, Reading.permits, h]

/-- Section 8A(3), date substitution for the relevant s.7 average calculation.
The date representation is deliberately abstract. -/
def averageReferenceDate (notice : Option α) (termination : α) : α :=
  notice.getD termination

theorem no_notice_uses_termination (d : α) :
    averageReferenceDate none d = d := rfl

theorem notified_date_preserved (notified terminated : α) :
    averageReferenceDate (some notified) terminated = notified := rfl

example : amount8A1 .consequence ⟨false, false, true⟩ 0 = some 0 := by decide
example : amount8A1 .consequence ⟨false, true, true⟩ 100 = none := by decide
example : amount8A1 .consequence ⟨false, false, false⟩ 100 = none := by decide

end HKLaw.Incorporation
