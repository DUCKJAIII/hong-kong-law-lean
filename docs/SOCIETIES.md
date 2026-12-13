# Suspension and revival under Cap. 151 · 社團條例第 26N 條

**The XML status and the legal effect of an order answer different questions.** The HKeL snapshot of 7 December 2026 marks sections 26A, 26B and 26C as `operational` in both language editions. Each section also carries an editorial footnote recording cessation. Paragraph 2 of each of the following orders contains the corresponding declaration.

| Source 命令 | Power 所據條文 | Affected provisions 所涉條文 | Effective date 停止施行日期 |
|---|---|---|---|
| [Cap. 151B, para. 2](https://www.elegislation.gov.hk/hk/cap151B/s2) | [s. 26N(1)](https://www.elegislation.gov.hk/hk/cap151/s26N), cessation limb (a) | [26C](https://www.elegislation.gov.hk/hk/cap151/s26C) | 1 April 1991 |
| [Cap. 151C, para. 2](https://www.elegislation.gov.hk/hk/cap151C/s2) | [s. 26N(3)](https://www.elegislation.gov.hk/hk/cap151/s26N) | [26A](https://www.elegislation.gov.hk/hk/cap151/s26A) and [26B](https://www.elegislation.gov.hk/hk/cap151/s26B) | 16 August 1991 |

第 151B 章命令所針對的是第 **26C** 條，第 151C 章命令所針對的是第 **26A、26B** 條。檔案中的 `operational` 標記與編輯附註須分開理解，並須查閱命令正文。上表列出兩次停止施行的日期。要判斷其後某日是否施行，還須核對有否恢復施行或再次暫停的命令，以及其他適用的法律變動。

## The four limbs · 四款的作用

The [Lean model](../HKLaw/Societies.lean) separates the [s. 26N](https://www.elegislation.gov.hk/hk/cap151/s26N) power, its actual exercise and the resulting state.

1. Under (1), the **Chief Executive in Council** may order cessation or revival of 26C. The office check alone establishes no event.
2. Under (2), the effect of each kind of order on 26C continues until the contrary order. A later suspension of 26C does not automatically suspend 26A and 26B.
3. Under (3), the **Chief Executive** may order joint cessation of 26A and 26B while 26C is out of operation and every application made under 26C while it operated has been determined or withdrawn. An application can qualify by either route. An unresolved application with both conditions false blocks this power. A missing file leaves the determination open unless already blocked.
4. Under (4), that joint suspension lasts until 26C operates again. The model restores all three upon revival within this mechanism.

按現行版本，第 (1) 款所指的是行政長官會同行政會議，第 (3) 款所指的是行政長官。即使第 26C 條已停止施行，仍須查清該條施行期間的全部有關申請是否均已裁定或撤回，並須另有命令，才可據此得出第 26A、26B 條暫停施行的結果。第 26C 條一旦再次施行，第 (4) 款所指的暫停即告終結。

These office names follow the 23 March 2024 edition. For the historical office names and sequence, see the [Legislative Council’s second-reading record, 30 January 1991](https://www.legco.gov.hk/yr90-91/english/lc_sitg/hansard/h910130.pdf#page=35). The Council listed [L.N. 96/91 on 27 March 1991](https://www.legco.gov.hk/yr90-91/english/lc_sitg/hansard/h910327.pdf#page=5) and [L.N. 344/91 on 9 October 1991](https://www.legco.gov.hk/yr91-92/english/lc_sitg/hansard/h911009.pdf#page=15). The dates of those proceedings differ from the two effective dates in the orders.

## How to read a result · 如何解讀結果

`permitted` tests only the indicated maker and the express s. 26N conditions. `Docket.complete` is an explicit assertion that the list includes every relevant application. An empty list defaults to incomplete. `exercise` also requires separate evidence about an effective order. The theorem `powerToSuspendAB` characterises a positive result, including the withdrawal alternative. `anchored` shows that the ordered pair of 1991 events, with no intervening change, produces the same suspended state from every modelled starting phase.

`atDate` takes a provision and a Hong Kong civil date as YYYYMMDD. It returns `some true` for in operation, `some false` for suspended and `none` when the model has insufficient or inconsistent evidence. No pre-order state is reconstructed. A cessation date itself has direct evidence for the affected provision. Carrying a result forward requires the caller to establish a complete history through the query date. The release alone cannot do that.

```lean
import HKLaw.Societies
open HKLaw.Societies

example : atDate .s26C 19910401 = some false := by decide
example : atDate .s26A 19910401 = none := by decide
example : atDate .s26B 19910816 = some false := by decide
example : atDate .s26C 20261207 = none := by decide

-- Conditional on complete evidence and no further changes.
example : atDate .s26C 20261207 (some 20261207) = some false := by decide

-- A hypothetical later revival also ends the joint suspension.
example : atDate .s26A 20000229 (some 20000229)
    [⟨20000229, .reviveC, some true⟩] = some true := by decide

-- A complete docket with one determination and one withdrawal.
example : permitted .chiefExecutive .suspendAB (some false)
    { applications := [⟨some true, none⟩, ⟨none, some true⟩], complete := true } =
    some true := by decide
```

The completeness premise covers 1 April 1991 onward, including no intervening change before the second anchor. `later` accepts strictly increasing effective dates after 16 August 1991 through the snapshot. `confirmed := some true` asserts independent verification of legal effect, including applicable authority and prerequisites. A conflict, such as a joint suspension while 26C operates, stops replay. Missing confirmation for a relevant order leaves the result unknown. Invalid Gregorian dates, out-of-range dates, unordered lists and same-day ordering disputes are rejected. The invented later dates in the tests illustrate transitions only. The model does not search for all later instruments, resolve intraday priority or account for any independent legislative changes. It offers no unconditional present-day conclusion.

`some false` 指在這套機制下暫停施行，`none` 指證據不足或有衝突。傳入完整紀錄的截止日期，即表示使用者已核實紀錄的完整性。示例中的後續命令純屬假設。模型不會自動假定自 1991 年以來從未有其他變動。

## Reproduce the evidence · 重驗資料

```sh
lake build HKLaw.Societies
python3 -B -m unittest discover -s tests -p 'test_societies.py'
python3 -B scripts/societies.py --check
python3 -B scripts/societies.py --from .cache/hkel/all/a06088fd2679d2bf48262ac6 --check
```

The [offline check](../scripts/societies.py) authenticates the six stored edition identifiers and digests, the [archived provision paths](../data/provisions_20261207.tsv.gz), their XML markers and the two Lean event declarations. With the matching local release it also verifies the audit, publisher lists, relevant ZIP hashes, six XML members, s. 26N text fingerprints, both orders’ powers and declarations, commencement dates and all six editorial notes. The original section wording stays in the local release. The principal edition is dated 23 March 2024 and both orders are dated 26 April 2018. Those dates identify text versions.

資料來自香港特別行政區政府律政司經 DATA.GOV.HK 提供的香港電子法例。原始資料的知識產權由政府及有關機構保留。[Release record](../data/release_20261207.json) · [Hong Kong e-Legislation and verified copies](https://www.elegislation.gov.hk/importantnotices).
