# What survives label cancellation? · 抵銷相同標記後，還剩下甚麼？

**All 471** `paired_label` rows in the [dated findings](../results/findings.tsv) have individual Lean witnesses. In each selected scope the English and Traditional Chinese XML give one unmatched numeric signature apiece. That observation alone cannot establish a drafting error, the intended legal address or even that the two fragments refer to provisions.

在這批資料中，471 組 `paired_label` 均有獨立的 Lean 證明。就每組抽取的標記而言，逐個抵銷相同的數字標記後，中英文各餘一項。條文的實際涵義、兩段文字是否互相對應及是否有誤，仍須另行核實。

## Three different readings of the evidence

| Source and version | English fragments | Chinese fragments | Remaining pair |
| --- | --- | --- | --- |
| [Cap. 290 s. 28(1)(b)](https://www.elegislation.gov.hk/hk/cap290/s28) · 2025-08-24 | `section 27A(3)` | `第27(3)條` | `27A(3)` / `27(3)` |
| [Cap. 622 s. 619(6)](https://www.elegislation.gov.hk/hk/cap622/s619) · specified record (b) · 2026-11-16 | `section 64`, `section 481(1)` | `第483(1)條`, `第64條` | `481(1)` / `483(1)` |
| [Cap. 369C reg. 271](https://www.elegislation.gov.hk/hk/cap369C/s271) · 2024-08-18 | `Regulations 1935` | `第6條` | `1935` / `6` |

In the company record, `64` cancels despite the different positions. In the shipping example, 1935 occurs in a title. The full provision in **both** languages contains that year and a reference to 6. The two sequences selected by the numeric grammar capture different parts of the sentence. This comparison supplies no basis to replace 1935 with 6. The [paired review](PAIRED.md) examines the surrounding text and amendment evidence for the adoption and company cases.

第 622 章的「64」位置不同，但仍可抵銷。第 369C 章的「1935」是標題中的年份。查看整條規例，中英文都載有該年份和對第 6 項的提述。兩邊抽取的標記來自句子不同位置，不能據此把「1935」改為「6」。第 290 章及第 622 章的上下文與修訂資料見[雙語覆核](PAIRED.md)。

## From the XML to a proof

1. The [replay script](../scripts/exchange.py) checks the [Department of Justice lists](https://data.gov.hk/en-data/dataset/hk-doj-hkel-list-of-legislation-current), their [current-version archives](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-current), and the selected XML byte lengths and SHA-256 values against the [edition index](../data/editions_20261207.tsv). The lists were generated on 7 December 2026. These witnesses are specific to release `a06088fd2679d2bf48262ac6`. The links above may display later versions.
2. The 471 addresses are selected by chapter and HKLM `temporalId` in the findings. A new traversal of each pair of XML documents requires the same edition date, a unique numbered scope of the same element type and an operational parent section. It follows document order, excluding the scanner's editorial and non-main areas, and assigns a nested numbered child its own scope. It takes plain `ref` elements without a link or `idref`. The [scanner's point grammar](../scripts/scan.py) selects eligible numeric labels, including partial labels such as `第3(3)` or `4條`. This pass does not require the target to be in the same chapter.
3. The [fragment file](../data/exchange_20261207.json) stores all accepted labels in each scope, including repeats. Each string is the XML parser's character content before the scanner's compatibility and whitespace normalization. XML decoding has already resolved escapes and line endings. No surrounding legislative paragraphs are included. A separate checksum binds the exact ordered sequences, including common labels that cancel out.
4. [Lean](../HKLaw/Exchange.lean) independently strips the observed English prefixes and Chinese wrappers, removes layout whitespace and checks numeric heads and parenthesized components. It keeps case, parentheses and distinctions such as `(l)` versus `(1)`. Its parser covers the selected fragment set. The Python eligibility filter remains an input. Lean does not parse the archives or prove that the scanner selected every legally relevant phrase.
5. For every signature, `residual_count` proves that the remaining multiplicity equals the positive part of the difference of the original counts. `residual_order` proves invariance of the counts under permutation. `unmatched_counts` and `unmatched_distinct` constrain every successful pair. Each [generated witness](../HKLaw/ExchangeData.lean) uses `decide +kernel` to compute both residuals from the entire label lists and compare with the two findings. Parsing failure, one empty side, or multiple excess copies on either side cannot give a successful pair.

There are **1,197 labels per language** across **139 identifiers** (82 Ordinances, 56 subsidiary instruments and one other instrument). Of the 471 scopes, 232 have one label per language, 239 have several and 17 contain a repeated signature on at least one side. The largest scope, Cap. 155L `s2_1`, has 147 per side. A shared XML key can still contain differently ordered definitions. The statistics describe this selected queue only.

資料涵蓋 139 個編號，中英文各有 1,197 個標記。Python 按同一版本及來源節點重新抽取標記並比對原檔雜湊值。Lean 再自行處理前綴、括號及空白，逐次抵銷重複標記。不論標記順序如何，剩餘次數相同。同一節點內的定義仍可能按不同次序排列，核實所指內容須參閱兩種文本。

## Reproduce

```sh
python3.13 scripts/exchange.py --check
python3.13 -m unittest discover -s tests -p test_exchange.py
lake build HKLaw.ExchangeData
```

The first command verifies the frozen fragments, findings, edition digests and generated Lean file without accessing the archives. The build checks the proofs. To repeat the XML extraction with the [saved release](HKEL.md), run the following command from the repository root.

```sh
python3.13 scripts/exchange.py --from .cache/hkel/all/a06088fd2679d2bf48262ac6 --check
```

Removing `--check` from this last command regenerates the two derived files after validation. Neither mode writes to the release.

```lean
import HKLaw.ExchangeData
open HKLaw.Exchange HKLaw.Exchange.Snapshot

#check cap290_s28_1_b.checked
#check cap622_s619_6_b.checked
#check totals
#eval (exchange cap622_s619_6_b.en cap622_s619_6_b.tc).map fun (a, b) =>
  (String.ofList a, String.ofList b)  -- some ("481(1)", "483(1)")
```
