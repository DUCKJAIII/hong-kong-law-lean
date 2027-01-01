import HKLaw.AuthorityData
import HKLaw.Charter
import HKLaw.FineData
import HKLaw.RegistryData

/-!
# Public Health (Animals and Birds) (Trading and Breeding) Regulations (Cap. 139B) · 《公眾衞生(動物及禽鳥)(售賣及繁育)規例》(第139章，附屬法例B)

Source metadata:
- Edition: `2018-02-01` (`L.N. 64 of 2016`; `E.R. 1 of 2018`).
- Snapshot: `contribute/sample/139B.json.gz`, release `a06088fd2679d2bf48262ac6`.
- Credit: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK.
  The Government of the Hong Kong Special Administrative Region and relevant
  organisations retain intellectual property rights in the data.
- HKeL links:
  - `https://www.elegislation.gov.hk/hk/cap139B!en`
  - `https://www.elegislation.gov.hk/hk/cap139B!zh-Hant-HK`

## Verbatim statutory extracts · 法例原文節錄

- `reg. 2` (definitions of `animal trader` and `dog breeder`):
  - EN: `animal trader (動物售賣商) means a person who sells, or offers to sell, animals or birds, but does not include— (a) a person selling, or offering to sell, any animal or bird kept by the person as a pet or any of its offspring; or (b) a dog breeder;`
  - ZH: `動物售賣商 (animal trader)指出售(或要約出售)動物或禽鳥的人，但不包括 —— (a) 飼養動物或禽鳥作為寵物，並出售(或要約出售)該動物或禽鳥或其任何後代的人；或 (b) 狗隻繁育者；`
- `reg. 3`:
  - EN: `These regulations shall apply to— (a) all animals except cattle, sheep, goats and swine; and (b) all birds except poultry.`
  - ZH: `本規例適用於 —— (a) 所有動物，但牛隻、綿羊、山羊及豬除外；及 (b) 所有禽鳥，但家禽除外。`
- `reg. 4A`:
  - EN: `No person shall possess for sale any quail, with any other bird (other than a quail), at the same premises.`
  - ZH: `任何人不得在同一處所管有鵪鶉及其他並非鵪鶉的禽鳥以供出售。`
- `reg. 4AAB`:
  - EN: `A person holding a dog breeder licence in respect of any premises must not at any time keep at the premises a greater number of female dogs for breeding purposes than the number specified for the premises in the licence.`
  - ZH: `如某人就某處所持有繁育狗隻牌照，則在任何時間，該人不得為繁育狗隻，而在該處所飼養數目多於該牌照就該處所指明者的雌性狗隻。`
- `reg. 4B(1)–(4)`:
  - EN: `(1) No person may sell a dog to any person under the age of 16 years. (2) A person who contravenes paragraph (1) commits an offence and is liable on conviction to a fine at level 5. (3) It is a defence to a charge for an offence under paragraph (2) for a defendant to establish that, at the time the offence is alleged to have been committed, the defendant had reasonable cause to believe, and did believe, that the person to whom the dog was sold was not under the age of 16 years. (4) The defendant is taken to have established a fact that needs to be established for the defence if— (a) there is sufficient evidence to raise an issue with respect to that fact; and (b) the contrary is not proved by the prosecution beyond reasonable doubt.`
  - ZH: `(1) 任何人不得出售狗隻予未滿16歲人士。 (2) 任何人違反第(1)款，即屬犯罪，一經定罪，可處第5級罰款。 (3) 被控犯第(2)款所訂罪行的被告，如證明在被指稱犯該罪行時，有合理因由相信，並且確實相信，購買有關狗隻的人已滿16歲，即為免責辯護。 (4) 如有以下情況，援引上述免責辯護需證明的事實，視作已由被告證明 —— (a) 有足夠證據就該事實帶出爭論點；及 (b) 控方沒有在排除合理疑點下，證明情況相反。`
