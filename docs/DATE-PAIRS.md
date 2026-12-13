# Dates in parallel texts | 中英文日期核對

**4,447 explicit date mentions on each side.** Equal totals conceal different readings. The dated release has seven sites where each text supplies at least one full date absent on the other side. Reading the surrounding words explains three. The remaining four comprise **one body provision and three editorial annotations** for review.

[Machine-readable results](../results/date-pairs.json) · [Paired sites](../data/date_pairs_20261207.tsv) · [Lean checks](../HKLaw/DatePairs.lean) · [Extractor](../scripts/date_pairs.py)

兩種文本各有 4,447 個完整日期，總數相同仍可能有差異。有七個位置兩邊各有對方未列的完整日期。其中三個可由日期範圍或省略年份解釋。另有一處正文及三處編輯附註值得覆核。以下測試只說明在不同假設下結果如何改變，並無裁定生效日期、法例有誤或當事人的權利。

## What is being counted?

The 7 December 2026 HKeL snapshot has 3,174 chapter identifiers. The study admits 2,277 same-version Ordinance or subsidiary legislation pairs passing current, status, pencil-mark and XML identity checks. It aligns 48,550 main sections. **2,410 sections in 939 chapters** contain an explicit supported date in at least one paired location. No inference is made about coverage of legal events in the remainder.

| Date sequences | Body locations | Editorial groups | Total |
|---|---:|---:|---:|
| Identical | 2,236 | 1,137 | 3,373 |
| Same dates and counts, different order | 50 | 2 | 52 |
| Same distinct dates, different counts | 14 | 0 | 14 |
| English format only | 3 | 8 | 11 |
| Chinese format only | 2 | 4 | 6 |
| One nonempty set strictly contained in the other | 1 | 0 | 1 |
| Each side has a date absent on the other | 4 | 3 | 7 |
| **Total** | **2,310** | **1,154** | **3,464** |

In this table a body location is a numbered address, and an editorial group collects the notes attached within one section. Reordering is particularly common in definitions. Matching dates at an address still need semantic alignment. A start day and an end day could trade places without changing the multiset.

## Four review questions

### 1. An examination restriction with a second gate

