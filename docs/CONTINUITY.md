# Can a repealed provision still matter? · 條文廢除後，舊提述還有效嗎？

**Yes, in defined circumstances.** On 3 March 2014 a tax provision changed its reference from old Companies Ordinance s. 291AA to new s. 750. For a company that had already applied under old s. 291AA(1), the old section could still govern deregistration and dissolution. The two questions concern different legal acts.

**可以，視乎適用的條文和事實。** 2014 年 3 月 3 日，《稅務條例》一項提述由舊《公司條例》第 291AA 條改為新例第 750 條。若公司早已根據舊第 291AA(1) 條提出申請，該公司的撤銷註冊及解散仍可適用舊條文。兩項規定各有適用範圍。

[Eight records · 八個例子](../data/continuity.json) · [Python checker · 核對程式](../scripts/continuity.py) · [Lean rules · 形式化規則](../HKLaw/Continuity.lean) · [Tests · 測試](../tests/test_continuity.py)

## Same number, different result · 同一條號，兩種結果

Run from the repository root with Python 3.10 or later. The application date below is hypothetical. The legislation and the changes in wording are real.

在專案根目錄使用 Python 3.10 或以上版本執行。下例的申請日期是假設，所列法例及修訂均有文本可查。

```sh
python3 scripts/continuity.py tax --as-of 2014-03-03
python3 scripts/continuity.py deregistration --as-of 2014-03-03 --event 2014-03-02
```

