import HKLaw.Charter
import HKLaw.FineAnomalies
import HKLaw.FineData

/-!
# Summary Offences Ordinance (Cap. 228): weapons, simulated bombs, impersonation, obstruction and arrest · 簡易程序治罪條例（第 228 章）：武器、假炸彈、假冒、阻礙及拘捕

Models ss. 17, 19, 22, 23, 27, 34 and 35 of the *Summary Offences Ordinance*
(Cap. 228), edition `2026-05-14`, release `a06088fd2679d2bf48262ac6`
(Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK. The
Government of the Hong Kong Special Administrative Region and relevant
organisations retain intellectual property rights in the data.):

* https://www.elegislation.gov.hk/hk/cap228!en · https://www.elegislation.gov.hk/hk/cap228!zh-Hant-HK
* s. 17 (`s17`): https://www.elegislation.gov.hk/hk/cap228/s17
* s. 19 (`s19`): https://www.elegislation.gov.hk/hk/cap228/s19
* s. 22 (`s22`): https://www.elegislation.gov.hk/hk/cap228/s22
* s. 23 (`s23`): https://www.elegislation.gov.hk/hk/cap228/s23
* s. 27 (`s27`): https://www.elegislation.gov.hk/hk/cap228/s27
* s. 34 (`s34`): https://www.elegislation.gov.hk/hk/cap228/s34
* s. 35 (`s35`): https://www.elegislation.gov.hk/hk/cap228/s35

Uses strong Kleene logic from `HKLaw.Charter` (`conj`, `disj`) together with
`neg`, `unlessTrue` and the information ordering `infoRefines` (`none ⊑ some b`).
Missing observations remain `none`. All factual findings (possession, intent,
lawful authority, reasonable excuse, public duty, ownership/authorization and
prior punishment/compensation) belong to the caller. Common-law glosses—such as
the *ejusdem generis* restriction on `s. 17` `"other instrument"` (*HKSAR v Chan
Chun Kit* [2022] HKCFA 15), intentionality in `s. 23` despite the absence of
`"wilfully"`, and knowledge of falsity in `s. 22(1)`—likewise remain caller
inputs. This module models only the stated statutory conditions and penalties,
not guilt or sentencing.

In the source snapshot, `s. 17`, `s. 19(1)` and `s. 23` appear in
`HKLaw.Fines.Snapshot.batch010`, while `s. 22(1)` is withheld from `FineData`
because the English text prints `"level l"` where the Chinese text prints
`「第1級罰款」`; that row is tracked in `HKLaw.FineAnomalies.spellingControls`
and gated via `s22Penalty?`.
No overlap with ss. 4A/4B/4D/4E/31 or ss. 7/7A/Schedule.
-/

namespace HKLaw.Cap228PublicOrder

open HKLaw.Charter (conj disj)
open HKLaw.Fines (amount Cue Occurrence)
open HKLaw.Fines.Snapshot (batch010)
open HKLaw.FineAnomalies (spellingControls verifiedSpellingAmount)

/-! ## Strong-Kleene primitives and information order · 強三值邏輯與資訊序 -/

/-- Strong-Kleene negation preserving unknown (`none`). -/
def neg : Option Bool → Option Bool
  | some b => some (!b)
  | none => none

/-- Base condition holds and exception/shield is known false. -/
def unlessTrue (base shield : Option Bool) : Option Bool :=
  conj base (neg shield)

/-- Information refinement order on `Option Bool`: `none ⊑ some b`. -/
def infoRefines : Option Bool → Option Bool → Prop
  | none, _ => True
  | some a, some b => a = b
  | some _, none => False

theorem infoRefines_refl (x : Option Bool) : infoRefines x x := by
  cases x <;> trivial

theorem infoRefines_trans {x y z : Option Bool}
    (h1 : infoRefines x y) (h2 : infoRefines y z) : infoRefines x z := by
  cases x <;> cases y <;> cases z <;> simp_all [infoRefines]

theorem neg_mono {a b : Option Bool} (h : infoRefines a b) :
    infoRefines (neg a) (neg b) := by
  cases a <;> cases b <;> simp_all [infoRefines, neg]

theorem conj_eq_some_true (a b : Option Bool) :
    conj a b = some true ↔ a = some true ∧ b = some true := by
  rcases a with _ | (_ | _) <;> rcases b with _ | (_ | _) <;> decide

theorem disj_eq_some_true (a b : Option Bool) :
    disj a b = some true ↔ a = some true ∨ b = some true := by
  rcases a with _ | (_ | _) <;> rcases b with _ | (_ | _) <;> decide

theorem disj_eq_some_false (a b : Option Bool) :
    disj a b = some false ↔ a = some false ∧ b = some false := by
  rcases a with _ | (_ | _) <;> rcases b with _ | (_ | _) <;> decide

theorem conj_some_false_left (b : Option Bool) : conj (some false) b = some false := by
  rcases b with _ | (_ | _) <;> rfl

theorem conj_some_false_right (a : Option Bool) : conj a (some false) = some false := by
  rcases a with _ | (_ | _) <;> rfl

theorem disj_some_true_left (b : Option Bool) : disj (some true) b = some true := by
  rcases b with _ | (_ | _) <;> rfl

theorem disj_some_true_right (a : Option Bool) : disj a (some true) = some true := by
  rcases a with _ | (_ | _) <;> rfl

theorem neg_eq_some_true (a : Option Bool) :
    neg a = some true ↔ a = some false := by
  rcases a with _ | (_ | _) <;> decide

theorem unlessTrue_eq_some_true (a s : Option Bool) :
    unlessTrue a s = some true ↔ a = some true ∧ s = some false := by
  unfold unlessTrue
  rw [conj_eq_some_true, neg_eq_some_true]

theorem conj_mono {a a' b b' : Option Bool}
    (ha : infoRefines a a') (hb : infoRefines b b') :
    infoRefines (conj a b) (conj a' b') := by
  rcases a with _ | (_ | _) <;> rcases a' with _ | (_ | _) <;>
    rcases b with _ | (_ | _) <;> rcases b' with _ | (_ | _) <;>
    simp_all [infoRefines, conj]

