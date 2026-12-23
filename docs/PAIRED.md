# When the two texts point to different provisions · 中英文本引向不同條文時

**Three passages merit priority review.** In one, a letter changes the target to a subsection that the chapter does not contain. In another, both destinations exist but concern different records. In the third, a pair of parentheses distinguishes service of a notice from withdrawal.

**三處值得優先覆核。** 一處相差字母 A，所引的款在該條下找不到。另一處兩個條號都存在，但規管的紀錄不同。第三處相差一對括號，可能令讀者由送達通知書的條文轉到撤回通知書的條文。

[Ten selected observations · 十項節錄](../results/paired-review.tsv)　[XML comparison · 文本核對](../scripts/paired.py)　[Tests · 測試](../tests/test_paired.py)

The evidence comes from the [Department of Justice catalogues](https://data.gov.hk/en-data/dataset/hk-doj-hkel-list-of-legislation-current) generated on **7 December 2026** and the matching [HKeL XML archives](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-current), release `a06088fd2679d2bf48262ac6`. Dates below identify the compared chapter versions. The chapter links follow updates to HKeL. Under [Cap. 1 s. 10B, as explained by the Department of Justice](https://www.doj.gov.hk/en/our_legal_system/law_in_the_hksar.html), both language texts are equally authentic. An observed difference does not determine a legal reading, invalidate an act or establish the need for an amendment.

本頁按 2026 年 12 月 7 日的一覽表核對同批法例。下列日期指條例的版本，連結則隨電子版香港法例更新。中英文本同等真確。下列建議供人手核對，並無裁定法律效力，亦不代表官方已確認或更正。

## Priority reviews · 優先覆核

### 1 · Which body may be designated? · 可指定哪個機構？

**Adoption Ordinance, Cap. 290 s. 28(1)(b)** · 2025-08-24 · `s28_1_b` · [English](https://www.elegislation.gov.hk/hk/cap290!en) / [中文](https://www.elegislation.gov.hk/hk/cap290!zh-Hant-HK)

Both passages concern the Director’s certification when an applicant designates an accredited body in an authorization. The English citation is **27A(3)** and the Chinese is **27(3)**. Section 27 ends at subsection (2) in both editions. Section 27A(3) provides for this designation in a local adoption. The Chinese text of s. 28(4) also refers to 27A(3).

The [enacted English amendment, Ord. 28/2004, A1679](https://www.legco.gov.hk/yr03-04/english/ord/ord028-04-e.pdf#page=24) contains 27A(3). The [Chinese committee paper, PDF p. 29](https://www.legco.gov.hk/yr03-04/chinese/hc/papers/hc0618cb2-2797c.pdf#page=29) already shows 27(3) in draft wording. The Chinese comparison here relies on the released XML for the consolidated law. **Review the possibility of a missing A in this specific citation.**

《領養條例》第 28(1)(b) 條涉及在授權書中指定獲認可機構。英文引第 27A(3) 條，中文引第 27(3) 條。第 27 條只有兩款，第 27A(3) 條才訂有上述指定安排。宜對照第 28(4) 條及制定文本，核實此處是否漏了 A。上述中文委員會文件屬草擬階段的證據。

### 2 · Which directors’ records? · 哪一類董事紀錄？

**Companies Ordinance, Cap. 622 s. 619(6)** · definition of *specified record*, paragraph (b) · 2026-11-16 · `s619_6_b` · [English](https://www.elegislation.gov.hk/hk/cap622!en) / [中文](https://www.elegislation.gov.hk/hk/cap622!zh-Hant-HK)

The headwords and paragraph align. Directors’ resolutions passed without a meeting point to **481(1)** in English and **483(1)** in Chinese. Both numbers exist. The inserted definition in Ord. 35/2018 s. 64(7) already shows the difference in the [English text, A2629](https://www.cr.gov.hk/en/publications/docs/es12018224935-e.pdf#page=52) and the [Chinese text, A2628](https://www.cr.gov.hk/tc/publications/docs/cs12018224935-c.pdf#page=52).

Section 481(1)(b) expressly covers resolutions without a meeting. Section 483(1) concerns decisions of the sole director of a private company, with an exception for a written resolution. The adjacent paragraph (c) cites 483(1) in **both** languages for that separate category. **Review 481(1) as the candidate for paragraph (b) alone.** Replacing every occurrence of 483(1) would also change (c).

《公司條例》第 619(6) 條「指明紀錄」定義的 (b) 段涉及董事不舉行會議而通過的決議。英文引第 481(1) 條，中文引第 483(1) 條。2018 年修訂條例的中英文制定文本已見此差異。第 481(1)(b) 條明列這類決議。第 483(1) 條涉及私人公司唯一董事的決定，並有書面決議的例外。應只覆核 (b) 段，切勿一併改動 (c) 段。

### 3 · Service or withdrawal? · 送達還是撤回？

**Road Traffic (Driving-offence Points) Ordinance, Cap. 375 s. 2(2)(a)(i)** · 2026-08-03 · `s2_2_a_1` · [English](https://www.elegislation.gov.hk/hk/cap375!en) / [中文](https://www.elegislation.gov.hk/hk/cap375!zh-Hant-HK)

The printed label is **(i)** even though its XML key ends in `_1`. The citation concerns service of a fixed penalty notice under [Cap. 240](https://www.elegislation.gov.hk/hk/cap240!en), version 2026-01-01. Read the whole expression. English gives **3(3) or (4)** and Chinese **第3(3)或4條**. A literal section-level reading of the second number would lead to withdrawal under s. 4. Section 3(4) provides another method of service.

The [Chinese Gazette, Ord. 13/2024 s. 71(1), A1276](https://www.gld.gov.hk/egazette/tc_chi/gazette/file.php?extra=0&no=26&number=13&type=1&vol=28&year=2024#page=111) shows the same bare 4. The [earlier English Bill, cl. 66(1), C4093](https://www.legco.gov.hk/yr2023/english/bills/b202312082.pdf#page=109) contains (4). Its clause number differs from the enacted section number. **Check whether 第3(3)或(4)條 was intended.**

《道路交通(違例駕駛記分)條例》第 2(2)(a)(i) 條涉及根據[第 240 章](https://www.elegislation.gov.hk/hk/cap240!zh-Hant-HK)送達定額罰款通知書。中文的「第3(3)或4條」可能把讀者引至關乎撤回通知書的第 4 條。第 3(4) 條則關乎另一種送達方式。宜核對「4」是否欠了一對括號。中文憲報亦見此寫法。

## A historical question and six character checks · 一項歷史問題及六處字形核對

**Cap. 7 s. 141(2)** · 2024-04-19 · [English](https://www.elegislation.gov.hk/hk/cap7!en) / [中文](https://www.elegislation.gov.hk/hk/cap7!zh-Hant-HK). This concerns agreements lodged under s. 18(2)(c) **before 1 July 1985**. Section 141(1) identifies an amending Ordinance, No. 32 of 1985. The English exception names its s. 3(b) and the Chinese exception names s. 3(a). Consult that instrument’s original ss. 3 and 28 and the then applicable tenancy provision. We have not established which 1985 paragraph governs. Looking up today’s Cap. 7 s. 3 would inspect the wrong instrument. See also [continuity and transitional references](CONTINUITY.md).

第 7 章第 141(2) 條的中英文分別提述 **1985 年第 32 號條例**第 3(a) 及 3(b) 條，涉及 1985 年 7 月 1 日前提交的協議。須核對當年修訂條例第 3 及 28 條和當時適用的租務條文。現階段未能判定應採哪一段。

| Passage · 條文 | English | 中文 | Check against · 對照 |
| --- | --- | --- | --- |
| [Cap. 113](https://www.elegislation.gov.hk/hk/cap113!en) s. 11(5) | `5(1)` | `5(l)` | The grant power is at lettered paragraph 5(l) · 撥款權在 (l) 段 |
| [Cap. 6](https://www.elegislation.gov.hk/hk/cap6!zh-Hant-HK) s. 129(3), (4) | `(1)(i)` | `(l)(i)` | Numbered subsection 129(1) · 涉及簿冊和文件的第 (1) 款 |
| [Cap. 51D](https://www.elegislation.gov.hk/hk/cap51D!en) reg. 28(1)(a)(i), (2)(b)(i), (2)(b)(iii) | `7(l)(a)` twice, `26(l)(a)` | `7(1)(a)` 兩處、`26(1)(a)` | Numbered subregulations 7(1), 26(1) · 兩處均有第 (1) 款 |

Digit **1** (U+0031) and lowercase **l** (U+006C) differ in the XML. Compare the typeset source, any amendments and the markup before considering a correction. A global substitution would damage valid paragraph labels. 這六處須先核實原印本、修訂及電子轉錄，不能把字母 l 與數字 1 一律互換。

## How 471 comparisons were narrowed · 如何篩查 471 組差異

The [initial scan](../scripts/findings.py) compared unlinked, recognized reference labels at the same XML address and level. Of 56,563 common sources, 54,006 had matching multisets, 2,086 had more complex differences and **471** had one unmatched label per language. We reopened the **278 XML members** from the **139 chapter pairs** involved in those 471, verified the lists, eight archive digests and member hashes, and reproduced each exchange. The [second pass](../scripts/paired.py) applies these routes in order.

| Route | Rows | Meaning · 意義 |
| --- | ---: | --- |
| `check_address` | 4 | Printed path missing or different · 印本路徑未能對齊 |
| `check_definition` | 5 | Enclosing bilingual terms missing or different · 所屬定義未能對齊 |
| `same_tokens` | 392 | Same multiset of visible number and parenthesis tokens · 可見數字及括號標記的出現次數相同 |
| `both_present` | 31 | Both signals visible on both sides, other counts differ · 兩種文本均見兩個標記，整體次數不同 |
| `read_context` | 39 | Read neighbouring passages, target and amendment history · 須核對上下文、所引條文及修訂沿革 |

The ten rows in the [review table](../results/paired-review.tsv) are human selections from the 39. These routes prioritize reading. Matching counts can hide a swap, and tags alone can manufacture a mismatch. For example, in Cap. 117 s. 29BA the leading 2 of the Chinese 29BK sits outside the reference tag. Cap. 374 s. 39J(15) uses the same XML paragraph key under different definitions, *healthcare professional* and *subsequent conviction*. In Cap. 41 s. 95ZB(3), a citation in the English lead-in appears in the Chinese subparagraphs. None of these observations alone justifies changing a number.

初步比對以相同位置和層級的引用標記為準。第二輪保留標記前後的文字，排除嵌套的獨立條款，再核對印本層級及定義。表內十項從須查閱上下文的 39 組中人手選出。第 117 章的「29BK」被標記分開，第 374 章同一鍵值落在不同定義，第 41 章則把提述分置於引言和分段。這些情況只憑標記不足以改動引文。此篩查未涵蓋所有引用，也沒有估計全港法例的錯誤數目。

## What Lean verifies · Lean 的核對範圍

[HKLaw.Paired](../HKLaw/Paired.lean) takes the reviewed citations and topic labels as inputs. The three witnesses check a missing subsection, a pair of existing provisions about different records, and two possible readings of the notice provision. The last example makes the assumption about the bare 4 explicit. Treating it as a continuation of s. 3 yields the same address as English.

`no_existence_only_selector` uses the directors’ records example and a synthetic reversal. Both addresses exist in both examples. A procedure given only those two yes/no answers must return the same choice twice, so it cannot always identify which side names the board records. The proof concerns the information available to that procedure. The model leaves the legal interpretation to readers.

Lean 按人手核實的條號及主題作條件核對。把董事紀錄的兩個條號對調，兩邊仍同樣存在。只知條文是否存在，便不能保證每次都能選到關乎董事會紀錄的一邊。至於通知書一例，如把「4」視為第 3 條的第 (4) 款，兩種文本便會指向同一位置。

## Reproduce · 重現

Use a [downloaded release](DOWNLOADS.md) containing `raw/` and `complete/audit.json`. Run the first Python command to reproduce the pinned findings, even if a fresh scan already exists. The review is pinned to the exact catalogues. For later releases, run `findings.py` without `--legacy-act-veto` and use `--triage` to omit all earlier judgements. The tools write TSV to standard output and route counts to standard error.

須備有同批原始檔及審核結果。如要重現既定結果，先執行第一個 Python 指令，即使已有重新掃描的結果。其他批次執行 `findings.py` 時省略 `--legacy-act-veto`，並使用 `--triage` 重新分類，不會沿用舊批次的人工評語。

```sh
release=.cache/hkel/all/a06088fd2679d2bf48262ac6
python3 scripts/findings.py "$release" --legacy-act-veto
python3 scripts/paired.py "$release" --triage > /tmp/paired-all.tsv
python3 scripts/paired.py "$release" | diff -u results/paired-review.tsv -
python3 -m unittest discover -s tests -p test_paired.py
```