- `regs. 5B(2), (6), 5D, 5E(1), 5F(1), (4)–(5), 5G(1)–(2)`:
  - EN: `5B(2) For subsection (1)(a), the Director may specify up to 4 female dogs. ... 5B(6) An individual may at any time hold only 1 dog breeder licence (category A).` / `5D The Director may only grant 1 licence in respect of 1 premises.` / `5E(1) The Director must not grant a licence to an individual, or renew a licence held by an individual, unless— (a) the individual has attained the age of 18 years at the date of application for the licence; and (b) the individual satisfies the Director that the individual is a suitable person to hold the licence.` / `5G(2) The Director must not cancel a licence without first giving the licensee an opportunity of being heard.`
  - ZH: `5B(2) 就第(1)(a)款而言，署長可指明最多4頭雌性狗隻。 ... 5B(6) 任何個人在任何時間，只可持有1個甲類繁育狗隻牌照。` / `5D 署長只可就1個處所批給1個牌照。` / `5E(1) 除非符合以下情況，否則署長不得向任何個人批給牌照，或將任何個人持有的牌照續期 —— (a) 該人在申請牌照當日，已滿18歲；及 (b) 該人令署長信納，該人是持有該牌照的適當人選。` / `5G(2) 署長不得未經給予持牌人陳詞的機會，而取消其牌照。`
- `reg. 5H(1)–(11)`:
  - EN: `(1) This regulation does not apply in relation to a dog that is sold, or offered to be sold, under a licence. (2) A person must not sell, or offer to sell, a dog otherwise than under a one-off permit. ... (6) A one-off permit that is not used ceases to be valid on the expiry of the 6-month period beginning on the date on which the permit is granted. (7) The Director must not grant a one-off permit to an individual in respect of a dog unless— (a) the individual has attained the age of 18 years at the date of application for the permit; and (b) the individual has kept the dog for 4 consecutive months as a licensed keeper immediately before the date of application. (8) The Director may grant a maximum of 2 one-off permits to an individual within a period of 4 years beginning on the date the first of the permits for the period is granted. (9) For paragraph (8), a fresh 4-year period begins on the date a one-off permit is granted after a preceding 4-year period expires. (10) The holder of a one-off permit may surrender the permit by returning it to the Director before it is used, whether or not it has ceased to be valid. (11) For paragraphs (8) and (9), a one-off permit surrendered under paragraph (10) is not counted as a one-off permit.`
  - ZH: `(1) 本條不適用於根據牌照出售(或要約出售)的狗隻。 (2) 除非持有單次許可證，否則任何人不得出售(或要約出售)狗隻。 ... (6) 未經使用的單次許可證，在自批給日期起計的6個月期間屆滿時不再有效。 (7) 除非符合以下情況，否則不得就某狗隻向某名個人批給單次許可證 —— (a) 該人在申請許可證當日已滿18歲；及 (b) 該人已在緊接申請日期之前的連續4個月，以持牌飼養人的身分，飼養該狗隻。 (8) 署長於每段4年期間內，最多可向某名個人批給2張單次許可證，而該4年期間，自就該期間批給的第一張許可證當日起計。 (9) 就第(8)款而言，如在一段4年期間屆滿後，再批給單次許可證，則自該許可證的日期起，重新計算另一段4年期間。 (10) 單次許可證持有人在使用許可證前(不論其已否失效)，可交還該許可證，方式為將其送回署長。 (11) 就第(8)及(9)款而言，根據第(10)款交還的單次許可證不作一張單次許可證計算。`
