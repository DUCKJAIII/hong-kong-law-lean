# Counting votes under the 2021 annexes · 附件一及附件二的票數規則

**Can 70 votes out of 90 fail the split majority test?** In the count model, yes. Suppose all 90 members attend and the President belongs to the Election Committee group and abstains. If 20 of that group’s 40 members support the motion, the group is tied. Even unanimous support from the other 50 members leaves the motion short. At 71 votes in favour, both groups must have majorities for every attendance pattern within the model’s limits.

The President’s group can change this bound. If the President belongs to the combined functional and geographical group and abstains, that group can supply at most 49 votes. Now 70 affirmative votes guarantee both majorities. At 69, the split can still be 20 and 49. [HKLaw/Annex.lean](../HKLaw/Annex.lean) proves these numerical bounds. The examples are hypothetical.

> 假設立法會全體 90 名議員出席，主席屬選舉委員會界別並不投票，議員提出的一般議案即使有 70 票贊成，仍可能因其中一組只得半數支持而未能通過。按此模型，71 票贊成足以保證兩組各自過半數。若主席屬另一組並不投票，這個保證所需的票數則降至 70 票。

## Try it in Lean

After `lake build`, open a Lean file in the project and evaluate the following.

```lean
import HKLaw.Annex
open HKLaw.Annex

-- Attendance in the two groups, then votes in favour in the same order.
#eval governmentPass ⟨40, 50, 20, 50⟩  -- true
#eval memberPass     ⟨40, 50, 20, 50⟩  -- false
#eval memberPass     ⟨40, 50, 21, 50⟩  -- true

-- Chief Executive nominations in sectors I to V.
#eval ceNomination ⟨128, 15, 15, 15, 15⟩  -- true
#eval ceNomination ⟨129, 15, 15, 15, 14⟩  -- false
#eval ceVote 750                          -- false
#eval ceVote 751                          -- true

#print axioms seventy_one_guarantees_split
#print axioms ce_at_most_seven
```

## Who counts as present?

