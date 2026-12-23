# From HKeL to Lean · 從電子版香港法例到 Lean

[Project](../README.md) · [Findings](../REPORT.md) · [Ten source files](DOWNLOADS.md) · [Run record](../results/release.json) · [Edition map](../data/editions_20261207.tsv)

Lean 4.36.0 reconstructed **6,348 XML files** from the 7 December 2026 lists and eight archives. All 521,542,271 bytes matched by per-file SHA-256. The repository contains the [edition index](../HKLaw/EditionData.lean) and [tests](../tests/test_hkel.py). Full XML and generated text modules stay in `.cache`.

已用 2026 年 12 月 7 日兩份 XML 一覽表和八個壓縮檔完成全量核對。6,348 份 XML 均已轉成 Lean 資料，再由 Lean 輸出，逐份核對 SHA-256。完整檔案留在本機。專案收錄每份檔案的章號、語文、版本、標題、雜湊值、Lean 檔名及各項統計，方便查證。

## Reproduce the full run

Use Python 3.10+ with `pyexpat`, Lean 4.36.0 and Node.js 22+. If Lean is missing, [scripts/bootstrap-lean.sh](../scripts/bootstrap-lean.sh) checks the release digest and extracts the compiler under `.cache/lean`. It needs `zstd` or compatible `tar`. Use `export PATH="$PWD/.cache/lean/bin:$PATH"` before running `lake` directly. The [macOS launcher](../Run-HKLaw.command) also runs the comparison tests when Node is available.

Choose one command from the project root.

```sh
scripts/current.sh --roundtrip                       # refresh the two lists and reuse matching archives
scripts/current.sh --from DIRECTORY --roundtrip      # use saved lists and ZIPs
scripts/current.sh --roundtrip --recheck             # ignore cached successful checks
scripts/current.sh --group instruments --roundtrip   # one group in both languages
scripts/current.sh --index-only --run                # verify only the typed edition index
```

Without `--run` or `--roundtrip` the command generates files and records that verification was not requested. `--run` checks individual files. `--roundtrip` checks the index separately, then groups up to 32 text namespaces per Lean process with a 5 MiB soft budget. A larger edition runs alone. Lean concatenates each document’s chunks in source order. Python checks every returned byte range against the audited length and SHA-256 digest and rejects extra bytes. Batches have one Lean worker. The importer checks every source digest before reusing a previously successful record. A full check is recommended when using a cache from an unknown source. The cache is a local convenience and has no independent signature.

The release directory is `.cache/hkel/all/<key>/`. The printed output gives its exact path. The key is the first 24 hex characters of SHA-256 over the two catalogue hashes joined by a newline in English, Traditional Chinese order. Each release contains `raw/` and either `complete/` or `index/`. A generation from an external directory leaves the input files where they are. The later evidence scripts expect the ten original files under `raw/`.

| File under `complete/` | What to check |
| --- | --- |
| `verification.json` | Require `passed`, expected count, toolchain, index digest and, for a round trip, XML count and bytes. |
| `manifest.json` and `texts/DocNNNNN.lean` | Use chapter **and** language to find a module. Filenames follow sorted catalogue order. A new release can change serial numbers. |
| `audit.json`, `review.tsv` and `report.md` | Inspect the original list digests, archive membership, markup, review groups and status. |
| `Index.lean` | Each block checks document, reference, review and unclassified totals. |

### Repeat the detailed research

To replay the extraction and compare the current project outputs in one command, run the following after the complete round trip on the recorded release. It uses the original archives and refreshes only derived files under the release directory.

```sh
python3 scripts/replay.py .cache/hkel/all/a06088fd2679d2bf48262ac6
```

To run just the paired-label checks, use the shorter sequence below. These commands apply to the **recorded lists**. A new release may have a different key, counts or readings. The dated annotations refuse to migrate automatically. `--legacy-act-veto` reproduces the original case-insensitive external-cue filter. For fresh analysis, omit that flag. Substitute your Python executable if needed.