theorem disj_mono {a a' b b' : Option Bool}
    (ha : infoRefines a a') (hb : infoRefines b b') :
    infoRefines (disj a b) (disj a' b') := by
  rcases a with _ | (_ | _) <;> rcases a' with _ | (_ | _) <;>
    rcases b with _ | (_ | _) <;> rcases b' with _ | (_ | _) <;>
    simp_all [infoRefines, disj]

theorem unlessTrue_mono {a a' s s' : Option Bool}
    (ha : infoRefines a a') (hs : infoRefines s s') :
    infoRefines (unlessTrue a s) (unlessTrue a' s') :=
  conj_mono ha (neg_mono hs)

/-! ## s. 35 · lawful authority shield · 第 35 條：根據合法權限而作出的作為

Paired statutory text (`Cap. 228`, `s35`, edition `2026-05-14`):
- EN: "Nothing in this Ordinance shall operate to the restraint or punishment of any act or thing done under or sanctioned by lawful authority."
- ZH: 「本條例的任何規定，均不得對根據合法權限進行，或經合法權限認許的任何作為或事項，加以限制或懲罰。」

Related definition (`Cap. 228`, `s2(1)`, edition `2026-05-14`):
- EN: "lawful authority (合法權限) extends to and denotes any permission which may be lawfully given by a public officer or department or by a private person;"
- ZH: 「合法權限 (lawful authority)的意義可擴及並表示公職人員或公共機關或私人可依法給予的任何許可；」
-/

/-- Section 35 bars both restraint and punishment of acts done under or
sanctioned by lawful authority. -/
def lawfulAuthorityShield (doneUnderLawfulAuthority base : Option Bool) : Option Bool :=
  unlessTrue base doneUnderLawfulAuthority

theorem lawfulAuthorityShield_blocks (base : Option Bool) :
    lawfulAuthorityShield (some true) base = some false := by
  unfold lawfulAuthorityShield unlessTrue neg
  exact conj_some_false_right base

theorem lawfulAuthorityShield_unknown :
    lawfulAuthorityShield none (some true) = none := rfl

theorem lawfulAuthorityShield_mono {s s' b b' : Option Bool}
    (hs : infoRefines s s') (hb : infoRefines b b') :
    infoRefines (lawfulAuthorityShield s b) (lawfulAuthorityShield s' b') :=
  unlessTrue_mono hb hs

/-! ## Penalty specs and `FineData.Snapshot.batch010` anchors · 罰則與快照核對 -/

/-- Whether imprisonment is an alternative (`or`) or cumulative (`and`) penalty. -/
inductive FineCustodyMode where
  | fineOrImprisonment
  | fineAndImprisonment
  deriving Repr, DecidableEq, BEq

structure PenaltySpec where
  level : Nat
  hkd : Nat
  custodyMonths : Nat
  mode : FineCustodyMode
  deriving Repr, DecidableEq, BEq

def s17Penalty : PenaltySpec := ⟨2, 5000, 24, .fineOrImprisonment⟩
def s19Penalty : PenaltySpec := ⟨2, 5000, 12, .fineOrImprisonment⟩
def s23Penalty : PenaltySpec := ⟨1, 2000, 6, .fineAndImprisonment⟩

def s22SpellingControl : HKLaw.FineAnomalies.SpellingControl :=
  ⟨"228", "s22_1", "level l", 1⟩

/-- Section 22(1) penalty specification, gated by
`HKLaw.FineAnomalies.verifiedSpellingAmount` because the English snapshot
prints `"level l"` where the Chinese text prints `「第1級罰款」`. Returns
`none` unless `verifiedCopyConfirmed = some true`. -/
def s22Penalty? (verifiedCopyConfirmed : Option Bool) : Option PenaltySpec :=
  (verifiedSpellingAmount s22SpellingControl verifiedCopyConfirmed).map fun hkd =>
    ⟨s22SpellingControl.tcLevel, hkd, 6, .fineOrImprisonment⟩

def cap228RowMatches (rows : List Occurrence) (src : String)
    (lvl hkd : Nat) (cue : Cue) (flags : String) : Bool :=
  rows.any fun r =>
    r.chapter == "228" && r.version == "2026-05-14" && r.source == src &&
    r.ordinal == 1 && r.level == lvl && r.hkd == hkd &&
    r.cue == cue && r.flags == flags

/-- Anchors `s. 17`, `s. 19(1)` and `s. 23` directly to `batch010.rows` and
`HKLaw.Fines.amount`, verifies `s. 22(1)` is tracked in
`HKLaw.FineAnomalies.spellingControls`, and confirms `s. 22`, `s. 22(1)`,
`s. 27`, `s. 34` and `s. 35` have no `batch010` fine rows for Cap. 228. -/
theorem cap228_public_order_batch010_anchored :
    cap228RowMatches batch010.rows "s17" 2 5000 .liability "custody" = true ∧
    cap228RowMatches batch010.rows "s19_1" 2 5000 .liability "custody,qualification" = true ∧
    cap228RowMatches batch010.rows "s23" 1 2000 .liability "custody" = true ∧
    amount s17Penalty.level = some s17Penalty.hkd ∧
    amount s19Penalty.level = some s19Penalty.hkd ∧
    amount s23Penalty.level = some s23Penalty.hkd ∧
    s22SpellingControl ∈ spellingControls ∧
    (batch010.rows.filter fun r =>
      r.chapter == "228" &&
      (r.source == "s22" || r.source == "s22_1" || r.source == "s27" ||
       r.source == "s34" || r.source == "s35")).isEmpty = true := by
  decide +kernel

/-- Contrasts the disjunctive (`or`) penalty mode of ss. 17, 19(1) and verified
s. 22(1) against the cumulative (`and`) penalty mode of s. 23. -/
theorem fine_mode_distinction :
    s17Penalty.mode = .fineOrImprisonment ∧
    s19Penalty.mode = .fineOrImprisonment ∧
    (s22Penalty? (some true)).map PenaltySpec.mode = some .fineOrImprisonment ∧
    s23Penalty.mode = .fineAndImprisonment ∧
    [s17Penalty, s19Penalty, s23Penalty].map PenaltySpec.custodyMonths = [24, 12, 6] ∧
    (s22Penalty? (some true)).map PenaltySpec.custodyMonths = some 6 := by
  decide

