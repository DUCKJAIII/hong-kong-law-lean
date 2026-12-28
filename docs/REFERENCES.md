# What does a cross-reference import? · 條文引用了甚麼？

Suppose an employer gives 47 hours’ notice of an alternative holiday. Does the 48-hour rule still apply when the original day off comes from a different subsection? Now consider a contract terminated without payment in lieu of notice. Can the amount that *would* have been payable still measure damages? These two questions illustrate why finding a reference is only the first step.

僱主在另定假日前 47 小時才發出通知。如果原應給予的假日由另一款規定，48 小時的要求是否仍然適用？又如一方終止合約時沒有支付代通知金，可否用假設依法終止合約時應付的金額來衡量損害賠償？要回答這兩個問題，先要辨明條文引用了哪些規定。

[Lean definitions · 定義](../HKLaw/References.lean)　[Employment · 僱傭](../HKLaw/Incorporation.lean)　[Basic Law · 基本法](../HKLaw/Constitution.lean)　[Review table · 分類表](../data/readings.tsv)

## Two readings · 兩種讀法

Let **S** be the conditions held fixed in the comparison, **T** the additional requirements of the provision being cited, and **E** the result being borrowed. Adapt **T** to the new situation before testing it. **E** might be permission to act, a sum or an ordered list of offices.

**S** 是兩種讀法都保留的條件，**T** 是被引用條文中有待比較的附加條件，**E** 是被引用的法律效果。先按新情境調整 **T**，再檢查條件是否符合。**E** 可以是一項許可、一個金額或一個職位次序。

| Analytical label · 分析用語 | Lean | When does this route supply E? · 何時透過這項引用取得 E？ |
| --- | --- | --- |
| **Rechtsgrundverweisung** · 法律原因引用 | `.ground` | Both S and T hold. 引入適用條件及法律效果，S 和 T 均須符合。 |
| **Rechtsfolgenverweisung** · 法律後果引用 | `.consequence` | S holds. 只引入法律效果，符合 S 即可。 |

