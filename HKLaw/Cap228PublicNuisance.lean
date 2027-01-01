import HKLaw.Charter
import HKLaw.FineData

/-!
# Cap. 228 public nuisance, marine littering and occupier liability · 第 228 章公眾妨擾、海上棄置廢物及佔用人法律責任

*Summary Offences Ordinance* (`Cap. 228`, `《簡易程序治罪條例》`), edition
`2026-05-14`, release `a06088fd2679d2bf48262ac6`:
`ss. 4A, 4B, 4D, 4E, 31, 34, 35`.

Source credit: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK.
The Government of the Hong Kong Special Administrative Region and relevant
organisations retain intellectual property rights in the data.

HKeL links:
* `https://www.elegislation.gov.hk/hk/cap228/s4A!en`
* `https://www.elegislation.gov.hk/hk/cap228/s4A!zh-Hant-HK`
* `https://www.elegislation.gov.hk/hk/cap228/s4B!en`
* `https://www.elegislation.gov.hk/hk/cap228/s4B!zh-Hant-HK`
* `https://www.elegislation.gov.hk/hk/cap228/s4D!en`
* `https://www.elegislation.gov.hk/hk/cap228/s4D!zh-Hant-HK`
* `https://www.elegislation.gov.hk/hk/cap228/s4E!en`
* `https://www.elegislation.gov.hk/hk/cap228/s4E!zh-Hant-HK`
* `https://www.elegislation.gov.hk/hk/cap228/s31!en`
* `https://www.elegislation.gov.hk/hk/cap228/s31!zh-Hant-HK`
* `https://www.elegislation.gov.hk/hk/cap228/s34!en`
* `https://www.elegislation.gov.hk/hk/cap228/s34!zh-Hant-HK`
* `https://www.elegislation.gov.hk/hk/cap228/s35!en`
* `https://www.elegislation.gov.hk/hk/cap228/s35!zh-Hant-HK`

Scope note: `s. 4C` (noise) and `ss. 7, 7A` (court recording) are outside this
module. Facts are modelled in strong Kleene three-valued logic (`Option Bool`,
reusing `HKLaw.Charter.conj` and `HKLaw.Charter.disj`): missing facts stay
`none` and never silently collapse to `false`. Statutory definitions in
`s. 2` (*public place*, *litter*, *depositing*, *owner*, *dwelling vessel*,
*lawful authority*, *public officer*) and prosecutorial/evidentiary burdens of
proof belong to the caller. This module models statutory elements and does not
determine adjudicated liability or sentencing.

## Verbatim statutory extracts (`contribute/sample/228.json.gz`, release `a06088fd2679d2bf48262ac6`)

* **`s. 4A` (EN):** "Any person who without lawful authority or excuse sets out or leaves, or causes to be set out or left, any matter or thing which obstructs, inconveniences or endangers, or may obstruct, inconvenience or endanger, any person or vehicle in a public place shall be liable to a fine at level 4 or to imprisonment for 3 months."
* **`s. 4A` (ZH):** "任何人無合法權限或解釋而陳列或留下，或導致陳列或留下任何物品或東西，而這些物品或東西對在公眾地方的人或車輛造成阻礙、不便或危害者，或可能對在公眾地方的人或車輛造成阻礙、不便或危害者，可處第4級罰款或監禁3個月。"
* **`s. 4B(1)` (EN):** "If anything is dropped or allowed to fall from any building to the danger or injury of any person in or near a public place, the person who drops that thing or allows it to fall commits an offence and is liable to a fine at level 3 and imprisonment for 6 months."
* **`s. 4B(1)` (ZH):** "如有人自建築物掉下任何東西，或容許任何東西自建築物墜下，以致對在公眾地方之內或附近的人造成危險或損傷者，則掉下該東西或容許該東西墜下的人，即屬犯罪，可處第3級罰款及監禁6個月。"
* **`s. 4B(2)` (EN):** "If anything is dropped or allowed to fall from any building in the course of the construction, repair or decoration of the building or part thereof, to the danger or injury of any person in or near a public place, the principal contractor on the site and the contractor carrying out the construction, repair or decoration commits an offence and is liable to a fine at level 5 and imprisonment for 1 year."
* **`s. 4B(2)` (ZH):** "如在任何建築物或其部分進行興建、修葺或粉飾工程的過程中，有人自該建築物掉下任何東西，或容許任何東西自該建築物墜下，以致對公眾地方之內或附近的人造成危險或損傷者，則該地盤的主要承建商以及進行有關興建、修葺或粉飾工程的承建商，即屬犯罪，可處第5級罰款及監禁1年。"
* **`s. 4B(3)` (EN):** "but a contractor so charged shall not be convicted if he proves to the satisfaction of the court that he could not reasonably have prevented the thing being dropped or allowed to fall to the danger or injury of any person in or near a public place or that reasonable measures had been taken by him or another person to prevent such an occurrence."
* **`s. 4B(3)` (ZH):** "但如該名被檢控的承建商向法庭證明，令其信納他在合理情況下並不能防止別人將該東西掉下或容許該東西墜下，以致對在公眾地方之內或附近的人造成危險或損傷者，或他或另一人已採取合理措施以防止發生該等事件者，則該承建商不得被定罪。"
* **`s. 4D(1)` (EN):** "Any person who without lawful authority or excuse deposits or causes or permits to be deposited any litter into the waters of Hong Kong or in any place (not being a place in respect of which management or control is vested in a public officer or public body) from which it is likely that the litter will be swept by the tide into the waters of Hong Kong commits an offence and is liable to a fine at level 3 and to imprisonment for 6 months."
* **`s. 4D(1)` (ZH):** "任何人無合法權限或解釋而在香港水域或在潮水相當可能會將廢物沖入香港水域的地方(並非歸公職人員或公共機構管理或管轄的地方)，將廢物棄置，或導致或准許他人將廢物棄置，即屬犯罪，可處第3級罰款及監禁6個月。"
* **`s. 4D(2)` (EN):** "Where an offence is committed under subsection (1) from any vessel, or from any place or premises, (not being a place or premises in respect of which management or control is vested in a public officer or public body) the owner or master of the vessel or the proprietor or occupier of the place or premises, or the part thereof from which the offence was committed shall be guilty of an offence and liable to a fine at level 5 and to imprisonment for 1 year."
* **`s. 4D(2)` (ZH):** "如第(1)款所訂的罪行是從任何船隻、地方或處所(並非歸公職人員或公共機構管理或管轄的地方或處所)發生的，則該船隻的船東或船長，或該地方或處所或其中發生罪行的部分的所有人或佔用人，即屬犯罪，可處第5級罰款及監禁1年。"
* **`s. 4D(3)` (EN):** "but he shall not be convicted if he proves that the commission of the offence was due to an accident or some other cause beyond his control and that he took all reasonable precautions and exercised all due diligence to prevent the commission of the offence."
* **`s. 4D(3)` (ZH):** "但如他證明罪行發生是出於意外，或者是由於他不能控制的其他因由所引致，而他亦已採取所有合理的預防措施及已盡應盡的努力以防止該罪行的發生，則不得被定罪。"
* **`s. 4D(4)` (EN):** "This section shall not apply to the discharge of sewage from a vessel into the waters of Hong Kong in the usual course of the operation of the sewerage system of the vessel."
* **`s. 4D(4)` (ZH):** "本條並不適用於船隻污物處理系統在正常操作過程中將污物自船隻排入香港水域內的事情。"
* **`s. 4E(1)` (EN):** "The Director of Food and Environmental Hygiene or the Director of Marine may, in writing, authorize any public officer for the purposes of this section."
* **`s. 4E(1)` (ZH):** "食物環境衞生署署長或海事處處長均可為本條的施行而以書面向任何公職人員授權。"
* **`s. 4E(3)` (EN):** "Subject to subsection (4) a public officer authorized under subsection (1) may at any time, if he reasonably suspects that an offence under section 4D has been or is being committed from any vessel (other than a warship) or from any place or premises, board that vessel or enter that place or premises for the purpose of ascertaining whether such offence has been or is being committed."
* **`s. 4E(3)` (ZH):** "除第(4)款另有規定外，根據第(1)款獲授權的公職人員，如合理地懷疑從任何船隻(戰艦除外)或從任何地方或處所，已有或正有發生第4D條所訂罪行，可隨時登上該船隻或進入該地方或處所，以確定是否已有或正有發生該罪行。"
* **`s. 4E(4)` (EN):** "Subsection (3) does not authorize a person, without the permission of the master of the vessel, to board any dwelling vessel or, without the permission of the occupier or person appearing to him to be in charge of the place or premises, to enter any place or premises used solely for dwelling purposes unless a magistrate has issued a warrant authorizing him to board that vessel or enter that place or premises under subsection (5)."
* **`s. 4E(4)` (ZH):** "第(3)款並不授權任何人在沒有任何住家船隻船長的許可下登上該船隻，亦不授權任何人在沒有純作住家用途的地方或處所的佔用人許可下或在沒有他覺得是掌管該地方或處所的人的許可下，進入該地方或處所，但如裁判官已為授權他登上該船隻或進入該地方或處所而根據第(5)款發出手令，則屬例外。"
* **`s. 4E(5)` (EN):** "(a) that there is a reasonable ground for suspecting that an offence under section 4D has been or is being committed from any dwelling vessel or from any place or premises used solely for dwelling purposes; and (b) that permission to board such vessel or to enter such place or premises has been refused or that refusal is apprehended, issue a warrant authorizing a public officer authorized under subsection (1) to board such vessel or enter such place or premises for the purposes of ascertaining whether such offence has been or is being committed."
* **`s. 4E(5)` (ZH):** "如裁判官根據經宣誓而作的告發，信納 —— (a) 有合理理由懷疑從任何住家船隻，或從任何純作住家用途的地方或處所，已有或正有發生第4D條所訂罪行；及 (b) 登上該船隻或進入該地方或處所的要求已遭拒絕或恐怕會遭拒絕， 則可發出手令，授權根據第(1)款獲授權的公職人員登上該船隻，或進入該地方或處所，以確定是否已有或正有發生該罪行。"
* **`s. 4E(9)` (EN):** "If a requirement is made of a person under subsection (2) or (6) and the person— (a) fails to comply with the requirement; or (b) without reasonable excuse fails to permit to be inspected documentary evidence of his identity; or (c) in purported compliance with the requirement produces any document which he knows to be false in a material particular, or recklessly produces such a document or produces a document with intent to mislead, he commits an offence and is liable to a fine at level 3 and to imprisonment for 6 months."
* **`s. 4E(9)` (ZH):** "如有根據第(2)或(6)款向任何人提出要求，而該人 —— (a) 不遵從上述要求；或 (b) 無合理解釋而不准許查閱其身分證明文件；或 (c) 出示任何他明知為在要項上屬虛假的文件，或罔顧真偽地出示該文件，或意圖誤導而出示任何文件，而其意是藉以遵從上述要求的， 即屬犯罪，可處第3級罰款及監禁6個月。"
* **`s. 31` (EN):** "Where any offence under section 4(1) or (14) or 4A is committed at, on or from any premises, the person in actual occupation of such premises shall be liable to the same penalty as the actual offender, unless the actual offender shall first have been prosecuted to conviction:"
* **`s. 31` (ZH):** "如有人在任何處所，或從任何處所犯了第4(1)或(14)或4A條所訂罪行，則實際佔用該處所的人，可判處與實際犯罪者一樣的刑罰，除非實際犯罪者已首先被起訴定罪："
* **`s. 31` proviso (EN):** "Provided that if a dwelling house is let out in flats nothing in this section shall have the effect of imposing liability on any person other than the occupier of the flat at, on or from which the offence was committed."
* **`s. 31` proviso (ZH):** "但如住宅是分單位出租的，而有關的罪行在其中一個單位或從其中一個單位發生，則本條的任何規定，均不得產生對該單位的佔用人以外的其他人施加法律責任的效果。"
* **`s. 34` (EN):** "Provided, nevertheless, that no person be punished twice for the same offence, and provided that no compensation has been awarded for such hurt or damage."
* **`s. 34` (ZH):** "但任何人均不得因同一罪行而被處罰兩次，而有關的損傷或損壞亦必須是未經補償的。"
* **`s. 35` (EN):** "Nothing in this Ordinance shall operate to the restraint or punishment of any act or thing done under or sanctioned by lawful authority."
* **`s. 35` (ZH):** "本條例的任何規定，均不得對根據合法權限進行，或經合法權限認許的任何作為或事項，加以限制或懲罰。"
-/

