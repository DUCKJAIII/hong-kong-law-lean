# Following a changed chapter number · 追查章號變動

[Lean rules and tests · 規則及測試](../HKLaw/Transitions.lean)　[Catalogue · 目錄](../data/catalogue_20261207.json)　[General savings · 一般保留條文](CONTINUITY.md)

**Can a member stay on a board after its rules are repealed?** In the arbitration example, the answer turns on the appointment immediately before repeal. A search for the old chapter number alone would miss the saving.

**規則廢除後，委員還可留任嗎？** 在下文的仲裁例子中，關鍵是緊接廢除前的委任是否有效。只查舊章號，很容易漏看保留條文。

The [7 December 2026 English catalogue](../data/catalogue_20261207.json) contains 13 entries with code 29 (*Rearranged*) and six with code 19 (*Replaced*). We trace **one of the 13** and **all six**. The status labels come from the [Department of Justice data dictionary, p. 5](https://www.elegislation.gov.hk/datagovhk/hkel_list_json-dictionary_en.pdf#page=6). The links between instruments below were checked separately against the cited materials and entered by hand. Lean checks the consequences of those inputs.

2026 年 12 月 7 日的英文目錄有 13 項代碼 29 及 6 項代碼 19。本頁追查前者中的一項及後者全部六項。各項的銜接關係經人手查閱下列資料後輸入，再由 Lean 核對推論。其餘十二項（39C、141A、270A、270B、270E、270F、288B、288E、288F、288G、288I、341A）留待逐項查證。未收錄的項目是否繼續有效，仍屬未知。

## 1 · Arbitration appointments · 仲裁規則與委員任期

| Date · 日期 | Legal event · 法律事件 | Evidence · 依據 |
| --- | --- | --- |
| 2011-06-01 | Cap. 609 repealed Cap. 341. Subsidiary legislation then in force under Cap. 341 continued to the extent consistent with Cap. 609. The amended **341B** rules became **609B**. 第 341 章廢除，當時有效的附屬法例在與新例相符的範圍內繼續有效。原第 341B 章經修訂後編為第 609B 章。 | [Cap. 609 ss. 109–110](https://www.legco.gov.hk/yr10-11/english/ord/ord017-10-e.pdf#page=73) · [CB(4)35/13–14 para. 2 and n. 1](https://www.legco.gov.hk/yr13-14/english/hc/papers/hc1018cb4-35-e.pdf#page=1) · [中文摘要第 3 段](https://www.legco.gov.hk/yr12-13/chinese/subleg/brief/115_brf.pdf#page=2) |
| 2011-06-01 | A separate saving preserved pre-commencement appointments to the rule 3 Appointment Advisory Board through the remainder of each term. 另有條文保留生效前按第 3 條作出的委任諮詢委員會成員委任，直至有關任期屆滿。 | [Cap. 609 Sch. 3 s. 4, A779](https://www.legco.gov.hk/yr10-11/english/ord/ord017-10-e.pdf#page=104) |
| 2013-12-02 | **609C** r. 14 repealed **609B**. Despite Part 2, r. 15 carried members of the previous rule 3 board onto the new rule 3 board if their appointments were in force immediately before repeal. Each retained the balance of that term. 第 609C 章第 14 條廢除第 609B 章。儘管有第 2 部的規定，舊委員會成員的委任如在緊接廢除前仍有效，該成員即依第 15 條成為新委員會成員，直至原任期屆滿。 | [Commencement, paras. 6 and 10](https://www.legco.gov.hk/yr12-13/english/subleg/brief/115_brf.pdf#page=3) · [Cap. 609C rr. 14–15](https://www.elegislation.gov.hk/hk/cap609C) · [Amendment, cl. 6](https://www.legco.gov.hk/yr13-14/english/counmtg/hansard/cm1106-translate-e.pdf#page=185) |

**Why the date matters.** As first published, [L.N. 115 of 2013 r. 15](https://www.legco.gov.hk/yr12-13/english/subleg/brief/115_brf.pdf#page=13) referred back to the 2011 saving. The [6 November resolution, Schedule s. 6 and vote, pp. 1939–1942](https://www.legco.gov.hk/yr13-14/english/counmtg/hansard/cm1106-translate-e.pdf#page=185) replaced that condition **before commencement**. See also [L.N. 179 of 2013, Gazette index](https://www.gld.gov.hk/egazette/tc_chi/gazette/file.php?extra=0&no=2&number=999&type=2&vol=18&year=2014#page=14). The earlier wording would give a false negative for a member appointed in 2012 whose appointment remained in force at the transition.

**生效前的修訂很重要。** 原刊憲的第 15 條以 2011 年保留條文為條件。[2013 年 11 月 6 日通過的決議附表第 6 條](https://www.legco.gov.hk/yr13-14/chinese/counmtg/hansard/cm1106-translate-c.pdf#page=140)在新規則生效前已更改這項條件。沿用原文，便可能錯誤排除於 2012 年獲委任而在緊接廢除前仍在任的成員。

`continues110` tests one part of an instrument at a time. The caller supplies evidence of force and compatibility. `boardSaving` assumes a valid old-board appointment and no independent early termination during the period queried. The caller supplies the first day **outside** the term and evidence of force immediately before repeal. The model checks the 2011 saving up to 1 December 2013 and the 2013 route from 2 December. `some .neither` means the selected saving supplies no basis for membership. A fresh appointment may still exist. `none` signals a date or scope problem.

`continues110` 逐部分核對，由使用者提供效力和相容性的判斷。`boardSaving` 假定原委任有效，所查期間沒有另外提早終止。使用者須提供任期結束後的首天及緊接廢除前的效力證據。程式查至 2013 年 12 月 1 日時採用附表 3 第 4 條，翌日起查第 15 條。`some .neither` 只表示所查保留條文沒有提供留任依據，仍可另有新委任。`none` 表示日期有問題或超出範圍。

## 2 · Two borrowing authorities · 兩項借款授權

The Legislative Council passed two resolutions under the Loans Ordinance on **21 July 2021**. Both took effect on **23 July**. The [verified legislation list, p. 24](https://www.elegislation.gov.hk/verifiedlist?_lang=zh-Hant-HK&dt=20230914091500000000#page=24) distinguishes L.N. 134 from L.N. 135. Each resolution’s paragraph (c) identifies its predecessor. This is the counterexample in `date_alone_insufficient`. Even the same principal chapter, status and date allow two different answers.

立法會於 **2021 年 7 月 21 日**根據《借款條例》通過兩項決議，同於 **7 月 23 日**生效。兩項決議各自的 (c) 段指明取代哪項決議。即使主體條例、狀態代碼和日期完全相同，後繼章號仍有兩個答案。

| Direct link · 直接銜接 | Effective · 生效 | Fund and new limit · 基金及新上限 | Evidence · 依據 |
| --- | --- | --- | --- |
| 61D → 61E | 2013-05-24 | Bond Fund · 債券基金 HK$200bn | [LegCo para. 10 n. 2](https://www.legco.gov.hk/yr18-19/english/hc/papers/hc20181026cb1-83-e.pdf#page=3) · [Government chronology](https://www.hkgb.gov.hk/en/overview/legal.html) |
| 61E → 61G | 2021-07-23 | Bond Fund · 債券基金 HK$300bn | [Resolution (a)–(c), p. 8586](https://www.legco.gov.hk/yr20-21/english/counmtg/hansard/cm20210721-translate-e.pdf#page=138) · [Cap. 61G](https://www.elegislation.gov.hk/hk/cap61G) |
| 61F → 61H | 2021-07-23 | Capital Works Reserve Fund · 基本工程儲備基金 HK$200bn | [Resolution (a)–(c), p. 8597](https://www.legco.gov.hk/yr20-21/english/counmtg/hansard/cm20210721-translate-e.pdf#page=149) · [Government memorandum, para. 7](https://www.hkgb.gov.hk/en/others/documents/Institutional_Issuances_Information_Memorandum_under_IBP_and_GSBP.pdf#page=14) |
| 61H → 61I | 2024-05-10 | Capital Works Reserve Fund · 基本工程儲備基金 HK$500bn | [L.N. 75 of 2024 (a)–(c), B1311](https://www.gld.gov.hk/egazette/english/gazette/file.php?extra=0&no=19&number=75&type=2&vol=28&year=2024#page=1) · [Verified list, p. 27](https://www.elegislation.gov.hk/verifiedlist?_lang=en#page=27) |
| 61I → 61J | 2026-05-15 | Capital Works Reserve Fund · 基本工程儲備基金 HK$900bn | [Cap. 61J](https://www.elegislation.gov.hk/hk/cap61J) · [Government memorandum, paras. 5 and 8](https://www.hkgb.gov.hk/en/others/documents/Institutional_Issuances_Information_Memorandum_under_IBP_and_GSBP.pdf#page=13) · [政府說明](https://www.hkgb.gov.hk/tc/sustainablebond/sustainablebondintroduction.html) |

`direct` records the immediate replacement. `limitBillions` starts on 23 July 2021 and returns the maximum principal outstanding at any one time in HK$ billions or equivalent. Under 61I and 61J the infrastructure and sustainable bond programmes [share the ceiling](https://www.hkgb.gov.hk/en/sustainablebond/sustainablebondintroduction.html). Summing the old and new ceilings would overstate the authority. The model makes no finding about discharge or enforceability of an individual debt.

`direct` 記錄直接取代關係。`limitBillions` 由 2021 年 7 月 23 日起，以十億港元或等值款項為單位，列出任何時間的未清償本金上限。第 61I 及 61J 章下的基礎建設債券計劃與政府可持續債券計劃共用上限。把新舊上限相加會高估借款授權。個別債務是否獲解除或可強制執行，須另作判斷。

## 3 · Traffic penalties · 交通違例事項定額罰款

**237B → [237C](https://www.elegislation.gov.hk/hk/cap237C)**. The [30 July 2025 resolution under Cap. 237 s. 13, L.N. 186 of 2025, B5441](https://www.gld.gov.hk/egazette/english/gazette/file.php?extra=0&no=31&number=186&type=2&vol=29&year=2025#page=1) took effect on **1 January 2026**. Paragraph (b) names the 23 February 1994 resolution, Cap. 237B. Paragraph (a) sets HK$400 for contraventions of ss. 4–10 and **11(1)**. See also the [LegCo text, Appendix 3](https://www.legco.gov.hk/yr2025/english/counmtg/hansard/cm20250730-translate-e.pdf#page=295).

第 237C 章決議於 2025 年 7 月 30 日通過，**2026 年 1 月 1 日**生效。(b) 段明文取代 1994 年 2 月 23 日通過的第 237B 章決議。(a) 段把違反第 4 至 10 條及**第 11(1) 條**的定額罰款訂為 400 港元。

`fixedPenalty237C` checks the exact references printed in paragraph (a). Supply the applicable text date separately. A bare reference to s. 11, an earlier date or a date beyond 7 December 2026 yields `none`. This gives no amount under that lookup. It leaves liability, earlier penalties, pending cases and Cap. 240 outside the model.

`fixedPenalty237C` 只核對 (a) 段列明的條款編號。適用文本的日期須另行確定。只寫第 11 條、生效前的日期或 2026 年 12 月 7 日以後的日期均得出 `none`，即這次查詢未能提供款額。個案責任、以往罰款、未決案件及第 240 章均不在範圍內。

## Try the examples · 試算

```lean
import HKLaw.Transitions
open HKLaw.Transitions

#eval boardSaving exampleMember 20131202       -- some .rule15  (synthetic · 模擬)
#eval direct .cap61E                           -- (20210723, .cap61G)
#eval direct .cap61F                           -- (20210723, .cap61H)
#eval limitBillions .capitalWorksReserve 20260515  -- some 900
#eval fixedPenalty237C 20260101 (.subsectionNo 11 1)  -- some 400
#eval fixedPenalty237C 20260101 (.sectionNo 11)       -- none
```
