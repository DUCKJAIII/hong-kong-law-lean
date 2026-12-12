# What does a numbered reference do? · 條文提述有何作用？

The [Employment Ordinance](https://www.elegislation.gov.hk/hk/cap57!en)
contains two revealing examples. Section 39(2A) applies an existing holiday
provision to another situation. Section 8A(1) uses a **hypothetical payment**
to measure a sum. In the first example the reference appears as ordinary
text in both XML files. In the second the payment reference has a `ref` tag
in each. Reading only the tags misses one of the two examples.

[《僱傭條例》](https://www.elegislation.gov.hk/hk/cap57!zh-Hant-HK)
第 39(2A) 條把另一款關於假日的規定適用於新情況。第 8A(1) 條則借用
假設終止合約時本須支付的工資額。前一項提述在兩份 XML 均屬普通文字，
後一項有 `ref` 標記。只查標記會漏掉其中一例。

[Paired evidence · 雙語證據](../results/role-evidence.tsv) ·
[All edition counts · 各版本數目](../data/role_counts.tsv) ·
[Summary · 統計](../results/role-scan.json) ·
[Scanner · 程式](../scripts/role_scan.py) ·
[Lean model · 模型](../HKLaw/RoleScan.lean) ·
[Lean data · 數據](../HKLaw/RoleData.lean)

## What was counted · 統計範圍

The [7 December 2026 HKeL release](../results/release.json) supplies **6,348
XML editions**. We counted every `ref` element, including the ones in notes.
All editions have a row, including 126 with zero such elements. A second
pass recognises complete singular section and subsection labels in selected
numbered text blocks outside the tags. It includes similarly numbered rules
and regulations. These two channels are disjoint.

| Observations · 觀察項目 | English | 繁體中文 | Total · 合計 |
| --- | ---: | ---: | ---: |
| Tagged references · 有標記 | 328,335 | 331,091 | 659,426 |
| Additional plain labels · 另見於普通文字 | 38,855 | 38,811 | 77,666 |
| **Total** | **367,190** | **369,902** | **737,092** |

A cue counts once per occurrence. A paired row requires one positive cue per
language at the same chapter, printed source path and provisional target path,
with the same rule or combination of rules. Some occurrences at that address
can remain unresolved. A matching cue is evidence for inspection, without any
presumption of legal equivalence.

| Cue · 線索 | English | 繁體中文 | Matched pairs · 雙語配對 |
| --- | ---: | ---: | ---: |
| History or commencement note · 沿革或生效註記 | 139,351 | 144,071 | — |
| Definition context or meaning · 釋義 | 6,153 | 6,225 | 4,454 |
| Conditions or application · 條件或適用 | 1,503 | 1,750 | 494 |
| Consequence hypothesis · 假設付款 | 1 | 1 | 1 |
| Stated amount, rate or penalty · 款額、比率或罰則 | 73 | 11 | 5 |
| Procedural wording · 程序 | 3,708 | 1,511 | 1,089 |
| Multiple cue classes · 多類線索 | 270 | 149 | 82 |
| Unresolved · 未能判定 | 216,131 | 216,184 | — |
| **Matched pairs · 雙語配對** | | | **6,125** |

The matching pairs span **936 chapters**. In 4,634 pairs both labels were
tagged. In 1,456 pairs neither was tagged. In 35 pairs only one was tagged.
Of the other positively cued address pairs, 6,637 had a cue on one side only,
337 had repeated hits with cues on both sides, and 364 had different cues.
These figures describe what this grammar detects. Language-specific variation
in markup and word order affects the results. An unpaired cue is insufficient
evidence of a translation problem.

中英文共 737,092 項觀察中，432,315 項未能判定，另有 283,422 項來自沿革或
生效註記。兩個文本在同一章、同一來源位置及同一候選目標上，各有一次相同
線索，才計作一組。6,125 組分布於 936 章。文字、語序和標記差異都會影響
配對，不能據此推斷某類法律引用的實際比例。

## Reading the evidence · 細讀條文

Both examples below use the Cap. 57 edition dated **14 May 2026**. Read the
[comparison of possible interpretations](REFERENCES.md) and the
[declared assumptions](../HKLaw/Incorporation.lean) alongside the text.

* **Section 39(2A) → (2)** has the `apply` cue. Subsection (2A) extends
  the existing provision to a holiday under subsection (4). A reader
  should test which requirements travel with it. Holding the other model
  inputs fixed, 47 hours of notice fails the model requiring at least 48
  hours. Removing that additional requirement changes the answer.
* **Section 8A(1) → s. 7** has the `hypothetical_amount` cue. The earlier
  list mentioning ss. 6 and 7 addresses the circumstances of termination.
  The later express s. 7 citation concerns the sum that would have been
  payable. The scanner grounds only this later use. Requiring actual
  compliance with s. 7 would defeat the source trigger in the model.

第 39(2A) 條另提到第 (4) 款。模型要測試的是第 (2) 款的通知條件是否一併
引入。第 8A(1) 條則兩度涉及第 7 條。較早的並列提述關乎終止情況，較後的
明確提述才是計算假設款額的線索。程式不會把後者的作用套用於前者。

### Why amounts have their own category · 款額線索為何另列

All five matched references to a specified quantity were checked in context.
Three describe a power to amend an amount. One uses an amount as a threshold.
One identifies an amount for a period. Labelling every number as an imported
consequence would hide those distinctions.

| Provision · 條文 | Context · 作用線索 |
| --- | --- |
| [Cap. 237 s. 20B(3)](https://www.elegislation.gov.hk/hk/cap237!en) → (1), [Cap. 240 s. 9(3)](https://www.elegislation.gov.hk/hk/cap240!en) → (1) | Power to amend a sum by resolution · 藉決議修訂款額的權力 |
| [Cap. 57 s. 32P(5)](https://www.elegislation.gov.hk/hk/cap57!en) → (4) | Power to amend a sum by Gazette notice · 藉憲報公告修訂款額的權力 |
| [Cap. 455 s. 8(6)](https://www.elegislation.gov.hk/hk/cap455!en) → (4) | Comparison against a threshold · 比較款額是否達到門檻 |
| [Cap. 40 s. 9(9)(b)](https://www.elegislation.gov.hk/hk/cap40!en) → (1) | Amount for a specified period · 某段期間適用的款額 |

## How the scanner abstains · 如何保留未決項目

1. Verify both lists, all eight ZIP digests and the individual XML hashes
   against the saved audit. Retain every edition for tagged counts. For
   substantive cues and the extra plain-text scan, use only the 2,277
   ordinary or subsidiary chapter pairs with a matching dated version,
   current status code 1, matching document number, language and in-effect
   status, and no pencil marks. These filters cannot decide commencement.
2. Count tagged references inside `sourceNote` and `commencementNote` as history.
   Exclude schedules, annexes, tables, quotations, deleted text, editorial
   notes, titles, non-operational sections and foreign-language spans from
   the numbered-text scan. A rejected tag remains in the unresolved total.
3. In each eligible block, replace each `ref` by a marker before looking
   for plain labels. Skip fragments, bare numbers and plural or compound
   labels as units. A complete singular label at the start of a list may
   still match. The scanner never expands trailing bare numbers into
   inferred references. Do not infer the target from a link alone.
4. Require a unique operational printed source and candidate target in the
   same document. Veto contexts with explicit link attributes or other
   indicators of an external statute or schedule. Residual ambiguity is
   possible, especially in amendment provisions. A successful lookup
   cannot establish which instrument the author meant.
5. Check local wording within 200 characters before and 90 after the label.
   Stop at selected sentence boundaries, other references and skipped
   elements. Examples include *shall apply to*, 該款「適用於」, *application
   under*, 「提出的申請」 and explicit meaning clauses. A label in `def`
   gets a definition-context cue independently of those tests. Multiple
   distinct classes give `mixed`. *Subject to* or a generic 「的規定」 alone
   does not assign an incorporation reading. The two payment patterns are
   deliberately narrow. They were designed using Cap. 57, so that match
   is a worked example, not an independent estimate of accuracy.

程式只在符合篩選條件的章目內尋找普通文字提述。來源和候選目標都要有唯一、
標明可運作的印刷編號。上下文如有跨法例線索、數字殘缺或多個可能位置，均須
另查。釋義內出現條號只表示位置，未必引入整項釋義。分類僅供覆核，並無推定
法律效力。

## Reproduce · 重現結果

Use the [full local snapshot](HKEL.md) with its original lists and compressed
ZIPs under `raw/` and its audit under `complete/`. Run from the repository
root with Python 3.10+ and the project Lean toolchain.

```sh
D=.cache/hkel/all/a06088fd2679d2bf48262ac6
python3 scripts/role_scan.py "$D" \
  --counts data/role_counts.tsv --evidence results/role-evidence.tsv \
  -o results/role-scan.json --lean HKLaw/RoleData.lean
lake build HKLaw.RoleData
python3 -m unittest discover -s tests -p 'test_role_scan.py'
```

The last two commands need no raw snapshot. The [tests](../tests/test_role_scan.py)
regenerate the Lean source from the tables, reconcile the summary and test a
synthetic eight-archive run. For a different edition collection, use new
output paths and omit `--lean` pending review. The Lean module depends on
the exact [edition index](../HKLaw/EditionData.lean) and checks the two
Cap. 57 cues are still available during generation.

In the evidence TSV, `s39_2A` denotes section 39(2A). The one-based block
number indexes `contexts(...)` in document order. Offsets are zero-based
Unicode code points in `render(...)`, after NFKC and whitespace normalisation.
U+FFFF marks a reference and U+FFFE a skipped element. The SHA-256 input is
the UTF-8 projection followed by the normalised labels of its tagged references,
joined using NUL. The TSV therefore locates an observation without reproducing
the clause. The projection hash differs from the original XML hash.

Lean checks every row against its chapter, language and tag count in the
edition index, verifies the category sums and reconciles all 199 batches with
that exact index. A separate theorem makes the proposed reading unavailable
without explicit acceptance. Python supplies the text extraction, cues,
locations and digests. Lean verifies the finite counts and the consequences
of the chosen hypotheses. It cannot certify those inputs or select the
legally correct interpretation.

Lean 逐一核對 6,348 份版本的章號、語言、標記數目及類別總和，並核對全部
199 批資料與原有版本索引一致。文字擷取、位置、雜湊及線索由 Python 提供。
法律讀法仍須另行判斷，未獲明確接納時，模型不會自動套用任何一種讀法。

The Department of Justice supplies Hong Kong e-Legislation via DATA.GOV.HK.
The HKSAR Government and relevant organisations retain intellectual property
rights in the data. Refer to verified texts and the applicable version for
legal use.
