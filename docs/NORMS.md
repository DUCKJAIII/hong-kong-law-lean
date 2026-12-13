# From a phrase to a testable rule · 從字句到可測試的規則

[Results](../results/norms.json) · [By chapter](../results/norms-by-chapter.tsv) · [All positions](../data/norms_20261207.tsv.gz) · [Review controls](NORM-CONTROLS.md) · [Lean](../HKLaw/Norms.lean)

At [Cap. 622 s. 107(2)](https://www.elegislation.gov.hk/hk/cap622/s107), both texts express a duty and a period of 15 days after an event. The date of the special resolution, a valid delivery, any exception and the applicable calendar are further facts. [The company example](COMPANY-NAME.md) connects the words to each of those questions.

在《公司條例》第 107(2) 條，兩種文本均出現義務用語及「其後 15 日內」的時限。要判斷是否逾時，還須知道通過特別決議的日期、是否有效交付、有否例外和適用日曆。[公司更名例子](COMPANY-NAME.md)示範怎樣逐步核對。

## Reconcile the numbers · 數字怎樣算

[Source](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-current) · Department of Justice via DATA.GOV.HK, lists generated 7 December 2026, all eight archives. The [projection](../scripts/norms.py) writes one row per [retained hierarchy position](PROVISIONS.md). The two language files have separate positions even when they contain corresponding material.

| Stage | Count | Unit |
| --- | ---: | --- |
| Input | 1,134,167 | Retained XML positions across 6,348 editions · 兩種文本的結構位置 |
| Individually ready | 215,260 | Single-language positions passing the grammar screen · 單一語文可作配對的位置 |
| Paired address | 106,345 | Same unique printed path in an eligible edition pair · 雙語配對位置 |
| At least one match | **50,764** | Paired positions, across **1,866** identifiers · 至少一類訊號一致 |
| Modal or definition form | 50,445 | Includes 16,211 definition operators · 包括定義運算詞 |
| Explicit days after | 786 | 280 identifiers · 指明事後日數 |
| Age comparison | 94 | 52 identifiers · 年齡界線 |

The last three families overlap. If a block contains both a period and a matching duty, it counts once in 50,764. The same total counts a block with just one matching operand. An operative rule, exception or subject can be expressed outside the matched text.

| Agreed form | Count | Meaning tested under the stated review |
| --- | ---: | --- |
| Duty · 義務 | 16,083 | Performance of the specified act |
| Power · 權力或准許 | 13,644 | Power under this reading, exercise left open |
| Prohibition · 禁止 | 3,071 | Omission of the prohibited act |
| Deeming · 當作 | 775 | A legal fiction with separate factual predicates |
| Offence language · 罪行 | 543 | A cue for offence elements and further review |
| Entitlement · 權利 | 118 | A possible right, with conditions to establish |
| Means · 指 | 14,335 | Both directions of a confirmed exhaustive definition |
| Includes · 包括 | 1,761 | A positive instance suffices for this inclusion |
| Excludes · 不包括 | 115 | A positive instance suffices for this exclusion |

表內各項計的是兩種文本可配對的用語，並非已證實的權利、罪行或違法宗數。同一片段可同時有時限、年齡和其他訊號。直接相加會重複計算。定義含有「包括」時，沒有落入這個例子，仍可能憑其他條件成立。

## What is withheld · 哪些情況會保留

The single-language ledger partitions the input. It records **125,661** held for status or edition checks, **281,664** contextual or out-of-grammar positions, **246** section positions with warning notes, **73,385** containers, **437,900** fragments, **51** duplicate paths and **215,260** ready positions. The 246 flagged language positions cover [127 sections](QUALIFICATIONS.md) in one or both texts. Those branches cannot produce a matched rule through this pass. Other studies have their own eligibility criteria.

1. A pair needs compatible current editions, language, status and a unique printed address in the main body. A duplicate section key, a nested order, an amendment quotation or a schedule needs separate treatment. Definitions use both headword lists and a 24-hex-character digest. Language order and sibling order can differ.
2. Only a direct eligible block is used. A lead-in, continuation, nested list, proviso or multiple clauses may supply a decisive qualification. [The list study](CLAUSE-LISTS.md) takes a different approach for selected lists.
3. A family needs exactly one supported cue on each side and matching values. The expressions distinguish common negatives, month names, dates and a few other misleading contexts. [Five controls](NORM-CONTROLS.md) show why matching language still needs checking. A day operand here covers an explicit “within N days after” construction. The age tests use completed years supplied for the relevant person and occasion.
4. `Review.cleared` requires affirmative evidence of the version and authority, interpretation and prerequisites, plus affirmative evidence that an exception does not apply. The empty review leaves the output unknown. `hypothetical` supplies test premises and has no evidential weight.

兩種文本的版本、語文、狀況及印刷編號都須核對。重複編號、附表、引述修訂文字、附帶條件和列舉中的片段需要其他方法。若註記提示有限度生效、暫停或過渡安排，該條及其下層位置在本項檢查中保留。即使中英文相符，亦須另行查明授權、法律解釋、所有前提及例外。

## Two checks in Lean · Lean 怎樣核對

To inspect a location locally, build the native viewer once. The path listing matches only the named address and its descendants. The default inspection supplies no legal assessment. The optional last command assumes the facts needed to test the operator. A missing output means the operation has no answer on these inputs.

```sh
lake build hknorms
.lake/build/bin/hknorms --paths 622 s107
.lake/build/bin/hknorms --inspect 622 s107_2
.lake/build/bin/hknorms --hypothetical 622 s107_2
```

以上指令毋須模型 API。第 107(2) 條會顯示義務用語、15 日和兩個來源位置，預設不作法律推論。最後一行只示範在假設版本、解釋、條件及例外均已核實的情況下，履行和沒有履行該項行為的分別。每一項都可另查[雙語節錄](COVERAGE.md#local-review)。

The [kernel-checked groups](../HKLaw/NormData.lean) store 513 groups of equal operand pairs. Each carries the individual source locations, a proof of the result of pairing and a proof of its nonzero length. `Snapshot.total` counts all stored locations. The [executable](../CheckNorms.lean) independently joins the projection to its source coordinates and computes family counts and test cases. XML reading and the choice of grammar remain Python inputs. Neither tool determines that each phrase bears its usual legal meaning.

```lean
import HKLaw.NormData
open HKLaw.Norms

#eval Snapshot.changeNotice.reading
#eval consequence {} Snapshot.changeNotice.reading
#eval consequence hypothetical Snapshot.changeNotice.reading
#eval ageDefinition hypothetical Snapshot.adult.reading (some 18) (some true)
#print axioms HKLaw.Norms.Snapshot.total
#print axioms HKLaw.Norms.duty_requires_both_texts
```

**Try two real paths.** The English and Chinese positions for s. 107(2) are 1,113 and 1,119. For the adult definition under Cap. 1 s. 3 they are 24 and 83. Aligning by position alone would lose both. The [appeal study](APPEAL.md) and [day-count study](DAYS.md) show why agreeing on a number still leaves the event and legal basis to establish.

```sh
python3 scripts/norms.py --check
python3 scripts/norm_evidence.py --check
python3 scripts/norm_controls.py --check
lake build HKLaw.NormData hknorms
mkdir -p .cache
python3 scripts/norms.py --stream | .lake/build/bin/hknorms > .cache/norm-lean.json
python3 scripts/norms.py --lean .cache/norm-lean.json
release=.cache/hkel/all/a06088fd2679d2bf48262ac6
python3 scripts/norms.py --from "$release" --lookup 622 s107_2
python3 scripts/norms.py --from "$release" --lookup 1 s3@38ad796f852a38068f1d4bfb
python3 scripts/norms.py --from "$release" --check
```

可按章號和印刷路徑查閱本機原文。第 107(2) 條的兩個位置分別為 1,113 及 1,119，第 1 章「成年人」的兩個位置則是 24 及 83。位置序號只在所屬版本內有意義。
