import HKLaw.References

/-!
# Selected gates in the Basic Law of the Hong Kong SAR

The predicates test only the stated facts. They do not confer office,
establish nationality or residence from raw evidence, pass a bill, or
determine whether an exercise of discretion was lawful.
Text and pinpoints (Cap. A101, 1 July 1997 edition in the 7 December 2026 release):
https://www.basiclaw.gov.hk/en/basiclaw/chapter3.html · https://www.basiclaw.gov.hk/tc/basiclaw/chapter3.html
https://www.basiclaw.gov.hk/en/basiclaw/chapter4.html · https://www.basiclaw.gov.hk/tc/basiclaw/chapter4.html
and https://www.basiclaw.gov.hk/en/basiclaw/chapter8.html · https://www.basiclaw.gov.hk/tc/basiclaw/chapter8.html
-/

namespace HKLaw.Constitution

/-! ## Article 24(2)(1)–(6) · six permanent-residence categories · 永久性居民的六類資格

Paired statutory text (`Cap. A101`, `BL24`, 1 July 1997 edition):
- EN: "The permanent residents of the Hong Kong Special Administrative Region
  shall be: (1) Chinese citizens born in Hong Kong before or after the
  establishment of the Hong Kong Special Administrative Region; (2) Chinese
  citizens who have ordinarily resided in Hong Kong for a continuous period of
  not less than seven years before or after the establishment of the Hong Kong
  Special Administrative Region; (3) Persons of Chinese nationality born outside
  Hong Kong of those residents listed in categories (1) and (2); (4) Persons not
  of Chinese nationality who have entered Hong Kong with valid travel documents,
  have ordinarily resided in Hong Kong for a continuous period of not less than
  seven years and have taken Hong Kong as their place of permanent residence
  before or after the establishment of the Hong Kong Special Administrative
  Region; (5) Persons under 21 years of age born in Hong Kong of those residents
  listed in category (4) before or after the establishment of the Hong Kong
  Special Administrative Region; and (6) Persons other than those residents
  listed in categories (1) to (5), who, before the establishment of the Hong
  Kong Special Administrative Region, had the right of abode in Hong Kong only."
- ZH: 「香港特別行政區永久性居民為：(一) 在香港特別行政區成立以前或以後在香港出生的中國公民；
  (二) 在香港特別行政區成立以前或以後在香港通常居住連續七年以上的中國公民；(三) 第(一)、(二)
  兩項所列居民在香港以外所生的中國籍子女；(四) 在香港特別行政區成立以前或以後持有效旅行證件
  進入香港、在香港通常居住連續七年以上並以香港為永久居住地的非中國籍的人；(五) 在香港特別行政區
  成立以前或以後第(四)項所列居民在香港所生的未滿二十一周歲的子女；(六) 第(一)至(五)項所列居民
  以外在香港特別行政區成立以前只在香港有居留權的人。」

Each factual or interpretive premise is supplied explicitly by the caller.
In particular, whether a parent had the required status at the legally
relevant time (see the 26 June 1999 interpretation on category (3)),
whether a non-Chinese applicant's seven-year continuous ordinary residence
immediately precedes the application under category (4) (see Fateh Muhammad
v Commissioner of Registration (2001) 4 HKCFAR 278), when a parent first held
category (4) permanent residence under category (5) (see Immigration Ordinance
(Cap. 115), Schedule 1, paragraph 2(e) and Immigration Department guidance,
https://www.immd.gov.hk/eng/residents/immigration/roa/eligible-position-non-chinese.html:
at the child's birth (`some 0`) or at any later time before the child attains
21 (`some k` with `k ≤ age < 21`), modeled in whole years so sub-year ordering
within the same year of age is outside this model), and whether
permanent-home intention is established are external inputs.
-/

