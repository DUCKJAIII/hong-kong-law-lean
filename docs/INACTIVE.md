# When a citation points to an inactive provision · 引用已失效或未實施條文

[Lean model · 程式及證明](../HKLaw/Inactive.lean)　[60 reviewed pairs · 60 組核查結果](../results/inactive-review.tsv)　[How the scanner works · 掃描程序](../scripts/scan.py)　[Replacement and savings examples · 取代及保留條文](REARRANGED.md)

**Two references deserve priority review.** The English and Chinese texts of [Cap. 132 s. 105B(1)](https://www.elegislation.gov.hk/hk/cap132/s105B) and [Cap. 347 s. 31(7)](https://www.elegislation.gov.hk/hk/cap347/s31) each refer to a local section whose current entry records its repeal. Each reference appears to qualify a substantive rule. Neither passage expressly invokes the former text. This is a reason to check the legislative history. The review establishes no drafting error or legal outcome.

**兩組提述值得優先覆核。** [第 132 章第 105B(1) 條](https://www.elegislation.gov.hk/hk/cap132!zh-Hant-HK)及[第 347 章第 31(7) 條](https://www.elegislation.gov.hk/hk/cap347!zh-Hant-HK)的中英文文本，都在實質規定中提述同章已標明廢除的條文，亦未明言採用舊文本。這足以提出立法沿革方面的疑問，尚不足以認定草擬錯誤或裁定法律效力。

## What was counted · 如何計算

The **7 December 2026** HKeL release `a06088fd2679d2bf48262ac6` yielded **60** distinct `local_inactive` groups in **21** chapters and **63** matched occurrences. Each group is a chapter, source location and proposed local destination shared by both languages. The scan found the destination in both files. Its recorded or inherited status differed from `operational`, or the attribute was absent.

本次核查涵蓋 2026 年 12 月 7 日電子版香港法例資料中的 **21 章、60 組、63 次**配對。每組按章號、提述位置及兩種文本共同指向的推定章內目標計算。兩份檔案均有該目標。目標本身或上層條文的狀態有別於 `operational`，或沒有狀態屬性。

| Decision · 核查分類 | Groups · 組 | Matches · 次 | What the review found · 所見 |
| --- | ---: | ---: | --- |
| `stale_candidate` | 2 | 2 | Apparently current text refers to a repeal marker · 現行文字提述已廢除的條文，宜覆核 |
| `express_saving` | 5 | 7 | Express historical test or saving · 明文回溯或保留舊法 |
| `external_context` | 2 | 2 | The surrounding text identifies another instrument · 上下文指向另一法例 |
| `conditional_suspension` | 1 | 1 | Suspension with an exception and savings · 暫停實施，另有例外和保留條文 |
| `partial_target` | 18 | 18 | The target’s status is more specific than its section tag · 目標條文只有部分未實施 |
| `staged_source` | 8 | 9 | A commencement exclusion covers the referring words too · 提述文字本身亦涉及分階段實施 |
| `staged_link` | 22 | 22 | Commencement, definition or consequence depends on a deferred provision · 生效、釋義或後果繫於未實施條文 |
| `spent_omission` | 1 | 1 | Omitted as spent, in a transitional context · 過渡條文提述已失時效而略去的條文 |
| `missing_status` | 1 | 1 | Text present, status attribute absent · 有文本而無狀態屬性 |

These are mutually exclusive **review decisions**. The original statuses were 49 pending, 8 repealed, 1 suspended, 1 omitted and 1 missing. The [table](../results/inactive-review.tsv) preserves those values in `comparison`. It records the XML version date, the two catalogue URLs, a pinpoint and a supporting link for every group. The version date alone cannot establish commencement.

每組只有一項**核查分類**。原始狀態為尚未實施 49 組、已廢除 8 組、暫停實施 1 組、略去 1 組及欠缺狀態 1 組，保留在 `comparison` 欄。表內另列文本版本日期、中英文目錄連結、條文出處及佐證。單憑版本日期無法確定生效日期。

## Two priority checks · 兩項優先覆核

### Cap. 132 · Management of stadia · 體育場的管理

- [Section 105B(1)](https://www.elegislation.gov.hk/hk/cap132/s105B) opens with “Subject to section 105F” / 「除第105F條另有規定外」. [Section 105F](https://www.elegislation.gov.hk/hk/cap132/s105F) records repeal by [78 of 1999 s. 7](https://www.elegislation.gov.hk/hk/1999/78). The [1999 Bill, Sch. 3 item 44](https://www.legco.gov.hk/yr98-99/english/bills/c059_e01.htm) identifies the former directors’ functions as the subject. The Bill supplies historical context. The repeal evidence comes from the enacted law and the consolidated entry.
- The [reorganization Ordinance, Cap. 552](https://www.elegislation.gov.hk/hk/cap552), commenced on 1 January 2000. See ss. 7(4), 8 and 13. Section 8(2)(j) addresses earlier references in documents, forms or instruments and points to a corresponding enactment **if any**, subject to the opening words of s. 8(2). Whether that provision applies to this wording and what corresponds to s. 105F remain open. [Cap. 132 s. 3 and the Third Schedule](https://www.elegislation.gov.hk/hk/cap132) separately identify the Director of Leisure and Cultural Services for s. 105B, subject to substitution under s. 3(2). This identifies an officeholder without resolving the qualification.

第 105B(1) 條仍受第 105F 條所限。後者的廢除紀錄指向 1999 年第 78 號條例第 7 條。[第 552 章](https://www.elegislation.gov.hk/hk/cap552!zh-Hant-HK)於 2000 年 1 月 1 日生效。第 8(2)(j) 條就生效前在文件、表格、格式或文書中作出的某些提述，指向相應的成文法則（如有的話），並受第 8(2) 條開首文字所限。這項安排能否涵蓋本處提述、是否有相應條文，仍須查證。第 132 章第 3 條及附表 3 列明主管當局，並容許另行指定人選。這並未解答原有限制現如何適用。

### Cap. 347 · Knowledge in negligence actions · 疏忽訴訟中的知悉

- [Section 31(7)](https://www.elegislation.gov.hk/hk/cap347/s31) refers to s. 33 **twice in each language**, in the opening words and after paragraph (b). The [s. 33 entry](https://www.elegislation.gov.hk/hk/cap347/s33) records repeal by [67 of 1976 s. 5](https://www.elegislation.gov.hk/hk/1976/67). The [1976 second reading, p. 68](https://www.legco.gov.hk/yr76-77/english/lc_sitg/hansard/h761013.pdf#page=39) describes replacing ss. 27–33. The source note attributes the later s. 31 to [31 of 1991 s. 13](https://www.elegislation.gov.hk/hk/1991/31). The order of events makes this a particularly useful check.
- Under [s. 38A(2)–(3)](https://www.elegislation.gov.hk/hk/cap347/s38A), ss. 22A, 31 and 32 do not reopen claims barred before 1 July 1991 or affect actions already commenced before then. Subject to those qualifications, the provisions reach causes accruing on either side of that date. This supplies no replacement s. 33. The review makes no proposed substitution and draws no conclusion on a limitation period.

第 31(7) 條的開首及 (b) 段後的文字，中英文均各有一次第 33 條的提述。第 33 條的紀錄顯示它早於 1976 年已被廢除，而第 31 條於 1991 年增補。第 38A(2) 及 (3) 條處理第 22A、31、32 條的過渡安排，保留 1991 年 7 月 1 日前已受時效禁制或已展開的訴訟的原有處境。該條沒有提供替代第 33 條的條文。本核查不推定應改引哪一條，亦不計算個案時限。

For both cases, check [Cap. 1 ss. 2, 15(2), 17(2) and 23](https://www.elegislation.gov.hk/hk/cap1). Context can displace the ordinary local reading. Repeal and re-enactment, and preservation of prior effects or accrued rights, each have their own conditions. No corresponding re-enactment was established here.

兩例均須考慮[第 1 章第 2、15(2)、17(2) 及 23 條](https://www.elegislation.gov.hk/hk/cap1!zh-Hant-HK)。文意可影響章內提述的理解。廢除後重新制定、保留先前效力及既有權利各有條件。本次核查未能確定有相應的重新制定條文。

## Why other repeal matches survive review · 其餘廢除提述的用途

| Provision · 條文 | Reason to keep the historical reference · 保留舊條文提述的原因 |
| --- | --- |
| [133 s. 23(2)–(3), (5)](https://www.legco.gov.hk/yr12-13/english/ord/ord014-13-e.pdf#page=25) | Immediately before 27 January 2014, an existing appeal right and an already pending appeal under former s. 16 take separate routes into s. 16A. 生效前已有的上訴權與仍待裁決的上訴，分別轉入第 16A 條。 |
| [155 s. 151(3)(d), (6)](https://www.elegislation.gov.hk/hk/cap155/s151) | The approval test concerns s. 148A as applied immediately before 1 April 1993. Its [2018 repeal](https://www.legco.gov.hk/yr17-18/english/ord/2018ord006-e.pdf#page=30) came later. 須查的是緊接 1993 年 4 月 1 日前的批准。 |
| [514 s. 9B(6)–(8)](https://www.elegislation.gov.hk/hk/cap514/s9B) | A pre-existing patent and validity proceedings begun **before** [19 December 2019](https://www.ipd.gov.hk/en/archive/patents/new-patent-system/index.html) trigger former s. 94. Subsection (7) covers proceedings begun on or after that date. 既有專利的有效性法律程序何時展開，決定適用哪一款。 |
| [548K s. 5](https://www.elegislation.gov.hk/hk/cap548K/s5) | Former s. 3 applied to qualifying insurance in force immediately before 1 September 2016, ending at the earliest of expiry, one year or a specified disqualifying change. [Marine Department, para. 3](https://www.mardep.gov.hk/filemanager/en/share/pub-services/pdf/ctpri.pdf#page=2). 合資格保單有過渡期，最長一年，另有提早終止條件。 |
| [155M r. 28(2)(a)–(b)](https://www.legco.gov.hk/yr16-17/english/subleg/negative/2016ln195-e.pdf#page=53) | The wording “that section 63” / 「該第63條」 in (b) looks back to (a), which identifies [Cap. 155 s. 63](https://www.elegislation.gov.hk/hk/cap155/s63). 第 (a) 段已把第 (b) 段的提述指向主體條例。 |

## How broad status labels mislead · 為何須細看狀態標記

**Read the target at the right level.** Eleven groups refer to [Cap. 549 s. 90](https://www.elegislation.gov.hk/hk/cap549/s90). Its pending note singles out **(8)**. Five groups specifically refer to **(7)**, where the application period matters. The [LegCo annex, item 15(a)](https://www.legco.gov.hk/yr07-08/english/panels/ajls/papers/aj0225cb2-2396-1-e.pdf#page=26) records its end on **30 December 2000**. Also check the limits in [s. 158’s commencement notes](https://www.elegislation.gov.hk/hk/cap549/s158). Seven more groups concern [Cap. 622 s. 27](https://www.elegislation.gov.hk/hk/cap622/s27). Its note and the [commencement notice, para. (b)(i)](https://www.legco.gov.hk/yr13-14/english/subleg/brief/161-163_brf.pdf#page=35) single out (3)–(6) in relation to directors or reserve directors. The recordkeeping duty in (1) falls outside that exception.

**查清目標條款的層次。** 11 組涉及第 549 章第 90 條，未實施附註只點明第 (8) 款。其中 5 組明指第 (7) 款，須另查申請期已於 2000 年 12 月 30 日屆滿及第 158 條的生效限制。另 7 組涉及第 622 章第 27 條。其附註指向第 (3) 至 (6) 款中關乎董事或備任董事的部分。第 (1) 款的備存紀錄責任在例外範圍以外。

In `status549_s90`, omitting `day` gives the 7 December 2026 snapshot result for subsections (5) and (7). A historical query requires an explicit date and, for subsection (7), whether the person was practising immediately before 16 August 2000. Leave the query unresolved if the required historical facts are missing.

`status549_s90` 省略 `day` 時，第 (5) 及 (7) 款會採用 2026 年 12 月 7 日快照的結果。查核過往情況須提供具體日期，第 (7) 款另須確定當事人是否於緊接 2000 年 8 月 16 日前執業。所需歷史事實未明時，應保留待查。

**Read the source too.** An operational parent can contain deferred text. See [374Z s. 1(2)](https://www.legco.gov.hk/yr20-21/english/subleg/negative/2021ln216-e.pdf#page=3), the marked definitions in [571 s. 101A](https://www.elegislation.gov.hk/hk/cap571/s101A) and the four referring limbs excluded by [L.N. 197 of 2015 (b), (g) and (i)](https://www.legco.gov.hk/yr15-16/english/subleg/negative/ln197-2015-e.pdf#page=1) for Cap. 625. In [Cap. 633 Part 13 Division 26](https://www.elegislation.gov.hk/hk/cap633), the heading identifies the instrument amended by s. 188. The receiving [Cap. 549F s. 12(i)](https://www.elegislation.gov.hk/hk/cap549F/s12) cites 34 of 2018 s. 188 in its own history.

**也要查提述所在的文字。** 已實施的條文可以包含尚未實施的段落。例子有第 374Z 章、第 571 章第 101A 條的部分定義，以及第 625 章的四處提述。另見第 633 章第 13 部第 26 分部的標題，已說明第 188 條所修訂的是第 549F 章。後者第 12(i) 條的沿革亦列明該次修訂。

**Check the trigger.** A deferred target can supply the event that ends an interim rule, as in [374Z s. 3(6)](https://www.elegislation.gov.hk/hk/cap374Z/s3). It may be a prerequisite for a notice or receipt, as in [466 Part V](https://www.legco.gov.hk/yr07-08/english/panels/ajls/papers/aj0225cb2-2396-1-e.pdf#page=12) and [628 Part 8](https://www.legco.gov.hk/yr16-17/english/subleg/brief/2017ln076_077_brf.pdf#page=9). [646 s. 1](https://www.elegislation.gov.hk/hk/cap646/s1) and [660 s. 1](https://www.elegislation.gov.hk/hk/cap660/s1) start definitions separately from later powers. Ten groups in [658 ss. 28, 29 and 34](https://www.elegislation.gov.hk/hk/cap658) anticipate s. 8. Under s. 1(3)–(4), Part 2 is scheduled for [1 March 2027](https://www.bhu.gov.hk/eng/regulatory-regime/ordinance/) subject to postponement by Gazette notice.

**查明觸發條件。** 未實施條文的生效可令過渡規則失效，也可成為發出通知或收款的前提。第 646 及 660 章的釋義與有關權力分階段實施。第 658 章有 10 組涉及第 8 條。按第 1(3) 及 (4) 條，第 2 部定於 2027 年 3 月 1 日實施，可藉憲報公告押後。

**Distinguish three other states.** [372 s. 40](https://www.elegislation.gov.hk/hk/cap372/s40) suspends Part IV during the Concession Period, subject to the franchise exception in (2) and the savings in (3). [571N s. 60(3)](https://www.elegislation.gov.hk/hk/cap571N/s60) is transitional and s. 1 was omitted as spent. For [575 s. 8A](https://www.elegislation.gov.hk/hk/cap575/s8A), both XML texts have a start date but lack a status attribute. [14 of 2018 ss. 5 and 8](https://www.legco.gov.hk/yr17-18/english/ord/2018ord014-e.pdf#page=10) and the [Customs commencement circular](https://eservices.customs.gov.hk/MSOS/downloadFile?id=158951#page=1) support commencement on 31 May 2018.

**另外三種情況須分辨。** 第 372 章第 40 條的暫停實施有例外及保留安排。第 571N 章第 60(3) 條是過渡條文，所引第 1 條已失時效而略去。第 575 章第 8A 條兩份 XML 均欠缺狀態屬性，但另有生效日期及政府文件佐證。

## Rechecking the evidence · 重查依據

Filter `analysis/findings.tsv` for `local_inactive` in this release and join on `chapter`, `where`, `observed` and `comparison`. The `matched` field comes from `analysis/addresses.json`. The reviewer checked each English and Traditional Chinese ZIP member against the SHA-256 in `complete/audit.json`, then inspected the source, target, headings, surrounding words and editorial notes. The links open HKeL chapter pages which may later change. Select the recorded version when checking the text. The review covers these pairs only.

The scanner counts markup. In 548K s. 5(1), both language labels inside the definition and its operative words give **three** matched references. In 347 s. 31(7), the English verb “act” triggered [the scanner’s external-instrument filter](../scripts/scan.py) in the continuation after paragraph (b), leaving **one** matched pair despite two printed references per language.

按上述四個欄位對照本次資料的 `analysis/findings.tsv`，配對次數則取自 `analysis/addresses.json`。核查時逐一比對壓縮檔內中英文 XML 與 `complete/audit.json` 的 SHA-256 值，並查閱提述、目標、標題、上下文及附註。網站連結可能更新，重查時須選用表內版本。掃描次數受標記及篩選影響。第 548K 章的雙語定義產生三次配對。第 347 章中英文各有兩處提述，但英文動詞「act」觸發外部法例篩選，故只保留一次配對。
