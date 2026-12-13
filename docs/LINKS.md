# Three XML links under review · 三個 XML 連結的核對結果

These three checks have a useful link in the parallel edition. A [fourth location in Cap. 171B](AUTHORITY.md) calls for a different test. Both editions point to the same different provision. Across the four locations, five attributes were tested in memory.

這三例均可借助另一語文版本的連結核對。[第 171B 章的第四例](AUTHORITY.md)則在兩種文本出現相同的連結偏差。四個位置共試改了五個屬性。

**The displayed words can be right while their link goes elsewhere.** In this HKeL release, two links disagree with the chapter visible to the reader. A third names a chapter absent from both lists. We tried changing one `href` at a time on temporary copies in memory. Each trial preserved all parsed text and every unrelated attribute. No downloaded XML, ZIP or published law was changed.

**文字顯示的章號和連結目的地可以不同。** 兩處連結與可見章號不符，另一處指向兩份一覽表均沒有的章號。核對時只在記憶體副本中試改一個 `href` 屬性。三次試驗均保留全部文字及其餘屬性，沒有改動下載檔案或法例。

[Evidence and hashes · 證據及雜湊值](../results/link-fixes.json) · [Python replay · 重現程式](../scripts/link_fixes.py) · [Lean model · Lean 模型](../HKLaw/Links.lean) · [Counterexamples · 反例](../tests/test_link_fixes.py)

The [DoJ lists](https://data.gov.hk/en-data/dataset/hk-doj-hkel-list-of-legislation-current) generated on **7 December 2026** and their [XML archives](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-current) identify release `a06088fd2679d2bf48262ac6`. The proposals concern those XML attributes. A current web page or a different edition may behave differently.

## The exact occurrences · 具體位置

| Source edition · 來源版本 | Visible label · 可見文字 | Original `href` | Proposed `href` |
| --- | --- | --- | --- |
| [Cap. 112 EN](https://www.elegislation.gov.hk/hk/cap112!en), 2026-11-13, `s14A_4` | Cap. 622 | `/hk/cap32` | `/hk/cap622` |
| [第 117 章中文](https://www.elegislation.gov.hk/hk/cap117!zh-Hant-HK), 2026-11-16, `s29B_11_a` | 第177章 | `/hk/cap77` | `/hk/cap177` |
| [第 594B 章中文](https://www.elegislation.gov.hk/hk/cap594B!zh-Hant-HK), 2021-07-02, `sch2A` | 第4D條 | `/hk/cap594D/s4D` | `/hk/cap594B/s4D` |

**1 · Inland Revenue Ordinance s. 14A(4).** Within *wholly owned subsidiary* the [Chinese counterpart](https://www.elegislation.gov.hk/hk/cap112!zh-Hant-HK) links to Cap. 622. Both versions refer to 357(3). The [2012 enactment, Schedule 10 s. 93, A5463](https://www.cr.gov.hk/en/companies_ordinance/docs/full-e.pdf#page=1130) replaced the old reference in this definition. The [Companies Ordinance](https://www.elegislation.gov.hk/hk/cap622!en) pair, version 2026-11-16, contains the corresponding definition at 357(3). The proposed link remains chapter-level. Other Cap. 32 links may have independent historical uses.

《稅務條例》第 14A(4) 條「全資附屬公司」定義的英文章號顯示 622，連結卻指向 32。對照中文同一定義及 2012 年的修訂沿革，只宜核對此處。

**2 · Stamp Duty Ordinance s. 29B(11)(a).** The [English counterpart](https://www.elegislation.gov.hk/hk/cap117!en) gives 177. Both texts concern an identity card under the Registration of Persons Ordinance. We checked the short title at [Cap. 177 s. 1](https://www.elegislation.gov.hk/hk/cap177!en) in both editions dated 2018-04-26. That check corroborates the chapter. The proposed destination is the chapter itself.

《印花稅條例》第 29B(11)(a) 條提述《人事登記條例》所發的身分證。中英文本及第 177 章的簡稱均支持 177。建議保留顯示文字，只核對中文連結。

**3 · Schedule 2A to Cap. 594B.** The [parallel English note](https://www.elegislation.gov.hk/hk/cap594B!en) points to local s. 4D, which refers back to Schedule 2A in both editions. Chapter 594D is absent from the two catalogues. The enacted schedule header identifies s. 4D in both [Chinese, A2732](https://www.legco.gov.hk/yr20-21/chinese/ord/2021ord020-c.pdf#page=165) and [English, A2733](https://www.legco.gov.hk/yr20-21/english/ord/2021ord020-e.pdf#page=165) of Ord. 20/2021 s. 76. This proposal keeps the section fragment `/s4D`.

第 594B 章附表 2A 的中文註記顯示「第4D條」。同章第 4D 條亦提述附表 2A。兩份一覽表均找不到第 594D 章。建議只把連結內的章號改為 594B，保留第 4D 條。

## Replay · 重現

```sh
python3 scripts/link_fixes.py --check
python3 -m unittest discover -s tests -p test_link_fixes.py
release=.cache/hkel/all/a06088fd2679d2bf48262ac6
python3 scripts/link_fixes.py --from-release "$release" --check
lake env lean HKLaw/Links.lean
```

- **Offline evidence check.** `--check` alone checks the [dated edition map](../data/editions_20261207.tsv) and [initial observations](../results/findings.tsv) against the [release manifest](../data/release_20261207.json). It reconstructs the expected JSON from those records and the three pinned cases. It cannot independently verify the XML edits without the archives.
- **Archive replay.** With a [local release](DOWNLOADS.md), `--from-release` reads the two catalogues, the audit and six relevant chapter ZIPs. It verifies ten distinct XML files covering the English and Chinese editions of five chapters. Each source pair and each target pair must match its own version. Source and destination chapters may have different version dates. Both byte digests and the XML identity fields are checked.
- **Trial.** The source label must occur once in the named anchor in each language. The expected container, old destination, peer destination, corroborating target and its printed path must match. The checker deep-copies the affected edition and compares every parsed element in order, including child counts, text and tails. It accepts exactly one changed attribute on the selected element. The stable character digest in the JSON covers the concatenated parsed text. Raw XML digests cover the original bytes. Omitting `--check` from the replay prints only the JSON summary.
- **Lean.** `three_witnesses` checks the three candidate destinations given the external facts. `only_destination` preserves the anchor, language and label. `other_link` rejects a different occurrence, and `no_repeat` shows a second application to the same output is rejected. Parsing, uniqueness and target verification are obligations of the XML check.

單用 `--check` 只核對已保存的證據。指定 `--from-release` 才會讀取兩份一覽表、六個相關壓縮檔及十份 XML，逐一核對版本、雜湊、位置和對照文本。Lean 以這些外部事實作前提，證明建議只改目的地、不能套用於另一處或重複套用。三項均屬供出版者核實的標記建議，並非修改法例的決定。
