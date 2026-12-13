# A 14-day period and a separate late-filing power · 上訴期限與逾時申請

[Immigration Ordinance (Cap. 115), s. 37ZS(1)](https://www.elegislation.gov.hk/hk/cap115/s37ZS) supplies a filing duty and a 14-day period. It also refers expressly to [s. 37ZT(3)](https://www.elegislation.gov.hk/hk/cap115/s37ZT). The Torture Claims Appeal Board **may** allow a late notice if the specified conditions are satisfied. Counting days alone cannot determine that result.

《入境條例》第 37ZS(1) 條以有關決定的通知給予當事人後的 14 日為一般期限。第 37ZT(3) 條另賦予酷刑聲請上訴委員會酌情權。證據符合條件，也不代表委員會已經准許逾時送交存檔。這是對條文關係的研究，只使用假設資料，並非個案意見或申報指引。

## Same filing day, different outcomes · 同一日送交的不同結果

The [Lean model](../HKLaw/Appeal.lean) uses relative days. These examples assume personal service at offset 0, a covered decision and a notice satisfying all three formal requirements. The calendars and Board records are invented.

| Hypothetical evidence 假設事實 | Ordinary end 一般期限末日 | Model result 模型結果 |
|---|---:|---|
| Day 14 clear, notice filed on day 14 | 14 | Within the period |
| Day 14 clear, day 15 filing, complete evidence, no confirmed decision | 14 | Late, outcome unresolved |
| Same facts and a supported allowance | 14 | Late filing allowed |
| Same facts and a supported refusal | 14 | Late filing refused, reasons required |
| Day 14 black rainstorm warning, day 15 public holiday, day 16 clear, day 15 filing | 16 | Within the period, no late decision needed |

```lean
import HKLaw.Appeal
open HKLaw.Appeal HKLaw.Appeal.Examples

example : (assess covered direct plain (filed 15) application).route =
    .lateUnresolved := by decide

example : (assess covered direct plain (filed 15) application allowance).route =
    .lateAllowed := by decide

example : (assess covered direct plain (filed 15) application refusal).route.written =
    some .refuseAsOutOfTimeWithReasons := by decide

example : (assess covered direct shifted (filed 15)).route =
    .withinPeriod := by decide
```

## What each condition does · 各項條件

**The decision.** [Section 37ZR](https://www.elegislation.gov.hk/hk/cap115/s37ZR) concerns an aggrieved person and a decision by an immigration officer in respect of that person. The listed decisions are a refusal to reopen under s. 37ZE(4) or 37ZG(5), rejection under s. 37ZI(1)(b), and an officer’s revocation under s. 37ZL(1). A proposed revocation under [s. 37ZL(2)](https://www.elegislation.gov.hk/hk/cap115/s37ZL) has a distinct objection procedure. The separate Board decision under s. 37ZM is outside this list. The calculation requires confirmed scope, a wish to appeal and no prior effective withdrawal barring another notice about the same decision under [s. 37ZTA(2)](https://www.elegislation.gov.hk/hk/cap115/s37ZTA).

**When notice is given.** Under [s. 37ZV(1)–(3)](https://www.elegislation.gov.hk/hk/cap115/s37ZV), the permitted method, recipient and place must first be established. Personal service is conclusive at service. Leaving the notice in a qualifying way gives a conclusive presumption on the second working day afterwards. Posting uses the second working day only in the absence of contrary evidence. The model withholds the date if that absence is unconfirmed. With one non-working day followed by two working days, the second working day has offset 3. Fourteen ordinary days after that gives offset 17 on a clear calendar. This service rule concerns the incoming decision notice. The time of filing with the Board is a separate input.

**How days are counted.** The [shared calendar](../HKLaw/Days.lean) conditionally applies [Cap. 1, ss. 2 and 71](https://www.elegislation.gov.hk/hk/cap1/s71). The giving day is excluded. Fourteen days exceed the ordinary short-period threshold, so interior holidays count. A final public holiday, gale warning day or black rainstorm warning day rolls the end forward to the next clear day. Section 71(2)’s court-office list does not include this Board. Saturday alone therefore triggers no automatic court-office extension here. Actual filing arrangements and office availability remain outside the model. A contrary intention, uncertainty about the applicable regime, or missing required calendar facts prevent this computation. Check [s. 37ZZ](https://www.elegislation.gov.hk/hk/cap115/s37ZZ) and the savings and transitional rules in [Schedule 4](https://www.elegislation.gov.hk/hk/cap115/sch4) and [Schedule 5](https://www.elegislation.gov.hk/hk/cap115/sch5), particularly the latter’s ss. 5–9. The model does not reconstruct an earlier regime.

**The document.** Section 37ZS(2) requires the specified form, completion and signature, and a copy of the decision notice. A failure of (a) or (ab) triggers the s. 37ZS(3) bar on action. On receipt, subsection (4) requires written notification of the defect and that no further action will follow. An absent copy under (b) alone is a separate unmet requirement. The model stops at `missingCopy` and draws no further inference about validity.

**The late application.** Section 37ZT(1) requires the late notice to include an application, a statement explaining the delay and all available evidence relied on to support it. The Board must decide the issue preliminarily without a hearing, considering only the specified reasons and supporting evidence under subsection (2). The model checks the process separately from both evidence and decision. Subsection (3) requires sufficient written evidence satisfying the Board of all due diligence **and** failure caused by circumstances beyond the person’s control. Under subsection (4), attempted notices failing the form or completion/signature requirements cannot themselves establish diligence, regardless of timing. An attempt surviving that exclusion supplies no automatic positive finding.

**Following a decision.** Subsections (5)–(6) require written notification of allowance or of refusal as out of time with reasons. Under [s. 37ZU](https://www.elegislation.gov.hk/hk/cap115/s37ZU) and [Schedule 1A s. 8](https://www.elegislation.gov.hk/hk/cap115/sch1A), the Board’s duty to serve a copy on the Director arises as soon as practicable after receipt for an in-time notice. For a late notice this duty is conditional on allowance and runs from that decision.

第 37ZV 條所指的「第二個工作日」與其後的 14 日限期須分開計算。第 37ZS(3) 條指明第 (2)(a) 或 (ab) 款的欠妥情況。只欠第 (2)(b) 款要求的決定通知副本時，模型會保留問題待核實。逾時申請須載明理由並附上賴以支持理由的所有可取用證據。委員會須不經聆訊作初步決定。第 37ZT(3) 條要求書面證據足以令委員會信納當事人已作出一切應作出的努力，亦因無法控制的情況而未能依期送交。單憑曾經嘗試送交不符合第 (2)(a) 或 (ab) 款的通知，不可證明已盡上述努力。拒絕時須以書面通知並說明理由。

## Evidence and limits · 證據與限制

The [paired observation](../HKLaw/NormData.lean) is `HKLaw.Norms.Snapshot.appealNotice`, at `115 / s37ZS_1` in the [7 December 2026 release](../data/release_20261207.json). English edition 777 position 1273 and Traditional Chinese edition 778 position 1278 both use the 24 August 2025 text. The `source` theorem checks the address, duty and 14-day operand. The exceptions and procedural links are hand-modelled from the two texts. The [2012 enactment](https://www.legco.gov.hk/yr11-12/english/ord/ord023-12-e.pdf#page=34), [2012 年中文制定文本](https://www.immd.gov.hk/pdf/ImmOrd2012_C.pdf#page=34) and [2021 amendments](https://www.legco.gov.hk/yr20-21/english/ord/2021ord007-e.pdf#page=31) help trace the language. See also the Immigration Department’s [notice, paragraphs 59–61 and footnote 23](https://www.immd.gov.hk/pdf/notice_non-refoulement_claim_en.pdf#page=21).

`assess` returns the ordinary window, a separate comparison with its end, and a supported procedural route. A reported late-filing decision paired with an apparently in-time, compliant notice leaves the route unresolved while preserving the calendar calculation. A gap means the model cannot reconstruct a result. It never overturns a decision. `none` indicates an unresolved input or result. The filing offset must already represent a verified filing time when timing is assessed. The model leaves same-day ordering, disputed service, unverified dates and procedural inconsistencies open. It does not determine merits, finality under s. 37V, removal, petitions on other grounds or the present law for any individual.

```sh
lake build HKLaw.Appeal
```

Theorems `clockDisplaced`, `copySeparate`, `excludedAttempts`, `allowanceIff` and `needsDecision` check distinct failure modes. The examples in the module exercise both service clocks, interrupted calendars and the difference between permission and its exercise. Source data from the Department of Justice via DATA.GOV.HK. The HKSAR Government and relevant organisations retain rights in the source data.
