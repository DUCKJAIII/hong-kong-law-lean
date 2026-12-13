# Which chapters have a model? · 每一章做到哪一步？

[Search the catalogue](../site/index.html#en/catalogue) · [中文目錄](../site/index.html#tc/catalogue) · [All 3,174 identifiers](../results/coverage.tsv) · [Section ledger](../data/sections_20261207.tsv.gz) · [Unpaired cases](../results/coverage-unpaired.tsv) · [Summary](../results/coverage.json)

**A file, a numbered section, an extracted phrase and a checked legal reading are four different units.** All 6,348 XML files in the dated release were checked as Lean data. The general [interactive reader](RULEBOOK.md) represents all 160 numbered Basic Law articles. There is still extensive substantive work on other enactments and on the interpretations within those articles.

**檔案、條號、字句和可運算的法律讀法各有不同計算單位。** 本批 6,348 份 XML 均已作為 Lean 資料核對。《基本法》正文 160 條逐條有初步讀法。其他法例及各條中的細節仍有大量工作。這裏沒有把檔案覆蓋率當作法律規則完成率。

## One reproducible denominator · 可重算的一組條號

The [builder](../scripts/coverage_index.py) joins two ledgers by edition and preorder position. The restricted main-section sample uses chapter types O and S, the dated catalogue screen, an operational ancestor path, an explicit operational section, a unique main-section XML identifier, and the same printed section number in both editions. Schedules, instruments, nonstandard nesting and many historical records fall outside it. A matching main section can still carry a [warning](QUALIFICATIONS.md).

| Step · 步驟 | Count |
| --- | ---: |
| Eligible English section keys · 英文 | 48,714 |
| Eligible Traditional Chinese section keys · 繁體中文 | 48,555 |
| Intersection for 2,203 chapter identifiers · 兩邊相符 | **48,550** |
| Of those, sections with a general reader entry · 已有通用讀法的條號 | **112** |
| Of those, sections without a general reader entry · 尚無通用讀法的條號 | **48,438** |
| One side only · 僅一邊通過篩查 | 169 |
| Warning note on at least one side within the intersection · 附註須查 | 127 |

Of the 169 one-sided keys, 139 are in editions whose title indicates English-only material, 28 require status review, and two have reused XML identifiers in the other edition, Cap. 139B s. 5A and Cap. 622 s. 403. Read the [asymmetry table](../results/coverage-unpaired.tsv) before treating any one-sided result as missing text.

**A check on our own counting.** The [independent date scan](DATE-PAIRS.md) found 12 paired sections missing from an earlier count of 48,538. All 12 were in [Cap. 1014A](https://www.elegislation.gov.hk/hk/cap1014A). Its appendix has its own numbering. Comparing just the printed numbers had allowed appendix entries to hide legitimate main sections. Separating these contexts recovers all 19 main sections and 19 matching addresses, including subdivisions, that were previously withheld as duplicates. The extra 19 addresses yield eight paired signals. The raw files and retained hierarchy are unchanged.

另一次獨立點算找出了本程式漏計的十二條主體規例，全部屬第 1014A 章。原因是附錄另有相同編號。分開處理兩種編號後，正文第 1 至 19 條全數配對，仍會攔下正文中真正重複的識別碼。這次修正針對程式的點算方法。

The 112 reader entries by section are 95 in Cap. 1, 13 in Cap. 383 and four in Cap. 622. There are 432 readings at those addresses. The 23 internal Bill of Rights articles all map to the parent section 8. Separately, 645 readings concern the Basic Law and its annexes, and one represents the status of Cap. 383 s. 4. These reconcile to 1,078 reader records.

通用讀法涵蓋這組條號中的 112 條，包括第 1 章 95 條、第 383 章 13 條及第 622 章 4 條。其中第 383 章第 8 條內的人權法案另有 23 條內部編號。其餘 48,438 條在這一欄仍為零。有的已有專題模型，有的只有文字訊號。單邊記錄也要先看語文、註記、狀態及識別碼。

## Where other studies overlap · 專題研究的重疊

Each row below reports the number of distinct paired main sections with at least one result in the named data set. Counts by chapter in the catalogue also include that study's observations outside this restricted sample. The table deliberately limits itself to data sets with a defined join. Newer studies are linked separately below.

| Data set | Paired sections with an observation | Unit within each section |
| --- | ---: | --- |
| [Reader](RULEBOOK.md) | 112 | Conditional readings and declarations |
| [Bilingual textual patterns](NORMS.md) | 24,187 | Distinct paired locations |
| [Fine levels](FINES.md) | 4,289 | Paired mentions |
| [Reference roles](ROLE-SCAN.md) | 3,016 | Paired cues |
| [Appointments](APPOINTMENTS.md) | 113 | Appointment clauses |
| [Company breaches](CORPORATE.md) | 48 | Consequence clauses |

Other models include [appeal procedure](APPEAL.md), [calendar rules](DAYS.md), [enabling powers](AUTHORITY.md), [scope words](LOCAL-SCOPE.md), [citation context](CITATION-SCOPE.md), [connected lists](CLAUSE-LISTS.md), [suspension](SOCIETIES.md), [section moves](RENUMBERING.md) and [employment](EMPLOYMENT.md). A result at one location cannot establish that the whole section has been formalized. Counts cannot be added across studies. A missing general reader record is a useful work list, not a determination that a section lacks legal effect.

上述資料集按章及條號交叉檢查。同一條文可同時有罰款、期限、定義、引用及其他規則，故不能直接相加。專題研究亦有各自的樣本。完成一項測試不代表已涵蓋整條的前提、但書、授權、過渡安排或個案適用問題。

## Inspect and reproduce · 查閱及重現

```sh
python3 scripts/coverage_index.py --chapter 383
python3 scripts/coverage_index.py --chapter 622 --gaps
python3 scripts/coverage_index.py --check
python3 -m unittest discover -s tests -p test_coverage_index.py
```

Use `--gaps` to show only paired sections without a general reader record. For underlying files see the [release instructions](HKEL.md). To review a new reading, first identify the particular version, actor, conditions, consequence and exceptions. Supply an example that changes the answer and a case in which incomplete evidence leaves it open. The [review guide](REVIEW.md) gives the relevant Hong Kong source checks.

## Local review

[Review tool](../scripts/review_pack.py) · [Tests](../tests/test_review_pack.py) · [Reading checklist](REVIEW.md)

```sh
python3 scripts/review_pack.py --progress
python3 scripts/review_pack.py --section 622 s107_2
python3 scripts/review_pack.py --section 511 s48_3
python3 scripts/review_pack.py --section 59 s6BA_5_b_i --max-chars 3000
```

Of the **48,438** sections without an entry in the general reader, **24,141** have a paired pattern and **24,297** have none in this grammar. An empty entry can still have a specialist model. The progress command checks the section index digest. The excerpt command needs the original [verified release](HKEL.md), by default in `.cache/hkel/all/a06088fd2679d2bf48262ac6`. Supply `--from DIRECTORY` to use a different location for that release.

The tool has no network or model dependency. It checks both XML digests and recovers one printed path in each version. Underscores separate numbers. For example, `s6BA_5_b_i` is 6BA(5)(b)(i). It includes direct ancestor introductions and continuations, lists skipped siblings and shows notes from the whole section separately. Notes can concern a different paragraph. The default 6,000-character ceiling rejects an oversized excerpt as a whole. Whitespace is normalized. To read the exact typography, tables and surrounding context, open the verified text.

**Efficient review.** Start with a family such as periods. Implement the calculation once and reuse it on matching operands. Run `scripts/check.sh` locally. For a disputed example, read the excerpt and retrieve any referenced provision or skipped qualification that matters. Keep one example that passes, one that fails and one with incomplete evidence. Send only the necessary excerpts and the first relevant compiler error for further review. Passing Lean checks establishes a property of the model. Check the actual meaning independently.

未有通用讀法的 48,438 條中，24,141 條有配對用語，24,297 條在這套語法下未有相符訊號。兩組均可能已有專題研究。建議先按同類規則分組，例如共用期限計算，再查有疑問的條文。工具只讀本機資料，保留上層引言、續文及全條附註，另列省略的同級條款。超出字數上限會停止輸出。不得把節錄當作完整條文。
