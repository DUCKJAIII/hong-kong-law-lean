# Download Hong Kong legislation · 下載香港法例

For the **current English and Traditional Chinese collection**, use two XML lists and eight ZIPs. The Department of Justice publishes the [lists](https://data.gov.hk/en-data/dataset/hk-doj-hkel-list-of-legislation-current) and the [legislation](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-current) weekly. The lists tell you which files belong together.

律政司每星期更新[香港法例一覽表](https://data.gov.hk/tc-data/dataset/hk-doj-hkel-list-of-legislation-current)及[香港法例文本](https://data.gov.hk/tc-data/dataset/hk-doj-hkel-legislation-current)。下載現行版本的英文和繁體中文資料，合共需要兩份 XML 一覽表和八個 ZIP 檔。

**Allow several GB of free space.** All eight ZIPs in the 7 December 2026 run totalled **1,927,065,291 bytes**. The XML members contained another 521,542,271 bytes before Lean encoding. The compiler, generated modules and build products need extra space. See the [measured release](../results/release.json) for each archive and digest. Sizes can change.

**請預留數 GB 空間。** 2026 年 12 月 7 日實際下載並核對的八個壓縮檔合計約 1.93 GB，編譯器及輸出檔案另需空間。

## Get the ten files · 取得十個檔案

Run [the bulk script](../scripts/current.sh) from the repository root. To work offline, put all ten files from the table into one directory, keep their original names and leave the ZIPs compressed. Replace `DIRECTORY` with that directory in the second command.

在專案根目錄執行第一行。若經瀏覽器下載，請把下表十個檔案存放在同一資料夾，保留原檔名，毋須解壓。離線處理時，改用第二行並把 `DIRECTORY` 換成該資料夾的路徑。

```sh
scripts/current.sh --roundtrip
scripts/current.sh --from DIRECTORY --roundtrip
```

| Current collection · 現行版本 | English | 繁體中文 |
| --- | --- | --- |
| Complete list · 完整一覽表 | [hkel_list_c_all_en.xml](https://resource.data.one.gov.hk/doj/data/hkel_list_c_all_en.xml) | [hkel_list_c_all_zh-Hant.xml](https://resource.data.one.gov.hk/doj/data/hkel_list_c_all_zh-Hant.xml) |
| Caps. 1–300 · 第 1 至 300 章 | [hkel_c_leg_cap_1_cap_300_en.zip](https://resource.data.one.gov.hk/doj/data/hkel_c_leg_cap_1_cap_300_en.zip) | [hkel_c_leg_cap_1_cap_300_zh-Hant.zip](https://resource.data.one.gov.hk/doj/data/hkel_c_leg_cap_1_cap_300_zh-Hant.zip) |
| Caps. 301–600 · 第 301 至 600 章 | [hkel_c_leg_cap_301_cap_600_en.zip](https://resource.data.one.gov.hk/doj/data/hkel_c_leg_cap_301_cap_600_en.zip) | [hkel_c_leg_cap_301_cap_600_zh-Hant.zip](https://resource.data.one.gov.hk/doj/data/hkel_c_leg_cap_301_cap_600_zh-Hant.zip) |
| Caps. 601 onward · 第 601 章起 | [hkel_c_leg_cap_601_cap_end_en.zip](https://resource.data.one.gov.hk/doj/data/hkel_c_leg_cap_601_cap_end_en.zip) | [hkel_c_leg_cap_601_cap_end_zh-Hant.zip](https://resource.data.one.gov.hk/doj/data/hkel_c_leg_cap_601_cap_end_zh-Hant.zip) |
| Instruments & others · 文件及其他 | [hkel_c_instruments_en.zip](https://resource.data.one.gov.hk/doj/data/hkel_c_instruments_en.zip) | [hkel_c_instruments_zh-Hant.zip](https://resource.data.one.gov.hk/doj/data/hkel_c_instruments_zh-Hant.zip) |

The links above are the published DATA.GOV.HK targets. You can also select the same resources on the two dataset pages and use **Download Selected**. The portal lists Simplified Chinese separately. The project uses `zh-Hant`. The link inventory and catalogue samples alone cannot verify a local download.

上表連結來自政府資料一線通。亦可在兩個資料集頁面勾選所需檔案，再按「下載已選擇項目」。本專案使用繁體中文 `zh-Hant`。取得網址和一覽表資料後，仍須核對實際下載的檔案。

## Check the release · 核對資料版本

1. **Keep the lists with the ZIPs.** Match the current collection (`pointOfTime="c"`, `legislationType="ALL"`) and the language. Read each `DataResource` URL, `fileSize` and `sha256` from that language's list. Compare the original compressed bytes before using a ZIP. If either size or digest fails, refresh the list and matching archive together. [XML list dictionary, pp. 3–4](https://www.elegislation.gov.hk/datagovhk/hkel_list_xml-dictionary_en.pdf#page=3) · [中文](https://www.elegislation.gov.hk/datagovhk/hkel_list_xml-dictionary_zh-hant.pdf#page=3)
2. **Separate three dates.** The list generation time, each archive's `fileDate` and each chapter's `VersionDate` can differ. In the English JSON sample generated on 7 December 2026, the instruments ZIP was dated 17 August 2026. Use the chapter's `FileLocation` and `FileName` within its named archive. The [Hong Kong Legislation Model dictionary](https://www.elegislation.gov.hk/datagovhk/hkel_data-dictionary_en.pdf#page=2) describes UTF-8 legislative XML and names for versions without dates. [中文](https://www.elegislation.gov.hk/datagovhk/hkel_data-dictionary_zh-hant.pdf#page=2)
3. **Check status separately.** For example, the [English list](https://resource.data.one.gov.hk/doj/data/hkel_list_c_all_en.json) included [Cap. 1B](https://www.elegislation.gov.hk/hk/cap1B!en) with `isCurrentVersion=true`, `statusCategory=NoLongerInEffect` and code `17` for repeal. A latest record can describe a repeal. The legal effect of an older reference may require [transitional provisions](CONTINUITY.md). [Status codes, pp. 5–6](https://www.elegislation.gov.hk/datagovhk/hkel_list_xml-dictionary_en.pdf#page=5)

**核對要點**　按語言逐一核對原始 ZIP 的大小和 SHA-256。若不相符，請一併重新取得一覽表及相應的壓縮檔。一覽表的產生時間、壓縮檔的更新日期和個別法例的版本日期可以不同。「現行版本」也可收錄已廢除法例的最新紀錄，例如第 1B 章。須另查法例狀況及有關過渡安排。

The [JSON list dictionary](https://www.elegislation.gov.hk/datagovhk/hkel_list_json-dictionary_en.pdf) ([中文](https://www.elegislation.gov.hk/datagovhk/hkel_list_json-dictionary_zh-hant.pdf)) describes the alternative metadata format. The two JSON links above are useful for inspecting the catalogue. The ten-file workflow uses the XML lists.

## Other official sources · 其他官方資料

- **Single chapter** — Use the list's `Web` link or [Hong Kong e-Legislation](https://www.elegislation.gov.hk/?_lang=en). The [Department of Justice explains the difference](https://www.doj.gov.hk/en/legco/pdf/ajls20250331e3.pdf#page=4) between verified and assisted PDF copies. Select a verified PDF for the version you need. See the [terms](https://www.elegislation.gov.hk/terms?_lang=en) and [copyright policy](https://www.elegislation.gov.hk/copyright?_lang=en) before redistribution.
- **Earlier law** — Separate [past-version lists](https://data.gov.hk/en-data/dataset/hk-doj-hkel-list-of-legislation-past) and [historical texts](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-past) reach back to 30 June 1997. Keep them apart from current inputs.
- **Case law** — These downloads cover legislation, subsidiary legislation and instruments. Consult the [Judiciary](https://www.judiciary.hk/en/judgments_legal_reference/judgments.html) separately for judgments. A parsed chapter is source material. Lean checks only the specific rules modelled in this project.

單一章節可到[電子版香港法例](https://www.elegislation.gov.hk/?_lang=zh-Hant-HK)選擇所需版本的[經核證 PDF](https://www.doj.gov.hk/tc/community_engagement/press/20250321_pr1.html)。過往版本另有資料集，可追溯至 1997 年 6 月 30 日。法例檔案不包括判詞，判例須另查司法機構資料。Lean 只核對專案中已建模的規則。
