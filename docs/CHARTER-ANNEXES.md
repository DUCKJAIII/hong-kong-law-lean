# The 2021 electoral annexes · 2021 年選舉制度附件

[CharterAnnexes.lean](../HKLaw/CharterAnnexes.lean) contains **51 readings of Annex I** and **39 of Annex II**. Every numbered paragraph has a reading. The same number can mean different things in the two lists. Select the annex, then the paragraph and slug.

| Lean list | Subject · 主題 | Primary Chinese text | English for information |
| --- | --- | --- | --- |
| `annexI` | Chief Executive and Election Committee (EC) · 行政長官及選舉委員會 | [附件一，第 1–12 條](https://www.basiclaw.gov.hk/tc/basiclaw/annex1.html) | [Annex I](https://www.basiclaw.gov.hk/en/basiclaw/annex1.html) |
| `annexII` | Legislative Council (LegCo) and voting · 立法會的產生及表決 | [附件二，第 1–9 條](https://www.basiclaw.gov.hk/tc/basiclaw/annex2.html) | [Annex II](https://www.basiclaw.gov.hk/en/basiclaw/annex2.html) |

Both official English pages label their texts as informational translations. The Standing Committee of the National People's Congress revised the annexes on **30 March 2021**. The revised texts took effect on **31 March 2021** under I §12 and II §9. These provisions displaced the previous annexes and their amendments. Under I §11 the old EC's term ended when the new committee's term began. [The election brief](https://www.elections.gov.hk/ecss2025by/eng/brief.html) records constitution of the new committee on **22 October 2021**. The administration explained that the new voting groups concerned the seventh and later LegCo terms in [LegCo paper CB(4)995/20-21, paragraphs 82–83](https://www.legco.gov.hk/yr20-21/english/hc/papers/hc20210507cb4-995-e.pdf#page=31).

中文本為本頁解讀的依據，兩份英譯本均供參考。修訂文本於 2021 年 3 月 30 日通過，翌日施行。原選委會的任期要到新選委會任期開始時才終止。程式分開處理這兩件事。除施行條款以外，其他規則假設所選的版本適用。舊制及過渡期個案須另核實日期及適用制度。另見 [Timeline.lean](../HKLaw/Timeline.lean)。

## Run two comparisons · 兩組例子

```lean
import HKLaw.CharterAnnexes
open HKLaw.Charter HKLaw.Charter.AnnexInputs

-- Both candidates have 188 distinct nominators.
#eval run annexI 6 "ce-nomination" (nominations ⟨128, 15, 15, 15, 15⟩) -- some .engaged
#eval run annexI 6 "ce-nomination" (nominations ⟨129, 15, 15, 15, 14⟩) -- some .outside
#eval run annexI 7 "ce-votes" { numbers := [("supportVotes", 750)] } -- some .outside

-- Same counts in two different scenarios. The EC group is tied.
#eval run annexII 7 "government-majority" (division ⟨40, 50, 20, 50⟩ false) -- some .engaged
#eval run annexII 7 "member-majorities" (division ⟨40, 50, 20, 50⟩ true) -- some .outside
#eval run annexII 7 "member-majorities" (division ⟨40, 50, 21, 50⟩ true true) -- some .excluded

#eval run annexI 8 "proceedings" { facts := [("chiefExecutiveCandidate", true),
  ("cercEligibilityDecision", true)] } -- some .unknown
```

In the first comparison, moving one nomination out of sector V loses the 15-member minimum. In the second, 70 votes clear an ordinary government bill's threshold. With the same allocation, an individual member's motion fails because just 20 of the 40 EC members present voted in favour. The optional final `true` means another Basic Law rule governs that division. The last example leaves the basis of an eligibility decision open.

兩名行政長官候選人同獲 188 人提名，但第二例的第五界別只有 14 人，未達每個界別至少 15 人的要求。立法會例子假設全體 90 人出席。同樣的 70 票贊成，政府法案可達一般門檻，議員個人提出的議案則因選委會組別只有一半贊成而未達門檻。若《基本法》另有規定，即使兩組票數均達標，一般規則仍會顯示 `excluded`。

## Election Committee · 選舉委員會

| Paragraph | What the model tests or states |
| --- | --- |
| I §§1–2 | Selection by a broadly representative EC and appointment by the Central People's Government are separate steps. EC members must be Hong Kong permanent residents. The prescribed term is five years. Each of five sectors has 300 of the 1,500 places. |
| I §3 | Supply `ecSector`, `ecSubsector` and `allocatedSeats`. Number the subsectors **from one within each sector**, following [the Chinese table](https://www.basiclaw.gov.hk/tc/basiclaw/annex1.html). The five slugs are `industry`, `professions`, `community`, `districts` and `national`. They cover 18, 10, 5, 5 and 2 subsectors respectively. For example, `allocation 4 3 76` matches the Hong Kong Island and Kowloon committee representatives. Position 4 in that sector is the New Territories counterpart with 80 seats. |
| I §4(1) | Office holders and specified body heads have ex officio routes. A qualifying Hong Kong NPC deputy or national CPPCC member may register in a substantially connected subsector outside sector V. Count the seat there and reduce the seats filled by election accordingly. Once registration fixes the numbers by method, those numbers remain fixed for the term. |
| I §4(2) | The seven nomination routes cover religion, technology and innovation, accountancy, law, sports and culture, Chinese medicine and Mainland associations of Hong Kong residents. The actions record the quotas. The sports and culture route describes the three nominators collectively. |
| I §4(3) | The residual route concerns seats outside the two preceding classes. Corporate voting is the default. For positions 4.2, 4.3, 4.4 and 5.2, distinguish permission to use individual voters from the procedure used. Elected candidates require five or more nominators from the subsector. The nomination cap concerns each voter. The election uses a secret ballot. |
| I §5 | Conveners call meetings as needed. The chief convener must be an EC member holding an office of state leadership and designates conveners in each sector. |

A table match verifies **prescribed seats**, irrespective of occupancy. The three routes of return need separate evidence. See [the CMAB composition tables](https://www.cmab.gov.hk/improvement/en/ceo-ele-committee/index.html) and [Cap. 569, Schedule, sections 2, 5I, 5L and 5M](https://www.elegislation.gov.hk/hk/cap569) for the statutory detail. In particular, `localRegistrationRequirementsMet` covers other offices, numerical limits, personal eligibility and disqualifications. A connection alone does not settle registration.

The Chinese text in I §4(3) refers to five nominators. The [2026 election brief in Chinese](https://www.elections.gov.hk/ecss2026/chi/brief.html) and [English](https://www.elections.gov.hk/ecss2026/eng/brief.html) describe five as the minimum and tie the voter cap to the seats being filled by election in that subsector at that poll. The rule states this cap as a duty of the voter. The program does not derive the number of elective vacancies from the seat table.

選委會共 1,500 席，每界別 300 席。界別分組的序號按附件一第 3 條各界別內的排列，由 1 重新起算。席位總數與實際需要選出的席位數目有別。第 4 條區分當然委員、提名委員及選任委員。登記在其他界別分組可能減少須以選舉產生的名額。投票人可提名的人數要按該次選舉的應選名額核實，不能直接套用分組總席位。指定職位、指定團體、資格、登記、出缺和補選詳情仍須查閱本地選舉法例及公告。

## Nominations, outcomes and qualification review · 提名、當選及資格審查

The constructor `nominations s` derives the EC total from five distinct eligible-nominator counts in the printed sector order. Supply a separate constituency voter count as in `nominations s (some 100)`. Omitting this argument leaves that count unknown. Raw inputs to I §6 and II §2 must reconcile `ecNominators` with the five numbers `sectorOneNominators` through `sectorFiveNominators`. The other two routes use `constituencyNominators` and the five sector counts.

| Route | Nomination count | Separate electoral question |
| --- | --- | --- |
| I §§6–7 · Chief Executive | At least 188 EC members, with at least 15 per sector | Secret ballot, one vote per member. The designate must exceed 750 votes. Appointment remains separate. |
| II §2 · EC constituency | 10–20 EC members, with 2–4 per sector | An eligible LegCo voter can be nominated. For a full election, the ballot must select 40. The highest 40 take the seats. |
| II §3 · Functional constituencies | 10–20 voters in that constituency plus 2–4 EC members per sector | Constituency voters elect from the list by secret ballot. |
| II §4 · Direct geographical elections | 100–200 voters in that constituency plus 2–4 EC members per sector | One secret vote per voter. The two highest candidates in each of ten constituencies take the seats. |

Each EC member has a separate single-nomination limit in each route. The functional limit applies across those constituencies, as does the geographical limit across direct elections. For rank checks, supply one-based `rankByVotes`, `seatsToFill`, presence on the nomination list and a settled ordering. Leave `orderingSettled` unknown if an unresolved tie affects the result. Eligibility, duplicate identities, ballot defects, ties and local by-election procedures need other evidence. [The 2025 election overview](https://www.elections.gov.hk/legco2025/eng/overview.html) illustrates further qualifications beyond the annex counts.

Under II §§1–4, 40 EC seats, 30 functional seats and 20 direct geographical seats make 90. The EC is the Annex I committee. The key `functionalNumber` uses **the separate 28-entry list in II §3**. Labour is number 27 with three seats. Each other constituency has one. Individual voters elect in positions 2, 19–23, 25, 26 and 28. The remainder use eligible corporate voters. Both II §3 and I §4 distinguish a representative body specified by law from the additional three continuous years of operation required of an association or enterprise after qualification. Supply completed years, and whether an electoral-law exception applies.

In I §8 and II §5 the Candidate Eligibility Review Committee (CERC) reviews eligibility. The Committee for Safeguarding National Security makes findings on upholding the Basic Law and allegiance on the basis of the specified police review. A finding of failure on either requirement calls for an opinion to the CERC. The `proceedings` restriction requires the relevant candidacy, a CERC eligibility decision and evidence that the decision was made pursuant to that opinion. A result of `outside` cannot establish that litigation is otherwise available. I §9 and II §6 separately call for lawful measures against manipulating or undermining elections.

四種選舉途徑分別計算每名選委的提名上限。功能團體及分區直選各自的選委提名限制適用於整個類別。功能團體序號按附件二第 3 條的 28 個界別排列。第 27 項勞工界有三席。第 2、19 至 23、25、26、28 項由個人選民選出。團體或企業取得有關資格後的持續運作年期和法例例外須分別輸入。

附件一第 8 條及附件二第 5 條分開處理資格審查、國安委的判斷、審查意見書及資審會的決定。只有在資審會根據該意見書作出有關資格確認決定時，程式才顯示該項不得提起訴訟的規則適用。若欠缺這一關係的證據，結果是 `unknown`。程式也不會憑此判定其他訴訟途徑是否可行。

## Voting, amendment and proofs · 表決、修改及證明

II §7 applies unless the Basic Law otherwise provides. The ordinary government-bill test counts all members present. An individual member’s motion, bill or amendment to a government bill requires separate majorities in the EC group and the combined functional and geographical group. The model assumes a full 90-seat Council and a plenary quorum of 45 under [Article 75](https://www.basiclaw.gov.hk/tc/basiclaw/chapter4.html). Count the President if present and include abstainers. The [arithmetic guide](ANNEX.md) covers examples and procedural sources.

For the split vote, `membersPresent` must equal `ecPresent` plus `otherPresent`. An inconsistent sum fails that test. A missing part leaves the sum unknown. A zero denominator or a numerator exceeding its denominator gives an unknown ratio. Other established conditions can still settle the overall outcome. For special procedures, check `government-procedure` or `member-procedure` first. The threshold rows separately test the actual counts, so a failed trigger yields `outside` even if another procedure applies.

I §10 and II §8 place the respective amendment powers with the NPC Standing Committee and require it to seek views from Hong Kong’s different sectors before amendment. The model keeps these procedures separate from a regional Basic Law amendment bill under Article 159.

`AnnexChecks` proves coverage of the numbered paragraphs, checks all 40 printed EC seat allocations against [the earlier transcription](../HKLaw/Annex.lean), and checks the electorate and seat categories for all 28 functional constituencies. Seven general proofs connect the four nomination tests, the CE voting threshold and the two plenary procedures to the arithmetic functions. Voting agreement assumes consistent tallies and positive denominators for the relevant groups. The synthetic examples test exceptions, missing inputs, inconsistent totals and changeover dates. These checks establish properties of the encoded readings. They do not verify the official source transcription, determine eligibility or certify a real election.

附件二第 7 條以《基本法》沒有另作規定為前提。分組表決時，兩組出席人數之和須等於出席總人數。表決模型假設 90 席全數有人出任，全體會議法定人數為 45 人，分母包括在席主席和棄權者。選委會組別和功能團體與分區直選合併組別各須過半數。附件一第 10 條和附件二第 8 條另訂修改權及聽取意見程序。證明只核對已編寫的規則和輸入之間的關係。選民身分、選舉資格、投票有效性及個別選舉結果須另行核實。
