import HKLaw.CorporateData

/-!
# Cap. 622 withheld screen keys · 第 622 章暫緩納入的篩選鍵

Source: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK.
The Government of the Hong Kong Special Administrative Region and relevant
organisations retain intellectual property rights in the data.
Release: `a06088fd2679d2bf48262ac6` (Cap. 622 edition `2026-11-16`).

* English: https://www.elegislation.gov.hk/hk/cap622!en
* Traditional Chinese: https://www.elegislation.gov.hk/hk/cap622!zh-Hant-HK

See `data/corporate_20261207.tsv`, `results/corporate.json`, and
`docs/CORPORATE.md`. This module records all 148 withheld Cap. 622 candidate
keys using only structured screen metadata (no statutory text quotes),
reconciles them against the 52 matched clauses in `HKLaw.CorporateBreach.rules`
and the nine `screen_results_en_tc` buckets, and proves that no withheld key
can enter `CorporateBreach.assess?` or be treated as an acquittal.

Withholding reflects automated bilingual screen status only. It does not mean
legal innocence, absence of an offence, or an error in the legislation.
-/

namespace HKLaw.CorporateWithheld

open HKLaw.CorporateBreach

/-- Per-language screen outcome recorded in `data/corporate_20261207.tsv`. -/
inductive ScreenResult where
  | match
  | qualification
  | structure
  | wording
  | absent
  deriving Repr, DecidableEq, BEq

/-- One withheld Cap. 622 row from `data/corporate_20261207.tsv`. -/
structure WithheldKey where
  source : String
  enScreen : ScreenResult
  tcScreen : ScreenResult
  deriving Repr, DecidableEq, BEq

/-- Classification verdict for a bilingual screen pair.
    Only a `.match`/`.match` pair enters `CorporateBreach.rules`; every other
    pair requires manual reading. -/
inductive ScreenVerdict where
  | paired
  | requiresManualReading
  deriving Repr, DecidableEq, BEq

def classifyPair (en tc : ScreenResult) : ScreenVerdict :=
  match en, tc with
  | .match, .match => .paired
  | _, _ => .requiresManualReading

/-- High-level outcome of calling `CorporateBreach.assess?`. -/
inductive AssessmentOutcome where
  | triggered
  | conditionsFalse
  | missingFacts
  | unlinkedOrWithheld
  deriving Repr, DecidableEq, BEq

/-- Classify an `Option CorporateBreach.Result` without conflating an unlinked
    or withheld key with a resolved `trigger = some false`. -/
def classifyOutcome : Option CorporateBreach.Result → AssessmentOutcome
  | none => .unlinkedOrWithheld
  | some r =>
    match r.trigger with
    | some true => .triggered
    | some false => .conditionsFalse
    | none => .missingFacts

