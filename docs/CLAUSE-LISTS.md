# Reading lettered paragraphs together · 合併解讀引入句與分段

**One missing fact can matter differently in two lists.** A document requiring both (a) and (b) already fails that checklist if (b) is false, even when (a) is unknown. A discretion arising on either of two grounds may be supported by (a) alone, once an inclusive reading and the other legal conditions have been confirmed.

The [7 December 2026 evidence](../data/clause_lists_20261207.tsv) covers **585 bilingual lists in 235 chapters**, containing **1,475 pairs of lettered paragraphs**. The unit is a parent clause. Each paragraph is an input to that clause. These figures should not be added to counts of statutes or treated as a measure of legal completeness.

| What the introductory wording does | All items | Any item, subject to review | Result under the model |
|---|---:|---:|---|
| Specifies required actions or contents · 列出須辦事項或所需內容 | 394 | — | The listed requirements are met or missed. |
| Gives circumstances in which a provision applies · 訂明適用情況 | 92 | 29 | The provision applies through this route. |
| Permits a refusal on listed grounds · 列出可拒絕的理由 | — | 11 | The specified refusal power is available. |
| Introduces offence elements · 列出罪行要素 | 24 | 35 | The listed elements are supported under the assumed reading. |
| **Total** | **510** | **75** | [Reproducible counts](../results/clause-lists.json) |

## Four examples · 四個例子