/-! ## s. 17 · possession of offensive weapon, etc., with category-matched intent · 第 17 條：管有攻擊性武器等，並具相應類別意圖

Paired statutory text (`Cap. 228`, `s17`, edition `2026-05-14`):
- EN: "Any person who has in his possession any wrist restraint or other instrument or article manufactured for the purpose of physically restraining a person, any handcuffs or thumbcuffs, any offensive weapon, or any crowbar, picklock, skeleton-key or other instrument fit for unlawful purposes, with intent to use the same for any unlawful purpose, shall be liable to a fine at level 2 or to imprisonment for 2 years."
- ZH: 「任何人管有任何腕銬或其他為束縛人身而製造的工具或物件，或管有任何手銬、指銬、攻擊性武器、撬棍、撬鎖工具、百合匙或其他適合作非法用途的工具，意圖將其作任何非法用途使用，可處第2級罰款或監禁2年。」

Judicial construction: Court of Final Appeal, *HKSAR v Chan Chun Kit* `(2022) 25 HKCFAR 191`, `[2022] HKCFA 15` (`https://www.hklii.hk/en/cases/hkcfa/2022/15`), paras. `[81]`–`[84]`:
`s. 17` groups covered articles into three categories — (1) articles for physically restraining a person, (2) offensive weapons, and (3) instruments fit for unlawful access (*ejusdem generis* with crowbar, picklock, and skeleton-key) — and `"with intent to use the same for any unlawful purpose"` requires an intent to use the article in the manner corresponding to its `s. 17` category (unlawful physical restraint of a person, unlawful offensive injury/use as a weapon, or unlawful access respectively), not merely an unrelated unlawful purpose.
-/

/-- The three `Cap. 228 s. 17` article categories identified by the Court of
Final Appeal in *HKSAR v Chan Chun Kit* `[2022] HKCFA 15` at `[81]`–`[84]`. -/
inductive S17Category where
  | physicalRestraint
  | offensiveWeapon
  | unlawfulAccess
  deriving Repr, DecidableEq, BEq

inductive S17Article where
  | wristRestraint
  | otherPhysicalRestraint (manufacturedForRestraint : Option Bool)
  | handcuffs
  | thumbcuffs
  | offensiveWeapon
  | crowbar
  | picklock
  | skeletonKey
  /-- Residual `"other instrument fit for unlawful purposes"` construed
  *ejusdem generis* with crowbar, picklock, and skeleton-key as an instrument
  fit for unlawful access (*Chan Chun Kit* `[2022] HKCFA 15`). -/
  | otherInstrument (fitForUnlawfulAccess : Option Bool)
  deriving Repr, DecidableEq, BEq

def S17Article.category : S17Article → S17Category
  | .wristRestraint | .otherPhysicalRestraint _ | .handcuffs | .thumbcuffs =>
      .physicalRestraint
  | .offensiveWeapon =>
      .offensiveWeapon
  | .crowbar | .picklock | .skeletonKey | .otherInstrument _ =>
      .unlawfulAccess

def S17Article.qualifies : S17Article → Option Bool
  | .wristRestraint | .handcuffs | .thumbcuffs | .offensiveWeapon
  | .crowbar | .picklock | .skeletonKey => some true
  | .otherPhysicalRestraint m => m
  | .otherInstrument fit => fit

/-- Category-specific intent profile under `s. 17`, keeping unrelated unlawful
purposes separate from the three category-matched unlawful uses (*Chan Chun Kit*
`[2022] HKCFA 15` at `[81]`–`[84]`). -/
structure S17Intent where
  intentUnlawfulPhysicalRestraint : Option Bool
  intentUnlawfulOffensiveUse : Option Bool
  intentUnlawfulAccess : Option Bool
  intentUnrelatedUnlawfulPurpose : Option Bool
  deriving Repr, DecidableEq, BEq

/-- Selects the intent field matching the article's `s. 17` category. -/
def S17Intent.forCategory (i : S17Intent) : S17Category → Option Bool
  | .physicalRestraint => i.intentUnlawfulPhysicalRestraint
  | .offensiveWeapon => i.intentUnlawfulOffensiveUse
  | .unlawfulAccess => i.intentUnlawfulAccess

structure S17Facts where
  inPossession : Option Bool
  article : S17Article
  intent : S17Intent
  lawfulAuthority : Option Bool
  deriving Repr, DecidableEq, BEq

/-- Evaluates `s. 17` requiring category-matched unlawful intent (*Chan Chun Kit*
`[2022] HKCFA 15` at `[81]`–`[84]`), subject to the `s. 35` lawful authority shield. -/
def evalS17 (f : S17Facts) : Option Bool :=
  lawfulAuthorityShield f.lawfulAuthority
    (conj (conj f.inPossession f.article.qualifies)
      (f.intent.forCategory f.article.category))

theorem s17_engaged_iff (f : S17Facts) :
    evalS17 f = some true ↔
      f.inPossession = some true ∧
      f.article.qualifies = some true ∧
      f.intent.forCategory f.article.category = some true ∧
      f.lawfulAuthority = some false := by
  simp only [evalS17, lawfulAuthorityShield, unlessTrue_eq_some_true,
    conj_eq_some_true, and_assoc]

/-- An unrelated unlawful purpose (`intentUnrelatedUnlawfulPurpose = some true`)
does not engage `s. 17` when intent for the article's own `s. 17` category is
absent (`some false`), per *HKSAR v Chan Chun Kit* `[2022] HKCFA 15` at `[81]`–`[84]`. -/
theorem s17_unrelated_unlawful_purpose_insufficient (f : S17Facts)
    (hNoCat : f.intent.forCategory f.article.category = some false) :
    evalS17 f = some false ∧
    evalS17 { f with intent := { f.intent with intentUnrelatedUnlawfulPurpose := some true } } =
      some false := by
  have hSame :
      ({ f.intent with intentUnrelatedUnlawfulPurpose := some true } : S17Intent).forCategory
        f.article.category = f.intent.forCategory f.article.category := by
    cases f.article.category <;> rfl
  constructor
  · unfold evalS17 lawfulAuthorityShield unlessTrue
    rw [hNoCat, conj_some_false_right, conj_some_false_left]
  · unfold evalS17 lawfulAuthorityShield unlessTrue
    simp only [hSame, hNoCat]
    rw [conj_some_false_right, conj_some_false_left]

