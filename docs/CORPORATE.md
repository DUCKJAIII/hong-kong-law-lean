# Cap. 622 · 公司違規與責任人

[Section 107(6)](https://www.elegislation.gov.hk/hk/cap622/s107) asks whether the company contravened **subsection (2)**, the notice requirement following a special resolution to change its name. The consequence depends on that breach. The Registrar’s separate decision in subsection (3) is not an element of this trigger. The [Companies Registry’s guide, para. 24](https://www.cr.gov.hk/en/companies_ordinance/docs/Guide_RegCompName-e.pdf#page=9) explains the 15-day filing requirement.

《公司條例》第 107(6) 條的觸發條件，是公司違反第 (2) 款所訂的改名通知規定。第 (3) 款規管處長收到通知後如何處理。模型須先取得對第 (2) 款的獨立判斷，再分別檢視公司與每一名可能的責任人。輸出只顯示條文所列條件是否符合，不能據此斷定任何人有罪或應繳多少罰款。

## What the release supports · 覆蓋範圍

The 7 December 2026 HKeL release contains English and Traditional Chinese editions of Cap. 622 dated **16 November 2026**. There are 199 direct main-section subsections per language mentioning “responsible person” or 「責任人」. The union has 200 XML keys because one address differs. Of these, **52 clauses in 48 sections** passed both screens. They supply **69 distinct source-to-target links**. The [decision table](../data/corporate_20261207.tsv) includes all 148 withheld keys. The [summary](../results/corporate.json) records both XML hashes and the counts.

| Paired observation 配對結果 | Count 數目 |
|---|---:|
| Company expressly contravenes a provision 公司明文違反某款 | 42 |
| Passive formulation 某款遭違反 | 10 |
| Clauses listing alternative targets 列明多個擇一條件 | 16 |
| Clauses with a separate daily limb 另訂持續罪行的每日罰款 | 31 |

These dimensions overlap. A passive formulation requires an independent finding that the cited provision was contravened in relation to the company concerned. Each alternative is evaluated separately. Multiple matched targets do not imply multiple punishments.

| Source 來源 | Cited target 所引條文 | Level 級別 | Conditional HKD per day 持續罪行每日另罰港元 |
|---|---|---:|---:|
| [94(3)](https://www.elegislation.gov.hk/hk/cap622/s94) | 94(2)(a) | 3 | 300 |
| [94(4)](https://www.elegislation.gov.hk/hk/cap622/s94) | 94(2)(b) | 5 | 1,000 |
| [107(6)](https://www.elegislation.gov.hk/hk/cap622/s107) | 107(2) | 3 | 300 |
| [124(3)](https://www.elegislation.gov.hk/hk/cap622/s124) | 124(2) | 3 | — |
| [218(4)](https://www.elegislation.gov.hk/hk/cap622/s218) | 218(1) or 218(3) | 3 | — |

For example, supplying only `s94_2` loses the distinction between the notice and the copy of the articles. The lookup therefore requires the exact paragraph. A dash means this clause has no matching daily limb. Daily rates come from the sentences themselves. The [fine-level table](FINES.md) supplies a separate check on the level.

## One person and one event · 須逐人逐事判斷

Under [s. 3(1)–(3)](https://www.elegislation.gov.hk/hk/cap622/s3), this family requires separate treatment of the company and each possible responsible person. The [evaluator](../HKLaw/CorporateBreach.lean) asks for these facts for **the same contravention**.

1. The company branch uses the supplied finding of breach of the cited duty after checking applicability, deadlines, extensions and exceptions. For instance, [s. 109(2) and (4)](https://www.elegislation.gov.hk/hk/cap622/s109) require attention to a possible extension.
2. For a person, the same breach and that person’s own authorisation, permission or participation are necessary. The direct route also requires the person to be an officer or shadow director of the company.
3. The indirect route requires one body corporate. The person must be its officer or shadow director, that body must be an officer or shadow director of the company, and the body must itself have authorised, permitted or participated in the breach. Evidence from different bodies cannot fill different parts of the same route. The person’s own conduct remains necessary.
4. A daily limb also requires a continuing offence for that party. No inference follows merely from an outstanding filing. The function does not count days, multiply rates, compute an amount payable or decide proceedings.

依第 3 條，直接途徑要求該人是公司高級人員或幕後董事，並授權、准許或參與該次違規。間接途徑要求該人是某法人團體的高級人員或幕後董事，該法人團體亦是有關公司的高級人員或幕後董事。該人及該法人團體各自的行為都須符合規定。不可拼合不同法人團體的證據。持續罪行須另行判斷，各擇一條件也須分開處理。

### Lean examples

```lean
import HKLaw.CorporateData
open HKLaw.CorporateBreach

-- A finding under s.107(2), with continuity unresolved.
example : for107 (some true) .company =
    ⟨some true, some 3, none, none⟩ := by decide

-- Job title alone leaves this person's branch unresolved.
example : for107 (some true) (.person { personAtCompany.officer := some true }) =
    ⟨none, none, none, none⟩ := by decide

-- One witnessed indirect route, with no continuing offence.
example : for107 (some true) (.person {
    personAct.participates := some true
    bodies := [{ personAtBody.officer := some true,
                 bodyAtCompany.shadowDirector := some true,
                 bodyAct.permits := some true }] }) (some false) =
    ⟨some true, some 3, none, some false⟩ := by decide

-- A different paragraph cannot supply the breach for s.94(3).
example : assess? rules "s94_3" "s94_2_b" (some true) .company = none := by decide
```

`Result` fields in order are `trigger`, `level`, `daily`, `continuingTrigger`. A level or rate appears only on a positive result for that limb. If the source has no daily limb, `continuingTrigger` is false. Missing evidence uses `none`. Set `bodiesComplete := true` only after checking all potentially relevant bodies. In `assess?`, an outer `none` means the supplied link is unavailable. An inner unknown concerns evidence for a recognised link. Callers must keep each party, body and event correctly identified.

## What can be checked · 核對方法

The [extractor](../scripts/corporate.py) verifies the frozen audit, both publisher lists, the two relevant ZIPs, both XML members and the s. 3 text fingerprints. It admits only the specified edition of Cap. 622. An entire sanction sentence must match in each language. XML paths, ordered alternatives, active or passive voice, level and presence and value of the daily limb must agree. It accepts an unlinked inline reference around an exact local label. A provision with another actor, extra punishment, mixed trigger, quotation markup, an ambiguous parent, an inactive path or detectable local exception is withheld. The local qualification screen deliberately over-excludes. The only fingerprinted exceptions to that screen are the Registrar’s own duties in ss. 107(3) and 770(3).

* [Section 435(4)](https://www.elegislation.gov.hk/hk/cap622/s435) gives a defence to the charge under (3). The matching sentence alone is insufficient.
* In [s. 445](https://www.elegislation.gov.hk/hk/cap622/s445) the English XML carries `s445_6`. The Chinese XML puts printed (6) in a paragraph under (5), labelled `s445_5_6`. Subsection (7) also provides a defence. No address is silently repaired.
* In [s. 655](https://www.elegislation.gov.hk/hk/cap622/s655) the English XML labels (7) as `s655_7` but its number element has value 6. This collides with (6) for one of the checks. This is an XML observation only.
* The additional notes in [s. 653P(4)](https://www.elegislation.gov.hk/hk/cap622/s653P) and [s. 653T(3)](https://www.elegislation.gov.hk/hk/cap622/s653T) point to [s. 653S](https://www.elegislation.gov.hk/hk/cap622/s653S) and [s. 653V](https://www.elegislation.gov.hk/hk/cap622/s653V). Both source clauses fall outside the simple structure.

The [generated module](../HKLaw/CorporateData.lean) checks source uniqueness, the local target lists, each corresponding paired level in [FineData](../HKLaw/FineData.lean), and rate and count properties. The theorem `personTrigger` characterises a successful personal branch. `dailyRequiresContinuance` proves the additional prerequisite. XML extraction and legal reading remain separate review tasks.

離線核對可重驗存檔的雙語條文位置、罰款級別、配對決定及 Lean 輸出。重讀原始雙語字句須備有相同版本的本地檔案。未納入可能源於格式、條件、抗辯或條文位置，並不代表法例有錯。模型沒有窮盡其他條例、判例、豁免或程序上的要求，也不會把第 622 章的定義套用到其他法例。

```sh
python3 -B scripts/corporate.py --check
python3 -B -m unittest discover -s tests -p 'test_corporate.py'
lake build HKLaw.CorporateData

# With the matching local release, including raw/ and complete/audit.json
release=.cache/hkel/all/a06088fd2679d2bf48262ac6
python3 -B scripts/corporate.py --from "$release" --check
python3 -B scripts/corporate.py --from "$release" --write
```

The offline check verifies the reviewed table hash, both editions’ [archived paths](../data/provisions_20261207.tsv.gz), fine witnesses and generated bytes. Only `--from` repeats the wording checks. `--write` requires the matching release and rejects unreviewed changes.

**Sources.** [Hong Kong e-Legislation, Cap. 622](https://www.elegislation.gov.hk/hk/cap622) and the [pinned data record](../data/release_20261207.json). For historical context see the Companies Registry’s [original Part 1](https://www.cr.gov.hk/en/companies_ordinance/docs/part1-e.pdf#page=9) and [公司註冊處第 1 部概要](https://www.cr.gov.hk/tc/companies_ordinance/docs/NewCO_C622_HL_Part1-c.pdf#page=2). Check the applicable date and [verified copy](https://www.elegislation.gov.hk/importantnotices) for any real matter. Source data from the Department of Justice via DATA.GOV.HK. The HKSAR Government and relevant organisations retain rights in the source data.
