# Who is covered, and which decision matters? · 誰受保障，哪一步有法律意義？

A national law appears in Annex III. Has local implementation taken effect? A child was born outside Hong Kong to a Chinese parent. Did that parent meet the relevant category **at the child's birth**? A restriction is prescribed by law. Does it also satisfy the second requirement of Article 39? [CharterRights.lean](../HKLaw/CharterRights.lean) makes these distinct questions executable.

一項全國性法律列入附件三後，還要查明在香港公布或立法實施的日期。香港以外出生的中國籍子女，須查父母在**子女出生時**的身分。即使限制權利有法律依據，仍須另查是否抵觸第三十九條第一款。模型把這些問題分開處理。

## Scope and sources · 範圍與法源

The `rights` list contains **151 readings across all 42 articles** of the first three chapters. A reading describes one legal proposition, with an actor, mode, effect, trigger and exception. Article numbers and slugs identify the rules within this list. Counts measure how the model divides the text. The first three chapters also deal with governmental powers and duties.

| Official Basic Law texts · 《基本法》官方文本 | Articles 條 | Readings 讀法 | Focus · 重點 |
|---|---:|---:|---|
| [I General principles](https://www.basiclaw.gov.hk/en/basiclaw/chapter1.html) · [總則](https://www.basiclaw.gov.hk/tc/basiclaw/chapter1.html) | 1–11 | 23 | Regional powers, property and continuation of law · 權力、財產與原有法律 |
| [II Central authorities and the Region](https://www.basiclaw.gov.hk/en/basiclaw/chapter2.html) · [中央和香港特別行政區的關係](https://www.basiclaw.gov.hk/tc/basiclaw/chapter2.html) | 12–23 | 58 | Institutional competence, enactments, orders and jurisdiction · 職權、立法、命令與管轄權 |
| [III Residents' rights and duties](https://www.basiclaw.gov.hk/en/basiclaw/chapter3.html) · [居民的基本權利和義務](https://www.basiclaw.gov.hk/tc/basiclaw/chapter3.html) | 24–42 | 70 | Resident classes, protections, qualifications and obligations · 居民類別、保障、限制與義務 |

The [source guide](SOURCES.md) covers language authority, dates and Article 158. Two NPC Standing Committee interpretations are identified separately below. The descriptions use the Basic Law texts published by the Constitutional and Mainland Affairs Bureau. Check the Chinese originals of the interpretations, especially where the English version carries a reference-only notice.

第一至三章共 42 條，分成 151 項條件讀法。條號配合簡短名稱即可定位。每項均列明主體、法律作用、效果、前提及例外。下列兩份全國人大常委會解釋另行標明。解釋應核對中文原文，英文譯本的地位須按各文件的說明判斷。

## Evaluating a reading · 如何執行

Build the library first. Run the following Lean examples with the project environment.

```lean
import HKLaw.CharterRights
open HKLaw.Charter

#eval run rights 18 "ordinary-route" { facts := [("listedInAnnexThree", true)] }
#eval run rights 24 "category-two" {
  facts := [("chineseCitizen", true)], numbers := [("ordinaryHKYears", 7)] }
#eval run rights 24 "category-five" {
  facts := [("bornInHongKong", true), ("parentInCategoryFour", true)],
  numbers := [("ageYears", 21)] }
#eval run rights 39 "incompatible-restriction" {
  facts := [("permanentResident", true), ("restrictionOfEnjoyedRightOrFreedom", true),
            ("prescribedByLaw", true), ("conflictsWithArticle39FirstParagraph", true)] }
```

The results inside `some` are `unknown`, `engaged`, `outside` and `engaged`. In the last example the **prohibition** is engaged. `excluded` means a stated exception displaces this particular reading. An absent article or slug gives `none`. The [core](../HKLaw/Charter.lean) leaves a missing or repeated input undecided whenever its value is necessary. Each run concerns the same subject, matter and relevant date throughout. Supply consistent inputs. The evaluator does not infer facts for a different rule or determine that an obligation was discharged.

四例依次為「資料不足」、「符合前提」、「不屬此分支」及「符合前提」。末例觸發的是**禁止規則**。`excluded` 表示本項的例外適用。找不到指定條號及名稱時才返回 `none`。輸入須針對同一對象、事項及日期。規則只核對前提，履行與否須另查。

## Constitutional steps · 憲制程序

- **5, 8, 11.** Article 5's fifty-year interval uses completed years since establishment. The model draws no conclusion about what follows that interval. Articles 8 and 18 share one guard for a previously operative rule of common law, equity, ordinance, subordinate legislation or custom. A conflict or local amendment displaces the original form to the extent affected. The legal significance of any amendment, transition or saving requires the relevant texts. Article 11's reference to Article 31 points to the PRC Constitution.
- **13, 14, 17.** Regional external affairs require an identified mandate. A request for garrison assistance turns on necessity and the stated purpose. Reporting a law for the record leaves commencement separate. A return under Article 17 requires consultation with the Basic Law Committee and the specified NPCSC assessment concerning central responsibilities or central–regional relations. A return immediately invalidates the law. Whether Hong Kong law departs from the default against retrospectivity is a separate input. `former_text_and_return` tests both effects.
- **18.** Adding or deleting a law requires both consultations. Additions also have subject limits. Listing and the effectiveness of local promulgation or legislation are separate inputs. On the exceptional route a decision to declare a state of war is one alternative. The other requires the specified NPCSC emergency decision based on turmoil in Hong Kong, danger to national unity or security, and circumstances beyond the regional government's control. Power to issue an order leaves actual issuance and the order's scope open. See `article18_routes`.
- **19.** Prior jurisdictional restrictions and acts of state qualify the jurisdiction model. A factual question about an act of state during adjudication triggers a certificate procedure. The Chief Executive must first obtain the CPG document. The certificate binds the courts on the facts. [Instrument 24, points 1–4](https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclawtext_doc24.pdf) · [文件二十四](https://www.basiclaw.gov.hk/filemanager/content/tc/files/basiclawtext/basiclawtext_doc24.pdf) supplies the separate immunity readings under 13 and 19. Determining the governing state immunity policy and deciding a particular immunity issue are different acts. This model leaves the current substantive immunity rules open.
- **22, 23.** Opening an office requires regional consent and central approval. Government consultation on settlement numbers plays a different role. Under Article 23, the three duties concern local legislation. Evaluating them cannot establish an offence or determine compliance with implementing legislation.

第五條以成立後已滿的年數計算五十年期間。第八及十八條共同處理原有法律，抵觸或修改的範圍須另查。第十七條區分備案、發回、即時失效和溯及力。第十八條區分附件三增減、在本地公布或立法實施，以及戰爭或緊急狀態下的命令。即使具備發令權，也須查明實際命令及範圍。

第十九條區分國家行為本身、審理案件時涉及國家行為的事實問題，以及證明文件的約束力。文件二十四涉及決定國家豁免政策的權力及法院如何遵循該政策。第二十二條設立機構須有兩項批准，定居人數則涉及徵求意見。第二十三條的模型限於立法責任。

## Residence, entry and rights · 居民身分、入境及權利

**Article 24(2)** separates six routes. Numbers for `ordinaryHKYears` mean completed years in a continuous period of ordinary residence in Hong Kong. `ageYears` is completed age on the relevant day. The circumstances can predate or postdate establishment where the text permits.

One distinction matters when the history is incomplete. Let A stand for membership of one of categories 1–5 and B for an established pre-establishment right of abode only in Hong Kong. Category 6 tests B and excludes A. Membership of **some** category tests A or B, by the identity `A ∨ (B ∧ ¬A) ↔ A ∨ B`. With B true and A unresolved, Lean can therefore establish the union without deciding whether category 6 itself applies. This is a test of the constitutional list, subject to the implementation limits below.

若已確立當事人在特區成立前只在香港有居留權，即使首五類的資料仍有欠缺，也可以在這個模型中判斷他屬於六類之一。要進一步斷定他屬於第六類，則必須排除首五類。兩個問題的資料要求不同。

| Category | Facts tested · 前提 |
|---|---|
| 1 | Chinese nationality and Hong Kong birth · 中國籍、在香港出生 |
| 2 | Chinese nationality and at least seven continuous ordinary years · 中國籍、連續通常居住滿七年 |
| 3 | Chinese nationality, birth outside Hong Kong and either parent in category 1 or 2 at birth · 中國籍、在香港以外出生，出生時父母至少一方屬第 1 或 2 類 |
| 4 | Non-Chinese nationality, valid travel document at entry, seven continuous ordinary years and permanent home in Hong Kong · 非中國籍、持有效旅行證件入境、連續通常居住滿七年並以香港為永久居住地 |
| 5 | Hong Kong birth, category 4 parent and age below 21 · 在港出生、父母一方屬第 4 類、未滿 21 歲 |
| 6 | Before establishment, right of abode only in Hong Kong, excluding categories 1–5 · 成立前只在港享有居留權，且不屬首五類 |

[Instrument 15, points 1–2](https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclawtext_doc15.pdf) · [文件十五](https://www.basiclaw.gov.hk/filemanager/content/tc/files/basiclawtext/basiclawtext_doc15.pdf) supplies the Article 22(4) entry procedure and Article 24(2)(3) parent-at-birth test. Its final paragraph preserves the grant to the litigant covered by the Court of Final Appeal judgment of 29 January 1999. `preserved-judgment` records this separately. `article24_branches` shows why meeting a category does not establish the entry documents. For a real application check [Cap. 115 Schedule 1](https://www.elegislation.gov.hk/hk/cap115/sch1) and [Immigration Department guidance](https://www.immd.gov.hk/eng/services/roa/eligible.html) · [入境事務處指引](https://www.immd.gov.hk/hkt/services/roa/eligible.html). The model stops at the constitutional categories. Statutory timing, declarations, proof, loss, transition and deeming provisions need separate treatment.

第二十四條的居留權與第二十二條的入境手續分開處理。文件十五要求在出生時核對父母身分，並保留有關訴訟當事人依一九九九年一月二十九日判決取得的居留權。年滿 21 歲只足以排除第五類，仍可另查其他類別。個案另須核對《入境條例》附表 1 的居住期間、聲明、舉證、喪失資格、過渡及當作符合資格等規定。

For Articles 25–42, supply established `permanentResident` and `nonPermanentResident` facts. Either positive fact establishes resident scope. To establish non-residence provide both as false. Article 26 specifically uses permanent status and retains its legal qualification. The Article 28 torture prohibition has no arbitrariness test. Article 30's exception requires inspection by a relevant authority, lawful procedures and need for public security or criminal investigation. Article 31 distinguishes the valid-document holder's departure rule. For Article 37 compare the Chinese reference to voluntary childbearing with the English family wording.

Article 39 covers the ICCPR, ICESCR and international labour conventions only to the extent applicable to Hong Kong. Legal prescription alone cannot clear the compatibility question. Assessing the substance of a restriction, including relevant case law, remains external. Article 41 requires presence in Hong Kong, non-residence, a particular Chapter III resident right or freedom and the applicable legal conditions for its exercise. It neither confers residence nor automatically transfers electoral eligibility. Article 42 supplies its own duty. No individual legal advice is provided.

第二十五至四十二條按已確立的居民身分處理。第二十八條禁止酷刑，無須另證任意或非法。第三十條的通訊檢查例外須同時考慮機關、法律程序及目的與需要。第三十七條須對照中文「自願生育」及英文關於家庭的措辭。第三十九條須先查有關公約的適港範圍，再分開審查限制有否法律依據、是否抵觸第一款。第四十一條限於在港非居民依法享有本章的居民權利與自由，須另查各項條件。第四十二條另訂守法義務。僅供研究。
