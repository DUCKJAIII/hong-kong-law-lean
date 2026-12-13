# When a citation points somewhere else
## Hong Kong legislation in Lean 4 · 香港法例交叉提述核查報告

**12 December 2026**　[Project](README.md) · [繁體中文](README.zh-Hant.md) · [Review tables](results/) · [Worked examples](docs/WORKED-EXAMPLES.md) · [Community pilot and limits](docs/COMMUNITY.md)

**Cap. 290 · bilingual cross-reference.** In the Adoption Ordinance, s. 28(1)(b) points to s. 27A(3) in English and s. 27(3) in Chinese. Section 27 ends at (2). The provision on designating an accredited body is in s. 27A(3). The point to check is the missing **A** in this one citation. The XML comparison establishes the difference. Interpreting the two texts takes a further step. [See the two versions and legislative history.](docs/PAIRED.md)

**一個字母足以改變查找結果。**《領養條例》第 28(1)(b) 條英文引第 27A(3) 條，中文引第 27(3) 條。兩種文本的第 27 條均只有兩款，第 27A(3) 條則涉及指定獲認可機構。這是值得核對的具體差異。單憑程式無法裁定兩個文本應如何解釋。

### What to act on first · 優先處理

| Evidence | Result | Suggested response |
| --- | --- | --- |
| XML link destination | **5 link attributes at 4 locations**. At one location both languages lead to the same unexpected section. | Check the publisher’s markup. Preserve the visible words. |
| Bilingual numeric references | **3 priority passages** in Caps. 290, 622 and 375 | Compare both verified texts, the enactments, context and purpose. Consider a narrowly scoped correction if confirmed. |
| Scope words | **36 contrasts** in 33,508 paired blocks. Four worked examples below. | Test a case inside both readings and one inside the wider reading alone. |
| Calendar dates | **3 editorial notes** and **1 provision** for closer reading after comparing the date expressions in context | Check the referenced instrument or neighbouring text. Keep any unresolved date open. |
| Same-file target lookup | **400 groups** lacked an exact key in either language. **197** matched printed numbering in both. **5** remain in the direct review queue. | Check the printed hierarchy, instrument and relevant date before proposing any edit. |
| Target status | Of **60** groups examined, **2** merit priority review of an apparent reference to a repealed section. | Trace the original amendments, savings and commencement. |
| Defined terms | **225** multi-term groups with paths both ways across **170** chapters | Read the connecting words. A cycle may express an exclusion or a fact-dependent definition. |

These are different units and overlapping checks. **There is no total of “errors in Hong Kong law”.** A reader can reproduce a discrepancy even where its legal significance remains open.

**本次核查在 4 個位置發現 5 個 XML 連結值得修正。** 中英文本另有 3 處數字提述、36 組範圍用語，以及 3 則編輯附註和 1 處正文的日期值得覆核。各項統計的單位和範圍不同，亦有重疊，不能相加得出「香港法例有多少個錯誤」。下文列出條號、證據和建議處理方法。

## 1　Five links at four locations · 四處共五個連結

The link destination is an attribute in the downloaded XML. We compared **38,138** links with recognizable chapter labels. Two pointed to a different chapter. A separate check found one destination absent from the catalogues. Checking enabling provisions uncovered two more attributes at the same location. These observations concern the downloaded release. The live website can render a link differently.