| Case · 例子 | Result · 結果 | Why · 理由 |
| --- | --- | --- |
| `tax` | `amendment_recorded` → Cap. 622 s. 750 | Cap. 112 s. 88B heading and subsection (1) changed together. 《稅務條例》第 88B 條的標題和第 (1) 款一併修改。[Sch. 10 s. 95](https://www.cr.gov.hk/en/companies_ordinance/docs/schedule10-e.pdf#page=58) · [中文](https://www.cr.gov.hk/tc/companies_ordinance/docs/schedule10-c.pdf#page=58) |
| `deregistration` | `specific_saving` → Cap. 32 s. 291AA | Filing under old s. 291AA(1) before commencement preserves the immediately preceding text for this purpose. 生效日前已按舊例提出申請，撤銷註冊及解散仍適用緊接廢除前的條文。[Sch. 11 s. 129(5)](https://www.cr.gov.hk/en/companies_ordinance/docs/schedule11-e.pdf#page=64) · [中文](https://www.cr.gov.hk/tc/companies_ordinance/docs/schedule11-c.pdf#page=64) |

The old application's filing date controls this saving. There is no separate pending-status test here. An application on 3 March itself falls outside this particular saving. The checker returns `review_required` and leaves the alternative route open.

這項保留安排取決於提出申請的日期，無須另證申請仍待決。若於 3 月 3 日當天才提出申請，這項保留條文並不適用，程式會提示另查適用規定。

## A genuine stale reference · 確曾出現的過時提述

The [LegCo brief, paragraph 10](https://www.legco.gov.hk/yr07-08/english/bills/brief/b27_brf.pdf#page=3) records that references to the former District Court rules remained after repeal. On [11 July 2008](https://www.legco.gov.hk/yr07-08/english/ord/ord025-08-e.pdf#page=4), [Ordinance 25 of 2008, s. 14](https://www.legco.gov.hk/yr07-08/english/ord/ord025-08-e.pdf#page=8) changed the disciplinary costs reference in the Architects Registration Ordinance, Cap. 408 s. 24(3)(b), from the First Schedule to Cap. 336B to **Cap. 336H, Order 62, Schedule 1, Part I**. Determining the effect of an earlier costs order requires further evidence.

立法會文件指出，舊區域法院規則廢除後，其他法例仍有提及。2008 年 7 月 11 日，《建築師註冊條例》第 24(3)(b) 條關於紀律研訊訟費的提述，由第 336B 章附表 1 改為**第 336H 章第 62 號命令附表 1 第 I 部**。單憑這次修訂，無法判斷較早作出的訟費命令有何效力。

```sh
python3 scripts/continuity.py architects --as-of 2008-07-10
python3 scripts/continuity.py architects --as-of 2008-07-11
```

The first gives `consult_historical_text`, the second `amendment_recorded`. Even adjacent amendments differ. [Section 13](https://www.legco.gov.hk/yr07-08/english/ord/ord025-08-e.pdf#page=7) changed a reference in Cap. 390B r. 9 expressly fixed to the rules of 1 July 1987. That example is outside the checker.

前者提示查閱歷史版本，後者記錄已作修訂。同一修訂條例第 13 條另處理第 390B 章第 9 條原來明指 1987 年 7 月 1 日版本的提述。這個對照例子並未編入程式。

## How to read the 2014 examples · 如何查閱 2014 年的例子

The [commencement notice, Annex C](https://www.legco.gov.hk/yr13-14/english/subleg/brief/161-163_brf.pdf#page=35) sets **3 March 2014** for the provisions used here, with exceptions elsewhere. Old and new refer to the former Companies Ordinance (Cap. 32) and the Companies Ordinance (Cap. 622). [Cap. 32 continues under a different title](https://www.cr.gov.hk/en/companies_ordinance/docs/NewCO-Pamphlet-e.pdf#page=1).

以下例子涉及的條文均於 **2014 年 3 月 3 日**生效。舊例指當年的第 32 章《公司條例》，新例指第 622 章《公司條例》。部分條文另有生效安排，第 32 章亦已改名並保留部分內容。

### 1. When was notice given? · 何時發出會議通知？

For `notice`, enter the **date notice was given**, even if the meeting took place much later. A pre-commencement notice preserves old s. 114 under [Sch. 11 s. 102(1)](https://www.cr.gov.hk/en/companies_ordinance/docs/schedule11-e.pdf#page=50). The [Registry’s destination table, p. 13](https://www.cr.gov.hk/en/companies_ordinance/docs/reference-table_02-e.pdf#page=13) points to s. 571. The checker requires three additional findings before suggesting that correspondence.

`notice` 須輸入**發出通知的日期**。即使會議在新例生效後才舉行，若通知已於生效日前發出，[附表 11 第 102(1) 條](https://www.cr.gov.hk/tc/companies_ordinance/docs/schedule11-c.pdf#page=50)仍保留舊第 114 條的適用。對照表列出新第 571 條。程式須取得下述三項判斷，才會建議採用相應條文。

```sh
python3 scripts/continuity.py notice --as-of 2014-03-20 --event 2014-03-02
python3 scripts/continuity.py notice --as-of 2014-03-20 --event 2014-03-03
python3 scripts/continuity.py notice --as-of 2014-03-20 --event 2014-03-03 --reenacted --context --temporal-fit
```

In order, the results are `specific_saving`, `review_required` and `corresponding_provision`. The last command **assumes** the reviewer has verified re-enactment, a permissive context and the fit of the time, circumstances and purpose under [ss. 920–921](https://www.cr.gov.hk/en/companies_ordinance/docs/full-e.pdf#page=933). The checker cannot establish these facts from a section number.

結果依次為保留舊條文、須再核實、建議相應條文。最後一行**假設**核對者已根據[第 920 至 921 條](https://www.cr.gov.hk/tc/companies_ordinance/docs/full-c.pdf#page=933)確認三點，即舊條文已廢除及再制定、文意許可，以及時間、情況和目的均吻合。條號本身不足以證明這些條件。

### 2. Which annual general meeting? · 哪一次周年成員大會？

The table lists ss. 576, 610 and 612 for old s. 111. Under [Sch. 11 ss. 78(1)](https://www.cr.gov.hk/en/companies_ordinance/docs/schedule11-e.pdf#page=41) and [107(2)–(3)](https://www.cr.gov.hk/en/companies_ordinance/docs/schedule11-e.pdf#page=51), consider a financial year starting before 3 March and ending on or after that date. Assume old s. 122 requires the accounts or balance sheet to be laid at an AGM.

舊第 111 條在對照表有三個對應條號，分別為 576、610 及 612。假設財政年度在 3 月 3 日前開始、於當日或之後終結，而公司依[附表 11 第 78(1) 條](https://www.cr.gov.hk/tc/companies_ordinance/docs/schedule11-c.pdf#page=41)及舊第 122 條須在周年成員大會上提交帳目或資產負債表。按[附表 11 第 107(2) 及 (3) 條](https://www.cr.gov.hk/tc/companies_ordinance/docs/schedule11-c.pdf#page=51)，會議所屬的次序影響適用條文。

| Input for `agm` · 輸入 | Output and scope · 結果及範圍 |
| --- | --- |
| No meeting class · 未指明 | `multiple_candidates` keeps all three leads. 保留三個待查條號。 |
| `--meeting accounts78` | `specific_saving_with_modification` preserves old s. 111(1), (5) and (6) at that meeting, adapting (6)(a) for written resolutions. 提交該等帳目的大會沿用舊條文的指定各款，第 (6)(a) 款按書面決議的規定作出修改。 |
| `--meeting subsequent` | `specified_successor` points to s. 610 for subsequent AGMs in this sequence. 就這一系列其後的周年成員大會而言，適用新第 610 條。 |

Check [s. 107(4)–(5)](https://www.cr.gov.hk/en/companies_ordinance/docs/schedule11-e.pdf#page=52) separately for earlier applications under s. 111(2) or certain breaches. The two meeting classes cover only s. 107(2)–(3).

如曾根據舊第 111(2) 條提出申請，或涉及違反規定的情況，另查第 107(4) 及 (5) 條。程式所列兩類會議只涵蓋第 107(2) 及 (3) 條。

### 3. Was registration still pending? · 註冊申請是否仍待決？

For a non-Hong Kong company’s old s. 333(1) application, `--pending` means pending **immediately before commencement**. Under [Sch. 11 s. 132](https://www.cr.gov.hk/en/companies_ordinance/docs/schedule11-e.pdf#page=65), each row then returns `express_redirect`. The two former fee paragraphs survive with the indicated references.

非香港公司根據舊第 333(1) 條提出申請，須在**緊接生效日期前仍待決**，方可選用 `--pending`。[附表 11 第 132 條](https://www.cr.gov.hk/tc/companies_ordinance/docs/schedule11-c.pdf#page=65)明訂下列轉指方式。舊附表的兩個收費段落繼續適用，當中的提述則按指明條文理解。

| Case · 例子 | Where · 所在 | Cap. 32 | Cap. 622 |
| --- | --- | --- | --- |
| `registration` | Application itself · 申請本身 | s. 333(1) | s. 776(2) |
| `certificateFee` | Eighth Schedule, Part III · 舊附表 8 第 III 部 (a) | s. 333AA(2)(c) | s. 777(4)(a) |
| `registrationFee` | Eighth Schedule, Part III · 舊附表 8 第 III 部 (aa) | s. 333 | s. 776 |

```sh
python3 scripts/continuity.py certificateFee --as-of 2014-03-03 --pending
python3 scripts/continuity.py certificateFee --as-of 2014-03-03 --event 2014-02-28
```

The second returns `review_required`. An earlier filing alone cannot establish that it remained pending. Omit unknown flags and use `--no-pending` for a verified negative. A filing on or after commencement conflicts with `--pending`.

第二個例子須再核實。單憑較早的申請日期，無法得知申請是否仍待決。未核實時省略選項，確知當時已無待決申請才使用 `--no-pending`。若申請日期是在生效當日或之後，便與 `--pending` 矛盾。

## Limits of the check · 核對範圍

- [Cap. 1](https://www.elegislation.gov.hk/hk/cap1) ss. 2 and 15 generally let references in other Ordinances follow amendments and re-enactment unless a contrary intention appears. [Sections 23–25](https://www.doj.gov.hk/en/publications/pdf/drafting_book_2012_e.pdf#page=277) address earlier operation, accrued rights, liabilities, proceedings, revival and timing of substitution. Section 36 covers compatible subsidiary legislation in specified circumstances. These are review questions here. [DoJ guide, Appendix 1](https://www.doj.gov.hk/en/publications/pdf/drafting_book_2012_e.pdf#page=274)
- 《釋義及通則條例》第 2 及 15 條規管其他條例的提述如何隨修訂或再制定而理解，並須留意是否有相反用意。第 23 至 25 條另處理既往效力、權利、法律責任、程序、恢復效力及替代條文生效時間。第 36 條涉及指定情況下相容的附屬法例。這些問題仍須人手核實。
- [Cap. 622 s. 921(5)–(6)](https://www.cr.gov.hk/en/companies_ordinance/docs/full-e.pdf#page=934) can also reach instruments and documents, including [company articles, FAQ 13](https://www.cr.gov.hk/en/faq/companies-ordinance/co-abolition-ma.htm). Check specific transitional and saving provisions first. The model covers the old-to-new direction for the selected notice example.
- 第 622 章第 921(5) 及 (6) 條亦可涉及文書或文件，包括公司章程細則。先核對特定過渡性條文及保留條文。程式以會議通知為例，處理舊提述指向新條文的情況。
- The JSON preserves `literal`, `source`, `authority` and the reviewer's `facts`. A null `suggested_text` leaves the question open. Dates after [the snapshot](../data/timeline.json) return `outside_snapshot`. Lean checks conditional rules for notices, AGMs and registrations. The two textual amendments and the deregistration outcome are Python examples. Check historical versions on [Hong Kong e-Legislation](https://www.elegislation.gov.hk/) before relying on any result.
- 輸出保留原提述、出處、法律依據和輸入事實。建議條文為空值時，問題仍待核實。超出資料截點會顯示 `outside_snapshot`。Lean 處理會議通知、周年成員大會及註冊申請的條件規則。兩項文字修訂和撤銷註冊結果則由 Python 示範。實際使用前，請查閱香港電子法例的相關歷史版本。
