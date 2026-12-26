import Std

/-!
# Cap. 1 subsidiary legislation vetting, repeal savings and delegation · 第 1 章附屬法例審議、保留及轉授

Models selected structural rules in the Interpretation and General Clauses
Ordinance (`Cap. 1`, 31 July 2026 edition):
- `s. 23`: effects of repeal (no revival; accrued rights/proceedings preserved)
- `s. 34`: negative vetting (`28`-day window, extendable by `21` days)
- `s. 35`: positive vetting (LegCo approval required before taking effect)
- `s. 43`: delegation excludes subsidiary legislation and appeals unless expressly authorized
https://www.elegislation.gov.hk/hk/cap1/s23
https://www.elegislation.gov.hk/hk/cap1/s34
https://www.elegislation.gov.hk/hk/cap1/s35
https://www.elegislation.gov.hk/hk/cap1/s43

Official source: `Cap. 1` (31 July 2026 edition).
HKeL release: `a06088fd2679d2bf48262ac6`.
Credit: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK. The Government of the Hong Kong Special Administrative Region and relevant organisations retain intellectual property rights in the data.
HKeL links: https://www.elegislation.gov.hk/hk/cap1!en and https://www.elegislation.gov.hk/hk/cap1!zh-Hant-HK
-/

namespace HKLaw.Cap1SublegVetting

/-! ## Section 34 · negative vetting window · 先訂立後審議程序

Paired statutory text (`s. 34`, `Cap. 1`, `s34`, 31 July 2026 edition):
- EN: "34. Placing of subsidiary legislation before Legislative Council (1)
  All subsidiary legislation shall be laid on the table of the Legislative
  Council at the next sitting thereof after the publication in the Gazette of
  that subsidiary legislation. (2) Where subsidiary legislation has been laid
  on the table of the Legislative Council under subsection (1), the
  Legislative Council may, by resolution passed at a sitting of the
  Legislative Council held not later than 28 days after the sitting at which
  it was so laid, provide that such subsidiary legislation shall be amended in
  any manner whatsoever consistent with the power to make such subsidiary
  legislation, and if any such resolution is so passed the subsidiary
  legislation shall, without prejudice to anything done thereunder, be deemed
  to be amended as from the date of publication in the Gazette of such
  resolution. (3) If the period referred to in subsection (2) would but for
  this subsection expire— (a) after the last sitting before the end of a
  session or dissolution of the Legislative Council; but (Replaced 89 of 1993
  s. 17) (b) on or before the day of the second sitting of the Legislative
  Council in the next session, (Replaced 89 of 1993 s. 17) that period shall
  be deemed to extend to and expire on the day after that second sitting. (4)
  Before the expiry of the period referred to in subsection (2) or that period
  as extended by virtue of subsection (3), the Legislative Council may by
  resolution in relation to any subsidiary legislation specified therein— (a)
  in the case of the period referred to in subsection (2), extend that period
  to the first sitting of the Legislative Council held not earlier than the
  twenty-first day after the day of its expiry; (b) in the case where the
  period referred to in subsection (2) has been extended by virtue of
  subsection (3), extend that period as so extended to the first sitting of
  the Legislative Council held not earlier than the twenty-first day after the
  day of the second sitting in that next session. (Replaced 8 of 2002 s. 2)
  (5) Any resolution passed by the Legislative Council in accordance with this
  section shall be published in the Gazette not later than 14 days after the
  passing thereof or within such further period as the Chief Executive may
  allow in any particular case. (Amended 26 of 1998 s. 37) (6) In this
  section— sitting (會議), when used to calculate time, means the day on which
  the sitting commences and only includes a sitting at which subsidiary
  legislation is included on the order paper; subsidiary legislation (附屬法例)
  does not include a resolution of the Legislative Council. (Replaced 89 of
  1993 s. 17) (Replaced 39 of 1986 s. 2)"
- ZH: 「34. 向立法會提交附屬法例 (1) 所有附屬法例在憲報刊登後均須於隨後的一次立法會會議
  席上提交該會省覽。 (2) 凡附屬法例已根據第(1)款提交立法會會議席上省覽，在該次省覽
  的會議之後28天內舉行的會議上，立法會可藉通過決議，訂定將該附屬法例修訂，修訂方式不限，
  但須符合訂立該附屬法例的權力；此等決議一經通過，該附屬法例須當作由憲報刊登該決議之日起修
  訂，但已根據該附屬法例而作出的任何事情，其法律效力不受影響。 (3) 若第(2)款所指期
  限的屆滿日期(如非因本款規定)原應是 —— (a) 在立法會會期結束前或在立法會解散前的
  最後一次會議後；但 (由1993年第89號第17條代替) (b) 在立法會下一會期的第二
  次會議日或該日之前， (由1993年第89號第17條代替) 則該期限須視為延展至該第二次
  會議的翌日，並在該日屆滿。 (4) 立法會可於第(2)款所指的期限或憑藉第(3)款而延展
  的該期限屆滿之前，藉決議就其中指明的附屬法例 —— (a) (就第(2)款所指的期限而言)
  將該期限延展至在該期限屆滿之日後第21天或之後舉行的首次立法會會議； (b) (在第(2)
  款所指的期限已憑藉第(3)款而延展的情況下)將經如此延展的該期限延展至在該下一會期的第二
  次會議日後第21天或之後舉行的首次立法會會議。 (由2002年第8號第2條代替) (5)
  立法會按照本條通過的決議，須於通過後14日內在憲報刊登，或在特別情況下行政長官准許延展的
  期限內刊登。 (6) 在本條內 —— 附屬法例 (subsidiary legislation)
  不包括立法會的決議； 會議 (sitting)，用於計算時間時，只包括其議事程序表上載有
  附屬法例的會議，並指該會議開始當日。 (由1993年第89號第17條代替) (由1986
  年第39號第2條代替。由1998年第26號第37條修訂)」
