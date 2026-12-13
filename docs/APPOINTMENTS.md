# What follows from appointing someone? · 委任權力與職責

**A duty to appoint can carry a power to remove.** A recommendation for the appointment alone does not establish that the recommendation condition has been met for a later removal. This model asks about one proposed action concerning one appointee.

第 1 章第 42 條涵蓋委任的權力和職責。即使原條文規定「須」委任，所衍生的仍是權力。原委任如須另一人建議、批准或同意，便須另行核實該條件是否已就擬議行動獲得符合。單憑原委任的資料，模型會保留「未能確定」的結果。

## Four worked examples · 四個例子

| Provision and XML version | Paired reading | What the Lean example checks |
|---|---|---|
| [Cap. 66 s. 5A(1)](https://www.elegislation.gov.hk/hk/cap66!en) · [《外匯基金條例》](https://www.elegislation.gov.hk/hk/cap66!zh-Hant-HK) · 2019-09-19 | The Financial Secretary has a duty to appoint the Monetary Authority. | The model returns a *power* to remove under the stated assumptions. Missing review of conditions gives `unknown`. A contrary intention takes the proposal outside this inference. |
| [Cap. 1132 s. 4(4)](https://www.elegislation.gov.hk/hk/cap1132!en) · [《香港城市大學條例》](https://www.elegislation.gov.hk/hk/cap1132!zh-Hant-HK) · 2025-05-23 | The Chancellor may appoint the Pro-Chancellor on the Council's recommendation. | For a proposed suspension, omitting the Council from the review or relying solely on the initial recommendation gives `unknown`. A confirmed failure of the condition gives `conditionFailed`. |
| [Cap. 581 s. 19(1)](https://www.elegislation.gov.hk/hk/cap581!en) · [《存款保障計劃條例》](https://www.elegislation.gov.hk/hk/cap581!zh-Hant-HK) · 2026-09-24 | The Board must have the Financial Secretary's prior approval to appoint the auditor. | Approval without verified timing fails to establish prior approval for reappointment. |
| [Cap. 261 s. 3(5)(a)](https://www.elegislation.gov.hk/hk/cap261!en) · [《香港考試及評核局條例》](https://www.elegislation.gov.hk/hk/cap261!zh-Hant-HK) · 2014-01-01 | The Chief Executive appoints one member as Chairman and one as Deputy Chairman. Each term has a three-year ceiling. | For either post, three whole years pass the numeric check, four fail, and missing or zero years are outside the supported input domain. The limit concerns one term. See also s. 3(5)(b) on reappointment. |

These are hypothetical inputs. The [HKMA's position recorded in the financial sector assessment, pp. 18 and 44](https://www.fstb.gov.hk/fsb/en/publication/report/docs/2021%20FSAP/Technical%20Note%20-%20Banking%20Sector%20Supervision%20and%20Regulation.pdf#page=18) illustrates why a statutory power alone does not resolve contractual or public law issues. Compare the [CityUHK Ordinance, s. 4(4)](https://www.cityu.edu.hk/cuc/ordinance-statutes/ordinance), the [enacted deposit protection provision, s. 19](https://www.legco.gov.hk/yr03-04/english/ord/ord007-04-e.pdf#page=13) and the [Government's announcement of three-year HKEAA appointments in 2024](https://www.info.gov.hk/gia/general/202408/30/P2024083000155.htm).

例如，香港城市大學監督可根據校董會的推薦委任副監督。假設其後擬暫停該人的委任，模型須有針對這項行動的資料。又如香港考試及評核局的主席和副主席，每次任期上限均為三年。模型只比較單次任期，沒有把三年當作累計上限。

## What Lean checks

The legal starting point is the bilingual **31 July 2026** edition of the [Interpretation and General Clauses Ordinance](https://www.elegislation.gov.hk/hk/cap1!en) · [《釋義及通則條例》](https://www.elegislation.gov.hk/hk/cap1!zh-Hant-HK). Section 2(1) makes scope and contrary intention material. For someone appointed under the relevant statutory power or duty, s. 42(a) covers removal, suspension, dismissal, revocation of appointment, reappointment and reinstatement. Section 42(c) concerns the length of the appointment. The proviso carries through applicable requirements for another person's recommendation, approval or consent. See [LegCo paper CB(2)2603/02-03(04), Annex A](https://www.legco.gov.hk/yr02-03/english/bc/bc59/papers/bc590623cb2-2603-4e.pdf#page=5) and the [Department of Justice overview, p. 7](https://www.doj.gov.hk/en/publications/pdf/ldd20101118e.pdf#page=7).

1. [`Row.mandate`](../HKLaw/Appointments.lean) checks the two projected modal readings, object categories, visible conditions and detected term ceilings for agreement. Every [generated row](../HKLaw/AppointmentsData.lean) has a kernel-checked reading.
2. `evaluate` requires evidence about the applicable law, the interpretation of the grant, the holder, the person's appointment under that very grant, contrary intention for this particular power and all remaining conditions. A reviewer must supply the complete list of jointly required recommendations, approvals and consents. An empty list asserts a completed review. An absent list means the issue is unresolved.
3. `source_bound` and `authorized_action` prove that an affirmative result belongs to the reviewed source and action, retains the visible condition, and has a positive response for every listed condition. The proposal key must uniquely identify the person, act and time. A response for another proposal or solely for the original appointment cannot fill the gap. Missing, duplicate and conflicting responses for a requirement yield `unknown`.
4. `overlong` proves the whole-year comparison for any detected ceiling. The numeric check is confined to `specifyTerm`. A missing ceiling leaves all other term restrictions for the reviewer.

| Result | Interpretation · 含義 |
|---|---|
| `power action` | The stated assumptions support this particular power. 在所給假設下有該項權力。 |
| `outside` | The supplied scope or background facts take the proposal outside this route. 不適用此推論。 |
| `conditionFailed` | A detected time limit is exceeded or a reviewed requirement fails. 已知未符合年期上限或所需條件。 |
| `unknown` | The necessary review or evidence is incomplete, inconsistent or unsupported. 資料不足、互有衝突或超出模型範圍。 |

A separate legal assessment is needed for alternative conditions, identity, qualifications, form, procedure, reasons, fairness, judicial review, employment terms, other sources of authority and any express limits. The response records whether a requirement was met for this proposal. It does not decide when an earlier document can also satisfy that requirement. Section 42(b) on bodies is outside this model. The model does not find that a power was exercised, that a person should act or that an action was lawful.

## The dated projection · 雙語資料範圍

The [7 December 2026 release](../data/release_20261207.json) yielded **116 paired printed blocks from 88 Ordinances**. Of these, 65 have a power reading and 51 have a duty reading. Five show a recommendation and eight show approval, including two with express prior approval. The other 103 have no condition captured by this grammar. The checker accepts reviewed consent requirements too, although the extractor supplies no consent pattern. These are overlapping readings of material in the general corpus. Counts use one block even if it mentions two posts.

The [extractor](../scripts/appointments.py) verifies the dated audit, both XML catalogues, archive and member digests. It uses the [shared block projection](../scripts/norms.py) and considers only matching, current, in-effect, unmarked principal Ordinance editions (`O`), operational paths, unique printed addresses and eligible single content blocks. Definitions, schedules, list fragments and every section containing an editorial or commencement note in either text are set aside.

**Why check the notes?** [Cap. 151 s. 26B](https://www.elegislation.gov.hk/hk/cap151!en) carries an operational XML marker, but its editorial note directs readers to [Cap. 151C s. 2](https://www.elegislation.gov.hk/hk/cap151C!en). The order provides that ss. 26A and 26B ceased to operate from 16 August 1991. The appointment wording in s. 26B(1) is excluded. [《社團條例》第 26B 條](https://www.elegislation.gov.hk/hk/cap151!zh-Hant-HK)的編輯附註及[第 151C 章第 2 條](https://www.elegislation.gov.hk/hk/cap151C!zh-Hant-HK)顯示有關條文自 1991 年 8 月 16 日起停止施行。僅憑 XML 標記不足以確認適用性。

Each text must begin with a listed authority and modal, followed by an accepted intervening phrase and a direct appointment verb with a recognized object. The actor dictionary and object classes are Python assumptions. A label such as “Board” only has meaning in its own context. The grammar rejects unrecognized intervening clauses and selected qualifications, repeated verbs and unmatched numerical year phrases. It misses passive, indirect and more complex grants. It cannot establish the legal meaning of the words, detect all qualifications elsewhere or classify every appointee as a natural person.

[Evidence table](../data/appointments_20261207.tsv) · [Counts and digests](../results/appointments.json) · [Regression tests](../tests/test_appointments.py). Positions are local hierarchy positions. Text hashes cover normalized content after the shared block projection. The [edition index](../data/editions_20261207.tsv) separately pins original XML bytes. Source rights remain with the Department of Justice and other providers.

## Reproduce · 重現

```sh
python3.13 scripts/appointments.py --check
python3.13 -m unittest discover -s tests -p test_appointments.py
lake build HKLaw.AppointmentsData
lake env lean --stdin <<'LEAN'
import HKLaw.AppointmentsData
open HKLaw.Appointments HKLaw.Appointments.Snapshot
#eval cap1132_s4_4.mandate
#eval cap1132_s4_4.hintEN.required
#eval evaluate cap1132_s4_4 ⟨cap1132_s4_4.loc, .suspend, "A", none⟩ {}
#eval termCheck ⟨cap261_s3_5_a.loc, .specifyTerm, "B", some 4⟩ cap261_s3_5_a.maxYearsEN
LEAN
```

Expect a power reading, the Council recommendation, an unresolved suspension proposal and a failed four-year comparison. The offline check verifies the frozen projection and generated files. Re-extraction and local text lookup require the matching [complete archive](HKEL.md) with `raw/` and `complete/audit.json`.

```sh
D=.cache/hkel/all/a06088fd2679d2bf48262ac6
python3.13 scripts/appointments.py --from "$D" --check
python3.13 scripts/norms.py --from "$D" --lookup 1132 s4_4
```
