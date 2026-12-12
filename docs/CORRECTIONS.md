# Four corrections in Hong Kong legislation · 香港法例四宗修訂實例

The Chinese and English texts of the Registered Designs Rules once pointed to **different section numbers**. In another law, the same Chinese words appeared twice and only the second occurrence needed changing. Together these cases show why a check needs the exact passage, language and version.

《註冊外觀設計規則》的中英文文本曾指向不同條號。另一項法例則兩次使用同一中文詞語，只有第二處需要修改。核對時須記下所涉條文、語言、版本及具體位置。

All four corrections below **were enacted**. The bills and committee records explain the problem. The Gazette gives the final wording and commencement. We replayed each change and checked the corresponding English and Traditional Chinese passages in one HKeL release.

以下四項修訂均已制定。法案委員會文件交代修訂原因，憲報則載有最終條文和生效安排。我們重現四宗修訂，並核對同一批電子版香港法例中的八處中英文文本。

[Python checker · 核對程式](../scripts/corrections.py)　[Lean decisions · 判定規則](../HKLaw/Corrections.lean)　[Tests · 測試](../tests/test_corrections.py)　[Recorded results · 核對結果](../results/current-corrections.json)

## What the release showed · 這批資料的核對結果

The [DoJ catalogues](https://data.gov.hk/en-data/dataset/hk-doj-hkel-list-of-legislation-current) generated on 7 December 2026 identify release `a06088fd2679d2bf48262ac6` in this project. All four pairs had matching version dates. **None of the four historical patterns recurred in these eight passages.** The result covers the selected nodes in the [current-version archives](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-current). It says nothing about other defects or the legal effect of prior acts.

本次使用 2026 年 12 月 7 日產生的一覽表。四組中英文本的版本日期均相符，**這八處未再出現所測試的四種歷史問題**。結果只適用於下表指定位置，並未評定其他條文或過往行為的法律效力。

| Chapter · 章 | XML `temporalId` | Version · 版本 | Signal in both languages · 中英文核對結果 |
| --- | --- | --- | --- |
| 522A | `s20_2` | 2026-09-24 | Final reference 33 · 末處引第 33 條 |
| 480 | `s46_3` | 2026-08-01 | Individual act, then class of acts · 先指個別作為，後指同類作為 |
| 192 | `s10_1_a` | 2025-08-24 | 6(1)(a) exists at that level · 條文結構吻合 |
| 520A | `s8_2_b` | 2025-08-24 | No subsidiary-legislation label after the memorandum title · 備忘錄名稱後沒有附屬法例標示 |

## What changed · 修訂內容

| Affected passage · 涉及條文 | Bill clause · 草案條次 | Enacted provision · 已制定條次 | What to check · 核對重點 |
| --- | --- | --- | --- |
| Cap. 522A s. 20(2) | 2024 cl. 106 | [Ord. 21/2024 s. 105, A2229](https://www.legco.gov.hk/yr2024/english/ord/2024ord021-e.pdf#page=54) | Two languages, two numbers · 雙語條號不符 |
| Cap. 480 s. 46(3) | 2024 cl. 97 | [Ord. 21/2024 s. 96, A2223–2225](https://www.legco.gov.hk/yr2024/english/ord/2024ord021-e.pdf#page=51) | Which occurrence? · 哪一次提述？ |
| Cap. 192 s. 10(1)(a) | 2025 cl. 77 | [Ord. 31/2025 s. 79, A3991](https://www.legco.gov.hk/yr2025/english/ord/2025ord031-e.pdf#page=80) | Missing subsection · 欠缺款號 |
| Cap. 520A s. 8(2)(b) | 2025 cl. 146 | [Ord. 31/2025 s. 149, A4093](https://www.legco.gov.hk/yr2025/english/ord/2025ord031-e.pdf#page=131) | Document type · 文件性質 |

**Dates matter.** The two Part 15 amendments in the [2024 Ordinance, s. 1(2)–(4), PDF pp. 13–14](https://www.legco.gov.hk/yr2024/english/ord/2024ord021-e.pdf#page=13) took effect on 18 August 2024, after the 30-day period beginning on 19 July. The separate arrangements for Parts 6 and 10 explain why the date printed at the front cannot be applied throughout. The two [2025 amendments, s. 1(2)–(3), PDF p. 27](https://www.legco.gov.hk/yr2025/english/ord/2025ord031-e.pdf#page=27) took effect on 24 August 2025. Neither was among the provisions deferred to 1 January 2026.

**生效日期**　上述 2024 年兩項修訂同屬第 15 部，於 2024 年 8 月 18 日生效。第 6 和第 10 部另有安排。上述 2025 年兩項修訂於 2025 年 8 月 24 日生效，均不在延至 2026 年 1 月 1 日生效的條文之列。

## 1 · The English text already said 33 · 英文本原已指向第 33 條

**Registered Designs Rules, Cap. 522A s. 20(2).** The Chinese text referred to **第 34 條** where the English text referred to **33**. The Department of Justice confirmed the discrepancy in the [17 June 2024 minutes, PDF pp. 57–58](https://www.legco.gov.hk/yr2024/chinese/bc/bc104/minutes/bc10420240617.pdf#page=57). The [Bills Committee report, para. 41](https://www.legco.gov.hk/yr2024/english/hc/papers/hc20240621cb4-912-e.pdf#page=13) records that the error went undetected when the Rules took effect in 1997. The enacted amendment changed the Chinese reference to **第 33 條**.

《註冊外觀設計規則》第 20(2) 條涉及影響申請中權利的交易。英文原已提述第 33 條，[修訂條例第 105 條](https://www.legco.gov.hk/yr2024/chinese/ord/2024ord021-c.pdf#page=54)把中文的「第 34 條」改為「第 33 條」。

**`numbers`**　Compare an aligned pair of single citations. Here the final reference is the only standalone section number in a `ref` element. The earlier range beginning at 33(2) is outside the comparison. The synthetic control matches 34 with 34. 只比較末處的單一條號，略過較早由第 33(2) 條開始的範圍。中英同指 34 的模擬例子不會觸發提示。

## 2 · One act or a class of acts? · 個別作為還是一類作為？

**Sex Discrimination Ordinance, Cap. 480 s. 46(3).** The Chinese wording repeated **該作為**. The first occurrence concerned the particular act alleged against an employee. The second concerned steps to prevent acts of that kind during employment. Only the second changed to **該類別的作為**. See the [Bills Committee report, para. 40, PDF pp. 12–13](https://www.legco.gov.hk/yr2024/english/hc/papers/hc20240621cb4-912-e.pdf#page=12) and the [discussion of the English wording, PDF pp. 55–56](https://www.legco.gov.hk/yr2024/chinese/bc/bc104/minutes/bc10420240617.pdf#page=55).

《性別歧視條例》第 46(3) 條涉及僱主的免責辯護。第一處「該作為」指僱員被指稱作出的個別作為，第二處則涉及僱主為防止同類作為而採取的措施。[修訂條例第 96 條](https://www.legco.gov.hk/yr2024/chinese/ord/2024ord021-c.pdf#page=51)只改第二處。

**`acts`**　Match two ordered expressions from a small bilingual vocabulary. The old text flags position 2. A blanket replacement would flag position 1. Two individual acts in both languages pass the control. 程式按次序比較兩處用語。舊文本的第二處會觸發提示，若一律替換反會改錯第一處。兩種文本均兩次指個別作為時不會提示。

## 3 · A missing level · 欠了一層款號

**Matrimonial Proceedings and Property Ordinance, Cap. 192 s. 10(1)(a).** A reference concerning orders for children changed from **s. 6(a)** to **s. 6(1)(a)**. A Department of Justice drafter identified the original reference as erroneous in the [6 June 2025 minutes, PDF pp. 58–59](https://www.legco.gov.hk/yr2025/chinese/bc/bc54/minutes/bc5420250606.pdf#page=58).

《婚姻法律程序與財產條例》第 10(1)(a) 條原引第 6(a) 條。[修訂條例第 79 條](https://www.legco.gov.hk/yr2025/chinese/ord/2025ord031-c.pdf#page=80)補回第 (1) 款，改為第 6(1)(a) 條。

**`level`**　The release check reads the relevant section 6 branch in each document and compares paragraph names, XML nesting and temporal IDs. It keeps all possible one-subsection insertions as leads. A matching direct paragraph always wins, as in the synthetic control. 按第 6 條各款、段的標記及層次核對，列出可能欠缺的一層款號。如已有直接相符的段落，則不作提示。

## 4 · A document with the wrong label · 文件類別錯配

**Discovery Bay Tunnel Link Regulation, Cap. 520A s. 8(2)(b).** A parenthesis described an effluent standards technical memorandum as subsidiary legislation under Cap. 358. The drafter explained why the memorandum did not have that classification. The amendment removed the parenthesis, leaving the named memorandum in place. [6 June 2025 minutes, PDF p. 59](https://www.legco.gov.hk/yr2025/chinese/bc/bc54/minutes/bc5420250606.pdf#page=59)

《愉景灣隧道及連接道路規例》第 8(2)(b) 條把一份關於排放標準的技術備忘錄標示為第 358 章的附屬法例。[修訂條例第 149 條](https://www.legco.gov.hk/yr2025/chinese/ord/2025ord031-c.pdf#page=131)刪除該項括號內的提述，保留備忘錄名稱。

**`label`**　Recognize the named memorandum and inspect the text immediately after it. The committee record supplies the document's classification. An identical label on genuine subsidiary legislation passes the control. 程式核對備忘錄名稱及緊隨的文字，文件性質則由法案委員會紀錄確認。同樣的標示用於真正的附屬法例時不會觸發提示。

## Reproduce the checks · 重現核對結果

Run from the repository root with Python 3.10+ and working XML support. The first command uses 12 short inputs derived from the Gazette changes, committee explanations and synthetic controls. It produces four `flag` results before amendment, four `no_match` results after amendment and four `no_match` controls. The second runs the tests. The third reads the [downloaded release](DOWNLOADS.md) without network access.

在專案根目錄依次執行。第一行重現十二個簡化例子，修訂前四項均有提示，修訂後及對照組合共八項均無提示。第二行執行測試，第三行讀取已下載的法例檔案。重現原結果須使用同一批資料。

```sh
python3 scripts/corrections.py
python3 -m unittest discover -s tests -p test_corrections.py
python3 scripts/corrections.py --current .cache/hkel/all/a06088fd2679d2bf48262ac6/raw
```

The release check uses [the HKeL reader](../scripts/hkel.py) to load both lists and verify the four relevant ZIPs against their SHA-256 digests. It checks sizes where supplied, member paths, language, document type, active status and version alignment. It selects a unique main-body `temporalId`, excluding notes, quoted structures and the table of contents. The [saved JSON](../results/current-corrections.json) contains the two catalogue digests and abbreviated results. It omits the chapter text.

核對程式按兩份一覽表驗證四個相關壓縮檔的 SHA-256，檢查檔名、語言、文件類別、狀況及版本。只取正文中唯一相符的位置，排除附註、引文及目錄。結果檔只載摘要及校驗資料。

### Supply reviewed excerpts · 自行提供已核對的片段

Use `--input FILE` for a JSON array or `--input -` for standard input. Each object carries `source`, `version`, `check` and `facts`. For example, this fragment yields `flag` only after the caller confirms alignment.

```json
[{"source":"Cap. 522A s.20(2)","version":"before","check":"numbers",
  "facts":{"en":"section 33","tc":"第34條","aligned":true}}]
```

| Check | What matching can establish · 可直接比較 | Evidence supplied separately · 另須核實 |
| --- | --- | --- |
| `numbers` | Single `en` and `tc` citation paths · 單一條文路徑 | `aligned` confirms the same passage, date and target instrument · 相同位置、日期及所引法例 |
| `acts` | Two ordered phrases in each of the `en` and `tc` arrays · 每種語言兩個詞組 | `aligned` confirms occurrence order and the applicability of the two meanings · 對應次序及語義 |
| `level` | `reference` compared with a list of `paths` · 提述及候選路徑 | `layout_checked` confirms the relevant branch is complete for the date · 確認該版本相關結構完整 |
| `label` | `parenthesis` is a label, or `""` for observed absence · 括號標示或已確認並無標示 | `is_subsidiary` classifies the named document independently · 另行確認文件性質 |

A `flag` asks for human review. A `no_match` means this particular pattern was absent. The checker returns `unassessed` for missing necessary evidence, unsupported expressions or mismatched editions. Invalid archives or malformed input records stop the run. Lean proves conditional rules about the extracted values, including when a direct paragraph overrides a possible longer path. The XML extraction and legal classifications remain separate assumptions.

`flag` 提示人手覆核，`no_match` 表示未見所測問題。必要證據不足、用語未能辨識或版本不同時，結果為 `unassessed`。Lean 核對已抽取數值的判定規則。文本擷取和法律分類仍須另行核實。舊提述的法律效力另見[過渡及保留條文](CONTINUITY.md)。
