# Try one reading at a time · 逐條測試法律讀法

[Open the reader](../site/rules.html#en/BL/75/quorum) · [繁中介面](../site/rules.html#tc/BL/75/quorum) · [Counts](../results/rules.json) · [Address index](../results/rules-by-section.tsv) · [Lean logic](../HKLaw/Charter.lean)

**With 90 members, do 45 meet the constitutional minimum for a Legislative Council meeting?** Under the [Article 75](https://www.basiclaw.gov.hk/en/basiclaw/chapter4.html) reading, yes. Change 45 to 44 and the trigger is false. Leave the total unspecified and the result is unknown. A vote on a bill needs separate [voting rules](CHARTER-ANNEXES.md).

**假設立法會全體議員有 90 人，45 人出席達到開會人數下限嗎？** 依[《基本法》第七十五條](https://www.basiclaw.gov.hk/tc/basiclaw/chapter4.html)這項讀法，答案是達到。改為 44 人，便未達下限。若沒有提供全體人數，模型會答「未知」。議案能否通過，另有[表決規則](CHARTER-ANNEXES.md)。

## Run it · 試算

Download the repository and open `site/rules.html` in a browser. Choose a book and number. Select a rule, inspect its actor and action, and vary only the facts you know. The URL identifies the rule. Observations stay in the page. Navigation and result labels are bilingual. Most action descriptions and fact names are in English. The linked language versions remain the source for interpretation.

下載後直接開啟 `site/rules.html`，選擇法例、條號和讀法。可以把不確定的事實留空。網址只記錄所選的讀法。介面及結果標示提供中英文，行為描述和事實名稱主要用英文。可循連結核對條文原文。

```sh
lake build hkrules
.lake/build/bin/hkrules --help
.lake/build/bin/hkrules BL 75
.lake/build/bin/hkrules BL 75 quorum allMembers=90 membersPresent=45
.lake/build/bin/hkrules BL 75 quorum allMembers=90 membersPresent=44
.lake/build/bin/hkrules BL 75 quorum membersPresent=45
.lake/build/bin/hkrules Cap1 10B
.lake/build/bin/hkrules Cap622 107 deliver validNameChangeSpecialResolutionPassed=true
```

The three quorum trials return `engaged`, `outside` and `unknown`. Requesting an address alone lists its slugs. Omit a missing fact. Supply Boolean values as `true` or `false` and counts as nonnegative integers. The CLI rejects repeated and unknown keys. Date fields use `YYYYMMDD`. Unsupported dates and times are withheld. The [date checks](../HKLaw/CivilDate.lean) are shared by the command-line tests. A fact name denotes a premise to establish independently for the same person, act, version and date.

| Trigger · 前提 | Exception · 例外 | Result · 計算結果 |
| --- | --- | --- |
| False | Any | `outside` · 不符合這項前提 |
| True | True | `excluded` · 例外適用 |
| True | False | `engaged` · 這項讀法的條件成立 |
| Unknown, or true with an unresolved exception | Varies | `unknown` · 仍欠資料 |

`engaged` for a power says nothing about its exercise. For a prohibition it indicates that the prohibition applies on those premises. It does not establish a breach. A declaration without variable premises is always engaged within its stated interpretation. Changing somebody's evidential assumptions is a new scenario.

模型可以表達權力、義務、禁止、權利、程序、定義、狀態、原則及目標。權力的前提成立，還要另問是否行使。禁止規定適用，還要另問有否違反。沒有可變前提的宣示性讀法只記錄該命題，沒有由模型自行證立其法律正當性。

## What is represented · 涵蓋內容

A reading has a source, address, short key, actor, legal mode, action, trigger and exception. Several readings may concern the same words. Some alternative routes have different tests. Counts below describe the [reader inventory](../Rules.lean). They exclude the separate [specialist models](COVERAGE.md).

| Address family | Addresses | Readings | With inputs | Guide |
| --- | ---: | ---: | ---: | --- |
| `BL` | 160 | 512 | 375 | [1–42](CHARTER-RIGHTS.md) · [43–104](CHARTER-GOVERNMENT.md) · [105–160](CHARTER-ECONOMY.md) |
| `AnnexI` | 12 | 51 | 42 | [Chief Executive](CHARTER-ANNEXES.md) |
| `AnnexII` | 9 | 39 | 32 | [Legislative Council](CHARTER-ANNEXES.md) |
| `AnnexIII` | 15 | 43 | 43 | [Historical entries, including a removal](CHARTER-ANNEX-III.md) |
| `Cap1` | 95 | 270 | 268 | [Interpretation and General Clauses Ordinance](INTERPRETATION.md) |
| `Cap383` | 14 | 37 | 28 | [Hong Kong Bill of Rights Ordinance](BILL-RIGHTS.md) |
| `BOR` | 23 | 110 | 110 | [Articles inside Cap. 383 s. 8](BILL-RIGHTS.md) |
| `Cap622` | 4 | 16 | 16 | [Company names and responsible persons](COMPANY-NAME.md) |
| **Combined** | **332** | **1,078** | **914** | **164 declarations without variable inputs** |

The 332 labels use different numbering systems. Annex III uses project indices for entries over time. The index deliberately records the status of Cap. 383 s. 4. Section 3 of Cap. 1 has selected definition readings. A represented address makes no claim to cover every clause, exception, judicial interpretation or effect.

《基本法》正文 160 條有 512 項讀法，連三份附件合共 645 項。附件三索引用來追蹤歷次增減，並非現時適用的全國性法律數目。第 383 章第 8 條之內的 23 條人權法案另有編號。第 1 章第 3 條只選取部分定義。不同編號系統的項數不能相加作香港法例總數。

## What is proved · 證明了甚麼

[Rulebook.lean](../HKLaw/Rulebook.lean) proves every Basic Law number from 1 to 160 occurs in the actual list and no other number occurs. `Rule.stable` proves that under the same reading a determinate result persists when previously known inputs are preserved. A newly discovered exception that changes a fact previously recorded as false revises the premises. It lies outside that theorem.

The logic uses three-valued conjunction, disjunction and negation. A known false conjunct short-circuits a conjunction. A known true alternative suffices for a disjunction. Fraction comparisons use integer cross-multiplication, rejecting impossible headcounts and empty denominators. Missing observations cannot prove their own negations.

```lean
import HKLaw.Rulebook
open HKLaw.Charter

#eval run basicLaw 75 "quorum" { numbers := [("allMembers",90), ("membersPresent",45)] }
#eval run basicLaw 75 "quorum" { numbers := [("membersPresent",45)] }
#print axioms HKLaw.Charter.represented_iff
#print axioms HKLaw.Charter.Rule.stable
```

Lean 證明每個 1 至 160 的正文條號均在清單內，且沒有其他條號。另一證明處理補充證據。如果保留所有已知前提，只補上原來未知的事實，原來已有確定答案的讀法便維持該答案。若改變法律解釋、版本、事實或例外，就要重新測試。

## Reproduce the comparisons · 重現測試

```sh
python3 scripts/rulebook.py --check
python3 scripts/rulebook.py --verify
node --test tests/rules.test.cjs
python3 scripts/rulebook.py --from .cache/hkel/all/a06088fd2679d2bf48262ac6 --check
```

The [projection](../scripts/rulebook.py) compares the address inventory with the recorded sources. `--verify` additionally compares the saved rule definitions with `hkrules --json` and tests **12,896** synthetic inputs in the Lean executable and the [JavaScript evaluator](../site/rules.js). The archive option also checks the internal Bill of Rights headings in both XML files. These comparisons can expose transcription and implementation mistakes. Agreement on invented facts cannot verify the interpretation of law.
