import Std

/-!
# Employment Ordinance (Cap. 57) · 《僱傭條例》

Selected calculations with separate premises. Passing a weekly hours test alone
does not establish continuous employment or entitlement to any particular benefit.
See `docs/EMPLOYMENT.md` for the inputs, exclusions, dates and worked examples.

* Consolidated text: https://www.elegislation.gov.hk/hk/cap57
* First Schedule, para. 2A: https://www.legco.gov.hk/yr2025/english/ord/2025ord027-e.pdf
* Sections 33, 37, 41AA and Table, reproduced in the 2022 LegCo brief:
  https://www.legco.gov.hk/yr2022/english/brief/ldlrd1211302c_20220302-e.pdf
-/

namespace HKLaw.Employment

/-! ## First Schedule, paras. 2 and 2A · 連續性合約

https://www.labour.gov.hk/eng/labour/Continuous_Contract_EduTool.htm
Use only complete Sunday–Saturday weeks and already credited time expressed
exactly in minutes. Legal treatment of absences and transfers is an input.
-/

inductive Regime where
  | legacy
  | revised
  deriving Repr, DecidableEq

/-- Week 0 began on 28 December 2025. The first three weeks after commencement
kept the previous test. Week 3 began on 18 January 2026. -/
def regimeAt (weeksFromCommencement : Int) : Regime :=
  if weeksFromCommencement < 3 then .legacy else .revised

/-- The hours test for one week. `some n` certifies employment by this employer
through the immediately preceding three weeks with n credited minutes in total.
`none` means that period of employment did not exist. -/
def countsWeek (regime : Regime) (minutes : Nat) (previousThree : Option Nat) : Bool :=
  match regime, previousThree with
  | .legacy, _ => decide (1080 ≤ minutes)
  | .revised, none => decide (1020 ≤ minutes)
  | .revised, some prior => decide (1020 ≤ minutes ∨ 4080 ≤ prior + minutes)

theorem legacy_implies_revised (minutes : Nat) (prior : Option Nat)
    (h : countsWeek .legacy minutes prior = true) :
    countsWeek .revised minutes prior = true := by
  cases prior <;> simp [countsWeek] at * <;> omega

theorem short_week_iff {minutes : Nat} (short : minutes < 1020) (prior : Option Nat) :
    countsWeek .revised minutes prior = true ↔
      ∃ n, prior = some n ∧ 4080 ≤ n + minutes := by
  cases prior <;> simp [countsWeek, Nat.not_le.mpr short]

/-- Initial four complete weeks of a new job, all on the revised rule. -/
def firstFourPass (a b c d : Nat) : Bool :=
  countsWeek .revised a none && countsWeek .revised b none &&
  countsWeek .revised c none && countsWeek .revised d (some (a + b + c))

/-- A 68-hour total is necessary. It suffices only with the three initial floors. -/
theorem firstFourPass_iff (a b c d : Nat) :
    firstFourPass a b c d = true ↔
      1020 ≤ a ∧ 1020 ≤ b ∧ 1020 ≤ c ∧ 4080 ≤ a + b + c + d := by
  simp [firstFourPass, countsWeek]
  omega

theorem firstFourPass_mono {a b c d a' b' c' d' : Nat}
    (ha : a ≤ a') (hb : b ≤ b') (hc : c ≤ c') (hd : d ≤ d')
    (h : firstFourPass a b c d = true) : firstFourPass a' b' c' d' = true := by
  rw [firstFourPass_iff] at h ⊢
  omega

/-- Exact fourth-week threshold when all three initial weeks have qualified. -/
theorem fourth_week_iff {a b c : Nat} (ha : 1020 ≤ a) (hb : 1020 ≤ b)
    (hc : 1020 ≤ c) (d : Nat) :
    firstFourPass a b c d = true ↔ 4080 - (a + b + c) ≤ d := by
  rw [firstFourPass_iff]
  omega

example : countsWeek (regimeAt 2) 1020 (some 3600) = false := by decide
example : countsWeek (regimeAt 3) 1020 none = true := by decide
example : firstFourPass 1080 1020 1020 960 = true := by decide
example : firstFourPass 1080 1020 1020 959 = false := by decide
example : firstFourPass 960 1020 1020 1080 = false := by decide

/-! ## Section 41AA · 有薪年假

https://www.labour.gov.hk/eng/faq/cap57i_whole.htm
Assume ordinary completed anniversary years under a continuous contract, the
1994-onward column of the Table and no shutdown or common leave year.
-/

/-- Full statutory days for the indicated year alone. Zero marks the absence
of a completed year, without addressing pro-rata pay on termination. -/
def annualLeaveDays (completedYears : Nat) : Nat :=
  if completedYears = 0 then 0 else min 14 (7 + (completedYears - 2))

theorem annualLeaveDays_bounds {y : Nat} (hy : 0 < y) :
    7 ≤ annualLeaveDays y ∧ annualLeaveDays y ≤ 14 := by
  unfold annualLeaveDays
  split <;> omega

theorem annualLeaveDays_mono {x y : Nat} (h : x ≤ y) :
    annualLeaveDays x ≤ annualLeaveDays y := by
  unfold annualLeaveDays
  split <;> split <;> omega

theorem annualLeaveDays_max_iff (y : Nat) : annualLeaveDays y = 14 ↔ 9 ≤ y := by
  unfold annualLeaveDays
  split <;> omega

theorem annualLeaveDays_exceeds_ten_iff (y : Nat) :
    10 < annualLeaveDays y ↔ 6 ≤ y := by
  unfold annualLeaveDays
  split <;> omega