-/

structure NegativeVettingFacts where
  laidOnLegCoTable : Bool
  daysSinceLaid : Nat
  extendedByResolution : Bool
  nextSittingCarryoverDays : Nat
  deriving Repr, DecidableEq

def vettingDeadlineDays34 (f : NegativeVettingFacts) : Nat :=
  if f.extendedByResolution then 28 + 21 + f.nextSittingCarryoverDays else 28

def amendableUnder34 (f : NegativeVettingFacts) : Bool :=
  f.laidOnLegCoTable && decide (f.daysSinceLaid ≤ vettingDeadlineDays34 f)

theorem vetting34_extension_window :
    amendableUnder34 ⟨true, 28, false, 0⟩ = true ∧
    amendableUnder34 ⟨true, 29, false, 0⟩ = false ∧
    amendableUnder34 ⟨true, 29, true, 0⟩ = true ∧
    amendableUnder34 ⟨true, 49, true, 0⟩ = true ∧
    amendableUnder34 ⟨true, 50, true, 0⟩ = false ∧
    amendableUnder34 ⟨false, 10, false, 0⟩ = false := by
  decide

/-! ## Section 35 · positive vetting approval gate · 先審議後訂立程序

Paired statutory text (`s. 35`, `Cap. 1`, `s35`, 31 July 2026 edition):
- EN: "35. Approval of Legislative Council to subsidiary legislation Where any
  Ordinance provides that subsidiary legislation shall be subject to the
  approval of the Legislative Council or of any other authority, or contains
  words to the like effect, then— (a) the subsidiary legislation shall be
  submitted for the approval of the Legislative Council or other authority;
  and (b) the Legislative Council may by resolution or the other authority may
  by order amend the whole or any part of the subsidiary legislation."
- ZH: 「35. 立法會對附屬法例的批准 凡條例訂定附屬法例須經立法會或其他主管當局批准，或載有效
  果相同的文字，則 —— (a) 該附屬法例須呈交立法會或該其他主管當局批准；及 (b) 
  立法會可藉決議，或該其他主管當局可藉命令，將該附屬法例全部或部分修訂。 (由1998年第
  26號第37條修訂)」
-/

structure PositiveVettingFacts where
  subjectToLegCoApproval : Bool
  approvedByResolution : Bool
  publishedInGazette : Bool
  deriving Repr, DecidableEq

def sublegEffective35 (f : PositiveVettingFacts) : Bool :=
  f.publishedInGazette && (!f.subjectToLegCoApproval || f.approvedByResolution)

theorem positive35_blocks_without_approval :
    sublegEffective35 ⟨true, false, true⟩ = false ∧
    sublegEffective35 ⟨true, true, true⟩ = true ∧
    sublegEffective35 ⟨true, true, false⟩ = false ∧
    sublegEffective35 ⟨false, false, true⟩ = true := by
  decide

/-! ## Section 23 · effect of repeal savings · 一般情形下廢除的效果

Paired statutory text (`s. 23`, `Cap. 1`, `s23`, 31 July 2026 edition):
- EN: "23. Effect of repeal generally Where an Ordinance repeals in whole or
  in part any other Ordinance, the repeal shall not— (a) revive anything not
  in force or existing at the time at which the repeal takes effect; (b)
  affect the previous operation of any Ordinance so repealed or anything duly
  done or suffered under any Ordinance so repealed; (c) affect any right,
  privilege, obligation or liability acquired, accrued or incurred under any
  Ordinance so repealed; (d) affect any penalty, forfeiture or punishment
  incurred in respect of any offence committed against any Ordinance so
  repealed; or (e) affect any investigation, legal proceeding or remedy in
  respect of any such right, privilege, obligation, liability, penalty,
  forfeiture or punishment as aforesaid; and any such investigation, legal
  proceeding or remedy may be instituted, continued or enforced, and any such
  penalty, forfeiture or punishment may be imposed, as if the repealing
  Ordinance had not been passed."
