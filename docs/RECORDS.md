# Company records from decision to inspection · 從公司決定到查閱紀錄

A sole member makes a qualifying decision on 1 May. The company receives the written record on 4 May and keeps it in Hong Kong away from its registered office. **The ten-year minimum runs from 1 May.** The location notice has a separate clock, starting with the first keeping at that place. A member who asks to inspect the record can do so free of charge if the request meets the prescribed conditions.

唯一成員在 5 月 1 日作出符合條件的決定，公司於 5 月 4 日收到書面紀錄，並存放在香港境內的註冊辦事處以外地方。**最少十年的備存期從 5 月 1 日起算。** 通知處長的期限另從首次在該地備存紀錄起計。成員按訂明方式提出要求，可免費查閱該紀錄。

This is the worked example `member_record_lifecycle` in [HKLaw.Records](../HKLaw/Records.lean). Its calendars are synthetic. Dates identify which event starts each clock. The model does not predict actual weather or build a holiday calendar.

## Sources and dates · 文本與日期

The rules use the [DoJ bilingual XML release](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-current) `a06088fd2679d2bf48262ac6`. The links below open the publisher’s current editions and may move beyond these dates.

| Source · 法例 | XML version · 版本 | Scope · 範圍 |
| --- | --- | --- |
| Companies Ordinance [Cap. 622](https://www.elegislation.gov.hk/hk/cap622!en) · [《公司條例》](https://www.elegislation.gov.hk/hk/cap622!zh-Hant-HK) | 2026-11-16 | ss. 481–483, 617–621, 657(5) |
| Company Records (Inspection and Provision of Copies) Regulation [Cap. 622I](https://www.elegislation.gov.hk/hk/cap622I!en) · [《公司紀錄(查閱及提供文本)規例》](https://www.elegislation.gov.hk/hk/cap622I!zh-Hant-HK) | 2021-08-23 | ss. 3–5, 7–8, 10–12 |
| Interpretation and General Clauses Ordinance [Cap. 1](https://www.elegislation.gov.hk/hk/cap1!en) · [《釋義及通則條例》](https://www.elegislation.gov.hk/hk/cap1!zh-Hant-HK) | 2026-07-31 | s. 71(1)(a)–(b), (2) |

Two dates matter. Section 619 commenced on **3 March 2014**, as its editorial note and the [Companies Registry commencement guidance](https://www.cr.gov.hk/en/faq/companies-ordinance/general.htm) indicate. Sections 55 and 64 of Ord. 35/2018 took effect on **1 February 2019** under [s. 1(2)–(3), A2547](https://www.cr.gov.hk/en/publications/docs/es12018224935-e.pdf#page=11). The latter date affects both the new s. 481 treatment of resolutions without meetings and the s. 619 categories for directors’ records.

第 619 條於 **2014 年 3 月 3 日**生效。2018 年第 35 號條例第 55 及 64 條則於 **2019 年 2 月 1 日**生效。兩者分別控制不同的過渡條件。日期可由本批次正文的編輯附註及上述生效條文核對。

## 1 · Recording and retention · 記錄與備存

| Event · 事件 | Duty or record · 責任或紀錄 | Ten-year anchor · 最少十年起點 |
| --- | --- | --- |
| Directors’ meeting · 董事會議 | Company records minutes under s. 481(1)(a) · 公司記錄議事程序 | Meeting · 會議日 |
| Directors’ resolution without a meeting · 董事不舉行會議通過決議 | Record under s. 481(1)(b), subject to s. 481(4) · 受第 (4) 款限制 | Passage · 通過日 |
| Sole director of a private company · 私人公司唯一董事 | Qualifying record provided under s. 483(1) · 符合規定的書面紀錄 | Decision · 決定日 |
| Members’ resolution outside a general meeting · 成員在成員大會以外通過決議 | Keep a copy under s. 618(1)(a) · 備存文本 | Passage · 通過日 |
| General meeting · 成員大會 | Keep minutes under s. 618(1)(b) · 備存議事紀錄 | Meeting · 會議日 |
| Sole member · 唯一成員 | Keep record under s. 618(1)(c), including qualifying predecessor s. 116BC(1) records · 包括符合前身條例規定的紀錄 | Decision · 決定日 |

The [2018 amendment to s. 481, A2617](https://www.cr.gov.hk/en/publications/docs/es12018224935-e.pdf#page=46) added the no-meeting category. A resolution passed on 31 January 2019 is excluded by s. 481(4), even if recorded the next day. A resolution passed on 1 February enters the new rule. `retention` reports the minimum duration and the event date. It leaves older transitions open and never authorizes destruction.

For a [sole private-company director under s. 483](https://www.cr.gov.hk/en/companies_ordinance/docs/part10-e.pdf#page=26) or a [sole member under s. 617](https://www.cr.gov.hk/en/companies_ordinance/docs/part12-e.pdf#page=47), the decision must be one that could be made at the appropriate meeting and have the effect of agreement there. Unless made by written resolution, a written record must reach the company within **seven days** after the decision. A written resolution may separately trigger its own recording rule. Under ss. 483(8) and 617(4) a breach of this personal provision duty does not itself affect the decision’s validity.

唯一董事須屬私人公司，唯一成員則無此限制。決定須可在相應會議作出，並具有猶如在會議上議定的效力。以書面決議方式作出的決定獲豁免這項七日內提供紀錄的責任，但仍要另查有關決議的備存規定。違反該項個人責任本身不影響決定的有效性。

## 2 · Location and the unresolved citation · 備存地點及有待釐清的引文

Under s. 619(6), the date gate for directors’ minutes, resolutions without meetings and qualifying sole-director decisions is 1 February 2019. The s. 618 records have their own route under paragraph (d). For paragraph (b), [English A2629](https://www.cr.gov.hk/en/publications/docs/es12018224935-e.pdf#page=52) names **481(1)** and [中文 A2628](https://www.cr.gov.hk/tc/publications/docs/cs12018224935-c.pdf#page=52) names **483(1)**. [The bilingual review](PAIRED.md) explains their different subject matter.

`specified` takes a separately assessed qualification under each reading for paragraph (b). Equal known inputs yield their shared result. A disagreement or missing input returns `none`. The theorem `unresolved_citation` establishes that, for a qualifying directors’ resolution from 1 February 2019 onwards, different inputs leave the location question open while the minimum retention remains ten years from passage.

第 619(6) 條「指明紀錄」定義的 (b) 段中英引文不同。程式分開輸入兩個讀法的判斷。如結果不一或證據不足，便保留備存地點問題。第 481 條另訂的備存期仍可獨立核對。若同一紀錄另屬其他類別，須另查該條路徑。

For a specified record, `location` returns three separate answers in this order.

1. **Place allowed.** The registered office or another place in Hong Kong satisfies the location test under s. 619(1) and Cap. 622I s. 3.
2. **First-place notice.** Section 619(2) requires the specified form within 15 days after first keeping the record at that place. Under s. 619(4)(a), a record created on or after 3 March 2014 and always kept at the registered office is exempt. Under s. 619(4)(b), an earlier s. 618 record qualifies if held for predecessor s. 119A immediately before commencement and continuously held for s. 618 in the same place from commencement.
3. **Change notice.** Section 619(3) uses 15 days after a location change, excluding a change of registered office address. The exceptions in subsection (4) are confined to subsection (2). A record’s first keeping at the new place and its movement can engage separate tests. The output does not count forms. See [Companies Registry Form NR2, notes](https://www.cr.gov.hk/sc/companies_ordinance/docs/NR2_fillable.pdf#page=6).

程式依次核對地點是否合規、首次在該處備存是否須通知、更改地點是否須通知。兩項通知通常各有十五日期限。第 (4) 款的例外只針對第 (2) 款。只更改註冊辦事處地址的情況，另受第 (3) 款本身的例外處理。

## 3 · Access, copies and evidence · 查閱、文本及證據

[Section 620](https://www.cr.gov.hk/en/companies_ordinance/docs/full-e.pdf#page=635) deals with members’ access to **s. 618 records**. It supplies no general right here to inspect directors’ minutes. Other rights, articles and court orders fall outside this example. The [Companies Registry guidance](https://www.cr.gov.hk/en/faq/companies-ordinance/meeting-resolution-company-record.htm) explains the inspection and copy procedures.

- **Inspection.** A member may ask the company orally or in writing, identifying record type and either the date made or the period covered. Inspection under this route is free. A restriction during business hours must be reasonable, imposed by resolution and allow at least two hours a day. Section 8 of Cap. 622I separately allows copying during inspection without requiring company assistance. The executable checks cover the request and restriction.
- **Company-supplied copy.** Under Cap. 622I s. 12(2), the prescribed fee for these non-register records is HK$5 for each page or part requested plus reasonable delivery cost. Three pages with HK$2 delivery give HK$17. Lower charges and waivers are permitted by s. 657(5)(b). For a full-fee paid request, s. 11 runs for ten business days after the later receipt of request and payment. A requested paper copy must be on paper. The company chooses the electronic format where electronic delivery is requested, subject to the paper-only record exception.
- **Evidence.** Sections 482 and 621 distinguish minutes purporting to bear the relevant or next meeting chair’s signature from members’ resolutions signed as described by a director or company secretary. A compliant sole decision record is sufficient evidence under s. 483(2) or s. 621(4). `initialEvidence` assumes the specified recording or provision requirements have been checked. For sole-member decisions it tests the s. 617 route only. It leaves rebuttal, appointments, admissibility on other grounds and decision validity open.

第 620 條涉及成員查閱第 618 條紀錄。合資格成員可免費查閱，查閱時可自行複製。要求公司另行提供文本的訂明費用按每頁或不足一頁港幣五元計，另加合理送遞費，可減免。足額付款的例子從收到要求或款項兩者中較後者起計十個辦公日。查閱、取得文本及證明決議是三個不同問題。

## Run and interpret · 執行及解讀

```sh
lake env lean HKLaw/Records.lean
```

After building the library, try these expressions in a Lean file.

```lean
import HKLaw.Records
open HKLaw.Records

#eval prescribedFee 3 200
#eval retention ⟨.directorsResolution, 20190201, 20190204⟩
#eval location ⟨.directorsResolution, 20190201, 20190204⟩
  ⟨some true, some false⟩ { place := .otherHongKong, alwaysAtOffice := false }
#eval copyPlan .generalMinutes ⟨true, 100, 102⟩ (List.replicate 10 {})
```

Expected results are **1700 HK cents**, **10 years from 20190201**, **checkReading**, and **due on day 112**. The code uses valid `YYYYMMDD` inputs for comparisons only. Day offsets use consecutive calendar entries beginning the day after each event. For the 7- and 15-day periods, a public holiday, gale or black rainstorm on the final day rolls the deadline forward until a qualifying day. The ten-business-day counter instead excludes each general holiday, gale or black rainstorm day. A short calendar returns an incomplete result. `nth_not_early` proves the nth qualifying day cannot precede offset n.

輸入須為已核實的日期、公司類別、紀錄及存放經過。日期數字只用於比較，天數另按事件翌日起連續輸入的日曆計算。七日及十五日期限只在末日遇上指定情況時順延。十個辦公日則逐日剔除指定日子。日曆不足時保留判斷。模型不處理法院辦事處、實際天氣及假期資料、法律責任或罰則。