- `regs. 7, 11, 12, 13`:
  - EN: `7. Where a licence has been granted, the licensee shall not, thereafter, save with the permission in writing of the Director, make any material alteration or modification to the primary enclosure, housing facilities or outdoor area.` / `11. No person shall hawk an animal or bird.` / `12. No person shall sell an unweaned animal.` / `13(1) Any person who contravenes regulation 4(1)(a), 4AA(1)(a), 4AAB, 4A, 5H(2), 11 or 12 commits an offence and is liable on conviction to a fine at level 6. (2) A licensee who contravenes— (a) any condition attached to the licence; or (b) regulation 4(1)(b), 4AA(1)(b), 7, 9, 10 or 16(4), commits an offence and is liable on conviction to a fine at level 5. (3) The holder of a one-off permit who contravenes any condition attached to the permit commits an offence and is liable on conviction to a fine at level 5.`
  - ZH: `7. 凡牌照一經批給，持牌人除非獲署長書面許可，否則不得在批給後對基本圍封物、畜舍設施或戶外範圍作出任何重大的更改或修改。` / `11. 任何人不得行販動物或禽鳥。` / `12. 任何人不得出售未斷奶的動物。` / `13(1) 任何人違反第4(1)(a)、4AA(1)(a)、4AAB、4A、5H(2)、11或12條，即屬犯罪，一經定罪，可處第6級罰款。 (2) 任何持牌人如違反 —— (a) 附加於其牌照的任何條件；或 (b) 第4(1)(b)、4AA(1)(b)、7、9、10或16(4)條，即屬犯罪，一經定罪，可處第5級罰款。 (3) 單次許可證持有人如違反附加於其許可證的任何條件，即屬犯罪，一經定罪，可處第5級罰款。`

## Scope and assumptions · 範圍及假設

- Evaluative and external statutory determinations are caller inputs: physical
  enclosure standards (`reg. 6`), suitability assessments (`regs. 5E(2), 5F(2)–(3)`),
  prior convictions under the parent Ordinance (`Cap. 139`) or `Cap. 169 s. 3`,
  licensed-keeper status under `Cap. 421` and `Cap. 421A s. 19A(1)`, and
  transitional `2017` animal trader licences under `reg. 16`.
- Strong Kleene logic (`HKLaw.Charter.conj`, `HKLaw.Charter.disj`,
  `HKLaw.Charter.outcome`) preserves unknown (`none` / `.unknown`) observations.
- All proofs use kernel reduction and standard Lean logic with zero unproven
  assumptions.
-/

namespace HKLaw.Cap139BTradingBreeding

open HKLaw.Charter

def negOpt (x : Option Bool) : Option Bool :=
  x.map (!·)

theorem conj_false_right (x : Option Bool) : conj x (some false) = some false := by
  rcases x with _ | (_ | _) <;> rfl

/-! ## 1. Species scope (`reg. 3`) and trader vs breeder classification (`reg. 2`) -/

inductive Species where
  | cattle
  | sheep
  | goat
  | swine
  | otherAnimal
  | poultry
  | quail
  | otherBird
  deriving Repr, DecidableEq, BEq, Inhabited

def isCoveredAnimal : Species → Bool
  | .otherAnimal => true
  | _ => false

def isCoveredBird : Species → Bool
  | .quail | .otherBird => true
  | _ => false

def reg3Applies (s : Species) : Bool :=
  isCoveredAnimal s || isCoveredBird s

theorem excluded_livestock_and_poultry_outside :
    reg3Applies .cattle = false ∧
    reg3Applies .sheep = false ∧
    reg3Applies .goat = false ∧
    reg3Applies .swine = false ∧
    reg3Applies .poultry = false := by decide

theorem covered_animals_and_birds_inside :
    reg3Applies .otherAnimal = true ∧
    reg3Applies .quail = true ∧
    reg3Applies .otherBird = true := by decide

/-- `reg. 2` definition of `dog breeder`: keeps `>= 1` female dog for breeding
and sells or offers to sell any of those dogs or their offspring. -/
def isDogBreeder (keepsFemaleForBreeding sellsOrOffersDogOrOffspring : Option Bool) :
    Option Bool :=
  conj keepsFemaleForBreeding sellsOrOffersDogOrOffspring

/-- `reg. 2` definition of `animal trader`, excluding pet/offspring sales (`2(a)`)
and dog breeders (`2(b)`). -/
def isAnimalTrader
    (sellsCoveredAnimalOrBird keptAsPetOrItsOffspring actsAsDogBreeder : Option Bool) :
    Option Bool :=
  conj sellsCoveredAnimalOrBird
    (conj (negOpt keptAsPetOrItsOffspring) (negOpt actsAsDogBreeder))

theorem dog_breeder_excluded_from_animal_trader
    (sells pet : Option Bool) :
    isAnimalTrader sells pet (some true) = some false := by
  rcases sells with _ | (_ | _) <;> rcases pet with _ | (_ | _) <;> rfl