/-- All 148 withheld Cap. 622 candidate keys in `data/corporate_20261207.tsv` order. -/
def withheld : List WithheldKey := [
  ⟨"s108_5", .wording, .wording⟩,
  ⟨"s114_2", .match, .qualification⟩,
  ⟨"s142_3", .wording, .wording⟩,
  ⟨"s142_4", .wording, .wording⟩,
  ⟨"s142_6", .wording, .wording⟩,
  ⟨"s143_2", .wording, .wording⟩,
  ⟨"s144_3", .wording, .wording⟩,
  ⟨"s148_4", .structure, .structure⟩,
  ⟨"s155_4", .wording, .wording⟩,
  ⟨"s166_5", .wording, .wording⟩,
  ⟨"s171_4", .qualification, .match⟩,
  ⟨"s173_3", .wording, .wording⟩,
  ⟨"s175_3", .wording, .wording⟩,
  ⟨"s179_4", .wording, .wording⟩,
  ⟨"s181_2", .wording, .wording⟩,
  ⟨"s183_2", .wording, .wording⟩,
  ⟨"s184_3", .wording, .wording⟩,
  ⟨"s189_2", .wording, .wording⟩,
  ⟨"s191_2", .wording, .wording⟩,
  ⟨"s192_3", .wording, .wording⟩,
  ⟨"s202_2", .wording, .wording⟩,
  ⟨"s212_1", .structure, .structure⟩,
  ⟨"s220_5", .qualification, .qualification⟩,
  ⟨"s237_6", .wording, .wording⟩,
  ⟨"s263_5", .qualification, .qualification⟩,
  ⟨"s267_2", .structure, .structure⟩,
  ⟨"s272E_5", .structure, .structure⟩,
  ⟨"s272F_4", .structure, .structure⟩,
  ⟨"s272F_5", .structure, .structure⟩,
  ⟨"s272F_7", .structure, .structure⟩,
  ⟨"s275_4", .wording, .wording⟩,
  ⟨"s286_6", .qualification, .qualification⟩,
  ⟨"s309_5", .qualification, .qualification⟩,
  ⟨"s313_6", .qualification, .match⟩,
  ⟨"s316_3", .qualification, .qualification⟩,
  ⟨"s316_4", .wording, .wording⟩,
  ⟨"s316_6", .wording, .wording⟩,
  ⟨"s317_2", .wording, .wording⟩,
  ⟨"s318_3", .qualification, .qualification⟩,
  ⟨"s323_4", .qualification, .qualification⟩,
  ⟨"s337_2", .structure, .structure⟩,
  ⟨"s338A_7", .structure, .structure⟩,
  ⟨"s338_5", .structure, .structure⟩,
  ⟨"s339_6", .structure, .structure⟩,
  ⟨"s340_7", .structure, .structure⟩,
  ⟨"s341_7", .structure, .structure⟩,
  ⟨"s343_1", .structure, .structure⟩,
  ⟨"s351_7", .wording, .wording⟩,
  ⟨"s352_3", .qualification, .match⟩,
  ⟨"s353_4", .wording, .wording⟩,
  ⟨"s354_4", .wording, .wording⟩,
  ⟨"s356_4", .structure, .structure⟩,
  ⟨"s371_8", .qualification, .qualification⟩,
  ⟨"s376_5", .qualification, .qualification⟩,
  ⟨"s376_6", .qualification, .qualification⟩,
  ⟨"s384_3", .qualification, .qualification⟩,
  ⟨"s385_5", .qualification, .qualification⟩,
  ⟨"s387_3", .wording, .wording⟩,
  ⟨"s391_3", .wording, .wording⟩,
  ⟨"s39_3", .wording, .wording⟩,
  ⟨"s3_1", .structure, .structure⟩,
  ⟨"s3_2", .structure, .structure⟩,
  ⟨"s3_3", .structure, .structure⟩,
  ⟨"s40_2", .structure, .structure⟩,
  ⟨"s413_5", .structure, .structure⟩,
  ⟨"s417_4", .wording, .wording⟩,
  ⟨"s419_5", .qualification, .qualification⟩,
  ⟨"s422_8", .qualification, .qualification⟩,
  ⟨"s426_6", .structure, .structure⟩,
  ⟨"s428_1", .structure, .structure⟩,
  ⟨"s433_1", .structure, .structure⟩,
  ⟨"s433_2", .structure, .structure⟩,
  ⟨"s433_3", .structure, .structure⟩,
  ⟨"s434_2", .qualification, .match⟩,
  ⟨"s435_3", .qualification, .qualification⟩,
  ⟨"s436_5", .wording, .wording⟩,
  ⟨"s440_3", .wording, .wording⟩,
  ⟨"s445_5", .absent, .structure⟩,
  ⟨"s445_6", .qualification, .absent⟩,
  ⟨"s458_6", .wording, .wording⟩,
  ⟨"s471_5", .match, .qualification⟩,
  ⟨"s471_6", .match, .qualification⟩,
  ⟨"s476_6", .wording, .wording⟩,
  ⟨"s481_3", .qualification, .qualification⟩,
  ⟨"s483_5", .wording, .wording⟩,
  ⟨"s545_3", .qualification, .qualification⟩,
  ⟨"s553_7", .qualification, .qualification⟩,
  ⟨"s56_9", .qualification, .qualification⟩,
  ⟨"s576_4", .qualification, .qualification⟩,
  ⟨"s581_3", .qualification, .match⟩,
  ⟨"s597_2", .match, .qualification⟩,
  ⟨"s600_3", .wording, .wording⟩,
  ⟨"s610_9", .wording, .wording⟩,
  ⟨"s616_4", .qualification, .match⟩,
  ⟨"s619_5", .qualification, .qualification⟩,
  ⟨"s622_7", .qualification, .qualification⟩,
  ⟨"s622_8", .qualification, .qualification⟩,
  ⟨"s628_5", .qualification, .qualification⟩,
  ⟨"s630_5", .qualification, .qualification⟩,
  ⟨"s637_6", .qualification, .match⟩,
  ⟨"s641_7", .qualification, .qualification⟩,
  ⟨"s645_6", .qualification, .qualification⟩,
  ⟨"s648_7", .qualification, .qualification⟩,
  ⟨"s652_3", .match, .qualification⟩,
  ⟨"s653I_3", .wording, .wording⟩,
  ⟨"s653J_3", .wording, .wording⟩,
  ⟨"s653M_6", .qualification, .qualification⟩,
  ⟨"s653N_4", .qualification, .qualification⟩,
  ⟨"s653P_4", .structure, .structure⟩,
  ⟨"s653T_3", .structure, .structure⟩,
  ⟨"s653X_2", .wording, .wording⟩,
  ⟨"s653ZG_2", .structure, .structure⟩,
  ⟨"s655_5", .qualification, .qualification⟩,
  ⟨"s655_6", .structure, .qualification⟩,
  ⟨"s657_4", .structure, .structure⟩,
  ⟨"s662_6", .structure, .structure⟩,
  ⟨"s671_5", .structure, .structure⟩,
  ⟨"s673_8", .qualification, .qualification⟩,
  ⟨"s677_2", .qualification, .qualification⟩,
  ⟨"s686_7", .qualification, .match⟩,
  ⟨"s726_5", .qualification, .qualification⟩,
  ⟨"s74_2", .structure, .structure⟩,
  ⟨"s771_4", .wording, .wording⟩,
  ⟨"s776_6", .structure, .structure⟩,
  ⟨"s778_10", .wording, .wording⟩,
  ⟨"s781_2", .wording, .wording⟩,
  ⟨"s786_5", .wording, .wording⟩,
  ⟨"s788_3", .wording, .wording⟩,
  ⟨"s789_3", .wording, .wording⟩,
  ⟨"s789_4", .structure, .structure⟩,
  ⟨"s789_5", .structure, .structure⟩,
  ⟨"s790_5", .wording, .wording⟩,
  ⟨"s791_5", .wording, .wording⟩,
  ⟨"s791_6", .wording, .wording⟩,
  ⟨"s791_7", .wording, .wording⟩,
  ⟨"s791_8", .structure, .structure⟩,
  ⟨"s793_7", .wording, .wording⟩,
  ⟨"s794_4", .wording, .wording⟩,
  ⟨"s798_6", .wording, .wording⟩,
  ⟨"s820G_4", .structure, .structure⟩,
  ⟨"s820H_5", .wording, .wording⟩,
  ⟨"s820H_6", .structure, .structure⟩,
  ⟨"s820H_8", .structure, .structure⟩,
  ⟨"s833C_5", .wording, .wording⟩,
  ⟨"s88_6", .qualification, .qualification⟩,
  ⟨"s89_9", .qualification, .match⟩,
  ⟨"s90_8", .qualification, .qualification⟩,
  ⟨"s96_4", .qualification, .qualification⟩]