The model assumes a plenary meeting of a Council with 90 members. The first voting group comprises the 40 members returned by the Election Committee. The other group combines 30 functional and 20 geographical constituency members. The tally includes the President when present, people who abstain and anyone else present who does not vote. A majority requires **more than half of those present**. A tie fails. See [Article 75](https://www.basiclaw.gov.hk/en/basiclaw/chapter4.html), [Rule 17](https://www.legco.gov.hk/general/english/procedur/content/rop.pdf#page=22), [Rules 46 and 49](https://www.legco.gov.hk/en/legco-business/useful-information/legco-procedures/rules-of-procedure-j.html) and [the Council’s discussion of the President’s vote, §7.125](https://www.legco.gov.hk/general/english/procedur/companion/chapter_7/chapter_7.html).

| At the division | Ordinary government bill | Ordinary member’s proposal |
| --- | --- | --- |
| 44 or fewer present | Below quorum | Below quorum |
| 20 and 25 present | 23 yes overall | 11 and 13 yes |
| 40 and 50 present | 46 yes overall | 21 and 26 yes |

For a split vote, the minimum in each group is half its attendance rounded down, plus one. Two such majorities always imply an overall majority. The converse fails. The functions reject counts above group capacity and counts with more affirmative votes than people present. For an empty group, zero votes cannot satisfy a strict majority. The model does not decide whether such a division would be held.

The two tests apply to the ordinary procedures in [Annex II §7](https://www.basiclaw.gov.hk/en/basiclaw/annex2.html) and [Rule 46](https://www.legco.gov.hk/en/legco-business/useful-information/legco-procedures/rules-of-procedure-j.html). The member test covers motions, bills and amendments to government bills introduced by individual members. Special voting rules, vacancies, disqualifications, the separate quorum for a committee of the whole Council and the President’s personal voting choices are outside the model.

## Nominations and elections

Each `Sectors` input contains five counts in [Annex I](https://www.basiclaw.gov.hk/en/basiclaw/annex1.html) order. The 40 subsectors in §3 are grouped as 18, 10, 5, 5 and 2. Lean adds the allocations and checks that every sector has 300 seats, for a total of 1,500. The numbers describe the prescribed allocation. The model makes no assumption that every seat is occupied at a particular election.

| Numerical test | Required support | Source |
| --- | --- | --- |
| `ceNomination` | At least 188 in total and at least 15 in each of five sectors | Annex I §6 |
| `ceVote` | At least 751 valid votes in support, with 1,500 as the capacity limit | Annex I §7 |
| `ecNomination` | 10–20 Election Committee members in total and 2–4 per sector | Annex II §2 |
| `fcNomination` | 10–20 constituency voters plus 2–4 Election Committee members per sector | Annex II §3 |
| `gcNomination` | 100–200 constituency voters plus 2–4 Election Committee members per sector | Annex II §4 |
| `ecBallot` | Exactly 40 choices when all 40 Election Committee constituency seats are being filled | Annex II §2 |

Two consequences follow from the sector constraints.

* **At most seven Chief Executive candidates fit.** Each Election Committee member may nominate only one person. Eight candidates would need at least 1,504 different nominators. Seven allocations of 38, 38, 38, 37 and 37 nominations achieve the bound arithmetically, with at most 266 used in any sector. Lean proves this for arbitrary lists in `ce_at_most_seven` and supplies a witness in `ce_seven_fit`.
* **The aggregate limit for the Election Committee constituency follows from the five sector limits.** Five counts between 2 and 4 must sum to between 10 and 20. The proof `ec_nomination_iff` concerns the committee nominations only. Functional and geographical constituencies also require their own voter nominations.

Counts are assumed to represent eligible, distinct nominators in the appropriate categories. `ceSlate` checks the capacity needed for separate nominators across candidates. It cannot detect a duplicated identity in actual records. The tests omit qualification review, registration, detailed local electoral procedures, ballot defects beyond the choice count, and appointment by the Central People’s Government.

## Checks against public records

The inputs below were transcribed by hand. The Lean theorems reproduce the numerical outcomes, with the reported counts as inputs.

| Record | Input | Result |
| --- | --- | --- |
| [Chief Executive election, 8 May 2022](https://www.info.gov.hk/gia/general/202205/08/P2022050800325p.htm) | `ceVote 1416` | Clears 750 |
| [Nixie Lam’s flexible working amendment, 19 June 2024, p. 214](https://www.legco.gov.hk/yr2024/english/counmtg/hansard/cm20240619-translate-e.pdf#page=214) | `memberPass ⟨36, 49, 14, 26⟩` | Fails in the first group |
| [Lam Chun-sing’s amended motion, same sitting, p. 224](https://www.legco.gov.hk/yr2024/english/counmtg/hansard/cm20240619-translate-e.pdf#page=224) | `memberPass ⟨37, 49, 29, 35⟩` | Passes both groups |

The first division shows why abstentions matter. In the Election Committee group, 14 supported the amendment, one opposed it and 21 abstained. With 36 present it needed 19 affirmative votes.

## Text and dates

The Constitutional and Mainland Affairs Bureau publishes [附件一](https://www.basiclaw.gov.hk/tc/basiclaw/annex1.html) and [附件二](https://www.basiclaw.gov.hk/tc/basiclaw/annex2.html). Its [English Annex I](https://www.basiclaw.gov.hk/en/basiclaw/annex1.html) and [English Annex II](https://www.basiclaw.gov.hk/en/basiclaw/annex2.html) are marked as translations for information. See the Bureau’s [important notices](https://www.basiclaw.gov.hk/en/notices/index.html).

The 2021 revisions were adopted on 30 March and took effect on 31 March under Annex I §12 and Annex II §9. Annex I §11 separately governs the outgoing committee’s term. [LegCo’s procedural paper, paragraph 14](https://www.legco.gov.hk/records-of-amendments-to-house-rules/documents/hr1c-records-of-amendments-ec.pdf#page=100), links the new Council voting groups to the seventh term onwards. These functions model that composition and have no date selector.
