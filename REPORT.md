# When a citation points somewhere else
## Hong Kong legislation in Lean 4 · 香港法例交叉提述核查報告

**12 December 2026**　[Project](README.md) · [繁體中文](README.zh-Hant.md) · [Review tables](results/) · [Worked examples](docs/WORKED-EXAMPLES.md)

**One letter changes the answer to a lookup.** In the Adoption Ordinance, s. 28(1)(b) points to s. 27A(3) in English and s. 27(3) in Chinese. Section 27 ends at (2). The provision on designating an accredited body is in s. 27A(3). The point to check is the missing **A** in this one citation. The XML comparison establishes the difference. Interpreting the two texts takes a further step. [See the two versions and legislative history.](docs/PAIRED.md)

**一個字母足以改變查找結果。**《領養條例》第 28(1)(b) 條英文引第 27A(3) 條，中文引第 27(3) 條。兩種文本的第 27 條均只有兩款，第 27A(3) 條則涉及指定獲認可機構。這是值得核對的具體差異。單憑程式無法裁定兩個文本應如何解釋。

### What to act on first · 優先處理

| Evidence | Result | Suggested response |
| --- | --- | --- |
| XML link destination | **3 links** disagree with the displayed chapter or the parallel edition and local structure | Check the publisher’s markup. Preserve the visible words. |
| Bilingual statutory wording | **3 priority passages** in Caps. 290, 622 and 375 | Compare both verified texts, the enactments, context and purpose. Consider a narrowly scoped correction if confirmed. |
| Same-file target lookup | **400 groups** lacked an exact key in either language. **197** matched printed numbering in both. **5** remain in the direct review queue. | Check the printed hierarchy, instrument and relevant date before proposing any edit. |
| Target status | Of **60** groups examined, **2** merit priority review of an apparent reference to a repealed section. | Trace the original amendments, savings and commencement. |
| Defined terms | **225** multi-term groups with paths both ways across **170** chapters | Read the connecting words. A cycle may express an exclusion or a fact-dependent definition. |

These are different units and overlapping checks. **There is no total of “errors in Hong Kong law”.** A reader can reproduce a discrepancy even where its legal significance remains open.

**本次核查發現 3 個值得修正的 XML 連結、3 處應優先覆核的中英條文差異，另有兩組提述指向已標明廢除的條文。** 各項統計的單位和範圍不同，亦有重疊，不能相加得出「香港法例有多少個錯誤」。下文列出條號、證據和建議處理方法。

## 1　Three links to check · 三個連結

The link destination is an attribute in the downloaded XML. We compared **38,138** links with recognizable chapter labels. Two pointed to a different chapter. A separate check found one destination absent from the catalogues. These observations concern the downloaded release. The live website can render a link differently.