/-- Keys absent from the English candidate subsection list. -/
def enAbsent : List WithheldKey :=
  withheld.filter (·.enScreen == .absent)

/-- Keys absent from the Traditional Chinese candidate subsection list. -/
def tcAbsent : List WithheldKey :=
  withheld.filter (·.tcScreen == .absent)

/-- Keys matching in English but flagged as qualified in Traditional Chinese. -/
def matchQualPairs : List WithheldKey :=
  withheld.filter (fun w => w.enScreen == .match && w.tcScreen == .qualification)

/-- Keys flagged as qualified in English but matching in Traditional Chinese. -/
def qualMatchPairs : List WithheldKey :=
  withheld.filter (fun w => w.enScreen == .qualification && w.tcScreen == .match)

/-- Keys flagged as structural in English and qualified in Traditional Chinese. -/
def structQualPairs : List WithheldKey :=
  withheld.filter (fun w => w.enScreen == .structure && w.tcScreen == .qualification)

/-- Count of withheld entries with a given bilingual screen pair. -/
def countPair (en tc : ScreenResult) : Nat :=
  (withheld.filter (fun w => w.enScreen == en && w.tcScreen == tc)).length

/-- `by_level` summary from `results/corporate.json` (level, clause count). -/
def levelCounts : List (Nat × Nat) := [
  (3, 24),
  (4, 16),
  (5, 9),
  (6, 3)]

/-- `by_voice` summary from `results/corporate.json` (voice, clause count). -/
def voiceCounts : List (Voice × Nat) := [
  (.active, 42),
  (.passive, 10)]