theorem s17_lawful_authority_shields (f : S17Facts) :
    evalS17 { f with lawfulAuthority := some true } = some false :=
  lawfulAuthorityShield_blocks _

theorem s17_named_items_need_no_fit_proof :
    S17Article.wristRestraint.qualifies = some true ∧
    S17Article.handcuffs.qualifies = some true ∧
    S17Article.thumbcuffs.qualifies = some true ∧
    S17Article.offensiveWeapon.qualifies = some true ∧
    S17Article.crowbar.qualifies = some true ∧
    S17Article.picklock.qualifies = some true ∧
    S17Article.skeletonKey.qualifies = some true := by
  decide

theorem s17_mono {f f' : S17Facts}
    (hp : infoRefines f.inPossession f'.inPossession)
    (ha : infoRefines f.article.qualifies f'.article.qualifies)
    (hi : infoRefines (f.intent.forCategory f.article.category)
      (f'.intent.forCategory f'.article.category))
    (hl : infoRefines f.lawfulAuthority f'.lawfulAuthority) :
    infoRefines (evalS17 f) (evalS17 f') :=
  lawfulAuthorityShield_mono hl (conj_mono (conj_mono hp ha) hi)

/-! ## s. 19 · possession of simulated bomb · 第 19 條：管有假炸彈

Paired statutory text (`Cap. 228`, `s19`, edition `2026-05-14`):
- EN: "(1) Any person who without lawful authority or reasonable excuse has in his possession, custody or control any simulated bomb shall be guilty of an offence and shall be liable on conviction to a fine at level 2 or to imprisonment for 1 year. (Amended E.R. 1 of 2021) (2) In this section— simulated bomb (假炸彈) means any object whatsoever, including anything attached thereto, which if found in any street or public place would be likely to give rise to a reasonable apprehension that the object might be a bomb or other explosive device."
- ZH: 「(1) 任何人無合法權限或合理解釋而管有、保管或控制任何假炸彈，即屬犯罪，經定罪後，可處第2級罰款或監禁1年。 (編輯修訂——2021年第1號編輯修訂紀錄) (2) 在本條中 —— 假炸彈 (simulated bomb)指任何物體，包括附於該物體的任何物件，而該物體如在街道或公眾地方被發現，是相當可能會令人在合理情況下恐怕它是一枚炸彈或是其他的爆炸裝置的。」
-/

structure S19Facts where
  hasPossession : Option Bool
  hasCustody : Option Bool
  hasControl : Option Bool
  /-- s. 19(2) counterfactual test: object (with anything attached) likely to
  cause reasonable apprehension of a bomb or other explosive device if found in
  any street or public place. -/
  likelyApprehensionIfInPublic : Option Bool
  lawfulAuthority : Option Bool
  reasonableExcuse : Option Bool
  deriving Repr, DecidableEq, BEq

def s19Actus (f : S19Facts) : Option Bool :=
  conj (disj (disj f.hasPossession f.hasCustody) f.hasControl)
       f.likelyApprehensionIfInPublic

def evalS19 (f : S19Facts) : Option Bool :=
  lawfulAuthorityShield f.lawfulAuthority
    (unlessTrue (s19Actus f) (disj f.lawfulAuthority f.reasonableExcuse))

theorem s19_engaged_iff (f : S19Facts) :
    evalS19 f = some true ↔
      (f.hasPossession = some true ∨ f.hasCustody = some true ∨ f.hasControl = some true) ∧
      f.likelyApprehensionIfInPublic = some true ∧
      f.lawfulAuthority = some false ∧
      f.reasonableExcuse = some false := by
  simp only [evalS19, s19Actus, lawfulAuthorityShield, unlessTrue_eq_some_true,
    conj_eq_some_true, disj_eq_some_true, disj_eq_some_false]
  constructor
  · rintro ⟨⟨⟨h1, h2⟩, h3, h4⟩, _⟩
    refine ⟨?_, h2, h3, h4⟩
    rcases h1 with (a | b) | c
    · exact Or.inl a
    · exact Or.inr (Or.inl b)
    · exact Or.inr (Or.inr c)
  · rintro ⟨h1, h2, h3, h4⟩
    refine ⟨⟨⟨?_, h2⟩, h3, h4⟩, h3⟩
    rcases h1 with a | b | c
    · exact Or.inl (Or.inl a)
    · exact Or.inl (Or.inr b)
    · exact Or.inr c

theorem s19_either_defence_shields (f : S19Facts) :
    evalS19 { f with lawfulAuthority := some true } = some false ∧
    evalS19 { f with reasonableExcuse := some true } = some false := by
  constructor
  · exact lawfulAuthorityShield_blocks _
  · unfold evalS19 lawfulAuthorityShield unlessTrue
    simp only [disj_some_true_right, neg, Bool.not_true]
    rw [conj_some_false_right, conj_some_false_left]

theorem s19_any_possession_mode_suffices (appre : Option Bool) (la re : Option Bool) :
    let base : S19Facts := ⟨some false, some false, some false, appre, la, re⟩
    evalS19 { base with hasPossession := some true } =
      evalS19 { base with hasCustody := some true } ∧
    evalS19 { base with hasCustody := some true } =
      evalS19 { base with hasControl := some true } := by
  simp [evalS19, s19Actus, disj_some_true_left, disj_some_true_right]

/-- Wrapping s. 19(1) in the s. 35 lawful authority shield leaves its result
unchanged because s. 19(1) already excludes lawful authority. -/
theorem s19_lawful_authority_idempotent (f : S19Facts) :
    evalS19 f =
      unlessTrue (s19Actus f) (disj f.lawfulAuthority f.reasonableExcuse) := by
  unfold evalS19 lawfulAuthorityShield unlessTrue
  rcases f.lawfulAuthority with _ | (_ | _) <;>
    rcases f.reasonableExcuse with _ | (_ | _) <;>
    rcases s19Actus f with _ | (_ | _) <;> rfl

theorem s19_mono {f f' : S19Facts}
    (hp : infoRefines f.hasPossession f'.hasPossession)
    (hc : infoRefines f.hasCustody f'.hasCustody)
    (hk : infoRefines f.hasControl f'.hasControl)
    (ha : infoRefines f.likelyApprehensionIfInPublic f'.likelyApprehensionIfInPublic)
    (hl : infoRefines f.lawfulAuthority f'.lawfulAuthority)
    (hr : infoRefines f.reasonableExcuse f'.reasonableExcuse) :
    infoRefines (evalS19 f) (evalS19 f') :=
  lawfulAuthorityShield_mono hl
    (unlessTrue_mono (conj_mono (disj_mono (disj_mono hp hc) hk) ha) (disj_mono hl hr))

/-! ## s. 22 · falsely pretending to be or be able to influence a public officer · 第 22 條：假冒公職人員或假裝能影響公職人員

Paired statutory text (`Cap. 228`, `s22`, edition `2026-05-14`):
- EN: "(1) Any person who, by any act or omission and whether or not with intent to procure any valuable thing, falsely pretends that he is a public officer or is able to procure any public officer to do or refrain from doing any act or thing in connection with the duty of such public officer shall be liable to a fine at level l or to imprisonment for 6 months. (Added 11 of 1949 s. 12. Amended E.R. 1 of 2021) (2) In any proceedings for an offence under subsection (1) consisting of falsely pretending to be a public officer, it shall be presumed, until the contrary is proved, that the defendant was not a public officer at the material time."
- ZH: 「(1) 任何人藉任何作為或不作為假冒公職人員，或假裝能促致公職人員作出或不作出與其職責有關的任何作為或事情，不論是否意圖取得任何有價值的東西，均可處第1級罰款或監禁6個月。 (由1949年第11號第12條增補。編輯修訂——2021年第1號編輯修訂紀錄) (2) 在第(1)款所訂的假冒公職人員罪的法律程序中，除非相反證明成立，否則須推定被告人在有關時間並非公職人員。」

Note: EN prints `"level l"` where ZH prints `「第1級罰款」`; see
`HKLaw.FineAnomalies.spellingControls`. Under s. 22(1), whether the defendant
acted with intent to procure a valuable thing is immaterial and is therefore
omitted as a condition of liability.
-/

/-- Proceeding limb under `Cap. 228 s. 22(1)`: either falsely pretending to *be*
a public officer (`pretendingToBePublicOfficer`), or falsely pretending to be
*able to procure* a public officer to do or refrain from doing an act or thing
in connection with the officer's duty (`pretendingAbleToProcureOfficer`). -/
inductive S22ProceedingKind where
  | pretendingToBePublicOfficer
  | pretendingAbleToProcureOfficer
  deriving Repr, DecidableEq, BEq

/-- Statutory presumption in `s. 22(2)`: applies **only** in proceedings for an
offence under `s. 22(1)` consisting of falsely pretending to be a public officer
(`.pretendingToBePublicOfficer`). In proceedings on the separate `s. 22(1)` limb
of pretending to be able to procure a public officer
(`.pretendingAbleToProcureOfficer`), `s. 22(2)` does not apply and returns `none`. -/
def s22NotOfficerPresumed (kind : S22ProceedingKind) (contraryProved : Option Bool) :
    Option Bool :=
  match kind with
  | .pretendingToBePublicOfficer =>
    match contraryProved with
    | some true => some false
    | some false | none => some true
  | .pretendingAbleToProcureOfficer => none

inductive S22PretendMode where
  /-- Pretending to be a public officer; `s. 22(2)` presumption applies. -/
  | asPublicOfficer (contraryProved : Option Bool)
  /-- Pretending to be able to procure a public officer to act or refrain from
  acting in connection with duty; `s. 22(2)` presumption is inapplicable and
  falsity of the pretended ability must be established (`abilityActuallyFalse`). -/
  | ableToInfluence (inConnectionWithDuty : Option Bool) (abilityActuallyFalse : Option Bool)
  deriving Repr, DecidableEq, BEq

def S22PretendMode.proceedingKind : S22PretendMode → S22ProceedingKind
  | .asPublicOfficer _ => .pretendingToBePublicOfficer
  | .ableToInfluence _ _ => .pretendingAbleToProcureOfficer

def S22PretendMode.falsity : S22PretendMode → Option Bool
  | .asPublicOfficer contraryProved =>
      s22NotOfficerPresumed .pretendingToBePublicOfficer contraryProved
  | .ableToInfluence inDuty abilityFalse => conj inDuty abilityFalse

structure S22Facts where
  byAct : Option Bool
  byOmission : Option Bool
  pretenceMade : Option Bool
  mode : S22PretendMode
  lawfulAuthority : Option Bool
  deriving Repr, DecidableEq, BEq

def evalS22 (f : S22Facts) : Option Bool :=
  lawfulAuthorityShield f.lawfulAuthority
    (conj (conj (disj f.byAct f.byOmission) f.pretenceMade) f.mode.falsity)

/-- `s. 22(2)` never presumes non-officer status or falsity in proceedings on
the `s. 22(1)` limb of pretending to be able to procure a public officer. -/
theorem s22_2_presumption_restricted_to_pretending_to_be_officer
    (contraryProved : Option Bool) :
    s22NotOfficerPresumed .pretendingAbleToProcureOfficer contraryProved = none ∧
    evalS22 ⟨some true, some false, some true, .ableToInfluence (some true) none, some false⟩ =
      none := by
  exact ⟨rfl, rfl⟩

/-- Because `s. 22(2)` presumes non-officer status on
`.pretendingToBePublicOfficer` when `contraryProved` is unknown (`none`) but
rebuts it when `contraryProved = some true`, the presumption is intentionally
non-monotone in `infoRefines`. -/
theorem s22_presumption_non_monotone :
    infoRefines none (some true) ∧
    ¬ infoRefines
        (s22NotOfficerPresumed .pretendingToBePublicOfficer none)
        (s22NotOfficerPresumed .pretendingToBePublicOfficer (some true)) := by
  simp [infoRefines, s22NotOfficerPresumed]

theorem s22_as_officer_rebuttal_shields (act om pret la : Option Bool) :
    evalS22 ⟨act, om, pret, .asPublicOfficer (some true), la⟩ = some false := by
  unfold evalS22 lawfulAuthorityShield unlessTrue S22PretendMode.falsity s22NotOfficerPresumed
  rw [conj_some_false_right, conj_some_false_left]

theorem s22_influence_requires_actual_falsity_and_duty
    (act om pret inDuty abilityFalse la : Option Bool) :
    evalS22 ⟨act, om, pret, .ableToInfluence inDuty abilityFalse, la⟩ = some true ↔
      (act = some true ∨ om = some true) ∧
      pret = some true ∧
      inDuty = some true ∧
      abilityFalse = some true ∧
      la = some false := by
  simp only [evalS22, lawfulAuthorityShield, unlessTrue_eq_some_true,
    S22PretendMode.falsity, conj_eq_some_true, disj_eq_some_true, and_assoc]

theorem s22_mono_fixed_falsity {f f' : S22Facts}
    (ha : infoRefines f.byAct f'.byAct)
    (ho : infoRefines f.byOmission f'.byOmission)
    (hp : infoRefines f.pretenceMade f'.pretenceMade)
    (hf : infoRefines f.mode.falsity f'.mode.falsity)
    (hl : infoRefines f.lawfulAuthority f'.lawfulAuthority) :
    infoRefines (evalS22 f) (evalS22 f') :=
  lawfulAuthorityShield_mono hl (conj_mono (conj_mono (disj_mono ha ho) hp) hf)

/-- Links `s. 22(1)`'s withheld EN/ZH spelling control to `s22Penalty?`. -/
theorem s22_spelling_control_behavior :
    verifiedSpellingAmount s22SpellingControl none = none ∧
    verifiedSpellingAmount s22SpellingControl (some false) = none ∧
    verifiedSpellingAmount s22SpellingControl (some true) = some 2000 ∧
    s22Penalty? none = none ∧
    s22Penalty? (some false) = none ∧
    s22Penalty? (some true) = some ⟨1, 2000, 6, .fineOrImprisonment⟩ := by
  decide

/-! ## s. 23 · resisting or obstructing a public officer or other person lawfully engaged in a public duty · 第 23 條：抗拒或阻礙公職人員或其他依法執行公務的人

Paired statutory text (`Cap. 228`, `s23`, edition `2026-05-14`):
- EN: "Any person who resists or obstructs a public officer or other person lawfully engaged, authorized or employed in the performance of any public duty or any person lawfully assisting such public officer or person therein shall be liable to a fine at level 1 and to imprisonment for 6 months."
- ZH: 「任何人抗拒或阻礙依法執行公務，或獲合法授權或合法受僱執行公務的公職人員或其他人執行任何公務，或抗拒或阻礙他人合法地協助上述公職人員或其他人執行任何公務，均可處第1級罰款及監禁6個月。」
-/

/-- Under the bilingual reading (`Cap. 1 s. 10B`), `"lawfully engaged,
authorized or employed"` (`依法執行公務，或獲合法授權或合法受僱執行公務`)
qualifies both `publicOfficer` and `otherPerson`, and `"such public officer or
person"` (`上述公職人員或其他人`) carries that lawfulness requirement through to
`assistingPerson`. -/
inductive S23Target where
  | publicOfficer (lawfullyEngagedAuthorizedOrEmployed : Option Bool)
  | otherPerson (lawfullyEngagedAuthorizedOrEmployed : Option Bool)
  | assistingPerson (principalLawfullyEngaged : Option Bool) (lawfullyAssisting : Option Bool)
  deriving Repr, DecidableEq, BEq

def S23Target.status : S23Target → Option Bool
  | .publicOfficer lawful => lawful
  | .otherPerson lawful => lawful
  | .assistingPerson principalLawful assistingLawful =>
      conj principalLawful assistingLawful

structure S23Facts where
  resists : Option Bool
  obstructs : Option Bool
  target : S23Target
  performingPublicDuty : Option Bool
  lawfulAuthority : Option Bool
  deriving Repr, DecidableEq, BEq

def evalS23 (f : S23Facts) : Option Bool :=
  lawfulAuthorityShield f.lawfulAuthority
    (conj (disj f.resists f.obstructs) (conj f.target.status f.performingPublicDuty))

theorem s23_engaged_iff (f : S23Facts) :
    evalS23 f = some true ↔
      (f.resists = some true ∨ f.obstructs = some true) ∧
      f.target.status = some true ∧
      f.performingPublicDuty = some true ∧
      f.lawfulAuthority = some false := by
  simp only [evalS23, lawfulAuthorityShield, unlessTrue_eq_some_true,
    conj_eq_some_true, disj_eq_some_true, and_assoc]

theorem s23_lawful_authority_shields (f : S23Facts) :
    evalS23 { f with lawfulAuthority := some true } = some false :=
  lawfulAuthorityShield_blocks _

theorem s23_other_person_requires_lawful_engagement
    (r o duty la : Option Bool) :
    evalS23 ⟨r, o, .otherPerson (some false), duty, la⟩ = some false := by
  unfold evalS23 lawfulAuthorityShield unlessTrue S23Target.status
  rw [conj_some_false_left, conj_some_false_right, conj_some_false_left]

theorem s23_assisting_person_requires_lawful_assistance
    (r o principalLawful duty la : Option Bool) :
    evalS23 ⟨r, o, .assistingPerson principalLawful (some false), duty, la⟩ = some false := by
  simp only [evalS23, lawfulAuthorityShield, unlessTrue, S23Target.status]
  rw [conj_some_false_right, conj_some_false_left, conj_some_false_right, conj_some_false_left]

theorem s23_ultra_vires_and_unverified_principal
    (r o assisting duty la : Option Bool) :
    evalS23 ⟨r, o, .publicOfficer (some false), duty, la⟩ = some false ∧
    evalS23 ⟨r, o, .assistingPerson (some false) assisting, duty, la⟩ = some false ∧
    evalS23 ⟨some true, some false, .publicOfficer none, some true, some false⟩ = none ∧
    evalS23 ⟨some true, some false, .assistingPerson none (some true), some true, some false⟩ = none := by
  refine ⟨?_, ?_, rfl, rfl⟩
  · simp only [evalS23, lawfulAuthorityShield, unlessTrue, S23Target.status]
    rw [conj_some_false_left, conj_some_false_right, conj_some_false_left]
  · simp only [evalS23, lawfulAuthorityShield, unlessTrue, S23Target.status]
    rw [conj_some_false_left, conj_some_false_left, conj_some_false_right, conj_some_false_left]

theorem s23_mono {f f' : S23Facts}
    (hr : infoRefines f.resists f'.resists)
    (ho : infoRefines f.obstructs f'.obstructs)
    (ht : infoRefines f.target.status f'.target.status)
    (hd : infoRefines f.performingPublicDuty f'.performingPublicDuty)
    (hl : infoRefines f.lawfulAuthority f'.lawfulAuthority) :
    infoRefines (evalS23 f) (evalS23 f') :=
  lawfulAuthorityShield_mono hl (conj_mono (disj_mono hr ho) (conj_mono ht hd))

/-! ## s. 27 · power to apprehend and bilingual handover boundary · 第 27 條：拘捕權力與雙語移交界線

Paired statutory text (`Cap. 228`, `s27`, edition `2026-05-14`):
- EN: "Any person found committing any offence punishable under this Ordinance may be apprehended by the owner of the property on or with respect to which the offence is committed, or by his servant or any person authorized by him, and may be detained until he can be delivered into the custody of a police officer to be dealt with according to law."
- ZH: 「任何人被發現正在犯根據本條例可予處罰的任何罪行，而該罪行在某人所擁有的財產上發生或與某人所擁有的財產有關，則擁有該財產的人、其僱員或獲其授權的其他人，均可將該人拘捕，並可將該人扣留，直至付交警務人員羈押，以依法處置為止。」

Bilingual reconciliation (`Cap. 1 s. 10B`, `https://www.elegislation.gov.hk/hk/cap1/s10B`):
- The English text bounds private detention by when handover **can** occur
  (`"until he can be delivered into the custody of a police officer"`,
  `deliveryToPolicePossible`), whereas the Chinese text expresses the terminal
  handover event (`「直至付交警務人員羈押，以依法處置為止」`,
  `deliveredToPoliceCustody`).
- Reading both authentic texts together under `Cap. 1 s. 10B` for a private
  deprivation-of-liberty power: the Chinese clause identifies transfer into
  police custody as the sole lawful purpose and endpoint of private holding,
  while the English modal `"until he can be delivered"` fixes the temporal
  ceiling so the detainer may hold the suspect only *while* delivery into police
  custody is not yet possible (`deliveryToPolicePossible = false`) and has not
  yet occurred (`deliveredToPoliceCustody = false`). Once delivery to a police
  officer is possible (`deliveryToPolicePossible = true`), even if actual
  custody transfer is still pending (`deliveredToPoliceCustody = false`),
  continued holding back without delivering exceeds `"until he can be delivered"`;
  `screenS27Detention` surfaces that state explicitly as
  `.handoverPossibleMustDeliverNow` alongside `evalS27Detain = some false`.
-/

inductive S27Actor where
  | ownerOfProperty (ownsProperty : Option Bool)
  | servantOfOwner (employedByOwner : Option Bool)
  | authorizedByOwner (authorizedByOwner : Option Bool)
  deriving Repr, DecidableEq, BEq

def S27Actor.qualifies : S27Actor → Option Bool
  | .ownerOfProperty ok => ok
  | .servantOfOwner ok => ok
  | .authorizedByOwner ok => ok

structure S27ApprehendFacts where
  foundCommittingCap228Offence : Option Bool
  onOrWithRespectToProperty : Option Bool
  actor : S27Actor
  /-- Whether the act in question is shielded by s. 35 lawful authority. -/
  suspectActLawfulAuthority : Option Bool
  deriving Repr, DecidableEq, BEq

/-- Separates whether delivery into police custody is currently possible
(EN `"until he can be delivered"`) from whether actual custody transfer has
occurred (ZH `「直至付交警務人員羈押…為止」`). -/
structure S27DetentionFacts where
  deliveryToPolicePossible : Option Bool
  deliveredToPoliceCustody : Option Bool
  deriving Repr, DecidableEq, BEq

inductive S27DetentionScreen where
  | apprehensionNotAuthorized
  | custodyTransferredToPolice
  | handoverPossibleMustDeliverNow
  | detentionPermittedPendingPossibleHandover
  | unknown
  deriving Repr, DecidableEq, BEq

def evalS27Apprehend (f : S27ApprehendFacts) : Option Bool :=
  lawfulAuthorityShield f.suspectActLawfulAuthority
    (conj (conj f.foundCommittingCap228Offence f.onOrWithRespectToProperty)
          f.actor.qualifies)

/-- Reconciled `Cap. 1 s. 10B` private-detention check: ongoing waiting
detention requires valid apprehension, that custody has not yet been transferred
to police (`deliveredToPoliceCustody = some false`), AND that delivery to a
police officer is not yet possible (`deliveryToPolicePossible = some false`). -/
def evalS27Detain (f : S27ApprehendFacts) (d : S27DetentionFacts) : Option Bool :=
  conj (evalS27Apprehend f)
    (conj (neg d.deliveryToPolicePossible) (neg d.deliveredToPoliceCustody))

/-- Fine-grained `s. 27` detention screen distinguishing pending-and-not-yet-possible
holding, the state where handover is possible while actual transfer is still
pending (`.handoverPossibleMustDeliverNow`), and completed police handover
(`.custodyTransferredToPolice`). -/
def screenS27Detention (f : S27ApprehendFacts) (d : S27DetentionFacts) :
    S27DetentionScreen :=
  match evalS27Apprehend f with
  | some false => .apprehensionNotAuthorized
  | none =>
    if d.deliveredToPoliceCustody == some true then .custodyTransferredToPolice
    else .unknown
  | some true =>
    match d.deliveredToPoliceCustody, d.deliveryToPolicePossible with
    | some true, _ => .custodyTransferredToPolice
    | some false, some true => .handoverPossibleMustDeliverNow
    | some false, some false => .detentionPermittedPendingPossibleHandover
    | _, _ => .unknown

theorem s27_apprehend_iff (f : S27ApprehendFacts) :
    evalS27Apprehend f = some true ↔
      f.foundCommittingCap228Offence = some true ∧
      f.onOrWithRespectToProperty = some true ∧
      f.actor.qualifies = some true ∧
      f.suspectActLawfulAuthority = some false := by
  simp only [evalS27Apprehend, lawfulAuthorityShield, unlessTrue_eq_some_true,
    conj_eq_some_true, and_assoc]

/-- Distinguishes when delivery to police is possible (`some true`) while actual
handover is still pending (`some false`) from both pre-possibility holding and
completed custody transfer. -/
theorem s27_handover_possible_vs_actual_delivery (f : S27ApprehendFacts)
    (hApp : evalS27Apprehend f = some true) :
    evalS27Detain f ⟨some false, some false⟩ = some true ∧
    screenS27Detention f ⟨some false, some false⟩ =
      .detentionPermittedPendingPossibleHandover ∧
    evalS27Detain f ⟨some true, some false⟩ = some false ∧
    screenS27Detention f ⟨some true, some false⟩ =
      .handoverPossibleMustDeliverNow ∧
    evalS27Detain f ⟨some true, some true⟩ = some false ∧
    screenS27Detention f ⟨some true, some true⟩ =
      .custodyTransferredToPolice := by
  simp [evalS27Detain, screenS27Detention, hApp, neg, conj]

theorem s27_detain_ceases_on_police_delivery (f : S27ApprehendFacts)
    (possible : Option Bool) :
    evalS27Detain f ⟨possible, some true⟩ = some false := by
  simp only [evalS27Detain, neg, Bool.not_true, conj_some_false_right]

theorem s27_lawful_authority_bars_apprehension (f : S27ApprehendFacts) :
    evalS27Apprehend { f with suspectActLawfulAuthority := some true } = some false :=
  lawfulAuthorityShield_blocks _

theorem s27_mono {f f' : S27ApprehendFacts} {d d' : S27DetentionFacts}
    (hc : infoRefines f.foundCommittingCap228Offence f'.foundCommittingCap228Offence)
    (hp : infoRefines f.onOrWithRespectToProperty f'.onOrWithRespectToProperty)
    (ha : infoRefines f.actor.qualifies f'.actor.qualifies)
    (hl : infoRefines f.suspectActLawfulAuthority f'.suspectActLawfulAuthority)
    (hPoss : infoRefines d.deliveryToPolicePossible d'.deliveryToPolicePossible)
    (hDeliv : infoRefines d.deliveredToPoliceCustody d'.deliveredToPoliceCustody) :
    infoRefines (evalS27Apprehend f) (evalS27Apprehend f') ∧
    infoRefines (evalS27Detain f d) (evalS27Detain f' d') := by
  have hApp := lawfulAuthorityShield_mono hl (conj_mono (conj_mono hc hp) ha)
  exact ⟨hApp, conj_mono hApp (conj_mono (neg_mono hPoss) (neg_mono hDeliv))⟩

/-! ## s. 34 · saving of liability to indictment or action; no double punishment · 第 34 條：保留犯罪者接受公訴或負上訴訟的法律責任

Paired statutory text (`Cap. 228`, `s34`, edition `2026-05-14`):
- EN: "Nothing in this Ordinance shall be construed to prevent any person from being indicted or from being proceeded against by indictment or information for any offence made punishable on summary conviction by this Ordinance, or to prevent any person from being liable to be proceeded against by action for any hurt or damage caused by him: Provided, nevertheless, that no person be punished twice for the same offence, and provided that no compensation has been awarded for such hurt or damage."
- ZH: 「本條例的任何規定，均不得解釋為可免除任何人在犯了根據本條例循簡易程序定罪後可予處罰的罪行時接受公訴，或免除任何人犯了上述罪行時循公訴程序或以告發形式被起訴，亦不得解釋為可免除任何人因其導致的損傷或損壞而被起訴： 但任何人均不得因同一罪行而被處罰兩次，而有關的損傷或損壞亦必須是未經補償的。」
-/

structure S34IndictmentFacts where
  summaryOffenceUnderCap228 : Option Bool
  alreadyPunishedForSameOffence : Option Bool
  deriving Repr, DecidableEq, BEq

structure S34CivilActionFacts where
  hurtOrDamageCaused : Option Bool
  compensationAlreadyAwarded : Option Bool
  deriving Repr, DecidableEq, BEq

def evalS34Indictment (f : S34IndictmentFacts) : Option Bool :=
  unlessTrue f.summaryOffenceUnderCap228 f.alreadyPunishedForSameOffence

def evalS34CivilAction (f : S34CivilActionFacts) : Option Bool :=
  unlessTrue f.hurtOrDamageCaused f.compensationAlreadyAwarded

theorem s34_no_double_punishment (f : S34IndictmentFacts) :
    evalS34Indictment { f with alreadyPunishedForSameOffence := some true } = some false := by
  unfold evalS34Indictment unlessTrue neg
  exact conj_some_false_right _

theorem s34_indictment_requires_summary_offence_unpunished (f : S34IndictmentFacts) :
    evalS34Indictment f = some true ↔
      f.summaryOffenceUnderCap228 = some true ∧ f.alreadyPunishedForSameOffence = some false := by
  simp only [evalS34Indictment, unlessTrue_eq_some_true]

theorem s34_civil_action_requires_uncompensated_hurt (f : S34CivilActionFacts) :
    evalS34CivilAction f = some true ↔
      f.hurtOrDamageCaused = some true ∧ f.compensationAlreadyAwarded = some false := by
  simp only [evalS34CivilAction, unlessTrue_eq_some_true]

theorem s34_mono {fi fi' : S34IndictmentFacts} {fc fc' : S34CivilActionFacts}
    (hs : infoRefines fi.summaryOffenceUnderCap228 fi'.summaryOffenceUnderCap228)
    (hp : infoRefines fi.alreadyPunishedForSameOffence fi'.alreadyPunishedForSameOffence)
    (hh : infoRefines fc.hurtOrDamageCaused fc'.hurtOrDamageCaused)
    (hc : infoRefines fc.compensationAlreadyAwarded fc'.compensationAlreadyAwarded) :
    infoRefines (evalS34Indictment fi) (evalS34Indictment fi') ∧
    infoRefines (evalS34CivilAction fc) (evalS34CivilAction fc') :=
  ⟨unlessTrue_mono hs hp, unlessTrue_mono hh hc⟩

end HKLaw.Cap228PublicOrder
