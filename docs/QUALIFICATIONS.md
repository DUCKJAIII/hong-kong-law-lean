# What survives the change? | 保留及過渡條文

A section containing a commencement or saving note needs a scope check. For example, the note at [Cap. 622 s. 54](https://www.elegislation.gov.hk/hk/cap622/s54) marks **(1)(a)(ii)**. The other paragraphs have their own conditions. A reader who treated the entire section as dormant would lose that distinction.

The [review table](../data/qualifications_20261207.tsv) covers **all 127 locations in 68 chapters** of the [dated screen](../results/section-cautions.tsv). The [Lean module](../HKLaw/Qualifications.lean) keeps this inventory separate from the conditional models below. No result changes an HKeL status or clears a held section in the general extraction.

原有篩查把整條暫留覆核。本研究逐一核對 68 章、127 個位置的中英文文本，區分整條、個別款段、修訂、舊版本及其他法例。編輯附註是追查線索。XML 顯示「施行中」，本身不足以決定某條文在某日對某宗個案是否適用。此研究不提供法律意見。

## Reading the evidence

The 7 December 2026 release has 254 section positions here. All carry an operational XML path. Of 246 original cue hits, 119 locations had hits on both sides. At another seven locations both versions contain notes but only one matched the grammar. Examples include *for savings* at 369AM reg. 83, *savings provisions* at 57 s. 39, 89 s. 19 and 99 s. 17, *transitional and savings provisions* at 485G s. 4, 繼續生效 at 179 s. 20 and 暫時終止實施 at 25 s. 23. At [Cap. 4 s. 21F](https://www.elegislation.gov.hk/hk/cap4/s21F) only the English section contains a matching editorial note. The Chinese s. 21F(3A) still records the amendment.

| Review action | Locations | What to check |
|---|---:|---|
| `readSaving` | 48 | Follow the cited saving or transition. At Cap. 283 s. 20 the note identifies a change to s. 7A. |
| `testConditions` | 41 | 23 transfer locations, 8 savings locations and 10 commencement locations. The models ask limited questions about these patterns. |
| `readCommencement` | 19 | 14 partial additions and 5 partial amendments at Caps. 109 and 156. Ascertain what each notice brought into operation. |
| `traceMarker` | 15 | 13 marked parts, one whole section (400 s. 7), one external application (620 s. 7A, concerning Cap. 609 Part 10A Divisions 3 and 5 in mediation). |
| `traceOrders` | 3 | Follow the [Cap. 151 cessation and revival model](SOCIETIES.md). |
| `traceHistory` | 1 | Cap. 25 s. 23 describes suspension of Ord. 101 of 1997. The note says the suspending provisions, to the extent still in effect, ceased on 31 October 1997. |

At Cap. 571 s. 101A the # marks 12 definitions and three paragraphs within other definitions. Paragraph keys repeat. At Cap. 156 five numbered positions explicitly describe pending additions in both texts, namely ss. 4AAC(1)–(2), 5AC(2)(d), 5S(1)(c) and 19(2)(b). This is a lower bound. The [LegCo report on L.N. 146 and 183 of 2024](https://www.legco.gov.hk/yr2024/english/hc/papers/hc20250103ls-83-e.pdf#page=12) illustrates why later phases matter.

The table records one principal review question per location. `target` describes the subject indicated by wording, markers or the cited historical instrument. A historical locator need not exist in the present edition. `authority` is a research pointer, with `local-note` where the note itself supplies the warning. Other notes may coexist. In particular, the 2007 transfer at 463B reg. 4 cannot answer a separate historical surcharge question. The surrounding authorities and later changes still need checking before application.

## Same transition, different effects

Both [English](https://www.ird.gov.hk/eng/pdf/sdo/gazette/gld_eng_L.N.%20130%20of%202007_Cap.%201%20Resolution.pdf#page=64) and [Chinese](https://www.ird.gov.hk/chi/pdf/sdo/gazette/gld_chi_L.N.%20130%20of%202007_Cap.%201%20Resolution.pdf#page=64) versions of L.N. 130 of 2007 give the terms of the transfer. Paragraph (12) supplements [Cap. 1 s. 23](https://www.elegislation.gov.hk/hk/cap1/s23). All 23 review locations refer to that paragraph, 22 in both section notes. The Gazette identifies more amendments than this screen covers.

From **1 July 2007**, `Transfer.evaluate` asks separately about prior lawful acts, ongoing permitted or required work, instruments with legal consequences, substitution of a party, continuing appeal or review rights, and earlier forms. For example, necessary attribution of a prior lawful act under (a) differs from mandatory continuation of required work already underway under (c). Each test presupposes an identified transfer under the Resolution and the stated connection or conditions. It does not trace later office changes.

At [Cap. 104 s. 28(7)](https://www.elegislation.gov.hk/hk/cap104/s28) the [Resolution, para. (8)(d)](https://www.ird.gov.hk/chi/pdf/sdo/gazette/gld_chi_L.N.%20130%20of%202007_Cap.%201%20Resolution.pdf#page=32) moved the affected functions from the Secretary for the Environment, Transport and Works to the Secretary for Transport and Housing. The XML also records a later 2022 change. Assume a right subsisted immediately before the 2007 transfer.

* Under (7)(a), the Commissioner made the decision. Paragraph (12)(d)(iv) redirects the appeal **to** the successor Secretary.
* Under (7)(b), the appeal to the Chief Executive in Council is **against** the Secretary's decision. Paragraph (12)(d)(iii) treats that decision as the successor's for exercise of the right. It supplies no fresh deadline.

Cap. 49 s. 10(d) refers to a corporation sole. `Transfer.incorporated` tests the specific [para. (14)(a)–(b)](https://www.ird.gov.hk/eng/pdf/sdo/gazette/gld_eng_L.N.%20130%20of%202007_Cap.%201%20Resolution.pdf#page=68) continuity of the [Cap. 1098 s. 2](https://www.elegislation.gov.hk/hk/cap1098/s2) entity, separately from the officer transfer or the Cap. 1085 corporation in para. (13). Also distinguish Cap. 542 ss. 3(2A)–(2B) and 67(4), now carrying repeal text, and Cap. 541B reg. 9(6A)(b), with later wording from Ord. 14 of 2021 s. 39. Automatic substitution into today's text would be unsafe.

向舊任人員上訴，與針對舊任人員的決定上訴，是兩個問題。第 104 章第 28(7) 條正好同時示範兩者。前提是有關權利在移轉前一刻仍然存在。模型不會因職能移轉而新設上訴權或重新起算期限。

## Saving the earlier rule

| Location | Limited test in `Saving` |
|---|---|
| [Cap. 8 ss. 3(a), 4 and 4A](https://www.elegislation.gov.hk/hk/cap8/s4A) | Ord. 70 of 1995 s. 1(2), reproduced at each location. Exclude the identified changes in ss. 2 and 3 for trials or Cap. 227 s. 71A committal proceedings begun **before** 28 July 1995. |
| [Cap. 219 s. 34A](https://www.elegislation.gov.hk/hk/cap219/s34A) | Ord. 94 of 1997 Sch. 2 s. 4 and L.N. 413/1997. Exclude an agreement to buy and sell undivided land shares entered before 8 August 1997. |
| [Cap. 179 ss. 13 and 20](https://www.elegislation.gov.hk/hk/cap179) | Preserve former s. 13(3) for a period of desertion to which it applied immediately before 24 June 1996. Separately, preserve former s. 20 for a marriage before 1 July 1972. |
| [Cap. 32 s. 265](https://www.elegislation.gov.hk/hk/cap32/s265) | Ord. 30 of 1999 s. 43 saves former ss. 265(1)(da), 290A, 290B and 290E for a company struck off under former s. 290A. |

### A date that changes the result

At [Cap. 282 s. 55](https://www.elegislation.gov.hk/hk/cap282/s55), version 14 May 2026, separate two instruments.

* A note reproduces Ord. 1 of 1995 s. 18. The covered amendments are ss. 2–10, 13 and 14. Its commencement needs independent evidence.
* The body of s. 55(7) concerns Ord. 67 of 1996 **ss. 2–7**. For specified interests arising from accidents before commencement, the changes are excluded and the previous provisions continue. The †† editorial markers disagree. English indicates **1 January 1997** and Chinese **1 July 1997**. An [earlier reproduction, pages 5-17 to 5-20](https://g-city.sass.org.cn/_upload/article/files/7a/31/b7fa642a469fbfd73ef1fee94d85/846ce111-e808-4987-b719-a437a59b7722.pdf#page=165) also shows these dates.

The [LegCo record of 8 January 1997](https://www.legco.gov.hk/yr96-97/chinese/lc_sitg/floor/970108cd.pdf#page=13) identifies the commencement notice as L.N. 548/1996. The contemporaneous [government employment progress report, completed item 3 under workforce safety](https://www.policyaddress.gov.hk/pa97/english/remb2.htm) favours **January**. The notice itself was not available for inspection in this run. Verify the appointed day in the Gazette before choosing a date. `Saving.dateCandidatesDiffer` proves that the two strict date tests differ exactly from 1 January through 30 June 1997, inclusive, for valid in-range days. This concerns an editorial date. Both operative texts use a relative event.

第 282 章第 55(7) 條的雙劍號附註中，英文列 1997 年 1 月 1 日，中文列 1997 年 7 月 1 日。兩個假設對該年首六個月發生的意外有不同結果。當年政府報告支持一月，指定日期仍須核對 1996 年第 548 號法律公告。切勿把同條另載的 1995 年修訂過渡條文混入計算。

## Partial commencement and the s. 48(3) control

[Cap. 374Z ss. 5–6](https://www.elegislation.gov.hk/hk/cap374Z/s5) describe commencement on 1 November 2021 **except** as related to s. 4. [Cap. 646 s. 28](https://www.elegislation.gov.hk/hk/cap646/s28) describes commencement on 30 June 2023 **only** as related to Schedule s. 76. `Application.within` tests those slices alone.

For Cap. 511 ss. 36, 37 and 44–48, L.N. 190/1999 brought the provisions into operation from 1 November 1999 for application to and in relation to Hong Kong property used wholly or primarily for human habitation. See the [1999 notice review](https://www.legco.gov.hk/yr98-99/english/hc/papers/h2409249.pdf#page=3) and [LegCo paper, item 10](https://www.legco.gov.hk/yr07-08/english/panels/ajls/papers/aj0225cb2-2396-1-e.pdf#page=19). A different application or later instrument requires further tracing.

The official XML, version 24 August 2025, has the following comparison. A [separate historical transcription](https://world.moleg.go.kr/web/wli/lgslXmlViewerPage.do?DLD_CFM_NO=I2IVHOWP5UYGPDU8YAX6&FL_SEQ=101475) corroborates the Chinese wording.

| Reference | English | 中文 | Linked issue |
|---|---|---|---|
| [s. 47(3)](https://www.elegislation.gov.hk/hk/cap511/s47) | this section | 本條 | Proper execution for s. 45 |
| [s. 48(3)](https://www.elegislation.gov.hk/hk/cap511/s48) | this section | 本條例 | Proper execution for s. 45 |

The model distinguishes personal presentation, sending and later execution. A copy sent for signature can engage s. 47(2) even if execution on signing excludes s. 48(2)'s seven-day duty. The examples assume the agent, client and document prerequisites. No calendar deadline is computed.

For a written agreement, a failure under s. 47 or s. 48 supports the same limited s. 45 consequence under both hypotheses. Only an independently applicable failure elsewhere, with both local requirements met, distinguishes the illustrative readings. `Estate.commonResult` withholds a decision on a split. It cannot establish enforceability, an entitlement to payment or the controlling construction. Under [Cap. 1 s. 10B](https://www.elegislation.gov.hk/hk/cap1/s10B), both texts are equally authentic and are presumed to have the same meaning. If ordinary interpretation leaves a difference unresolved, consider object and purpose to reconcile them. See the [Department of Justice drafting guide](https://www.doj.gov.hk/en/publications/pdf/drafting_book_2012_e.pdf#page=273).

第 511 章第 47(3) 條用「本條」，第 48(3) 條用「本條例」，英文兩處同用 “this section”。模型先核對部分生效的範圍，再分別測試兩種假設。即使兩條的交付責任均已履行，若另有一項適用規定未獲遵守，兩種讀法可能分歧。須按第 1 章第 10B 條處理解釋問題，不能單憑字面差異宣告協議無效。

## Reproduce

```sh
python3 scripts/qualifications.py --check
python3 scripts/qualifications.py --from .cache/hkel/all/a06088fd2679d2bf48262ac6 --check
python3 -m unittest discover -s tests -p test_qualifications.py
lake build HKLaw.Qualifications
```

Offline verification checks the pinned table, all original cue rows, both edition addresses, the compressed hierarchy's uncompressed digest and the generated Lean inventory. `--from` also authenticates the release audit, listings, relevant archives and 136 XML members. It replays note hashes, cue detection and selected source controls. Each note digest covers the ordered `scan.inner` texts joined with NUL, with `-` for absence. `--write` replaces only the generated Lean inventory. Assessment of target, authority and action is manual and pinned. The checks do not download or authenticate the external Gazette materials. All dates use Gregorian YYYYMMDD through the snapshot. Unknown facts remain unknown when material.

```lean
import HKLaw.Qualifications
open HKLaw.Qualifications
#eval Transfer.ferry .fromCommissioner 20070701 (some true)
#eval Saving.readings (Saving.exampleAccident 19970321)
#eval Estate.commonResult Estate.exampleHome Estate.onlyElsewhere
```
