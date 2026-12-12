# What can a missing target tell us? · 找不到條文代表甚麼？

[Lean module · 形式化規則](../HKLaw/Legislation.lean)　[HKeL audit · 電子版香港法例核查](HKEL.md)　[Continuity · 過渡及保留條文](CONTINUITY.md)

## Two different counts · 兩種計數

**XML ID.** Once [`hkel.py`](../scripts/hkel.py) identifies a usable local key, it counts matching elements across the **whole document**, including quotations. `multiplicity` models just this step. See the Department of Justice’s [HKLM dictionary, pp. 5 and 11](https://www.elegislation.gov.hk/datagovhk/hkel_data-dictionary_en.pdf#page=11). Conflicting links and fragments matching only a name require separate handling.

**XML 識別碼。** Python 程式取得可供核查的文件內部識別碼後，會計算**整份文件**中相符的元素，包括引文。`multiplicity` 只模擬這一步。互相矛盾的連結，以及僅與名稱相符的片段，須另行處理。

**Numbered provision.** `classify` needs a separate count of matches in the **main text** at the exact section or subsection address. It checks the chapter, language, known edition and depth of coverage. The [paired key scan](ADDRESSES.md) and [hierarchy screen](PROVISIONS.md) are separate checks. They do not populate this historical model. This module covers positive numeric labels in principal ordinances. Leave suffixes such as 291AA, schedules and deeper paragraphs outside this model.

**條文編號。** `classify` 另按**正文**中指定條、款的完整編號計數，並核對章號、語文、已知版本和索引涵蓋的層次。[章內查找](ADDRESSES.md)及[層級核對](PROVISIONS.md)另有結果，並無直接套用到這個歷史模型。本模型限於主體條例的正整數編號。帶字母的條號（例如 291AA）、附表及更下層的段落均不適用。

| `classify` | Meaning · 涵義 |
| --- | --- |
| `none` | Scope, edition or coverage insufficient. 文件、版本或涵蓋範圍未能配合查詢。 |
| `some .missing` | Zero main-text matches in the checked scope. 在核查範圍內，正文沒有相符項目。 |
| `some .unique` | Exactly one match. 正文有一項相符。 |
| `some .ambiguous` | Two or more matches. 正文有兩項或以上相符。 |

`missing_iff` proves precisely when a zero is reportable. The caller supplies the coverage evidence and, for HKeL, an edition key after checking the version metadata. A version key identifies a text. It does not date a transaction.

`missing_iff` 證明何時可以報告零項結果。核查者須提供索引涵蓋範圍的證據，並在核對 HKeL 版本資料後給予版本識別碼。這個識別碼只辨認文本，不能代替交易日期。

## Cap. 622 in 2014 · 2014 年的第 622 章

The [archive parser](../scripts/companies.py) requires the [2014 WIPO Lex rendering](https://www.wipo.int/wipolex/en/legislation/details/15683) to have main headings 1–921 in both languages. `archive622` encodes that range directly. Lean checks the [projected predecessor labels](../HKLaw/CompaniesData.lean). It does not parse the original text.

[檔案核查程式](../scripts/companies.py)要求 [2014 年中英文資料](../data/companies_2014.json)的正文條號依次為 1 至 921。`archive622` 直接採用這項前提。Lean 核對已擷取的前身條例條號，原文解析由 Python 負責。

[Section 369(1)](https://www.cr.gov.hk/en/companies_ordinance/docs/full-e.pdf#page=406) expressly cites predecessor ss. 111(6), 111(1) and 122. The section-level projection retains two mentions of 111 and one of 122. The unique **local** s. 111 cannot resolve a reference to **Cap. 32**. Even s. 369(1) itself returns `none` because the archive indexes headings only.

第 369(1) 條明文提及《前身條例》第 111(6)、111(1) 和 122 條。按條號擷取後，111 出現兩次，122 一次。第 622 章內的第 111 條即使只有一項，也不能用來解答**第 32 章**的提述。索引只涵蓋條號，故查詢第 369(1) 條本身亦得出 `none`。

## Try a synthetic example · 試算模擬資料

```lean
import HKLaw.Legislation
open HKLaw.Legislation

#eval classify syntheticIndex ⟨syntheticDocument, .sectionNo 114⟩
#eval classify syntheticIndex ⟨syntheticDocument, .subsectionNo 111 1⟩
#eval classify syntheticIndex ⟨syntheticDocument, .subsectionNo 112 1⟩
```

These give missing, ambiguous and unique respectively. The mock index puts 114 only in a quotation and another excluded context. `irrelevant_row` proves that adding either kind of row leaves the main count unchanged, as does adding the same subsection number under a different parent. **No actual absence from HKeL is claimed.**

結果依次為缺項、多項及唯一一項。模擬索引中的 114 只出現在引文和另一處被排除的內容。`irrelevant_row` 證明加入這些項目不會改變正文計數，加入另一條下的同號款項亦然。**這並不表示 HKeL 真的缺少該條。**

`missing_cannot_choose` holds this entire index fixed. For a meeting notice given on 2 March 2014, [Schedule 11 s. 102(1)](https://www.cr.gov.hk/en/companies_ordinance/docs/schedule11-e.pdf#page=50) preserves old s. 114. A notice given on [3 March 2014](https://www.legco.gov.hk/yr13-14/english/subleg/brief/161-163_brf.pdf#page=35) falls outside that saving. Assuming re-enactment, context and temporal and purpose requirements all support correspondence under [ss. 920–921](https://www.cr.gov.hk/en/companies_ordinance/docs/full-e.pdf#page=933), the second case reaches the corresponding-provision branch. No function of this structural evidence alone can reproduce both screening results.

`missing_cannot_choose` 固定整份索引。如會議通知於 2014 年 3 月 2 日發出，[附表 11 第 102(1) 條](https://www.cr.gov.hk/tc/companies_ordinance/docs/schedule11-c.pdf#page=50)保留舊第 114 條的適用。3 月 3 日發出的通知則不受這項保留條文涵蓋。假設已核實重新制定、文意、時間、情況及目的均符合[第 920 至 921 條](https://www.cr.gov.hk/tc/companies_ordinance/docs/full-c.pdf#page=933)的要求，第二個案便進入相應條文的分支。單憑相同的結構資料，無法重現這兩個不同的初步判斷。
