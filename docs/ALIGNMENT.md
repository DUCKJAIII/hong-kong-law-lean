# One printed provision, several XML keys · 條文編號與 XML 識別碼

**All 30 groups had one matching printed path in each edition. One expressly referred to an older version.** The most instructive example is the Audit Ordinance. The English and Chinese citations both say 4A(1), and subsection (1) is easy to find. The word *former* changes which text to read.

**30 組提述均可在中英文本各找到一個符合所引編號層級的位置，當中一組明確指向舊版本。**《審計條例》的兩種文本均引第 4A(1) 條，現行第 (1) 款亦找得到。關鍵是引文前面的「原有」二字。

[All 30 observations · 逐項核查表](../results/alignment-review.tsv) · [Source observations · 原始結果](../results/findings.tsv) · [Replay tests · 重現測試](../tests/test_alignment.py) · [Related historical examples · 歷史提述](STALE.md)

## Why 30 groups needed a second reading · 為何須覆核

The [HKeL current archives](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-current) associated with the [7 December 2026 lists](https://data.gov.hk/en-data/dataset/hk-doj-hkel-list-of-legislation-current) have release key `a06088fd2679d2bf48262ac6`. Among the [22,639 paired lookup groups](../results/addresses.json), 27 yielded different lookup results by language and three were ambiguous on both sides. These **30 groups** cover **22 target paths in 16 chapters**. They are separate from the 400 groups in which both exact keys were missing.

| Exact `temporalId` lookup, EN / 中文 | Groups · 組 |
| --- | ---: |
| Unique operational / missing · 單一 / 找不到 | 13 |
| Missing / unique operational · 找不到 / 單一 | 4 |
| Unique operational / ambiguous · 單一 / 多個 | 10 |
| Ambiguous / ambiguous · 多個 / 多個 | 3 |

We read the source and destination in both languages. We followed the printed numbers in nested `num` elements, excluded the same notes and quoted matter as the initial scan, and kept every node sharing the resulting key. A printed path is a sequence of visible labels such as 102B → (2) → (a) → (iv). It describes where a provision appears in these XML texts. It cannot establish the governing date or legal effect.

覆核時逐層讀取 XML 中的條、款、段及節號，並保留共用相同識別碼的所有節點。兩種文本都對照了提述位置及所引條文。核對結果只確定所見編號和結構，適用版本及法律效力仍須另查。

## A date changes the answer · 版本會改變答案

In [Cap. 122 s. 4A(1)(a)](https://www.elegislation.gov.hk/hk/cap122!en), the salary provision refers to the rate under the **former** s. 4A(1). The [Chinese text](https://www.elegislation.gov.hk/hk/cap122!zh-Hant-HK) likewise says **原有**. Both editions assign `s4A_1` to printed subsections (1) and (4). Subsection (4) identifies the earlier provision as the one in force immediately before [Ord. 31/2025 s. 45, A3947](https://www.legco.gov.hk/yr2025/english/ord/2025ord031-e.pdf#page=58) took effect on [24 August 2025, s. 1, A3885](https://www.legco.gov.hk/yr2025/english/ord/2025ord031-e.pdf#page=27). A link to the newly substituted subsection (1) would miss this qualification. Retrieve the prior text before investigating the salary rate.

第 122 章第 4A 條的第 (1) 及 (4) 款共用同一識別碼。第 (4) 款明確把「原有第 4A(1) 條」界定為緊接 2025 年 8 月 24 日前有效的條文。即使修正識別碼，也要保留指向舊版本的提示。

## What the identifiers concealed · 識別碼掩蓋的差異

Each row in the review table has one primary explanation. The historical reference above takes precedence over its duplicated key.

| Review route | Groups | Example and proposed handling · 例子及建議 |
| --- | ---: | --- |
| `former_text` | 1 | Cap. 122. Retain the historical qualifier · 保留歷史版本限定 |
| `empty_duplicate` | 5 | [Cap. 622](https://www.elegislation.gov.hk/hk/cap622!zh-Hant-HK) has four references to s. 403. A second, empty section shares its key. [Cap. 279](https://www.elegislation.gov.hk/hk/cap279!zh-Hant-HK) has a blank subsection nested under s. 30(1) with the same key. Check the extra nodes · 核對空白節點 |
| `shared_key` | 15 | In [Cap. 295 s. 5(1)](https://www.elegislation.gov.hk/hk/cap295!en), both languages use `s5_1_b` for (b), (ba), (ga), (ma), (mb) and (mc). Keep the source’s exception for (ii) and resolve by printed paragraph · 按所印段號區分，保留第 (ii) 節的例外 |
| `other_key` | 9 | [Cap. 374](https://www.elegislation.gov.hk/hk/cap374!zh-Hant-HK) displays 102B(2)(a)(iv) with `_4` in Chinese and `_iv` in English. [Cap. 442](https://www.elegislation.gov.hk/hk/cap442!zh-Hant-HK) displays 21(1)(l) under a Chinese key ending in `_50`. Retain the visible labels · 保留可見編號 |

**A key mismatch can also hide a collision.** In [Cap. 155L](https://www.elegislation.gov.hk/hk/cap155L!zh-Hant-HK), s. 15A(1) names 15(4)(a). The Chinese target has the key `s15_1_a`, shared by seven paragraphs. It is in the `shared_key` group even though the initial lookup said *missing*. In [Cap. 571D](https://www.elegislation.gov.hk/hk/cap571D!zh-Hant-HK), all four Chinese paragraphs of s. 3 use `s3_a`. The references in ss. 6 and 7 concern corporations and partnerships respectively. The printed labels (c) and (d) distinguish them.

同一識別碼可能涵蓋多個條文位置。第 155L 章的中文第 15(4)(a) 條與另外六段共用一個識別碼。第 571D 章的中文第 3 條四段亦共用同一識別碼。應核實可見編號、層級、語境和原始製作資料，避免把識別碼差異誤當成正文錯誤。

The 29 groups outside the historical case were consistent with the surrounding topics on this reading. No textual amendment follows from this review. The practical fix is to index the edition, printed hierarchy and node identity together. Preserve duplicates for publisher review and withhold automatic redirection when context or history is unresolved.

## Read or replay the table · 查閱及重現

`where` identifies the source XML node. `printed_source` reconstructs its visible hierarchy. `observed` is the target path derived from both citations. `en_key` and `tc_key` are the actual keys on the matching printed targets. The corresponding `_labels` columns list **all** printed paths under each key in document order. `empty` marks a node without visible content. Each row also gives the version date, original comparison, route and a brief reason.

`where` 是來源識別碼，`observed` 是所引路徑。兩個 `_key` 欄列出匹配的實際識別碼，`_labels` 欄列出共用該碼的所有可見路徑。空白節點以 `empty` 標示。

The first command compares the committed review with all `different_local` findings. The second additionally reopens the 32 relevant XML files from the [downloaded release](DOWNLOADS.md), checks member hashes against the audit, and reproduces the source citations, initial statuses, printed paths and key collisions.

```sh
python3 -m unittest discover -s tests -p test_alignment.py
HKLAW_ALIGNMENT_DIR=.cache/hkel/all/a06088fd2679d2bf48262ac6 python3 -m unittest discover -s tests -p test_alignment.py
```
