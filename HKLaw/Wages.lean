import Std

/-!
# Minimum Wage Ordinance (Cap. 608) · 《最低工資條例》

One wage period, with work split at 1 May 2026. Assume the ordinary rate in
s. 9(1)(d), coverage under s. 7, and time and wages classified under ss. 4–6.
The suffix `60` denotes sixtieths of an HK cent. See `docs/WAGES.md`.

* Consolidated text: https://www.elegislation.gov.hk/hk/cap608
* Sections 8–10 and 18 as enacted:
  https://www.legco.gov.hk/yr09-10/english/ord/ord015-10-e.pdf
* Rates and effective dates, introduction and Appendix 1:
  https://www.labour.gov.hk/common/public/pdf/smw/SMW_Reference_Guidelines_2026_eng.pdf
-/

namespace HKLaw.Wages

/-- Sections 8(2), 18(2) and Schedule 3. Whole minutes within the HK$42.10
rate interval (1 May 2025–30 April 2026) and HK$43.10 interval (from 1 May
2026 while that rate applies). Multiply by cents per hour before any division. -/
def minimum60 (oldMinutes newMinutes : Nat) : Nat :=
  4210 * oldMinutes + 4310 * newMinutes

/-- Section 8(1). Compare the exact floor to the countable wages payable
before any s. 10 supplement, expressed in whole HK cents. -/
def meetsMinimum (oldMinutes newMinutes countableCents : Nat) : Bool :=
  decide (minimum60 oldMinutes newMinutes ≤ 60 * countableCents)

/-- Section 10(1). Natural subtraction gives zero at or above the floor. -/
def shortfall60 (oldMinutes newMinutes countableCents : Nat) : Nat :=
  minimum60 oldMinutes newMinutes - 60 * countableCents

/-- The smallest whole-cent supplement that covers the exact difference.
The choice of whole cents is a representation constraint in this model. -/
def topUpCents (oldMinutes newMinutes countableCents : Nat) : Nat :=
  (shortfall60 oldMinutes newMinutes countableCents + 59) / 60

/-- The HK$1 hourly increase applies only to minutes in the second interval. -/
theorem rate_change (early late : Nat) :
    minimum60 early late = minimum60 (early + late) 0 + 100 * late := by
  unfold minimum60
  omega

theorem shortfall_zero_iff (early late wages : Nat) :
    shortfall60 early late wages = 0 ↔ meetsMinimum early late wages = true := by
  simp only [shortfall60, meetsMinimum, decide_eq_true_eq]
  omega

/-- The exact supplement brings countable wages to the floor or preserves
their original value when that is greater. -/
theorem exact_supplement (early late wages : Nat) :
    60 * wages + shortfall60 early late wages =
      max (minimum60 early late) (60 * wages) := by
  unfold shortfall60
  omega

/-- Characterize every sufficient whole-cent supplement. -/
theorem topUpCents_iff (early late wages extra : Nat) :
    topUpCents early late wages ≤ extra ↔
      meetsMinimum early late (wages + extra) = true := by
  simp only [topUpCents, shortfall60, meetsMinimum, decide_eq_true_eq]
  omega

theorem topUpCents_suffices (early late wages : Nat) :
    meetsMinimum early late (wages + topUpCents early late wages) = true :=
  (topUpCents_iff early late wages _).mp (Nat.le_refl _)

theorem topUpCents_bounds (early late wages : Nat) :
    shortfall60 early late wages ≤ 60 * topUpCents early late wages ∧
    60 * topUpCents early late wages < shortfall60 early late wages + 60 := by
  unfold topUpCents
  omega

/-- Splitting one wage period and testing each piece separately can overstate
the whole-cent top-up. This gives no permission to pool distinct wage periods. -/
theorem topUpCents_partition (a b c d pay₁ pay₂ : Nat) :
    topUpCents (a + c) (b + d) (pay₁ + pay₂) ≤
      topUpCents a b pay₁ + topUpCents c d pay₂ := by
  have h₁ := topUpCents_suffices a b pay₁
  have h₂ := topUpCents_suffices c d pay₂
  rw [topUpCents_iff]
  simp only [meetsMinimum, decide_eq_true_eq] at h₁ h₂ ⊢
  unfold minimum60 at h₁ h₂ ⊢
  omega

/-- One hour on each side of the change. The sum of separate top-ups
exceeds the top-up for this single period by HK$2.10. -/
theorem partition_strict_example :
    topUpCents 60 60 8520 = 0 ∧
    topUpCents 60 0 4000 + topUpCents 0 60 4520 = 210 := by decide

/-- Labour Department, 2026 Concise Guide, Example 3, scenarios (1)–(4).
https://www.labour.gov.hk/common/public/pdf/smw/Concise_Guide_2026_Eng.pdf -/
theorem labour_department_example_3 :
    minimum60 0 14040 = 60 * 1008540 ∧
    [1100000, 990000, 953330, 858000].map (topUpCents 0 14040) =
      [0, 18540, 55210, 150540] := by decide

example : meetsMinimum 30 30 4260 = true := by decide
example : meetsMinimum 30 30 4259 = false := by decide
example : shortfall60 0 1 71 = 50 := by decide
example : topUpCents 0 1 71 = 1 := by decide
example : meetsMinimum 0 1 72 = true := by decide

end HKLaw.Wages