theorem pet_or_offspring_excluded_from_animal_trader
    (sells breeder : Option Bool) :
    isAnimalTrader sells (some true) breeder = some false := by
  rcases sells with _ | (_ | _) <;> rcases breeder with _ | (_ | _) <;> rfl

/-! ## 2. Licensing eligibility, Category A/B caps, and premises uniqueness (`regs. 5–5F`) -/

inductive LicenceKind where
  | animalTrader
  | dogBreederCatA
  | dogBreederCatB
  deriving Repr, DecidableEq, BEq, Inhabited

inductive Applicant where
  | individual (ageAtApplication : Nat) (existingCatALicences : Nat) (suitable : Option Bool)
  | bodyCorporateOrPartnership
      (entitySuitable : Option Bool)
      (hasAuthorizedIndividualRep : Option Bool)
      (repSuitable : Option Bool)
  deriving Repr, DecidableEq, BEq, Inhabited

def licenceValidityMonths (k : LicenceKind) : Nat :=
  match k with
  | .animalTrader | .dogBreederCatA | .dogBreederCatB => 12

/-- Combined grant/renewal eligibility across `regs. 5(2), 5B(1)–(3), (6), 5C(1)–(2), 5D, 5E(1), 5F(1)`.
`existingLicencesAtPremises` counts existing active licences granted for the target premises (`reg. 5D`).
`specifiedFemaleDogs` is relevant to `dogBreederCatA` (`<= 4` under `reg. 5B(2)`). -/
def canGrantLicence
    (kind : LicenceKind)
    (applicant : Applicant)
    (existingLicencesAtPremises : Nat)
    (specifiedFemaleDogs : Nat)
    (formAndFeeComplete premisesConformReg6 : Option Bool) : Option Bool :=
  if existingLicencesAtPremises != 0 then
    some false
  else
    let base := conj formAndFeeComplete premisesConformReg6
    match kind, applicant with
    | .dogBreederCatA, .bodyCorporateOrPartnership _ _ _ =>
      some false
    | .dogBreederCatA, .individual age existingCatA suitable =>
      if age < 18 || existingCatA != 0 || specifiedFemaleDogs > 4 then
        some false
      else
        conj base suitable
    | .animalTrader, .individual age _ suitable
    | .dogBreederCatB, .individual age _ suitable =>
      if age < 18 then
        some false
      else
        conj base suitable
    | .animalTrader, .bodyCorporateOrPartnership entitySuit hasRep repSuit
    | .dogBreederCatB, .bodyCorporateOrPartnership entitySuit hasRep repSuit =>
      conj base (conj entitySuit (conj hasRep repSuit))

theorem second_premises_licence_barred
    (k : LicenceKind) (a : Applicant) (n dogs : Nat) (f p : Option Bool)
    (h : n ≠ 0) :
    canGrantLicence k a n dogs f p = some false := by
  unfold canGrantLicence
  have hne : (n != 0) = true := by simp [bne_iff_ne, h]
  simp [hne]

theorem catA_rejects_corporate_or_partnership
    (e r rs : Option Bool) (n dogs : Nat) (f p : Option Bool) :
    canGrantLicence .dogBreederCatA (.bodyCorporateOrPartnership e r rs) n dogs f p =
      some false := by
  unfold canGrantLicence
  cases h : (n != 0) <;> simp

theorem catA_rejects_over_four_female_dogs
    (age catA n dogs : Nat) (suit f p : Option Bool) (hd : 4 < dogs) :
    canGrantLicence .dogBreederCatA (.individual age catA suit) n dogs f p =
      some false := by
  unfold canGrantLicence
  cases h : (n != 0)
  · have h4 : decide (4 < dogs) = true := decide_eq_true hd
    simp [GT.gt, h4]
  · rfl

theorem catA_rejects_second_catA_licence
    (age catA n dogs : Nat) (suit f p : Option Bool) (hc : catA ≠ 0) :
    canGrantLicence .dogBreederCatA (.individual age catA suit) n dogs f p =
      some false := by
  unfold canGrantLicence
  cases h : (n != 0)
  · have hne : (catA != 0) = true := by simp [bne_iff_ne, hc]
    simp [hne]
  · rfl

