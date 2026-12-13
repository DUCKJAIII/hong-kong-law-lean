# Sources and date conventions · 法源與日期

[Project](../README.md) · [Report](../REPORT.md) · [Reference method](REFERENCES.md) · [HKeL import](HKEL.md)

The research snapshot is dated **12 December 2026**. Individual materials have their own enactment, commencement, consolidation and observation dates. A snapshot date records the research cut-off. It cannot guarantee that all material applicable on that day has been found.

本專案的資料截點為 **2026 年 12 月 12 日**。每份文件的制定、實施、版本和查閱日期各有含義。這個截點不表示已找齊該日所有適用法源。

## Choose the right legal source

| Question | Where to look | How the project uses it |
| --- | --- | --- |
| What does a local ordinance say on a particular day? | [Hong Kong e-Legislation](https://www.elegislation.gov.hk/) and [DoJ on verified copies](https://www.doj.gov.hk/en/about/orgchart_ldd_published_version.html) | Check the version date, commencement, amendments, editorial notes, transitional and saving provisions. A current HTML landing page alone cannot answer a historical question. |
| How should two language texts be read? | [Cap. 1 ss.10B, 19](https://www.elegislation.gov.hk/hk/cap1) and [the Government’s explanation](https://www.info.gov.hk/gia/general/202311/01/P2023110100614.htm) | Both local ordinance texts are equally authentic. Start from the presumption of the same meaning. For an otherwise unresolved difference, reconcile the texts in light of the enactment’s object and purposes. |
| What about the Basic Law? | [1990 English text decision](https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclawtext_doc12.pdf), [Chapter VIII](https://www.basiclaw.gov.hk/en/basiclaw/chapter8.html) and [related instruments](https://www.basiclaw.gov.hk/en/basiclaw/index.html) | The approved English text is equally authentic. The Chinese text prevails when meanings differ. Article 158 governs interpretation, including roles of the NPC Standing Committee and Hong Kong courts. Check later instruments individually. |
| Which authorities could affect an interpretation? | [Hong Kong Judiciary judgments](https://legalref.judiciary.hk/), [Article 84](https://www.basiclaw.gov.hk/en/basiclaw/chapter4.html), [Acts and decisions](https://www.basiclaw.gov.hk/en/basiclaw/index.html) | Record the issue, court, date, precise reasoning and subsequent treatment. An earlier decision may concern another statute or factual setting. There is no automated case-law or constitutional-validity assessment. |
| What evidence establishes a fact? | For instance, the [Labour Department’s status discussion, question 8](https://www.labour.gov.hk/eng/faq/cap57b_whole.htm) | Treat the evidence about the working relationship as a separate input. A word, a definition chain or the parties’ label alone cannot decide this. |
| Where did an old number go? | [Cap. 1](https://www.elegislation.gov.hk/hk/cap1) and [Companies Ordinance examples](CONTINUITY.md) | Keep the literal number and the date-specific question. Consider specific transitions, corresponding provisions, contrary intention and preserved prior rights or proceedings. |

The Bureau marks the English versions of [2021 Annex I](https://www.basiclaw.gov.hk/en/basiclaw/annex1.html) and [Annex II](https://www.basiclaw.gov.hk/en/basiclaw/annex2.html) as translations for information. Compare the Chinese [附件一](https://www.basiclaw.gov.hk/tc/basiclaw/annex1.html) and [附件二](https://www.basiclaw.gov.hk/tc/basiclaw/annex2.html). The 1990 decision about the approved English text cannot simply be applied to every subsequent translation.

香港本地條例兩種文本同等真確。《基本法》獲審定的英文文本另有決定規管，詞義有出入時以中文本為準。2021 年兩份附件的英文版註明為參考譯本。引用關係也不能代替對判例、全國人大常委會解釋、制定目的或具體事實的查核。

## Basic Law corpus

The [English chapters](https://www.basiclaw.gov.hk/en/basiclaw/index.html) and [繁體中文各章](https://www.basiclaw.gov.hk/tc/basiclaw/index.html) were read separately. Each chapter has its own URL in the following table. The source is the **Constitutional and Mainland Affairs Bureau, Government of the Hong Kong Special Administrative Region**. The [site’s notice](https://www.basiclaw.gov.hk/en/notices/index.html) explains the informational status of the material and the conditions on reproduction.

| Chapter | Articles | English | 繁體中文 |
| --- | ---: | --- | --- |
| I | 1–11 | [General principles](https://www.basiclaw.gov.hk/en/basiclaw/chapter1.html) | [總則](https://www.basiclaw.gov.hk/tc/basiclaw/chapter1.html) |
| II | 12–23 | [Central authorities and the Region](https://www.basiclaw.gov.hk/en/basiclaw/chapter2.html) | [中央和特別行政區的關係](https://www.basiclaw.gov.hk/tc/basiclaw/chapter2.html) |
| III | 24–42 | [Rights and duties](https://www.basiclaw.gov.hk/en/basiclaw/chapter3.html) | [居民的基本權利和義務](https://www.basiclaw.gov.hk/tc/basiclaw/chapter3.html) |
| IV | 43–104 | [Political structure](https://www.basiclaw.gov.hk/en/basiclaw/chapter4.html) | [政治體制](https://www.basiclaw.gov.hk/tc/basiclaw/chapter4.html) |
| V | 105–135 | [Economy](https://www.basiclaw.gov.hk/en/basiclaw/chapter5.html) | [經濟](https://www.basiclaw.gov.hk/tc/basiclaw/chapter5.html) |
| VI | 136–149 | [Education, culture and society](https://www.basiclaw.gov.hk/en/basiclaw/chapter6.html) | [教育、科學、文化等](https://www.basiclaw.gov.hk/tc/basiclaw/chapter6.html) |
| VII | 150–157 | [External affairs](https://www.basiclaw.gov.hk/en/basiclaw/chapter7.html) | [對外事務](https://www.basiclaw.gov.hk/tc/basiclaw/chapter7.html) |
| VIII | 158–159 | [Interpretation and amendment](https://www.basiclaw.gov.hk/en/basiclaw/chapter8.html) | [解釋和修改](https://www.basiclaw.gov.hk/tc/basiclaw/chapter8.html) |
| IX | 160 | [Supplementary provisions](https://www.basiclaw.gov.hk/en/basiclaw/chapter9.html) | [附則](https://www.basiclaw.gov.hk/tc/basiclaw/chapter9.html) |

### How the 24 pairs are counted

1. [The extractor](../scripts/basic_law.py) checks 160 headings in order per language. It records SHA-256 over Unicode NFC-normalised letters and numbers in each body. Whitespace and punctuation changes alone can escape this check. Display numbering and notes are excluded. The project ships [fingerprints and selected reference tokens](../data/basic_law.json) and [editorial topics](../data/topics.tsv).
2. Targets carry their instrument and structural level. An article, paragraph, Article 24 category, chapter, annex and PRC Constitution article are different kinds. A source key is the containing Basic Law article. Two source sentences citing the same qualified target produce one pair with multiple occurrences.
3. An explicit list or range contributes one occurrence per target. Article 24(2) yields five category targets with multiplicities 2, 2, 1, 2, 1. English Article 90 names two articles together. The extractor treats the PRC Constitution reference in Article 11 as external.
4. Articles 39, 53 and 132 have reviewed paragraph layouts. The saved data includes rendering-block fingerprints and the position of each mention. The two references to a preceding paragraph occur in paragraph 2. A new intervening block, a missing marker or a changed mention location requires review. A display block is only a proxy for a paragraph, so a change of HTML layout may itself trigger the check.
5. English and Chinese **target sets** must agree. Counts stay separate. In Article 18, English refers back once using a pronoun where Chinese repeats the annex name. The resulting 3 and 4 concern explicit references to Annex III. They say nothing by themselves about meaning.
6. [The reading table](../data/readings.tsv) assigns one proposed role per pair. Changes to the key set block regeneration pending classification. When the same target has more than one function, a mixed label or a narrower sentence-level review may be appropriate.

The scope includes the reviewed forms of self-reference and references to the current chapter. It omits broad mentions of the Law, unresolved pronouns, footnotes, the preamble, annex bodies, related instruments and unexpressed legal dependencies from the 24-pair denominator. Coverage of headings is complete in this source. Coverage of legal meaning cannot be measured by those headings.

### Re-check the rendering

Use Python 3.10+ from the project root. `python3.13` is an alternative command on machines with multiple interpreters. Offline generation only needs the stored projections.

```sh
python3 scripts/generate.py --check
python3 scripts/basic_law.py --fetch --directory .cache/basic-law
```

The second command requests 18 public pages and compares them with the saved article projections. To use local files instead, put `en-1.html` through `en-9.html` and `tc-1.html` through `tc-9.html` in a directory and omit `--fetch`. UTF-8 rendered `.txt` files are accepted if the corresponding HTML files are absent. Use a line per heading and a line per paragraph in the reviewed layouts. The initial corpus was read from rendered pages. Servers and rendering can change.

```sh
python3 scripts/basic_law.py --directory .cache/basic-law --write .cache/proposed.json
diff -u data/basic_law.json .cache/proposed.json
```

Review changes against both originals. The generated Lean files and offline data are derived artifacts. Replace the underlying snapshot and reviewed tables only after checking the differences. Keep the observation and timeline cut-offs aligned, then run `python3 scripts/generate.py` and `scripts/check.sh`.

## Dates and institutional events

Dates use Hong Kong civil days, inclusive additions and exclusive removals. The [event table](../data/timeline.json) holds the chronological data and source keys. Numeric key `N` denotes the Bureau’s `basiclawtext_docN.pdf`. The [generated site data](../site/data.js) contains each full URL. [Timeline.lean](../HKLaw/Timeline.lean) models selected phases and the list at the end of a valid day. It rejects invalid dates and dates later than the snapshot.

- [Promulgation](https://www.basiclaw.gov.hk/en/basiclaw/decree.html) on 4 April 1990 and commencement on 1 July 1997 are separate events.
- [Annex III](https://www.basiclaw.gov.hk/en/basiclaw/annex3.html) starts with six entries. [Instrument 1](https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclawtext_doc1.pdf) removes one and adds five on 1 July 1997, leaving ten at day-end. [Instrument 2](https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclawtext_doc2.pdf), [3](https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclawtext_doc3.pdf), [4](https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclawtext_doc4.pdf) and [5](https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclawtext_doc5.pdf) add one each. These are entries in the reviewed list. Article 18 also contains an exceptional route outside this ordinary listing model.
- The national anthem law’s listing on 4 November 2017 differs from the [local Ordinance’s commencement on 12 June 2020](https://www.cmab.gov.hk/en/issues/national_anthem.htm).
- Selected interpretations concern [entry and residence](https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclawtext_doc15.pdf), [the earlier annexes](https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclawtext_doc16.pdf), [a successor’s term](https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclawtext_doc18.pdf), [foreign affairs and jurisdiction](https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclawtext_doc24.pdf) and [oaths](https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclawtext_doc27.pdf). The timeline records the instruments. It does not implement their complete legal consequences.
- The [2010 Annex I approval](https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclawtext_doc21.pdf) and [Annex II recording](https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclawtext_doc23.pdf) concern the 2012 arrangements. The revised annexes of 2021 took effect on 31 March. The [seventh Legislative Council](https://www.legco.gov.hk/general/english/sec/reports/a_2021.pdf#page=16) began on 1 January 2022. Selecting an earlier date in the explorer does not change the separate 90-seat calculator.

## Reuse

The repository includes structural evidence, summaries and eight normalised reading copies. The optional full kit includes normalised extracts for all 3,174 IDs. Neither distributes the original archives or a case-law collection. Credit for the Basic Law materials goes to the Constitutional and Mainland Affairs Bureau. Hong Kong e-Legislation data is provided by the Department of Justice via DATA.GOV.HK. Historical legislation is attributed in the [Companies Ordinance guide](COMPANIES.md). The [HKeL guide](HKEL.md) links the relevant rights notices. Check the terms for each source before publishing or reusing its contents, particularly for commercial purposes.
