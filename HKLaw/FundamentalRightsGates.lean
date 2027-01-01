import HKLaw.ConstitutionalReview

/-!
# Fundamental rights gates in Basic Law Chapter III · 基本法第三章居民基本權利門檻

Models constitutional gates in Articles 26, 28, 35 (selected rights in the first
paragraph), 39(2) (reusing `HKLaw.ConstitutionalReview.screenRestriction39_2`),
and 40 of the Basic Law (`Cap. A101`, 1 July 1997 edition), with Article 25
retained explicitly as source context only:
- https://www.basiclaw.gov.hk/en/basiclaw/chapter3.html
- https://www.basiclaw.gov.hk/tc/basiclaw/chapter3.html

Substantive proportionality, ICCPR/ICESCR/labour-convention compatibility,
statutory electoral qualification to vote vs stand, and whether a right is a
"lawful traditional right" under Article 40 are external caller inputs.

Official source: `Cap. A101` (1 July 1997 edition).
HKeL release: `a06088fd2679d2bf48262ac6`.
Credit: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK. The Government of the Hong Kong Special Administrative Region and relevant organisations retain intellectual property rights in the data.
HKeL links: https://www.elegislation.gov.hk/hk/capA101!en and https://www.elegislation.gov.hk/hk/capA101!zh-Hant-HK
-/

namespace HKLaw.FundamentalRightsGates

open HKLaw.ConstitutionalReview
  (Restriction39 Restriction39Outcome satisfiesParagraph39_1
   screenRestriction39_2 restrictionPermitted39_2)

/-! ## Article 25 (source context only) · 法律面前一律平等（僅列原文背景）

Source context only — unmodelled (`Article 25`, `Cap. A101`, `BL25`, 1 July 1997 edition):
- EN: "Article 25 All Hong Kong residents shall be equal before the law."
- ZH: 「第二十五條 香港居民在法律面前一律平等。」
-/

/-! ## Article 26 · distinct eligibility to vote and to stand for election · 選舉權與被選舉權分立門檻

Paired statutory text (`Article 26`, `Cap. A101`, `BL26`, 1 July 1997 edition):
- EN: "Article 26 Permanent residents of the Hong Kong Special Administrative
  Region shall have the right to vote and the right to stand for election in
  accordance with law."
- ZH: 「第二十六條 香港特別行政區永久性居民依法享有選舉權和被選舉權。」
-/

/-- Electoral qualification facts under Article 26, separating statutory
qualification to vote from statutory qualification to stand for election
(which carry distinct age, residency, nomination, and disqualification rules in
local electoral ordinances). -/
structure ElectoralRightsFacts26 where
  permanentResident : Bool
  qualifiesToVoteInAccordanceWithLaw : Bool
  qualifiesToStandInAccordanceWithLaw : Bool
  deriving Repr, DecidableEq

def mayVote26 (f : ElectoralRightsFacts26) : Bool :=
  f.permanentResident && f.qualifiesToVoteInAccordanceWithLaw

def mayStand26 (f : ElectoralRightsFacts26) : Bool :=
  f.permanentResident && f.qualifiesToStandInAccordanceWithLaw

/-- Permanent residence is required for both rights, and a permanent resident
may qualify in accordance with law to vote (`true`) without qualifying to stand
(`false`). -/
theorem vote26_and_stand26_distinguished :
    mayVote26 ⟨false, true, true⟩ = false ∧
    mayStand26 ⟨false, true, true⟩ = false ∧
    mayVote26 ⟨true, true, false⟩ = true ∧
    mayStand26 ⟨true, true, false⟩ = false ∧
    mayVote26 ⟨true, true, true⟩ = true ∧
    mayStand26 ⟨true, true, true⟩ = true := by
  decide

/-! ## Article 28 · prohibitions protecting freedom of the person · 人身自由禁止事項觸發檢測

Paired statutory text (`Article 28`, `Cap. A101`, `BL28`, 1 July 1997 edition):
- EN: "Article 28 The freedom of the person of Hong Kong residents shall be
  inviolable. No Hong Kong resident shall be subjected to arbitrary or
  unlawful arrest, detention or imprisonment. Arbitrary or unlawful search of
  the body of any resident or deprivation or restriction of the freedom of the
  person shall be prohibited. Torture of any resident or arbitrary or unlawful
  deprivation of the life of any resident shall be prohibited."
- ZH: 「第二十八條 香港居民的人身自由不受侵犯。 香港居民不受任意或非法逮捕、拘留、監禁。禁止任
  意或非法搜查居民的身體、剝奪或限制居民的人身自由。禁止對居民施行酷刑、任意或非法剝奪居民
  的生命。」
-/

structure LibertyFacts28 where
  arbitraryOrUnlawfulArrestDetentionOrImprisonment : Bool
  arbitraryOrUnlawfulBodySearch : Bool
  arbitraryOrUnlawfulDeprivationOrRestrictionOfPerson : Bool
  torture : Bool
  arbitraryOrUnlawfulDeprivationOfLife : Bool
  deriving Repr, DecidableEq

/-- Reports `true` whenever any modelled prohibition in Article 28 is triggered. -/
def prohibitionTriggered28 (f : LibertyFacts28) : Bool :=
  f.arbitraryOrUnlawfulArrestDetentionOrImprisonment ||
  f.arbitraryOrUnlawfulBodySearch ||
  f.arbitraryOrUnlawfulDeprivationOrRestrictionOfPerson ||
  f.torture ||
  f.arbitraryOrUnlawfulDeprivationOfLife

