# Basic Law Articles 105–160 · 基本法第一百零五至一百六十條

[Read the rules and proofs](../HKLaw/CharterEconomy.lean) · [Evaluation model](../HKLaw/Charter.lean)

The list `HKLaw.Charter.economy` contains **169 separately addressable readings across all 56 articles**. The name comes from the first chapter in this group. The last three chapters cover external affairs, interpretation, amendment and continuity. The sources are the two official texts linked below.

| Articles | Chapter · 章 | Readings | Sources |
| --- | --- | ---: | --- |
| 105–135 | V · Economy · 經濟 | 83 | [English](https://www.basiclaw.gov.hk/en/basiclaw/chapter5.html) · [中文](https://www.basiclaw.gov.hk/tc/basiclaw/chapter5.html) |
| 136–149 | VI · Education, health, culture and social affairs · 教育、衞生、文化及社會事務等 | 40 | [English](https://www.basiclaw.gov.hk/en/basiclaw/chapter6.html) · [中文](https://www.basiclaw.gov.hk/tc/basiclaw/chapter6.html) |
| 150–157 | VII · External affairs · 對外事務 | 25 | [English](https://www.basiclaw.gov.hk/en/basiclaw/chapter7.html) · [中文](https://www.basiclaw.gov.hk/tc/basiclaw/chapter7.html) |
| 158–159 | VIII · Interpretation and amendment · 解釋和修改 | 17 | [English](https://www.basiclaw.gov.hk/en/basiclaw/chapter8.html) · [中文](https://www.basiclaw.gov.hk/tc/basiclaw/chapter8.html) |
| 160 | IX · Supplementary provisions · 附則 | 4 | [English](https://www.basiclaw.gov.hk/en/basiclaw/chapter9.html) · [中文](https://www.basiclaw.gov.hk/tc/basiclaw/chapter9.html) |

## What one result means · 如何解讀

The article number and slug select a reading. A world supplies observations about one case, person, instrument or route. An engaged prohibition identifies the act prohibited. An engaged duty identifies what is required. Neither result establishes performance, breach or entitlement to a remedy. Where a rule names a power, a separate procedure may also apply. A declaration or continuing duty can have no factual precondition.

Each example below calls the actual list. The variables `votes` and `proceeding` are the same fixtures used in the kernel proofs. Evaluate these expressions in a Lean file after building the library.

```lean
import HKLaw.CharterEconomy
open HKLaw.Charter HKLaw.Charter.EconomyExamples

#eval run economy 159 "regional-submission" (votes 24 60 true)   -- some .engaged
#eval run economy 159 "regional-submission" (votes 24 59 true)   -- some .outside
#eval run economy 158 "refer-before-final" (proceeding true false) -- some .engaged
#eval run economy 160 "continuing-validity"
  { facts := [("contract", true), ("validUnderFormerHKLaw", true)] } -- some .unknown
```

- **105–119.** A lawful taking of an owner's property raises distinct issues of value, payment timing and convertibility. The model takes ownership and lawful deprivation as facts. It performs no valuation. Article 107's budget aims are distinguished from a numerical spending cap. For Article 111 the reserve is a requirement on issuance. Authorising a designated bank involves separate judgments about soundness and stability.
- **120–123.** Supply real calendar dates as integers in YYYYMMDD order. A date describes a whole day. The reader must validate it. For one event, distinguish a grant, a decision and a renewal. A pre-establishment decision alone can count under 120. The Article 121 reading follows the Chinese separation of grants from renewals without an original renewal right. Its grant or renewal window includes 27 May 1985 and 30 June 1997. Expiry must be later than 30 June 1997 and on or before 30 June 2047. For an assessment from 1 July 1997, supply `leaseStillInForceAtAssessment` separately after checking the actual term, extensions and any holding over.
- **122.** The relevant lessee is the holder on 30 June 1984 or the recipient of a later small-house grant. The 1898 residence and male-line descent inputs concern that lessee. Check both the current holder and uninterrupted holding in a qualifying capacity. A later transfer back to a descendant alone cannot establish `qualifyingHoldingUninterrupted`. The three percent Article 121 baseline remains subject to Article 122. The two readings can engage together.
- **Actual rent.** Check the lease and [Cap. 515](https://www.elegislation.gov.hk/hk/cap515!en), especially sections 4–6. These address exemptions for specific interests, established villages, start dates, extensions, holding over and responsibility for payment. See the Rating and Valuation Department's [Government rent guidance](https://www.rvd.gov.hk/en/our_services/government_rent.html) and [questions about concessions and extensions](https://www.rvd.gov.hk/en/faqs/government_rent.html). The evaluator neither determines the applicable lease terms nor calculates a demand.
- **124–135.** Article 132 concerns two directions of service with an intermediate stop. In 133 the three central authorisations are distinct. A scheduled Hong Kong service with a mainland leg falls outside the final paragraph's specified class. For 134, the central duty to grant authority differs from an actual regional licensing decision. The route exception affects the foreign permit branch. Supply each of `serviceToMainland`, `serviceFromMainland` and `serviceViaMainland` to establish that all three are false.
- **136–149.** The policy, institutional and individual provisions have different actors. Article 141's compliance condition concerns religious activities. Its separate belief and internal-affairs protections have their own readings. Article 142 distinguishes retaining qualifications, retaining recognition of bodies, and recognising new professions or bodies after consultation. Open-ended fields and compliance with local rules are factual inputs.
- **150–157.** Under 152, participation through a PRC delegation and attendance in another capacity are alternatives. The latter requires permission from both the central government and the forum. The two continuation duties distinguish PRC membership from existing Hong Kong participation. For 154, Chinese citizenship and holding a permanent identity card determine the passport class. Other lawful residents have a separate document route. A travel document's geographic validity says nothing about admission by a destination.
- **158.** The referral example fixes a pending final judgment, a necessary interpretation concerning central responsibility or central–regional relations, and its effect on judgment. Appealability and materiality each change the result. A referral proceeds through the Court of Final Appeal. The model does not decide how a court classifies a provision or when an appeal is available.
- **159.** The hypothetical delegations have 36 Hong Kong NPC deputies and 90 Legislative Council members. Each denominator is the whole relevant group. The minimum consents here are 24 and 60 respectively, together with the Chief Executive's consent. The example with 37 of 36 deputies is unknown. These inputs concern submission by the Hong Kong delegation only. Committee consideration, the NPC's amendment power and the constraint concerning established basic policies remain separate.
- **160.** At establishment the exception to adoption turns on an NPC Standing Committee declaration. Later discovery of a conflict raises a separate procedure. For a previously valid contract or other listed interest, incompatibility itself is the exception. An unresolved conflict question leaves continued validity unknown.

## Article 158

**Who benefits from an earlier order?** In [*Ng Siu Tung & Others v Director of Immigration* (2002) 5 HKCFAR 1, [27]–[30], [36]–[38]](https://www.doj.gov.hk/en/publications/pdf/Basic_Law_Selected_Drafting_Materials_and_Significant_Cases_Vol_2_en.pdf#page=133), the Court of Final Appeal distinguished finality between parties from the effect of a precedent in later litigation. The case concerned an interpretation by the NPC Standing Committee under [Article 158](https://www.basiclaw.gov.hk/en/basiclaw/chapter8.html).

Fix an unappealable order determining rights before the interpretation. For someone who was not a party in their own right, change only whether a representative party covered them under a court order.

```lean
import HKLaw.CharterEconomy
open HKLaw.Charter HKLaw.Charter.EconomyExamples

#eval run economy 158 "prior-judgments" (earlierOrderFor false (some true))  -- some .engaged
#eval run economy 158 "prior-judgments" (earlierOrderFor false (some false)) -- some .outside
#eval run economy 158 "prior-judgments" (earlierOrderFor false none)         -- some .unknown
#print axioms earlier_order_scope
```

`earlier_order_scope` covers both party values and all three representation inputs. It tests this one protection. It leaves [precedent](REVIEW.md#case-law), proof of representation and any independent entitlement open.

《吳小彤》案區分判令對當事人的效力和判例對日後案件的影響。假設既有命令已確定權利且不可上訴。對於沒有親自成為一方的人，按法院命令獲代表、確定未獲代表、資料不足，分別得出「符合」、「不符合」和「未知」。結果只關乎這項保障。

## 中文摘要

本組涵蓋第五至九章共 56 條，按不同主體、條件及效果分成 169 項讀法。每次輸入應指向同一宗個案。`engaged` 表示該項條件成立，`outside` 表示前提不成立，`excluded` 表示例外適用，`unknown` 表示資料不足。禁制條件成立並不等於有人已經違法。程式不能代替對法例、判例及個案事實的審查。

- 第一百二十一條按中文句法，把原來沒有續期權的條件放在獲續期一項。日期以有效的年月日八位整數輸入，並須查核評估當日的租契效力、續期及繼續佔用情況。第一百二十二條須分別查核原承租人、現時持有人及合資格持有的連續性。實際地租須查閱租契、[第 515 章第 4 至 6 條](https://www.elegislation.gov.hk/hk/cap515!zh-Hant-HK)及[差餉物業估價署的說明](https://www.rvd.gov.hk/tc/our_services/government_rent.html)。
- 第一百三十三、三十四條分開處理航線、航空公司的資格及中央授權。第一百五十二條另以指定身分參加時，中央及有關組織或會議均須准許。
- 第一百五十八條的例子假設正在審理案件，解釋涉及中央管理的事務或中央與特區的關係，且影響裁判。作出不可上訴的終局判決前，須經終審法院提請全國人大常委會解釋。按上述終審法院判決，對早前判決的保障涉及已終局裁定當事人權利的正式命令，亦包括按法庭命令受代表的人。其他人不能單憑早前的判決理由主張同一保障。
- 第一百五十九條以假設的 36 名香港全國人大代表及 90 名立法會議員計算。香港提出修改議案的例子須分別取得至少 24 人及 60 人同意，並取得行政長官同意。這個結果只涉及提交議案的條件。
- 第一百六十條區分成立時採用原有法律、其後發現抵觸以及原有文件和權利義務的延續。舊契約在原有法律下有效，仍須考慮有否抵觸《基本法》。

The proofs in `EconomyExamples` exercise the evaluator on specified inputs. Policy choices, institutional terms, examples within non-exhaustive lists and legally evaluative concepts are condensed into actions or supplied facts. No row resolves competing rules, adjudicates a dispute or certifies an official interpretation.
