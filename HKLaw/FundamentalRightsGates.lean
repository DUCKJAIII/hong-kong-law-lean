import Std

/-!
# Fundamental rights gates in Basic Law Chapter III · 基本法第三章居民基本權利門檻

Models constitutional gates in Articles 25, 26, 28, 35, 39(2), and 40 of the
Basic Law (`Cap. A101`, 1 July 1997 edition):
https://www.basiclaw.gov.hk/en/basiclaw/chapter3.html
https://www.basiclaw.gov.hk/tc/basiclaw/chapter3.html

Substantive proportionality, ICCPR/ICESCR/ILO compatibility, and whether a
right is a "lawful traditional right" under Article 40 are external inputs.

Official source: `Cap. A101` (1 July 1997 edition).
HKeL release: `a06088fd2679d2bf48262ac6`.
Credit: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK. The Government of the Hong Kong Special Administrative Region and relevant organisations retain intellectual property rights in the data.
HKeL links: https://www.elegislation.gov.hk/hk/capA101!en and https://www.elegislation.gov.hk/hk/capA101!zh-Hant-HK
-/

namespace HKLaw.FundamentalRightsGates

/-! ## Article 25 · equality before the law · 法律面前一律平等

Paired statutory text (`Article 25`, `Cap. A101`, `BL25`, 1 July 1997 edition):
- EN: "Article 25 All Hong Kong residents shall be equal before the law."
- ZH: 「第二十五條 香港居民在法律面前一律平等。」
-/

/-! ## Article 26 · right to vote and stand for election · 選舉權與被選舉權

Paired statutory text (`Article 26`, `Cap. A101`, `BL26`, 1 July 1997 edition):
- EN: "Article 26 Permanent residents of the Hong Kong Special Administrative
  Region shall have the right to vote and the right to stand for election in
  accordance with law."
- ZH: 「第二十六條 香港特別行政區永久性居民依法享有選舉權和被選舉權。」
-/

structure ElectoralRightsFacts26 where
  permanentResident : Bool
  qualifiesInAccordanceWithLaw : Bool
  deriving Repr, DecidableEq

def mayVoteAndStand26 (f : ElectoralRightsFacts26) : Bool :=
  f.permanentResident && f.qualifiesInAccordanceWithLaw

theorem vote26_requires_permanent_resident :
    mayVoteAndStand26 ⟨false, true⟩ = false ∧
    mayVoteAndStand26 ⟨true, false⟩ = false ∧
    mayVoteAndStand26 ⟨true, true⟩ = true := by
  decide

/-! ## Article 28 · freedom of the person · 人身自由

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
  arbitraryOrUnlawful : Bool
  torture : Bool
  arbitraryDeprivationOfLife : Bool
  deriving Repr, DecidableEq

def permittedUnder28 (f : LibertyFacts28) : Bool :=
  !f.arbitraryOrUnlawful && !f.torture && !f.arbitraryDeprivationOfLife

/-! ## Article 35 · confidential legal advice, access to courts, choice of lawyers · 秘密法律咨詢、訴訟權及選擇律師

Paired statutory text (`Article 35`, `Cap. A101`, `BL35`, 1 July 1997 edition):
- EN: "Article 35 Hong Kong residents shall have the right to confidential
  legal advice, access to the courts, choice of lawyers for timely protection
  of their lawful rights and interests or for representation in the courts,
  and to judicial remedies. Hong Kong residents shall have the right to
  institute legal proceedings in the courts against the acts of the executive
  authorities and their personnel."
- ZH: 「第三十五條 香港居民有權得到秘密法律咨詢、向法院提起訴訟、選擇律師及時保護自己的合法權益
  或在法庭上為其代理和獲得司法補救。 香港居民有權對行政部門和行政人員的行為向法院提起訴訟。」
-/

structure AccessToJusticeFacts35 where
  confidentialLegalAdviceAvailable : Bool
  accessToCourtsAvailable : Bool
  choiceOfLawyersAvailable : Bool
  judicialRemediesAvailable : Bool
  deriving Repr, DecidableEq

def accessSatisfied35 (f : AccessToJusticeFacts35) : Bool :=
  f.confidentialLegalAdviceAvailable && f.accessToCourtsAvailable &&
  f.choiceOfLawyersAvailable && f.judicialRemediesAvailable

theorem art35_access_and_counsel_conjunction (f : AccessToJusticeFacts35) :
    accessSatisfied35 f = true ↔
      f.confidentialLegalAdviceAvailable = true ∧
      f.accessToCourtsAvailable = true ∧
      f.choiceOfLawyersAvailable = true ∧
      f.judicialRemediesAvailable = true := by
  rcases f with ⟨a, b, c, d⟩
  cases a <;> cases b <;> cases c <;> cases d <;> decide

/-! ## Article 39(2) · dual restriction gate (prescribed by law + international covenants) · 國際公約及權利限制雙重門檻

Paired statutory text (`Article 39`, `Cap. A101`, `BL39`, 1 July 1997 edition):
- EN: "Article 39 The provisions of the International Covenant on Civil and
  Political Rights, the International Covenant on Economic, Social and
  Cultural Rights, and international labour conventions as applied to Hong
  Kong shall remain in force and shall be implemented through the laws of the
  Hong Kong Special Administrative Region. The rights and freedoms enjoyed by
  Hong Kong residents shall not be restricted unless as prescribed by law.
  Such restrictions shall not contravene the provisions of the preceding
  paragraph of this Article."
- ZH: 「第三十九條 《公民權利和政治權利國際公約》、《經濟、社會與文化權利的國際公約》和國際勞工
  公約適用於香港的有關規定繼續有效，通過香港特別行政區的法律予以實施。 香港居民享有的權利
  和自由，除依法規定外不得限制，此種限制不得與本條第一款規定抵觸。」
-/

structure RestrictionFacts39 where
  prescribedByLaw : Bool
  compliesWithICCPRAsApplied : Bool
  compliesWithICESCRAsApplied : Bool
  compliesWithILOAsApplied : Bool
  deriving Repr, DecidableEq

def restrictionPermitted39 (f : RestrictionFacts39) : Bool :=
  f.prescribedByLaw && f.compliesWithICCPRAsApplied &&
  f.compliesWithICESCRAsApplied && f.compliesWithILOAsApplied

theorem restriction39_requires_law_and_covenants (f : RestrictionFacts39) :
    restrictionPermitted39 f = true ↔
      f.prescribedByLaw = true ∧
      f.compliesWithICCPRAsApplied = true ∧
      f.compliesWithICESCRAsApplied = true ∧
      f.compliesWithILOAsApplied = true := by
  rcases f with ⟨l, c1, c2, c3⟩
  cases l <;> cases c1 <;> cases c2 <;> cases c3 <;> decide

/-- Being prescribed by law alone is insufficient under Article 39(2) if any
applicable international covenant protection is contravened. -/
theorem art39_law_alone_insufficient :
    restrictionPermitted39 ⟨true, false, true, true⟩ = false ∧
    restrictionPermitted39 ⟨true, true, false, true⟩ = false ∧
    restrictionPermitted39 ⟨true, true, true, false⟩ = false ∧
    restrictionPermitted39 ⟨false, true, true, true⟩ = false ∧
    restrictionPermitted39 ⟨true, true, true, true⟩ = true := by
  decide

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