The names come from the German Federal Ministry of Justice’s [*Handbuch der Rechtsförmlichkeit*, 4th ed., § 3.2, para. 98, p. 86](https://www.bmjv.de/SharedDocs/Publikationen/DE/Fachpublikationen/Handbuch_der_Rechtsfoermlichkeit_4.pdf?__blob=publicationFile&v=1#page=86). We use them to formulate competing hypotheses. Hong Kong law supplies the authority for interpreting each provision.

兩個名稱借自德國聯邦司法部的立法手冊，方便比較不同的解讀。這項分類本身不會產生香港法上的推定。個別條文的解釋須以香港適用的法律為依據。

| S | T | `.ground` | `.consequence` |
| --- | --- | --- | --- |
| `false` | `false` | `none` | `none` |
| `false` | `true` | `none` | `none` |
| **`true`** | **`false`** | **`none`** | **`some E`** |
| `true` | `true` | `some E` | `some E` |

**Only the highlighted case distinguishes the readings.** `Reading.differ_iff` proves this for any fixed result. If S always implies T in the cases examined, the two outputs always agree (`agree_on_domain_iff`). If only some conditions apply, separate the retained and omitted conditions. For requirements joined by “and”, `partial_between` bounds the intermediate test.

**只有粗體一行能區分兩種讀法。** `Reading.differ_iff` 對任何給定的效果都成立。若所有受檢驗的個案一旦符合 S 就必定符合 T，單憑結果便無法分辨兩者。若只引入部分條件，可將各項須同時成立的條件分成保留和略去兩組，再用 `partial_between` 比較三種讀法的適用範圍。

## 1 · Alternative holidays · 另定假日

**[Employment Ordinance (Cap. 57)](https://www.elegislation.gov.hk/hk/cap57), s. 39(2A) → (2) · 法律原因引用**

Section 39(2A) applies subsection (2) to a holiday required under subsection (4), for example following a clash with a rest day. Use the day established under (4) as the reference date. An employer choosing an alternative holiday under this route must meet the adapted conditions in (2). See the [statutory extract in the 2021 LegCo brief, Annex C](https://www.legco.gov.hk/yr20-21/english/bills/brief/b202103051_brf.pdf#page=10) and the [Labour Department’s holiday FAQ, Q4 and Q6](https://www.labour.gov.hk/eng/faq/cap57f_whole.htm).

《僱傭條例》第 39(2A) 條使第 (2) 款適用於第 (4) 款規定須給予的假日，例如法定假日適逢休息日而須另給的假日。以第 (4) 款所定的假日為基準，僱主按這途徑給予另定假日，仍須符合第 (2) 款的相關條件。參閱[二〇二一年立法會參考資料摘要附件 C 第 1 至 2 頁所載條文](https://www.legco.gov.hk/yr20-21/chinese/bills/brief/b202103051_brf.pdf#page=9)及[勞工處常見問題第 4 及第 6 題](https://www.labour.gov.hk/tc/faq/cap57f_whole.htm)。

| Input · 輸入 | What to establish · 須確定的事實 |
| --- | --- |
| `holidayUnder39_4` | The original entitlement under (4) is established. 已確定屬第 (4) 款所指的假日。 |
| `distanceDays` | The chosen day is 1–60 days before or after that date. 所選日期在該日前後 1 至 60 天內。 |
| `statutoryOrSubstituted` | Must be false. 待選日期不得是法定假日或代替假日。 |
| `properNoticeMethod` | The employer identifies the day orally or in writing to the employee, or posts a notice conspicuously at the workplace. 僱主口頭或書面告知僱員所選日期，或在僱傭地點顯眼處張貼通知。 |
| `hoursBeforeEarlierDay` | At least 48 hours before whichever day comes first. 須在兩個日期中較早的一天至少 48 小時前通知。 |

At 60 days and 48 hours the test passes. Reducing notice to 47 hours changes the answer. The effects-only test would miss that change. The dates and notice facts are inputs. The function leaves holiday pay and the separately agreed **substituted holiday** under (3) outside its scope.

相隔 60 天、提前 48 小時通知，並符合其餘條件，便通過測試。改為 47 小時即不通過，只引用效果的讀法則無法反映這個差別。日期和通知事實由使用者提供。假日薪酬及第 (3) 款由雙方議定的**代替假日**另行處理。

## 2 · Damages on termination · 終止合約的損害賠償

**[Cap. 57](https://www.elegislation.gov.hk/hk/cap57), s. 8A(1) → s. 7 · 法律後果引用**

The repeated reference to s. 7 does two jobs. First check that the contract was terminated otherwise than in accordance with either s. 6 or s. 7. Then measure the terminating party’s payment to the other party by the wages that would have been payable on a hypothetical s. 7 termination. Requiring actual compliance with s. 7 at this second step would contradict the first step. See [Employment (Amendment) Ordinance 2007, ss. 3–4](https://www.legco.gov.hk/yr06-07/english/ord/ord007-07-e.pdf#page=4).

第 8A(1) 條兩次提及第 7 條，作用各異。第一步先確定合約既非按照第 6 條，亦非按照第 7 條終止。第二步才假設合約依第 7 條終止，以當時本須支付的工資額，釐定終止合約一方須付給對方的款項。如果第二步要求實際上已依第 7 條終止合約，便會與第一步矛盾。可對照[《僱傭條例》第 7、8 及 8A 條](https://www.elegislation.gov.hk/hk/cap57)。

- **Assume the remaining legal conditions have been checked.** `within8A1Otherwise` covers matters such as waiver under s. 8 and rights under ss. 9, 10 and 11(2). Section 8A(2) separately addresses early termination after proper notice.
- **其餘法律條件須先行核實。** `within8A1Otherwise` 涵蓋第 8 條涉及的放棄權利及第 9、10、11(2) 條下的權利等問題。給予適當通知後在通知期屆滿前終止合約的情況，須另看第 8A(2) 條。
- **Supply the hypothetical amount.** For an illustrative 12,345 units, `amount8A1` returns `some 12345`. It does no payroll calculation. For the s. 7 averages in s. 8A(3), `averageReferenceDate` uses the termination date if no termination notice was given.
- **假設金額由使用者提供。** 若輸入 12,345 個單位，結果為 `some 12345`。程式不會自行計算工資。就第 8A(3) 條所指的平均工資計算而言，如沒有給予終止合約通知，`averageReferenceDate` 便採用合約終止日期。

## 3 · A returned bill · 發回重議的法案

**[Basic Law, Arts. 49 → 50](https://www.basiclaw.gov.hk/en/basiclaw/chapter4.html) · [《基本法》第四十九、五十條](https://www.basiclaw.gov.hk/tc/basiclaw/chapter4.html) · 法律原因引用**

Assume a valid return for reconsideration under Article 49. The Chief Executive’s judgment about Hong Kong’s overall interests and the three-month return period are outside the calculation. If at least two-thirds of **all** members pass the original bill again, Article 49 requires signature and promulgation within one month or action under Article 50.

假設行政長官已依第四十九條有效發回法案重議。模型不會判斷法案是否符合香港整體利益，亦不核算三個月的發回期限。若立法會以不少於**全體議員**三分之二多數再次通過原案，行政長官須在一個月內簽署公布，或按第五十條辦理。

For this comparison, **S includes the refusal to sign from Article 50** to isolate one branch. **T** asks whether consultations have failed to produce consensus, the Executive Council has been consulted before dissolution, and the Chief Executive has yet to dissolve the Council in this term of office. **E** is permission to dissolve the Legislative Council.

本例只比較拒絕簽署的情況，故把**第五十條的拒簽事實也列入 S**。T 檢查經協商仍未能取得一致意見、解散前已徵詢行政會議的意見，以及行政長官在本身該任期內尚未解散過立法會。E 是行政長官可行使的解散權。

With 60 of 90 members in favour and both consultation tests satisfied, an earlier dissolution in the same term makes `.ground` fail. The `.consequence` result merely shows what the test loses by discarding T. Article 50 expressly limits dissolution and Article 56 also addresses Executive Council consultation. This two-way comparison isolates the returned-bill link; `Constitution.lean` models the budget or other important bill branch and the post-dissolution Article 52 resignation conditions separately, while leaving the actual exercise of discretion outside the predicates.

假設 90 名議員中有 60 名贊成，兩項協商和徵詢要求亦已符合。若同一任期內已解散立法會一次，`.ground` 便不通過。切換為 `.consequence` 只用來顯示略去 T 的影響。第五十條明文限制解散次數，第五十六條亦有關於徵詢行政會議的規定。此處的二分比較只針對發回法案路徑；財政預算案或其他重要法案的另一途徑，以及解散後第五十二條下的辭職條件，在 `Constitution.lean` 另行建模，並同樣不代為行使酌情權。

## 4 · Vacancy and acting order · 缺位與代理次序

**[Basic Law, Art. 53(2), second sentence → 53(1)](https://www.basiclaw.gov.hk/en/basiclaw/chapter4.html) · [《基本法》第五十三條第二款第二句引用第一款](https://www.basiclaw.gov.hk/tc/basiclaw/chapter4.html) · 法律後果引用**

The first paragraph provides for short inability to perform duties. The second supplies a different trigger, vacancy. We carry over the order of offices for temporary performance of duties. In `Situation` a vacancy and an incumbent’s short inability are mutually exclusive. Requiring both would leave every vacancy without an output in this model.

第一款處理行政長官短期不能履行職務的情況。第二款以缺位為獨立條件，沿用第一款的臨時代理次序。`Situation` 把缺位和在任者短期不能履職設定為互斥狀態。若要求兩者同時成立，模型便會對所有缺位情況都不產生結果。

| Model · 模型 | Office in order · 代理次序 |
| --- | --- |
| `.administration` | 1 · Chief Secretary for Administration · 政務司司長 |
| `.finance` | 2 · Financial Secretary · 財政司司長 |
| `.justice` | 3 · Secretary for Justice · 律政司司長 |

The table uses the office titles in government practice. Article 53’s English text uses “Administrative Secretary” and “Secretary of Justice”. `actingOffice` takes the availability of each substantive office holder as an input. If all three inputs are false, the search ends at `none`. That tells us only that the list is exhausted.

上表採用政府實務中的職銜。《基本法》中文文本列作政務司長、財政司長、律政司長。`actingOffice` 須由使用者輸入各正任官員能否代理。若三者均不能代理，`none` 只表示已查畢這份名單。

### What happened in 2005? · 二〇〇五年的實際記錄

| Date · 日期 | Official record · 官方記錄 | Model input and result · 輸入及結果 |
| --- | --- | --- |
| 12 Mar 2005 | The vacancy took effect. Donald Tsang, Chief Secretary for Administration, announced he would assume the duties. 行政長官缺位，政務司司長曾蔭權宣布代理職務。[EAC report, §§ 1.1–1.2](https://www.eac.hk/pdf/chief/en/2005_CE_Report/Fulltext.pdf#page=2) · [Remarks · 談話](https://www.info.gov.hk/gia/general/200503/12/03120300.htm) | `.vacant true … …` → `.administration` |
| 25 May 2005 | Tsang went on leave after tendering his resignation. Financial Secretary Henry Tang became Acting Chief Executive. Michael Suen acted as Chief Secretary for Administration. 曾蔭權呈辭後休假，財政司司長唐英年署理行政長官，孫明揚署理政務司司長。[Statement · 聲明](https://www.info.gov.hk/gia/general/200505/25/05250244.htm) · [Remarks · 談話](https://www.info.gov.hk/gia/general/200505/25/05250310.htm) | `.vacant false true …` → `.finance` |

The announcements document executive practice. `vacancy_practice_2005` proves that these assumed availability inputs reproduce the reported order regardless of the remaining flags. The announcements do not settle every possible succession question.

公告記錄當年的行政實務。`vacancy_practice_2005` 證明，按表中假設的可代理狀況，無論餘下各項輸入為何，模型都會重現所記錄的次序。其他代理情境仍須另行分析。

Article 53(2)’s **first sentence** separately calls for selection of a new Chief Executive within six months under Article 45. The [NPC Standing Committee’s interpretation of 27 April 2005](https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclawtext_doc18.pdf) concerns selection and the successor’s term. Its subject is distinct from the acting order.

第五十三條第二款**第一句**另規定須在六個月內依第四十五條產生新的行政長官。[全國人大常委會二〇〇五年四月二十七日的解釋](https://www.basiclaw.gov.hk/filemanager/content/tc/files/basiclawtext/basiclawtext_doc18.pdf)針對新行政長官的產生辦法及任期。缺位期間的職務代理見第二句。

## Try the examples · 試算

Run `lake build` at the repository root. Open a Lean file in the project and evaluate the following lines. The comments give the expected results.

在專案根目錄執行 `lake build`，然後在專案內開啟 Lean 檔案，逐行試算。註釋列出預期結果。

```lean
import HKLaw.Incorporation
import HKLaw.Constitution

open HKLaw HKLaw.Incorporation HKLaw.Constitution

#eval alternative39_2A .ground ⟨true, 60, false, true, 48⟩  -- true
#eval alternative39_2A .ground ⟨true, 60, false, true, 47⟩  -- false
#eval amount8A1 .consequence ⟨false, false, true⟩ 12345     -- some 12345
#eval amount8A1 .ground ⟨false, false, true⟩ 12345          -- none
#eval dissolutionRoute .ground ⟨true, 90, 60, true, true, true, true⟩  -- false
#eval mustResign52 ⟨false, some .returnedBillTwiceRefused, true, 90, 60, true, false⟩  -- true
#eval memberMayIntroduce74 ⟨true, false, false, false, true, false⟩  -- false
#eval memberMayIntroduce74 ⟨true, false, false, false, true, true⟩   -- true
#eval actingOffice .vacant false true false == some .finance  -- true
#eval evaluateRole .procedure true false  -- none
#eval evaluateRole .ground true false     -- some false
```

In `evaluateRole`, `none` means the reference was left outside this two-way test. In `Reading.applyTo`, `none` means the tested route yielded no result. `some 0` records an actual zero. Other legal routes remain open to separate analysis.

`evaluateRole` 的 `none` 表示這項引用不作二分測試。`Reading.applyTo` 的 `none` 表示所測途徑沒有產生結果。`some 0` 則表示已得出零這個數值。其他法律途徑須另行考慮。

## How to review a classification · 如何覆核分類

1. **Locate the text.** [Article 11](https://www.basiclaw.gov.hk/en/basiclaw/chapter1.html) points to Article 31 of the PRC Constitution. [Basic Law Article 31](https://www.basiclaw.gov.hk/en/basiclaw/chapter3.html) addresses freedom of movement. Check the instrument, date, paragraph and both languages before assigning a role.

   **核對出處。** 第十一條所指的是《中華人民共和國憲法》第三十一條。《基本法》第三十一條則涉及遷徙自由。分類前先核對法例、日期、條款層次及中英文文本。
2. **Record what the reference does.** [Article 18](https://www.basiclaw.gov.hk/en/basiclaw/chapter2.html) uses Annex III both to identify the ordinary list of national laws and to provide for changes to that list. [Article 24](https://www.basiclaw.gov.hk/en/basiclaw/chapter3.html) uses some categories in both inclusion and exclusion clauses. A single source–target pair can therefore be `mixed`. For category (3), also read the [1999 interpretation, pp. 2–3](https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclawtext_doc15.pdf#page=2). The [timeline](../data/timeline.json) provides selected historical context.

   **記下引用的作用。** 第十八條引用附件三，既指明通常適用的全國性法律清單，亦規定如何增減項目。第二十四條的部分居民類別同時用於納入和排除的條款。相同出處和目標可有多種作用，故可標作 `mixed`。涉及第（三）項時，須兼讀[一九九九年釋法](https://www.basiclaw.gov.hk/filemanager/content/tc/files/basiclawtext/basiclawtext_doc15.pdf)。[時間表](../data/timeline.json)列出部分相關歷史事件。
3. **Test a disputed condition.** Hold S and E fixed. Find facts satisfying S but failing T. Record who established each fact, how T was adapted, and any independent rule that still governs the outcome.

   **檢驗有爭議的條件。** 固定 S 和 E，找出符合 S 卻不符合 T 的事實組合。記錄誰核實各項事實、如何調整 T，以及還有哪些規定可獨立適用。

### Hong Kong sources and their weight · 香港法源及其作用

**Local ordinances.** Under [Cap. 1, ss. 10B and 19](https://www.elegislation.gov.hk/hk/cap1), the authentic Chinese and English texts have equal authority and are presumed to have the same meaning. Read the language in context and in light of the purpose. If ordinary interpretive rules leave a difference unresolved, adopt the meaning that best reconciles the texts having regard to the ordinance’s object and purposes. See the Department of Justice’s [bilingual legislation reply](https://www.doj.gov.hk/en/community_engagement/press/20231101_pr1.html) and [overview of Cap. 1, p. 12](https://www.doj.gov.hk/en/publications/pdf/ldd20101118e.pdf#page=12).

**本地條例。** 根據[《釋義及通則條例》第 10B、19 條](https://www.elegislation.gov.hk/hk/cap1)，中、英文本同等真確，推定具有相同意義。須結合上文下理及立法目的理解用語。如通常的解釋規則仍未能消除歧異，須顧及條例的目的及作用，採用最能協調兩個文本的意義。參閱[律政司就法例中英文本用詞的答覆](https://www.info.gov.hk/gia/general/202311/01/P2023110100613.htm)。

**Basic Law.** The [decision of 28 June 1990](https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclawtext_doc12.pdf) gives the approved English text equal authenticity and specifies that the Chinese text prevails if meanings diverge. [Article 158](https://www.basiclaw.gov.hk/en/basiclaw/chapter8.html) governs the interpretation power of the NPC Standing Committee, interpretation by Hong Kong courts in adjudication and the circumstances requiring referral. The Constitutional and Mainland Affairs Bureau’s [Basic Law site](https://www.basiclaw.gov.hk/en/notices/index.html) provides the materials linked here.

**《基本法》。** [一九九〇年六月二十八日的決定](https://www.basiclaw.gov.hk/filemanager/content/tc/files/basiclawtext/basiclawtext_doc12.pdf)確認獲審定的英文文本與中文文本同等作準，兩者詞義有出入時以中文文本為準。[第一百五十八條](https://www.basiclaw.gov.hk/tc/basiclaw/chapter8.html)規定全國人大常委會的解釋權、香港法院在審案時的解釋權限和須提請解釋的情況。以上《基本法》資料取自政制及內地事務局的網站。

**Limits.** A source link establishes where to check a text. A record of events supports a historical claim. The classification and the choice of inputs are open to review. Lean proves consequences of those choices. For a live matter, verify the legislation in force on the relevant date, applicable interpretations and judgments, and the facts of the case.

**限制。** 法源連結供核對條文，事件記錄支持歷史陳述。分類和輸入假設均可覆核，Lean 證明按這些設定可得出的結論。處理實際個案時，須核實相關日期有效的法例、適用的解釋和判決，以及個案事實。