theorem under18_individual_ineligible
    (k : LicenceKind) (age catA n dogs : Nat) (suit f p : Option Bool) (ha : age < 18) :
    canGrantLicence k (.individual age catA suit) n dogs f p = some false := by
  unfold canGrantLicence
  cases h : (n != 0)
  · cases k <;> simp [ha]
  · rfl

/-- `reg. 5F(4)–(5)` Director approval to substitute the authorized individual
representative of a corporate or partnership licensee. -/
def canApproveSubstituteRep
    (isCorporateOrPartnershipLicensee substituteSuitable : Option Bool) : Option Bool :=
  conj isCorporateOrPartnershipLicensee substituteSuitable

/-- `reg. 4AAB` keeping more female dogs for breeding at licensed premises than specified. -/
def reg4AABExcessBreedingDogs
    (holdsDogBreederLicence : Option Bool)
    (keptFemaleDogsForBreeding specifiedLimit : Nat) : Outcome :=
  outcome
    (conj holdsDogBreederLicence (some (decide (specifiedLimit < keptFemaleDogsForBreeding))))
    (some false)

theorem reg4AAB_within_limit_outside
    (holds : Option Bool) (kept limit : Nat) (hle : kept ≤ limit) :
    reg4AABExcessBreedingDogs holds kept limit = .outside := by
  unfold reg4AABExcessBreedingDogs
  have hnot : decide (limit < kept) = false := decide_eq_false (Nat.not_lt.mpr hle)
  rw [hnot, conj_false_right]
  rfl

/-! ## 3. Licence cancellation procedural safeguard (`reg. 5G(1)–(2)`) -/

structure CancellationInput where
  isCorporateOrPartnership : Bool
  licenseeNoLongerSuitable : Option Bool
  corporateRepNoLongerSuitable : Option Bool
  conditionContravened : Option Bool
  opportunityOfBeingHeardGiven : Option Bool
  deriving Repr, DecidableEq, BEq, Inhabited

def cancellationGround (c : CancellationInput) : Option Bool :=
  let repGround :=
    if c.isCorporateOrPartnership then c.corporateRepNoLongerSuitable else some false
  disj c.licenseeNoLongerSuitable (disj repGround c.conditionContravened)

def canCancelLicence (c : CancellationInput) : Option Bool :=
  conj (cancellationGround c) c.opportunityOfBeingHeardGiven

theorem cancel_barred_without_hearing (c : CancellationInput)
    (h : c.opportunityOfBeingHeardGiven = some false) :
    canCancelLicence c = some false := by
  unfold canCancelLicence
  rw [h, conj_false_right]

theorem cancel_unknown_when_hearing_unknown (c : CancellationInput)
    (hg : cancellationGround c = some true)
    (hh : c.opportunityOfBeingHeardGiven = none) :
    canCancelLicence c = none := by
  unfold canCancelLicence
  rw [hg, hh]
  rfl

/-! ## 4. One-off permit quota, surrender exclusion, and 6-month expiry (`reg. 5H`) -/

structure PriorOneOffPermit where
  used : Bool
  surrenderedBeforeUse : Bool
  deriving Repr, DecidableEq, BEq, Inhabited

/-- `reg. 5H(10)–(11)`: a permit surrendered before use (whether or not its
6-month validity period had expired) is not counted toward the 2-permit limit. -/
def countsTowardFourYearLimit (p : PriorOneOffPermit) : Bool :=
  !p.surrenderedBeforeUse

def nonSurrenderedCount (permitsInCurrentFourYearWindow : List PriorOneOffPermit) : Nat :=
  (permitsInCurrentFourYearWindow.filter countsTowardFourYearLimit).length

/-- `reg. 5H(5)–(6), (10)`: an unused, non-surrendered permit remains valid
until the expiry of the 6-month period beginning on the grant date. -/
def isOneOffPermitValid (used surrenderedBeforeUse sixMonthPeriodExpired : Bool) : Bool :=
  !used && !surrenderedBeforeUse && !sixMonthPeriodExpired

