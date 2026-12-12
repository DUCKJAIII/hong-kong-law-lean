# When two definitions point to each other · 釋義互相引用時

Does a restaurant’s service charge count as wages? In the six definitions
examined here, **wages** mentions **tips and service charges**, which in turn
mentions **wages**. Drawing those two arrows leaves open who paid the money,
who received it, and how the employer treated it.

餐廳的服務費是否計入工資？以下六項釋義中，**工資**提到**小費及服務費**，
而後者又提到**工資**。這一對箭嘴無法交代誰付款、誰收款，以及僱主如何
看待該筆款項。

[Annotations · 雙語標註](../data/definitions.json) ·
[Graph analysis · 圖分析](../scripts/definitions.py) ·
[Lean proofs · 形式證明](../HKLaw/Definitions.lean) ·
[Tests · 測試](../tests/test_definitions.py)

## Read the clauses · 細讀條文

We used the **1 January 2022** text of Hong Kong’s Employment Ordinance
(Cap. 57), s. 2(1), reproduced in the Legislative Council brief, Annex B,
[English pp. 1–2 and 5–6](https://www.legco.gov.hk/yr2022/english/brief/ldlrd1211302c_20220302-e.pdf#page=17)
and [中文第 1、2、5 頁](https://www.legco.gov.hk/yr2022/chinese/brief/ldlrd1211302c_20220302-c.pdf#page=15).
The opening qualification makes context relevant throughout. The sample
contains **selected bilingual paraphrases and review questions**. For an actual
case check the applicable version of [Cap. 57 on HKeL](https://www.elegislation.gov.hk/hk/cap57),
the full provisions, relevant authorities and evidence.

本例按立法會參考資料摘要附件 B 所載 **2022 年 1 月 1 日**版本的《僱傭條例》
（第 57 章）第 2(1) 條整理。釋義受文意所限。資料只摘述部分內容，並列出
待核問題。處理個案須查核適用版本的完整條文、有關法律依據及事實證據。

| Term · 詞語 | Selected terms mentioned in its definition · 釋義提及的樣本詞語 | Other provisions · 另引條文 |
| --- | --- | --- |
| employee · 僱員 | employee | s. 4 |
| contract of employment · 僱傭合約 | employee, employer | |
| employer · 僱主 | contract of employment, employee | |
| wages · 工資 | contract of employment, employee, employer, tips and service charges | ss. 2(2), 2(3), Part IIA |
| tips and service charges · 小費及服務費 | employee, employer, wages | |
| wage period · 工資期 | contract of employment, wages | s. 22 |

- **Employee.** Section 2(1) repeats the term and directs the reader to s. 4
  for coverage. The reference to a contract comes via s. 4, subject to
  ss. 4(2) and 69. See the [LegCo President’s ruling, para. 22](https://www.legco.gov.hk/yr20-21/english/pre_rul/pre20210705-ref-e.pdf#page=17).
  Adding a direct employee → contract edge would change the graph.
- **僱員。** 第 2(1) 條沿用「僱員」一詞，指向第 4 條核對適用範圍。提到僱傭
  合約的是第 4 條，並受第 4(2) 及第 69 條規限。若直接從僱員連到僱傭合約，
  圖的結構就會改變。
- **Contract and employer.** Ask what each person agreed to do. The agreement
  may be implied or oral. Check the separate apprenticeship limb and any
  representative’s authority. The Labour Department’s [coverage FAQ](https://www.labour.gov.hk/eng/faq/cap57a_whole.htm)
  highlights a further distinction. Only certain provisions apply to an
  apprentice with a registered apprenticeship contract. For disputed working status, who set the hours,
  supplied the tools or bore a risk of loss? The Labour Department describes a
  multifactor inquiry in [Q8](https://www.labour.gov.hk/eng/faq/cap57b_whole.htm).
- **僱傭合約與僱主。** 雙方各自承諾了甚麼？協議可屬隱含或口頭。另須查明
  有否學徒訓練合約，以及代表是否獲得授權。[勞工處指出](https://www.labour.gov.hk/tc/faq/cap57a_whole.htm)，
  條例只有部分條文適用於註冊學徒。身分有爭議時，誰決定工時、提供
  工具或承擔虧損風險？[勞工處第八題](https://www.labour.gov.hk/tc/faq/cap57b_whole.htm)
  提醒讀者綜合考慮有關因素。
- **Wages and tips.** Trace customer payments to the worker, including
  indirect receipts connected with employment. Examine whether the employer
  recognised the amount as part of wages. A bill, distribution ledger and
  payslip might provide different evidence. Check the work, monetary value,
  applicable exclusions and calculation rules separately.
- **工資與小費及服務費。** 從顧客付款追查至僱員收款，包括與受僱有關的間接
  收款。僱主是否承認該款項屬工資的一部分？帳單、分配紀錄及糧單可反映不同
  事實。還須查核有關工作、金錢價值、豁除項目及適用的計算規則。

## What the program counts · 程式如何計算

```sh
python3 scripts/definitions.py
python3 -m unittest discover -s tests -p 'test_definitions.py'
```

Python 3.10+ runs offline. Pass `--input path/to/annotations.json` for an
edited copy. Standard output is deterministic JSON. Use `term_index` to
look up Annex B page numbers and clause roles, including clauses that add
no edges. The script validates
manually entered identifiers, labels, pages and roles. It does no automatic
statutory text extraction or bilingual equivalence checking.

程式使用 Python 3.10 或以上版本，可離線運行。中英文詞語、分句及引用角色均由
人手標註。程式核對資料結構，自動計算圖的連通性，不會自行擷取法例或驗證兩種
法定語文意思相同。

There are **17 annotated groups** and **19 clause-to-term mentions**.
A group can record a route such as apprenticeship without naming another
sample term. Repeated mentions of one term in a single group count once.
The five ordinary statutory references stay in `references` outside both graphs.
A strongly connected component (SCC) groups terms that can all reach one
another by following the arrows. A singleton is cyclic only if it points to itself.

| Graph · 引用圖 | Distinct pairs · 詞語對 | SCCs · 強連通分量 | Cyclic SCCs · 含循環的分量 |
| --- | ---: | ---: | --- |
| `lexical` | 14 | 4 | employee alone, contract ↔ employer, tips ↔ wages |
| `without_scope` | 13 | 4 | contract ↔ employer, tips ↔ wages |

The second graph drops only annotations labelled `scope`. The employee
self-loop disappears. Tips still points to wages through recognition in
paragraph (b). Wage period leads into cycles but has no path back. Both graphs
include mentions in exclusions, so even the filtered graph cannot identify
which conditions must hold to establish eligibility.

第二幅圖只略去標為 `scope` 的分句。「僱員」不再指向自身，但小費及服務費的
釋義第 (b) 段仍涉及僱主承認款項屬工資。「工資期」可通往循環，卻沒有路徑
返回自身。兩幅圖都保留豁除條款中的引用，單憑圖形無法判斷取得資格的必要條件。

The `review` field describes each cyclic component of the first graph.

| Label · 標記 | Meaning · 涵義 |
| --- | --- |
| `scope_only` | Every internal mention concerns scope. Check application. 內部引用全屬範圍限定，須查核適用條文。 |
| `read_clauses` | Inspect the clauses and evidence. Both mutual pairs appear here. 細閱分句及證據，兩組互指均屬此類。 |
| `aliases_only` | Each member has just one annotated restatement of another member or itself. Check for missing context. Only a synthetic test triggers this here. 各詞只有一項同義轉述，須查有否遺漏。此處僅模擬測試出現這標記。 |

These are prompts for review. A missing annotation can hide an important
qualification. An additional condition can still leave a question unresolved.

## What Lean proves · Lean 證明了甚麼

The [Lean module](../HKLaw/Definitions.lean) keeps the same two arrows
between Boolean variables A and B and changes the equations. The examples
are abstract. No statutory term has been assigned a Boolean meaning.

| Equations · 等式 | Result · 結果 | Theorem |
| --- | --- | --- |
| A = B, B = A | Two solutions · 兩個解 | `two_consistent_readings` |
| A = (F ∨ B), B = (F ∧ A) | One solution for each fixed F · 固定 F 後有唯一解 | `grounded_iff`, `grounded_unique` |
| A = ¬B, B = A | No solution · 無解 | `negative_cycle_impossible` |

The arrows alone cannot distinguish these outcomes. `unknown_distinguished`
also separates an unobserved fact from either observed truth value.

相同的雙向引用可以有兩個解、唯一解或無解。這些抽象例子沒有把法例詞語直接
等同於布林值。尚未查明的事實也有別於已證實為真或為假的事實。圖中出現循環，
本身不足以判斷條文有矛盾或法律上有缺陷。
