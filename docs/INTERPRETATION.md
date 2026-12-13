# Cap. 1 · Interpretation and General Clauses Ordinance · 釋義及通則條例

[Lean rules and examples](../HKLaw/Interpretation.lean) · [Evaluation model](../HKLaw/Charter.lean) · [HKeL English](https://www.elegislation.gov.hk/hk/cap1!en) · [電子版香港法例中文本](https://www.elegislation.gov.hk/hk/cap1!zh-Hant-HK)

The model contains **270 readings covering all 95 operative main sections** in both HKeL XML editions dated **31 July 2026**. Each reading describes an effect and tests conditions for considering it. A returned result cannot establish a legal outcome, official interpretation, liability or sentence.

The English and Traditional Chinese XML are the primary sources. The links above open the publisher's current record, which can change. For dated work, select the correct version and consult the verified texts. The [7 December 2026 release record](../results/release.json) and [edition table](../data/editions_20261207.tsv) identify the underlying files. The data source is the Department of Justice via [DATA.GOV.HK](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-current). The HKSAR Government and relevant organisations retain their rights.

| Edition | File | XML SHA-256 |
| --- | --- | --- |
| English | `cap_1_20260731000000_en_c.xml` | `86616e6ddf268c716fb5a26467a5cb1cb35821a6fb1f3b14b7ede31dd4c589da` |
| 繁體中文 | `cap_1_20260731000000_zh-Hant_c.xml` | `ae411d7571f9f3865a1b6651d12d0a3e5e8b6491fdc89503d4ac6455ead74e2b` |

## Start with section 2 · 先確定適用範圍

First establish that the target is Cap. 1 itself, another Ordinance in force or an instrument made or issued under one of them. The date of enactment relative to Cap. 1 alone does not answer this question. Use `2-application` or `2-instruments` for this initial screen. Subsequent readings assume that subject matter. They do not infer the identity, date or status of the instrument from a citation.

For each default, decide whether a contrary intention appears within Cap. 1 or from the relevant context in the other legislation or instrument. Supply **`contraryIntention = false` only after checking that context**. A specific exception such as proof rebutting a presumption can still apply. The [Department of Justice overview, pp. 17–20](https://www.doj.gov.hk/en/publications/pdf/ldd20101118e.pdf#page=17) discusses both the bilingual rules and the need to examine the context.

| Observation | Result for an otherwise satisfied default |
| --- | --- |
| No contrary intention, no other exception | `engaged` |
| Contrary intention appears, or another exception is established | `excluded` |
| The contrary intention question remains open and no other exception is established | `unknown` |
| A required trigger fact is false | `outside`, regardless of exceptions |

Section 1 and sections 2(1A) and 2(2) are recorded directly as the short title, the rule against inferring exclusion from repetition alone, and the express binding of the State. The two section 2(1) readings test contrary intention explicitly. The remaining 265 apply the same exception through `sectionTwo`. The theorem `contextual_veto` shows that a true contrary-intention finding prevents engagement for any such reading. For example, a missing context finding on a reference under section 15 leaves that question open. The model does not presume the result of statutory construction.

## Run examples · 例子

A rule ID combines the numeric base with a full lower-case section prefix. Section 10B uses numeric key `10` and a slug beginning `10b-`. Unlettered section 10 is repealed. Each call uses one coherent set of facts. The examples helper `ordinary` supplies a hypothetical finding of no contrary intention. Omit that helper when the issue is unresolved.

```lean
import HKLaw.Interpretation
open HKLaw.Charter HKLaw.Charter.InterpretationExamples

#eval run interpretation 15 "15-amendments"
  { facts := [("ordinanceRefersToAnotherOrdinance", true)] } -- some .unknown
#eval run interpretation 10 "10b-reconcile"
  (comparison [("ordinaryInterpretationLeavesDifference", true)]) -- some .engaged
#eval run interpretation 31 "31-local-provision"
  (ordinary [("subsidiaryProvisionByNumberOrLetter", true),
             ("ordinanceTitleOrShortTitleGiven", true)]) -- some .excluded
#eval run interpretation 52 "52-majority" (collective 4 2) -- some .outside
#eval run interpretation 71 "71-court-short" (holiday true 7) -- some .engaged
```

After building the library, check the **19 theorems** in the file with `lake env lean HKLaw/Interpretation.lean`. To check the recorded version, run `python3 scripts/lookup.py 1`. To inspect a particular structural key use `python3 scripts/lookup.py 1 s10B_3`. The [download instructions](DOWNLOADS.md) explain how to obtain both languages. A fresh release can have different text and numbering.

## What the conditions distinguish

| Sections, including lettered sections | Readings | Examples of distinctions |
| --- | ---: | --- |
| 1–10E | 43 | Scope, adoption, selected definitions, postal service and bilingual interpretation |
| 11–27 | 27 | References, commencement, invalidation, repeal and preservation of prior legal effects |
| 28–37A | 48 | Enabling powers, fees, approval, scrutiny, survival and forms |
| 38–66 | 78 | Presumptions, delegation, appointments, boards, public officers and executive functions |
| 67–80A | 24 | Time computation, measurement, process and applicable national laws |
| 81–90 | 42 | Journalistic material, production, warrants, return and court procedures |
| 98–102 | 8 | Gazette evidence, increases of fines and amendment of schedules |

### Meaning and reference

- **Sections 2A, 3 and 3AA.** The former law screen asks about force immediately before July 1997 and adoption. Section 3 includes eight selected readings, among them the requirement of legislative effect for a subordinate instrument. Other definitions require direct consultation of the text. Section 3AA distinguishes positive criteria, sincerity, specified acts or intentions and the non-exhaustive clause. Legally evaluative predicates must be supplied. There is no inference about a person's views or conduct.
- **Sections 8 and 10A–10E.** Proof about *when* delivery occurred affects the timing presumption separately from deemed service. Both authentic texts start on equal terms. Under 10B(3) the question is a difference of meaning left unresolved by ordinary interpretation. Different typography or a failed XML lookup cannot supply those findings. The [Department of Justice's bilingual legislation response](https://www.doj.gov.hk/en/community_engagement/press/20231101_pr1.html) provides background.
- **Sections 15–19 and 31.** A reference may follow amendments or move to a re-enacted provision. Section 15(2) asks whether the repealing Ordinance itself re-enacted the provision. Section 17 distinguishes a provision number without another Ordinance's title from a subdivision without a section number. In subsidiary legislation, the parent supplies terminology and the generic reference to the Ordinance. A bare label instead raises the local rules in 31(2) and (3). Compare the [LegCo paper on section 31(1)](https://www.legco.gov.hk/yr18-19/english/hc/sub_leg/sc02/papers/sc0220181123cb1-198-3-e.pdf#page=8). A local reading still requires examination of the actual provision, date and purpose.

### Changes in the law

- **Sections 20–27, 36 and 80A.** Invalidation under Basic Law Article 17 can restore an earlier Ordinance that the invalidated one had repealed or amended. The same two findings that engage `21-restore` exclude `23-no-revival` for that earlier Ordinance. Section 23 also covers specified routes through 27 and 80A. In the national-law case, check for contrary intention in either relevant law.
- **Which provision changed?** Under 23(c) and (d), tie the accrued interest or the offence and incurred sanction to the affected enactment. A proceeding under 23(e) must concern that same saved interest or sanction. Sections 25 and 36 ask whether the repealing Ordinance itself substituted provisions or, for 36, re-enacted the former law. For an example of a separate transitional regime, see the [Companies Bill paper, page 16](https://www.legco.gov.hk/yr10-11/english/bc/bc03/papers/bc030708cb1-2636-3-e.pdf#page=16).
- **Sections 28–35.** The example for 28(1)(e) uses whole Hong Kong dollars and months, with zero for an omitted penalty limb and at least one positive component. It tests the ordinary enabling limits of $5,000 and six months. It does not decide an actual sentence. Section 32 separates exercising a power from when the act takes effect. Check whether section 35 requires approval independently. See [LegCo Companion, chapter 7, paragraphs 7.81 onward](https://www.legco.gov.hk/general/english/procedur/companion/chapter_7/chapter_7.html).
- **Scrutiny under 34.** Use an actual sitting with subsidiary legislation on the order paper. Count its first day. The ordinary period is days 1–28 after laying, excluding the tabling date. See the [LegCo subcommittee handbook, paragraph 1.9](https://www.legco.gov.hk/en/legco-business/useful-information/legco-procedures/sc/sc_handbook.pdf#page=10). The automatic adjustment at a session boundary and a timely extension by resolution specifying this instrument are two distinct routes. The latter has two different 21-day anchors. Supply the calculated period and extension findings for this sitting, then check publication of the resolution separately.

### Public functions, time and evidence

- **Sections 38–66.** A presumption about lawful exercise differs from proof of compliance. Original appointment conditions follow the incidental powers in section 42. The delegated functions excluded in 43 and 63 differ. A board of at least three uses a strict majority of the whole group in the section 52(1) example. The presiding member's casting vote is a separate issue. Signification under section 52(3) requires a power vested in that body. Section 64 records the statutory wording on executive proceedings. Review constitutional law, case law and remedies independently. For 66 check express binding and necessary implication, including Cap. 1's own section 2(2).
- **Sections 67–80A.** In 71, the starting day rule remains separate. Use a positive allowance in whole days for the two short-period tests. The ordinary test accepts 1–6 days, while a listed court office uses 1–7 and its own closure test. Zero is outside this model. Court-office extension of the last day assumes an act or proceeding required or allowed within a period. A Saturday can be a court closure without being a public holiday. These readings test the rules for one day at a time. They do not validate calendars, compute an actual deadline or create an extension power. Section 74 addresses timing only. Sections 75–80A assume the underlying application of a national law has been established.
- **Sections 81–90.** The statutory tests distinguish possession, sender's purpose, a general power, an inter partes production application and a warrant. Section 85(3)(a) picks out 84(3)(a), (c) and (d)(i), together with a further condition. Section 85(3)(b) supplies a different route. The model still checks officer approval and scope. Section 85(7) affects sealing and the return procedure. For 87, `countedDaysSinceSeizure` is an already computed legal count. The findings on public interest under 87 and 89 remain separate. These examples assume judicial assessments and do not decide grounds for any actual order. The [LegCo discussion of section 85](https://www.legco.gov.hk/yr04-05/english/panels/se/se_jm/papers/sejm0510cb2-1455-1e.pdf#page=1) gives historical context.
- **Sections 98–102.** A Gazette copy of an Ordinance and a copy of another instrument have different evidential readings. The two authorities in sections 101 and 102 have different powers over Schedules 1 and 9. The example assumes an existing schedule number, with 5 used for the base of 5A.

## Exclusions and reproducibility

The operational roster uses main-body section identifiers matching `s[0-9]+[A-Z]*` and the source status `operational`. Both editions have 121 main identifiers. **The 26 labelled repealed** are 4, 10, 12, 14, 22, 26, 30, 33, 60, 65, 68, 77, 79, 91, 91A, 92, 93, 94, 95, 96, 97, 98A, 98B, 98C, 99 and 100. There is no substantive reading for them. The ten schedules (1–5, 5A, 6–9), individual elements within lists, source notes and repealed subclauses are outside the section count. References to schedules are retained as conditions or effects. Geographical descriptions, officer lists, the whole section 3 dictionary, Schedule 8 substitutions and Schedule 9 transitional terms have not been independently encoded here.

The 270 readings are hand-written. They combine some related alternatives, use external facts for contextual legal judgments and do not chain every consequence automatically. For example, a finding that two provisions correspond under section 15(2) must come from the relevant texts and history. A missing Boolean is unknown unless another observation decides the condition. Do not insert `false` to obtain a result. When testing different sections, reassess the context for each.

## 中文要點

本模組按香港電子法例 2026 年 7 月 31 日版本的中英文本，涵蓋全部 95 條標記為實施中的正文條文，共 270 項讀法。上述 26 條已廢除的條號不計。第 3 條只選取部分詞義，附表按相關條文提述，並未逐項編碼。條文層面的涵蓋率不能反映所有分段、釋義、附表、判例及法律後果是否已經處理。

- **第 2 條**　先核對所涉條例或文書的適用範圍，再逐項查看本條例或其他條例、文書的文意有否顯示相反用意。只有完成審查後才輸入 `contraryIntention = false`。欠缺資料時一般回傳 `unknown`。另有特定例外仍可排除一般讀法。
- **第 10B 條**　中英文本同等真確。先確定意義有分歧，再看通常的釋義方法能否解決。只憑字面、排印或電子連結的差別，不能斷言法例有錯。
- **第 15、17、21、23、31 及 36 條**　須核對廢除及重新制定是否出自同一條例。按第 21(3) 條恢復原有條例時，第 23(a) 條的一般讀法不適用於該條例。權利或刑罰須源自受影響的法例，有關程序亦須涉及同一事項。附屬法例中的「本條例」可指賦權條例，單以條號提述的則要再看有否同時指明其他法例。
- **第 34、35、43、52、63 及 71 條**　立法會省覽與事先批准程序不同。一般審議期從提交翌日起算 28 天，須核實會議、議事程序表和延展決議指定的文書。公職人員及行政長官的轉授限制亦有別。第 52(3) 條須有賦予團體的權力。短期計算只接受正整數日數，一般為一至六天，指定法院辦事處則為一至七天，另須查核關閉日。
- **第 81 至 90 條**　新聞材料的定義、交出令、手令、密封及申請交還各有條件。公眾利益和證據等須按個案另作判斷。程式只測試已輸入的事實，不能代替法院裁定，亦不提供個案法律意見。
