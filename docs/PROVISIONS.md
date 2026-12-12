# Every edition has a hierarchy · 每份文本的條文結構

[Data table](../data/provisions_20261207.tsv.gz) · [Counts](../results/provisions.json) · [Lean model](../HKLaw/Provisions.lean) · [Lean executable](../CheckProvisions.lean) · [Source extractor](../scripts/provisions.py)

## Why a section number alone cannot identify a node

In both editions of [Cap. 122](https://www.elegislation.gov.hk/hk/cap122!en), two different subsections share the XML key `s4A_1`. The [alignment review](ALIGNMENT.md) shows why the word *former* also changes the relevant date. Inspect both entries offline.

```sh
python3 scripts/lookup.py 122 s4A_1
python3 scripts/lookup.py 622 s619_6_b --json
python3 scripts/lookup.py A101
```

The lookup prints both chapter versions, their source digests and the local names of their full-text Lean files. A key can have zero, one or many hits. Within this release, **edition number and position together** identify a node. English edition 909 of Cap. 122 has hits at positions **30 and 35**, as does Chinese edition 910. Numbers are assigned afresh for a new release. Never use a position as a permanent statutory citation.

第 122 章中英文文本均有兩個不同的款共用 `s4A_1`。兩者分別位於本批資料該份文件的第 30 及 35 個結構位置。程式會列出所有結果。位置編號只適用於這批資料，引用法例時仍要指明版本和所印條號。

## From the XML to a typed row

The [edition table](../data/editions_20261207.tsv) assigns the one-based serial number in `texts/DocNNNNN.lean`. Under each `main` the extractor visits elements in document order, skipping the same six subtrees as the [main structural counts](HKEL.md). It keeps the main container, divisions, sections and lower levels, articles, schedules, annexes, appendices, definitions, provisos, items, preambles and statutory notes. It also keeps elements with a temporal identifier, explicit status or direct `num` child. Other wrappers pass their parent through. Table cells with a number can therefore occur in the hierarchy. The full local XML retains material outside this projection.

| Column | Meaning |
| --- | --- |
| `edition` | One-based edition serial number in this release |
| `position` | One-based visit number within this edition |
| `parent` | Nearest retained ancestor, zero for `main` alone |
| `kind` | Local element name |
| `temporalId` | Source attribute with percent escapes, empty when absent |
| `status` | Explicit source status, with a dash for an absent attribute |
| `scope` | Result of the metadata screen through this node |

The projection has **1,134,167 rows** across the two languages. It includes **177,616** section elements, **315,894** subsections, **404,217** paragraphs, **114,126** subparagraphs and **71,368** definition elements. A row can describe a structural container or a repeal marker. Counts include both language editions, nested schedules and text without an operative rule.

## What runs in Lean

The native program reads each row as a `Node`, follows only open ancestors and checks that each edition starts with exactly one root. It compares the section, article, schedule and annex counts with that edition’s [typed inventory](../HKLaw/EditionData.lean). It then recomputes the path from the edition status and source markers and checks every recorded result. Python checks the hash of the decompressed table. The Lean kernel separately proves properties of the rules for arbitrary paths.

| First applicable condition in the screen | Result | Rows |
| --- | --- | ---: |
| Edition requires review, including a pencil mark or a status outside the ordinary group | `checkEdition` | 72,354 |
| Some explicit status on the path differs from `operational` | `checkStatus` | 13,395 |
| At least one explicit `operational` marker, with the rest absent or operational | `operationalPath` | 1,042,980 |
| No explicit marker on the path | `unmarked` | 5,438 |

The theorem `review_persists` prevents a child’s status from clearing an ancestor’s warning in this screen. `ordinary_path_iff` characterises the ordinary result from an unmarked start. A separate conditional model, `screen`, requires evidence about version, commencement, scope, trigger and exceptions. `holds_iff` describes exactly when that model can return a positive result. A saving referring to an earlier text sends the question back to that text. A missing fact remains unknown. No individual event, court finding or substantive meaning is supplied by the hierarchy check.

Lean 逐行核對結構、上層位置、狀態，以及各份文本中條文、附表及附件等元素的數目。即使沿途所有已填寫的狀態均顯示生效，也不能單憑標記斷定某規定適用於個案。還須查明日期、適用範圍、觸發條件、例外和保留條文。載有舊法保留安排的情況須回查舊版本。

### Replay the check or generate a Lean example

```sh
scripts/check.sh
python3 scripts/lookup.py 622 s619_6_b --lean > .cache/Lookup.lean
PATH="$PWD/.cache/lean/bin:$PATH" lake env lean .cache/Lookup.lean
```

The generated examples check the exact edition digest stored in the typed inventory and fold the supplied status markers. Python supplies the marker path. To independently recompute the entire projection from the original release, use the following commands after [retrieving the texts](HKEL.md).

```sh
D=.cache/hkel/all/a06088fd2679d2bf48262ac6
python3 scripts/provisions.py --from "$D" --check
python3 scripts/provisions.py --stream | .lake/build/bin/hkprovisions
```

Source data from the Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK. The HKSAR Government and relevant organisations retain their rights.