| XML location | What the release contains | Proposed change to the link only |
| --- | --- | --- |
| [Inland Revenue Ordinance, Cap. 112](https://www.elegislation.gov.hk/hk/cap112!en) s. 14A(4), *wholly owned subsidiary*, English | The text displays Cap. 622. The English link goes to Cap. 32. The Chinese link goes to Cap. 622. [Companies Ordinance Sch. 10 s. 93](https://www.cr.gov.hk/en/companies_ordinance/docs/full-e.pdf#page=1130) supplies amendment history. | `/hk/cap32` → `/hk/cap622` in this definition. Leave other references to Cap. 32 alone. |
| [Stamp Duty Ordinance, Cap. 117](https://www.elegislation.gov.hk/hk/cap117!zh-Hant-HK) s. 29B(11)(a), Chinese | 第177章 links to Cap. 77. The paired English link and the [Registration of Persons Ordinance](https://www.elegislation.gov.hk/hk/cap177!en) support 177. | `/hk/cap77` → `/hk/cap177` for this occurrence. |
| [Cap. 594B](https://www.elegislation.gov.hk/hk/cap594B!zh-Hant-HK), note at Schedule 2A, Chinese | The note cites 第4D條. The URI says 594D, absent from both lists. The English note and both local s. 4D entries support 594B. Compare [Ord. 20/2021 s. 76 in Chinese](https://www.legco.gov.hk/yr20-21/chinese/ord/2021ord020-c.pdf#page=165) and [English](https://www.legco.gov.hk/yr20-21/english/ord/2021ord020-e.pdf#page=165). | `/hk/cap594D/s4D` → `/hk/cap594B/s4D`. Keep the section number. |

**建議只核對連結屬性。** 第 112 章的英文連結仍指向第 32 章，第 117 章中文連結漏了「1」，第 594B 章附表 2A 的中文註記則把章號末尾的 B 寫成 D。上述建議均保留畫面所見的條文文字。原始下載檔案保持不變。

In [three in-memory trials](docs/LINKS.md), each proposed replacement changed exactly one link attribute and preserved all parsed text and unrelated attributes. The [evidence file](results/link-fixes.json) records each source and target fingerprint.

The [field-level observations](results/findings.tsv) also identify **39 editions** with an internal numbering or language contrast. In 37 editions the document number and identifier disagree with the listed chapter after accounting for instrument naming. Three root language tags differ from the listed language, with one edition in both sets. For instance, both Cap. 61I entries carry 61H internally. Verify the document identity before changing a tag or using it to join a database.

## 2　Three differences in wording · 三處中英文本差異

For bilingual local ordinances, [Cap. 1 s. 10B](https://www.elegislation.gov.hk/hk/cap1/s10B) gives both texts [equal authority](https://www.doj.gov.hk/en/community_engagement/press/20231101_pr1.html). Start with the presumption of the same meaning. If an apparent difference survives interpretation, reconcile the texts in light of the object and purposes. The [source guide](docs/SOURCES.md) describes the separate rules for the Basic Law and the status of later translations.

| Passage | English / 中文 | Why it matters and what to check |
| --- | --- | --- |
| [Cap. 290 s. 28(1)(b)](https://www.elegislation.gov.hk/hk/cap290!en) | 27A(3) / 27(3) | Check whether the A was omitted. Compare s. 28(4), the designation power and the [2004 enactment](https://www.legco.gov.hk/yr03-04/english/ord/ord028-04-e.pdf#page=24). |
| [Cap. 622 s. 619(6)](https://www.elegislation.gov.hk/hk/cap622!en), *specified record* (b) | 481(1) / 483(1) | Both exist. Section 481(1)(b) covers directors’ resolutions without meetings. Section 483 concerns sole directors of private companies. Compare the [English](https://www.cr.gov.hk/en/publications/docs/es12018224935-e.pdf#page=52) and [Chinese](https://www.cr.gov.hk/tc/publications/docs/cs12018224935-c.pdf#page=52) amendments. Review 481(1) for **(b) alone**. Paragraph (c) separately uses 483(1) in both languages. |
| [Cap. 375 s. 2(2)(a)(i)](https://www.elegislation.gov.hk/hk/cap375!zh-Hant-HK) | 3(3) or (4) / 第3(3)或4條 | Under [Cap. 240](https://www.elegislation.gov.hk/hk/cap240!en), s. 3(4) concerns service of a notice. Section 4 concerns withdrawal. Check whether the second number needs parentheses. The [Chinese Gazette, s. 71(1)](https://www.gld.gov.hk/egazette/tc_chi/gazette/file.php?extra=0&no=26&number=13&type=1&vol=28&year=2024#page=111) also prints a bare 4. |

第 622 章的例子尤其重要。兩個目標條號都存在，所以只查「條文是否存在」會漏掉這處差異。若確認需要修訂，只應處理「指明紀錄」定義的 (b) 段。(c) 段另有所指。第 375 章的例子則顯示，括號也會改變提述的層級。

Of **56,563** shared source locations with recognized numeric references, **54,006** had the same multiset, **471** had one unmatched label on each side and **2,086** differed in more complex ways. We re-extracted all 471 single exchanges from the originals. The [ten selected cases](results/paired-review.tsv) include the three above, a historical tenancy question and six digit **1** versus letter **l** checks. [Method and evidence](docs/PAIRED.md). The complex differences remain a separate queue.

## 3　Where did the old provision go? · 舊條文去了哪裏？

**Cap. 372 s. 24 is the clearest example of why a failed lookup needs history.** The [Kowloon-Canton Railway Corporation Ordinance](https://www.elegislation.gov.hk/hk/cap372!en) still refers to the scheme in s. 10(1)(c). The [archived text](https://oelawhk.lib.hku.hk/items/show/3389) places the railway modernisation and electrification scheme there. Section 10 was replaced by Ord. 13/1998 s. 6. The current provision addresses financial transactions. A parallel reference in Schedule 2 Part I s. 4(a) carries an editorial note. Preserve the historical destination. Consider adding a similar note or a version-specific link at s. 24.

**《九廣鐵路公司條例》第 24 條仍提述舊第 10(1)(c) 條所指的計劃。** 查閱舊版可知，當時有關條文確實提到鐵路現代化及電氣化計劃。1998 年第 10 條被取代。可參照附表 2 的做法，加上沿革註或連至當年版本。切勿自動改指今日條號最相近的條文。

Another pattern is an actual change of chapter number. Cap. 341B became Cap. 609B under specific transitional arrangements. The [transition guide](docs/REARRANGED.md) traces this case and all six catalogue entries marked *replaced*. It shows why appointment dates and savings still matter. The [company-law examples](docs/CONTINUITY.md) show how the same old number can lead to different outcomes.

### What survived closer reading

| Passage | Observation and proposed review |
| --- | --- |
| [Cap. 227 s. 8A(6)](https://www.elegislation.gov.hk/hk/cap227!en) | Both texts cite s. 69(1) and (2). The s. 69 entry records repeal by 39/1996 s. 24. Compare the costs regime, dates and savings in [Cap. 492](https://www.elegislation.gov.hk/hk/cap492!en). There is no automatic substitute. |
| [Cap. 227 s. 122(4), (6)](https://www.elegislation.gov.hk/hk/cap227!en) | The citations say 119(a). The current hierarchy contains 119(1)(a). Check s. 116(2) and the forms before deciding whether to expand this shorthand. |
| [Cap. 234A r. 254(a)(iii)](https://www.elegislation.gov.hk/hk/cap234A!en) | Compare 239(k)(i) with the fuller 239(1)(k)(i) in r. 248(b)(iii). Confirm the same intended limb before aligning them. |
| [Cap. 132 s. 105B(1)](https://www.elegislation.gov.hk/hk/cap132/s105B) | The qualification refers to s. 105F, repealed by 78/1999 s. 7. Check the municipal reorganisation and any corresponding enactment under Cap. 552 before considering deletion. |
| [Cap. 347 s. 31(7)](https://www.elegislation.gov.hk/hk/cap347/s31) | Both languages name s. 33 twice. The repeal marker dates from 1976. The referring provision was added in 1991. Check the original enactment and later treatment before identifying any replacement. |

The first three rows account for **five** direct lookup groups in the [historical and structural review](docs/STALE.md). The last two arose in the separate [review of 60 status groups](docs/INACTIVE.md). One repeated mention in Cap. 347 was outside the automatic filter. The [evidence table](results/inactive-review.tsv) retains the machine count and the guide explains the second mention.

### How 400 apparent misses became five review groups

A local lookup is a hypothesis. We paired explicit numbered labels in both languages under the same source key, with restrictive exclusions. This yielded **22,639 distinct groups** and **23,200 matched occurrences** in **1,122 chapters**. Lean checks the grouping totals and status classifications in [AddressData](HKLaw/AddressData.lean).

| Initial result | Groups |
| --- | ---: |
| Both XML keys present and marked operational | 22,149 |
| Neither exact key present | 400 |
| Both keys present with a status requiring review | 60 |
| Different results across languages | 27 |
| Both keys ambiguous | 3 |

Of the 400, **197** were recoverable from the printed hierarchy. Roman (iii) can be stored as `_3`. Review of the remainder routed **100** to amending text, **66** to another instrument, **15** to history, **11** to layout and **6** to schedules. The remaining **5** appear above. These [review decisions](results/missing-review.tsv) apply only to this release. They do not certify the legal validity of any citation. A [separate review of all 30 differing or ambiguous groups](docs/ALIGNMENT.md) located a unique printed path in each language. In Cap. 122 s. 4A(1)(a), the text expressly refers to the **former** subsection, even though a current printed path exists.

400 組查無相同 XML 識別碼的提述中，197 組可按兩種文本的印刷編號找到。其餘多涉及修訂其他法例、歷史版本、附表或排版。最後有五組適宜直接核對。這個數字只涵蓋上述篩選範圍。

## 4　What a reference imports · 提述引入甚麼？

**Lean can compare the two readings once their assumptions are explicit.** A citation alone does not choose between them. Hong Kong drafting can import a condition, an amount, a procedure or a definition. The German terms below are analytical labels.

| Reading | Hong Kong example | What changes in the model |
| --- | --- | --- |
| 法律原因引用 · Rechtsgrundverweisung | [Cap. 57 s. 39(2A) and (2)](https://www.legco.gov.hk/yr20-21/english/bills/brief/b202103051_brf.pdf#page=10) | Apply relevant adapted conditions too. With the other requirements fixed, 47 hours of notice fails and 48 can pass. |
| 法律後果引用 · Rechtsfolgenverweisung | [Cap. 57 s. 8A(1)](https://www.legco.gov.hk/yr06-07/english/ord/ord007-07-e.pdf#page=4) | Use the hypothetical s. 7 amount on the source trigger. Requiring actual compliance with s. 7 would frustrate that trigger in this model. |
| Another role | [Basic Law Art. 53](https://www.basiclaw.gov.hk/en/basiclaw/chapter4.html) | The acting order and the Art. 45 selection procedure are separate questions. |

**可以分開建模。** 若來源條件成立、被引條文的額外條件不成立，兩種簡化讀法便會產生不同結果。須先判斷香港條文究竟借用哪些條件、金額、程序或定義。例見[四個對照案例](docs/REFERENCES.md)及 [Lean 規則](HKLaw/Incorporation.lean)。

### How far can the scan go? · 自動篩查的範圍

The [role scan](docs/ROLE-SCAN.md) counted all **659,426** XML reference elements plus **77,666** additional plain-text candidates. It left **432,315** observations unresolved. Among the positive cues, **6,125** unique source–target pairs in **936** chapters matched in both languages. These comprise 4,454 definition cues, 1,089 procedure cues, 494 condition cues, 5 quantity cues, **one** hypothetical payment cue and 82 mixed cues. The [paired evidence](results/role-evidence.tsv) records how to find each occurrence. These are linguistic signals. They cannot establish the legal function or its frequency in the entire corpus.

中英文均有相同線索的 6,125 組提述中，494 組涉及條件，5 組只涉及數量線索，1 組涉及假設付款額。規則刻意收窄範圍，很多提述仍未能分類。這些數字不能用來估算法例中兩類提述的實際比例。

### A cycle can encode an exclusion · 循環有時源於排除字眼

The [Chinese Permanent Cemeteries Rules, Cap. 1112A r. 3(1)](https://www.elegislation.gov.hk/hk/cap1112A!en) describe ashes by reference to human remains. The definition of human remains excludes ashes. A graph shows two arrows and loses the meaning of *excludes*.

The [definition scan](docs/DEFINITION-SCAN.md) retained **16,966 paired headings** in **1,391 chapters**, with **9,641** distinct directed links between different terms. Lean verified paths in both directions for all **225 multi-term groups**, including groups larger than a pair. There are **296 directly reciprocal pairs**. These counts answer different questions. The [employment examples](docs/DEFINITIONS.md) explain what factual evidence can supply. The project makes no inference from a cycle to a logical contradiction, a judicial error or constitutional validity.

例如《華人永遠墳場規則》以人類遺骸界定骨灰，又在「人類遺骸」的定義中排除骨灰。兩個詞互相提述，仍可區分。勞資關係則可能需要事實證據。程式不能把尚待查明的前提一律當成假。

## 5　One rule across 778 chapters · 同一規則在 778 章的應用

[Cap. 221 s. 113B](https://www.elegislation.gov.hk/hk/cap221/s113B) and [Schedule 8](https://www.elegislation.gov.hk/hk/cap221/sch8) connect fine levels with amounts. Lean checked **5,812 paired mentions at 5,759 locations** against this scale. The model distinguishes a prescribed fine from an enabling power to set one. The amounts are conditional lookups. The calculation does not establish liability, the relevant date or the sentence for any person.

The [fine-level study](docs/FINES.md) withheld 226 locations. In Cap. 228 ss. 14, 15 and 22(1), the English XML has a lowercase **l** where the Chinese number is **1**. Cap. 602 s. 42(5) spells the English word as **leve1**. Check the verified copies before considering a transcription correction. Cap. 155 illustrates a more consequential trap. Its own tier system uses different amounts. A global replacement of every occurrence of 第5級 would lose that distinction.

第 221 章的罰款級數對照表，可用於核對 778 章中的 5,812 次配對提述。條文可訂明罰則，也可只授權訂立規例。第 155 章另有分級制度。相同中文字眼可能涉及不同的法定款額，不能一律套用同一表格。

For a more detailed rule with an unresolved bilingual question, the [company records model](docs/RECORDS.md) separates retention, location, notification and inspection. It keeps an explicit review outcome when the two readings of s. 619(6)(b) would give different answers.

## 6　Scope and verification · 範圍及核證

The Department of Justice’s [current lists](https://data.gov.hk/en-data/dataset/hk-doj-hkel-list-of-legislation-current) were generated on **7 December 2026** at 21:39:28 and 21:39:33. The [eight archives](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-current) matched their published SHA-256 values. The release key is `a06088fd2679d2bf48262ac6`. Chapter links follow HKeL updates. Each edition has its own version date.

| Layer | What ran | Boundary |
| --- | --- | --- |
| Inventory | 840 ordinances, 2,272 subsidiary entries, 62 instruments. 3,174 identifiers in each list. | The latest record can record a repeal. There are 2,361 broadly in effect including four suspended, 789 no longer in effect and 24 not yet in effect. |
| Full XML | **6,348 Lean text modules** plus [one typed index](HKLaw/EditionData.lean). Lean 4.36.0 reconstructed all **521,542,271 bytes**. Python compared each digest with the original. | All entries in this release, including placeholders. 105 Chinese catalogue titles indicate English-only material. Two records per identifier cannot establish two substantive texts. |
| Hierarchy | The [Lean executable](CheckProvisions.lean) checked **1,134,167** structural entries against their enclosing paths and the edition index, including 177,616 section elements. | [Status markers](docs/PROVISIONS.md) identify paths to review. This is an executable check of extracted data. The kernel checks the general rules separately. |
| Markup | **659,426** `ref` elements. In the strict pass 63,146 chapter links matched the list, 175 local links matched unique anchors and one chapter was unlisted. | The other **596,104** had other or absent link information under this grammar. Separate label and language checks overlap with these counts. |
| Follow-up | [719 initial review groups](results/release-review.tsv), [detailed observations](results/findings.json), [paired lookups](results/addresses.json), [four enacted corrections replayed](docs/CORRECTIONS.md) | A publisher status, printed address, source wording and applicable law are separate questions. A reviewer still needs the right point in time. |
| Formal rules | [Examples and limits](docs/WORKED-EXAMPLES.md) cover Basic Law references, voting, company transitions, employment and wages. | Full-text coverage is complete for the two lists. Substantive formalisation is partial. No claim covers all common law, judgments, past versions or legally operative rules. |

### Reproduction record

Two full runs passed on Apple silicon with Lean 4.36.0. The second used the original archives, ignored all previously successful text checks and completed in **5 min 13 s**. This excludes downloading the files and compiler. Some Lean library dependencies were already built. [The analysis replay](scripts/replay.py) independently regenerated the machine-derived results from the same archives and compared them with the saved outputs. The [full build](scripts/check.sh) also checks 17 groups of example outputs against the offline reader. Browser behaviour was tested through command-line JavaScript tests with a simulated document. Visual layout was not inspected in a browser.

核對範圍涵蓋該兩份清單的全部 6,348 份 XML。每份均已轉為 Lean 資料，經 Lean 重組後，逐份比對原檔雜湊值。個別條文另有可執行的法律規則模型。**全文已轉入 Lean，法律語義仍只涵蓋部分條文。** 個案仍須核對經核證文本、適用日期、判例及事實。

[How to reproduce the run](docs/HKEL.md) · [Review checklist](docs/REVIEW.md) · [Source conventions](docs/SOURCES.md) · [Release evidence](results/release.json)

Data from the Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK. The Government of the Hong Kong Special Administrative Region and relevant organisations retain intellectual property rights in the data. Independent research. No official endorsement or legal advice.
