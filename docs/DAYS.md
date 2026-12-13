# Counting days in Hong Kong · 香港法例中的時間計算

[Days.lean](../HKLaw/Days.lean) computes **forward day offsets** from evidence about each calendar day. Its two starting points matter. For a period of days after an event, the next day is day 1. For something directed or allowed on a specified day, begin on that day and measure any extension from zero.

按事件起計的期限不包括事件當日，其翌日為第一日。指定某日辦理的事項則由該指定日期開始查看，當日可辦理的結果為零日。兩種算法使用相同的日曆資料，起點不同。

## A Saturday after a Friday event · 星期五發生的事件

Assume a qualifying event on Friday 16 October 2026, a one-day allowance, no relevant weather warnings and no additional office closures. The [published 2026 holidays](https://www.info.gov.hk/gia/general/202505/16/P2025051300353p.htm) include Sunday 18 October and Monday 19 October, the substitute holiday for Chung Yeung. Saturday 17 October is a court-office closure day. Under the ordinary rule Saturday alone does not exclude that date.

| Question | Ordinary | Court office |
| --- | --- | --- |
| Within one day of the Friday event | Saturday 17 Oct, offset 1 | Tuesday 20 Oct, offset 4 |
| Directed or allowed on Saturday 17 Oct | Same Saturday, offset 0 | Tuesday 20 Oct, offset 3 |

假設沒有相關天氣警告或額外關閉日，按[二○二六年公眾假期公告](https://www.info.gov.hk/gia/general/202505/16/P2025051300354p.htm)，十月十八日是星期日，十九日是重陽節翌日。星期六是法院辦事處的關閉日。由十六日發生的事件起計一日，在法院辦事處辦理的結果為二十日，相距四日。若指定十七日辦理，同樣順延至二十日，但只相距三日。

```lean
import HKLaw.Days
open HKLaw.Days

#eval deadline .ordinary 1 octoberExample       -- some 1
#eval deadline .courtOffice 1 octoberExample    -- some 4
#eval specifiedDay .courtOffice octoberExample  -- some 3

def scope : Scope :=
  { coveredSource := some true, contraryIntention := some false,
    directedOrAllowed := some true, venue := some .courtOffice }

#eval guarded scope (.withinDays 1) (octoberExample.map some)  -- some 4
#eval guarded scope (.withinDays 1) [none, some {}]           -- none
#eval guarded { scope with contraryIntention := none } (.withinDays 1)
  (octoberExample.map some)                                    -- none
```

## Which computation applies?

The [Interpretation and General Clauses Ordinance, Cap. 1](https://www.elegislation.gov.hk/hk/cap1!en) and [《釋義及通則條例》](https://www.elegislation.gov.hk/hk/cap1!zh-Hant-HK) are the primary sources. The checks use both XML editions dated **31 July 2026**, nodes `s2_1`, `s3` and `s71`, in the [7 December release index](../data/editions_20261207.tsv). The Judiciary [announced commencement on 3 January 2017](https://www.info.gov.hk/gia/general/201610/21/P2016102000464.htm) of the 2016 court-office changes.

- **Section 2(1)** covers Cap. 1, other Ordinances in force and instruments made or issued under them, subject to contrary intention in Cap. 1 or the context of the other law or instrument. Confirm the governing version, applicable directions, meaning of the period, venue and any special rules first. The presence of a number followed by “days” cannot establish these facts.
- **Section 71(1)(a)** leaves the event, act or thing itself out of a period of days measured from it. The caller omits that day from the sequence for `deadline`. The court-office provisions retain this rule.
- **Sections 71(1)(b)–(d) and (1A)** supply two sets of exclusions. The court-office rules replace paragraphs (b)–(d) for acts or proceedings at a qualifying court office. The threshold is tested once against the original allowance.

| Venue | Excluded day | Short period for an act or proceeding |
| --- | --- | --- |
| Ordinary | Public holiday, gale warning day or black rainstorm warning day | Up to and including 6 days |
| Court office | Any ordinary exclusion, Saturday or another day that particular office is closed | Up to and including 7 days |

For a short period, skip every excluded day. For a longer period count the interior calendar days and move an excluded endpoint to the first following day outside the exclusions. Multiple flags on one date still remove only one day. For a specified day, `specifiedDay` finds the initial date or the next qualifying date. It does not imply that an earlier act counts as timely.

第2(1)條須先考慮有否相反用意。第71(1A)條適用於在法院辦事處作出作為或辦理程序的情況，取代第71(1)(b)至(d)條。一般情況下，六日或以下的期限不計公眾假日、烈風警告日及黑色暴雨警告日。法院辦事處的門檻是七日或以下，並須剔除星期六和該辦事處其他關閉日。較長期限只在最後一日遇到相應情況時順延。多個原因重疊的日子只計一次。

## Supplying the evidence

* `holiday` follows Cap. 1 s. 3 and the [General Holidays Ordinance, Cap. 149, ss. 3, 6 and Schedule](https://www.elegislation.gov.hk/hk/cap149!en). Include Sundays, substitutions and additions under the governing calendar. The model has no separate Sunday flag. Check the relevant year's calendar.
* `gale` and `blackRain` apply even for a warning in force for only part of a day, under s. 71(2). For gale warnings see [Cap. 62, ss. 2 and 5(1)(a)(i)](https://www.elegislation.gov.hk/hk/cap62!en) for the prescribed No. 8 directional, 9 and 10 signals. Black rain means the Observatory's prescribed Black warning. Supply the actual warning history.
* `courtOffice` is confined by s. 71(2) to an office or registry of the Court of Final Appeal, Court of Appeal, Court of First Instance, Competition Tribunal, District Court, Magistrates' Court, Lands Tribunal, Labour Tribunal, Small Claims Tribunal, Obscene Articles Tribunal or Coroner's Court. Check where the particular step must be taken. A dispute being in court is insufficient. `closed` concerns that office specifically.
* One list entry represents one consecutive Hong Kong calendar day. `{}` is affirmative evidence of an ordinary clear day. In `guarded`, use `none` for a gap. Only the known prefix can support a result. An unresolved scope assumption, a contrary intention, a zero allowance, or too few days also give `none`. The low-level `deadline` and `specifiedDay` functions assume scope and complete day records.

The proofs include `deadlineBounds` and `deadlineEndsClear` for every returned offset. `shortExclusion` and `longInterior` show how the same first day can matter differently. `sixSevenEight` gives concrete boundary checks. The model leaves service and deemed service, months, clear days, reverse counting, opening hours, electronic filing rules, judicial extensions and actual compliance to separate analysis.

資料不全時，請用 `guarded` 及 `none` 表示未知。空記錄 `{}` 是確認各項標記均為否。結果只反映已提供的資料，實際送達日期、特別時限、電子提交規則和法庭命令仍須另外核實。