theorem used_permit_not_valid (surr exp : Bool) :
    isOneOffPermitValid true surr exp = false := rfl

theorem expired_six_month_permit_not_valid (used surr : Bool) :
    isOneOffPermitValid used surr true = false := by
  cases used <;> cases surr <;> rfl

theorem surrendered_permit_excluded_from_count
    (used : Bool) (rest : List PriorOneOffPermit) :
    nonSurrenderedCount (⟨used, true⟩ :: rest) = nonSurrenderedCount rest := rfl

/-- `reg. 5H(1), (3), (7)–(11)` eligibility to grant a one-off permit to an individual. -/
def canGrantOneOffPermit
    (soldUnderLicence : Option Bool)
    (isIndividual : Bool)
    (ageAtApplication consecutiveLicensedKeeperMonths : Nat)
    (precedingFourYearPeriodExpired : Bool)
    (priorPermitsInActiveWindow : List PriorOneOffPermit)
    (formAndFeeComplete : Option Bool) : Option Bool :=
  if !isIndividual || ageAtApplication < 18 || consecutiveLicensedKeeperMonths < 4 then
    some false
  else
    let quotaOk := precedingFourYearPeriodExpired || decide (nonSurrenderedCount priorPermitsInActiveWindow < 2)
    if !quotaOk then
      some false
    else
      conj (negOpt soldUnderLicence) formAndFeeComplete

theorem third_nonsurrendered_permit_barred
    (sold form : Option Bool) (age months : Nat) (p1 p2 : PriorOneOffPermit)
    (rest : List PriorOneOffPermit)
    (h1 : p1.surrenderedBeforeUse = false) (h2 : p2.surrenderedBeforeUse = false) :
    canGrantOneOffPermit sold true age months false (p1 :: p2 :: rest) form = some false := by
  unfold canGrantOneOffPermit
  have hcnt : 2 ≤ nonSurrenderedCount (p1 :: p2 :: rest) := by
    simp [nonSurrenderedCount, countsTowardFourYearLimit, h1, h2]
  simp
  omega

/-! ## 5. Offences, `reg. 4B` evidential defence, and Schedule 8 penalty tiers -/

structure Reg4BDefence where
  sufficientEvidenceReasonableCauseAndBelief : Option Bool
  prosecutionProvedContraryBeyondReasonableDoubt : Option Bool
  deriving Repr, DecidableEq, BEq, Inhabited

def reg4BDefenceEstablished (d : Reg4BDefence) : Option Bool :=
  conj d.sufficientEvidenceReasonableCauseAndBelief
    (negOpt d.prosecutionProvedContraryBeyondReasonableDoubt)

def reg4BUnder16DogSale
    (sellsDog : Option Bool) (buyerAgeYears : Option Nat) (d : Reg4BDefence) : Outcome :=
  let under16 := buyerAgeYears.map (fun a => decide (a < 16))
  outcome (conj sellsDog under16) (reg4BDefenceEstablished d)

theorem reg4B_buyer_16_or_older_outside
    (sells : Option Bool) (age : Nat) (d : Reg4BDefence) (h : 16 ≤ age) :
    reg4BUnder16DogSale sells (some age) d = .outside := by
  unfold reg4BUnder16DogSale
  have hlt : decide (age < 16) = false := decide_eq_false (Nat.not_lt.mpr h)
  simp [hlt, conj_false_right, outcome]

theorem reg4B_unresolved_prosecution_disproof_stays_unknown
    (age : Nat) (h : age < 16) :
    reg4BUnder16DogSale (some true) (some age) ⟨some true, none⟩ = .unknown := by
  unfold reg4BUnder16DogSale reg4BDefenceEstablished
  have hlt : decide (age < 16) = true := decide_eq_true h
  simp [hlt, conj, negOpt, outcome]

def reg4AQuailWithOtherBird
    (possessesForSale hasQuail hasNonQuailOtherBird samePremises : Option Bool) : Outcome :=
  outcome (conj possessesForSale (conj hasQuail (conj hasNonQuailOtherBird samePremises))) (some false)