```sh
D=.cache/hkel/all/a06088fd2679d2bf48262ac6
python3 scripts/findings.py "$D" --refresh --legacy-act-veto
python3 scripts/addresses.py --from "$D" --check
python3 scripts/paired.py "$D" > "$D/analysis/paired.tsv"
cmp results/paired-review.tsv "$D/analysis/paired.tsv"
python3 scripts/release.py --check
```

[Definition checks](DEFINITION-SCAN.md), [bilingual comparison](PAIRED.md) and [enacted corrections](CORRECTIONS.md) give their own reproduction steps. `scripts/release.py --check` rebuilds the published Lean index and summaries offline using the [edition projection](../data/editions_20261207.tsv). It cannot rerun the original byte comparison without the XML. `--from "$D" --check` compares the local release with the recorded edition, XML, index and archive digests. A fresh run can have a different platform, library cache key or number of reused modules. Those run-specific fields are checked for format and excluded from the comparison. Inspect them separately in the rerun’s `complete/verification.json`.

### Work locally without a model service · 在本機重跑

All the commands here use the installed tools and local files. The full archive replay also rebuilds the paired operands, scope tests, dates and other projections from the pinned XML. Use the [coverage table](COVERAGE.md) to select a chapter, then inspect just the relevant evidence.

```sh
D=.cache/hkel/all/a06088fd2679d2bf48262ac6
python3 scripts/coverage_index.py --chapter 622 --gaps
python3 scripts/norms.py --from "$D" --lookup 622 s107_2
python3 scripts/local_scope.py --from "$D" --lookup 622 s625
scripts/check.sh
```

安裝工具並備妥原始壓縮檔後，本機驗證毋須模型或 API 金鑰。`scripts/check.sh` 會檢查儲存的證據、編譯 Lean 並對照互動讀法。上文的 `replay.py` 另會從原始 XML 重新抽取資料。

### Retry after an interrupted run

During a download, the downloader can print `Published …/incoming`. This is a staging path. After acquisition succeeds the importer moves those files to the keyed `raw` directory and records the key in `last_download.txt`. If a later step fails, reuse that directory. For a manual `--from` run, reuse the original directory you supplied instead.

```sh
base=.cache/hkel/all
key=$(cat "$base/last_download.txt")
scripts/current.sh --from "$base/$key/raw" --roundtrip
```

For a subset, substitute its directory and pass the original `--group`. If acquisition itself stopped, the previous pointer may refer to an older download. Inspect `incoming` before trying to use it. A missing list or ZIP requires another download. The audit verifies all source hashes before processing. `.cache/hkel/all/latest.json` describes the latest generated result, which can be incomplete. Always inspect its verification field.

下載器顯示的 `incoming` 屬暫存位置。若下載完成後才出錯，應以 `last_download.txt` 找出已保存的目錄，毋須再下載八個壓縮檔。自行提供原檔時，請重用原來的 `--from` 路徑。

## Try a small run


Use Python 3.10 or newer with standard-library XML support. Run these commands from the repository root. The first command needs network access. The second works offline.

```sh
python3 scripts/hkel.py fetch .cache/instruments --group instruments
python3 scripts/hkel.py audit .cache/instruments --group instruments -o .cache/instruments.json
python3 -c 'import json; print(json.load(open(".cache/instruments.json"))["summary"])'
```

The instruments group includes the Basic Law, identified as **A101**. It is distinct from Ordinance Cap. 101. Other groups are `1-300`, `301-600` and `601-end`. Use the same group on both commands.

For the entire current bilingual catalogue, omit `--group`. Allow space for eight ZIPs and two XML lists. The eight archives in this run totalled 1,927,065,291 bytes. Sizes vary.

```sh
python3 scripts/hkel.py fetch .cache/manual-hkel
python3 scripts/hkel.py audit .cache/manual-hkel -o .cache/hkel.json
```

