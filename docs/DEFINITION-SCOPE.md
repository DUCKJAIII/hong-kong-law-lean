# Where does a definition apply? · 一項定義適用於哪裏？

[Lean rules · 規則](../HKLaw/DefinitionScope.lean)　[Paired examples · 雙語例子](../HKLaw/DefinitionScopeData.lean)　[Evidence · 證據](../data/definition_scope_20261207.tsv)　[Counts · 統計](../results/definition-scope.json)　[Link analysis · 互相引用](DEFINITIONS.md)

**An exclusion in section 34 need not travel to section 3.** [Cap. 1 s. 3](https://www.elegislation.gov.hk/hk/cap1/s3) lists resolutions among the instruments that can be subsidiary legislation when made under an Ordinance and having legislative effect. [Section 34(6)](https://www.elegislation.gov.hk/hk/cap1/s34) excludes Legislative Council resolutions for **that section**. Lean returns `.excluded` for that exclusion at s. 34(1) under the stated assumptions. At s. 3 the same request returns `.outside`. The status of a particular resolution under s. 3 needs its own evidence.

**第 34 條的豁除有範圍限制。** 第 1 章第 3 條列出的文書種類包括決議，還須符合根據或憑藉條例訂立及具有立法效力等條件。第 34(6) 條就**本條**排除立法會的決議。假設已核實適用條件，程式在第 34(1) 條套用這項豁除會得出 `.excluded`，在第 3 條則得出 `.outside`。後者只表示超出這項豁除的範圍。某決議在第 3 條下的地位仍須另作判斷。

There is a useful limit here. The English XML at s. 3 gives *subsidiary legislation* and *subordinate legislation* two separate English term elements. The Chinese XML puts those English equivalents in a single comma-separated element. The strict keys differ. The broad s. 3 definition is background for this example and stays outside the paired dataset. The narrower s. 34(6) definition has matching keys.

第 3 條的英文 XML 把兩個英文詞頭分開標記，中文 XML 則把兩者合放在一個標記內，以逗號相隔。由於識別碼不同，這項一般定義只供說明，沒有列入配對資料。第 34(6) 條的局部定義則成功配對。

## What was checked · 核對範圍

The **7 December 2026** HKeL snapshot yields **26,718 paired definition records** at 6,051 printed addresses in 1,547 instruments. A record can contain several equivalent or jointly defined terms. The same term can have different definitions at different addresses. This count measures records, without estimating what fraction of all statutory meanings they cover.

2026 年 12 月 7 日的香港電子法例資料中，1,547 份法例的 6,051 個條文位置共有 **26,718 組配對定義紀錄**。一組可含多個詞語，同一詞語也可在不同條文另有定義。數目不能用來推算全部法定涵義的覆蓋率。

| Outcome · 結果 | Pairs · 組數 | Interpretation · 說明 |
|---|---:|---|
| Conditional test · 可作有條件測試 | **17,437** | 9,570 in principal legislation and 7,867 in subsidiary legislation across 1,445 instruments. 涉及 1,445 份法例。 |
| Review opening words · 待查引句 | 2,625 | Unrecognized or compound scope. 未能辨認或範圍複合。 |
| Different scope labels · 範圍標記不同 | 21 | 11 addresses. Some labels may describe the same legal unit. 共 11 個位置，部分稱謂可能指同一單位。 |
| Review location · 待查位置 | 13 | Structural evidence insufficient to identify the relevant unit. 未能確定所指的單位。 |
| Review operator · 待查定義方式 | 5,516 | At least one reading outside the supported grammar. 至少一個文本超出辨認規則。 |
| Different operators · 定義方式標記不同 | 109 | Compare full wording in both languages. 須核對中英文全文。 |
| Review list · 待查列項 | 876 | Includes nested lists and continuations. 包括多層列項及續文。 |
| Different list evidence · 列項證據不同 | 121 | Connector, order of labels or number differs. 連接詞、編號次序或數目有別。 |

All **21,537** paired definition records classed as ready by [Norms](NORMS.md) are retained. Matching names inside a definition’s opening clause and other structured records add 5,181. Of the original 16,211 pairs with matching simple operators, 14,724 pass this scope screen. A further 2,713 pass via other evidence. The new total overlaps earlier work. It must not be added to its baseline.

原有 21,537 組可分析的定義全部保留，另有 5,181 組須處理引句內的詞頭或其他結構。原有 16,211 組定義方式相符的紀錄中，14,724 組通過這一輪審查，另有 2,713 組憑其他證據通過。新舊數字有重疊，不能相加。

## The legal checks · 法律前提

1. **Applicable text · 適用文本**　[Cap. 1 s. 2(1)](https://www.elegislation.gov.hk/hk/cap1/s2) covers Cap. 1 itself, other Ordinances in force whether earlier or later, and instruments under or by virtue of them, subject to contrary intention. Check the dates, powers, savings, actual use, competing definitions and special qualifications. [Section 14](https://www.elegislation.gov.hk/hk/cap1/s14) was repealed by 89 of 1993 s. 6. 第 2(1) 條受相反用意限制。須核實生效日期、權力、保留安排、實際用語、其他定義及特別條件。第 14 條已廢除。
2. **Both languages · 兩種文本**　[Sections 10A](https://www.elegislation.gov.hk/hk/cap1/s10A) and [10B](https://www.elegislation.gov.hk/hk/cap1/s10B) govern Ordinances enacted in both official languages or with an authentic text published under [Cap. 5 s. 4B](https://www.elegislation.gov.hk/hk/cap5/s4B). Both texts are equally authentic with a presumption of equal meaning. If ordinary interpretive rules cannot resolve a difference of meaning, adopt the meaning that best reconciles the texts having regard to the object and purposes. The program stops before that judgment. 在適用範圍內，兩種文本同等真確，推定涵義相同。若通常的釋法規則未能解決涵義分歧，須在顧及條例的目的及作用下採用最能協調兩本的涵義。程式保留問題供人審閱。見[政府答覆](https://www.info.gov.hk/gia/general/202311/01/P2023110100613.htm)。
3. **Which expression · 所用詞句**　[Section 5](https://www.elegislation.gov.hk/hk/cap1/s5) extends a definition to grammatical variations and cognate expressions. A human must identify the term and confirm that relationship. The program does no stemming or translation. 文法變化及同根詞句須獨立核實，不能單憑字形推斷。
4. **Where it applies · 適用位置**　Among candidates, 93 are general s. 3 entries, 12,627 instrument-wide, 1,618 Part, 291 Division, 52 Subdivision, 2,555 section and 201 subsection. A Part, Division or Subdivision needs checked ancestry at the use site. Section tests respect boundaries such as 34 and 34A. [Cap. 10 s. 48](https://www.elegislation.gov.hk/hk/cap10/s48) supplies a Part IV example. 位置須按條文的實際層級核實。第 10 章第 48 條的例子限於第 IV 部。條號相似並不表示屬同一條。
5. **Parent meanings · 主體條例的涵義**　Under [s. 31(1)](https://www.elegislation.gov.hk/hk/cap1/s31), expressions in subsidiary legislation take the meanings in the Ordinance conferring power, subject to s. 2. Here only an instrument-wide definition can take this cross-file route. The [authority screen](AUTHORITY.md) needs matching bilingual evidence, a usable path and independent confirmation of the precise power. No automatic priority applies over a conflicting local definition. 第 31(1) 條關乎授權訂立附屬法例的條例所賦予的涵義。本模型只對整份法例適用的定義開放這條跨檔案路徑，須核實授權條文及當地語境，不能單憑章號相同作決定。

**Example · 例子**　[Cap. 514 s. 2(1)](https://www.elegislation.gov.hk/hk/cap514/s2) defines *Registrar* as the Registrar of Patents. [Cap. 514C s. 3(1)](https://www.elegislation.gov.hk/hk/cap514C/s3) uses this expression. The worked test checks the [s. 149](https://www.elegislation.gov.hk/hk/cap514/s149) power, also identified in [L.N. 90 of 2025](https://www.legco.gov.hk/yr2025/english/subleg/negative/2025ln090-e.pdf#page=10). Omitting confirmation or giving s. 148 leaves the answer unknown. 第 514 章第 2(1) 條把「處長」界定為專利註冊處處長。第 514C 章第 3(1) 條用到這個詞。未確認第 149 條的授權或誤填第 148 條，均未能得出結論。

## Four places to pause · 四處須暫緩判斷

The five paired definitions below are withheld **for every set of inputs** by the Lean theorem `five_holds`. Even identical term keys and operators cannot supply missing agreement on scope. The entries record textual evidence for review. They establish no drafting error, precedence or correction.

以下五組定義即使詞頭及定義方式相符，仍因範圍用語不同而暫緩判斷。Lean 已證明任何輸入都不會解除這項限制。這些資料供核對，並無裁定哪一本有錯、哪一本優先或應如何修訂。

| Provision · 條文 | Headword · 詞頭 | EN opening | 中文引句 |
|---|---|---|---|
| [Cap. 514 s. 159(1)](https://www.elegislation.gov.hk/hk/cap514/s159) | the repealed Ordinance · 已廢除條例 | this Part (Part 19) | 本附表 |
| [Cap. 622 s. 625](https://www.elegislation.gov.hk/hk/cap622/s625) | prescribed · 訂明 | this Division (Part 12, Division 2) | 本部 |
| [Cap. 480 s. 56A(2)](https://www.elegislation.gov.hk/hk/cap480/s56A) | allowance · 津貼, benefit · 福利 | this section | 本條例 |
| [Cap. 653 s. 53(2)](https://www.elegislation.gov.hk/hk/cap653/s53) | specified officer · 指明人員 | this section | 本條例 |

For Cap. 653, compare [the enacted text, 4 of 2025 s. 53(2)](https://www.legco.gov.hk/yr2025/english/ord/2025ord004-e.pdf#page=72). Both lists have (a) and (b) and an alternative connector. The scope question comes first. In the wider set, labels such as *this paragraph* in an Order and 本條 may refer to the same unit. 第 653 章兩本均有兩項供選擇的條件，仍須先處理範圍問題。其餘個案則須考慮法例種類及編排，例如命令中的 *paragraph* 和「條」可能是同一單位。

## From words to a test · 從用語到測試

The Department of Justice [drafting guide, paras. 5.2.6–5.2.12](https://www.doj.gov.hk/en/publications/pdf/drafting_book_2012_e.pdf#page=60) explains why a modern definition may omit an express context proviso, why the two lists can be ordered differently, and why a simple inclusion is open-ended. It is drafting guidance. The model asks about contrary intention and the actual context **even when no proviso is printed**. A further check is required for all 9,591 express context and 243 subject-or-context cases.

律政司的草擬指南解釋了文意限制、兩種文本的排序及「包括」的用法。即使沒有明文寫出限制，程式仍要求核實相反用意及語境。另有 9,591 組明文提及文意，243 組涉及所述事項或文意，均另須確認豁免情況是否適用。

| Wording · 用語 | Pairs · 組數 | Test after confirmation · 經核實後的測試 |
|---|---:|---|
| `means` · 指 | 15,345 | Meeting the full test includes. Failure excludes only if exhaustiveness is confirmed. 只有在確定定義已盡列時，未符合才可排除。 |
| `includes` · 包括 | 1,565 | A match includes. A miss leaves scope open. 未符合仍可有其他途徑。 |
| `includesOnly` · 只包括 | 1 | [Cap. 1023 s. 2](https://www.elegislation.gov.hk/hk/cap1023/s2) restricts *official of the company* by the capacity in which the person acts. A negative result needs confirmed exhaustiveness. 「公司職員」按行事身分設限，須確認已盡列才可排除。 |
| `excludes` · 不包括 | 69 | A match excludes. A miss leaves scope open. 未落入豁除並不等於已包括。 |
| `meansPlus` · 指並包括 | 279 | Check the core or the stated extension. 核對基本定義或擴展項。 |
| `meansExcept`, `includesExcept` · 但不包括 | 153 + 25 | An established exception prevails. Otherwise assess the confirmed core according to its operator. 先處理豁除，再按原定義方式判斷。 |

Of these tests, 2,286 use numbered lists with 6,301 limbs. The final wording suggests conjunction in 846 and alternatives in 1,440. A terminal *and* can also connect classes, each sufficient on its own. Never assume that every limb is required from punctuation alone. Supply `listTest` only after verifying that the proposed operation and common stem match the actual clause. Missing answers remain unknown unless a known failure settles a conjunction or a known success settles an alternative. An incorrect list length is always withheld.

其中 2,286 組含合共 6,301 項列項。846 組末端有並列用語，1,440 組有選擇用語。列舉不同類別也可使用「及」，逐一符合所有類別未必是法律要求。核對引句和各項的實際關係後才可填寫 `listTest`。在必須全部符合的情況，一個已知不符的項目足以否定。在可擇一的情況，一個已知符合的項目即可肯定。列項數目錯誤時必須暫緩判斷。

### Employment Ordinance · 《僱傭條例》

In [Cap. 57 s. 2(1)](https://www.elegislation.gov.hk/hk/cap57/s2), the definition of *tips and service charges* in relation to wages requires money received directly or indirectly by an employee in the course of and in connection with employment. Both the source other than the employer and the employer's recognition as part of wages matter. For *wages*, the remuneration must be monetary or money-expressible and payable for the contractual work. The example checks all eleven statutory exclusion predicates and requires separate review of ss. 2(2) and (3). Recognition is an external fact. Treating these terms as [linked](DEFINITIONS.md) gives no answer by itself.

第 57 章第 2(1) 條中，就工資而言，「小費及服務費」須符合收款、受僱關係、款項來源及僱主承認等條件。「工資」須符合可用金錢表示、按僱傭合約所做或將做的工作而須付給僱員等條件。例子保留 11 項豁除，另須核對第 (2) 及 (3) 款。僱主是否承認屬事實問題，兩個詞語相互提述本身不能決定結果。

For the purposes listed in s. 2(2), the overtime disregard has exceptions for constant overtime pay or a monthly average reaching **20%** of average monthly wages over the applicable common period. The numerical test uses exact amounts on one scale, with a positive denominator. The caller verifies the purpose, dates under ss. 2(2A)–(2B), the preceding 12 months or applicable shorter employment period, and any s. 2(3) deemed-pay adjustment. This is only a test of the exception. It calculates no entitlement. Compare the [Labour Department guide, chapter 3](https://www.labour.gov.hk/eng/public/wcp/ConciseGuide/EO_guide_full.pdf#page=9).

第 (2) 款只涉及所列的計算用途。超時工作薪酬屬固定性質，或其每月平均款額達同期每月平均工資的 **20%**，均可涉及例外。須核對指定日期、之前 12 個月或適用的較短僱傭期間，以及第 (3) 款的當作已付工資安排。程式只測試例外條件，沒有計算應得款額。

## Try it · 試行

The following inputs are hypothetical. `assumeReview` fills the review conditions for demonstration, and `trial` uses the selected term's key. For a separate use site pass its independently confirmed term key to `run`. All ordinary review fields default to missing. The theorem `membership_requires_review` proves that any inclusion or exclusion requires an eligible record, a verified use within scope, no contrary intention and the relevant context checks.

以下為假設輸入。`assumeReview` 只供示範，`trial` 採用所選定義的詞頭識別碼。另查實際用例時，應先獨立核實詞頭再用 `run`。一般審核欄位預設為未知。任何包括或排除結果均須通過適用位置及語境審核。

```lean
import HKLaw.DefinitionScopeData
open HKLaw.DefinitionScope HKLaw.DefinitionScope.Examples HKLaw.DefinitionScope.Snapshot

#eval trial subsidiaryTerm (exampleSite "1" "s34_1") (assumeReview .excludes)
  { core := some true }  -- excluded
#eval trial subsidiaryTerm (exampleSite "1" "s3") (assumeReview .excludes)
  { core := some true }  -- outside
#eval trial tipsTerm (exampleSite "57" "s2_1") (assumeReview .means .every)
  (tips (some true) (some true) none)  -- unknown
#eval trial wagesTerm (exampleSite "57" "s2_1") (assumeReview .meansExcept .anyOne)
  (wages (some true) { specialExpenses := some true })  -- excluded
#eval overtimeException (some true) (some true) (some false) 200 1000  -- some true
#eval trial registrarTerm (exampleSite "514C" "s3_1") registrarReview
  { core := some true }  -- included
#eval run "622" "s625" { chapter := "622", path := "s625", term := "b6ee40dc6176814a6189f02a" }
  (assumeReview .means) { core := some true }  -- some (held differentScope)
```

## Reproduction and limits · 重現及限制

The [extractor](../scripts/definition_scope.py) follows [the hierarchy](../scripts/provisions.py) and the Norms main-body, status, quotation and caution screens. Pairing uses a unique printed path plus the first 24 hex digits of SHA-256 over the two normalized term lists. It compares their actual values within the address during extraction. The term can appear directly inside a definition or in one leading clause. XML position is retained separately in each language. Ordered paragraph labels have a separate 16-hex fingerprint. The TSV contains evidence for checking the projections, without reproducing the full statutory text.

擷取程式沿用主體條文、狀態、引文及警示篩查。配對依據為唯一的印刷條文位置及兩種語文的正規化詞頭清單，另記中英文各自的 XML 位置。詞頭可直接出現在定義內，或位於單一引句。詞頭及按序列出的段號以摘要記錄。表格並無載錄法例全文。

Lean checks the batch lengths and candidate and numbered-list counts, and proves consequences of the supplied observations. Python checks every position against the frozen Norms ledger. Re-extraction needs the dated XML release. No mechanism infers term membership from a name, resolves contested readings, ranks competing definitions or establishes that every observed clause remains operative today. Special definitions outside the recognized markup, ambiguous fields, schedules, and changes after the snapshot need separate research.

Lean 核對每批紀錄、候選及列項定義數目，並驗證給定證據下的推論。Python 逐一對照原有紀錄。重新擷取須有當日 XML。這些檢查不會從名稱推斷成員資格、裁決釋義爭議、排列不同定義的優先次序或保證條文今天仍然有效。未標記的特別定義、含糊欄位、附表及其後修訂仍須另查。

```sh
python3 scripts/definition_scope.py --check
python3 -m unittest discover -s tests -p test_definition_scope.py
lake build HKLaw.DefinitionScopeData
# Optional with the original release · 備有原始資料可另行核對
python3 scripts/definition_scope.py --from .cache/hkel/all/a06088fd2679d2bf48262ac6 --check
```
