# Worked Hong Kong examples · 香港實例

[Findings for the full release](../REPORT.md) · [Source notes](SOURCES.md)

The archived Companies Ordinance and selected Basic Law, company, employment and numerical models have their own dates and boundaries. The current release is reported separately.

## 1. When a number changes

### An actual obsolete reference

The [LegCo brief, p. 4](https://www.legco.gov.hk/yr07-08/english/bills/brief/b27_brf.pdf#page=4) describes outdated references following the repeal of the former District Court rules. On 11 July 2008, [Ordinance 25 of 2008 s.14](https://www.legco.gov.hk/yr07-08/english/ord/ord025-08-e.pdf#page=8) changed the costs reference in **Cap. 408 s.24(3)(b)** from the First Schedule to Cap. 336B to **Cap. 336H, Order 62, Schedule 1, Part I**. This example was located by checking the legislative record. It is separate from the 2014 text scan.

### The same literal citation can have different effects

For the particular company-law provisions below, the relevant [commencement date](https://www.legco.gov.hk/yr13-14/english/subleg/brief/161-163_brf.pdf#page=35) was 3 March 2014.

| Situation | Controlling evidence | Outcome in the review model |
| --- | --- | --- |
| A tax provision named former s.291AA | [Cap. 622 Sch. 10 s.95](https://www.cr.gov.hk/en/companies_ordinance/docs/schedule10-e.pdf#page=58) amended Cap. 112 s.88B. | Record the express change to s.750. |
| A qualifying s.291AA(1) application had been made before commencement | [Sch. 11 s.129(5)](https://www.cr.gov.hk/en/companies_ordinance/docs/schedule11-e.pdf#page=64) | Keep former s.291AA for this deregistration and dissolution. |
| A non-Hong Kong company’s registration application was still pending immediately before commencement | [Sch. 11 s.132](https://www.cr.gov.hk/en/companies_ordinance/docs/schedule11-e.pdf#page=65) | Apply the particular redirects, including former s.333AA(2)(c) to s.777(4)(a) in the specified fee paragraph. An early filing alone is insufficient. |
| An old s.111 reference concerns an annual general meeting | [Destination table, p. 13](https://www.cr.gov.hk/en/companies_ordinance/docs/reference-table_02-e.pdf#page=13) and [Sch. 11 s.107](https://www.cr.gov.hk/en/companies_ordinance/docs/schedule11-e.pdf#page=51) | The table lists ss.576, 610 and 612. Specified old provisions survive with modifications for the relevant earlier accounts meeting. Section 610 governs subsequent AGMs in that sequence. |

A reference in another ordinance may follow a re-enacted provision under [Cap. 1 s.15](https://www.doj.gov.hk/en/publications/pdf/drafting_book_2012_e.pdf#page=274), subject to the applicable interpretive rules. In the company transition, [Cap. 622 s.921](https://www.cr.gov.hk/en/companies_ordinance/docs/full-e.pdf#page=933) makes the context, timing, circumstances, purpose and specific savings material. A search engine can find possible destinations. It still needs legal evidence for the relation between them.

The [eight executable cases](CONTINUITY.md) retain the literal source, candidate destinations, dates, unknown facts and authority. The [structural counterexample](../HKLaw/Legislation.lean) fixes one synthetic missing-target index and varies the notice date by one day. Even the whole index lacks the fact that distinguishes those two outcomes.

## 2. Five apparent discrepancies, checked against the texts

The bilingual pilot used [WIPO Lex record 15683, the 2014 Companies Ordinance](https://www.wipo.int/wipolex/en/legislation/details/15683). The comparison PDFs below are the **2012 enactment** on the Companies Registry site. They help identify differences in presentation. Always check the applicable edition separately on [HKeL](https://www.elegislation.gov.hk/hk/cap622).

| Source | English targets | Chinese targets | Finding after review |
| --- | --- | --- | --- |
| 219(2) | — | (1) | [English](https://www.cr.gov.hk/en/companies_ordinance/docs/part5-e.pdf#page=12) refers back to a period. [Chinese](https://www.cr.gov.hk/tc/companies_ordinance/docs/part5-c.pdf#page=12) names the subsection. |
| 262(2) | — | (1) | The same drafting pattern occurs in [English](https://www.cr.gov.hk/en/companies_ordinance/docs/part5-e.pdf#page=46) and [Chinese](https://www.cr.gov.hk/tc/companies_ordinance/docs/part5-c.pdf#page=46). |
| 303(1) | (4) | (3), (4) | The archived English rendering loses the number at (b)(ii). The [enacted text](https://www.cr.gov.hk/en/companies_ordinance/docs/part6-e.pdf#page=11) shows (3). |
| 369(3) | (1) | — | The [Chinese text](https://www.cr.gov.hk/tc/companies_ordinance/docs/part9-c.pdf#page=21) uses 條 where the search expected 款. The path to (1)(a)(i) is visible. |
| 388(4) | (3) | — | The [Chinese text](https://www.cr.gov.hk/tc/companies_ordinance/docs/part9-c.pdf#page=42) has (3)(c)款 without the leading 第 required by this search. |

A dash means no numeric match in this grammar. None of these five is evidence that the target was deleted. The raw observations remain in [the results](../results/summary.json). The [local-link guide](SUBSECTIONS.md) documents the selection rules and exclusions.

### Denominators

- **921** main sections per language, excluding schedules. The text includes commencement remarks concerning 15 entire sections and parts of seven others. Those are observations in this edition.
- **776** sections with matching consecutive subsection labels, containing **3,333** paired labels. Another 141 had no detected numbered subsections. Four sections were withheld in both languages owing to damaged numbering in one rendering. Seven more source subsections were withheld on scope or note grounds.
- **573** sections and **1,349** source subsections per language with retained matches. The union of source locations across both languages is **1,351**. A directed link identifies a section, a source subsection and a target subsection.
- English yielded **1,986** occurrences and **1,857** different directed links. Chinese yielded **2,003** occurrences and **1,858** different links. **1,855** links are shared. No retained local target falls outside the paired labels. This does not check the legal appropriateness of an existing number or any deeper paragraph.

### A second scan of the same chapter

The [predecessor search](COMPANIES.md) counts only explicit old section numbers in selected constructions. Both texts contain **97** matches, forming **69** distinct pairs from **47** sections to **44** different old section labels. In s.766(1)(a), the initial English pattern missed old s.291(6) because one final qualifier governs two clauses. The reviewed pattern captures it and retains its provenance. Sections 453 and 454 also show why the relevant pre-amendment version must travel with the number.

## 3. Can a reference import only the consequence?

**Yes, the system can represent that reading and compare it with a reading that carries conditions too.** A reviewer chooses which facts and legal requirements to include. The two German terms describe analytical hypotheses here. Their names carry no presumption about the proper Hong Kong interpretation.

| Reading | Required for the selected effect | Hong Kong illustration |
| --- | --- | --- |
| Rechtsgrundverweisung · 法律原因引用 | The source conditions and the relevant adapted target conditions | [Cap. 57 s.39(2A) → (2)](https://www.legco.gov.hk/yr20-21/english/bills/brief/b202103051_brf.pdf#page=10). With the other assumptions met, 47 hours of notice fails the model while 48 can pass. |
| Rechtsfolgenverweisung · 法律後果引用 | The source trigger supplies the occasion for the borrowed result | [Basic Law Art. 53(2) → 53(1)](https://www.basiclaw.gov.hk/en/basiclaw/chapter4.html). Vacancy supplies the trigger. The order of acting officers carries over. |
| Outside the binary comparison | More context or a different type of reference | The same Art. 53(2) points separately to Art. 45 for the selection process. |

The two simple readings differ precisely when the source conditions hold and the extra target conditions fail. A second effect example is [Cap. 57 s.8A(1)](https://www.legco.gov.hk/yr06-07/english/ord/ord007-07-e.pdf#page=4), where the comparison borrows a hypothetical s.7 amount. Requiring actual s.7 compliance as well would defeat the modelled trigger. [Four worked examples](REFERENCES.md) separate interpretation, observed practice, inputs and output.

## 4. Circular references and missing premises

**A reciprocal citation does not determine whether the reasoning is circular.** In [Cap. 622 s.5(1)–(2)](https://www.cr.gov.hk/en/companies_ordinance/docs/part1-e.pdf#page=12) the first subsection uses a resolution and the second specifies it. A reader can examine the authorisation, delivery and declared date without assuming the company is already dormant. The [Lean example](../HKLaw/Dormancy.lean) addresses that initial route alone.

In six selected definitions from the **1 January 2022** [Cap. 57 extract](https://www.legco.gov.hk/yr2022/english/brief/ldlrd1211302c_20220302-e.pdf#page=17), 17 manually annotated clause groups yield 14 different term pairs. The lexical graph contains three cyclic components. Omitting scope-only mentions removes the employee self-loop and leaves the employer–contract and wages–tips pairs. [The graph and its evidence questions](DEFINITIONS.md) expose how the answer depends on the annotation policy.

For an actual relationship the [Labour Department, Q8](https://www.labour.gov.hk/eng/faq/cap57b_whole.htm) discusses a range of factual considerations. Separately, three toy systems in [Definitions.lean](../HKLaw/Definitions.lean) have the same two-way dependency pattern and admit two, one or zero solutions. The project does not reconstruct judicial reasoning or infer constitutional legitimacy from citations. An unestablished premise remains open.

## 5. What the Basic Law and numerical models cover

All **160** main articles in both languages were indexed from the [Bureau’s chapter pages](https://www.basiclaw.gov.hk/en/basiclaw/index.html). Selected citation patterns produced **24** source–target pairs in **17** articles. Of these, 23 have an indexed internal destination. Article 11 refers to Article 31 of the PRC Constitution, so linking it to Basic Law Article 31 would be a mistake.

The selected grammar yielded 31 expanded English and 32 Chinese mentions. [Article 18](https://www.basiclaw.gov.hk/en/basiclaw/chapter2.html) accounts for the difference. The [Chinese](https://www.basiclaw.gov.hk/tc/basiclaw/chapter2.html) repeats an annex name where English refers back. Separate location checks guard references in Articles 39, 53 and 132. Article and chapter coverage is broader than the selection of formalised rules.

| Independent check | Outcome and limits |
| --- | --- |
| [Voting](ANNEX.md) | Enumeration of all 1,141,686 count tuples under the 40+50 seat limits yields 468,023 passing the ordinary government test and 228,620 passing the split test. At 20+50 with full attendance, the first group ties. If the President abstains in this hypothetical, the President must be in the first group. Without a fixed President constraint, 71 guarantees a split majority. These counts describe possible numerical tuples, with no probability interpretation. |
| [Constitutional dates](SOURCES.md) | The 21 selected events distinguish adoption, commencement and subsequent practice. Annex III listing on 4 November 2017 precedes commencement of the local National Anthem Ordinance on 12 June 2020. |
| [Employment](EMPLOYMENT.md) | For the first four complete revised-rule weeks with the same new employer, 18, 17, 17, 16 hours pass the hours test. Reversing the order fails it. The first three weeks lack a full lookback. |
| [Wages](WAGES.md) | A single period with 30 ordinary-rate minutes on each side of the 1 May 2026 rate change gives an exact floor of HK$42.60. The calculation assumes the legal classification of work and pay is already settled. |

The [source notes](SOURCES.md) explain why Cap. 1 s.10B for local ordinances, the decision on the Basic Law’s approved English text, and later informational translations require distinct treatment.
