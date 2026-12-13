# A special resolution, a filing and an effective date · 特別決議、交付通知與生效日期

[Cap. 622 s. 107](https://www.elegislation.gov.hk/hk/cap622/s107) · [Companies Registry guide](https://www.cr.gov.hk/en/services/change-company-name.htm) · [Test the delivery rule](../site/rules.html#en/Cap622/107/deliver) · [Lean](../HKLaw/CompanyName.lean)

**A name-change resolution does not supply the date of a change-of-name certificate.** The model keeps those events apart. It also separates the duty to deliver a notice, the deadline, a legally established contravention and the question of who may be responsible.

**通過更名的特別決議，並不能得知更改名稱證明書的發出日期。** 模型把這兩個事件分開處理。交付通知的義務、期限、是否違反規定及誰人需要負責，亦各有自己的前提。

| Question · 問題 | Test · 測試 |
| --- | --- |
| May this name be registered? · 擬用名稱可否註冊？ | [Section 100](https://www.elegislation.gov.hk/hk/cap622/s100) has several restrictions. The Part 17A exception in the model concerns the identical indexed name condition. Prior approval addresses the separate s. 100(2) restrictions. [Section 101](https://www.elegislation.gov.hk/hk/cap622/s101) concerns expressions specified by order. |
| Was a valid special resolution passed? · 有否通過有效的特別決議？ | The event starts the delivery test under s. 107(2). The applicant must establish its validity. |
| Has the name changed? · 更名何時生效？ | The model of s. 107(4) follows the certificate issue date. The test under s. 107(5) concerns continuity of rights, obligations and proceedings. |
| Who is affected by a contravention? · 誰會受違反規定所影響？ | The corporate branch differs from the [responsible-person test](CORPORATE.md). [Section 3](https://www.elegislation.gov.hk/hk/cap622/s3) requires qualification and conduct in relation to the same contravention, including the possible intermediary route. |

### A calendar experiment · 日曆試驗

In both XML editions of 16 November 2026, the [paired model](NORMS.md) recovers the duty and the 15-day period. Assume a valid resolution, verified application of [Cap. 1 s. 71](DAYS.md) without contrary intention and an ordinary filing. Set day 0 at passage, day 15 to a public holiday, day 16 to a day with the relevant black rainstorm warning and day 17 to a clear day. All of these calendar facts are hypothetical.

| Evidence supplied · 假設資料 | Timing · 期限判斷 | Separate s. 107(6) question |
| --- | --- | --- |
| First valid delivery on day 17 · 第 17 日有效交付 | In time | No affirmative late-delivery route |
| First valid delivery on day 18 · 第 18 日才有效交付 | Late | Unknown without an independently confirmed contravention |
| No delivery through day 16 · 至第 16 日仍未交付 | Unknown | The evidence ends too early |
| No delivery through day 17 · 第 17 日完結仍未交付 | Late | With contravention independently confirmed, the company limb is reached |
| No reliable calendar for day 16 · 第 16 日資料欠缺 | Unknown | No default clear day |

The day-18 example can satisfy the timing comparison without establishing an offence. Even with an established contravention, an officer title alone leaves the person branch open. The [corporate model](../HKLaw/CorporateBreach.lean) represents the level and the additional daily limb separately. A level or rate is a statutory parameter. A court's sentence and the number of qualifying days remain open.

上述例子假設第 15 日為公眾假期，第 16 日有相關黑色暴雨警告，第 17 日無延後因素。在這些假設下，第 17 日交付仍屬期限內，第 18 日才交付則逾時。僅有截至第 16 日仍未交付的資料，不能推斷第 17 日的情況。證明逾時之後，仍須另行確認違反規定、個人的角色和行為以及有否持續。模型不計算個案判刑。

```lean
import HKLaw.CompanyName
open HKLaw.CompanyName HKLaw.Norms

#eval noticeEnd hypothetical (some false) shifted
#eval lateNotice hypothetical (some false) shifted (.firstValid 18)
#eval (route107 hypothetical (some false) shifted (.firstValid 18) none .company).trigger
#print axioms HKLaw.CompanyName.companyTrigger
#print axioms HKLaw.CompanyName.approval_is_not_general
```

`companyTrigger` proves a necessary and sufficient condition for the specific company route. `separateEvidence` checks the missing-proof and individual-role controls. `date_of_direction` tests both sides of 10 December 2010 for the specified former directions. The reader currently holds 16 readings at four sections. The registration workflow, administrative requirements and any other rights or restrictions must be checked with the appropriate sources.