def reg7PostGrantMaterialAlteration
    (licenceGranted afterGrant materialAlteration regulatedArea writtenPermission : Option Bool) :
    Outcome :=
  outcome
    (conj licenceGranted (conj afterGrant (conj materialAlteration regulatedArea)))
    writtenPermission

def reg11Hawking (hawks : Option Bool) (species : Species) : Outcome :=
  outcome (conj hawks (some (reg3Applies species))) (some false)

def reg12UnweanedSale (sells unweaned : Option Bool) (species : Species) : Outcome :=
  outcome (conj sells (conj unweaned (some (isCoveredAnimal species)))) (some false)

inductive Cap139BOffence where
  | reg4_1_a_unlicensedTrading
  | reg4AA_1_a_unlicensedDogBreeding
  | reg4AAB_excessBreedingFemaleDogs
  | reg4A_quailWithOtherBirds
  | reg5H_2_unpermittedDogSale
  | reg11_hawking
  | reg12_sellingUnweanedAnimal
  | reg4B_2_sellingDogToPersonUnder16
  | reg13_2_a_licenceConditionBreach
  | reg13_2_b_offPremisesOrAlterationOrHusbandryBreach
  | reg13_3_oneOffPermitConditionBreach
  deriving Repr, DecidableEq, BEq, Inhabited

def statutoryFineLevel : Cap139BOffence → Nat
  | .reg4_1_a_unlicensedTrading
  | .reg4AA_1_a_unlicensedDogBreeding
  | .reg4AAB_excessBreedingFemaleDogs
  | .reg4A_quailWithOtherBirds
  | .reg5H_2_unpermittedDogSale
  | .reg11_hawking
  | .reg12_sellingUnweanedAnimal => 6
  | .reg4B_2_sellingDogToPersonUnder16
  | .reg13_2_a_licenceConditionBreach
  | .reg13_2_b_offPremisesOrAlterationOrHusbandryBreach
  | .reg13_3_oneOffPermitConditionBreach => 5

def statutoryMaxFineHkd (o : Cap139BOffence) : Option Nat :=
  HKLaw.Fines.amount (statutoryFineLevel o)

theorem level6_and_level5_amounts_verified :
    statutoryMaxFineHkd .reg11_hawking = some 100000 ∧
    statutoryMaxFineHkd .reg4AAB_excessBreedingFemaleDogs = some 100000 ∧
    statutoryMaxFineHkd .reg4B_2_sellingDogToPersonUnder16 = some 50000 ∧
    statutoryMaxFineHkd .reg13_3_oneOffPermitConditionBreach = some 50000 := by decide

/-! ## 6. Cross-ledger snapshot verification (`FineData`, `RegistryData`, `AuthorityData`) -/

def cap139BFineRows : List HKLaw.Fines.Occurrence :=
  HKLaw.Fines.Snapshot.batch006.rows.filter (·.chapter == "139B")

theorem cap139B_finedata_ledger_verified :
    (HKLaw.Fines.Snapshot.batch005.rows.filter (·.chapter == "139B")).length = 0 ∧
    (HKLaw.Fines.Snapshot.batch007.rows.filter (·.chapter == "139B")).length = 0 ∧
    cap139BFineRows.length = 4 ∧
    cap139BFineRows.map (fun r => (r.source, r.level, r.hkd)) =
      [("s13_1", 6, 100000), ("s13_2", 5, 50000), ("s13_3", 5, 50000), ("s4B_2", 5, 50000)] ∧
    (cap139BFineRows.map (·.hkd)).sum = 250000 := by decide +kernel

theorem cap139B_registry_and_authority_verified :
    (HKLaw.Registry.Snapshot.part024.rows.filter (·.chapter == "139B")) =
      [⟨"139B", .subsidiary, "139", "2018-02-01T00:00:00", some true, some false, .inEffect, some 1⟩] ∧
    ((HKLaw.Authority.Snapshot.batch005.rows.filter (fun r => r.instrument.chapter == "139B")).map
      (fun r => (r.instrument.parent, r.reported, r.instrument.english.label, r.instrument.basis))) =
      [("139", .aligned, some ⟨"139", "s3"⟩, .byBoth)] := by decide +kernel

end HKLaw.Cap139BTradingBreeding