structure ResidenceFacts where
  chineseCitizen : Bool
  bornInHongKong : Bool
  sevenYearsContinuous : Bool
  immediatelyPrecedingApplication : Bool
  parentIn1Or2AtQualifyingTime : Bool
  enteredWithValidDocument : Bool
  hongKongPermanentHome : Bool
  parentIn4SinceChildAge : Option Nat
  age : Nat
  pre1997HongKongOnlyAbode : Bool
  deriving Repr, DecidableEq

def cat24_1 (f : ResidenceFacts) : Bool :=
  f.chineseCitizen && f.bornInHongKong

def cat24_2 (f : ResidenceFacts) : Bool :=
  f.chineseCitizen && f.sevenYearsContinuous

def cat24_3 (f : ResidenceFacts) : Bool :=
  f.chineseCitizen && !f.bornInHongKong && f.parentIn1Or2AtQualifyingTime

def cat24_4 (f : ResidenceFacts) : Bool :=
  !f.chineseCitizen && f.enteredWithValidDocument &&
    f.sevenYearsContinuous && f.immediatelyPrecedingApplication &&
    f.hongKongPermanentHome

def parentQualifiedFor24_5 (f : ResidenceFacts) : Bool :=
  match f.parentIn4SinceChildAge with
  | none => false
  | some acquiredAge => decide (acquiredAge ≤ f.age)

def cat24_5 (f : ResidenceFacts) : Bool :=
  decide (f.age < 21) && f.bornInHongKong && parentQualifiedFor24_5 f

/-- Category (6) expressly excludes persons listed in categories (1) to (5). -/
def cat24_6 (f : ResidenceFacts) : Bool :=
  !(cat24_1 f || cat24_2 f || cat24_3 f || cat24_4 f || cat24_5 f) &&
    f.pre1997HongKongOnlyAbode

def category24 (n : Nat) (f : ResidenceFacts) : Bool :=
  match n with
  | 1 => cat24_1 f
  | 2 => cat24_2 f
  | 3 => cat24_3 f
  | 4 => cat24_4 f
  | 5 => cat24_5 f
  | 6 => cat24_6 f
  | _ => false

def permanentResident24 (f : ResidenceFacts) : Bool :=
  cat24_1 f || cat24_2 f || cat24_3 f || cat24_4 f || cat24_5 f || cat24_6 f

theorem category24_domain {n : Nat} {f : ResidenceFacts}
    (h : category24 n f = true) :
    resolve (.category 24 2 n) = .indexed := by
  match n with
  | 1 | 2 | 3 | 4 | 5 | 6 => rfl
  | 0 => simp [category24] at h
  | k + 7 => simp [category24] at h

theorem cat24_1_and_3_disjoint (f : ResidenceFacts) :
    (cat24_1 f && cat24_3 f) = false := by
  rcases f with ⟨c, b, _, _, _, _, _, _, _, _⟩
  cases c <;> cases b <;> rfl

