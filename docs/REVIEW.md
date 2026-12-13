# Reviewing a finding · 如何覆核疑點

[Report](../REPORT.md) · [Sources](SOURCES.md) · [Old citation cases](CONTINUITY.md) · [Reading hypotheses](REFERENCES.md)

A useful finding is reproducible and capable of being disproved. Record what the program saw, what a reader has inferred and what would change that inference.

## The checks behind this project

| Concern | A Hong Kong test | Remaining question |
| --- | --- | --- |
| A provision moved or was re-enacted | Old Cap. 32 s.111 has three section-level leads. Schedule 11 s.107 distinguishes two AGM situations. [Example](CONTINUITY.md) | Was this provision re-enacted for the particular time, purpose and circumstances? |
| An obsolete reference really did need updating | [2008 Ordinance No. 25 s.14](https://www.legco.gov.hk/yr07-08/english/ord/ord025-08-e.pdf#page=8) expressly updated Cap. 408 s.24(3)(b). | What was the effect before the amendment? The amendment does not answer that by itself. |
| The statute names a particular historical version | Cap. 622 ss.453–454 point to pre-amendment text. [Archive guide](COMPANIES.md) | Which amendment and effective date define the reference? |
| A relative reference shifted | The [Basic Law extractor](../scripts/basic_law.py) checks the source blocks in Articles 39, 53 and 132. [Tests](../tests/test_basic_law.py) insert a new block. | Is the changed boundary part of the legal text or just page layout? |
| A citation appears to name a nonexistent child | The [subsection pilot](SUBSECTIONS.md) compares the child with its own parent and withholds damaged labels and uncertain scope. | Was it a section of another ordinance, an item in a schedule, a former version or an unrecognised suffix? |
| Two languages give different counts | Article 18 and Cap. 622 s.766 illustrate omitted repetition and a shared qualifier. | Does the difference persist on reading the entire sentence in both languages? |
| Definitions or two subsections point to one another | See the [Cap. 57 definition graph](DEFINITIONS.md) and [Cap. 622 s.5](SUBSECTIONS.md). | Are there facts, alternative definitions or procedural steps independent of the cycle? |
| Reasons appear circular | A statute’s citation, a court’s reasoning and an instrument conferring authority are three different relations. | Which proposition is asserted? Does the cited passage actually supply a premise? No judgment-argument graph has been built. |
| No route appears in the model | Article 53 has a bounded list of acting officials. An exhausted list yields no output in [the model](../HKLaw/Constitution.lean). | Could another legal source, interpretation, appointment or factual distinction resolve the situation? |
| A threshold is met | [LegCo votes](ANNEX.md) separate all members, members present and groups present. | Are the facts complete? Are there procedural, eligibility, timing or discretionary requirements outside the arithmetic? |

## Statutory reading before automatic replacement

For Hong Kong ordinances start with the applicable edition of the [Interpretation and General Clauses Ordinance, Cap. 1](https://www.elegislation.gov.hk/hk/cap1). The following is a review sequence, informed by the [Department of Justice drafting guide, Appendix 1, pp. 274–275](https://www.doj.gov.hk/en/publications/pdf/drafting_book_2012_e.pdf#page=274). It does not extend those defaults to the Basic Law.

1. **Establish the instrument and scope.** Check s.2(1) and whether a contrary intention appears. Under s.17(2)–(3), the absence of a qualifying ordinance title or section number can matter when interpreting a numbered reference. Preserve any qualification and read the whole grouping before assuming a local target. A reference added under s.18(1) is treated separately by s.18(2).
2. **Check the relevant version.** Section 15(1) addresses references to another ordinance as amended over time. Section 15(2) concerns a provision repealed and re-enacted, with or without modification, and references in another ordinance. Similar words or a destination table do not by themselves establish re-enactment.
3. **Check commencement and special rules.** Look for appointed dates, provisions brought in in stages, retrospective language, saving clauses and transitional schedules. Consider Cap. 1 ss.23, 25 and 36 where applicable. Examine the particular scheme, including [Cap. 622 s.921](https://www.cr.gov.hk/en/companies_ordinance/docs/full-e.pdf#page=933) and its subordination to specific savings. An event date and the date of a consolidated text answer different questions.
4. **Read both languages and the relevant authorities.** Distinguish a named right, a remedy, a borrowed amount, a condition, an exception, a procedure and the scope of a rule. Several may appear in the same provision. Check [the applicable language rule](SOURCES.md) for this instrument.
5. **Try to falsify the proposed reading.** Find two sets of facts that differ in just one material respect. Keep a case with missing evidence. Record the interpretation as a hypothesis and the computation as a conditional result.

## Worked reciprocal reference

In [the enacted Companies Ordinance, s.5(1)–(2)](https://www.cr.gov.hk/en/companies_ordinance/docs/part1-e.pdf#page=12), the first subsection uses the specified resolution and the second identifies its content. The [saved citation groups](../HKLaw/SubsectionData.lean) keep both arrows. [Dormancy.lean](../HKLaw/Dormancy.lean) gives one explicit interpretation of their function.

Assume an already qualified private company, valid passage of a special resolution and actual delivery to the Registrar for registration. For this route the resolution has to authorise delivery by the directors and declare the starting date in the permitted way. Delivery on day 10 with an appropriate declaration for day 12 gives day 12. A declaration specifying day 9 does not satisfy the later-day alternative. The case does not assume the company was already dormant.

This models an initial date for Parts 9, 10 and 12. Treat the transitional cases in ss.5(3)–(4), cessation in s.5(5) and qualification under ss.5(6)–(7) separately. The day numbers are hypothetical ordered dates.

## Case law

Hong Kong retains common law alongside legislation under [Basic Law Article 8](https://www.basiclaw.gov.hk/en/basiclaw/chapter1.html). Check authority for the specific proposition.

| Question | Evidence to record |
| --- | --- |
| Which reading applies? | For local ordinances check [Cap. 1 ss. 10B and 19](https://www.elegislation.gov.hk/hk/cap1), context, purpose and both authentic texts where applicable. Use [Article 158](https://www.basiclaw.gov.hk/en/basiclaw/chapter8.html) separately for the Basic Law. |
| Does a judgment control? | Court, citation, date, paragraph, majority reasoning necessary for the result, material facts and later treatment. The applicable ratio of a superior court binds lower courts. Incidental remarks may persuade. [DoJ on precedent](https://www.doj.gov.hk/en/publications/pdf/basiclaw/basic5-5.pdf#page=2) |
| Can an interpretation address a defect? | Identify the legal basis. Ordinary construction must stay within what the words can bear in context. A constitutional remedy needs separate justification. See [*HKSAR v Lam Kwong Wai*, [63], [71]–[78]](https://www.doj.gov.hk/en/publications/pdf/basiclaw/basic13_2.pdf#page=3). |
| Does an earlier order cover this person? | Check the parties, order and finality. Try the [Article 158 model](CHARTER-ECONOMY.md#article-158). Similar facts alone do not confer the benefit of another person's order. |

If a judgment call is unresolved, keep it unknown or compare readings. For example, [Cap. 59 s. 6BA(7)(d)](COMMUNITY.md) takes the reasonableness of a specified place and period as separate inputs. A successful run cannot supply either assessment.

## Suggested issue record

```text
Instrument, language and source URL
Version date and applicable commencement evidence
Location of the words, including parent section and paragraph
Literal target as printed, with any date qualification
How the parser segmented the sentence
What the other language says
Enactment history, savings and corresponding provision candidates
Court, citation, date, paragraph and proposition relied on
Material facts, applicable version, later treatment and unresolved authority
Legal proposition in dispute and the proposed reading
Fact that would change the result
Facts still unknown
Minimal reproduction and expected output
```

## 中文覆核要點

1. **保留原文和版本。** 先分清章、條、款、段、節、附表及附屬法例。找不到現行條號時，查明是否舊版、改號、重訂、分拆或另有生效日。對照表只提供查找線索。
2. **分開法律事件和查閱日期。** 舊例可能因申請已提出、通知已發出，或申請在生效前仍待決而繼續適用。須核對各項保留或過渡安排的實際條件。
3. **分開引用功能。** 條文可以引入條件、法律效果、例外、程序、釋義或適用範圍。先閱讀兩種文本，再以香港適用的權威支持所選讀法。
4. **分開事實與假設。** 「未查明」與「已證實不成立」有別。僱傭關係、帳目、決議、通知及交付日期均須有相應事實基礎。
5. **核對判例。** 記下法院、案號、日期、段落、裁決所需的判案理由、關鍵事實及其後發展。分清判令、附帶意見和當事人陳詞。參閱[先例原則](https://www.doj.gov.hk/tc/legal_dispute/litigation.html)及[釋法與違憲補救的界限](https://www.doj.gov.hk/tc/publications/pdf/basiclaw/cbasic13_2.pdf#page=3)。
6. **列明反例。** 提供一組只改變一個關鍵事實就會改變結果的例子。若結論取決於尚未確立的法律解釋，應把該前提寫明。