**An affidavit.** [Cap. 10 s. 60K(3)](https://www.elegislation.gov.hk/hk/cap10!en) · [《遺囑認證及遺產管理條例》](https://www.elegislation.gov.hk/hk/cap10!zh-Hant-HK) · 2025-12-18. Paragraph (a) requires an exhibit in duplicate listing the deceased's beneficially owned property at death. Paragraph (b) requires verification of the affidavit and schedule to the stipulated standard. A complete exhibit leaves the result unknown until verification is established. This checklist cannot decide whether a confirmation notice under subsection (2) should issue. [Enacted amendment, p. 24](https://www.legco.gov.hk/yr05-06/english/ord/ord021-05-e.pdf#page=24)

**A spectrum auction.** [Cap. 106AG s. 7(1)](https://www.elegislation.gov.hk/hk/cap106AG!en) · [《電訊(釐定頻譜使用費的方法)(供拍賣頻譜)規例》](https://www.elegislation.gov.hk/hk/cap106AG!zh-Hant-HK) · 2025-06-27. Under the example's review assumptions, the theorem `spectrum_iff` proves the exact test for any whole-number inputs expressed in one common unit. There must be at least two connected successful bidders, the spectrum they successfully bid for must **exceed** the cap, and the Authority must hold a further auction for those bidders on the specified terms. Equality fails the second limb even if the third is unknown. The model stops before calculating any fee.

**A discretion to refuse.** [Cap. 610 s. 10(2)](https://www.elegislation.gov.hk/hk/cap610!en) · [《建築物能源效益條例》](https://www.elegislation.gov.hk/hk/cap610!zh-Hant-HK) · 2026-09-20. One ground concerns reasonable grounds for believing that the stage two declaration or a specified accompanying document is materially false or misleading. The other concerns information or a document outstanding under s. 9(4). The Chinese lead-in expressly refers to “以下任何情況”. A supported ground can yield `mayRefuse`. The model makes no refusal decision. Section 10(1) and the rest of the procedure require separate attention. [Enacted Ordinance, s. 10](https://www.legco.gov.hk/yr10-11/english/ord/ord018-10-e.pdf#page=14)

**A publication offence.** [Cap. 228 s. 7(2)](https://www.elegislation.gov.hk/hk/cap228!en) · [《簡易程序治罪條例》](https://www.elegislation.gov.hk/hk/cap228!zh-Hant-HK) · 2026-05-14. Paragraph (a) covers intentional publication of an unauthorized court recording or its reproduction without lawful authority. Paragraph (b) concerns knowledge or recklessness about the recording's status. The outer test requires both paragraphs. The internal alternatives in (b) belong inside that single answer. The model determines neither guilt nor penalty. [Courts (Remote Hearing) Ordinance 2025, amendment text](https://www.legco.gov.hk/yr2025/english/ord/2025ord006-e.pdf#page=36)

第 10 章的誓章須符合兩段所列的要求。第 106AG 章的三項條件須全部符合，頻譜總額剛好等於上限並不足夠。第 610 章列明任何一項理由可支持拒絕發證的酌情權，署長仍須依法決定是否拒絕。第 228 章第 7(2) 條的兩段以「及」連接，不能因第 (b) 段內另有「或」字而把兩段視為任選其一。

## How the extraction works

The Department of Justice's [drafting guide, §§ 4.4.5–4.4.7](https://www.doj.gov.hk/en/publications/pdf/drafting_book_2012_e.pdf#page=54) and [中文指引第 4.4.5 至 4.4.7 段](https://www.doj.gov.hk/tc/publications/pdf/drafting_book_2012_c.pdf#page=51) explain parallel wording and the usual placement of the connector at the penultimate paragraph. The guide distinguishes cumulative, exclusive and other readings. Drafting practice guides selection. It cannot settle the interpretation of a provision.

1. The [extractor](../scripts/clause_lists.py) checks the release, archives, editions and XML hashes. It uses eligible, in-effect, same-version Ordinances and subsidiary legislation. Both main-body section labels, parent addresses and contiguous item labels must match their printed paths. Sections with editorial or commencement notes are held back.
2. Each side must have a recognized introductory construction and two to eight direct paragraphs, (a) onwards, each with a single content block. The only accepted closing text is a constrained Chinese offence formula. The first items end with semicolons. The penultimate suffixes after normalization must be `; and` / `;及` or `; or` / `;或`. Ordinary final items end with a full stop. A final Chinese paragraph before a recognized closing formula ends with a comma.
3. Mixed connectors, nested lists, alternative checklists, unresolved continuations, selected exception phrases, penalties and unrecognized introductory language fail this grammar. For example, Cap. 115 s. 37ZT(3) uses “but” / “但”. The extractor abstains. Cap. 622 s. 107(3) also stays out because its exception needs separate treatment.
4. All **4,120 language-specific coordinates** must have the same identities and parent relationships in the hierarchy and be `fragment` rows in the general projection. The block hashes cover the compact UTF-8 JSON sequence of normalized introduction, ordered item texts and closing text. XML hashes are in the [edition index](../data/editions_20261207.tsv). The [generated Lean rows](../HKLaw/ClauseListsData.lean) carry positions and connectors. The kernel checks every proposed frame and link, ordered positions, item counts and the totals. XML extraction and language classification are Python work.

The paragraph facts are opaque. Each must cover its complete text, cross-references, person and time. At Cap. 514 s. 110A(1)(b), for example, reviewers still need to resolve the [shared XML key issue](ALIGNMENT.md). Matching the connector does not fix a citation, align every word or validate the legal effect of a paragraph.

## Evidence and unknowns · 證據及未確定的結果

[`evaluate`](../HKLaw/ClauseLists.lean) requires the source, a case identifier, reviewed version and authority, a confirmed interpretation, shared conditions and an exception assessment. An alternative test also requires explicit confirmation of an inclusive interpretation. An exclusive or unresolved reading is unsupported. Omitted letters are unknown. Duplicate or foreign letters invalidate the answers.

| Facts known | All · 全部 | Any · 至少一項 |
|---|---|---|
| True and unknown | Unknown | True |
| False and unknown | False | Unknown |
| True and false | False | True |
| None | Unknown | Unknown |

These truth values describe only the outer list. A false condition gives `notTriggered`, leaving other legal routes open. A negative answer on a checklist means one of the specified requirements is unmet. It does not establish liability. The proof `refusal_needs_grounds` requires a reviewed source, common conditions, an inclusive reading, an excluded exception and at least one true item for the modeled refusal power.

未填的段落表示未確定。「及」的一項已知不符合便足以否定整組。「或」只在已核實可以有一項或多項成立時才按此表運算。外層條件未成立，不代表其他條文也不適用。讀者仍須核對適用版本、共同前提、例外和各段完整內容。

## Reproduce · 重現

```sh
python3.13 scripts/clause_lists.py --check
python3.13 -m unittest discover -s tests -p test_clause_lists.py
lake build HKLaw.ClauseListsData
lake env lean --stdin <<'LEAN'
import HKLaw.ClauseListsData
open HKLaw.ClauseLists HKLaw.ClauseLists.Snapshot
#eval (lookup "610" "s10_2").bind Row.reading
#eval combine .all [some true, none]
#eval combine .all [some false, none]
#eval combine .any [none, some true]
#eval evaluate cap610_s10_2 {}
#check spectrum_iff
LEAN
```

The first commands work offline. With the matching [complete archive](HKEL.md), replay the extraction or display a complete local source list in both languages.

```sh
D=.cache/hkel/all/a06088fd2679d2bf48262ac6
python3.13 scripts/clause_lists.py --from "$D" --check
python3.13 scripts/clause_lists.py --from "$D" --lookup 610 s10_2
```