/-- `daily_rates_hkd` summary from `results/corporate.json` (HKD per day, clause count). -/
def dailyRateCounts : List (Nat × Nat) := [
  (300, 9),
  (700, 12),
  (1000, 8),
  (2000, 2)]

set_option maxRecDepth 8192
set_option maxHeartbeats 12000000

private theorem filter_eq_nil_of_all_ne {α : Type} (xs : List α) (p : α → Bool)
    (h : xs.all (fun x => !p x) = true) :
    xs.filter p = [] := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.all_cons, Bool.and_eq_true, Bool.not_eq_true'] at h
    simp [h.1, ih h.2]

private theorem all_disjoint_bool :
    withheld.all (fun w => rules.all (fun r => !(r.source == w.source))) = true := by
  decide +kernel

private theorem all_not_both_match_bool :
    withheld.all (fun w => decide (¬(w.enScreen = .match ∧ w.tcScreen = .match))) = true := by
  decide +kernel

/-- Exact withheld count and duplicate-free source keys. -/
theorem withheld_count_and_nodup :
    withheld.length = 148 ∧
    (withheld.map WithheldKey.source).Nodup := by
  decide +kernel

/-- The 52 matched clauses and 148 withheld keys form a duplicate-free partition
    of all 200 candidate XML keys in `data/corporate_20261207.tsv`. -/
theorem candidate_key_partition :
    rules.length = 52 ∧
    withheld.length = 148 ∧
    rules.length + withheld.length = 200 ∧
    (rules.map Clause.source ++ withheld.map WithheldKey.source).Nodup := by
  decide +kernel

/-- No withheld key appears in `CorporateBreach.rules`. -/
theorem withheld_disjoint_from_rules :
    ∀ w ∈ withheld, ∀ r ∈ rules, r.source ≠ w.source := by
  intro w hw r hr heq
  have h1 := List.all_eq_true.mp all_disjoint_bool w hw
  have h2 := List.all_eq_true.mp h1 r hr
  simp [heq] at h2

/-- No withheld key can ever be evaluated by `CorporateBreach.assess?`. -/
theorem withheld_never_assessed :
    ∀ w ∈ withheld, ∀ target breach party continuing,
      assess? rules w.source target breach party continuing = none := by
  intro w hw target breach party continuing
  have hdisj : rules.all (fun r => !(r.source == w.source)) = true :=
    List.all_eq_true.mp all_disjoint_bool w hw
  have hnil : rules.filter (fun r => r.source == w.source) = [] :=
    filter_eq_nil_of_all_ne rules (fun r => r.source == w.source) hdisj
  unfold assess?
  rw [hnil]

/-- Every withheld key has at least one non-`.match` screen outcome. -/
theorem withheld_not_both_match :
    ∀ w ∈ withheld, ¬(w.enScreen = .match ∧ w.tcScreen = .match) := by
  intro w hw
  have h := List.all_eq_true.mp all_not_both_match_bool w hw
  exact of_decide_eq_true h

/-- `classifyPair` returns `.paired` if and only if both languages screen as
    `.match`. -/
theorem classifyPair_eq_paired_iff :
    ∀ en tc, classifyPair en tc = .paired ↔ en = .match ∧ tc = .match := by
  intro en tc
  cases en <;> cases tc <;> simp [classifyPair]

/-- Every withheld row maps to `.requiresManualReading`. -/
theorem withheld_all_manual_reading :
    ∀ w ∈ withheld, classifyPair w.enScreen w.tcScreen = .requiresManualReading := by
  intro w hw
  have hnm := withheld_not_both_match w hw
  cases hen : w.enScreen <;> cases htc : w.tcScreen <;>
    simp [classifyPair, hen, htc] at hnm ⊢

/-- All four `AssessmentOutcome` constructors are witnessed by real
    `CorporateBreach.assess?` calls on matched vs. withheld keys. -/
theorem assessment_outcome_witnesses :
    classifyOutcome (assess? rules "s107_6" "s107_2" (some true) .company) = .triggered ∧
    classifyOutcome (assess? rules "s107_6" "s107_2" (some false) .company) = .conditionsFalse ∧
    classifyOutcome (assess? rules "s107_6" "s107_2" none .company) = .missingFacts ∧
    classifyOutcome (assess? rules "s435_3" "s435_1" (some true) .company) = .unlinkedOrWithheld := by
  decide +kernel

/-- Every withheld key resolves to `.unlinkedOrWithheld` and never to
    `.conditionsFalse`, even when `breach = some false`. -/