/-- Section 41AA(5)(b)–(c). Consecutive days required within a full award
when all days are taken as leave, outside the subsection (9) exception. -/
def minimumBlock (days : Nat) (splitRequested : Bool) : Nat :=
  if splitRequested then
    if days ≤ 10 then days - 3 else 7
  else days

theorem minimumBlock_split (d : Nat) : minimumBlock d true = min 7 (d - 3) := by
  change (if d ≤ 10 then d - 3 else 7) = min 7 (d - 3)
  split <;> omega

theorem annualLeave_split_bounds {y : Nat} (hy : 0 < y) :
    4 ≤ minimumBlock (annualLeaveDays y) true ∧
    minimumBlock (annualLeaveDays y) true ≤ 7 := by
  rw [minimumBlock_split]
  have h := annualLeaveDays_bounds hy
  omega

example : (List.range 11).map annualLeaveDays = [0, 7, 7, 8, 9, 10, 11, 12, 13, 14, 14] :=
  by decide
example : minimumBlock 7 true = 4 := by decide
example : minimumBlock 10 true = 7 := by decide
example : minimumBlock 11 true = 7 := by decide
example : minimumBlock 11 false = 11 := by decide

/-! ## Sections 33(2), 37(1A) and 37(1B) · 有薪病假

https://www.labour.gov.hk/eng/faq/cap57g_whole.htm
Assume ordinary modern service under a continuous contract and intact records.
Classification of absence, proof, entitlement to payment and cash amounts
are outside this calculation. A deduction needs an already established number
of paid sickness days for one consecutive spell.
-/

/-- Credit at the end of the next completed month, before the balance cap. -/
def creditForMonth (monthsAlreadyCompleted : Nat) : Nat :=
  if monthsAlreadyCompleted < 12 then 2 else 4

/-- Closed form from a zero balance, assuming no paid sickness days were used. -/
def sickDaysUnused (completedMonths : Nat) : Nat :=
  min 120 (2 * min completedMonths 12 + 4 * (completedMonths - 12))

theorem sickDaysUnused_max_iff (m : Nat) : sickDaysUnused m = 120 ↔ 36 ≤ m := by
  unfold sickDaysUnused
  omega

theorem sickDaysUnused_succ (m : Nat) :
    sickDaysUnused (m + 1) = min 120 (sickDaysUnused m + creditForMonth m) := by
  unfold sickDaysUnused creditForMonth
  split <;> omega

/-- Statutory record categories, with the caps enforced at construction. -/
structure SickBalance where
  first : Nat
  second : Nat
  first_le : first ≤ 36
  second_le : second ≤ 84
  deriving Repr, DecidableEq

namespace SickBalance

def total (b : SickBalance) : Nat := b.first + b.second

theorem total_le (b : SickBalance) : b.total ≤ 120 :=
  Nat.add_le_add b.first_le b.second_le

/-- Top up category 1 first. Only its overflow is credited to category 2. -/
def addCredit (b : SickBalance) (days : Nat) : SickBalance where
  first := min 36 (b.first + days)
  second := min 84 (b.second + (b.first + days - 36))
  first_le := Nat.min_le_left _ _
  second_le := Nat.min_le_left _ _

theorem total_addCredit (b : SickBalance) (days : Nat) :
    (b.addCredit days).total = min 120 (b.total + days) := by
  have h := b.second_le
  simp only [total, addCredit]
  omega

/-- Reject a debit larger than the balance. Debit category 1 first, then 2. -/
def deduct (b : SickBalance) (paidDays : Nat) : Option SickBalance :=
  if paidDays ≤ b.total then
    some {
      first := b.first - paidDays
      second := b.second - (paidDays - b.first)
      first_le := Nat.le_trans (Nat.sub_le _ _) b.first_le
      second_le := Nat.le_trans (Nat.sub_le _ _) b.second_le
    }
  else none

theorem deduct_none_iff (b : SickBalance) (days : Nat) :
    b.deduct days = none ↔ b.total < days := by
  unfold deduct
  split <;> simp <;> omega

theorem deduct_exact {b after : SickBalance} {days : Nat}
    (h : b.deduct days = some after) :
    after.total + days = b.total ∧
    after.first = b.first - days ∧ after.second = b.second - (days - b.first) := by
  unfold deduct at h
  split at h
  · cases h
    refine ⟨?_, rfl, rfl⟩
    simp only [total] at *
    omega
  · contradiction

end SickBalance

/-- Monthly accumulation with no debits, starting from an empty record. -/
def unusedSickBalance : Nat → SickBalance
  | 0 => ⟨0, 0, by decide, by decide⟩
  | m + 1 => (unusedSickBalance m).addCredit (creditForMonth m)

/-- Monthly posting to both categories agrees with the closed form for all m. -/
theorem unusedSickBalance_total (m : Nat) :
    (unusedSickBalance m).total = sickDaysUnused m := by
  induction m with
  | zero => rfl
  | succ m ih =>
    rw [unusedSickBalance, SickBalance.total_addCredit, ih, sickDaysUnused_succ]

example : [0, 1, 12, 13, 35, 36, 37].map sickDaysUnused = [0, 2, 24, 28, 116, 120, 120] :=
  by decide
example : (unusedSickBalance 16).deduct 4 = some ⟨32, 4, by decide, by decide⟩ := by decide
example : (unusedSickBalance 16).deduct 38 = some ⟨0, 2, by decide, by decide⟩ := by decide
example : (unusedSickBalance 16).deduct 41 = none := by decide

end HKLaw.Employment
