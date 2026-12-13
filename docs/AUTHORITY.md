# When both links agree on the wrong destination · 兩種文本的連結都指往另一條文

[Inspect the notice](https://www.elegislation.gov.hk/hk/cap171B) · [Evidence and checksums](../results/authority.json) · [All captions](../data/authority_20261207.tsv) · [Numbered mentions](../data/authority_references_20261207.tsv) · [Lean](../HKLaw/Authority.lean)

The **Fisheries Protection (Specification of Apparatus) Notice** identifies Cap. 171A, regulation 4A in both languages. In each copy of the 25 April 2013 edition, the actual XML destination is `/hk/cap171/s4A`. A broken-link checker would have passed it.

《漁業保護(指明器具)公告》兩種文本都列明授權依據為**第 171A 章第 4A 條**，但在這批 XML 檔案中，兩個連結都少了章號末尾的 A。原目的地確有其條，單靠測試連結能否開啟，或比較兩種文本的連結，均發現不了這個差別。

| Check · 核對 | Observed · 結果 |
| --- | --- |
| [Cap. 171 s. 4A](https://www.elegislation.gov.hk/hk/cap171/s4A) · 2022-07-01 edition | Orders by the Secretary, including designating fisheries protection areas. 局長藉命令指定漁業保護區等。 |
| [Cap. 171A reg. 4A(2)](https://www.elegislation.gov.hk/hk/cap171A/s4A) · 2015-02-06 edition | The Director may specify apparatus by Gazette notice. 署長可藉憲報公告指明器具的種類或類別。 |
| [Legislative Council brief](https://www.legco.gov.hk/yr10-11/english/subleg/brief/45_brf.pdf#page=2) | The 2011 amendment brief independently identifies the regulation and the Director's role. 2011 年修訂的立法會參考資料摘要亦交代授權條文及署長職能。 |

**Proposed publisher check.** Inspect the two `href` attributes in the enabling formula. Try `/hk/cap171A/s4A`. Keep the words, chapter heading and other links untouched. The candidate keeps the destination at regulation level. Subregulation (2) corroborates the choice. Each XML trial deep-copies the parsed document and checks element order, text, tails and every attribute. The copies are discarded. The original archive and the live website are untouched.

**建議覆核。** 請出版者核對兩個授權條文連結，試將目的地改為 `/hk/cap171A/s4A`。第 (2) 款用作佐證，連結仍指向整條規例。兩次試驗都在記憶體副本進行，逐一比較元素次序、文字及所有屬性，只有指定的連結改變。這是同一位置的兩個 XML 屬性，另有[三宗各涉及一個屬性的試驗](LINKS.md)。這些試驗不涉及更改法例或判斷公告效力。

## Which Ordinance? · 「本條例」指哪一章？

[Cap. 1 s. 31](https://www.elegislation.gov.hk/hk/cap1/s31) distinguishes a reference to the empowering Ordinance from a bare internal number. [Section 2](https://www.elegislation.gov.hk/hk/cap1/s2) and contrary intention matter. See also the [Department of Justice drafting guide, p. 275](https://www.doj.gov.hk/en/publications/pdf/drafting_book_2012_e.pdf#page=281). The power relied on and the provision mentioned in the rule can differ.

- [Cap. 1007A by-law 4](https://www.elegislation.gov.hk/hk/cap1007A/s4) refers to a notice under section 2 of the Ordinance. Its enabling caption identifies [Cap. 1007 s. 4](https://www.elegislation.gov.hk/hk/cap1007/s4). Once the relevant assumptions are supplied, the model returns [Cap. 1007 s. 2](https://www.elegislation.gov.hk/hk/cap1007/s2). It preserves the number 2.
- [Cap. 151C](https://www.elegislation.gov.hk/hk/cap151C) gives 26N(3) and links to 26N. The text supplies the last step. The [Adoption Rules](https://www.elegislation.gov.hk/hk/cap290A) invoke more than one authority, so the single-parent shortcut stops.
- [Cap. 514C s. 62(1)](https://www.elegislation.gov.hk/hk/cap514C/s62) identifies 113(1)(b). The Chinese XML for [Cap. 514 s. 113](https://www.elegislation.gov.hk/hk/cap514/s113) reuses `s113_1_b` at (1)(b) and (1A)(b). The latter is about the specification. The former concerns filing. The reading requires an extra identifier check.

第 1 章第 31(1) 條將「本條例」連繫到授權制定該附屬法例的條例。第 (2)、(3) 款另處理只列編號的提述，並須顧及第 2 條和相反用意。第 1007A 章第 4 條是一例。授權條文為第 1007 章第 4 條，文內提述卻指向該章第 2 條。第 514C 章則示範為何即使已確定母條例，仍須核對第 113(1)(b) 條與第 113(1A)(b) 條的印刷編號。

## A counterexample with a star · 星號反例

The bare-number parser did not recognise `*(17)` in [Cap. 59 s. 6BA](https://www.elegislation.gov.hk/hk/cap59/s6BA). Both editions have subsection (17), the numeric value 17 and a matching note naming [Cap. 59AH](https://www.elegislation.gov.hk/hk/cap59AH). The notice appoints 1 May 2001 for (5), (7) and (8). Its bracketed date is 9 March 2001. The separate test `starred` checks the sign, path, note, date and reciprocal text. A failed number match says nothing by itself about repeal.

第 59 章第 6BA(17) 條的編號前有星號。程式未能直接配對，回看兩種文本卻都找到該款、數值 17 及相應附註。第 59AH 章方括號內的日期是 2001 年 3 月 9 日，為第 (5)、(7)、(8) 款指定的日期則是 **2001 年 5 月 1 日**。若把所有星號都刪去，便會丟失查註記的線索。

## Audit boundary · 檢查範圍

The scan covers 2,272 subsidiary entries on the [7 December 2026 lists](https://data.gov.hk/en-data/dataset/hk-doj-hkel-list-of-legislation-current). Each receives one route. Only an explicitly tagged `empoweringSection` with one simple direct reference in each language can pass. A missing role tag can hide a perfectly legible caption. For example the Chinese formula of Cap. 622B lacks that role while both editions display two authorities.

| First applicable route · 首個適用分類 | Count |
| --- | ---: |
| Source needs review · 須核對來源狀態 | 706 |
| Neither text has a tagged caption · 兩邊均無指定標記 | 469 |
| Complex, one-sided or unsupported caption · 複合、單邊或格式未涵蓋 | 146 |
| No usable link · 連結須覆核 | 3 |
| Link conflicts with label · 文字與連結不符 | 1 |
| Authority needs review · 授權關係待核 | 1 |
| Main target needs review · 授權條文待核 | 152 |
| Caption, link and principal section align · 文字、連結與母條例條號一致 | 794 |

Of the 794, 793 also have unique matching printed paths and structural identifiers through every level. The remaining record is the star example. There are **1,368** unique paired blocks across 450 chapters in the narrower syntax for a section *of the Ordinance*. **810** have chapter candidates in 245 chapters, 425 with a child path. In 791 the complete paths and identifiers agree. In 19 the printed paths agree but at least one structural identifier differs or is reused. **558** are held. These are counts of text locations. A candidate does not establish that a power was validly exercised.

在 1,368 個符合句式的雙語位置中，810 個可提出母條例候選，558 個留待查證。候選中有 425 個列到款、段等層級。791 個的印刷編號及識別碼逐層一致，另 19 個只能按印刷編號配對。Lean 仍要求查證實際授權、版本、適用性、用語及完整目標，沒有證據便不作結論。

## Reproduce · 重現

```sh
python3 scripts/authority.py --check
python3 -m unittest discover -s tests -p test_authority.py
lake build HKLaw.AuthorityExamples
python3 scripts/authority.py --from .cache/hkel/all/a06088fd2679d2bf48262ac6 --check
```

The offline check joins the [structural paths](PROVISIONS.md) and [printed numbers](NORMS.md) with the saved evidence. The archive command also reads the [release XML](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-current), verifies the ten listed source and target files for the two specific controls, reruns both notice trials and extracts the tables again. [Python](../scripts/authority.py) supplies XML evidence. [Lean](../HKLaw/AuthorityData.lean) checks the recorded decisions in 29 batches. The [examples](../HKLaw/AuthorityExamples.lean) include missing evidence, a conflicting link and a repeated edit.

```lean
import HKLaw.AuthorityExamples
open HKLaw.Authority HKLaw.Authority.Examples

#eval suggest bylaw appointment
#eval resolve bylaw appointment {}
#eval resolve bylaw appointment assumed
#print axioms HKLaw.Authority.resolves_iff
```
