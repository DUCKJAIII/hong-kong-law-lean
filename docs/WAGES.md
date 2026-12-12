# Minimum Wage Ordinance · 《最低工資條例》

**One wage period, two hourly rates.** Suppose a covered employee has 30
minutes of work on 30 April 2026 and 30 on 1 May 2026, with no other work in
the period. The ordinary minimum for the period is **HK$42.60**. The first
half-hour contributes HK$21.05 and the second HK$21.55. Applying the new rate
to the entire hour would overstate the floor by HK$0.50.

[Lean source](../HKLaw/Wages.lean) ·
[Cap. 608 on Hong Kong e-Legislation](https://www.elegislation.gov.hk/hk/cap608)

```lean
import HKLaw.Wages
open HKLaw.Wages

#eval meetsMinimum 30 30 4260   -- true
#eval meetsMinimum 30 30 4259   -- false
#eval topUpCents 30 30 4259     -- 1
#eval topUpCents 0 14040 990000 -- 18540
```

## What the inputs mean

The functions take **whole minutes at each rate**, then **countable wages
payable in HK cents** for the same period, before the additional remuneration
under s. 10. `minimum60` only needs the two time inputs.

| Input | Time of work | Ordinary hourly rate |
| --- | --- | ---: |
| `oldMinutes` | 1 May 2025 to 30 April 2026 inclusive | HK$42.10 |
| `newMinutes` | From 1 May 2026 while this rate applies | HK$43.10 |

Sections 8, 9(1)(d) and 18(2) apply the relevant rate to each part of the
work and assess the wage period as a whole. See the [enacted text, pp. A527,
A529 and A537](https://www.legco.gov.hk/yr09-10/english/ord/ord015-10-e.pdf#page=8),
Schedule 3 of the consolidated Ordinance, and the Labour Department's
[2026 reference guidelines, introduction and Appendix 1](https://www.labour.gov.hk/common/public/pdf/smw/SMW_Reference_Guidelines_2026_eng.pdf).
The Department's [calculator](https://www.labour.gov.hk/eng/erb/smw_cal/smw_cal.html)
also identifies the two rate intervals and the split at 1 May.

The caller determines the following facts.

* **Coverage and rate.** Assume a covered employee at the ordinary rate.
  Section 7 contains exclusions, including certain domestic and student
  arrangements. The special assessment and trial provisions under s. 9 and
  Schedule 2 are outside this model. The continuous-contract hours test in
  [Cap. 57](EMPLOYMENT.md) is not a prerequisite here. See the Labour
  Department's [coverage summary](https://www.labour.gov.hk/common/public/pdf/smw/Concise_Guide_2026_Eng.pdf#page=2).
* **Work and period.** Establish hours worked under s. 4 and one wage period
  under s. 5. Use only durations exactly representable in whole minutes.
  The law includes [parts of an hour](https://www.labour.gov.hk/eng/faq/smw_hours_worked.htm).
  Neither the interface nor the examples establish a time-rounding rule.
* **Countable wages.** Apply s. 6 before calling the functions.
  [The Department explains](https://www.labour.gov.hk/eng/faq/smw_wage_items.htm)
  why gross pay can include amounts excluded from this test. Classification
  of rest days, breaks, deductions, commission and arrears remains external.
  The model accepts only nonnegative amounts expressible in whole HK cents.

## Exact amounts and whole cents

An hour has 60 minutes. Multiplying a number of minutes by a rate in cents
per hour gives an integer numerator with denominator 60. Functions ending
in `60` return that numerator, in **sixtieths of one HK cent**.

| Function | Calculation |
| --- | --- |
| `minimum60` | `4210 × oldMinutes + 4310 × newMinutes` |
| `meetsMinimum` | Test whether `60 × countableCents` reaches that floor |
| `shortfall60` | Subtract `60 × countableCents` from the floor, stopping at zero |
| `topUpCents` | Divide the exact shortfall by 60, rounding up to a whole cent |

`exact_supplement` shows that adding the s. 10(1) difference brings wages
up to the floor, leaving higher wages unchanged. `topUpCents_iff` proves
that a whole-cent addition suffices exactly when it reaches the returned
amount. `topUpCents_bounds` bounds the excess at less than one cent.
Choosing whole-cent additions is a model convention. The statutory difference
is represented separately.

For one minute at HK$43.10 and 71 cents in countable wages, the exact
shortfall is 50/60 of a cent. One additional cent is the smallest whole-cent
amount covering that difference. There is no floating-point calculation.

## Why the wage period matters

Take one hour at each rate within one period. Allocate HK$40.00 to the
first hour and HK$45.20 to the second. The two hours together reach the
HK$85.20 floor. Testing each hour separately would produce an extra HK$2.10
on the first hour. `topUpCents_partition` proves the general inequality and
`partition_strict_example` checks these amounts. This comparison applies to
parts of **one** wage period. Each distinct wage period needs its own test.
See [Labour Department, basic principles, question 2](https://www.labour.gov.hk/eng/faq/smw_basic_principles.htm).

## Regression test against a published example

The Labour Department's 2026 concise guide, Example 3
([English](https://www.labour.gov.hk/common/public/pdf/smw/Concise_Guide_2026_Eng.pdf#page=2)
· [繁體中文](https://www.labour.gov.hk/common/public/pdf/smw/Concise_Guide_2026_TC.pdf#page=2)),
uses 234 hours at HK$43.10. The four scenarios vary the treatment of meal
breaks and rest days. `labour_department_example_3` checks the resulting
HK$10,085.40 floor and all four supplements using the guide's displayed
countable amounts as inputs.

| Scenario | Countable wages | Additional remuneration |
| --- | ---: | ---: |
| 1 | HK$11,000.00 | HK$0.00 |
| 2 | HK$9,900.00 | HK$185.40 |
| 3 | HK$9,533.30 | HK$552.10 |
| 4 | HK$8,580.00 | HK$1,505.40 |

Passing this arithmetic test alone does not establish payment, contractual
compliance or whether other statutory entitlements have been satisfied.
