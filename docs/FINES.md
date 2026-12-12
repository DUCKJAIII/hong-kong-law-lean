# Reading Hong Kong fine levels · 香港法例的罰款級數

The 7 December 2026 release yields **5,812 matched mentions at 5,759 printed locations in 778 chapters**. Each row gives a conditional Schedule 8 value. A section can state different alternatives, authorize regulations, cover several offences, or impose an additional daily fine. Counting rows cannot give a count of offences or a sum payable.

2026 年 12 月 7 日的資料中，778 章法例共有 5,759 個條文位置的中英文級數序列吻合，涉及 5,812 次提述。每行只列出按第 221 章附表 8 查得的相應款額。同一條文可以訂明不同情況的罰則、授權訂立規例，或另訂每日罰款。行數不代表罪行數目，亦不能把款額相加當作應繳罰款。

| Level 級數 | HK$ 港元 | Matched mentions 配對次數 |
|---:|---:|---:|
| 1 | 2,000 | 653 |
| 2 | 5,000 | 824 |
| 3 | 10,000 | 1,314 |
| 4 | 25,000 | 853 |
| 5 | 50,000 | 981 |
| 6 | 100,000 | 1,187 |

## What the law supplies · 法律依據

The Criminal Procedure Ordinance (Cap. 221, both editions dated 14 May 2026) connects an offence expressed by level to [Schedule 8](https://www.elegislation.gov.hk/hk/cap221/sch8) under [s. 113B(1)](https://www.elegislation.gov.hk/hk/cap221/s113B). Subsection (2) uses the same scale where a provision specifies a level that may be prescribed under subsidiary legislation. The latter can set a limit on what regulations may prescribe. Under [s. 101F(a)](https://www.elegislation.gov.hk/hk/cap221/s101F) a prescribed penalty generally supplies a maximum upon conviction. See also the [Department of Justice drafting guide, paras. 6.5.2–6.5.3 and n. 21](https://www.doj.gov.hk/en/publications/pdf/drafting_book_2012_e.pdf#page=80).

A separate route under [s. 113C(1)–(3)](https://www.elegislation.gov.hk/hk/cap221/s113C) handles fines expressed **in money**. For eligible whole-dollar values from $1 to $100,000, its six bands end at the six values above. The first band starts at $1 and each subsequent one starts one dollar above the prior endpoint. The provision excludes amounts above the table, daily fines or penalties, fines or penalties calculated per unit of time or measurement or by specified numbers of persons or objects, and statutory fixed penalties. These exclusions belong to this route. The extractor does not convert monetary strings.

For example, an eligible $2,001 monetary provision maps to level 2 and thus $5,000 in this edition. The same input classified as a fixed penalty returns `none`, meaning that this model gives no conversion. Sections 113B(3) and 113C(4) permit adjustments by regulation to reflect inflation. Under [s. 101J](https://www.elegislation.gov.hk/hk/cap221/s101J), where a penalty is amended between commission of an offence and conviction, the original penalty applies unless the amended one is lighter. The comparison of complete penalties and selection of the relevant law are external judgments.

《刑事訴訟程序條例》第 113B(1) 條把罪行的罰款級數連繫至附表 8。第 (2) 款另處理可由附屬法例訂明的罰款級數。第 101F(a) 條一般以訂明的刑罰為定罪後可判的上限。第 113C 條另訂以款額表達的罰款如何換算級數，並排除超逾列表上限、每日、按時間或計量單位或指明人數或物件數目計算的罰款或罰則，以及定額罰款。第 101J 條涉及犯案至定罪期間刑罰的修訂，須另行判斷修訂後的刑罰是否較輕。適用版本、例外、免責辯護及判刑均須另行核實。

## Three different readings · 三種讀法

* [Companies Ordinance, Cap. 622 s. 107(6)](https://www.elegislation.gov.hk/hk/cap622/s107) refers to a breach of subsection (2). The company and each responsible person face a level 3 provision. A further $300 per day for a continuing offence is separate. 第 3 級對應 10,000 元，持續罪行另有每日 300 元的規定。
* [Waterworks Ordinance, Cap. 102 s. 37(2)](https://www.elegislation.gov.hk/hk/cap102/s37) permits a regulation to create an offence with a fine up to level 4. Applying the $25,000 limit as a freestanding offence would skip the regulation. 第 4 級在此限制規例可訂明的罰款，仍須查閱有關規例。
* [Cap. 106B reg. 3(2)](https://www.elegislation.gov.hk/hk/cap106B/s3) uses level 2 for a first such offence and level 3 for a subsequent one on summary conviction. `lookup "106B" "s3_2"` preserves both ordinals. 初犯與其後再犯各有不同級數，只可按適用情況選讀。

## Why some locations are withheld · 未配對的原因

[The review list](../results/fines.json) contains **226 locations** where at least one side produced a match and the ordered lists differed. Empty means no accepted match in this pass. It can reflect wording, markup, scope exclusions or a different scale. At the 15 locations where both lists were nonempty, every difference was a repeated instance of the same numeral. For instance, [Cap. 511 s. 55(3)(a)(ii)](https://www.elegislation.gov.hk/hk/cap511/s55) refers back to the same fine in English and repeats level 6 in Chinese. [Cap. 553 ss. 47–48](https://www.elegislation.gov.hk/hk/cap553/s47) express the individual and other cases with two English mentions and one Chinese mention.

**A different scale accounts for an important false alarm.** The Banking Ordinance (Cap. 155) contributes 167 withheld locations. At [s. 101E(5)(b)](https://www.elegislation.gov.hk/hk/cap155/s101E), 第5級罰款 corresponds to *tier 5*. [Section 132B](https://www.elegislation.gov.hk/hk/cap155/s132B) directs the reader to [the Thirteenth Schedule](https://www.elegislation.gov.hk/hk/cap155/sch13), where tier 5 is $100,000. A lookup by Chinese numeral alone would return $50,000 on the ordinary scale. The [HKMA's 1997 account at para. 33](https://brdr.hkma.gov.hk/eng/doc-ldg/docId/getPdf/19970131-1-EN/19970131-1-EN.pdf#page=8) explains the nine tiers.

**Four character-level observations warrant checking against a verified copy.** Release replay checks the exact English letter or digit and the Chinese level at each address. The suggested readings below are for editorial verification. No correction is applied to the input.

| Source and edition 出處及版本 | English XML | 中文 | Candidate reading 待核讀法 |
|---|---|---|---|
| Cap. 228 [s. 14](https://www.elegislation.gov.hk/hk/cap228/s14), [s. 15](https://www.elegislation.gov.hk/hk/cap228/s15), [s. 22(1)](https://www.elegislation.gov.hk/hk/cap228/s22), 14 May 2026 | `level l` ends in lowercase L (U+006C) | 第1級 | `level 1` |
| Cap. 602 [s. 42(5)](https://www.elegislation.gov.hk/hk/cap602/s42), 1 August 2026 | `leve1 4` contains digit 1 (U+0031) | 第4級 | `level 4` |

226 個位置的配對結果不同，當中 15 個兩邊皆有數字的位置只涉及相同數字重複出現。第 155 章《銀行業條例》佔 167 個未配對位置。該章第 132B 條另指向附表 13，第 5 級為 100,000 元。只讀中文數字而套用第 221 章附表 8 會得出 50,000 元。上表列出另外四處英文字母與數字外形相近的情況，只屬電子文本校核線索，須對照經核證文本，不能據此斷言法例有誤。

## Reproduce and inspect · 重現與查核

[The script](../scripts/fines.py) uses the verified catalogue, archive and member hashes. It requires current same-version in-effect ordinance or subsidiary legislation pairs and explicit operational section status. It drops excluded or non-operational subtrees, selected partial-commencement warnings, schedules, tables, notes, definitions and marked quotations. A printed address and all its printed ancestors must be unique. The English patterns cover `fine at level N` and `fine not exceeding level N`. Chinese patterns cover 第N級罰款, 第N級的罰款 and specified 罰款不超過第N級 variants. Only identical ordered sequences pair. Fifty-two locations have multiple paired mentions.

The [TSV](../data/fines_20261207.tsv) preserves edition dates, printed locations, ordinals, levels, amounts and review cues. `liability` and `prescription` require paired local wording cues, and `context` is the fallback. Section-wide flags identify terms about continuing offences, imprisonment, procedure, repeat offences, qualifications or rulemaking in either language. A flag may belong to a different branch. Missing flags do not establish absence. These filters cannot resolve unmarked quotations, special regimes, commencement dates or defences.

[Lean](../HKLaw/Fines.lean) proves the monetary domain and bounds and checks [every stored occurrence](../HKLaw/FineData.lean) against the six amounts. `reviewed` requires external applicability and role inputs. `amended` takes the external comparison. The kernel checks the encoded data and rules. The XML extraction and their legal interpretation remain separate review steps.

```sh
python3 -B scripts/fines.py --check
python3 -B scripts/fines.py --from-release .cache/hkel/all/a06088fd2679d2bf48262ac6 --check
```

The first command rebuilds from the committed TSV and withheld list. The second requires the matching private release and independently re-extracts both lists, checks both bilingual fine scales, and rechecks the four spellings. Source data © HKSAR Government and relevant organisations, Department of Justice via DATA.GOV.HK.

首個指令利用已提交的表格及未配對清單重建結果。第二個指令須備有指定版本的本地資料，會重新抽取兩份清單，核對兩套中英文罰款表及四處字形。Lean 核實的是已編碼的規則和每行級數與金額的對應。詞語標記只供定位，未能證明法律適用、刑責或實際罰款。僅供研究，並非法律意見。
