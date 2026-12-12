# When two definitions refer back to each other · 釋義互相提述

In the [Chinese Permanent Cemeteries Rules](https://www.elegislation.gov.hk/hk/cap1112A!en),
the entry for **ashes** mentions human remains as the material cremated.
The entry for **human remains** expressly excludes ashes. Both directions
appear in the graph. The arrows alone cannot express the exclusion.

[《華人永遠墳場規則》](https://www.elegislation.gov.hk/hk/cap1112A!zh-Hant-HK)
第 3(1) 條以人類遺骸火化後的剩餘物解釋「骨灰」，又明文將骨灰排除在
「人類遺骸」之外。圖中兩個詞互相提述，箭嘴本身無法表達「不包括」。

[296 reciprocal pairs · 互相提述詞語表](../results/definition-pairs.tsv) ·
[All cyclic groups · 循環組別](../results/definition-scan.json) ·
[225 Lean checks · 形式核對](../HKLaw/DefinitionChecks.lean) ·
[Scanner · 掃描程式](../scripts/definition_scan.py) ·
[Tests · 測試](../tests/test_definition_scan.py)

## What we found · 掃描結果

The Hong Kong Department of Justice generated the English and Traditional
Chinese [HKeL lists](https://data.gov.hk/en-data/dataset/hk-doj-hkel-list-of-legislation-current)
on **7 December 2026** at 21:39:28 and 21:39:33 respectively. We checked the
SHA-256 digests of all eight [official ZIPs](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-current)
against those lists. Each chapter has its own version date. Source URLs,
generation times, list hashes and ZIP hashes are recorded in the JSON.

| Stage · 範圍 | Count · 數目 |
| --- | ---: |
| Bilingual catalogue entries · 雙語章目 | 3,174 |
| Current ordinance and subsidiary pairs with status code 1 · 狀況代碼為 1 的條例及附屬法例 | 2,297 |
| Raw `def` elements in those pairs · 以上章目的原始釋義標記 | 35,425 EN / 35,234 中 |
| Chapters retained after XML identity and pencil-mark checks · 核對文件身分並剔除鉛筆標記後 | 2,277 |
| Chapters with at least one retained bilingual heading · 有合資格雙語詞目的章目 | 1,391 |
| Definition lists with retained headings · 有合資格詞目的釋義表 | 3,129 |
| Paired headings in those lists · 雙語詞目 | 16,966 |
| Distinct arrows between different terms · 不同詞語間的有向連線 | 9,641 |
| Terms that repeat themselves · 自我提述的詞語 | 4,106 |
| Multi-term strongly connected components · 涉及多個詞語的強連通分量 | **225** |
| Terms and chapters in those groups · 涉及詞語及章目 | 639 terms / 170 chapters |
| Direct reciprocal pairs · 直接互相提述 | **296** |
| Reciprocal pairs with both directions after a definition marker in both texts · 兩文本均在釋義標記後互相提述 | 265 |

A strongly connected component is a maximal group in which every term can
reach every other term by following arrows. A three-term loop can exist
without a direct reciprocal pair. Large groups can have several such pairs.
Of the 4,106 self-repeating terms, 3,972 form singleton components. The
remaining 134 also belong to multi-term groups.

The scan withheld 542 English-only and 2,038 Chinese-only directed matches
within the same list. It separately counted 2,366 bilingual mentions of
headings retained in another section and zero in another list of the same
section. These diagnostic matches never enter the graphs. The scan makes no
finding on drafting defects, eligibility, contradictions or translation quality.
The examples below are a directed review sample. There is no estimated
false-positive rate or recall for the collection.

**結果由詞語出現位置決定。** 225 組中，每個詞語都可以沿箭嘴到達同組的其他
詞語，當中可能經過第三個詞語。296 對是直接互相提述，與組數的計算方式不同。
只有英文或只有中文出現的連線，以及跨條提述，均不加入圖內。以上數字不能用來
推算法律漏洞、矛盾或翻譯錯誤的數目。

## Read the clauses · 條文覆核例子

| Chapter and version · 章號及版本 | Why a return arrow appears · 互相提述的原因 |
| --- | --- |
| [Cap. 57 s. 2(1)](https://www.elegislation.gov.hk/hk/cap57!en) · [中文](https://www.elegislation.gov.hk/hk/cap57!zh-Hant-HK) · 2026-05-14 | **Roles and evidence.** The contract mentions the employer and the employer entry mentions the contract. The wages and tips entries also link both ways. Read the agreement, who paid, and how the payment was recognised. 僱傭合約與僱主、工資與小費及服務費分別互相提述，須另查協議、付款來源及僱主如何處理款項。 |
| [Cap. 123 s. 2(1)](https://www.elegislation.gov.hk/hk/cap123!en) · [中文](https://www.elegislation.gov.hk/hk/cap123!zh-Hant-HK) · 2026-03-01 | **Qualification.** A composite building has both kinds of use. The reverse mention in the domestic and non-domestic entries sets the context before the definition marker. The intended use of the relevant part supplies additional information. 「住用」及「非住用」先限定為就綜合用途建築物的部分而言，再說明用途。 |
| [Cap. 1112A r. 3(1)](https://www.elegislation.gov.hk/hk/cap1112A!en) · [中文](https://www.elegislation.gov.hk/hk/cap1112A!zh-Hant-HK) · 2025-08-01 | **Exclusion.** The opening example survives even the after-marker filter. 「人類遺骸」明文不包括骨灰。兩邊的詞語均在釋義標記之後出現。 |
| [Cap. 622 s. 274(1)](https://www.elegislation.gov.hk/hk/cap622!en) · [中文](https://www.elegislation.gov.hk/hk/cap622!zh-Hant-HK) · 2026-11-16 | **Timing and measurement.** One limb concerning financial assistance looks to net assets. The net-assets entry uses the company's accounting records immediately before giving the assistance. 「資助」其中一項提到淨資產，計算時另須查閱緊接提供資助前的會計紀錄。 |
| [Cap. 1005 s. 2](https://www.elegislation.gov.hk/hk/cap1005!en) · [中文](https://www.elegislation.gov.hk/hk/cap1005!zh-Hant-HK) · 2022-10-06 | **Name collision.** A first pass counted Scout in World Scout Conference. Removing matches embedded in a longer capitalised name removes the direct constitution → Scout arrow. A longer association → Scout → constitution → association loop remains. The descriptive phrase about a Scout organisation still warrants human review. 「世界童軍會議」中的「童軍」已剔除，但「童軍組織」仍會命中，須核對該處所指。 |

The Cap. 57 employee entry repeats its own label and points to s. 4. The
scanner leaves the provision reference outside the term graph. Compare the
[separate 2022 manual analysis](DEFINITIONS.md) for clause roles and
[logical counterexamples](../HKLaw/Definitions.lean). A cycle of words does
not establish that resolving one entitlement requires first resolving itself.

## How the filter works · 篩選方法

1. Require both lists to mark a current ordinary or subsidiary chapter
   `InEffect` with status code `1`, matching type and version. Exclude instruments,
   suspended chapters, future entries and ceased chapters. Exclude 14 pairs
   failing XML identity checks and six further pairs with pencil marks. XML
   identity covers the HKLM root, document language, chapter number, status,
   metadata and main-body presence. These checks cannot settle commencement.
2. Use direct `def` children of a numbered operational main section or one of
   its numbered subsections. Reject duplicate temporal identifiers and mismatched
   names or numbers. Align the parent across languages, then require matching
   scope cues such as *In this Ordinance* and 「在本條例中」. Schedules, quoted
   provisions and definitions under other structures are outside this pass.
3. Accept exactly two plain `term` labels, original followed by a parenthesised
   translation, at the beginning of a definition or its lead-in. Both texts
   must print the same pair with the language roles reversed. Normalise Unicode
   NFC and whitespace, fold English case and reject duplicate labels in either
   language within the list. The English filter allows letters, spaces and
   hyphens, 4–90 characters. The Chinese filter allows 2–24 Han characters.
   A finite [stop list](../scripts/definition_scan.py) removes ambiguous
   headings such as *person* and *section*. Rejected labels can still shield a
   shorter term from being matched inside a longer one.
4. Omit headwords, references, notes, deletions, quoted material and tables.
   Require a marker in the first 160 normalised characters, including the
   placeholders left by omitted elements. Look for *means* or *includes* and
   「指」 or 「包括」 with several compound-word exclusions. Use leftmost,
   longest, non-overlapping matches within each language. Enforce English word
   and hyphen boundaries. Skip proper subspans of consecutive capitalised
   English words and Chinese titles in 《》. The English guard skipped 815
   candidate occurrences. Chinese substring matches remain imperfect.
5. Add an arrow only if the same source mentions the same target in both
   languages within a single definition list. Count each ordered pair once.
   Out-of-list diagnostics additionally require one retained target for each
   label in that chapter. The marker flag records whether at least one hit
   in each language follows its marker. It cannot distinguish exclusions,
   exceptions, alternatives, timing, indirect references or the force of a
   condition.

程式只接受同一條或同一款內直接列出的釋義。兩種文本的適用範圍提示必須相符，
兩邊的詞目與括號內譯名亦須逐一對應。排除重複詞目、一般用語、附表、引文、
修訂註記及條文引用後，再查兩種文本是否均有相同方向的提述。這些限制會漏掉
其他寫法。中文複合詞、專名及上下文仍可能引致誤判。

## Reproduce and inspect · 重現及核對

Run from the repository root with Python 3.10+ and working XML support.
Use the raw directory from [the bulk download](DOWNLOADS.md). The first
command below names the exact snapshot used here. Replace it when analysing
another release. The scanner runs offline and never extracts ZIP members.

```sh
raw=.cache/hkel/all/a06088fd2679d2bf48262ac6/raw
python3 scripts/definition_scan.py "$raw" -o results/definition-scan.json \
  --pairs results/definition-pairs.tsv --lean HKLaw/DefinitionChecks.lean
.cache/lean/bin/lean HKLaw/DefinitionChecks.lean
python3 -m unittest discover -s tests -p 'test_definition_scan.py'
```

The last two commands work without the raw files. The tests regenerate the
Lean module and the TSV from committed JSON and compare them byte for byte.
In the TSV, `s2_1` denotes section or rule 2(1). `both_after_marker=0`
means at least one direction lacks a post-marker match in at least one
language. In the JSON, `terms` is a zero-based list of English–Chinese pairs,
`arrows` gives the directed index pairs within a cyclic group and
`after_marker` is a subset of those arrows. Acyclic terms and arrows crossing
between groups contribute to counts only.

For each multi-term group, Python supplies two spanning traversals. Lean
uses `by decide` to check endpoint bounds and that every vertex is reachable
from zero following the recorded arrows, then following the reversed arrows.
This gives a path between any two vertices through zero. The Lean checks
cover the supplied graphs. They do not verify the XML extraction, that each
group is maximal in a larger graph, or the legal effect of its wording.

每一組多詞語的結果都有兩份遍歷紀錄。Lean 檢查每條連線的端點是否在範圍內，
並按原方向及反方向核對能否由第 0 個詞語到達所有其他詞語。核對範圍限於
已列出的圖，文本擷取、組別是否最大及法律含義仍須另行核實。

Source credit goes to the Department of Justice, Hong Kong e-Legislation,
via DATA.GOV.HK. The HKSAR Government and relevant organisations retain
the intellectual property rights in the data. Check the applicable version
and verified PDF on HKeL before relying on any provision.