theorem cat24_6_disjoint {f : ResidenceFacts} (h : cat24_6 f = true) :
    cat24_1 f = false ∧ cat24_2 f = false ∧ cat24_3 f = false ∧
      cat24_4 f = false ∧ cat24_5 f = false := by
  simp only [cat24_6, Bool.and_eq_true, Bool.not_eq_true', Bool.or_eq_false_iff] at h
  exact ⟨h.1.1.1.1.1, h.1.1.1.1.2, h.1.1.1.2, h.1.1.2, h.1.2⟩

/-- Turning 21 ends category (5); continued status then depends on an
independent category such as category (4). -/
theorem cat24_5_age_transition :
    let childAt20 : ResidenceFacts :=
      ⟨false, true, false, false, false, false, false, some 0, 20, false⟩
    let adultWithout4 : ResidenceFacts := { childAt20 with age := 21 }
    let adultWith4 : ResidenceFacts :=
      { adultWithout4 with
        enteredWithValidDocument := true,
        sevenYearsContinuous := true,
        immediatelyPrecedingApplication := true,
        hongKongPermanentHome := true }
    cat24_5 childAt20 = true ∧ permanentResident24 childAt20 = true ∧
    cat24_5 adultWithout4 = false ∧ permanentResident24 adultWithout4 = false ∧
    cat24_4 adultWith4 = true ∧ permanentResident24 adultWith4 = true := by
  decide

/-- Under Article 24(2)(4), a non-Chinese applicant's seven years of
continuous ordinary residence must immediately precede the application,
unlike category (2) for Chinese citizens. -/
theorem cat24_4_requires_immediate_precedence :
    let currentSevenYears : ResidenceFacts :=
      ⟨false, false, true, true, false, true, true, none, 35, false⟩
    let earlierSevenYearsOnly : ResidenceFacts :=
      { currentSevenYears with immediatelyPrecedingApplication := false }
    let chineseEarlierSevenYears : ResidenceFacts :=
      { earlierSevenYearsOnly with chineseCitizen := true }
    cat24_4 currentSevenYears = true ∧
    permanentResident24 currentSevenYears = true ∧
    cat24_4 earlierSevenYearsOnly = false ∧
    permanentResident24 earlierSevenYearsOnly = false ∧
    cat24_2 chineseEarlierSevenYears = true := by
  decide

/-- Under Article 24(2)(5) (and Cap. 115, Schedule 1, para. 2(e)), a parent
acquiring category (4) permanent residence after the child's birth and before
the child turns 21 qualifies the child until age 21. -/
theorem cat24_5_parent_after_birth :
    let base : ResidenceFacts :=
      ⟨false, true, false, false, false, false, false, some 10, 9, false⟩
    let atAcquisition : ResidenceFacts := { base with age := 10 }
    let beforeTwentyOne : ResidenceFacts := { base with age := 20 }
    let atTwentyOne : ResidenceFacts := { base with age := 21 }
    let parentAcquiresAt21 : ResidenceFacts :=
      { base with parentIn4SinceChildAge := some 21, age := 20 }
    let parentAcquiresAt21Now21 : ResidenceFacts :=
      { parentAcquiresAt21 with age := 21 }
    let noQualifiedParent : ResidenceFacts :=
      { base with parentIn4SinceChildAge := none, age := 20 }
    cat24_5 base = false ∧ permanentResident24 base = false ∧
    cat24_5 atAcquisition = true ∧ permanentResident24 atAcquisition = true ∧
    cat24_5 beforeTwentyOne = true ∧ permanentResident24 beforeTwentyOne = true ∧
    cat24_5 atTwentyOne = false ∧ permanentResident24 atTwentyOne = false ∧
    cat24_5 parentAcquiresAt21 = false ∧ permanentResident24 parentAcquiresAt21 = false ∧
    cat24_5 parentAcquiresAt21Now21 = false ∧ permanentResident24 parentAcquiresAt21Now21 = false ∧
    cat24_5 noQualifiedParent = false ∧ permanentResident24 noQualifiedParent = false := by
  decide

/-! ## Articles 44, 55, 61 and 71 · office qualifications -/

/-- Residence is a continuous period of ordinary residence in Hong Kong,
already established in completed years. Nationality and residence are inputs. -/
structure Facts where
  chineseCitizen : Bool
  permanentResident : Bool
  foreignRightOfAbode : Bool
  age : Nat
  residence : Nat
  deriving Repr, DecidableEq

def sharedStatus (p : Facts) : Bool :=
  p.chineseCitizen && p.permanentResident && !p.foreignRightOfAbode

def chiefExecutive44 (p : Facts) : Bool :=
  sharedStatus p && decide (40 ≤ p.age ∧ 20 ≤ p.residence)

def principalOfficial61 (p : Facts) : Bool :=
  sharedStatus p && decide (15 ≤ p.residence)

/-- Membership is required in addition to the shared personal qualifications.
Election by members is a separate act, outside this predicate. -/
def president71 (p : Facts) (member : Bool) : Bool :=
  member && chiefExecutive44 p

theorem article44_implies_article61 {p : Facts} (h : chiefExecutive44 p = true) :
    principalOfficial61 p = true := by
  simp only [chiefExecutive44, principalOfficial61, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  exact ⟨h.1, by omega⟩

theorem president_qualification_iff (p : Facts) (member : Bool) :
    president71 p member = true ↔ member = true ∧ chiefExecutive44 p = true := by
  simp [president71]

theorem qualification_separation :
    principalOfficial61 ⟨true, true, false, 40, 19⟩ = true ∧
    chiefExecutive44 ⟨true, true, false, 40, 19⟩ = false ∧
    chiefExecutive44 ⟨true, true, false, 40, 20⟩ = true ∧
    chiefExecutive44 ⟨true, true, true, 40, 20⟩ = false := by decide

/-! ## Articles 49, 67, 73(9), 79(6)–(7), 159 · distinct denominators -/

/-- Include a positive denominator and reject impossible affirmative counts. -/
def twoThirds (denominator yes : Nat) : Bool :=
  decide (0 < denominator ∧ yes ≤ denominator ∧ 2 * denominator ≤ 3 * yes)

theorem twoThirds_iff (n yes : Nat) :
    twoThirds n yes = true ↔ 0 < n ∧ yes ≤ n ∧ (2 * n + 2) / 3 ≤ yes := by
  simp only [twoThirds, decide_eq_true_eq]
  omega

theorem twoThirds_monotone {n a b : Nat} (h : twoThirds n a = true)
    (more : a ≤ b) (valid : b ≤ n) : twoThirds n b = true := by
  simp only [twoThirds, decide_eq_true_eq] at h ⊢
  omega

/-- Article 67. Count the union once, even if both characteristics apply. -/
def minorityCeiling67 (total nonChineseOrForeignAbode : Nat) : Bool :=
  decide (0 < total ∧ 5 * nonChineseOrForeignAbode ≤ total)

theorem ceiling_full_council (n : Nat) : minorityCeiling67 90 n = true ↔ n ≤ 18 := by
  simp only [minorityCeiling67, decide_eq_true_eq]
  omega

/-- Article 73(9), initiation threshold only. The evidential, procedural
and referral steps are not discharged by these counts. -/
def initiation73 (total signers : Nat) : Bool :=
  decide (0 < total ∧ signers ≤ total ∧ total ≤ 4 * signers)

theorem initiation_full_council (n : Nat) :
    initiation73 90 n = true ↔ 23 ≤ n ∧ n ≤ 90 := by
  simp only [initiation73, decide_eq_true_eq]
  omega

/-- Article 79(6)–(7) counts members present, subject here to a plenary
quorum under Article 75. Only the numerical part of the motion is tested. -/
def vote79 (total present yes : Nat) : Bool :=
  decide (present ≤ total ∧ total ≤ 2 * present) && twoThirds present yes

theorem full_threshold_suffices_for_present {total present yes : Nat}
    (attendance : present ≤ total) (votes : yes ≤ present)
    (h : twoThirds total yes = true) : vote79 total present yes = true := by
  simp only [vote79, twoThirds, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  omega

theorem denominators_matter :
    vote79 90 45 30 = true ∧ twoThirds 90 30 = false ∧
    vote79 90 44 44 = false ∧ twoThirds 90 59 = false ∧
    twoThirds 90 60 = true := by decide

/-- Article 159, only the three consents for submission by the HKSAR
delegation. Not a vote to enact an amendment of the Basic Law. -/
def localProposal159 (deputies deputiesYes members membersYes : Nat) (ce : Bool) : Bool :=
  twoThirds deputies deputiesYes && twoThirds members membersYes && ce

theorem proposal_requires_ce (d dy m my : Nat) :
    localProposal159 d dy m my false = false := by
  simp [localProposal159]

theorem proposal_local_thresholds (dy my : Nat) (ce : Bool) :
    localProposal159 36 dy 90 my ce = true ↔
      24 ≤ dy ∧ dy ≤ 36 ∧ 60 ≤ my ∧ my ≤ 90 ∧ ce = true := by
  simp only [localProposal159, twoThirds, Bool.and_eq_true, decide_eq_true_eq]
  constructor
  · intro h
    exact ⟨by omega, by omega, by omega, by omega, h.2⟩
  · intro h
    exact ⟨by omega, h.2.2.2.2⟩

/-! ## Article 49 → 50 · incorporation of conditions and consequence

Limit the comparison to a returned original bill passed again, followed
by refusal to sign. The budget/other important bill branch in Article 50
does not pass through Article 49. The result is a permission, not an order.
-/

structure BillFacts where
  originalReturned : Bool
  allMembers : Nat
  votedForAgain : Nat
  refusedSignature : Bool
  noConsensusAfterConsultations : Bool
  executiveCouncilConsulted : Bool
  alreadyDissolvedThisTerm : Bool
  deriving Repr, DecidableEq

def billTrigger (f : BillFacts) : Bool :=
  f.originalReturned && twoThirds f.allMembers f.votedForAgain && f.refusedSignature

def dissolutionConditions (f : BillFacts) : Bool :=
  f.noConsensusAfterConsultations && f.executiveCouncilConsulted && !f.alreadyDissolvedThisTerm

def dissolutionRoute (reading : Reading) (f : BillFacts) : Bool :=
  reading.permits (billTrigger f) (dissolutionConditions f)

theorem no_repeat_dissolution (f : BillFacts) (used : f.alreadyDissolvedThisTerm = true) :
    dissolutionRoute .ground f = false := by
  simp [dissolutionRoute, Reading.permits, dissolutionConditions, used]

theorem ground_needs_both_consultations {f : BillFacts}
    (h : dissolutionRoute .ground f = true) :
    f.noConsensusAfterConsultations = true ∧ f.executiveCouncilConsulted = true := by
  simp only [dissolutionRoute, Reading.permits, dissolutionConditions, Bool.and_eq_true] at h
  exact h.2.1

theorem dissolution_counterfactual :
    let f : BillFacts := ⟨true, 90, 60, true, true, true, true⟩
    dissolutionRoute .ground f = false ∧ dissolutionRoute .consequence f = true := by decide

/-! ## Articles 50 and 52 · dissolution triggers and post-dissolution resignation · 解散立法會與辭職條件

Paired statutory text (`Cap. A101`, `BL50` and `BL52`, 1 July 1997 edition):
- EN (`Article 50`): "If the Chief Executive of the Hong Kong Special
  Administrative Region refuses to sign a bill passed the second time by the
  Legislative Council, or the Legislative Council refuses to pass a budget or
  any other important bill introduced by the government, and if consensus still
  cannot be reached after consultations, the Chief Executive may dissolve the
  Legislative Council. The Chief Executive must consult the Executive Council
  before dissolving the Legislative Council. The Chief Executive may dissolve
  the Legislative Council only once in each term of his or her office."
- ZH (`第五十條`): 「香港特別行政區行政長官如拒絕簽署立法會再次通過的法案或立法會拒絕通過政府
  提出的財政預算案或其他重要法案，經協商仍不能取得一致意見，行政長官可解散立法會。行政長官在
  解散立法會前，須徵詢行政會議的意見。行政長官在其一任任期內只能解散立法會一次。」
- EN (`Article 52`): "The Chief Executive of the Hong Kong Special
  Administrative Region must resign under any of the following circumstances:
  (1) When he or she loses the ability to discharge his or her duties as a
  result of serious illness or other reasons; (2) When, after the Legislative
  Council is dissolved because he or she twice refuses to sign a bill passed by
  it, the new Legislative Council again passes by a two-thirds majority of all
  the members the original bill in dispute, but he or she still refuses to sign
  it; and (3) When, after the Legislative Council is dissolved because it
  refuses to pass a budget or any other important bill, the new Legislative
  Council still refuses to pass the original bill in dispute."
- ZH (`第五十二條`): 「香港特別行政區行政長官如有下列情況之一者必須辭職：(一) 因嚴重疾病或其他
  原因無力履行職務；(二) 因兩次拒絕簽署立法會通過的法案而解散立法會，重選的立法會仍以全體議員
  三分之二多數通過所爭議的原案，而行政長官仍拒絕簽署；(三) 因立法會拒絕通過財政預算案或其他重要
  法案而解散立法會，重選的立法會繼續拒絕通過所爭議的原案。」

Article 50 covers two triggers: refusal to sign a returned bill passed a
second time under Article 49, and legislative refusal to pass a budget or
any other important government bill. Article 52(2) and (3) pair each
dissolution reason with its own post-election threshold. Whether a bill is
an "other important bill" or whether ability to discharge duties is lost
under Article 52(1) is supplied by the caller.
-/

inductive DissolutionCause where
  | returnedBillTwiceRefused
  | budgetOrImportantBillRefused
  deriving Repr, DecidableEq, BEq

def dissolution50 (cause : DissolutionCause) (returned : BillFacts)
    (budgetOrImportantRefused : Bool) : Bool :=
  let triggered := match cause with
    | .returnedBillTwiceRefused => billTrigger returned
    | .budgetOrImportantBillRefused => budgetOrImportantRefused
  triggered && dissolutionConditions returned

structure ResignationFacts where
  lostAbility52_1 : Bool
  priorDissolution : Option DissolutionCause
  originalBillPassedAgain : Bool
  newAllMembers : Nat
  newVotedFor : Nat
  stillRefusesSignature : Bool
  newCouncilRefusesOriginalBill : Bool
  deriving Repr, DecidableEq

def mustResign52 (f : ResignationFacts) : Bool :=
  f.lostAbility52_1 ||
    match f.priorDissolution with
    | none => false
    | some .returnedBillTwiceRefused =>
      f.originalBillPassedAgain && twoThirds f.newAllMembers f.newVotedFor &&
        f.stillRefusesSignature
    | some .budgetOrImportantBillRefused =>
      f.newCouncilRefusesOriginalBill

theorem resignation_without_illness_needs_dissolution (f : ResignationFacts)
    (able : f.lostAbility52_1 = false) (nonePrior : f.priorDissolution = none) :
    mustResign52 f = false := by
  simp [mustResign52, able, nonePrior]

/-- After one dissolution in the term, Article 50 bars a second dissolution
while Article 52(2) requires resignation if the new Council re-passes the
original bill by two-thirds of all members and signature is still refused. -/
theorem no_second_dissolution_at_52_2 (returned : BillFacts) (resign : ResignationFacts)
    (alreadyUsed : returned.alreadyDissolvedThisTerm = true)
    (cause : resign.priorDissolution = some .returnedBillTwiceRefused)
    (sameBill : resign.originalBillPassedAgain = true)
    (repassed : twoThirds resign.newAllMembers resign.newVotedFor = true)
    (refused : resign.stillRefusesSignature = true) :
    dissolution50 .returnedBillTwiceRefused returned false = false ∧
      mustResign52 resign = true := by
  constructor
  · simp [dissolution50, dissolutionConditions, alreadyUsed]
  · simp [mustResign52, cause, sameBill, repassed, refused]

theorem resignation_branch_contrasts :
    mustResign52 ⟨false, some .returnedBillTwiceRefused, true, 90, 59, true, false⟩ = false ∧
    mustResign52 ⟨false, some .returnedBillTwiceRefused, true, 90, 60, true, false⟩ = true ∧
    mustResign52 ⟨false, some .returnedBillTwiceRefused, false, 90, 60, true, false⟩ = false ∧
    mustResign52 ⟨false, some .returnedBillTwiceRefused, true, 90, 60, false, false⟩ = false ∧
    mustResign52 ⟨false, some .budgetOrImportantBillRefused, false, 90, 0, false, true⟩ = true ∧
    mustResign52 ⟨false, some .budgetOrImportantBillRefused, true, 90, 60, true, false⟩ = false := by
  decide

/-! ## Article 53(2) → 53(1) · importing only the acting order

The enumerated state avoids assuming that a vacant office has a temporarily
incapacitated incumbent. No claim is made about the appointment of a successor.
-/

inductive Situation where
  | inOffice
  | shortInability
  | vacant
  deriving Repr, DecidableEq, BEq

inductive Office where
  | administration
  | finance
  | justice
  deriving Repr, DecidableEq, BEq

def order53 : List Office := [.administration, .finance, .justice]

def vacancyOrder (reading : Reading) (s : Situation) : Option (List Office) :=
  reading.applyTo (s == .vacant) (s == .shortInability) order53

def actingOrder (s : Situation) : Option (List Office) :=
  if s == .shortInability then some order53 else vacancyOrder .consequence s

theorem condition_import_blocks_every_vacancy (s : Situation) :
    vacancyOrder .ground s = none := by
  cases s <;> decide

theorem vacancy_preserves_order :
    vacancyOrder .consequence .vacant = some [.administration, .finance, .justice] ∧
    actingOrder .vacant = actingOrder .shortInability := by decide

theorem acting_order_iff (s : Situation) :
    actingOrder s = some order53 ↔ s = .shortInability ∨ s = .vacant := by
  cases s <;> decide

/-- First available substantive office in the model. Availability is supplied,
not derived from leave, vacancy or the status of any acting appointee. -/
def actingOffice (s : Situation) (admin finance justice : Bool) : Option Office :=
  match actingOrder s with
  | none => none
  | some order => order.find? fun office =>
    match office with
    | .administration => admin
    | .finance => finance
    | .justice => justice

/-- Announcements of 12 March and 25 May 2005. See docs/REFERENCES.md.
No assumption about the availability of later officers is necessary. -/
theorem vacancy_practice_2005 (fin just : Bool) :
    actingOffice .vacant true fin just = some .administration ∧
    actingOffice .vacant false true just = some .finance := by
  cases fin <;> cases just <;> decide

theorem listed_order_exhausted (s : Situation) :
    actingOffice s false false false = none := by
  cases s <;> decide

/-! ## Article 74 · two-tier gate on bills introduced by members · 議員提出法律草案的雙重門檻

Paired statutory text (`Cap. A101`, `BL74`, 1 July 1997 edition):
- EN: "Members of the Legislative Council of the Hong Kong Special
  Administrative Region may introduce bills in accordance with the provisions of
  this Law and legal procedures. Bills which do not relate to public expenditure
  or political structure or the operation of the government may be introduced
  individually or jointly by members of the Council. The written consent of the
  Chief Executive shall be required before bills relating to government policies
  are introduced."
- ZH: 「香港特別行政區立法會議員根據本法規定並依照法定程序提出法律草案，凡不涉及公共開支或
  政治體制或政府運作者，可由立法會議員個別或聯名提出。凡涉及政府政策者，在提出前必須得到
  行政長官的書面同意。」

Article 74 separates three excluded subjects (public expenditure, political
structure and operation of the government) from a fourth subject (government
policies) that requires the Chief Executive's prior written consent. How a
particular draft bill is characterised on each subject is an input.
-/

structure MemberBill74 where
  compliesWithLawAndProcedure : Bool
  relatesToPublicExpenditure : Bool
  relatesToPoliticalStructure : Bool
  relatesToGovernmentOperation : Bool
  relatesToGovernmentPolicy : Bool
  writtenConsentOfCE : Bool
  deriving Repr, DecidableEq

def excludedSubject74 (b : MemberBill74) : Bool :=
  b.relatesToPublicExpenditure || b.relatesToPoliticalStructure ||
    b.relatesToGovernmentOperation

def memberMayIntroduce74 (b : MemberBill74) : Bool :=
  b.compliesWithLawAndProcedure && !excludedSubject74 b &&
    (!b.relatesToGovernmentPolicy || b.writtenConsentOfCE)

theorem memberMayIntroduce74_iff (b : MemberBill74) :
    memberMayIntroduce74 b = true ↔
      b.compliesWithLawAndProcedure = true ∧
      b.relatesToPublicExpenditure = false ∧
      b.relatesToPoliticalStructure = false ∧
      b.relatesToGovernmentOperation = false ∧
      (b.relatesToGovernmentPolicy = true → b.writtenConsentOfCE = true) := by
  rcases b with ⟨proc, exp, pol, op, govPol, consent⟩
  cases proc <;> cases exp <;> cases pol <;> cases op <;>
    cases govPol <;> cases consent <;> decide

theorem consent_cannot_cure_excluded_subject (b : MemberBill74)
    (barred : excludedSubject74 b = true) :
    memberMayIntroduce74 { b with writtenConsentOfCE := true } = false := by
  rcases b with ⟨proc, exp, pol, op, govPol, _⟩
  simp only [excludedSubject74] at barred
  simp [memberMayIntroduce74, excludedSubject74, barred]

/-- Collapsing the three barred subjects and government policy into one
combined subject flag loses the distinction that written consent resolves
only the policy branch. -/
theorem no_single_tier_subject_screen :
    ¬ ∃ screen : Bool → Bool → Bool,
      ∀ b : MemberBill74, b.compliesWithLawAndProcedure = true →
        screen (excludedSubject74 b || b.relatesToGovernmentPolicy) b.writtenConsentOfCE =
          memberMayIntroduce74 b := by
  rintro ⟨screen, h⟩
  let policyWithConsent : MemberBill74 := ⟨true, false, false, false, true, true⟩
  let expenditureWithConsent : MemberBill74 := ⟨true, true, false, false, false, true⟩
  have ok := h policyWithConsent rfl
  have blocked := h expenditureWithConsent rfl
  have clash : memberMayIntroduce74 policyWithConsent =
      memberMayIntroduce74 expenditureWithConsent :=
    ok.symm.trans blocked
  exact (by decide : memberMayIntroduce74 policyWithConsent ≠
    memberMayIntroduce74 expenditureWithConsent) clash

/-! ## Articles 88–90 · distinct judicial procedures -/

inductive JudicialPost where
  | chiefJustice
  | otherCFA
  | highCourtChiefJudge
  | otherJudge
  deriving Repr, DecidableEq, BEq

def needsEndorsement90 (post : JudicialPost) : Bool := post != .otherJudge

/-- Composition only, excluding the identity of the appointing authority
and all other predicates for investigation, recommendation and removal. -/
def tribunalSize89 (post : JudicialPost) (localJudges : Nat) : Bool :=
  if post == .chiefJustice then decide (5 ≤ localJudges) else decide (3 ≤ localJudges)

theorem tribunal_floor (post : JudicialPost) (n : Nat)
    (h : tribunalSize89 post n = true) : 3 ≤ n := by
  unfold tribunalSize89 at h
  split at h <;> simp only [decide_eq_true_eq] at h <;> omega

theorem chief_judges_distinguished :
    needsEndorsement90 .chiefJustice = true ∧
    needsEndorsement90 .highCourtChiefJudge = true ∧
    tribunalSize89 .chiefJustice 4 = false ∧
    tribunalSize89 .chiefJustice 5 = true ∧
    tribunalSize89 .highCourtChiefJudge 3 = true := by decide

end HKLaw.Constitution
