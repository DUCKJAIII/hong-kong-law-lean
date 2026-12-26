import HKLaw.CorporateData

/-!
# Cap. 622 screen partition and withheld keys · 第 622 章篩選分組與暫緩納入鍵

Source: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK.
The Government of the Hong Kong Special Administrative Region and relevant
organisations retain intellectual property rights in the data.
Release: `a06088fd2679d2bf48262ac6` (Cap. 622 edition `2026-11-16`).

See `results/corporate.json`, `data/corporate_20261207.tsv`, and
`docs/CORPORATE.md`. This module records all nine `screen_results_en_tc`
buckets across the 200 candidate XML keys (`52` paired `match/match` clauses
and `148` withheld keys), together with the `by_level`, `by_voice`, and
`daily_rates_hkd` summaries, and proves that a withheld screen outcome maps
to manual reading rather than acquittal.
-/

namespace HKLaw.CorporateWithheld

open HKLaw.CorporateBreach

/-- Per-language screen outcome recorded in `data/corporate_20261207.tsv`. -/
inductive ScreenOutcome where
  | match
  | qualification
  | structure
  | wording
  | absent
  deriving Repr, DecidableEq, BEq

/-- One bilingual `(en, zh-Hant)` bucket in `results/corporate.json`. -/
structure ScreenBucket where
  en : ScreenOutcome
  zhHant : ScreenOutcome
  count : Nat
  deriving Repr, DecidableEq

/-- Summary verdict for screening a candidate key.
    Withheld keys require manual reading and are never acquittals. -/
inductive ScreenVerdict where
  | paired
  | requiresManualReading
  | noLiability
  deriving Repr, DecidableEq, BEq

def classifyPair (en zh : ScreenOutcome) : ScreenVerdict :=
  match en, zh with
  | .match, .match => .paired
  | _, _ => .requiresManualReading

/-- All nine `screen_results_en_tc` buckets from `results/corporate.json`. -/
def screenBuckets : List ScreenBucket := [
  ⟨.absent, .structure, 1⟩,
  ⟨.match, .match, 52⟩,
  ⟨.match, .qualification, 5⟩,
  ⟨.qualification, .absent, 1⟩,
  ⟨.qualification, .match, 9⟩,
  ⟨.qualification, .qualification, 37⟩,
  ⟨.structure, .qualification, 1⟩,
  ⟨.structure, .structure, 39⟩,
  ⟨.wording, .wording, 55⟩]

def isMatchedBucket (b : ScreenBucket) : Bool :=
  classifyPair b.en b.zhHant == .paired

def matchedBuckets : List ScreenBucket := screenBuckets.filter isMatchedBucket
def withheldBuckets : List ScreenBucket := screenBuckets.filter (fun b => !isMatchedBucket b)

def matchedCount : Nat := (matchedBuckets.map ScreenBucket.count).sum
def withheldCount : Nat := (withheldBuckets.map ScreenBucket.count).sum

/-- `by_level` from `results/corporate.json` (level, clause count). -/
def levelCounts : List (Nat × Nat) := [
  (3, 24),
  (4, 16),
  (5, 9),
  (6, 3)]

/-- `by_voice` from `results/corporate.json` (voice, clause count). -/
def voiceCounts : List (Voice × Nat) := [
  (.active, 42),
  (.passive, 10)]

/-- `daily_rates_hkd` from `results/corporate.json` (HKD per day, clause count). -/
def dailyRateCounts : List (Nat × Nat) := [
  (300, 9),
  (700, 12),
  (1000, 8),
  (2000, 2)]

/-- Representative witness key for a withheld bilingual screen pair. -/
structure WithheldWitness where
  source : String
  en : ScreenOutcome
  zhHant : ScreenOutcome
  deriving Repr, DecidableEq

/-- The three single-key asymmetric buckets from `data/corporate_20261207.tsv`.
    Compare `docs/CORPORATE.md` on XML labelling in ss. 445 and 655. -/
def rareAsymmetricWitnesses : List WithheldWitness := [
  ⟨"s445_5", .absent, .structure⟩,
  ⟨"s445_6", .qualification, .absent⟩,
  ⟨"s655_6", .structure, .qualification⟩]

/-- Exact totals from `results/corporate.json` (release `a06088fd2679d2bf48262ac6`). -/
theorem corporate_screen_partition :
    matchedCount = 52 ∧
    withheldCount = 148 ∧
    matchedCount + withheldCount = 200 ∧
    (screenBuckets.map ScreenBucket.count).sum = 200 ∧
    (levelCounts.map Prod.snd).sum = 52 ∧
    (voiceCounts.map Prod.snd).sum = 52 ∧
    (dailyRateCounts.map Prod.snd).sum = 31 := by
  decide +kernel

/-- The frozen `HKLaw.CorporateBreach.rules` list agrees with every level,
    voice, and daily-rate count recorded in `results/corporate.json`. -/
theorem rules_match_summary :
    rules.length = matchedCount ∧
    levelCounts.all (fun p => (rules.filter (·.level == p.1)).length == p.2) = true ∧
    voiceCounts.all (fun p => (rules.filter (·.voice == p.1)).length == p.2) = true ∧
    dailyRateCounts.all (fun p => (rules.filter (·.daily == some p.1)).length == p.2) = true ∧
    (rules.filter (·.daily.isSome)).length = (dailyRateCounts.map Prod.snd).sum := by
  decide +kernel

/-- Withheld keys cover every non-`match/match` bucket; none is an acquittal. -/
theorem withheld_key_is_not_acquittal (en zh : ScreenOutcome)
    (h : en ≠ .match ∨ zh ≠ .match) :
    classifyPair en zh = .requiresManualReading ∧
    classifyPair en zh ≠ .noLiability := by
  cases en <;> cases zh <;> simp [classifyPair] at h ⊢

/-- No bucket in `screenBuckets` ever classifies as `.noLiability`. -/
theorem no_bucket_is_acquittal :
    screenBuckets.all (fun b => classifyPair b.en b.zhHant != .noLiability) = true := by
  decide +kernel

/-- Every withheld bucket in `screenBuckets` classifies as `.requiresManualReading`. -/
theorem all_withheld_buckets_manual :
    withheldBuckets.all (fun b => classifyPair b.en b.zhHant == .requiresManualReading) = true := by
  decide +kernel

/-- The three singleton asymmetric witnesses from `data/corporate_20261207.tsv`
    all require manual reading and are not acquittals. -/
theorem rare_witnesses_manual :
    rareAsymmetricWitnesses.all (fun w =>
      classifyPair w.en w.zhHant == .requiresManualReading &&
      classifyPair w.en w.zhHant != .noLiability) = true := by
  decide +kernel

end HKLaw.CorporateWithheld