The English [Professional Accountants By-laws, Cap. 50A by-law 38(4)](https://www.elegislation.gov.hk/hk/cap50A/s38) uses **1 January 2002**, while the Chinese uses **1 January 2001**, for the examination cutoff. Both use application for registration before 1 January 1999. The XML edition is dated 24 August 2025.

The model assumes a registered student. It tests payment of the examination year's registration fee, compliance with the specified rules and the alternative degree or completed-study routes. It then asks a separate question. For the HKSA examination named in **paragraph (3)**, both versions independently restrict the 1999–2001 period. On the stated inclusive reading, a May 2001 example engages that restriction under either date hypothesis. Paragraph (4)'s different trigger alone therefore cannot establish a difference in admission. A negative model result establishes no entitlement.

This is a sensitivity test on the consolidated wording. It makes no historical admission decision. Trace [L.N. 344/1998 as tabled](https://www.legco.gov.hk/yr98-99/chinese/counmtg/hansard/981111fc.pdf#page=6) and check the relevant historical version. The [2004 amendment, item 20(b), p. A1103](https://www.legco.gov.hk/yr03-04/english/ord/ord023-04-e.pdf#page=39) added a programme name in paragraph (4), leaving the date question open. [Cap. 1 s. 10B](https://www.elegislation.gov.hk/hk/cap1/s10B) gives equal authenticity to both texts, presumes a common meaning and calls for reconciliation having regard to object and purpose if ordinary interpretation does not resolve a difference.

第 50A 章附例第 38(4) 條的考試界線相差一年。假設同一場考試屬第 (3) 款列明的考試，該款對 2001 年 5 月的例子已有獨立限制。不能單看第 (4) 款的年份推斷投考資格。歷史個案亦須查閱當時適用的文本。

### 2–4. Three editorial dates

These are differences in dated notes. The corresponding provisions use an event such as commencement. Resolve each by tracing that event.

| Provision and marker | English / 中文 | Evidence and model |
|---|---|---|
| [Cap. 282 s. 55(7)](https://www.elegislation.gov.hk/hk/cap282/s55) †† | 1 Jan / 1 Jul 1997 | Ord. 67/1996 ss. 2–7. [The saving analysis](QUALIFICATIONS.md) traces L.N. 548/1996 and government material supporting January. For the assumed claim, the alternatives diverge during the first six months. |
| [Cap. 386 s. 7(2)(a)](https://www.elegislation.gov.hk/hk/cap386/s7) * | 1 Jan / 1 Sep 1991 | Both chapter commencement annotations refer to 1 September and L.N. 348/1991. Verify that notice for the relevant section. Test beneficiary status immediately before the specified day. Facts for September do not establish January status. [Section 8](https://www.elegislation.gov.hk/hk/cap386/s8) requires consultation before determination. |
| [Cap. 60A reg. 6H(2)](https://www.elegislation.gov.hk/hk/cap60A/s6H) * | 5 May / 30 May 2003 | [LegCo legal report para. 4](https://www.legco.gov.hk/yr02-03/english/hc/papers/hc0411ls-90.pdf#page=2) identifies 30 May. A later government brief reproduces that regulation with the same version date in [English](https://www.legco.gov.hk/yr05-06/english/subleg/brief/206_207_brf.pdf#page=11) and [Chinese](https://www.legco.gov.hk/yr05-06/chinese/subleg/brief/206_207_brf.pdf#page=11). Check L.N. 93/2003 and any end notice applicable to the class of persons or textiles. |

The models deliberately test only the named route. For Cap. 386, a supplied record assumes the relevant standard of proof for one former fund, without evaluating the other grounds, possible refusal or continuing entitlement. For Cap. 60A, Schedule 8 turns on a period. After a candidate start, unknown end evidence leaves the question open. The day containing a specified midnight also remains open in the day-only model. A version date supplies corroboration only.

第 282 章須追查意外當日適用的過渡安排。第 386 章須核對緊接條文實施前的基金受益人身分。第 60A 章除起算日外，仍須追查適用於該類人士或紡織品的終止公告。三項均屬編輯附註的日期差異。

## Controls and remaining asymmetries

* [Cap. 413H ss. 16(1) and 19B(1)](https://www.elegislation.gov.hk/hk/cap413H/s16) give the same start, 1 September 1984. The English upper bound excludes 1 July 2002. The Chinese interval runs through 30 June 2002. `equivalentIntervals` proves day-level equivalence for every valid civil day on these readings, including the gap in YYYYMMDD integers.
* [Cap. 558N s. 2](https://www.elegislation.gov.hk/hk/cap558N/s2) describes one meeting. The English range prints the year at the end and the Chinese at the beginning. The manually tested common-year reading gives 26 September to 4 October 1977 in each. The scanner keeps only the fully written endpoint.
* At [Cap. 109B reg. 34(2)(a)](https://www.elegislation.gov.hk/hk/cap109B/s34), an English reference to *that day* uses an antecedent. The Chinese repeats 3 August 2015. At [Cap. 174 s. 5A(2)](https://www.elegislation.gov.hk/hk/cap174/s5A) the same day occurs at different structural levels. Neither pairing rule silently moves words across addresses.
* Other one-sided body matches include a month boundary at Cap. 305 s. 3(1)(ab)(i), English words inside the Chinese edition at Cap. 413D s. 1(3)(e), and a date reference at Cap. 511A s. 7(3)(a). Among notes, Cap. 163 s. 33A writes a dotted date and Cap. 558F s. 5 gives different editorial detail. At 117 ss. 73 and 79, 128 ss. 23 and 31, 155 s. 97, 310 s. 9, 406E s. 11, 413P ss. 42–43 and 415C s. 2, one local XML section lacks the corresponding editorial note. Search the underlying instruments before relying on any date.

## Reproduce

```sh
python3 scripts/date_pairs.py --check
python3 scripts/date_pairs.py --from .cache/hkel/all/a06088fd2679d2bf48262ac6 --check
python3 -m unittest discover -s tests -p test_date_pairs.py
lake build HKLaw.DatePairs
```

The offline check authenticates the paired table and edition map, matches section positions to the structural ledger, and replays classification, the report and the generated portion of the Lean source. The archive check also verifies listings, archives, member bytes and seven complete section controls, then regenerates the projections. `--write` regenerates outputs from the pinned evidence. Raw text stays local.

* Main sections need a unique XML key, matching printed number, operational status and operational ancestry through ordinary main-body wrappers. An appendix may repeat a main number, as in Cap. 1014A. The appendix is outside this sample. The same applies to schedules. Date scans include cautioned sections to permit inspection of their notes.
* Each numbered body projection keeps local wording, including definition groups, apart from descendants with separately aligned addresses. Skipped blocks break date matches. Heading, term, quoted, source-note, commencement-note and table material in body text is outside the search. One channel separately collects editorial notes, including their note tables. The independent notice-date project remains separate. Neither channel reconstructs earlier law.
* The grammar uses normalized English day/month-name/year or month-name/day/year expressions and Arabic-number Chinese 年月日 forms with a four-digit year. It omits inferred components, dotted and slash dates, written numerals and relative periods. Invalid Gregorian hits are separately marked. No invalid hit appeared. Ordered dates and SHA-256 of each normalized projection are stored without full text.
* Lean checks all **1,612 distinct ordered sequence pairs**, weighted separately by body and annotation frequency. Python binds those groups to the 3,464 sites. The semantic tests use the seven unmatched day pairs with manually identified contexts. The proofs cover this projection and the stated hypotheses only.

```lean
import HKLaw.DatePairs
open HKLaw.DatePairs
#eval (Examination.applies4 Examination.student .en, Examination.applies4 Examination.student .tc)
#eval (Examination.restricted Examination.student .en, Examination.restricted Examination.student .tc)
#eval Editorial.schedule8 20030520 (.stillOpenThrough 20030530) .tc
```