- ZH: 「23. 一般情形下廢除的效果 凡條例將另一條例全部或部分廢除，不得因此而 —— (a) 
  恢復任何在該項廢除生效時並無施行或並不存在的事情； (b) 影響該已廢除條例的過往實施，
  或影響根據該已廢除條例而經適當作出或容許的事情； (c) 影響根據該已廢除條例而獲取、產
  生或引致的權利、特權、義務或責任； (d) 影響因犯該已廢除條例內的罪項而引致的刑罰、沒
  收或懲罰；或 (e) 影響與上述權利、特權、義務、責任、刑罰、沒收或懲罰有關的調查、法律
  程序或補救事宜；而這些調查、法律程序或補救事宜可以着手進行、繼續或執行，這些刑罰、沒收或
  懲罰亦可以施行，一如該作廢除用的條例並未曾通過。」
-/

structure RepealSavingsFacts where
  rightOrLiabilityAccruedBeforeRepeal : Bool
  contraryIntentionAppears : Bool
  revivesUnenforcedProvision : Bool
  deriving Repr, DecidableEq

def rightSurvivesRepeal23 (f : RepealSavingsFacts) : Bool :=
  f.rightOrLiabilityAccruedBeforeRepeal && !f.contraryIntentionAppears

def revivalAllowed23 (f : RepealSavingsFacts) : Bool :=
  !f.revivesUnenforcedProvision || f.contraryIntentionAppears

theorem repeal23_preserves_accrued_rights :
    rightSurvivesRepeal23 ⟨true, false, true⟩ = true ∧
    rightSurvivesRepeal23 ⟨true, true, false⟩ = false ∧
    revivalAllowed23 ⟨true, false, true⟩ = false := by
  decide

/-! ## Section 43 · delegation exclusions · 指明公職人員的轉授權

Paired statutory text (`s. 43`, `Cap. 1`, `s43`, 31 July 2026 edition):
- EN: "43. Delegation by specified public officers (1) Where any Ordinance
  confers powers or imposes duties upon a specified public officer, such
  public officer may delegate any other public officer or the person for the
  time being holding any office designated by him to exercise such powers or
  perform such duties on his behalf, and thereupon, or from the date specified
  by such specified public officer, the person delegated shall have and may
  exercise such powers and perform such duties. (2) Nothing in subsection (1)
  shall authorize a specified public officer to delegate any person to make
  subsidiary legislation or to hear any appeal. (3) Where any Ordinance
  confers any power or imposes any duty upon a specified public officer and
  such power is exercised or such duty is performed by any other public
  officer, the specified public officer shall, unless the contrary is proved,
  be deemed to have delegated the latter public officer under subsection (1)
  to exercise the power or perform the duty. (4) In this section specified
  public officer (指明的公職人員) means the person for the time being holding any
  public office which has been specified, either generally or for the purposes
  of any particular Ordinance, under this section by the Chief Executive in
  Council by notice in the Gazette. (Amended 26 of 1998 s. 37)"
- ZH: 「43. 指明公職人員的轉授權 (1) 凡條例向指明的公職人員授予權力或委以職責，該人員可
  轉授給其他公職人員，亦可轉授給當時擔任他所指定職位的人，代他行使這些權力或執行這些職責；
  由轉授時開始，或由該指明的公職人員所指明的日期開始，獲轉授的人即掌有並可行使這些權力及須
  執行這些職責。 (2) 第(1)款並不授權指明的公職人員轉授權力給任何人以訂立附屬法例或
  聆訊上訴。 (3) 凡條例向指明的公職人員授予權力或委以職責，而該權力由另一公職人員行使，
  或該職責由另一公職人員執行，則除非相反證明成立，該指明的公職人員須視為已根據第(1)款轉
  授給該另一公職人員行使該權力或執行該職責。 (4) 本條所述的指明的公職人員 (specified
  public officer)即當時擔任指明公職的人，而該公職是行政長官會同行政會議為一
  般目的或為某一條例的施行，根據本條藉憲報公告而指明的。 (由1998年第26號第37條修
  訂)」
-/

inductive PowerKind where
  | administrative
  | makeSubsidiaryLegislation
  | hearAppeal
  deriving Repr, DecidableEq

structure DelegationFacts43 where
  kind : PowerKind
  expresslyAuthorizedToDelegate : Bool
  deriving Repr, DecidableEq

def delegableUnder43 (f : DelegationFacts43) : Bool :=
  match f.kind with
  | .administrative => true
  | .makeSubsidiaryLegislation | .hearAppeal => f.expresslyAuthorizedToDelegate

theorem delegation43_excludes_subleg_and_appeals :
    delegableUnder43 ⟨.administrative, false⟩ = true ∧
    delegableUnder43 ⟨.makeSubsidiaryLegislation, false⟩ = false ∧
    delegableUnder43 ⟨.hearAppeal, false⟩ = false ∧
    delegableUnder43 ⟨.makeSubsidiaryLegislation, true⟩ = true ∧
    delegableUnder43 ⟨.hearAppeal, true⟩ = true := by
  decide

end HKLaw.Cap1SublegVetting