To test the pipeline without any external files, run `python3 -m unittest discover -s tests -p 'test_hkel.py' -v`. If Python cannot load `pyexpat`, use a Python installation with working XML support. The offline tests were run with Python 3.10 and 3.13.

## Source and integrity

The Department of Justice publishes the [current lists](https://data.gov.hk/en-data/dataset/hk-doj-hkel-list-of-legislation-current) and [current texts](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-current) on DATA.GOV.HK. Their advertised refresh interval is weekly. Use a fresh directory per retrieval and retain the original inputs to reproduce a report.

1. `fetch` reads [English](https://resource.data.one.gov.hk/doj/data/hkel_list_c_all_en.xml) and [Traditional Chinese](https://resource.data.one.gov.hk/doj/data/hkel_list_c_all_zh-Hant.xml) lists. Each names its ZIPs and supplies their SHA-256 digests. Only the known HTTPS resources are eligible for download. Redirects are refused.
2. ZIP downloads are streamed into a temporary directory. The command publishes the directory only after all selected hashes match. If the publisher changes a file mid-run, fetch a new snapshot. A digest checks consistency with a list. It does not authenticate an independently obtained list.
3. `audit` rechecks every selected ZIP before parsing it. For a manual download, put the two XML lists and matching ZIPs in one directory under their original names. Keep the ZIPs compressed. Every listed filename must map to exactly one unused XML member. The only alternate basename strips the literal `cap_` prefix from a matching A-number instrument in its own language’s instrument archive. For example, `cap_A1_--------------_en_c.xml` corresponds to `A1_--------------_en_c.xml`. A double match is rejected. This release used 124 such names and 6,224 exact matches. Paths can contain Windows separators. Manual input also accepts the official current JSON catalogue when the XML file is absent. Other files, including images, are left unread.
4. The script never extracts ZIP entries. It rejects traversal paths, absolute paths, symbolic links, encrypted entries and duplicate XML basenames. Limits apply to each list (32 MiB), ZIP (1 GiB compressed, 4 GiB expanded and 100,000 entries) and XML document (96 MiB). The XML reader expects UTF-8 and rejects DTDs and entity declarations.

The published [list dictionary, PDF pp. 3–6](https://www.elegislation.gov.hk/datagovhk/hkel_list_xml-dictionary_en.pdf#page=3) describes the version fields. The [Hong Kong Legislation Model dictionary, PDF pp. 2–11](https://www.elegislation.gov.hk/datagovhk/hkel_data-dictionary_en.pdf#page=2) describes filenames, document elements and reference attributes. The script uses those names directly. It does not run an XSD validator.

## Read the report

The JSON contains the source list URLs, generation times and hashes, archive digests, per-language totals, and one entry per selected `CapNo` in `chapters`. Each language entry includes the title, legislation type, version and status fields, source link, listed folder (`location`), actual ZIP member (`member`), XML hash, structural counts and chapter targets. Type codes are `O` for ordinance, `S` for subsidiary legislation and `I` for instrument. A chapter present in both lists contributes one pair and two documents.

```sh
python3 - <<'PY'
import json
from pathlib import Path

data = json.loads(Path(".cache/hkel.json").read_text(encoding="utf-8"))
for lang, row in data["chapters"]["57"].items():
    print(lang, row["title"], row["version"], row["url"])
for issue in data["review"][:10]:
    print(issue)
PY
```

Each `ref` element receives exactly one classification. Counts under `summary.languages.<language>.links` add up to `ref_elements`. An absent counter means zero.

| Classification | What was checked |
| --- | --- |
| `local_unique`, `local_missing`, `local_ambiguous` | An `idref` or a simple fragment such as `#s2` matches one, zero or multiple elements with that `id` or `xml:id` in the entire XML file. Simple URI fragments are percent-decoded as UTF-8. |
| `named_fragment_unchecked` | The fragment matches only a human-readable `name` or `temporalId`. Those labels cannot establish an XML ID match. An explicit `idref` still requires an ID. |
| `chapter_listed`, `chapter_unlisted` | A link beginning with `/hk/cap57`, `/hk/A101` or a similar HKeL chapter path, optionally on the official host, identifies a chapter present or absent in the full same-language list. This checks only the chapter, even if the path also names a section. |
| `conflicting_link` | Two directly comparable local references disagree, for example `idref="s1" href="#s2"`. |
| `other_href`, `no_link` | The target uses an unsupported form, such as XPointer, or there is no machine-readable link. These references remain unchecked. |

When an element supplies an `idref` alongside an external URI or an otherwise incomparable `href`, the audit checks the ID and counts the other link under `secondary_hrefs`. This separate count tracks unchecked URIs. It contributes no extra `ref` elements or automatic conflicts.

### What warrants review?

- **Links.** `review` groups unresolved and conflicting checked links, duplicate IDs and missing `main` containers. An issue can group multiple occurrences of a target. A reference to a past version may legitimately lead outside a current list.
- **Versions.** The audit records unmatched chapters, undated or explicitly non-current entries, and differences in type, version or status. A date without a time means midnight under the list dictionary. If both timestamps have offsets, the comparison uses their instants. If either lacks an offset, it compares the displayed clocks. Original strings remain in the report.
- **Filenames.** For recognised HKLM filenames the tool checks chapter number and type prefix, language, current/past marker and displayed version time against the list. A filename carries no time zone. Check any timestamp discrepancy against the publisher’s records. Unrecognised naming patterns skip this check. The instrument naming exception above affects archive lookup alone.
- **Structure.** `structure` counts all `section`, `article`, `schedule` and `annex` elements. The cross-language check `different_structure` uses `main_structure`, restricted to `main` and excluding `meta`, `toc`, `editorialNote`, `quotedText`, `quotedStructure` and `del` subtrees. A quoted section in one language alone therefore need not trigger review. Even these filtered counts can include repealed material. Two identical counts can conceal different numbering, content and effect.

**判讀結果**　`review` 列出有待核對的項目。程式按正文結構比較中英文版本，另保留全文元素數目。引用文字、編輯附註及目錄可能令全文計數出現差異。結構相同仍不足以確定兩種語文的法律效果相同。

The default exit code is 0 for a completed audit. Add `--strict` to return 1 if the report contains review items. Invalid inputs, inconsistent archives and download failures return 2. A clean result only describes the checks above. It cannot establish that every citation is represented, that a link points to the right rule, or that two language texts have the same meaning.

## Legal scope and reuse

- For a particular date or proceeding, consult the [verified HKeL copies](https://www.doj.gov.hk/en/about/orgchart_ldd_published_version.html). The XML export and this report have no official verification mark. A current list can include different commencement and suspension statuses. The script does not resolve them or use the [past versions dataset](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-past).
- The Department of Justice explains [the equal status of the English and Chinese texts of ordinances](https://www.doj.gov.hk/en/about/orgchart_ldd_drafting_chi_eng.html). For the Basic Law, consult the [NPC Standing Committee decision on the English text, Instrument 12](https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclaw_full_text.pdf#page=172), including its Chinese-text precedence rule for discrepancies.
- Data source and rights holder acknowledgment — Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK. The Government of the Hong Kong Special Administrative Region and relevant organisations retain intellectual property rights in their data. Keep that credit with copies. No rights in the underlying data are granted by the project.
- Before redistribution, review the [DATA.GOV.HK terms](https://data.gov.hk/en/terms-and-conditions), including attribution and indemnity, as well as the linked [HKeL terms of use](https://www.elegislation.gov.hk/terms?_lang=en) and [copyright policy](https://www.elegislation.gov.hk/copyright?_lang=en). This tool does not fetch from the separate Basic Law website, which has [its own copyright notice](https://www.basiclaw.gov.hk/en/notices/index.html).
