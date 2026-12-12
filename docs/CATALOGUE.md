# Reading the HKeL catalogue · 如何讀取香港法例一覽表

[Project](../README.md) · [Research report](../REPORT.md) · [Search the catalogue](../site/index.html#en/catalogue) · [繁體中文介面](../site/index.html#tc/catalogue) · [Review table](../results/catalogue-review.tsv)

## What is in the list?

The Department of Justice's [English JSON catalogue](https://resource.data.one.gov.hk/doj/data/hkel_list_c_all_en.json) generated on **7 December 2026 at 21:40:04** identified 3,174 distinct chapter or instrument codes. The file was selected as the current edition list. Every entry had `isCurrentVersion=true`. The [status dictionary, pp. 5–6](https://www.elegislation.gov.hk/datagovhk/hkel_list_xml-dictionary_en.pdf#page=5) supplies separate fields for the version, broad category and detail.

| Publisher category | Ordinances | Subsidiary legislation | Instruments | Total |
| --- | ---: | ---: | ---: | ---: |
| `InEffect` | 723 | 1,578 | 60 | **2,361** |
| `NoLongerInEffect` | 115 | 672 | 2 | **789** |
| `NotYetInEffect` | 2 | 22 | 0 | **24** |
| **Total** | **840** | **2,272** | **62** | **3,174** |

A usable index needs the detail. The 2,361 broad `InEffect` records comprise **2,357 with code 1 and four with code 5**, which the publisher calls “Suspended”. See [372A](https://www.elegislation.gov.hk/hk/cap372A!en), [372B](https://www.elegislation.gov.hk/hk/cap372B!en), [372D](https://www.elegislation.gov.hk/hk/cap372D!en) and [372E](https://www.elegislation.gov.hk/hk/cap372E!en). A search limited to the broad category would put these together. Review the instrument governing suspension and the relevant date before applying any rule.

現行版本一覽表中的 3,174 項紀錄均標示為最新版本，其中 789 項不再生效，24 項尚未生效。另有四項的狀況大類是 `InEffect`，詳細代碼卻是 5，表示暫停實施。因此，檢索條文時要分開核對版本、狀況大類及詳細代碼，再查閱相關日期及過渡條文。

## What to check first

| Observation | Example | Review action |
| --- | --- | --- |
| 640 entries have code 17, repealed | [1B](https://www.elegislation.gov.hk/hk/cap1B!en) | Check the event date, repeal, applicable savings and the version being cited. |
| 13 have code 29, rearranged | [341B](https://www.elegislation.gov.hk/hk/cap341B!en) | Establish the legal authority for the move. Keep the historic reference. |
| 6 have code 19, replaced | [61I](https://www.elegislation.gov.hk/hk/cap61I!en) | Identify the replacement instrument and read the scope of its effect. |
| 24 have code 6, not yet in operation | [585](https://www.elegislation.gov.hk/hk/cap585!en) | Check the commencement notice. A version can be dated long before its operative date. |
| 7 carry a pencil mark | [112](https://www.elegislation.gov.hk/hk/cap112!en) | Inspect the affected provisions and notes in the verified version. |
| 67 filenames contain 14 dashes where a date could appear | [A101](https://www.elegislation.gov.hk/hk/A101!en) | Keep the listed version date. All 67 had one. |
| 2 version timestamps differ from midnight | [424B](https://www.elegislation.gov.hk/hk/cap424B!en) and [A302](https://www.elegislation.gov.hk/hk/A302!en) | Retain 23:59:59 and 23:00:00 respectively. Check the operative text before drawing an inference about commencement. |

The [review table](../results/catalogue-review.tsv) includes the **865 distinct records** with a code other than 1, a pencil mark, a missing filename stamp or a non-current flag. Flags can overlap. This is a work list for interpreting metadata. These entries carry no presumption of defective drafting.

Every principal identifier resolved within this list. Every subsidiary entry categorised `InEffect` had a principal record in that category. The 3,107 populated filename timestamps matched the listed dates and times. These checks do not resolve references inside a law. A principal and a subsidiary can have different commencements. The four English ZIPs advertised 977,699,851 compressed bytes in total.

**Two useful parser regressions** are the six instruments with alphabetic suffixes, such as [A118A](https://www.elegislation.gov.hk/hk/A118A!en), and publisher filenames such as `cap_A602_20231124000000_en_c.xml` for instruments. An instrument is identified by the catalogue type and its A code. Numbers alone are ambiguous.

The subsequent [full XML run](HKEL.md) matched all 3,174 identifiers and the corresponding status, parent, type, date, pencil and current fields against both language lists. All four English ZIP sizes and digests agreed. The paired [edition table](../data/editions_20261207.tsv) supplies titles and source checksums, and records the 124 instrument basenames stored without the catalogue's `cap_` prefix.

## Reproducing the observation

[The saved projection](../data/catalogue_20261207.json) keeps the release time, credit, four archive names, listed byte counts, dates and SHA-256 values, and ten fields per entry. It omits titles and legislation text. The original observation was reconstructed from the web reader's complete numbered rendering of the English JSON. Line breaks after abbreviations were joined with spaces before parsing. The digest in [the summary](../results/catalogue.json) covers a canonical JSON encoding of **this projection**. It is not a publisher signature or a digest of the original HTTP response.

`scripts/catalogue.py` checks unique identifiers and filenames, status and timestamp formats, kind and archive grouping. During extraction it also checks that the supplied web address and folder are exactly reproducible from the code. The [Lean data](../HKLaw/RegistryData.lean) records all 3,174 edition identities, kinds, parents, dates, current and pencil flags, categories and status codes in 100 blocks. Each block includes a count equality. A separate total combines the block counts. The [model](../HKLaw/Registry.lean) and [routing rules](../HKLaw/Current.lean) describe the scope of those equalities. Python handles extraction, list membership, filename checks and the review table. See the [project report](../REPORT.md) for build status.

```sh
python3 scripts/catalogue.py                      # print the frozen counts
python3 scripts/catalogue.py --check              # check saved outputs
python3 scripts/catalogue.py --from hkel_list_c_all_en.json --check
python3 scripts/catalogue.py --fetch --check      # compare a fresh public list
python3 scripts/catalogue.py --fetch --save .cache/new-list.json
```

The current endpoint changes weekly. A mismatch with a later release is expected. Preserve the earlier input before investigating differences. Regenerate from the saved projection with `python3 scripts/catalogue.py --write`. For full text and the other language, use [the bulk workflow](HKEL.md).

Data provided by the Department of Justice via [DATA.GOV.HK](https://data.gov.hk/en-data/dataset/hk-doj-hkel-list-of-legislation-current). The Government of the Hong Kong Special Administrative Region and relevant organisations retain rights in the data. See the [terms](https://data.gov.hk/en/terms-and-conditions).
