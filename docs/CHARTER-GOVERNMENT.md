# Political structure · 政治體制

[Chapter IV in English](https://www.basiclaw.gov.hk/en/basiclaw/chapter4.html) and [《基本法》第四章中文本](https://www.basiclaw.gov.hk/tc/basiclaw/chapter4.html) supply Articles 43–104. [CharterGovernment.lean](../HKLaw/CharterGovernment.lean) gives each article at least one executable reading. Its 192 entries include 11 explicitly labelled readings from the two interpretations linked by the chapter. One institution, procedure or choice of assumptions can produce several entries. The count measures how the model divides the text.

第四章共六十二條，全部均有可執行的規則。每個結果只說明所給事實是否符合某一項規則。權力成立仍須由有關機關行使，義務成立亦不能證明當事人已履行義務。帶有 `i18-`、`i27-` 的項目分別來自下列兩份解釋。

## A vote of 30 out of 45 · 三十票的兩種結果

Assume 90 members in all, 45 present and 30 in support. The meeting meets Article 75's minimum. With misbehaviour established and a censure vote, Article 79(7) counts the **members present**. The duty of the President to declare loss of qualification engages. For the impeachment motion in Article 73(9), even with the committee's finding supplied, 30 votes fall short of two thirds of **all members**. Referral for a central decision is a separate step from removal.

假設全體議員九十人、出席四十五人、贊成三十人。第七十五條的法定人數已達到。如有行為不檢的事實，按第七十九條第（七）項，譴責票數達到出席議員的三分之二，立法會主席須作出喪失資格的宣告。第七十三條第（九）項的彈劾案須獲全體議員的三分之二多數通過，即使調查委員會認為證據充足，三十票仍然不足。

```lean
import HKLaw.CharterGovernment
open HKLaw.Charter

def vote : World :=
  { facts := [("misbehaviour", true), ("mandatedCommitteeFindsSufficientEvidence", true)]
    numbers := [("allMembers", 90), ("membersPresent", 45), ("censureYes", 30), ("impeachmentYes", 30)] }

#eval run government 75 "quorum" vote        -- some .engaged
#eval run government 79 "censure" vote       -- some .engaged
#eval run government 73 "impeachment" vote   -- some .outside
#eval run government 79 "absence" { numbers := [("consecutiveMonthsAbsentFromMeetings", 3)] }
-- some .unknown
#check chiefExecutiveQualifications
```

The last result needs the President's consent and the reason for absence to be assessed. A single established exception gives `.excluded`. To engage the declaration duty here, both exceptions must be false. Missing a fact leaves it unknown. Use one observation per key and make all facts refer to the same case and procedural stage.

Three controls protect the differences between related provisions. Under Articles 52(1) and 79(1), assess inability to discharge the particular office and the serious illness or other cause separately. Temporary inability under Article 53 alone leaves resignation unresolved. In Article 67 include the exceptional candidate in the count, so zero cannot establish qualification for that route. Under the Article 104 interpretation, a purported oath amounting to deemed refusal is invalid. The separate administrative finding of invalidity also bars assumption of office and is the input to the retaking test.

第 53 條的短期不能履職，單憑這一點不能判斷是否須按第 52 條辭職。第 67 條的例外名額計算包括該名候選人。第 104 條的試算區分視作拒絕宣誓與監誓人確定宣誓無效。

連續三個月缺席，仍要核實有否獲得主席同意或有合理解釋。任何一項獲證實，該例外即適用。沒有資料不能當作沒有同意或沒有合理解釋。

## What the inputs mean · 各節的適用範圍

| Articles | Entries | How to read them |
| --- | ---: | --- |
| 43–58 行政長官 | 67 | Article 44 uses completed years of age and continuous ordinary Hong Kong residence. Nationality, permanent residence and foreign right of abode are separate. Article 48(5) and Article 101 share an enumerated list of posts. Articles 49–52 distinguish return, repassage, refusal to sign, refusal of a budget or another important bill, consultations, dissolution and renewed deadlock. |
| 59–65 行政機關 | 19 | Government powers remain separate from duties to LegCo. Article 64's implementation duty requires both passage by LegCo and the law being in force. |
| 66–79 立法機關 | 46 | Article 67 counts the union of non-Chinese members and members with foreign right of abode once, including the proposed candidate. Article 73(9) uses at least one quarter of all members to initiate the charge. The investigation motion and the committee's assessment are independent observations. Article 74 policy consent does not remove the separate subject restrictions. |
| 80–96 司法機關 | 32 | Article 89 distinguishes three local judges on a tribunal appointed by the CFA Chief Justice from five on a tribunal appointed by the CE for the Chief Justice. Article 90's personal qualifications apply to two chief posts. Endorsement and reporting also concern every other CFA judge. Read these requirements together with Articles 88–89. |
| 97–98 區域組織 | 3 | The body must be outside the organs of political power. Consultation and services are alternative functions. Its legal powers and formation require legislation. |
| 99–104 公務人員 | 25 | Article 99's rank and foreign-service exceptions concern departmental public servants. Adviser or specialist status alone does not establish public service. Reserved posts retain Article 101 qualifications. Articles 93 and 102 include earlier retirees, qualifying departures and dependants regardless of nationality or residence. No pension amount is calculated. |

The date windows in Articles 49, 53 and 70 use calendar months. The model leaves dates, office availability, incapacity, valid reasons, legal procedure and the contents of a measure to evidence. Article 50's consultation requirement is tested independently of Article 56's exceptions. For Article 72(2), the English text refers to government bills and the Chinese uses 政府提出的議案. The priority rule tests a government bill without deciding the scope for any other item. For Article 79(6)–(7), assume a plenary meeting and apply Article 75. See the separate [constitutional proofs](../HKLaw/Constitution.lean) and [electoral arithmetic](ANNEX.md). Objectives in Articles 45 and 68 describe an aim. The operative electoral methods are in the annexes.

## Two interpretation notes · 兩份解釋

- **Article 53(2)** · [文件十八，2005年4月27日](https://www.basiclaw.gov.hk/filemanager/content/tc/files/basiclawtext/basiclawtext_doc18.pdf) · [English translation, pp. 1–2](https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclawtext_doc18.pdf). A vacancy and short incapacity both invoke the same temporary order. Selection and the successor's term use the applicable Article 45 method. The remainder-of-term example is confined to the pre-2007 committee arrangement described in the interpretation. Do not infer a current successor's term from that example or automatically apply Article 46's ordinary five years.
- **Article 104** · [文件二十七，2016年11月7日](https://www.basiclaw.gov.hk/filemanager/content/tc/files/basiclawtext/basiclawtext_doc27.pdf) · [English translation, pp. 1–3](https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclawtext_doc27.pdf). The office flags refer to the office in question, including the office sought by a candidate. The clauses distinguish the two commitments, candidacy, the manner of taking the oath, refusal, supervision, an invalidity determination, retaking and later responsibility. The input about deliberately changing the prescribed words requires intent. A mere textual mismatch is insufficient evidence of that fact.

兩份解釋的英譯本均供參考。行政長官缺位時須依法選出繼任人，代理職務的次序與繼任人的任期分開處理。宣誓規則亦分開處理拒絕宣誓、監誓人確定宣誓無效及其後違反誓言。模型不能單憑文字差異認定故意、真誠與否或法律責任。
