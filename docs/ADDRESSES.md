# What did the citation check actually look up? · 如何查找被提述的條文？

[All 22,639 groups](../data/addresses_20261207.tsv) · [Results](../results/addresses.json) · [Lean checks](../HKLaw/AddressData.lean) · [Extraction](../scripts/scan.py) · [Comparison](../scripts/findings.py)

Take the label **119(a)** in the Magistrates Ordinance. It asks for a lettered paragraph directly under section 119. The current structure places paragraph (a) under subsection (1). The words may still have a recoverable meaning. [See the forms and the earlier text](STALE.md) before proposing a change.

《裁判官條例》中的「119(a)」按字面指向第 119 條下的 (a) 段。但在現行結構中，(a) 段列於第 (1) 款之下。找不到完全相符的層級，仍可從其他條文、表格及沿革了解其含義。

## The selection rule

1. Start with the two language files in each of **3,174** pairs. Require corresponding version times, detailed status code 1 on both sides and no explicit English-only title flag in the Chinese list. **2,352** pairs passed this screen. These tests concern metadata. They cannot establish that two editions are substantively aligned.
2. Work inside the main text. Exclude schedules, annexes, headings, source and commencement notes, quoted structures and the other subtrees listed in `scan.OMIT`. Sections need an operational status and a recognizable section key. Preserve letter suffixes and parenthetical labels. Roman numerals and Arabic digits are distinct.
3. Read unlinked `ref` elements with no `idref`. A bare number can contribute to the bilingual comparison. The local search requires an explicit section, rule, regulation, article or subsection label. Look for a competing instrument or schedule in the surrounding XML container and for scope cues in the following words. A veto excludes this hit from the local search. The grammar can miss remote qualifiers and can suppress a real local reference. Cap. 347 s. 31(7) illustrates the latter.
4. Require the same unique source key and node type on both sides. Match occurrences by source and target, taking the smaller multiplicity. A group is **one chapter, source key and target key**. The result is **23,200 matched occurrences** in **22,639 groups**, spanning **1,122 chapters**. The numbers are not a count of all citations in Hong Kong legislation.
5. For each target, count exact `temporalId` matches at the selected numbered levels within that file. Repeated keys remain ambiguous. A single match uses the node's status, falling back to its section's status. This local lookup is narrower than the separate [all-edition hierarchy](PROVISIONS.md) screen. It does not propagate every ancestor flag.
6. Look for printed alternatives in a separate pass. A basic path uses the visible `num` labels of nested elements. A different XML identifier can coexist with matching printed labels. The original result is retained when a reviewer finds a plausible explanation.

兩種文本都要有明確的條文提述，來源識別碼及層級亦要配合。只有數字的標記仍可作雙語比較，但不會自動當作章內提述。附近有其他條例或附表的線索時，程式會暫緩章內查找。各組的次數取中英文出現次數較少者。這種方法會漏掉未加標記或須跨句理解的提述，也可能將其他法例的提述誤作章內提述。

## What happened to the groups?

| Key outcome | Groups | Follow-up |
| --- | ---: | --- |
| Single operational match in both | 22,149 | A structural match cannot settle meaning or the applicable edition. |
| Missing in both | 400 | [All 400 decisions](../results/missing-review.tsv) and [six worked rows](STALE.md). 197 matched a unique alternative printed path on both sides. |
| Same non-operational or missing status | 60 | [Status and commencement review](INACTIVE.md) · [All decisions](../results/inactive-review.tsv) |
| Different lookup results | 27 | [Printed hierarchy review](ALIGNMENT.md) |
| Ambiguous on both sides | 3 | [All 30 alignment decisions](../results/alignment-review.tsv) |

[The review notes](../data/address_notes.tsv) assign the other 203 double misses by chapter and source section for this frozen list only. The script checks each expected group count. A new release needs new review. A printed match in one edition alone does not trigger the automatic `printedPath` category. The [paired wording scan](PAIRED.md) considers a different population of source locations and includes bare references.

The [Lean model](../HKLaw/Addresses.lean) verifies implications between pairs of statuses and their categories, positive multiplicities and grouped totals. It takes both lookup results from the parser. It does not assert that the proposed local destination is the one intended by the law. Read the [correction checklist](REVIEW.md) before acting on any row.

## Reproduction

```sh
python3 scripts/addresses.py --check
python3 scripts/lookup.py 227 s119_1_a
```

With the [original ten files and audit](HKEL.md), run the independent scan first. Refresh bypasses the local scan cache. Use `--legacy-act-veto` to reproduce the frozen groups.

```sh
D=.cache/hkel/all/a06088fd2679d2bf48262ac6
python3 scripts/findings.py "$D" --refresh --legacy-act-veto
python3 scripts/addresses.py --from "$D" --check
```

The Department of Justice provided the source data via DATA.GOV.HK. The HKSAR Government and relevant organisations retain rights in the data.
