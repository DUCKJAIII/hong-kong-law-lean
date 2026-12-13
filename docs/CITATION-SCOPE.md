# Which section does a number refer to? · 條號指的是哪條條文？

[Lean rules · 規則](../HKLaw/CitationScope.lean)　[All groups · 全部組別](../HKLaw/CitationScopeData.lean)　[XML evidence · 文本證據](../data/citation_scope_20261207.tsv)　[Results · 統計](../results/citation-scope.json)　[Original lookups · 原始查找](ADDRESSES.md)

**Section 5(1) really can refer to section 5(1).** In [Cap. 625 s. 5(1)](https://www.elegislation.gov.hk/hk/cap625/s5), both XML files return the very provision from which the search started. But s. 5(3) directs the reader to the text **immediately before 1 December 2025**. Looking up the current address again would go in circles. See [36 of 2025 s. 10, pp. 20–21](https://www.legco.gov.hk/yr2025/english/ord/2025ord036-e.pdf#page=20).

**第 5(1) 條真的可以提述第 5(1) 條。** 第 625 章第 5(1) 條的中英文 XML 都會把讀者帶回同一位置。但第 5(3) 條把「原有第 5(1) 條」界定為**緊接 2025 年 12 月 1 日前**有效的版本。只看現行版本便會原地打轉。

## The statutory starting point · 法例如何處理條號

The model covers all **22,639** groups from the [7 December 2026 same-file search](../data/addresses_20261207.tsv). One group is a chapter, source key and target key. It may represent several occurrences. Each receives a conditional reading. **With no external facts every group returns a request for evidence of application.**

本模型逐一處理 2026 年 12 月 7 日共 **22,639** 組同一檔案內的查找。每組由章號、來源及目標識別碼組成，同組可包括多次提述。各組都可輸入事實測試。**若沒有外來資料，所有組別都先要求核實適用範圍。**

[Cap. 1 s. 2(1)](https://www.elegislation.gov.hk/hk/cap1/s2) covers Cap. 1 itself, other Ordinances in force and instruments made or issued under or by virtue of them, subject to contrary intention in Cap. 1 or the relevant context. Under s. 2(1A), repeating the substance of one provision does not imply exclusion of others. [Section 3](https://www.elegislation.gov.hk/hk/cap1/s3) includes qualifying subsidiary legislation and provisions within the meaning of *Ordinance*. The model uses the more specific s. 31 tests for subsidiary legislation. The counts below identify the test suggested by **form**, before other checks.

第 1 章第 2(1) 條適用於本章、其他現行條例，以及根據或憑藉這些條例訂立或發出的文書，但須留意相反用意。第 2(1A) 條說明，另一條例重述本章某條文的要旨，不代表排除其他條文。第 3 條對「條例」的界定涵蓋符合條件的附屬法例及條文。本模型先按附屬法例的特定規定處理該類材料。下表依**提述形式**選擇須檢驗的條件。

| Authority · 依據 | What must be checked · 須核實的條件 | Groups · 組 |
| --- | --- | ---: |
| [s. 17(2)](https://www.elegislation.gov.hk/hk/cap1/s17) | Numbered or lettered division, without the title or short title of another Ordinance. Look in the same Ordinance. 未與其他條例的名稱或簡稱並提，先查同一條例。 | 16,342 |
| s. 17(3) | Subdivision in a section, without a section number of that or any other Ordinance. Look within this section. 未與本條例或其他條例的任何條號並提，先查同一條。 | 8 |
| [s. 31(2)](https://www.elegislation.gov.hk/hk/cap1/s31) | Provision of subsidiary legislation, without the title or short title of other subsidiary legislation or an Ordinance. Look within this subsidiary legislation. 未與其他附屬法例或任何條例的名稱或簡稱並提，先查同一附屬法例。 | 6,266 |
| s. 31(3) | Subdivision, without the number of another section or provision of that or other subsidiary legislation. Look within the containing provision. 未與該附屬法例或其他附屬法例的其他條號或條文編號並提，先查同一條文。 | 23 |

The two number tests have different wording. A named section such as section 5(2) retains its section form even inside section 5. Only **31 of 59** groups with a shared section prefix have standalone subdivision wording in both languages. [Cap. 106 s. 22B(4)](https://www.elegislation.gov.hk/hk/cap106/s22B) refers to subsection (3)(a). [Cap. 159M r. 8(1A)](https://www.elegislation.gov.hk/hk/cap159M/s8) refers to subrule (1)(a). The remaining 28 spell out a section or equivalent, including two exact self-matches. The authority for *the Ordinance* in s. 31(1) is a separate question. See also the Department of Justice's [ss. 15–18](https://www.doj.gov.hk/en/publications/pdf/drafting_book_2012_e.pdf#page=275) and [s. 31](https://www.doj.gov.hk/en/publications/pdf/drafting_book_2012_e.pdf#page=281) extracts. The dated HKeL editions are the source of the checks.

有 59 組的來源及目標屬同一條。當中只有 **31 組**在兩種文本均只用款號等分部編號，其餘 28 組明列條號或相應編號，包括兩組完全相同的識別碼。即使在第 5 條內寫「第 5(2) 條」，仍屬列明條號。第 31(1) 條對「本條例」的規定另行處理。

**Source type matters.** Catalogue type O contributes 16,186 groups and type S contributes 6,289. The other 164 come from three type I records individually identified as local Ordinances, [A305](https://www.info.gov.hk/gia/general/202403/22/P2024032200642.htm), [A405](https://www.info.gov.hk/gia/general/202006/11/P2020061100793.htm) and [A601](https://www.legco.gov.hk/en/education/understand/timeline.html). Section 3's Legislative Council definition includes the Provisional Legislative Council during its existence. The script rejects an unreviewed type I chapter. Verify any special rules, including [A305 s. 8](https://www.elegislation.gov.hk/hk/A305/s8), in context.

目錄類別 O、S 分別有 16,186 及 6,289 組。另有 164 組來自逐一核實的三項本地條例 A305、A405、A601。第 3 條「立法會」的定義包括臨時立法會存在時的臨時立法會。程式不會把所有類別 I 文件一概當作本地條例。

## Evidence that changes the search · 甚麼證據會改變查找方向

| Example · 例子 | Check and consequence · 核對結果 |
| --- | --- |
| [Cap. 444 s. 3(1), (3)–(4)](https://www.elegislation.gov.hk/hk/cap444/s3) | The second self-match concerns the former university provision immediately before [27 May 2016](https://www.legco.gov.hk/yr15-16/english/ord/ord006-2016-e.pdf#page=2). The law separately continues the body corporate and protects rights, obligations and liabilities. [6 of 2016 s. 7](https://www.legco.gov.hk/yr15-16/english/ord/ord006-2016-e.pdf#page=5). 另一組同號提述須查緊接 2016 年 5 月 27 日前的版本。第 (3) 款另處理法團的延續及權利義務。 |
| [Cap. 109 s. 46AA(6)(a)(i)–(iv)](https://www.elegislation.gov.hk/hk/cap109/s46AA) | The English identifies the [Road Traffic Ordinance](https://www.elegislation.gov.hk/hk/cap374) after the list, the Chinese before it. The four numbers are 44, 71, 72 and 111. The first three happen to have operational local matches. 四個條號均屬第 374 章，英文在清單末端點明，中文在開首點明。 |
| [A305 ss. 122–123](https://www.legco.gov.hk/yr2024/english/ord/2024ord006-e.pdf#page=167) | Part 9 amends other enactments. Section 123 amends **Cap. 1 s. 3**, even though A305 itself has an operational s. 3. The XML search found 169 groups inside amendment formulas or actions, including 68 with operational matches on both sides. 第 123 條修訂的是第 1 章第 3 條。169 組位於修訂指示內，其中 68 組在兩種文本都有運作中的同號條文。 |
| [Cap. 571 s. 307A(2)](https://www.legco.gov.hk/yr11-12/english/ord/ord009-12-e.pdf#page=15) | A statutory note points to s. 307G(2). [Cap. 1 s. 18(2)–(3)](https://www.elegislation.gov.hk/hk/cap1/s18) denies legislative effect to a comparative reference added under s. 18(1), a marginal note or a section heading. An XML note tag alone cannot establish any of these categories. 附註指向第 307G(2) 條。須分辨第 18(1) 條的加註、旁註及條文標題，不能只憑 XML 標記斷定效力。 |
| [Cap. 1117 s. 8(1)](https://www.elegislation.gov.hk/hk/cap1117/s8) | The reference to s. 6(1)(h) uses one of eight target numbers with [documented reuse](RENUMBERING.md) in this search. The former s. 6 became s. 19. The model requires separate confirmation before using the current occupant. No suffix is copied to s. 19. 八組目標涉及已重用條號。舊第 6 條已重編為第 19 條，不能連同款段號一併移用。 |

[Cap. 1 s. 15(1)](https://www.elegislation.gov.hk/hk/cap1/s15) includes amendments from time to time when one Ordinance refers to another. Section 15(2) concerns a reference in another Ordinance to a repealed and re-enacted provision, with or without modification. `reading15` takes separate evidence for each relationship. The model does not infer that relationship from a filename, reuse of a number, or repeal alone. Check special provisions, contrary intention, commencement and [savings](https://www.elegislation.gov.hk/hk/cap1/s23). An explicit instruction to use former text is preserved.

第 15(1) 條關乎一條例提述另一條例時所包括的不時修訂版本。第 15(2) 條則處理在其他條例提述已廢除並重新制定的條文，不論重新制定時有否修改。兩項各須證據。單憑同一檔案、重用條號或廢除紀錄不足以推斷。另須核實特別規定、相反用意、生效及保留安排。

## Two hypothetical runs · 兩組假設

Lean joins every row to its original [AddressData](../HKLaw/AddressData.lean) block. Each block proves its length and its two candidate counts. The generic theorems connect those counts to actual evaluated rows, require confirmation of scope and version and exclude unsupported paths. Python replays the paired XML, checks the original keys and printed hierarchies, and supplies 105 combinations of evidence. Lean takes those observations as inputs.

| Assumptions · 假設 | Conditional local candidates · 有條件的本地候選位置 |
| --- | ---: |
| `{}` No supplied facts · 沒有補充事實 | 0 |
| `basicChecks` Application, no contrary intention, operative text, no disqualifying accompaniment, context and snapshot confirmed · 確認適用、沒有相反用意、屬有效力的文本、無相關並提、文意和版本相符 | 16,077 |
| `allChecks` Also confirm every flagged qualification, occurrence, time issue, note, reused number and printed alternative · 再確認所有提示、各次提述、時間、附註、重用條號及另有印出路徑 | 20,378 |

The last row includes 153 printed alternatives, subject to explicit verification of both editions. No scenario lifts an edition or status hold, repairs a conflicting key, or overrides the specific historical and external directions above. **Legal correctness remains uncounted.** The programme has no complete account of remote qualifiers, later or earlier law, purpose, court decisions or an individual case.

最後一行包括 153 組須另行核實的印出路徑。版本或狀態存疑、識別碼衝突，以及上述已識別的歷史或其他法例提述仍受限制。這些數字只反映假設下的結果，不能當作法律上正確的連結數目。模型沒有全面處理遠處限定語、其他版本、立法目的、判例或個案事實。

```lean
import HKLaw.CitationScopeData
open HKLaw.CitationScope

#eval Snapshot.run "625" "s5_1" "s5_1" allChecks
#eval Snapshot.run "109" "s46AA_6_a_i" "s44" allChecks
#eval Snapshot.run "106" "s22B_4" "s22B_3_a" basicChecks
#eval Snapshot.run "159M" "s8_1A" "s8_1_a" basicChecks
#eval Snapshot.run "1117" "s8_1" "s6_1_h" basicChecks
#eval Snapshot.run "1117" "s8_1" "s6_1_h" allChecks
```

## Replay · 重現

The [projection](../scripts/citation_scope.py) retains occurrence counts in each language. It checks source and target paths, ancestor status, edition marking, printed aliases, note and time cues, surrounding list introductions and continuations. The `frame` flag is broad enough to include a title concerning a different item. A group with several references or unequal multiplicity needs confirmation of all occurrences. The [missing](../results/missing-review.tsv), [inactive](../results/inactive-review.tsv) and [alignment](../results/alignment-review.tsv) reviews supplement the XML flags. The first command verifies the saved evidence. Only the last reopens the raw release.

投影記錄兩種文本各自的出現次數，檢查條文層級、版本標記、印出條號、附註、日期線索及清單前後的文字。`frame` 只表示外圍文字有相關線索，亦可能涉及另一項。多次出現或次數不一時須逐次核實。第一行核對已保存的資料，最後一行才重新讀取原始 XML。

```sh
python3 scripts/citation_scope.py --check
python3 -m unittest discover -s tests -p test_citation_scope.py
lake build HKLaw.CitationScopeData
python3 scripts/citation_scope.py --from .cache/hkel/all/a06088fd2679d2bf48262ac6 --check
```