theorem withheld_never_conditions_false :
    ∀ w ∈ withheld, ∀ target breach party continuing,
      classifyOutcome (assess? rules w.source target breach party continuing) = .unlinkedOrWithheld ∧
      classifyOutcome (assess? rules w.source target breach party continuing) ≠ .conditionsFalse := by
  intro w hw target breach party continuing
  have hnone := withheld_never_assessed w hw target breach party continuing
  simp [hnone, classifyOutcome]

/-- Neither an English-only nor a Traditional Chinese-only boolean screen can
    accept `.match` while rejecting every withheld key. -/
theorem no_single_language_screen_decides :
    (¬∃ f : ScreenResult → Bool,
      f .match = true ∧ ∀ w ∈ withheld, f w.enScreen = false) ∧
    (¬∃ g : ScreenResult → Bool,
      g .match = true ∧ ∀ w ∈ withheld, g w.tcScreen = false) := by
  constructor
  · rintro ⟨f, hmatch, hall⟩
    have hmem : (⟨"s114_2", .match, .qualification⟩ : WithheldKey) ∈ withheld := by
      simp [withheld]
    have hfalse := hall _ hmem
    simp [hmatch] at hfalse
  · rintro ⟨g, hmatch, hall⟩
    have hmem : (⟨"s171_4", .qualification, .match⟩ : WithheldKey) ∈ withheld := by
      simp [withheld]
    have hfalse := hall _ hmem
    simp [hmatch] at hfalse

/-- Exact `screen_results_en_tc` tallies matching `results/corporate.json`. -/
theorem screen_tallies_match_json :
    countPair .absent .structure = 1 ∧
    countPair .match .match = 0 ∧
    rules.length = 52 ∧
    countPair .match .qualification = 5 ∧
    countPair .qualification .absent = 1 ∧
    countPair .qualification .match = 9 ∧
    countPair .qualification .qualification = 37 ∧
    countPair .structure .qualification = 1 ∧
    countPair .structure .structure = 39 ∧
    countPair .wording .wording = 55 ∧
    countPair .absent .structure + countPair .match .qualification +
      countPair .qualification .absent + countPair .qualification .match +
      countPair .qualification .qualification + countPair .structure .qualification +
      countPair .structure .structure + countPair .wording .wording = 148 := by
  decide +kernel

/-- Each language contributes 199 candidate subsections (`candidate_subsections`
    in `results/corporate.json`), with one key absent on each side. -/
theorem language_candidate_counts :
    rules.length + (withheld.filter (·.enScreen != .absent)).length = 199 ∧
    rules.length + (withheld.filter (·.tcScreen != .absent)).length = 199 ∧
    enAbsent.length = 1 ∧
    tcAbsent.length = 1 := by
  decide +kernel

/-- Exact single-language `absent` keys and asymmetric screen pairs. -/
theorem absent_and_asymmetric_witnesses :
    enAbsent = [⟨"s445_5", .absent, .structure⟩] ∧
    tcAbsent = [⟨"s445_6", .qualification, .absent⟩] ∧
    structQualPairs = [⟨"s655_6", .structure, .qualification⟩] ∧
    matchQualPairs.map WithheldKey.source = ["s114_2", "s471_5", "s471_6", "s597_2", "s652_3"] ∧
    qualMatchPairs.map WithheldKey.source = ["s171_4", "s313_6", "s352_3", "s434_2", "s581_3", "s616_4", "s637_6", "s686_7", "s89_9"] := by
  decide +kernel

/-- The frozen `HKLaw.CorporateBreach.rules` list agrees with every level,
    voice, daily-rate, section, and alternative-list count recorded in
    `results/corporate.json`. -/
theorem matched_summary_matches_json :
    rules.length = 52 ∧
    (rules.map Clause.anchor).eraseDups.length = 48 ∧
    (rules.filter (·.targets.length > 1)).length = 16 ∧
    levelCounts.all (fun p => (rules.filter (·.level == p.1)).length == p.2) = true ∧
    voiceCounts.all (fun p => (rules.filter (·.voice == p.1)).length == p.2) = true ∧
    dailyRateCounts.all (fun p => (rules.filter (·.daily == some p.1)).length == p.2) = true ∧
    (rules.filter (·.daily.isSome)).length = (dailyRateCounts.map Prod.snd).sum := by
  decide +kernel

end HKLaw.CorporateWithheld
