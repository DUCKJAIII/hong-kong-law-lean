# Employment Ordinance · 《僱傭條例》

**Why does the order of four weeks matter?** With a new employer, weekly hours
of **18, 17, 17, 16** pass the revised hours test. Reversing those weeks fails
it. Both totals are 68. The alternative test looks **back** three weeks, so
the final week can use it and the first week cannot.

[Lean source](../HKLaw/Employment.lean) ·
[Cap. 57 on Hong Kong e-Legislation](https://www.elegislation.gov.hk/hk/cap57)

The module separates three calculations. The first takes **credited minutes**.
The others assume a continuous contract and take **completed qualifying years
or months**. A four-week example cannot supply those longer periods. The proofs
describe these calculations under the stated assumptions. A real case needs
the applicable text, evidence and legal interpretation.

```lean
import HKLaw.Employment
open HKLaw.Employment

#eval firstFourPass 1080 1020 1020 960   -- true
#eval firstFourPass 960 1020 1020 1080   -- false
#eval annualLeaveDays 6                  -- 11
#eval minimumBlock (annualLeaveDays 6) true  -- 7
#eval sickDaysUnused 13                  -- 28
#eval ((unusedSickBalance 16).deduct 4).map (fun b => (b.first, b.second))
-- some (32, 4)
```

## 1. Weekly hours · 連續性合約

**First Schedule, paragraphs 2, 2A and 7.** A week runs Sunday through
Saturday. The [Employment (Amendment) Ordinance 2025, ss. 1 and 3](https://www.legco.gov.hk/yr2025/english/ord/2025ord027-e.pdf)
commenced on **28 December 2025**. Paragraph 2A(2) keeps the earlier test
for the first three weeks after that date. The Labour Department confirms
the [transition and treatment of periods spanning it](https://www.labour.gov.hk/common/public/lrd/Frequently_asked_questions_with_answers_EAO2025_en.pdf)
in answers 2 and 3.

| Week beginning | `regimeAt` input | Condition in `countsWeek` |
| --- | ---: | --- |
| Before 28 Dec 2025, under the previous rule | Negative | At least 1,080 minutes |
| 28 Dec 2025, 4 Jan or 11 Jan 2026 | 0, 1 or 2 | At least 1,080 minutes |
| From 18 Jan 2026 under the revised rule | 3 or greater | At least 1,020 minutes, or the four-week alternative |

`regimeAt` takes a signed week offset from 28 December 2025. It does not parse
dates. Under the revised rule, pass `some n` when the employee was with this
employer for the three immediately preceding weeks and those weeks contributed
`n` minutes. This allows the current week to count when the sum reaches 4,080.
Use `none` if the prior employment period did not exist. If the facts are
unknown, the model lacks the evidence it needs. See the Labour Department's
examples in [English](https://www.labour.gov.hk/eng/labour/Continuous_Contract_EduTool.htm)
and [繁體中文](https://www.labour.gov.hk/tc/labour/Continuous_Contract_EduTool.htm).

`firstFourPass` assumes four complete initial weeks with one employer, all
under the revised rule. `firstFourPass_iff` proves that the first three weeks
must each reach 1,020 minutes and all four must total at least 4,080 minutes.
If week four itself reaches 1,020, the total follows automatically. Otherwise
the total decides week four. With 3,120 minutes in weeks one to three,
`fourth_week_iff` gives **960** as the exact cutoff. The source also tests 959.

**Input boundary.** The caller must determine credited time under paragraphs
3–6, including the treatment of absences and multiple contracts. Use exact
whole minutes. The model does not round shorter periods or decide the effect of
strikes, lock-outs, transfers, incomplete weeks or disputed employment status.
The first three weeks of an ongoing employee's chosen reporting window may
have prior history. Use `countsWeek` with that history in such a case.

## 2. Annual leave · 有薪年假

**Section 41AA(1)–(2) and Table.** Use ordinary anniversary leave years ending
in 1994 or later. `annualLeaveDays y` gives the statutory days for year `y`
alone. The table comes from [Annex B, pp. 21–24 of the LegCo brief](https://www.legco.gov.hk/yr2022/english/brief/ldlrd1211302c_20220302-e.pdf#page=37).
The Labour Department also lists the bands in
[English](https://www.labour.gov.hk/eng/faq/cap57i_whole.htm) and
[繁體中文](https://www.labour.gov.hk/tc/faq/cap57i_whole.htm), answers 1–3.

| Completed year | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9+ |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Statutory days | 7 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 |
| Minimum consecutive days if splitting requested | 4 | 4 | 5 | 6 | 7 | 7 | 7 | 7 | 7 |

For positive years, add one day for each year past the second, up to 14.
Lean's natural-number subtraction stops at zero. `annualLeaveDays_mono` proves
that the result never falls, and `annualLeaveDays_max_iff` locates the cap at
year nine. An input of zero records no completed-year award. Termination can
raise separate questions about pro-rata pay under s. 41D.

**Section 41AA(5)(b)–(c).** Without an employee request to split, the ordinary
rule requires a single block. On request, at most three days can be outside
the consecutive block for an award of ten days or fewer. For a larger award
the block must contain at least seven days. `minimumBlock_split` shows both
branches reduce to the smaller of seven and the award minus three.

This calculation assumes the full award will be taken as leave. It omits
timing and notice, holidays, incapacity, overdue leave, shutdowns under
s. 41AA(9), common leave years under s. 41AB, payment in lieu and contractual
extras. The block length alone cannot establish that a proposed schedule complies.

## 3. Paid sickness days · 有薪病假

**Sections 33(2) and 37(1A)–(1B).** For modern service starting from zero with
intact records, credit two days per completed month for months 1–12, then
four days per completed month. The balance cannot exceed 120 days. See
[Annex B, pp. 10 and 20–21](https://www.legco.gov.hk/yr2022/english/brief/ldlrd1211302c_20220302-e.pdf)
and the Labour Department's answers 1–2 in
[English](https://www.labour.gov.hk/eng/faq/cap57g_whole.htm) and
[繁體中文](https://www.labour.gov.hk/tc/faq/cap57g_whole.htm).

With no debits, `sickDaysUnused m` computes
`min(120, 2 × min(m, 12) + 4 × max(m − 12, 0))`.
At month 12 the employee has 24 days. Another 24 months add 96 days.
`sickDaysUnused_max_iff` proves the cap is reached exactly from month 36.

`SickBalance` stores both categories with proofs of their 36- and 84-day
limits. Credits fill category 1 first. Deductions for one consecutive spell
use category 1 first. `unusedSickBalance_total` proves by induction that
posting each month into these categories gives the same total as the formula.

| Separate examples from month 16 | Category 1 | Category 2 | Total |
| --- | ---: | ---: | ---: |
| Starting balance with no days used | 36 | 4 | 40 |
| Debit 4 paid days | 32 | 4 | 36 |
| Debit 38 paid days | 0 | 2 | 2 |

`deduct` takes days already established as payable. A proposed debit of
41 days against this balance returns `none`, signalling an inconsistent
ledger entry. An absence of 41 days could still involve some payable days.
`deduct_exact` proves conservation for every successful debit. After a debit,
post subsequent credits in date order because the cap applies at each step.

The ledger leaves eligibility, medical evidence, special absences, allowance
amounts, the historic transition in s. 33(2A) and missing records under
s. 37(3) to separate analysis. The linked 2022 brief reproduces historical
text. For a dated case consult the applicable version on Hong Kong e-Legislation.