| XML location | What the release contains | Proposed change to the link only |
| --- | --- | --- |
| [Inland Revenue Ordinance, Cap. 112](https://www.elegislation.gov.hk/hk/cap112!en) s. 14A(4), *wholly owned subsidiary*, English | The text displays Cap. 622. The English link goes to Cap. 32. The Chinese link goes to Cap. 622. [Companies Ordinance Sch. 10 s. 93](https://www.cr.gov.hk/en/companies_ordinance/docs/full-e.pdf#page=1130) supplies amendment history. | `/hk/cap32` → `/hk/cap622` in this definition. Leave other references to Cap. 32 alone. |
| [Stamp Duty Ordinance, Cap. 117](https://www.elegislation.gov.hk/hk/cap117!zh-Hant-HK) s. 29B(11)(a), Chinese | 第177章 links to Cap. 77. The paired English link and the [Registration of Persons Ordinance](https://www.elegislation.gov.hk/hk/cap177!en) support 177. | `/hk/cap77` → `/hk/cap177` for this occurrence. |
| [Cap. 594B](https://www.elegislation.gov.hk/hk/cap594B!zh-Hant-HK), note at Schedule 2A, Chinese | The note cites 第4D條. The URI says 594D, absent from both lists. The English note and both local s. 4D entries support 594B. Compare [Ord. 20/2021 s. 76 in Chinese](https://www.legco.gov.hk/yr20-21/chinese/ord/2021ord020-c.pdf#page=165) and [English](https://www.legco.gov.hk/yr20-21/english/ord/2021ord020-e.pdf#page=165). | `/hk/cap594D/s4D` → `/hk/cap594B/s4D`. Keep the section number. |
| [Fisheries Protection (Specification of Apparatus) Notice, Cap. 171B](https://www.elegislation.gov.hk/hk/cap171B), enabling formula, both languages | Both captions name [Cap. 171A reg. 4A](https://www.elegislation.gov.hk/hk/cap171A/s4A). Both links go to [Cap. 171 s. 4A](https://www.elegislation.gov.hk/hk/cap171/s4A), a real section about a different power. The [Legislative Council brief](https://www.legco.gov.hk/yr10-11/english/subleg/brief/45_brf.pdf#page=2) corroborates the Director’s authority under reg. 4A(2). | `/hk/cap171/s4A` → `/hk/cap171A/s4A` for just these two attributes. |

**建議只核對連結屬性。** 第 112 章的英文連結仍指向第 32 章，第 117 章中文連結漏了「1」，第 594B 章附表 2A 的中文註記則把章號末尾的 B 寫成 D。上述建議均保留畫面所見的條文文字。原始下載檔案保持不變。

第 171B 章的兩個連結一致，而且目的地確有其條。把授權文字與實際條文對讀，才看出一邊是局長指定漁業保護區等事宜，另一邊是署長指明器具的權力。應核對兩種文本的連結。

In the [first three trials](docs/LINKS.md) and the [two notice trials](docs/AUTHORITY.md), each change on an in-memory copy affected one link attribute and preserved all parsed text and unrelated attributes. See the [first fingerprints](results/link-fixes.json) and [notice evidence](results/authority.json).

The [field-level observations](results/findings.tsv) also identify **39 editions** with an internal numbering or language contrast. In 37 editions the document number and identifier disagree with the listed chapter after accounting for instrument naming. Three root language tags differ from the listed language, with one edition in both sets. For instance, both Cap. 61I entries carry 61H internally. Verify the document identity before changing a tag or using it to join a database.

## 2　Numbers, scope and dates · 數字、範圍和日期

For bilingual local ordinances, [Cap. 1 s. 10B](https://www.elegislation.gov.hk/hk/cap1/s10B) gives both texts [equal authority](https://www.doj.gov.hk/en/community_engagement/press/20231101_pr1.html). Start with the presumption of the same meaning. If an apparent difference survives interpretation, reconcile the texts in light of the object and purposes. The [source guide](docs/SOURCES.md) describes the separate rules for the Basic Law and the status of later translations.

| Passage | English / 中文 | Why it matters and what to check |
| --- | --- | --- |
| [Cap. 290 s. 28(1)(b)](https://www.elegislation.gov.hk/hk/cap290!en) | 27A(3) / 27(3) | Check whether the A was omitted. Compare s. 28(4), the designation power and the [2004 enactment](https://www.legco.gov.hk/yr03-04/english/ord/ord028-04-e.pdf#page=24). |
| [Cap. 622 s. 619(6)](https://www.elegislation.gov.hk/hk/cap622!en), *specified record* (b) | 481(1) / 483(1) | Both exist. Section 481(1)(b) covers directors’ resolutions without meetings. Section 483 concerns sole directors of private companies. Compare the [English](https://www.cr.gov.hk/en/publications/docs/es12018224935-e.pdf#page=52) and [Chinese](https://www.cr.gov.hk/tc/publications/docs/cs12018224935-c.pdf#page=52) amendments. Review 481(1) for **(b) alone**. Paragraph (c) separately uses 483(1) in both languages. |
| [Cap. 375 s. 2(2)(a)(i)](https://www.elegislation.gov.hk/hk/cap375!zh-Hant-HK) | 3(3) or (4) / 第3(3)或4條 | Under [Cap. 240](https://www.elegislation.gov.hk/hk/cap240!en), s. 3(4) concerns service of a notice. Section 4 concerns withdrawal. Check whether the second number needs parentheses. The [Chinese Gazette, s. 71(1)](https://www.gld.gov.hk/egazette/tc_chi/gazette/file.php?extra=0&no=26&number=13&type=1&vol=28&year=2024#page=111) also prints a bare 4. |

第 622 章的例子尤其重要。兩個目標條號都存在，所以只查「條文是否存在」會漏掉這處差異。若確認需要修訂，只應處理「指明紀錄」定義的 (b) 段。(c) 段另有所指。第 375 章的例子則顯示，括號也會改變提述的層級。

Of **56,563** shared source locations with recognized numeric references, **54,006** had the same multiset, **471** had one unmatched label on each side and **2,086** differed in more complex ways. We re-extracted all 471 single exchanges from the originals. The [ten selected cases](results/paired-review.tsv) include the three above, a historical tenancy question and six digit **1** versus letter **l** checks. [Method and evidence](docs/PAIRED.md). The complex differences remain a separate queue.

For each of the [471 exchanges](docs/EXCHANGE.md), Lean checks how the unmatched labels remain after cancelling identical occurrences. The comparison cannot decide whether the labels refer to the same legal concept. An exchange can even involve a year in a title.

### How far does this provision reach? · 「本條」和「本條例」差在哪裏？

The [scope comparison](docs/LOCAL-SCOPE.md) located **33,508 paired blocks**. The [short table](results/local-scope.tsv) separates 36 competing labels from five examples involving numbering, sentence structure or a reference to the parent Ordinance. The following probes test the consequences of the literal readings. The answer to a legal question still depends on the full texts.

| Provision | English / 中文 | Distinguishing fact and proposed review |
| --- | --- | --- |
| [Cap. 622 s. 625](https://www.elegislation.gov.hk/hk/cap622/s625) | this Division / 本部 | Both include s. 628. Only the Part reading also reaches s. 659. Compare the separate powers in ss. 657 and 659. The [English](https://www.cr.gov.hk/en/companies_ordinance/docs/part12-e.pdf#page=55) and [Chinese](https://www.cr.gov.hk/tc/companies_ordinance/docs/part12-c.pdf#page=55) 2012 Gazette texts already differ. Check whether 本分部 was intended. |
| [Cap. 511 s. 48(3)](https://www.elegislation.gov.hk/hk/cap511/s48) | this section / 本條例 | Assume an agreement within the commenced scope satisfies ss. 47 and 48. A breach of a separate applicable requirement elsewhere in the Ordinance distinguishes the readings under s. 45. Check s. 47(3) and the commencement limits. |
| [Cap. 514 s. 159(1)](https://www.elegislation.gov.hk/hk/cap514/s159) | this Part / 本附表 | Neither text is inside a Schedule. Compare Part 19 and subsection (2). Check the Chinese opening words against [Ord. 31 of 2025 s. 144](https://www.legco.gov.hk/yr2025/english/ord/2025ord031-e.pdf#page=129) and the earlier enactments. |
| [Cap. 522 s. 86(3)](https://www.elegislation.gov.hk/hk/cap522/s86) | this section / 本條例 | Hold proof of due diligence fixed. Both readings cover a charge under s. 86(1). Only the wider hypothesis reaches s. 87. Review the intended reach of this particular defence. |

《公司條例》第 625 條的「本部」和英文的「本分部」在 2012 年刊憲時已有差別。第 628 條在兩者範圍內，第 659 條則落在另一分部。第 619(6) 條雖也在另一分部，卻另有相同定義。這顯示即使字面範圍不同，也要查明其他條文會否令結論相同。

### Dates in neighbouring provisions · 隔一款再看日期

Across **3,464 locations** the [date study](docs/DATE-PAIRS.md) found 4,447 complete dates per language. At seven locations each language supplied at least one date absent from its counterpart. Two comparisons used inclusive and exclusive ends of the same interval. Another used a year shared by two dates. Four warrant review.

* [Cap. 50A by-law 38(4)](https://www.elegislation.gov.hk/hk/cap50A/s38) gives 1 January 2002 in English and 1 January 2001 in Chinese. For a covered May 2001 examination, paragraph (3) can independently exclude the candidate. Compare the historical text before drawing any conclusion about eligibility.
* The **editorial notes** at [Cap. 282 s. 55(7)](https://www.elegislation.gov.hk/hk/cap282/s55) give 1 January and 1 July 1997. At [Cap. 386 s. 7(2)(a)](https://www.elegislation.gov.hk/hk/cap386/s7) they give 1 January and 1 September 1991. At [Cap. 60A reg. 6H(2)](https://www.elegislation.gov.hk/hk/cap60A/s6H) they give 5 and 30 May 2003. Verify the commencement of each relevant measure and the scope of any saving. The [note review](docs/QUALIFICATIONS.md) follows the first example through an accident-date scenario.

第 50A 章附例第 38(4) 條的年份相差一年。把考試日期設在兩個門檻之間，第 (3) 款仍可能另有限制。其餘三處涉及編輯附註，須追查生效文書及過渡安排。不能用英文本或中文本中的日期自動覆蓋另一邊。

## 3　Where did the old provision go? · 舊條文去了哪裏？

**Cap. 372 s. 24 is the clearest example of why a failed lookup needs history.** The [Kowloon-Canton Railway Corporation Ordinance](https://www.elegislation.gov.hk/hk/cap372!en) still refers to the scheme in s. 10(1)(c). The [archived text](https://oelawhk.lib.hku.hk/items/show/3389) places the railway modernisation and electrification scheme there. Section 10 was replaced by Ord. 13/1998 s. 6. The current provision addresses financial transactions. A parallel reference in Schedule 2 Part I s. 4(a) carries an editorial note. Preserve the historical destination. Consider adding a similar note or a version-specific link at s. 24.

**《九廣鐵路公司條例》第 24 條仍提述舊第 10(1)(c) 條所指的計劃。** 查閱舊版可知，當時有關條文確實提到鐵路現代化及電氣化計劃。1998 年第 10 條被取代。可參照附表 2 的做法，加上沿革註或連至當年版本。切勿自動改指今日條號最相近的條文。

Another pattern is an actual change of chapter number. Cap. 341B became Cap. 609B under specific transitional arrangements. The [transition guide](docs/REARRANGED.md) traces this case and all six catalogue entries marked *replaced*. It shows why appointment dates and savings still matter. The [company-law examples](docs/CONTINUITY.md) show how the same old number can lead to different outcomes.

The [renumbering study](docs/RENUMBERING.md) traced **26 distinct moves** in 34 paired notes. In **17** cases a later provision occupied the old number. [Cap. 1117 s. 2](https://www.elegislation.gov.hk/hk/cap1117/s2) correctly points to the new s. 5(1) on the Board. The earlier section 5 became section 18 under [Ord. 5 of 2008](https://www.legco.gov.hk/yr07-08/english/ord/ord005-08-e.pdf#page=3). Section 18 has no subsection (1). Preserve the current citation and distinguish the historical one.

**香港也有條文改編號後，舊號再用的情形。**《英基學校協會條例》舊第 5 條移到第 18 條，新第 5 條另有用途。若見到「第 5(1) 條」便自動改成「第 18(1) 條」，反會把正確的提述改錯。

A status field can also mislead. The [Societies Ordinance example](docs/SOCIETIES.md) links the recorded cessation of ss. 26A–26C with the orders in Caps. 151B and 151C despite operational XML labels. Check later orders for the date in question. The [appointed-day study](docs/APPOINTED-DAYS.md) separates the date of Cap. 59AH itself, 9 March 2001, from the appointed day for Cap. 59 s. 6BA(5), (7) and (8), 1 May 2001. Its 25 notice records and 83 clause records distinguish the instrument, target, effect and date evidence.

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

Start by identifying the instrument. Of **2,272** subsidiary entries, the [authority study](docs/AUTHORITY.md) found 794 aligned enabling captions. In the separate sample of 1,368 paired mentions such as “the Ordinance”, the model offers a conditional parent chapter for 810. In 791, both the identifier and printed number support the path. A further 19 need an identifier check. The other 558 remain open.

The [citation study](docs/CITATION-SCOPE.md) models [Cap. 1 s. 17](https://www.elegislation.gov.hk/hk/cap1/s17) and [s. 31](https://www.elegislation.gov.hk/hk/cap1/s31) for the 22,639 lookup groups. Two apparent references to the very same provision point back to an earlier version. For a reference to another Ordinance, check [s. 15](https://www.elegislation.gov.hk/hk/cap1/s15), including whether a repealed provision was re-enacted, and check contrary intention and savings. Reuse of a number alone cannot establish that relationship.

香港的附屬法例提到「本條例」時，須核對所依據的條例及法定釋義。遇到新舊條文，也要查明有否重新制定、相反用意和保留安排。兩組看似自己引用自己的提述，實際涉及舊版本。

The [role scan](docs/ROLE-SCAN.md) counted all **659,426** XML reference elements plus **77,666** additional plain-text candidates. It left **432,315** observations unresolved. Among the positive cues, **6,125** unique source–target pairs in **936** chapters matched in both languages. These comprise 4,454 definition cues, 1,089 procedure cues, 494 condition cues, 5 quantity cues, **one** hypothetical payment cue and 82 mixed cues. The [paired evidence](results/role-evidence.tsv) records how to find each occurrence. These are linguistic signals. They cannot establish the legal function or its frequency in the entire corpus.

中英文均有相同線索的 6,125 組提述中，494 組涉及條件，5 組只涉及數量線索，1 組涉及假設付款額。規則刻意收窄範圍，很多提述仍未能分類。這些數字不能用來估算法例中兩類提述的實際比例。

### A cycle can encode an exclusion · 循環有時源於排除字眼

The [Chinese Permanent Cemeteries Rules, Cap. 1112A r. 3(1)](https://www.elegislation.gov.hk/hk/cap1112A!en) describe ashes by reference to human remains. The definition of human remains excludes ashes. A graph shows two arrows and loses the meaning of *excludes*.

The [definition scan](docs/DEFINITION-SCAN.md) retained **16,966 paired headings** in **1,391 chapters**, with **9,641** distinct directed links between different terms. Lean verified paths in both directions for all **225 multi-term groups**, including groups larger than a pair. There are **296 directly reciprocal pairs**. These counts answer different questions. The [employment examples](docs/DEFINITIONS.md) explain what factual evidence can supply. The project makes no inference from a cycle to a logical contradiction, a judicial error or constitutional validity.

例如《華人永遠墳場規則》以人類遺骸界定骨灰，又在「人類遺骸」的定義中排除骨灰。兩個詞互相提述，仍可區分。勞資關係則可能需要事實證據。程式不能把尚待查明的前提一律當成假。

The [definition scope model](docs/DEFINITION-SCOPE.md) compares 26,718 bilingual records across 1,547 identifiers. It permits a conditional membership test for 17,437 candidates. For example, [Cap. 1 s. 34(6)](https://www.elegislation.gov.hk/hk/cap1/s34) locally excludes a Legislative Council resolution. Moving that exclusion to the general definition in section 3 would change its reach. The tests leave membership open where the scope, connector or evidence is insufficient.

## 5　One rule across 778 chapters · 同一規則在 778 章的應用

[Cap. 221 s. 113B](https://www.elegislation.gov.hk/hk/cap221/s113B) and [Schedule 8](https://www.elegislation.gov.hk/hk/cap221/sch8) connect fine levels with amounts. Lean checked **5,812 paired mentions at 5,759 locations** against this scale. The model distinguishes a prescribed fine from an enabling power to set one. The amounts are conditional lookups. The calculation does not establish liability, the relevant date or the sentence for any person.

The [fine-level study](docs/FINES.md) withheld 226 locations. In Cap. 228 ss. 14, 15 and 22(1), the English XML has a lowercase **l** where the Chinese number is **1**. Cap. 602 s. 42(5) spells the English word as **leve1**. Check the verified copies before considering a transcription correction. Cap. 155 illustrates a more consequential trap. Its own tier system uses different amounts. A global replacement of every occurrence of 第5級 would lose that distinction.

第 221 章的罰款級數對照表，可用於核對 778 章中的 5,812 次配對提述。條文可訂明罰則，也可只授權訂立規例。第 155 章另有分級制度。相同中文字眼可能涉及不同的法定款額，不能一律套用同一表格。

For a more detailed rule with an unresolved bilingual question, the [company records model](docs/RECORDS.md) separates retention, location, notification and inspection. It keeps an explicit review outcome when the two readings of s. 619(6)(b) would give different answers.

### Rules that interact · 要合併閱讀的規則

| Test | What changes the answer |
| --- | --- |
| [Company name, Cap. 622 s. 107](docs/COMPANY-NAME.md) | A valid special resolution starts a 15-day delivery calculation. The certificate supplies a different date for the name change. A late delivery alone cannot establish a particular officer’s liability. See the [52 corporate clauses](docs/CORPORATE.md). |
| [Appeal, Cap. 115 ss. 37ZS–37ZT](docs/APPEAL.md) | The 14-day period, the evidence for a late filing and a decision to exercise discretion are separate inputs. |
| [Calendar and working days](docs/TEMPORAL-PERIODS.md) | Of 2,785 paired expressions, five use an inclusive day number in Chinese. “Day 3” and “two days after” can name the same date. The definition of a working day can change between Parts of Cap. 652. |
| [Lists](docs/CLAUSE-LISTS.md) | For 585 bilingual lists with 1,475 items, distinguish every item from any one item. An unresolved fact can matter in only one of the two readings. |
| [Appointments](docs/APPOINTMENTS.md) | For 116 clauses, distinguish an original duty to appoint from a possible later power to remove. Check approval for the proposed act. |

同一條例的不同部分也可能使用不同的「工作日」定義。第 652 章第 3 部的定義明列星期六，第 4 部的定義則沒有這項排除。兩個例子都要另查公眾假期和天氣警告。把所有「工作日」共用同一個日曆，可能改變計算結果。

## 6　Scope and verification · 範圍及核證

The Department of Justice’s [current lists](https://data.gov.hk/en-data/dataset/hk-doj-hkel-list-of-legislation-current) were generated on **7 December 2026**. The [eight archives](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-current) matched their published SHA-256 values. The release key is `a06088fd2679d2bf48262ac6`. Chapter links follow HKeL updates. Each edition has its own version date.

| Layer | What ran | Boundary |
| --- | --- | --- |
| Inventory | 840 ordinances, 2,272 subsidiary entries, 62 instruments. 3,174 identifiers in each list. | The latest record can record a repeal. There are 2,361 broadly in effect including four suspended, 789 no longer in effect and 24 not yet in effect. |
| Full XML | **6,348 Lean text modules** plus [one typed index](HKLaw/EditionData.lean). Lean 4.36.0 reconstructed all **521,542,271 bytes**. Python compared each digest with the original. | All entries in this release, including placeholders. 105 Chinese catalogue titles indicate English-only material. Two records per identifier cannot establish two substantive texts. |
| Hierarchy | The [Lean executable](CheckProvisions.lean) checked **1,134,167** structural entries against their enclosing paths and the edition index, including 177,616 section elements. | [Status markers](docs/PROVISIONS.md) identify paths to review. This is an executable check of extracted data. The kernel checks the general rules separately. |
| Markup | **659,426** `ref` elements. In the strict pass 63,146 chapter links matched the list, 175 local links matched unique anchors and one chapter was unlisted. | The other **596,104** had other or absent link information under this grammar. Separate label and language checks overlap with these counts. |
| Follow-up | [719 initial review groups](results/release-review.tsv), [detailed observations](results/findings.json), [paired lookups](results/addresses.json), [four enacted corrections replayed](docs/CORRECTIONS.md) | A publisher status, printed address, source wording and applicable law are separate questions. A reviewer still needs the right point in time. |
| Bilingual patterns | [50,764 locations](docs/NORMS.md) in 24,187 paired main sections have at least one matching form, day count or age expression. | A match can omit the subject, trigger or exception. It cannot establish legal effect. |
| Constitutional readings | [512 preliminary readings](docs/RULEBOOK.md) across all 160 numbered Basic Law articles and 133 further readings for the annexes. | Article-number coverage leaves questions within articles open. |
| General reader | [1,078 readings](results/rules.json) across eight families, including the constitutional readings. Lean and JavaScript are compared on 12,896 synthetic cases. | In the [separate sample](docs/COVERAGE.md) of 48,550 paired main sections, 112 have reader entries and 48,438 have none. Specialist studies overlap. |
| Formal rules | [Examples and limits](docs/WORKED-EXAMPLES.md) include voting, company transitions, employment and wages. | Substantive formalisation is partial. No claim covers all common law, judgments, past versions or legally operative rules. |

[Article 18 and Annex III](docs/CHARTER-ANNEX-III.md) illustrate why a complete index still leaves legal work. The original list and five decisions yield 14 entries. The [implementation table](https://www.basiclaw.gov.hk/en/basiclaw/national-laws.html) gives 13 principal entries. The difference concerns the 2005 addition on foreign central bank property. Local commencement for that entry is unresolved in this study. An absent table row cannot establish that a law is inapplicable.

《基本法》正文 160 條均有初步模型。附件三按原文和五份決定重建，共有 14 項，所查實施資料表列出 13 個主要項目。涉及外國中央銀行財產的一項仍待核實本地實施資料。不能憑一張表欠缺記錄便斷定法律效力。

### Case law · 判例

The [Article 158 example](docs/CHARTER-ECONOMY.md#article-158) tests who falls within a prior order under *Ng Siu Tung*. Whether its reasoning binds a later court requires a [separate authority check](docs/REVIEW.md#case-law). No corpus-wide judgment search is included.

《吳小彤》案的例子只測試既有判令涵蓋哪些人。日後案件是否受某項判案理由約束，須另查相關判例。

### Reproduction record

Two full Lean 4.36.0 runs passed. The second reused no XML verification results. The [analysis replay](scripts/replay.py) regenerated the research tables from the archived inputs. The [test suite](scripts/check.sh) compares 17 groups of Lean outputs with the offline reader.

核對範圍涵蓋該兩份清單的全部 6,348 份 XML。每份均已轉為 Lean 資料，經 Lean 重組後，逐份比對原檔雜湊值。個別條文另有可執行的法律規則模型。**全文已轉入 Lean，法律語義仍只涵蓋部分條文。** 個案仍須核對經核證文本、適用日期、判例及事實。

[How to reproduce the run](docs/HKEL.md) · [Review checklist](docs/REVIEW.md) · [Source conventions](docs/SOURCES.md) · [Release evidence](results/release.json)

Data from the Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK. The Government of the Hong Kong Special Administrative Region and relevant organisations retain intellectual property rights in the data. Independent research. No official endorsement or legal advice.
