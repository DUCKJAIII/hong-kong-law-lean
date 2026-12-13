# Which day applies? · 哪一天才適用？

[Cap. 59AH](https://www.elegislation.gov.hk/hk/cap59AH!en) · [第 59AH 章](https://www.elegislation.gov.hk/hk/cap59AH!zh-Hant-HK) gives three different pieces of information.

| What the date describes | Date |
|---|---|
| Commencement recorded for the notice itself · 公告本身的生效日期 | 9 March 2001 |
| Day appointed for Cap. 59 s. 6BA(5), (7) and (8) · 為該三款指定的日期 | **1 May 2001** |
| Version of the notice in this XML release · 本次公告文本的版本日期 | 28 January 2021 |

[Section 6BA(17)](https://www.elegislation.gov.hk/hk/cap59!en) supplies the power. The three target subsections include the appointed day. The [LegCo legal report on L.N. 65 of 2001, p. 3](https://www.legco.gov.hk/yr00-01/english/hc/papers/ls-73.pdf#page=3) confirms the date and scope. A supplied date of 30 April fails this timing test. A date of 1 May meets it. A request under subsection (6) returns unknown. The model leaves employment, certification, transitional periods, exemptions and the content of the duties to separate tests.

第 59 章第 6BA(17) 條授權指定日期。[第 (5)、(7) 及 (8) 款](https://www.elegislation.gov.hk/hk/cap59!zh-Hant-HK)的日期條件自 2001 年 5 月 1 日起符合。公告本身在 3 月 9 日生效。兩者不能互換。模型只判斷日期條件，仍須核實適用的版本、對象、其他條件和例外。

## What is counted · 統計單位

The [7 December 2026 release](../data/release_20261207.json) gives 2,277 eligible pairs of Ordinances and subsidiary legislation. [The ledger](../data/appointed_days_20261207.tsv) has 2,735 rows. The following counts overlap by chapter.

| Evidence | Rows | Meaning |
|---|---:|---|
| Chapter headings | 2,277 | 2,222 paired dates, five English-only entries, 50 without a date in the accepted layouts |
| Appointing notices | 25 | Nine notices, split by target and waste class or statutory purpose |
| Other clauses | 83 | 47 chapters with specified, deemed, contingent or limiting days |
| Local comparisons | 350 | 155 chapters with an aligned marker, day and comparison at the same address |

The **108** notice and clause rows cover **78 source locations in 56 chapters**. In 62 rows both languages specify a date. This can be a starting point for another calculation or a date subject to an override. The other 46 need a separate publication, appointment, proclamation, linked event or expiry date. The **350** local comparisons comprise 218 before, 55 after, 75 on or after and two on or before. The [counts](../results/appointed-days.json) concern distinct timing questions. Do not add them to counts of laws or independent legal duties.

## How Lean answers

```lean
import HKLaw.AppointedDaysData
open HKLaw.AppointedDays HKLaw.AppointedDays.Snapshot

-- Hypothetical evidence for this question alone.
def assumptions : Review := ⟨some true, some true, some true, some true, some true⟩
#eval cap59AH_heading.date               -- some 20010309
#eval industrial 5 assumptions 20010430 -- some false
#eval industrial 5 assumptions 20010501 -- some true
#eval industrial 6 assumptions 20010501 -- none
#eval industrial 8 {} 20010501          -- none
#eval cap658_P2.boundary                 -- none
#eval cap658_P2.boundary .unchanged      -- some 20270301, conditional
#eval (byTarget "354" "s16").map (fun r => (r.issuer, r.target.limit, r.anchor))
```

[`Rule.assess`](../HKLaw/AppointedDays.lean) requires matching target chapter, version, provision and limit. The caller must confirm applicable versions, actual provision and purpose, authority and publication, conditions and exceptions, and review of other changes. Missing or negative confirmation returns `none`. The hypothetical assumptions above establish no historical facts. The lower-level `boundary` works out a date from a row and typed inputs. It performs no case review. `Header.date` is a separate observation. No rule falls back to it.

- `some true` means the **particular date test** succeeds. For commencement this means the date has been reached. For a cessation it means the cessation boundary has been reached. For a marked comparison it means that the event falls on the specified side of the date.
- `some false` means that test fails. `none` leaves it unresolved. The input is a local Gregorian civil date in YYYYMMDD form. Exact midnight and an unqualified “after commencement” on the same date are unresolved at day precision. An express end-of-day expiry passes only on a later day.
- [Cap. 1 ss. 2(1), 20 and 28](https://www.elegislation.gov.hk/hk/cap1!en) · [《釋義及通則條例》](https://www.elegislation.gov.hk/hk/cap1!zh-Hant-HK) inform `startDay`. Subject to contrary intention, an Ordinance or subsidiary legislation ordinarily starts at the beginning of its Gazette publication day or the other day provided for. Only a confirmed publication default selects the first route. The [Department of Justice drafting guide](https://www.doj.gov.hk/en/publications/pdf/drafting_book_2012_e.pdf#page=276) gives the provisions in context.
- Sections 20(3) and 28(5) allow different notified commencement or repeal days by provision. Section 20(3) also expressly addresses different purposes of the same provision. Section 28(4) permits the maker to provide for a date fixed by the maker or a designated person. `expressSplit` describes the general statutory language alone. `uniqueDay` requires a single matching entry for the effect and scope. `phase` places a date relative to a reviewed start and repeal. Earlier effects, accrued rights and proceedings may survive under ss. 23–25. No answer establishes present enforceability.

## Where scope changes the answer

**Waste.** [Cap. 354 s. 38](https://www.elegislation.gov.hk/hk/cap354!en) distinguishes commencement from application of the specified restrictions in ss. 11, 16 and 17. [Cap. 354C s. 5](https://www.elegislation.gov.hk/hk/cap354C!en) separately governs application of that Regulation to chemical waste. Matching the waste and the exact prohibition or provision is a prerequisite. An input meeting one date does not resolve concurrent or superseding appointments.

| Notice | Date and exact scope represented |
|---|---|
| [354E](https://www.elegislation.gov.hk/hk/cap354E!en) | 18 Nov 1992. Sections 11 and 16 cover the three listed chemical waste descriptions. Section 17 has only the asbestos and PCB descriptions. The third descriptor concerns chromium-bearing solid tannery waste. Check the two formulations of that descriptor before applying it. |
| [354F](https://www.elegislation.gov.hk/hk/cap354F!en) | 3 May 1993. For the specified chemical waste, ss. 11 and 16 refer to Schedule Part A or B. Section 17 refers to Part A only. |
| [354G](https://www.elegislation.gov.hk/hk/cap354G!en) · [354H](https://www.elegislation.gov.hk/hk/cap354H!en) | Cap. 354C Parts II, VII and VIII for chemical waste from 18 May 1992. Section 4 and Parts III–VI under the three listed descriptions from 18 Nov 1992. |
| [354I](https://www.elegislation.gov.hk/hk/cap354I!en) | 3 May 1993. Cap. 354C s. 4 takes the notice's Schedule Part A. Parts III–VI take Part A or B. |
| [354Q](https://www.legco.gov.hk/yr10-11/english/subleg/negative/ln094-11-e.pdf) · [354R](https://www.legco.gov.hk/yr17-18/english/subleg/brief/2018ln031_032_036_brf.pdf#page=2) · [354W](https://www.legco.gov.hk/yr2022/english/brief/epcr915035_20221109-e.pdf#page=2) | Cap. 354 s. 16. Clinical waste from 1 Aug 2011. E-waste within Cap. 603 Schedule 6 column 2 items 1–8 from 31 Dec 2018. Container waste within Schedule 8 Part 2 column 3 item 1 from 1 May 2023. |

**Staggered provisions.** [Cap. 658 s. 1](https://www.elegislation.gov.hk/hk/cap658!en) separates the remainder on 1 March 2026 from Part 2 on 1 March 2027. The latter is subject to postponement by the Secretary for Housing by Gazette notice. The [Government's October 2026 reply](https://www.info.gov.hk/gia/general/202610/28/P2026102800349p.htm) describes the timetable. An unverified future outcome stays unknown. [Cap. 374Z s. 1](https://www.elegislation.gov.hk/hk/cap374Z!en) separates s. 4 and the parts of ss. 5–6 relating to it. [Cap. 646 s. 1(3)](https://www.elegislation.gov.hk/hk/cap646!en) uses publication only for the enumerated list, including s. 28 only in relation to Schedule s. 76. [Cap. 660 s. 1](https://www.elegislation.gov.hk/hk/cap660!en) reserves Part 3 except ss. 14 and 16, Part 4 and Schedule 2 for separate appointment.

**Different dates inside a chapter.** [Cap. 651 s. 1](https://www.elegislation.gov.hk/hk/cap651!en) leaves s. 73 linked to a specific change to the Dentists Registration Ordinance. The remaining power requires a Gazette appointment. Its heading records 1 January 2025. At s. 57(a) and (b) the marked dates used to test pre-existing instruments are both **31 July 2026**. See also the [Health Bureau](https://www.healthbureau.gov.hk/en/press_and_publications/otherinfo/241100_adlto/index.html). At [Cap. 622 s. 359(6)](https://www.elegislation.gov.hk/hk/cap622!en) the financial year must begin on or after **1 February 2019** for the specified amendments. These comparisons do not date the whole section.

**Deeming and qualifications.** [Cap. 89 ss. 3(5) and 12A](https://www.elegislation.gov.hk/hk/cap89!en) and [Cap. 99 s. 31A](https://www.elegislation.gov.hk/hk/cap99!en) attach retrospective dates to provisions as enacted by particular amendments. [Cap. 179C s. 1](https://www.elegislation.gov.hk/hk/cap179C!en) excludes proceedings begun before 3 July 1973. [Cap. 423 s. 1](https://www.elegislation.gov.hk/hk/cap423!en) separates financial-year application, publication and the deemed start of Part IV except s. 16(c). [Cap. 650 s. 1(2)](https://www.elegislation.gov.hk/hk/cap650!en) needs the separately established expiry of 18 months after the day of publication. The [announced commencement](https://www.info.gov.hk/gia/general/202601/20/P2026011900499p.htm) is not derived from a heading.

**Expiry and preservation.** [Cap. 599K s. 12](https://www.elegislation.gov.hk/hk/cap599K!en) and [L.N. 176 of 2022](https://www.legco.gov.hk/yr2022/english/subleg/negative/2022ln176-e.pdf) specify midnight on 23 December 2023. The three saving rows require separate review of the following limits.

- Section 2 only as it relates to the two branches below.
- Sections 8B(3)–(4), 9(2)–(3), 9A and 10(1), (2), (3), (3A) only in relation to pre-expiry acts or omissions.
- Section 10(4) only in relation to pre-expiry administration of an authorized vaccine.

**Changed limits.** [Cap. 538 ss. 2–5](https://www.elegislation.gov.hk/hk/cap538!en) allow earlier dates for different provisions and extensions by resolution. The s. 2 note records L.N. 498 of 1997 and L.N. 48 of 1998. The initial 31 October 1997 limit was extended to 31 January and then **28 February 1998**. The [Provisional Legislative Council record](https://www.legco.gov.hk/yr97-98/english/counmtg/hansard/980225fa.pdf#page=134) supplies historical context. The nominal-date input is refused for that branch. [Cap. 591 s. 14](https://www.legco.gov.hk/yr06-07/english/ord/ord004-07-e.pdf#page=12) and [Cap. 659 s. 14](https://www.elegislation.gov.hk/hk/cap659!en) give midnight or the end of 30 June 2047 respectively. Early termination or renewal requires the expiry date publicized by the Secretary for Security. Cap. 659 s. 14(3) excludes the notice itself from subsidiary legislation.

第 354 章第 38 條及第 354C 章第 5 條分開處理「生效」與指定條文對不同類別廢物的「適用」。第 658 章第 2 部的日期可押後。第 599K 章第 12 條保留若干條文的有限效力。第 538 章第 2 條的期限曾兩度延展。模型保留這些分別，並要求另行核實每個問題的法律及事實前提。只有日期重合，不能判斷整章的效力。

## Reproduction and limits

```sh
python3.13 scripts/appointed_days.py --check
python3.13 scripts/appointed_days.py --from .cache/hkel/all/a06088fd2679d2bf48262ac6 --check
python3.13 -m unittest discover -s tests -p test_appointed_days.py
lake build HKLaw.AppointedDaysData
```

The first command checks the [edition index](../data/editions_20261207.tsv), known document-number discrepancies, pinned table hash and regenerated outputs offline. The second also replays the [verified archives](DOWNLOADS.md), checking both catalogues, ZIP and XML hashes, identity, language, version and status. Fourteen catalogue pairs with conflicting embedded document numbers are outside the 2,277. `InEffect` is a selection field. It proves no particular branch is operative.

The [extractor](../scripts/appointed_days.py) recognizes the ordinary heading, two long-title layouts and one table layout. A citation suffix remains unverified. Five English-only dates are withheld. A starred heading is flagged. An exact bilingual phrase supplies 12 direct commencement rows. The other body rows use a reviewed source and scope crosswalk. Text hashes cover the normalized source section, with the adjacent note added for Cap. 538 s. 2, or the operative blocks of an unnumbered notice. They bind reviewed wording without publishing the text.

The local comparisons require an editorial note directly under a section, unique active structural addresses, a literal mark, matching direction, same day and same address in both languages. The digest covers normalized note and marked block separated by a zero byte. The parser rejects ambiguous markers, selected immediate or quantified offsets and unaligned dates. It does not establish the identity of the referenced enactment, the event, the rest of the clause or the legal authority of the editorial note. Additional cutoffs, exceptions and other versions require review. No Gazette history is reconstructed.

The [generated module](../HKLaw/AppointedDaysData.lean) checks the shape of all records and paired date validity in Lean's kernel. The XML reading, selection, human scope mapping and choice of interpretation remain outside that proof. Links to HKeL may display later versions. Use the ledger's separate source and target versions when reproducing a question.