/-- Companion compliance view: `true` iff no modelled Article 28 prohibition is triggered. -/
def noProhibitionTriggered28 (f : LibertyFacts28) : Bool :=
  !prohibitionTriggered28 f

theorem art28_prohibition_triggered_iff (f : LibertyFacts28) :
    prohibitionTriggered28 f = true ↔
      f.arbitraryOrUnlawfulArrestDetentionOrImprisonment = true ∨
      f.arbitraryOrUnlawfulBodySearch = true ∨
      f.arbitraryOrUnlawfulDeprivationOrRestrictionOfPerson = true ∨
      f.torture = true ∨
      f.arbitraryOrUnlawfulDeprivationOfLife = true := by
  rcases f with ⟨a, b, c, d, e⟩
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> decide

/-! ## Article 35 (first paragraph, selected rights) · 第三十五條第一款所列四項權利檢測

Paired statutory text (`Article 35`, `Cap. A101`, `BL35`, 1 July 1997 edition):
- EN: "Article 35 Hong Kong residents shall have the right to confidential
  legal advice, access to the courts, choice of lawyers for timely protection
  of their lawful rights and interests or for representation in the courts,
  and to judicial remedies. Hong Kong residents shall have the right to
  institute legal proceedings in the courts against the acts of the executive
  authorities and their personnel."
- ZH: 「第三十五條 香港居民有權得到秘密法律咨詢、向法院提起訴訟、選擇律師及時保護自己的合法權益
  或在法庭上為其代理和獲得司法補救。 香港居民有權對行政部門和行政人員的行為向法院提起訴訟。」

Scope note: `firstParagraphRightsSatisfied35` checks only the four rights listed
in the first paragraph of Article 35 (confidential legal advice, access to the
courts, choice of lawyers for timely protection or court representation, and
judicial remedies); judicial proceedings against executive authorities and their
personnel in the second paragraph are outside this four-field check.
-/

structure FirstParagraphFacts35 where
  confidentialLegalAdviceAvailable : Bool
  accessToCourtsAvailable : Bool
  choiceOfLawyersAvailable : Bool
  judicialRemediesAvailable : Bool
  deriving Repr, DecidableEq

/-- Checks availability of the four selected rights in the first paragraph of
Article 35. -/
def firstParagraphRightsSatisfied35 (f : FirstParagraphFacts35) : Bool :=
  f.confidentialLegalAdviceAvailable &&
  f.accessToCourtsAvailable &&
  f.choiceOfLawyersAvailable &&
  f.judicialRemediesAvailable

theorem art35_first_paragraph_conjunction (f : FirstParagraphFacts35) :
    firstParagraphRightsSatisfied35 f = true ↔
      f.confidentialLegalAdviceAvailable = true ∧
      f.accessToCourtsAvailable = true ∧
      f.choiceOfLawyersAvailable = true ∧
      f.judicialRemediesAvailable = true := by
  rcases f with ⟨a, b, c, d⟩
  cases a <;> cases b <;> cases c <;> cases d <;> decide

/-! ## Article 39(2) · reuse of `ConstitutionalReview.screenRestriction39_2` · 複用第三十九條第二款權利限制篩查

Reuses `HKLaw.ConstitutionalReview.Restriction39` and `screenRestriction39_2` so
that `restrictsEnjoyedRightOrFreedom = false` yields `.noRestrictionEngaged`
rather than conflating a measure that restricts no enjoyed right or freedom with
an impermissible restriction.
-/

/-- Delegates Article 39(2) screening directly to
`HKLaw.ConstitutionalReview.screenRestriction39_2`, preserving the initial check
for whether an enjoyed right or freedom is restricted at all. -/
def screenRestriction39 (r : Restriction39) : Restriction39Outcome :=
  screenRestriction39_2 r

theorem restriction39_preserves_engagement_and_covenant_gates :
    screenRestriction39 ⟨false, false, false, false, false⟩ = .noRestrictionEngaged ∧
    screenRestriction39 ⟨true, false, true, true, true⟩ = .lacksLegalPrescription ∧
    screenRestriction39 ⟨true, true, false, true, true⟩ = .contravenesParagraph39_1 ∧
    screenRestriction39 ⟨true, true, true, false, true⟩ = .contravenesParagraph39_1 ∧
    screenRestriction39 ⟨true, true, true, true, false⟩ = .contravenesParagraph39_1 ∧
    screenRestriction39 ⟨true, true, true, true, true⟩ = .permitted := by
  decide

theorem restriction39_permitted_iff (r : Restriction39) :
    screenRestriction39 r = .permitted ↔ restrictionPermitted39_2 r = true := by
  rcases r with ⟨eng, law, c1, c2, c3⟩
  cases eng <;> cases law <;> cases c1 <;> cases c2 <;> cases c3 <;> decide

/-! ## Article 40 · lawful traditional rights of indigenous inhabitants of the New Territories · 新界原居民合法傳統權益

Paired statutory text (`Article 40`, `Cap. A101`, `BL40`, 1 July 1997 edition):
- EN: "Article 40 The lawful traditional rights and interests of the
  indigenous inhabitants of the “New Territories” shall be protected by the
  Hong Kong Special Administrative Region."
- ZH: 「第四十條 “新界”原居民的合法傳統權益受香港特別行政區的保護。」
-/

structure IndigenousRightFacts40 where
  indigenousInhabitantOfNT : Bool
  externallyFoundLawfulTraditional : Bool
  deriving Repr, DecidableEq

def protectedUnder40 (f : IndigenousRightFacts40) : Bool :=
  f.indigenousInhabitantOfNT && f.externallyFoundLawfulTraditional

end HKLaw.FundamentalRightsGates