namespace HKLaw.Cap228PublicNuisance

open HKLaw.Charter

/-! ## 1. Strong-Kleene combinators and information-order monotonicity · 強三值邏輯及單調性 -/

/-- Strong-Kleene negation over `Option Bool` (unknown stays unknown). -/
def neg : Option Bool → Option Bool
  | some b => some (!b)
  | none => none

/-- `base` holds unless `shield` is established (`base ∧ ¬shield`). -/
def unlessTrue (base shield : Option Bool) : Option Bool :=
  conj base (neg shield)

/-- Information ordering `none ⊑ some b` and `some b ⊑ some b`. -/
def infoRefines (a b : Option Bool) : Prop :=
  a = none ∨ a = b

theorem neg_mono {a a' : Option Bool} (h : infoRefines a a') :
    infoRefines (neg a) (neg a') := by
  rcases h with rfl | rfl
  · left; rfl
  · right; rfl

theorem conj_false_left (b : Option Bool) : conj (some false) b = some false := rfl

theorem conj_false_right (a : Option Bool) : conj a (some false) = some false := by
  cases a with
  | none => rfl
  | some v => cases v <;> rfl

theorem disj_true_left (b : Option Bool) : disj (some true) b = some true := rfl

theorem disj_true_right (a : Option Bool) : disj a (some true) = some true := by
  cases a with
  | none => rfl
  | some v => cases v <;> rfl

theorem unlessTrue_false_left (s : Option Bool) : unlessTrue (some false) s = some false := rfl

theorem unlessTrue_true_right (a : Option Bool) : unlessTrue a (some true) = some false :=
  conj_false_right a

theorem conj_mono {a a' b b' : Option Bool}
    (ha : infoRefines a a') (hb : infoRefines b b') :
    infoRefines (conj a b) (conj a' b') := by
  cases a with
  | none =>
    cases b with
    | none => left; rfl
    | some v =>
      cases v with
      | true => left; rfl
      | false =>
        rcases hb with hb | rfl
        · contradiction
        · right; exact (conj_false_right a').symm
  | some u =>
    rcases ha with ha | rfl
    · contradiction
    · cases u with
      | false => right; rfl
      | true =>
        cases b with
        | none => left; rfl
        | some v =>
          rcases hb with hb | rfl
          · contradiction
          · right; rfl

theorem disj_mono {a a' b b' : Option Bool}
    (ha : infoRefines a a') (hb : infoRefines b b') :
    infoRefines (disj a b) (disj a' b') := by
  cases a with
  | none =>
    cases b with
    | none => left; rfl
    | some v =>
      cases v with
      | false => left; rfl
      | true =>
        rcases hb with hb | rfl
        · contradiction
        · right; exact (disj_true_right a').symm
  | some u =>
    rcases ha with ha | rfl
    · contradiction
    · cases u with
      | true => right; rfl
      | false =>
        cases b with
        | none => left; rfl
        | some v =>
          rcases hb with hb | rfl
          · contradiction
          · right; rfl

theorem unlessTrue_mono {base base' shield shield' : Option Bool}
    (hb : infoRefines base base') (hs : infoRefines shield shield') :
    infoRefines (unlessTrue base shield) (unlessTrue base' shield') :=
  conj_mono hb (neg_mono hs)

theorem conj_eq_some_true_iff {a b : Option Bool} :
    conj a b = some true ↔ a = some true ∧ b = some true := by
  cases a with
  | none => cases b with | none => simp [conj] | some v => cases v <;> simp [conj]
  | some u => cases u <;> cases b with | none => simp [conj] | some v => cases v <;> simp [conj]

theorem disj_eq_some_true_iff {a b : Option Bool} :
    disj a b = some true ↔ a = some true ∨ b = some true := by
  cases a with
  | none => cases b with | none => simp [disj] | some v => cases v <;> simp [disj]
  | some u => cases u <;> cases b with | none => simp [disj] | some v => cases v <;> simp [disj]

theorem neg_eq_some_true_iff {a : Option Bool} :
    neg a = some true ↔ a = some false := by
  cases a with
  | none => simp [neg]
  | some u => cases u <;> simp [neg]

theorem neg_eq_some_false_iff {a : Option Bool} :
    neg a = some false ↔ a = some true := by
  cases a with
  | none => simp [neg]
  | some u => cases u <;> simp [neg]

theorem unlessTrue_eq_some_true_iff {base shield : Option Bool} :
    unlessTrue base shield = some true ↔ base = some true ∧ shield = some false := by
  simp [unlessTrue, conj_eq_some_true_iff, neg_eq_some_true_iff]

/-! ## 2. Penalty anchors against `HKLaw.Fines.Snapshot.batch010` · 罰則與快照核對 -/

inductive CustodyMode where
  | fineOrImprisonment
  | fineAndImprisonment
  deriving Repr, DecidableEq, BEq

structure PenaltySpec where
  source : String
  level : Nat
  hkd : Nat
  maxImprisonmentMonths : Nat
  mode : CustodyMode
  deriving Repr, DecidableEq, BEq

def penaltyS4A : PenaltySpec := ⟨"s4A", 4, 25000, 3, .fineOrImprisonment⟩
def penaltyS4B1 : PenaltySpec := ⟨"s4B_1", 3, 10000, 6, .fineAndImprisonment⟩
def penaltyS4B2 : PenaltySpec := ⟨"s4B_2", 5, 50000, 12, .fineAndImprisonment⟩
def penaltyS4D1 : PenaltySpec := ⟨"s4D_1", 3, 10000, 6, .fineAndImprisonment⟩
def penaltyS4D2 : PenaltySpec := ⟨"s4D_2", 5, 50000, 12, .fineAndImprisonment⟩
def penaltyS4E9 : PenaltySpec := ⟨"s4E_9", 3, 10000, 6, .fineAndImprisonment⟩

def anchoredPenalties : List PenaltySpec :=
  [penaltyS4A, penaltyS4B1, penaltyS4B2, penaltyS4D1, penaltyS4D2, penaltyS4E9]

private def matchesBatch010 (p : PenaltySpec) : Bool :=
  let matching := HKLaw.Fines.Snapshot.batch010.rows.filter fun r =>
    r.chapter == "228" && r.source == p.source
  match matching with
  | [r] =>
    r.version == "2026-05-14" &&
    r.ordinal == 1 &&
    r.level == p.level &&
    r.hkd == p.hkd &&
    r.cue == .liability &&
    r.flags == "custody,qualification" &&
    HKLaw.Fines.amount p.level == some p.hkd
  | _ => false

theorem cap228_six_fine_rows_anchored :
    anchoredPenalties.length = 6 ∧
    anchoredPenalties.all matchesBatch010 = true := by
  decide +kernel

theorem s4B2_strictly_higher_penalty_than_s4B1 :
    penaltyS4B1.level < penaltyS4B2.level ∧
    penaltyS4B1.hkd < penaltyS4B2.hkd ∧
    penaltyS4B1.maxImprisonmentMonths < penaltyS4B2.maxImprisonmentMonths := by
  decide

theorem s4D2_strictly_higher_penalty_than_s4D1 :
    penaltyS4D1.level < penaltyS4D2.level ∧
    penaltyS4D1.hkd < penaltyS4D2.hkd ∧
    penaltyS4D1.maxImprisonmentMonths < penaltyS4D2.maxImprisonmentMonths := by
  decide

/-! ## 3. Saving provisions: `s. 35` lawful authority and `s. 34` no double punishment · 第 35 及 34 條保留條文 -/

/-- Ordinance-wide `s. 35` shield for acts done under or sanctioned by lawful authority. -/
def applySaving35 (liability s35LawfulAuthority : Option Bool) : Option Bool :=
  unlessTrue liability s35LawfulAuthority

theorem s35_shield_blocks_liability (liability : Option Bool) :
    applySaving35 liability (some true) = some false := by
  cases liability with
  | none => rfl
  | some b => cases b <;> rfl

theorem s35_unknown_preserves_uncertainty :
    applySaving35 (some true) none = none := rfl

/-- `s. 34` proviso bar against punishing a person twice for the same offence. -/
def punishmentPermitted34 (alreadyPunishedForSameOffence : Option Bool) : Option Bool :=
  neg alreadyPunishedForSameOffence

/-- `s. 34` saving for civil action for hurt or damage, barred where compensation was awarded. -/
def compensationActionPermitted34
    (hurtOrDamageCaused compensationAlreadyAwarded : Option Bool) : Option Bool :=
  unlessTrue hurtOrDamageCaused compensationAlreadyAwarded

theorem s34_no_double_punishment (hurtOrDamageCaused : Option Bool) :
    punishmentPermitted34 (some true) = some false ∧
    compensationActionPermitted34 hurtOrDamageCaused (some true) = some false := by
  constructor
  · rfl
  · cases hurtOrDamageCaused with
    | none => rfl
    | some b => cases b <;> rfl

/-! ## 4. Section 4A — Obstruction of public places · 第 4A 條：在公眾地方造成阻礙 -/

structure Obstruction4AFacts where
  setsOutOrLeavesOrCauses : Option Bool
  /-- Covers both actual and potential effect under `s. 4A`: "obstructs,
  inconveniences or endangers, or may obstruct, inconvenience or endanger"
  (造成阻礙、不便或危害者，或可能…造成阻礙、不便或危害者). Kept as a
  single caller-supplied predicate rather than separate actual/may fields. -/
  obstructsInconveniencesOrEndangers : Option Bool
  personOrVehicleInPublicPlace : Option Bool
  hasLawfulAuthorityOrExcuse : Option Bool
  s35LawfulAuthority : Option Bool
  deriving Repr, DecidableEq, BEq

def eval4A (f : Obstruction4AFacts) : Option Bool :=
  let act := conj f.setsOutOrLeavesOrCauses
    (conj f.obstructsInconveniencesOrEndangers f.personOrVehicleInPublicPlace)
  applySaving35 (unlessTrue act f.hasLawfulAuthorityOrExcuse) f.s35LawfulAuthority

theorem eval4A_eq_true_iff (f : Obstruction4AFacts) :
    eval4A f = some true ↔
      f.setsOutOrLeavesOrCauses = some true ∧
      f.obstructsInconveniencesOrEndangers = some true ∧
      f.personOrVehicleInPublicPlace = some true ∧
      f.hasLawfulAuthorityOrExcuse = some false ∧
      f.s35LawfulAuthority = some false := by
  simp [eval4A, applySaving35, unlessTrue_eq_some_true_iff, conj_eq_some_true_iff, and_assoc]

theorem eval4A_lawful_excuse_or_s35_bars (f : Obstruction4AFacts)
    (h : f.hasLawfulAuthorityOrExcuse = some true ∨ f.s35LawfulAuthority = some true) :
    eval4A f = some false := by
  rcases h with he | hs
  · unfold eval4A applySaving35 unlessTrue
    rw [he]
    cases conj f.setsOutOrLeavesOrCauses
        (conj f.obstructsInconveniencesOrEndangers f.personOrVehicleInPublicPlace) with
    | none => cases f.s35LawfulAuthority with | none => rfl | some b => cases b <;> rfl
    | some a => cases a <;> cases f.s35LawfulAuthority with
      | none => rfl
      | some b => cases b <;> rfl
  · exact s35_shield_blocks_liability _ |> fun eq => by simpa [eval4A, hs] using eq

theorem eval4A_mono {a b : Obstruction4AFacts}
    (h1 : infoRefines a.setsOutOrLeavesOrCauses b.setsOutOrLeavesOrCauses)
    (h2 : infoRefines a.obstructsInconveniencesOrEndangers b.obstructsInconveniencesOrEndangers)
    (h3 : infoRefines a.personOrVehicleInPublicPlace b.personOrVehicleInPublicPlace)
    (h4 : infoRefines a.hasLawfulAuthorityOrExcuse b.hasLawfulAuthorityOrExcuse)
    (h5 : infoRefines a.s35LawfulAuthority b.s35LawfulAuthority) :
    infoRefines (eval4A a) (eval4A b) :=
  unlessTrue_mono (unlessTrue_mono (conj_mono h1 (conj_mono h2 h3)) h4) h5

theorem penalty4A_is_alternative_mode :
    penaltyS4A.mode = .fineOrImprisonment ∧
    penaltyS4A.level = 4 ∧
    penaltyS4A.hkd = 25000 ∧
    penaltyS4A.maxImprisonmentMonths = 3 := by
  decide

/-! ## 5. Section 4B — Objects dropped from buildings · 第 4B 條：自建築物掉下的物體 -/

inductive Actor4B2Status where
  | principalContractorOnSite
  | contractorCarryingOutWork
  | neither
  deriving Repr, DecidableEq, BEq

def actor4B2Covered : Option Actor4B2Status → Option Bool
  | some .principalContractorOnSite => some true
  | some .contractorCarryingOutWork => some true
  | some .neither => some false
  | none => none

/-- Shared passive incident elements of `s. 4B(1)` and `s. 4B(2)`, independent
of whether the charged actor personally dropped the object or allowed it to fall. -/
structure DroppedObjectIncidentFacts where
  droppedOrAllowedToFall : Option Bool
  fromBuilding : Option Bool
  dangerOrInjuryInOrNearPublicPlace : Option Bool
  s35LawfulAuthority : Option Bool
  deriving Repr, DecidableEq, BEq

/-- `s. 4B(1)` facts combining the passive incident core with the individual
dropper/allower actor predicate ("the person who drops that thing or allows it
to fall"). -/
structure DroppedObject4B1Facts where
  incident : DroppedObjectIncidentFacts
  isDropperOrAllower : Option Bool
  deriving Repr, DecidableEq, BEq

/-- `s. 4B(2)` facts combining the passive incident core with the construction
site context and contractor status (does not require `isDropperOrAllower`). -/
structure DroppedObject4B2Facts where
  incident : DroppedObjectIncidentFacts
  inCourseOfConstructionRepairOrDecoration : Option Bool
  actor : Option Actor4B2Status
  deriving Repr, DecidableEq, BEq

/-- Affirmative statutory defence under `s. 4B(3)` (disjunctive: either limb suffices). -/
structure Defence4B3Facts where
  couldNotReasonablyPrevent : Option Bool
  reasonableMeasuresTaken : Option Bool
  deriving Repr, DecidableEq, BEq

/-- Claims expressly excluded as defences by the opening clause of `s. 4B(3)`. -/
structure NonDefence4B3Claims where
  actualDropperNotProsecuted : Bool
  withoutConsentOrKnowledge : Bool
  deriving Repr, DecidableEq, BEq

def defence4B3 (d : Defence4B3Facts) : Option Bool :=
  disj d.couldNotReasonablyPrevent d.reasonableMeasuresTaken

def eval4BIncident (f : DroppedObjectIncidentFacts) : Option Bool :=
  let base := conj f.droppedOrAllowedToFall
    (conj f.fromBuilding f.dangerOrInjuryInOrNearPublicPlace)
  applySaving35 base f.s35LawfulAuthority

def eval4B1 (f : DroppedObject4B1Facts) : Option Bool :=
  conj (eval4BIncident f.incident) f.isDropperOrAllower

def eval4B2 (f : DroppedObject4B2Facts) (d : Defence4B3Facts)
    (_nonDefences : NonDefence4B3Claims) : Option Bool :=
  let aggravated := conj (eval4BIncident f.incident)
    (conj f.inCourseOfConstructionRepairOrDecoration (actor4B2Covered f.actor))
  unlessTrue aggravated (defence4B3 d)

theorem eval4B1_eq_true_iff (f : DroppedObject4B1Facts) :
    eval4B1 f = some true ↔
      f.incident.droppedOrAllowedToFall = some true ∧
      f.incident.fromBuilding = some true ∧
      f.incident.dangerOrInjuryInOrNearPublicPlace = some true ∧
      f.incident.s35LawfulAuthority = some false ∧
      f.isDropperOrAllower = some true := by
  simp [eval4B1, eval4BIncident, applySaving35, unlessTrue_eq_some_true_iff,
    conj_eq_some_true_iff, and_assoc]

theorem eval4B2_eq_true_iff (f : DroppedObject4B2Facts) (d : Defence4B3Facts)
    (nd : NonDefence4B3Claims) :
    eval4B2 f d nd = some true ↔
      eval4BIncident f.incident = some true ∧
      f.inCourseOfConstructionRepairOrDecoration = some true ∧
      actor4B2Covered f.actor = some true ∧
      d.couldNotReasonablyPrevent = some false ∧
      d.reasonableMeasuresTaken = some false := by
  unfold eval4B2 defence4B3
  rw [unlessTrue_eq_some_true_iff, conj_eq_some_true_iff, conj_eq_some_true_iff]
  cases d.couldNotReasonablyPrevent with
  | none =>
    cases d.reasonableMeasuresTaken with
    | none => simp [disj]
    | some b => cases b <;> simp [disj]
  | some a =>
    cases a <;> cases d.reasonableMeasuresTaken with
    | none => simp [disj]
    | some b => cases b <;> simp [disj]

/-- `s. 4B(2)` requires the shared passive incident core (independent of
whether the contractor personally dropped the object or allowed it to fall). -/
theorem s4B2_requires_s4B1_core (f : DroppedObject4B2Facts) (d : Defence4B3Facts)
    (nd : NonDefence4B3Claims) (h : eval4B2 f d nd = some true) :
    eval4BIncident f.incident = some true :=
  ((eval4B2_eq_true_iff f d nd).mp h).1

/-- A contractor who is not the dropper or allower is acquitted under `s. 4B(1)`
yet can still be liable under `s. 4B(2)` when the passive incident core holds. -/
theorem s4B2_independent_of_dropper_actor (inc : DroppedObjectIncidentFacts)
    (f2 : DroppedObject4B2Facts) (d : Defence4B3Facts) (nd : NonDefence4B3Claims)
    (hSame : f2.incident = inc)
    (hInc : eval4BIncident inc = some true)
    (hWork : f2.inCourseOfConstructionRepairOrDecoration = some true)
    (hAct : actor4B2Covered f2.actor = some true)
    (hD1 : d.couldNotReasonablyPrevent = some false)
    (hD2 : d.reasonableMeasuresTaken = some false) :
    eval4B1 ⟨inc, some false⟩ = some false ∧ eval4B2 f2 d nd = some true := by
  constructor
  · exact conj_false_right _
  · exact (eval4B2_eq_true_iff f2 d nd).mpr ⟨hSame ▸ hInc, hWork, hAct, hD1, hD2⟩

theorem s4B3_non_defences_irrelevant (f : DroppedObject4B2Facts) (d : Defence4B3Facts)
    (nd1 nd2 : NonDefence4B3Claims) :
    eval4B2 f d nd1 = eval4B2 f d nd2 := rfl

theorem s4B3_either_limb_suffices (f : DroppedObject4B2Facts) (d : Defence4B3Facts)
    (nd : NonDefence4B3Claims)
    (h : d.couldNotReasonablyPrevent = some true ∨ d.reasonableMeasuresTaken = some true) :
    eval4B2 f d nd = some false := by
  have hd : defence4B3 d = some true := by
    unfold defence4B3
    exact disj_eq_some_true_iff.mpr h
  unfold eval4B2
  rw [hd]
  unfold unlessTrue
  cases conj (eval4BIncident f.incident)
      (conj f.inCourseOfConstructionRepairOrDecoration (actor4B2Covered f.actor)) with
  | none => rfl
  | some b => cases b <;> rfl

theorem eval4BIncident_mono {a b : DroppedObjectIncidentFacts}
    (h1 : infoRefines a.droppedOrAllowedToFall b.droppedOrAllowedToFall)
    (h2 : infoRefines a.fromBuilding b.fromBuilding)
    (h3 : infoRefines a.dangerOrInjuryInOrNearPublicPlace b.dangerOrInjuryInOrNearPublicPlace)
    (h4 : infoRefines a.s35LawfulAuthority b.s35LawfulAuthority) :
    infoRefines (eval4BIncident a) (eval4BIncident b) :=
  unlessTrue_mono (conj_mono h1 (conj_mono h2 h3)) h4

theorem eval4B1_mono {a b : DroppedObject4B1Facts}
    (hInc : infoRefines (eval4BIncident a.incident) (eval4BIncident b.incident))
    (hDrop : infoRefines a.isDropperOrAllower b.isDropperOrAllower) :
    infoRefines (eval4B1 a) (eval4B1 b) :=
  conj_mono hInc hDrop

theorem eval4B2_mono {a b : DroppedObject4B2Facts} {da db : Defence4B3Facts}
    (nd : NonDefence4B3Claims)
    (hc : infoRefines (eval4BIncident a.incident) (eval4BIncident b.incident))
    (hw : infoRefines a.inCourseOfConstructionRepairOrDecoration
      b.inCourseOfConstructionRepairOrDecoration)
    (ha : infoRefines (actor4B2Covered a.actor) (actor4B2Covered b.actor))
    (hd1 : infoRefines da.couldNotReasonablyPrevent db.couldNotReasonablyPrevent)
    (hd2 : infoRefines da.reasonableMeasuresTaken db.reasonableMeasuresTaken) :
    infoRefines (eval4B2 a da nd) (eval4B2 b db nd) :=
  unlessTrue_mono (conj_mono hc (conj_mono hw ha)) (disj_mono hd1 hd2)

/-! ## 6. Section 4D — Marine littering · 第 4D 條：海上棄置廢物 -/

structure MarineLitter4D1Facts where
  depositsOrCausesOrPermits : Option Bool
  intoWatersOfHK : Option Bool
  likelySweptByTideIntoWatersOfHK : Option Bool
  placeManagedByPublicOfficerOrBody : Option Bool
  hasLawfulAuthorityOrExcuse : Option Bool
  sewageDischargeUsualCourse : Option Bool
  s35LawfulAuthority : Option Bool
  deriving Repr, DecidableEq, BEq

/-- Source, actor and nexus pair for aggravated `s. 4D(2)` liability. Notice the
public-officer/body management exclusion attaches only to the place/premises
limb, not to the vessel limb; `committedFromSource` captures the statutory
nexus that the `s. 4D(1)` offence was committed *from* that vessel, place or
premises. -/
inductive Source4D2 where
  | vessel (isOwnerOrMaster : Option Bool) (committedFromSource : Option Bool)
  | placeOrPremises (managedByPublicOfficerOrBody : Option Bool)
      (isProprietorOrOccupier : Option Bool) (committedFromSource : Option Bool)
  deriving Repr, DecidableEq, BEq

def sourceActor4D2 : Source4D2 → Option Bool
  | .vessel isOwnerOrMaster committedFromSource =>
    conj isOwnerOrMaster committedFromSource
  | .placeOrPremises managedByPublicOfficerOrBody isProprietorOrOccupier committedFromSource =>
    conj (unlessTrue isProprietorOrOccupier managedByPublicOfficerOrBody) committedFromSource

/-- Affirmative statutory defence under `s. 4D(3)` (conjunctive: both limbs required). -/
structure Defence4D3Facts where
  accidentOrCauseBeyondControl : Option Bool
  allReasonablePrecautionsAndDueDiligence : Option Bool
  deriving Repr, DecidableEq, BEq

/-- Claims expressly excluded as defences by the opening clause of `s. 4D(3)`. -/
structure NonDefence4D3Claims where
  actualOffenderNotProsecuted : Bool
  withoutKnowledgeOrConsent : Bool
  deriving Repr, DecidableEq, BEq

def defence4D3 (d : Defence4D3Facts) : Option Bool :=
  conj d.accidentOrCauseBeyondControl d.allReasonablePrecautionsAndDueDiligence

def eval4D1 (f : MarineLitter4D1Facts) : Option Bool :=
  let tidalPlace := unlessTrue f.likelySweptByTideIntoWatersOfHK
    f.placeManagedByPublicOfficerOrBody
  let location := disj f.intoWatersOfHK tidalPlace
  let act := conj f.depositsOrCausesOrPermits location
  let unexcused := unlessTrue act f.hasLawfulAuthorityOrExcuse
  let notSewage := unlessTrue unexcused f.sewageDischargeUsualCourse
  applySaving35 notSewage f.s35LawfulAuthority

def eval4D2 (f : MarineLitter4D1Facts) (src : Source4D2) (d : Defence4D3Facts)
    (_nonDefences : NonDefence4D3Claims) : Option Bool :=
  let aggravated := conj (eval4D1 f) (sourceActor4D2 src)
  unlessTrue aggravated (defence4D3 d)

theorem eval4D1_eq_true_iff (f : MarineLitter4D1Facts) :
    eval4D1 f = some true ↔
      f.depositsOrCausesOrPermits = some true ∧
      (f.intoWatersOfHK = some true ∨
        (f.likelySweptByTideIntoWatersOfHK = some true ∧
         f.placeManagedByPublicOfficerOrBody = some false)) ∧
      f.hasLawfulAuthorityOrExcuse = some false ∧
      f.sewageDischargeUsualCourse = some false ∧
      f.s35LawfulAuthority = some false := by
  simp [eval4D1, applySaving35, unlessTrue_eq_some_true_iff, conj_eq_some_true_iff,
    disj_eq_some_true_iff, and_assoc]

theorem s4D4_sewage_excludes_both (f : MarineLitter4D1Facts) (src : Source4D2)
    (d : Defence4D3Facts) (nd : NonDefence4D3Claims)
    (h : f.sewageDischargeUsualCourse = some true) :
    eval4D1 f = some false ∧ eval4D2 f src d nd = some false := by
  have h1 : eval4D1 f = some false := by
    simp [eval4D1, applySaving35, h, unlessTrue_true_right, unlessTrue_false_left]
  exact ⟨h1, by simp [eval4D2, h1, unlessTrue_false_left, conj_false_left]⟩

theorem s4D1_tidal_public_body_excluded (f : MarineLitter4D1Facts)
    (hWater : f.intoWatersOfHK = some false)
    (hPublic : f.placeManagedByPublicOfficerOrBody = some true) :
    eval4D1 f = some false := by
  simp [eval4D1, applySaving35, hWater, hPublic, unlessTrue_true_right,
    unlessTrue_false_left, conj_false_right, disj]

theorem s4D2_place_public_body_excluded (f : MarineLitter4D1Facts)
    (isPropOrOcc committedFromSource : Option Bool) (d : Defence4D3Facts)
    (nd : NonDefence4D3Claims) :
    eval4D2 f (.placeOrPremises (some true) isPropOrOcc committedFromSource) d nd =
      some false := by
  simp [eval4D2, sourceActor4D2, unlessTrue_true_right, unlessTrue_false_left,
    conj_false_left, conj_false_right]

theorem s4D2_requires_committed_from_source (f : MarineLitter4D1Facts)
    (isOwnerOrMaster managed isPropOrOcc : Option Bool)
    (d : Defence4D3Facts) (nd : NonDefence4D3Claims) :
    eval4D2 f (.vessel isOwnerOrMaster (some false)) d nd = some false ∧
    eval4D2 f (.placeOrPremises managed isPropOrOcc (some false)) d nd = some false ∧
    (eval4D1 f = some true → isOwnerOrMaster = some true → defence4D3 d = some false →
      eval4D2 f (.vessel isOwnerOrMaster none) d nd = none) := by
  refine ⟨?_, ?_, ?_⟩
  · simp [eval4D2, sourceActor4D2, conj_false_right, unlessTrue_false_left]
  · simp [eval4D2, sourceActor4D2, conj_false_right, unlessTrue_false_left]
  · intro hf ho hd
    simp [eval4D2, sourceActor4D2, hf, ho, hd, unlessTrue, conj, neg]

theorem s4D2_requires_s4D1 (f : MarineLitter4D1Facts) (src : Source4D2)
    (d : Defence4D3Facts) (nd : NonDefence4D3Claims)
    (h : eval4D2 f src d nd = some true) :
    eval4D1 f = some true := by
  unfold eval4D2 at h
  exact (conj_eq_some_true_iff.mp (unlessTrue_eq_some_true_iff.mp h).1).1

theorem s4D3_non_defences_irrelevant (f : MarineLitter4D1Facts) (src : Source4D2)
    (d : Defence4D3Facts) (nd1 nd2 : NonDefence4D3Claims) :
    eval4D2 f src d nd1 = eval4D2 f src d nd2 := rfl

theorem s4D3_single_limb_insufficient (x y : Option Bool)
    (h : x = some false ∨ y = some false) :
    defence4D3 ⟨x, y⟩ = some false := by
  unfold defence4D3
  rcases h with rfl | rfl
  · rfl
  · cases x with
    | none => rfl
    | some b => cases b <;> rfl

/-- Statutory contrast: `s. 4D(3)` (`conj`) is strictly harder to establish
than `s. 4B(3)` (`disj`). -/
theorem s4D3_strictly_stronger_than_s4B3 :
    (∀ a b : Option Bool, defence4D3 ⟨a, b⟩ = some true → defence4B3 ⟨a, b⟩ = some true) ∧
    (∃ a b : Option Bool, defence4B3 ⟨a, b⟩ = some true ∧ defence4D3 ⟨a, b⟩ = some false) := by
  constructor
  · intro a b h
    have ⟨ha, hb⟩ := conj_eq_some_true_iff.mp h
    exact disj_eq_some_true_iff.mpr (Or.inl ha)
  · exact ⟨some true, some false, rfl, rfl⟩

theorem eval4D1_mono {a b : MarineLitter4D1Facts}
    (hDep : infoRefines a.depositsOrCausesOrPermits b.depositsOrCausesOrPermits)
    (hWat : infoRefines a.intoWatersOfHK b.intoWatersOfHK)
    (hTid : infoRefines a.likelySweptByTideIntoWatersOfHK b.likelySweptByTideIntoWatersOfHK)
    (hPub : infoRefines a.placeManagedByPublicOfficerOrBody b.placeManagedByPublicOfficerOrBody)
    (hExc : infoRefines a.hasLawfulAuthorityOrExcuse b.hasLawfulAuthorityOrExcuse)
    (hSew : infoRefines a.sewageDischargeUsualCourse b.sewageDischargeUsualCourse)
    (h35 : infoRefines a.s35LawfulAuthority b.s35LawfulAuthority) :
    infoRefines (eval4D1 a) (eval4D1 b) :=
  unlessTrue_mono
    (unlessTrue_mono
      (unlessTrue_mono
        (conj_mono hDep (disj_mono hWat (unlessTrue_mono hTid hPub)))
        hExc)
      hSew)
    h35

theorem eval4D2_mono {a b : MarineLitter4D1Facts} {sa sb : Source4D2}
    {da db : Defence4D3Facts} (nd : NonDefence4D3Claims)
    (h1 : infoRefines (eval4D1 a) (eval4D1 b))
    (hs : infoRefines (sourceActor4D2 sa) (sourceActor4D2 sb))
    (hd1 : infoRefines da.accidentOrCauseBeyondControl db.accidentOrCauseBeyondControl)
    (hd2 : infoRefines da.allReasonablePrecautionsAndDueDiligence
      db.allReasonablePrecautionsAndDueDiligence) :
    infoRefines (eval4D2 a sa da nd) (eval4D2 b sb db nd) :=
  unlessTrue_mono (conj_mono h1 hs) (conj_mono hd1 hd2)

/-! ## 7. Section 4E — Powers of entry, dwelling warrant and obstruction · 第 4E 條：進入等的權力 -/

inductive AuthorizingDirector where
  | foodAndEnvHygiene
  | marine
  | other
  deriving Repr, DecidableEq, BEq

def director4E1Valid : Option AuthorizingDirector → Option Bool
  | some .foodAndEnvHygiene => some true
  | some .marine => some true
  | some .other => some false
  | none => none

structure Auth4E1 where
  director : Option AuthorizingDirector
  inWriting : Option Bool
  isPublicOfficer : Option Bool
  deriving Repr, DecidableEq, BEq

def authorized4E1 (a : Auth4E1) : Option Bool :=
  conj (director4E1Valid a.director) (conj a.inWriting a.isPublicOfficer)

structure Warrant4E5 where
  magistrateSatisfiedByOath : Option Bool
  reasonableGroundSuspecting4D : Option Bool
  permissionRefusedOrApprehended : Option Bool
  warrantIssued : Option Bool
  deriving Repr, DecidableEq, BEq

def warrantValid4E5 (w : Warrant4E5) : Option Bool :=
  conj w.magistrateSatisfiedByOath
    (conj w.reasonableGroundSuspecting4D
      (conj w.permissionRefusedOrApprehended w.warrantIssued))

inductive Target4E3 where
  | nonDwellingVessel (isWarship : Option Bool)
  | dwellingVessel (masterPermission : Option Bool) (warrant : Warrant4E5)
  | nonDwellingPlaceOrPremises
  | solelyDwellingPremises (occupierOrInChargePermission : Option Bool) (warrant : Warrant4E5)
  deriving Repr, DecidableEq, BEq

def targetEntry4E3 (reasonablySuspects4D : Option Bool) : Target4E3 → Option Bool
  | .nonDwellingVessel isWarship => conj reasonablySuspects4D (neg isWarship)
  | .dwellingVessel perm w => disj (conj reasonablySuspects4D perm) (warrantValid4E5 w)
  | .nonDwellingPlaceOrPremises => reasonablySuspects4D
  | .solelyDwellingPremises perm w => disj (conj reasonablySuspects4D perm) (warrantValid4E5 w)

/-- `s. 4E(2)`: street/general power to require name, address and ID on reasonable suspicion. -/
def requirement4E2Valid (a : Auth4E1) (reasonablySuspects4D : Option Bool) : Option Bool :=
  conj (authorized4E1 a) reasonablySuspects4D

/-- `s. 4E(3)–(5)`: boarding/entry power subject to warship and dwelling exclusions.
A valid `s. 4E(5)` magistrate's warrant independently authorizes entry to a dwelling
vessel or solely-dwelling premises even when the executing officer lacks personal
`s. 4E(3)` suspicion. -/
def entryPermitted4E3 (a : Auth4E1) (reasonablySuspects4D : Option Bool)
    (target : Target4E3) : Option Bool :=
  conj (authorized4E1 a) (targetEntry4E3 reasonablySuspects4D target)

/-- `s. 4E(6)`: on-board/on-premises power requires both that the officer is
authorized to board or enter under `s. 4E(3)–(5)` AND that the officer has
actually boarded the vessel or entered the place or premises under `s. 4E`
(`officerBoardedOrEnteredUnder4E`). -/
def requirement4E6Valid (a : Auth4E1) (reasonablySuspects4D : Option Bool)
    (target : Target4E3)
    (officerBoardedOrEnteredUnder4E personOnBoardOrPremises : Option Bool) :
    Option Bool :=
  conj (entryPermitted4E3 a reasonablySuspects4D target)
    (conj officerBoardedOrEnteredUnder4E personOnBoardOrPremises)

/-- `s. 4E(7)` production duty (triggered when required by person present). -/
def productionDuty4E7 (enteredUnder4E requiredToProduce : Option Bool) : Option Bool :=
  conj enteredUnder4E requiredToProduce

/-- `s. 4E(8)` warrant-entry production duty (where reasonably practicable). -/
def productionDuty4E8 (enteredUnderWarrant4E5 reasonablyPracticable : Option Bool) : Option Bool :=
  conj enteredUnderWarrant4E5 reasonablyPracticable

/-- Facts for `s. 4E(9)`, separating non-inspection compliance duties under
`s. 4E(2)`/`(6)` (`gaveNameAndAddress` and `metOtherNonInspectionRequirements`)
from refusal to permit inspection of documentary evidence of identity, which is
governed separately by `s. 4E(9)(b)` (`without reasonable excuse`). -/
structure Offence4E9Facts where
  validRequirementUnder2Or6 : Option Bool
  /-- Whether the person stated their name and address when required. -/
  gaveNameAndAddress : Option Bool
  /-- Whether the person complied with any other non-inspection requirement
  under `s. 4E(2)` or `(6)` (expressly excluding permitting inspection of
  documentary ID, which is evaluated solely under `s. 4E(9)(b)`). -/
  metOtherNonInspectionRequirements : Option Bool
  failsToPermitIdInspection : Option Bool
  hasReasonableExcuseForRefusingInspection : Option Bool
  /-- `s. 4E(9)(c)` nexus qualifying all three sub-limbs: "in purported compliance
  with the requirement" (而其意是藉以遵從上述要求的). -/
  inPurportedCompliance : Option Bool
  producesMateriallyFalseDoc : Option Bool
  knowsDocFalse : Option Bool
  recklessAsToTruth : Option Bool
  producesDocWithIntentToMislead : Option Bool
  s35LawfulAuthority : Option Bool
  deriving Repr, DecidableEq, BEq

/-- Non-inspection failure limb `s. 4E(9)(a)`: true iff the person failed to
give name and address or failed another non-inspection requirement (never
triggered merely by refusing ID inspection under `s. 4E(9)(b)`). -/
def limb4E9A (f : Offence4E9Facts) : Option Bool :=
  disj (neg f.gaveNameAndAddress) (neg f.metOtherNonInspectionRequirements)

def limb4E9C (f : Offence4E9Facts) : Option Bool :=
  conj f.inPurportedCompliance
    (disj
      (conj f.producesMateriallyFalseDoc (disj f.knowsDocFalse f.recklessAsToTruth))
      f.producesDocWithIntentToMislead)

def eval4E9 (f : Offence4E9Facts) : Option Bool :=
  let limbB := unlessTrue f.failsToPermitIdInspection f.hasReasonableExcuseForRefusingInspection
  let conduct := disj (limb4E9A f) (disj limbB (limb4E9C f))
  applySaving35 (conj f.validRequirementUnder2Or6 conduct) f.s35LawfulAuthority

theorem s4E3_warship_never_boardable (a : Auth4E1) (susp : Option Bool) :
    entryPermitted4E3 a susp (.nonDwellingVessel (some true)) = some false := by
  simp [entryPermitted4E3, targetEntry4E3, neg, conj_false_right]

theorem s4E4_dwelling_vessel_blocked_without_perm_or_warrant
    (a : Auth4E1) (susp : Option Bool) (w : Warrant4E5) (hw : w.warrantIssued = some false) :
    entryPermitted4E3 a susp (.dwellingVessel (some false) w) = some false := by
  have hwFalse : warrantValid4E5 w = some false := by
    simp [warrantValid4E5, hw, conj_false_right]
  simp [entryPermitted4E3, targetEntry4E3, hwFalse, conj_false_right, disj]

theorem s4E4_dwelling_premises_blocked_without_perm_or_warrant
    (a : Auth4E1) (susp : Option Bool) (w : Warrant4E5) (hw : w.warrantIssued = some false) :
    entryPermitted4E3 a susp (.solelyDwellingPremises (some false) w) = some false := by
  have hwFalse : warrantValid4E5 w = some false := by
    simp [warrantValid4E5, hw, conj_false_right]
  simp [entryPermitted4E3, targetEntry4E3, hwFalse, conj_false_right, disj]

theorem s4E5_warrant_authorizes_without_officer_suspicion
    (a : Auth4E1) (susp perm : Option Bool) (w : Warrant4E5)
    (hAuth : authorized4E1 a = some true)
    (hW : warrantValid4E5 w = some true) :
    entryPermitted4E3 a susp (.dwellingVessel perm w) = some true ∧
    entryPermitted4E3 a susp (.solelyDwellingPremises perm w) = some true := by
  simp [entryPermitted4E3, targetEntry4E3, hAuth, hW, disj_true_right, conj]

theorem s4E1_requires_written_director_auth (a : Auth4E1) (susp : Option Bool)
    (target : Target4E3) (h : entryPermitted4E3 a susp target = some true) :
    a.director.isSome = true ∧ a.inWriting = some true ∧ a.isPublicOfficer = some true := by
  have ha : authorized4E1 a = some true := (conj_eq_some_true_iff.mp h).1
  unfold authorized4E1 at ha
  have ⟨hd, hrest⟩ := conj_eq_some_true_iff.mp ha
  have ⟨hw, hp⟩ := conj_eq_some_true_iff.mp hrest
  cases hdir : a.director with
  | none => simp [hdir, director4E1Valid] at hd
  | some d => exact ⟨rfl, hw, hp⟩

theorem s4E1_other_director_rejected (inWriting isPublicOfficer susp : Option Bool)
    (target : Target4E3) :
    authorized4E1 ⟨some .other, inWriting, isPublicOfficer⟩ = some false ∧
    entryPermitted4E3 ⟨some .other, inWriting, isPublicOfficer⟩ susp target = some false := by
  exact ⟨rfl, rfl⟩

theorem s4E9_requires_valid_requirement (f : Offence4E9Facts) (h : eval4E9 f = some true) :
    f.validRequirementUnder2Or6 = some true := by
  unfold eval4E9 applySaving35 at h
  exact (conj_eq_some_true_iff.mp (unlessTrue_eq_some_true_iff.mp h).1).1

theorem s4E9_intent_to_mislead_independent_of_material_falsity (f : Offence4E9Facts)
    (hReq : f.validRequirementUnder2Or6 = some true)
    (hPurp : f.inPurportedCompliance = some true)
    (hMislead : f.producesDocWithIntentToMislead = some true)
    (h35 : f.s35LawfulAuthority = some false) :
    eval4E9 f = some true := by
  have hc : limb4E9C f = some true :=
    conj_eq_some_true_iff.mpr ⟨hPurp, disj_eq_some_true_iff.mpr (Or.inr hMislead)⟩
  unfold eval4E9 applySaving35
  rw [unlessTrue_eq_some_true_iff, conj_eq_some_true_iff, disj_eq_some_true_iff,
    disj_eq_some_true_iff]
  exact ⟨⟨hReq, Or.inr (Or.inr hc)⟩, h35⟩

theorem s4E9C_requires_purported_compliance (f : Offence4E9Facts) :
    limb4E9C { f with inPurportedCompliance := some false } = some false ∧
    (f.inPurportedCompliance = none →
      disj (conj f.producesMateriallyFalseDoc (disj f.knowsDocFalse f.recklessAsToTruth))
        f.producesDocWithIntentToMislead = some true →
      limb4E9C f = none) := by
  constructor
  · rfl
  · intro hp hsub
    unfold limb4E9C
    rw [hp, hsub]
    rfl

/-- An officer who had permission to enter under `s. 4E(3)` yet stayed outside
(`officerBoardedOrEnteredUnder4E = some false`) cannot make a valid `s. 4E(6)`
requirement. -/
theorem s4E6_requires_actual_boarding_or_entry
    (a : Auth4E1) (susp : Option Bool) (target : Target4E3)
    (personPresent : Option Bool) :
    requirement4E6Valid a susp target (some false) personPresent = some false ∧
    (entryPermitted4E3 a susp target = some true →
      personPresent = some true →
      requirement4E6Valid a susp target none personPresent = none) := by
  refine ⟨?_, ?_⟩
  · simp [requirement4E6Valid, conj_false_left, conj_false_right]
  · intro he hp
    simp [requirement4E6Valid, he, hp, conj]

theorem s4E9_reasonable_excuse_clears_limb_b_only (f : Offence4E9Facts)
    (hName : f.gaveNameAndAddress = some true)
    (hOther : f.metOtherNonInspectionRequirements = some true)
    (hC : limb4E9C f = some false)
    (hExc : f.hasReasonableExcuseForRefusingInspection = some true) :
    eval4E9 f = some false := by
  simp [eval4E9, limb4E9A, applySaving35, hName, hOther, hC, hExc, neg,
    unlessTrue_true_right, unlessTrue_false_left, conj_false_right, disj]

theorem eval4E9_mono {a b : Offence4E9Facts}
    (hReq : infoRefines a.validRequirementUnder2Or6 b.validRequirementUnder2Or6)
    (hName : infoRefines a.gaveNameAndAddress b.gaveNameAndAddress)
    (hOther : infoRefines a.metOtherNonInspectionRequirements
      b.metOtherNonInspectionRequirements)
    (hB : infoRefines a.failsToPermitIdInspection b.failsToPermitIdInspection)
    (hExc : infoRefines a.hasReasonableExcuseForRefusingInspection
      b.hasReasonableExcuseForRefusingInspection)
    (hPurp : infoRefines a.inPurportedCompliance b.inPurportedCompliance)
    (hMat : infoRefines a.producesMateriallyFalseDoc b.producesMateriallyFalseDoc)
    (hKnow : infoRefines a.knowsDocFalse b.knowsDocFalse)
    (hReck : infoRefines a.recklessAsToTruth b.recklessAsToTruth)
    (hMis : infoRefines a.producesDocWithIntentToMislead b.producesDocWithIntentToMislead)
    (h35 : infoRefines a.s35LawfulAuthority b.s35LawfulAuthority) :
    infoRefines (eval4E9 a) (eval4E9 b) :=
  unlessTrue_mono
    (conj_mono hReq
      (disj_mono (disj_mono (neg_mono hName) (neg_mono hOther))
        (disj_mono
          (unlessTrue_mono hB hExc)
          (conj_mono hPurp (disj_mono (conj_mono hMat (disj_mono hKnow hReck)) hMis)))))
    h35

/-! ## 8. Section 31 — Occupier liability for `ss. 4(1), 4(14), 4A` · 第 31 條：處所佔用人的法律責任 -/

inductive OffenceKindFor31 where
  | s4_1
  | s4_14
  | s4A
  | other (label : String)
  deriving Repr, DecidableEq, BEq

def s31PredicateApplies : OffenceKindFor31 → Option Bool
  | .s4_1 | .s4_14 | .s4A => some true
  | .other _ => some false

def s31FlatProvisoAllows (letInFlats occupierOfOffendingFlat : Option Bool) : Option Bool :=
  disj (neg letInFlats) occupierOfOffendingFlat

structure Occupier31Facts where
  offenceKind : OffenceKindFor31
  offenceCommitted : Option Bool
  atOnOrFromPremises : Option Bool
  personInActualOccupation : Option Bool
  actualOffenderFirstConvicted : Option Bool
  dwellingHouseLetInFlats : Option Bool
  personIsOccupierOfOffendingFlat : Option Bool
  s35LawfulAuthority : Option Bool
  deriving Repr, DecidableEq, BEq

def eval31 (f : Occupier31Facts) : Option Bool :=
  let base := conj (s31PredicateApplies f.offenceKind)
    (conj f.offenceCommitted (conj f.atOnOrFromPremises f.personInActualOccupation))
  let notPreempted := unlessTrue base f.actualOffenderFirstConvicted
  let proviso := conj notPreempted
    (s31FlatProvisoAllows f.dwellingHouseLetInFlats f.personIsOccupierOfOffendingFlat)
  applySaving35 proviso f.s35LawfulAuthority

theorem s31_only_s4_1_s4_14_s4A (f : Occupier31Facts) (h : eval31 f = some true) :
    f.offenceKind = .s4_1 ∨ f.offenceKind = .s4_14 ∨ f.offenceKind = .s4A := by
  unfold eval31 applySaving35 at h
  have h1 := (conj_eq_some_true_iff.mp (unlessTrue_eq_some_true_iff.mp h).1).1
  have h2 := (unlessTrue_eq_some_true_iff.mp h1).1
  have hPred := (conj_eq_some_true_iff.mp h2).1
  cases hk : f.offenceKind with
  | s4_1 => exact Or.inl rfl
  | s4_14 => exact Or.inr (Or.inl rfl)
  | s4A => exact Or.inr (Or.inr rfl)
  | other label => simp [hk, s31PredicateApplies] at hPred

theorem s31_excludes_s4B_and_s4D (f : Occupier31Facts) :
    eval31 { f with offenceKind := .other "s4B" } = some false ∧
    eval31 { f with offenceKind := .other "s4D" } = some false := by
  constructor <;>
    simp [eval31, applySaving35, s31PredicateApplies, conj_false_left, unlessTrue_false_left]

theorem s31_first_conviction_preempts_occupier (f : Occupier31Facts)
    (h : f.actualOffenderFirstConvicted = some true) :
    eval31 f = some false := by
  simp [eval31, applySaving35, h, unlessTrue_true_right, unlessTrue_false_left, conj_false_left]

theorem s31_flat_proviso_protects_non_flat_occupier (f : Occupier31Facts)
    (hFlats : f.dwellingHouseLetInFlats = some true)
    (hNotOcc : f.personIsOccupierOfOffendingFlat = some false) :
    eval31 f = some false := by
  simp [eval31, applySaving35, s31FlatProvisoAllows, hFlats, hNotOcc, neg, disj,
    conj_false_right, unlessTrue_false_left]

/-- End-to-end `s. 4A` → `s. 31` occupier liability composition preserving `penaltyS4A`. -/
def eval31For4A (f4A : Obstruction4AFacts)
    (atOnOrFromPremises personInActualOccupation actualOffenderFirstConvicted
     dwellingHouseLetInFlats personIsOccupierOfOffendingFlat : Option Bool) :
    Option Bool × PenaltySpec :=
  let occ : Occupier31Facts := {
    offenceKind := .s4A
    offenceCommitted := eval4A f4A
    atOnOrFromPremises := atOnOrFromPremises
    personInActualOccupation := personInActualOccupation
    actualOffenderFirstConvicted := actualOffenderFirstConvicted
    dwellingHouseLetInFlats := dwellingHouseLetInFlats
    personIsOccupierOfOffendingFlat := personIsOccupierOfOffendingFlat
    s35LawfulAuthority := f4A.s35LawfulAuthority
  }
  (eval31 occ, penaltyS4A)

theorem eval31_mono {a b : Occupier31Facts}
    (hk : infoRefines (s31PredicateApplies a.offenceKind) (s31PredicateApplies b.offenceKind))
    (hc : infoRefines a.offenceCommitted b.offenceCommitted)
    (hp : infoRefines a.atOnOrFromPremises b.atOnOrFromPremises)
    (ho : infoRefines a.personInActualOccupation b.personInActualOccupation)
    (hpre : infoRefines a.actualOffenderFirstConvicted b.actualOffenderFirstConvicted)
    (hf : infoRefines a.dwellingHouseLetInFlats b.dwellingHouseLetInFlats)
    (hfo : infoRefines a.personIsOccupierOfOffendingFlat b.personIsOccupierOfOffendingFlat)
    (h35 : infoRefines a.s35LawfulAuthority b.s35LawfulAuthority) :
    infoRefines (eval31 a) (eval31 b) :=
  unlessTrue_mono
    (conj_mono
      (unlessTrue_mono (conj_mono hk (conj_mono hc (conj_mono hp ho))) hpre)
      (disj_mono (neg_mono hf) hfo))
    h35

end HKLaw.Cap228PublicNuisance
