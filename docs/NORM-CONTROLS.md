# When two matching cues mislead · 雙語字眼相符，法律效果仍待核實

Four of these Hong Kong provisions produced a matching English and Chinese signal that the model now withholds. A fifth retains a genuine time limit with an unresolved exception. These five deliberately selected examples exercise the scanner. They cannot estimate its error rate.

以下五例均取自香港電子法例的中英文文本。首四例說明，兩種文本即使出現相同類別的字眼，仍可能不足以推斷法律效果。第五例保留期限資料，但在例外情況未確定時不作結論。這些例子用來測試程式，不能推算整套法例的錯誤率。

## Four withheld readings

| Provision and XML version | Candidate | Why the result is withheld |
|---|---|---|
| [Cap. 10 s. 68(5)](https://www.elegislation.gov.hk/hk/cap10!en) · [《遺囑認證及遺產管理條例》](https://www.elegislation.gov.hk/hk/cap10!zh-Hant-HK) · 2025-12-18 | `duty` | English “shall bind” describes the legal effect of an appropriation. Chinese “無規定須” concerns people whose consent is **not** required. The verbs perform different work. |
| [Cap. 106 s. 13K(7)](https://www.elegislation.gov.hk/hk/cap106!en) · [《電訊條例》](https://www.elegislation.gov.hk/hk/cap106!zh-Hant-HK) · 2024-10-01 | `ban` | The resolution does not become invalid solely because voting rights subject to the specified notice were exercised. The saving provision cannot establish a ban on voting or validate the resolution on every other ground. |
| [Cap. 109B reg. 24(6)](https://www.elegislation.gov.hk/hk/cap109B!en) · [《應課稅品(酒類)規例》](https://www.elegislation.gov.hk/hk/cap109B!zh-Hant-HK) · 2022-07-01 | `power` | The authorization is in reg. 24(2). Paragraph (6) tells the reader how to count a fraction of a day for the paragraph (3) calculation. Paragraph (4) qualifies the limit. See [L.N. 20 of 2015, p. 3](https://www.legco.gov.hk/yr14-15/english/subleg/negative/ln020-2015-e.pdf#page=3). |
| [Cap. 225 s. 37](https://www.elegislation.gov.hk/hk/cap225!en) · [《感化院條例》](https://www.elegislation.gov.hk/hk/cap225!zh-Hant-HK) · 2021-08-26 | `lt16` | The court considers evidence of age. The text also refers to a lower threshold of 10 and a separate branch for 16 and above. The single comparison loses both the other thresholds and the role of the court's assessment. |

In Cap. 10 there is also a separate wording question. The opening English reference is to “this section”, while the Chinese opens with “依據本條例” and later uses “本條” for consent. The record preserves that distinction. Its significance requires consideration of the provision in context and the bilingual construction rules in [Cap. 1 s. 10B](https://www.elegislation.gov.hk/hk/cap1!en). This check does not choose a controlling text or propose a legislative correction.

第 10 章的例子同時涉及兩個問題。「須」在「無規定須」內，不能單獨作為須取得同意的依據。另須核對英文開首所指的條文與中文「依據本條例」的範圍。第 106 章處理決議會否失效，第 109B 章處理不足一日如何計算，第 225 章則涉及法庭對年齡的判斷及不同年齡分支。

## A time limit with an exception · 期限與例外

[Immigration Ordinance, Cap. 115 s. 37ZS(1)](https://www.elegislation.gov.hk/hk/cap115!en) · [《入境條例》](https://www.elegislation.gov.hk/hk/cap115!zh-Hant-HK) · 2025-08-24. For the specified appeal, the ordinary requirement is to file a notice with the Appeal Board within 14 days after notice of the decision is given. The scanner keeps `duty` and `14`.

The same subsection refers to late filing. Section 37ZT(1) addresses the late application, reasons and evidence. Under s. 37ZT(3) the Board **may** allow late filing on sufficient written evidence of both due diligence and circumstances beyond the person's control. Filing an application alone does not resolve that question. See the [Immigration Department's explanation, note 23](https://www.immd.gov.hk/pdf/notice_non-refoulement_claim_en.pdf#page=21). The model does not decide individual filing dates or predict a Board decision.

第 115 章第 37ZS(1) 條的一般期限為獲給予有關決定的通知後 14 日。第 37ZT 條另有逾時送交存檔的申請、證據規定及上訴委員會的酌情權。提出申請不等於已獲准。即使日曆資料齊備，只要尚未確定例外是否適用，以下示例仍會保留未決結果。

```sh
lake build HKLaw.NormData
lake env lean --stdin <<'LEAN'
import HKLaw.NormData
open HKLaw.Norms HKLaw.Norms.Snapshot
#eval lookup "106" "s13K_7"
#eval (lookup "115" "s37ZS_1").map (·.reading)
def review : Review := { hypothetical with exceptionApplies := none }
#eval consequence review appealNotice.reading
#eval lastDay review appealNotice.reading
  ⟨some true, some false, some true, some .ordinary⟩ (List.replicate 14 (some default))
LEAN
```

The first lookup returns `none` because the scanner withheld the proposed ban. The second returns the duty and the 14-day operand. The final two calls return `none` because the example leaves the exception unknown. The invented calendar and other review assumptions serve only to isolate that one missing fact.

## Check the evidence · 重現核對

```sh
python3.13 scripts/norm_controls.py --check
python3.13 -m unittest discover -s tests -p test_norm_controls.py
D=.cache/hkel/all/a06088fd2679d2bf48262ac6
python3.13 scripts/norm_controls.py --from "$D" --check
python3.13 scripts/norms.py --from "$D" --lookup 10 s68_5
```

The first two commands run offline. The [fixture](../data/norm_controls_20261207.json) pins short text signals, XML and normalized body hashes, related paragraph hashes, both sets of coordinates and the operands before and after screening. Each triple records form, days and age. `["-", "0", "-"]` means no operand in any family. A withheld operand still has a locatable source block.

The final two commands need the matching [7 December 2026 archive](HKEL.md). The [checker](../scripts/norm_controls.py) verifies the audit, the two relevant ZIPs and ten XML members, checks each source node and ordered signals, then compares the [shared projection](../scripts/norms.py) to all ten entries in the dated ledger. [Tests](../tests/test_norm_controls.py) include synthetic neighbouring cases that should keep their readings. The controls check implementation and provenance. A court's interpretation, the operative law on a given date and the facts of a case require independent review.
