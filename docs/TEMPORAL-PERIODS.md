# When does one working day end? · 一個工作日到何時？

[Paired evidence](../data/temporal_periods_20261207.tsv) · [Results](../results/temporal-periods.json) · [Lean functions](../HKLaw/TemporalPeriods.lean) · [Source instances](../HKLaw/TemporalPeriodsData.lean) · [Calendar tests](../tests/Checks.lean)

**Even within the same Ordinance the answer can change.** In the Construction Industry Security of Payment Ordinance (Cap. 652), [s. 22(1)](https://www.elegislation.gov.hk/hk/cap652/s22) defines a working day for Part 3. It excludes Saturdays. The definition in [s. 58](https://www.elegislation.gov.hk/hk/cap652/s58) for Part 4 omits that exclusion. Both exclude general holidays and specified warning days.

Assume a relevant Friday event on 11 December 2026. Supply observations for an ordinary Saturday without weather warnings, Sunday as a general holiday and a clear Monday. Under the reviewed Part 3 calculation for [s. 30(2)](https://www.elegislation.gov.hk/hk/cap652/s30), Monday is the first qualifying day. In a test of the Part 4 **definition alone**, Saturday qualifies. The nearby [s. 59(5)(e)](https://www.elegislation.gov.hk/hk/cap652/s59) expression itself uses **five** working days. The model rejects a Part 4 review supplied to the Part 3 example.

《建造業付款保障條例》第 3 部與第 4 部各自界定「工作日」。假設星期六並非公眾假期，亦無有關天氣警告，第 3 部排除該日，第 4 部的定義則沒有這項排除。第 30(2) 條的例子要數一個工作日，第 59(5)(e) 條的用語則是五個工作日。兩種定義及兩段期限須分開處理。欠缺日曆證據時，計算保留結果。

## What was checked · 核對範圍

In the 7 December 2026 release, the [extractor](../scripts/temporal_periods.py) pairs 2,785 blocks in 2,122 main sections across 585 chapter identifiers. Each row retains the chapter, version, Part, printed path, XML identifier, block, both sets of operands and fingerprints. A local day definition, where used, contributes to each fingerprint. The [section ledger](COVERAGE.md) checks membership and holds back sections with caution notes.

| Reading | Rows | Further evidence |
| --- | ---: | --- |
| Both periods use an after-event calculation | 2,397 | Identify the same trigger, scope and applicable rules. |
| Start needs review | 370 | Confirm whether the event day is excluded before using a calculation. |
| Posting and inclusive ordinal | 5 | Confirm the specified method of delivery and legal basis. |
| Different constructions held back | 13 | Read the whole clause. No deadline is returned. |

On the English side there are 1,673 day, 885 month, 67 week, 82 business-day and 78 working-day expressions. Of the last 160, 85 have a candidate local dictionary entry. **75 lack a supported definition.** None of the 2,785 rows supplies an unconditional legal deadline. Some are expiry dates, deemed events or terms of a notice. Counts overlap with [other studies](NORMS.md).

* At [Cap. 159M r. 8A(6)](https://www.elegislation.gov.hk/hk/cap159M/s8A), two days after dispatch corresponds to the third day with dispatch day counted as one. With the assumptions confirmed, sending on 28 February 2024 gives 1 March 2024. The model keeps the deemed receipt date separate from any subsequent time limit.
* At [Cap. 20 s. 8](https://www.elegislation.gov.hk/hk/cap20/s8), both languages refer to a period and its expiry. The restricted syntax matches different parts of that expression. At [Cap. 49 s. 5(1)(f)](https://www.elegislation.gov.hk/hk/cap49/s5), the exception and the expiry appear in different order. Both are held back.
* [Cap. 1 ss. 3 and 71](https://www.elegislation.gov.hk/hk/cap1/s71) supply the general calendar context. The corresponding-date function shifts the original month once and needs express confirmation for a missing date. Compare the contractual wording in [Far East Drug (BVI) Co Ltd v First Pacific Co Ltd, FACV 20/2005](https://vlex.hk/vid/far-east-drug-bvi-862563695). Its particular contractual cutoff cannot be assigned to another provision. Check contrary intention and the applicable [short-period and venue rules](DAYS.md).
* [Cap. 57 s. 6(4)](https://www.elegislation.gov.hk/hk/cap57/s6) separately defines the month starting with the day of notice or commencement of employment. Usually its last day is the day before the following corresponding date. A missing corresponding date or start on the last day of the month invokes a month-end rule. Other sections need their own basis.

第 159M 章第 8A(6) 條的「兩日後」和「當天起計的第 3 天」可以同日。第 57 章第 6(4) 條則另訂「月」的算法。2023 年 2 月 28 日是該月最後一日，按該款的特定定義，計至 3 月 31 日。單純推算下月同一日會得 3 月 28 日。這些例子不判斷個案是否已有效送達或有權終止合約。

```lean
import HKLaw.TemporalPeriodsData
open HKLaw.TemporalPeriods HKLaw.TemporalPeriods.Snapshot
#eval calendarEnd 20230228 1         -- some 20230328
#eval employmentMonth 20230228        -- some 20230331
#eval calendarEnd 20240131 1          -- none until the fallback is confirmed
#eval calendarEnd 20240131 2          -- some 20240331
#eval qualifies cap652_s30_2.profile { saturday := true }    -- some false
#eval qualifies cap652_s59_5_e.profile { saturday := true }  -- some true
```

## Reproduce · 重跑

```sh
python3 scripts/temporal_periods.py --check
python3 -m unittest discover -s tests -p test_temporal_periods.py
lake build HKLaw.TemporalPeriodsData
python3 scripts/temporal_periods.py --from .cache/hkel/all/a06088fd2679d2bf48262ac6 --check
```

The Lean proof `Snapshot.checked` checks row validity, dictionary choice and route from the recorded operands. Python performs extraction and alignment. The direct-block grammar omits many phrases and times of day. Calendar inputs are explicit. A missing observation, invalid Gregorian date, wrong Saturday flag or gap before the answer stops the calculation. Always verify commencement, amendments, special provisions, extensions, interpretation and facts.
