# How far do two words reach? · 「本條」與「本條例」相差多遠？

[41 pairs for review](../results/local-scope.tsv) · [Full counts](../results/local-scope.json) · [Compact evidence](../data/local_scope_20261207.tsv.gz) · [Lean examples](../HKLaw/ScopeExamples.lean) · [Python replay](../scripts/local_scope.py)

Read [section 625 of the Companies Ordinance](https://www.elegislation.gov.hk/hk/cap622/s625). It defines *prescribed* by reference to regulations under section 657. Where does the definition apply? The English introduction says **“In this Division”**. The Chinese says **「在本部中」**. Part 12 contains several Divisions.

The [English Gazette, A4485](https://www.cr.gov.hk/en/companies_ordinance/docs/part12-e.pdf#page=55) and the [Chinese Gazette, A4484](https://www.cr.gov.hk/tc/companies_ordinance/docs/part12-c.pdf#page=55) already had those words on 10 August 2012. An XML link change cannot answer the question. The [archived enactment](https://www.cr.gov.hk/tc/legislation/companies-ordinance/cap622/companies-ordinance-archive.htm) and [current bilingual editions](../data/editions_20261207.tsv) are separate sources of evidence.

《公司條例》第 625 條把「訂明」連繫到根據第 657 條訂立的規例。英文開首說的是「本分部」，中文卻是「本部」。翻查公司註冊處保存的 2012 年刊憲文本，當時已有這個差別。第 625 條位於第 12 部第 2 分部。把測試位置移到另一分部，就看得出兩種字面讀法有甚麼分別。

| Probe · 測試位置 | Literal Division · 本分部 | Literal Part · 本部 | What else matters · 尚須核對 |
| --- | --- | --- | --- |
| [628(1)(b)](https://www.elegislation.gov.hk/hk/cap622/s628), Division 2 | Yes | Yes | A place for the register. See 657(2)(a). 登記冊的備存地點。 |
| [619(6)](https://www.elegislation.gov.hk/hk/cap622/s619), Division 1 | No | Yes | Its own definition also refers to 657. 該條另有相同定義。 |
| [659(1)(a)](https://www.elegislation.gov.hk/hk/cap622/s659), Division 4 | No | Yes | A separate regulation-making power. Compare the enabling formula in [Cap. 622B](https://www.elegislation.gov.hk/hk/cap622B), which names 659 and 660. 另有規例訂立權，須核對兩項授權。 |

**Review proposal.** Check whether the intended boundary is Division 2. Compare the record-keeping power in 657 with the disclosure power in 659. If the narrower reading is supported, consider whether the Chinese introduction should say 「在本分部中」. The section 619 experiment shows why a scope contrast does not establish a difference in outcome. Its [separate numeric citation question](PAIRED.md) concerns a different defined term.

**覆核建議。** 先比較第 657 條的紀錄規定和第 659 條的披露規定，再查明定義是否只適用於第 2 分部。如有足夠依據支持較窄的範圍，可考慮把中文引言改為「在本分部中」。第 619 條的測試則顯示，適用範圍的字面差別未必改變結果。該條另有一處[數字提述](PAIRED.md)，涉及另一個定義。

## Three places where the distinction matters · 三個值得對讀的例子

### 1 · Estate agency agreements · 地產代理協議

In [Cap. 511 s. 48(3)](https://www.elegislation.gov.hk/hk/cap511/s48), both versions concern proper execution for section 45. English refers to **this section** and Chinese to **本條例**. The adjoining [s. 47(3)](https://www.elegislation.gov.hk/hk/cap511/s47) uses **this section** and **本條**. Compare those words in the 24 August 2025 editions. Cases involving unexecuted copies and executed copies have different routes.

**Try a distinguishing fact.** Assume the relevant Hong Kong residential property falls within the commenced scope. Sections 47 and 48 are satisfied. An independently established requirement elsewhere in the Ordinance, relevant to this agreement, was breached. Only the wider hypothesis picks up that failure through 48(3). The common-result function then returns unknown. With a section 47 failure, both models already have a route through 47(3). Neither model awards commission, determines validity generally or resolves the dispute.

《地產代理條例》第 48(3) 條關乎第 45 條下協議是否妥善簽立。假設物業及日期屬生效範圍，代理已符合第 47、48 條，另有一項適用於該協議的條例規定未獲遵守，只有較寬的字面讀法會透過第 48(3) 條納入該項違反。如違反的是第 47 條，則兩種讀法均可從第 47(3) 條得出相應結果。應對照第 45 至 48 條及[部分生效條件](QUALIFICATIONS.md)，不可直接推斷佣金、合約效力或訴訟結果。

### 2 · A definition in Part 19 · 第 19 部的定義

[Patents Ordinance s. 159(1)](https://www.elegislation.gov.hk/hk/cap514/s159) begins with **this Part** and **本附表**. Both headings identify Part 19 and both versions of subsection (2) refer to the Part. The recorded main-body paths have no enclosing Schedule. The literal Chinese Schedule test returns unknown. Subsection (2)(b) supplies an additional temporal qualification. Even with a reviewed identification of the repealed Ordinance, [s. 155](https://www.elegislation.gov.hk/hk/cap514/s155) calls for a separate correspondence test.

[Ord. 31 of 2025, s. 144](https://www.legco.gov.hk/yr2025/english/ord/2025ord031-e.pdf#page=129) amends the Chinese name of the defined Ordinance and removes or revises other material. The listed changes do not replace that introductory scope phrase. Section 145 separately repeals Schedule 2.

《專利條例》第 159(1) 條英文本指「本部」，中文本指「本附表」。兩邊的標題均指第 19 部，第 (2) 款亦指本部。原文位置並不隸屬任何附表。覆核時可考慮中文首句是否應讀作「本部」，並核對第 (2)(b) 款所指的時間點。第 155 條另須查明有否相應條文，以及原來的文書或事情能否根據該條文訂立或作出。2025 年修訂了同一款的內容，不代表修訂已處理這個範圍問題。

### 3 · An express defence · 免責辯護

[Registered Designs Ordinance s. 86(3)](https://www.elegislation.gov.hk/hk/cap522/s86) concerns proof of due diligence to prevent the offence. The comparison is **this section** against **本條例**. The earlier [English text at WIPO Lex](https://www.wipo.int/wipolex/en/legislation/details/16088) also has the section-level wording. The comparison tests only whether this particular defence would be engaged under each hypothesis.

- For assumed proceedings under 86(1) with the due diligence premise proved, both readings engage the defence.
- Move the assumed charge to the neighbouring [s. 87](https://www.elegislation.gov.hk/hk/cap522/s87) without changing the proof premise. The wider hypothesis alone engages this provision. `Designs.another_charge` proves the two determinate outputs diverge exactly when proceedings and that proof are both supplied.
- A registration marking can support a deemed representation under 86(2). It cannot establish the falsity of the representation. The model also checks disposal for value and the connection to the article.

《註冊外觀設計條例》第 86(3) 條的英文本指本條所訂罪行，中文本提到本條例所訂罪行。假設被告已證明盡了應盡的努力，在第 86 條下兩種測試均涵蓋該項辯護。若改以第 87 條作假設控罪，兩種測試才出現分別。須查明立法目的、上下文和其他可用的辯護。模型不判斷有罪、無罪或刑罰。

## How the screen works · 如何篩查

The source is the Department of Justice [HKeL current-version XML](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-current) tied to the [7 December 2026 lists](https://data.gov.hk/en-data/dataset/hk-doj-hkel-list-of-legislation-current). A block is direct `content`, `leadIn` or `continued` under a uniquely printed numbered path. The scan requires one supported expression in each language, the same kind of block and the same level. The scanner checks ancestor status, language and main-section identity. It keeps warning flags for 138 pairs, including 48(3) above. The warnings limit what can be inferred.

| Classification · 分類 | Ordinance 主要條例 | Subsidiary 附屬法例 |
| --- | ---: | ---: |
| Same lexical class · 同一用語類別 | 23,618 | 6,340 |
| Local rule or regulation numbering · 條款編號習慣 | 0 | 1,816 |
| Singular or collective reading needs context · 單條或整份規例須看語境 | 1 | 1,590 |
| Other hierarchy conventions · 其他層級用語 | 0 | 102 |
| Number, sentence layout or another Ordinance · 編號、句子分布或另一條例 | 2 | 3 |
| Competing labels to read in context · 範圍用語待對讀 | **31** | **5** |
| **Paired blocks · 雙語片段** | **23,652** | **9,856** |

The **33,508** pairs span **1,847 identifiers**. The short table contains the last two non-total rows, **41 locations across 36 identifiers**. The other rows include structural ambiguities and could still conceal differences. A same-word result does not validate the whole clause.

- In Cap. 1161 s. 14(2)(f), the words referring to subsection (2) occur inside a longer Chinese phrase identifying that same subsection.
- In [Cap. 21 s. 7(3)(c)](https://www.elegislation.gov.hk/hk/cap21/s7), the English preservation of a defence uses *this Ordinance* and the Chinese 本條. Section 7 in Part I of the Schedule deals with another matter. The two sevens have separate numbering. Counting them as duplicates would hide this comparison.
- In Cap. 542 s. 20U(2)(b)(i), a time condition moves between the lead-in and a child, and the Ordinance phrase reappears in the Chinese continuation. Compare the entire paragraph.
- Caps. 162C, 556A and 89A also mention the Ordinance in the English block. The selected two words can be attached to different references. [Authority checks](AUTHORITY.md) help distinguish the parent from the local instrument.
- A division and a subdivision can occupy different levels. [Cap. 155S s. 78](https://www.elegislation.gov.hk/hk/cap155S/s78) is under Part 7 Division 6 and separately mentions Subdivision 2 of Division 3. Verify which unit is the subject of the sentence before proposing a correction.

在 1,847 個章目中配對到 33,508 個片段。短表收錄 36 組範圍用語差別，另列 5 組編號、語序或母條例提述需要特別處理的對照。第 1161 章第 14(2)(f) 條的「本條第(2)款」可與英文本所指的第 (2) 款相同。第 542 章第 20U(2)(b) 條則要把引言、分段和末句合看。相同用語也不能保證整句意思一致。

[Cap. 1 ss. 10A–10B](https://www.elegislation.gov.hk/hk/cap1/s10B) govern the bilingual comparison within their scope. Both authentic texts have equal standing and the starting presumption is equal meaning. If a difference of meaning remains after ordinary statutory interpretation, the reconciliation step takes account of statutory object and purposes. See the [government's explanation](https://www.info.gov.hk/gia/general/202311/01/P2023110100614.htm). The [model](../HKLaw/LocalScope.lean) requires those facts independently. Swapping the language labels cannot pick the answer.

在第 1 章第 10A、10B 條適用的情況下，兩種文本同等真確，並推定具有同等意義。如按通常釋義規則仍無法解決意義分歧，須考慮條例目的和作用，採用最能兼顧及協調兩文本的意義。這裏的字面差別只提供覆核線索。沒有預設以某一語文為準。

## Reproduce · 重現

```sh
python3 scripts/local_scope.py --check
python3 -m unittest discover -s tests -p test_local_scope.py
lake build HKLaw.ScopeExamples
release=.cache/hkel/all/a06088fd2679d2bf48262ac6
python3 scripts/local_scope.py --from "$release" --lookup 511 s48_3
python3 scripts/local_scope.py --from "$release" --lookup 622 s625
python3 scripts/local_scope.py --from "$release" --check
```

The first check replays the saved classifications and positions. Archive mode also checks every XML pair and the separate probes including the untagged Chinese enabling formula in Cap. 622B. Lookup prints the normalized block after checking its recorded hash. [Lean data](../HKLaw/LocalScopeData.lean) holds counts by profile, the individual review rows, control rows and selected ancestor chains. Lean proves the route counts and performs conditional membership tests. Python is responsible for parsing and alignment.

```lean
import HKLaw.ScopeExamples
open HKLaw.LocalScope HKLaw.LocalScope.Snapshot HKLaw.LocalScope.Examples

#eval definition625 at622_s628
#eval definition625 at622_s659
#eval uses657 at622_s619 (some true)
#eval probe cap514_s159_1_leadIn at514_s159 at514_s155
#eval Designs.defence at522_s87 (some true) (some true)
#print axioms HKLaw.LocalScope.reconciliation
```
