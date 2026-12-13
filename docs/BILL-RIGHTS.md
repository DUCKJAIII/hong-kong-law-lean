# Hong Kong Bill of Rights · 香港人權法案

**Section 5 and Article 5 ask different questions.** Section 5 of [Cap. 383](https://www.elegislation.gov.hk/hk/cap383!en) limits derogation in a proclaimed public emergency. Article 5 of the Bill in section 8 concerns personal liberty, detention and remedies. The [Lean module](../HKLaw/BillRights.lean) keeps the two numbering systems separate.

[《香港人權法案條例》](https://www.elegislation.gov.hk/hk/cap383!zh-Hant-HK)第 5 條處理正式宣布的緊急狀態下可否減免履行義務。第 8 條列出的《香港人權法案》第五條則保障人身自由及安全。兩組條號分開查閱，另須區分《基本法》的條文。

| List · 清單 | Coverage · 範圍 | Readings · 讀法 |
|---|---|---:|
| `billSections` | Ordinance ss. 1–14, including historical status markers and the six scheduled chapters under s. 14 · 條例第 1 至 14 條，含歷史狀態及附表六章 | 37 |
| `billArticles` | All 23 articles in s. 8, with shared statutory qualifications · 第 8 條所載法案全部 23 條，連同共同適用條件 | 110 |

## Run one question · 查核一項命題

```lean
import HKLaw.BillRights
open HKLaw.Charter

def sample : World := {
  facts := [("publicAuthority", true), ("disciplineRestriction", false),
    ("immigrationLegislationInIssue", false), ("derogatingMeasure", false),
    ("accused", true), ("juvenile", true), ("juvenileDetained", true),
    ("mixingMutuallyBeneficial", true), ("deprivedOfLiberty", true)]
  numbers := [("eventDate", 20261207)] }

#eval run billSections 7 "bound" sample
#eval run billArticles 6 "juvenile-accused-separation" sample
#eval run billArticles 6 "juvenile-speed" sample
#eval run billArticles 6 "humanity" sample
```

The four outcomes are `engaged`, `excluded`, `engaged` and `engaged`, each wrapped in `some`. Under the assumed facts [s. 10](https://www.elegislation.gov.hk/hk/cap383/s10) removes the requirement for separate accommodation. The obligations of speedy adjudication and humane treatment remain. Removing the mutually beneficial finding while leaving facilities unknown makes the accommodation question `unknown`. Setting both grounds to false restores the ordinary rule.

上述假設個案中，第 7 條涵蓋有關公共主管當局。第 10 條因混合拘禁互相有利而排除分開收押的要求。少年被告仍須儘速獲得裁決及受到人道待遇。若未能確定設施是否足夠，亦未查明混合拘禁是否互利，結果會保留為未知。

The [evaluator](../HKLaw/Charter.lean) checks the proposition at the selected address. `engaged` on a prohibition means that restraint applies. `outside` means an ordinary premise failed. `excluded` identifies an exception to that particular reading. `unknown` preserves necessary missing evidence. A missing address returns `none`. No result determines the ultimate outcome of litigation. Test entitlement and the particular interference or restriction separately.

## Reading the consolidated source · 核對版本

The source is the [Department of Justice HKeL XML release](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-current) of 7 December 2026. Both editions of Cap. 383 bear version **15 February 2017**. The commencement note gives **8 June 1991**. The model uses valid Hong Kong civil dates encoded as YYYYMMDD. It checks date boundaries in that text and cannot reconstruct the historical law on a given day. The six schedule entries are unnumbered rows. The Bill's article numbers occur in headings inside s. 8. The structure differs from an XML document with individual `article` elements.

- **Sections 1–4.** Section 1(2) was omitted as spent. Section 2(3), s. 3(1)–(2) and s. 4 carry non-adoption notices. Compare [Instrument A206, Annex II item 7](https://www.elegislation.gov.hk/hk/A206) and the [Government's explanation](https://www.info.gov.hk/gia/general/199806/13/0612201.htm). Section 3(3)–(4) records repeal by Ord. 2/1998 s. 2. The containing section still carries an operational XML marker. The status readings report these distinctions without reviving any former rule.
- **Interpretation.** Section 2(2) subjects the Bill to Part III. Section 2(4)–(6) guards against destructive readings, reducing rights protected on other bases and attributing legislative force to article headings. The English definition of *article* and Chinese s. 2(7) identifying the deposited Covenant are language-specific observations. Their different layouts alone give no basis for a textual correction.
- **Section 6.** A breach action or other relevant proceedings, jurisdiction, an existing remedial power and the court's assessment that relief would be appropriate and just must all be distinguished. The mere connection with the Bill cannot by itself defeat jurisdiction. A remedy remains discretionary.
- **Section 7.** In direct claims, identify the respondent. The Government, public authorities and those acting on their behalf are covered. A body need not be incorporated. No direct private-party route follows from the words “everyone” in a rights clause. The theorem `direct_requires_public_respondent` applies to **every** member of `billArticles`. To test a wholly private respondent, set `government`, `publicAuthority`, `actingForGovernment` and `actingForPublicAuthority` all to false.

本批中英文版本同為 2017 年 2 月 15 日，條例於 1991 年 6 月 8 日生效。第 3 條即使在外層標示為運作中，內文仍須分辨未獲採用與已廢除的款項。英文第 2(1) 條有 article 的釋義，中文第 2(7) 條說明所引用的公約文件。排版或語文上的差別本身不足以斷定有誤。第 6 條要分辨管轄權、既有補救權力及行使酌情權的條件。第 7 條直接約束政府、公共主管當局及其代表。要查的是被指負有義務的一方，申索人的身分則按各項權利另查。

## Emergency and specific reservations · 緊急狀態與保留條文

**Section 5.** The emergency must threaten the life of the nation and be officially proclaimed. A lawful measure must be strictly required to the extent proposed. The model separately rejects inconsistency with another applicable international obligation, subject to the section's ICCPR carve-out, and discrimination solely on grounds of race, colour, sex, language, religion or social origin. Articles **2, 3, 4(1)–(2), 7, 12, 13 and 15** cannot be derogated from under this section. The standalone `derogation-limit` test takes `targetArticle` and, for Article 4, `targetParagraph`. Article evaluation derives the protected class from the selected limb. It also requires an actual operative measure for that limb. An ordinary limitation within a right and derogation in an emergency are different legal questions. Compare the Article 15 manifestation test with freedom to choose a belief.

第 5 條的條件包括危及國本、正式宣布、依法採取措施及嚴格限於情勢所需。另須核對適用的國際義務、列明的歧視理由及不可減免的條文。第四條只有第（一）、（二）項列入不可減免清單。第十五條禁止減免履行，仍須分開閱讀其第（三）項對表示宗教或信仰所設的限制條件。

| Provision | How it qualifies a claim · 影響 |
|---|---|
| [s. 9](https://www.elegislation.gov.hk/hk/cap383/s9) | Require the relevant service relationship or lawful detention in a penal establishment, the matching disciplinary purpose and legal authority for this specific restriction. The service group concerns the armed forces of the government responsible for Hong Kong's foreign affairs. The model preserves the absolute treatment safeguards. · 須有相應部隊或羈押身分、紀律目的及法律授權，不能只憑身分排除權利。 |
| [s. 10](https://www.elegislation.gov.hk/hk/cap383/s10) | The accommodation exception in Article 6(2)(b) and (3) requires a shortage of suitable prison facilities **or** mutual benefit. · 欠缺適當設施或混合拘禁互利，只影響分開收押。 |
| [s. 11](https://www.elegislation.gov.hk/hk/cap383/s11) | Check immigration legislation or its application to entry, stay or departure. Identify the subject of the decision and whether that person has the right to enter and remain. · 核對出入境法例或其適用、決定直接涉及的對象及其進入和停留權。 |
| [s. 12](https://www.elegislation.gov.hk/hk/cap383/s12) | For a deportation decision concerning a person without right of abode, this reservation removes Article 9 review and representation for that review. Check s. 11 and the compelling national security qualification separately. · 必須分辨居留權、進入及停留權和合法身處香港。第 12 條涉及覆判及為此委託代理人。 |
| [s. 13](https://www.elegislation.gov.hk/hk/cap383/s13) | Article 21 alone does not require creation of an elected Executive or Legislative Council. Supply false for both `establishElectedExecutiveCouncil` and `establishElectedLegislativeCouncil` when that demand is absent. · 第二十一條本身不規定須設立由選舉產生的行政會議或立法會。 |
| [s. 14 and Schedule](https://www.elegislation.gov.hk/hk/cap383/s14) | Supply the principal `governingChapter` even for subsidiary legislation. The six are Caps. **115, 151, 200, 201, 204, 232**. The first priority year ends on 7 June 1992. The separate conduct saving covers acts and specified omissions before the first anniversary. The amendment power could be exercised by resolution before that anniversary. Year-two priority or extended protection requires evidence of the relevant amendment for the specified chapter. · 首年截至 1992 年 6 月 7 日。須分開核對優先適用、已作行為與特定不行為的保留，以及以決議延長的權力。不可由權力本身推斷已有延長。 |

**Two case-law qualifications.** The [Department of Justice account of *Ubamaka*, FACV 15/2011](https://www.doj.gov.hk/doj2015/en/notable_cases/civil.html) explains the Article 3 protection despite s. 11. The appellant failed on the facts. The `removal-risk` example supplies a **synthetic positive risk finding**. It neither assesses actual danger nor awards residence. For other protected limbs where the reservation arises, assess absolute status separately. [*Comilang*, FACV 9 and 10/2018, official summary pp. 2–3](https://www.doj.gov.hk/en/notable_judgments/pdf/FACV_9_10_2018e.pdf#page=2) cautions that the subject of the immigration decision need not be the person invoking a right. The [Basic Law readings](CHARTER-RIGHTS.md) do not automatically adjudicate corresponding immigration claims.

兩宗案例的作用有別。`Ubamaka` 案解釋第 11 條與第三條絕對保障的關係，上訴人在案情上並未成功。程式另設一個已證實存在真正而重大的風險的假設例子。`Comilang` 案要求辨明出入境決定的內容和直接對象，不能只看援引權利的人。涉及《基本法》的相應權利須另行分析。

## Additional controls · 其他界線

The official [CMAB introduction, paragraph 19](https://www.cmab.gov.hk/doc/en/documents/policy_responsibilities/the_rights_of_the_individuals/human/BORO-InductoryChapterandBooklet-Eng.pdf#page=5) records abolition of the death penalty in Hong Kong in **1993**. Article 2's residual limits do not supply a sentencing power. Articles 8 and 16–18 use different lists of statutory grounds for restrictions. Article 10 separates open hearings from publication of judgments. Article 11 distinguishes a miscarriage-of-justice compensation claim from appeal and double jeopardy. Articles 19–23 cover family, children, participation, equality and minority protections. The model requires external findings on necessity, lawfulness, equality and the other legal predicates. It contains no prediction of a court's decision.

香港於 **1993 年**廢除死刑。第二條保留的限制不授予判刑權。第八、十六至十八條各有不同限制條件。第十條分開審訊公開與判決公開，第十一條分開上訴、錯判賠償及重複審判。第十九至二十三條涉及家庭、兒童、參政、平等及少數團體。必要性、合法性和事實證據須另行確立。僅供研究。

Recheck locally with `lake env lean HKLaw/BillRights.lean` after building the shared library. Data from the Department of Justice via DATA.GOV.HK. The HKSAR Government and relevant organisations retain their rights.
