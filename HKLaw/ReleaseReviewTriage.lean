import HKLaw.Registry

/-!
# Release-review triage partition · 發佈覆核分流清單

Source: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK.
The Government of the Hong Kong Special Administrative Region and relevant
organisations retain intellectual property rights in the data.
Release: `a06088fd2679d2bf48262ac6`.

See `results/release-review.tsv`, `results/release.json`, and `docs/LINKS.md`.
This module encodes the exact six-code triage partition and language partition
across all `719` release-review rows, records the sole `chapter_unlisted`
witness (`Cap. 594B` `zh-Hant` -> `594D`) and the eight bilingual
`suspended_target` pairs (`16` rows, target status code `5`), and proves that
unlisted chapters are never auto-redirected and that suspended editions remain
distinct from repealed/ceased editions under `HKLaw.Current.Edition.route`.
-/

namespace HKLaw.ReleaseReviewTriage

open HKLaw.Current

/-- The six triage codes emitted in `results/release-review.tsv`. -/
inductive TriageCode where
  | inactiveTarget
  | filenameWithoutStamp
  | differentStructure
  | suspendedTarget
  | futureTarget
  | chapterUnlisted
  deriving Repr, DecidableEq, BEq

/-- Language column values in `results/release-review.tsv`
    (`""` represents a bilingual structural pair). -/
inductive EntryLanguage where
  | en
  | zhHant
  | bilingual
  deriving Repr, DecidableEq, BEq

/-- Row count broken down by triage code and language. -/
structure TriageRow where
  code : TriageCode
  count : Nat
  enCount : Nat
  zhHantCount : Nat
  bilingualCount : Nat
  deriving Repr, DecidableEq

/-- Exact six-code triage partition from `results/release-review.tsv`. -/
def triageCounts : List TriageRow := [
  ⟨.inactiveTarget, 506, 253, 253, 0⟩,
  ⟨.filenameWithoutStamp, 134, 67, 67, 0⟩,
  ⟨.differentStructure, 52, 0, 0, 52⟩,
  ⟨.suspendedTarget, 16, 8, 8, 0⟩,
  ⟨.futureTarget, 10, 5, 5, 0⟩,
  ⟨.chapterUnlisted, 1, 0, 1, 0⟩]

/-- Row count for one value of the `language` column. -/
structure LanguageRow where
  language : EntryLanguage
  count : Nat
  deriving Repr, DecidableEq

/-- Exact language partition from `results/release-review.tsv`. -/
def languageCounts : List LanguageRow := [
  ⟨.zhHant, 334⟩,
  ⟨.en, 333⟩,
  ⟨.bilingual, 52⟩]

/-- Total rows recorded in `results/release-review.tsv`. -/
def totalRows : Nat := 719

/-- Handling decision for a chapter reference flagged during release review.
    Unlisted chapters must never be silently auto-redirected. -/
inductive RedirectDecision where
  | autoRedirect (target : String)
  | manualHistoricCheck (source target : String)
  | noRedirectRequired
  deriving Repr, DecidableEq, BEq

def routeForRedirect (source target : String) (code : TriageCode) : RedirectDecision :=
  match code with
  | .chapterUnlisted => .manualHistoricCheck source target
  | _ => .noRedirectRequired

/-- Exact witness row for the sole `chapter_unlisted` entry in
    `results/release-review.tsv` (compare `docs/LINKS.md`, item 3). -/
structure ReviewWitness where
  chapter : String
  language : EntryLanguage
  sourceVersion : String
  sourceStatus : Category
  code : TriageCode
  target : String
  count : Nat
  targetVersion : Option String
  targetStatusCode : Option Nat
  deriving Repr, DecidableEq

def cap594BUnlisted : ReviewWitness :=
  ⟨"594B", .zhHant, "2021-07-02T00:00:00", .inEffect,
    .chapterUnlisted, "594D", 1, none, none⟩

/-- One bilingual `(en, zh-Hant)` pair of `suspended_target` rows (code `5`). -/
structure SuspendedPair where
  sourceChapter : String
  targetChapter : String
  count : Nat
  targetVersion : String
  targetStatusCode : Nat
  deriving Repr, DecidableEq

/-- All eight bilingual `suspended_target` pairs (`16` rows) from
    `results/release-review.tsv`. -/
def suspendedPairs : List SuspendedPair := [
  ⟨"1C", "372A", 1, "2023-03-02T00:00:00", 5⟩,
  ⟨"372", "372D", 1, "2023-03-02T00:00:00", 5⟩,
  ⟨"372A", "372A", 1, "2023-03-02T00:00:00", 5⟩,
  ⟨"372B", "372B", 2, "2025-08-24T00:00:00", 5⟩,
  ⟨"372D", "372D", 1, "2023-03-02T00:00:00", 5⟩,
  ⟨"372E", "372E", 1, "2023-02-16T00:00:00", 5⟩,
  ⟨"372I", "372B", 1, "2025-08-24T00:00:00", 5⟩,
  ⟨"374G", "372A", 1, "2023-03-02T00:00:00", 5⟩]

/-- Construct the target `Edition` projection for a suspended-target witness. -/
def suspendedTargetEdition (p : SuspendedPair) : Edition :=
  ⟨p.targetChapter, .subsidiary, "372", p.targetVersion,
    some true, some false, .inEffect, some p.targetStatusCode⟩

/-- The six-code partition and the language partition both total `719`, and
    each code row's language counts sum to its row count. -/
theorem release_review_totals :
    (triageCounts.map TriageRow.count).sum = 719 ∧
    (languageCounts.map LanguageRow.count).sum = 719 ∧
    (triageCounts.map TriageRow.enCount).sum = 333 ∧
    (triageCounts.map TriageRow.zhHantCount).sum = 334 ∧
    (triageCounts.map TriageRow.bilingualCount).sum = 52 ∧
    triageCounts.all (fun r => r.enCount + r.zhHantCount + r.bilingualCount == r.count) = true ∧
    suspendedPairs.length * 2 = 16 := by
  decide +kernel

/-- A `chapter_unlisted` entry is routed to manual historic check and is never
    silently auto-redirected. -/
theorem unlisted_chapter_not_auto_redirected (source target : String) :
    routeForRedirect source target .chapterUnlisted = .manualHistoricCheck source target ∧
    routeForRedirect source target .chapterUnlisted ≠ .autoRedirect target := by
  simp [routeForRedirect]

/-- Specifically, the sole `chapter_unlisted` witness (`Cap. 594B` `zh-Hant`
    -> `594D`) requires manual historic review rather than auto-redirect. -/
theorem cap594B_not_auto_redirected :
    cap594BUnlisted.code = .chapterUnlisted ∧
    cap594BUnlisted.targetStatusCode = none ∧
    routeForRedirect cap594BUnlisted.chapter cap594BUnlisted.target cap594BUnlisted.code =
      .manualHistoricCheck "594B" "594D" ∧
    routeForRedirect cap594BUnlisted.chapter cap594BUnlisted.target cap594BUnlisted.code ≠
      .autoRedirect "594D" := by
  decide

/-- Under `HKLaw.Current.Edition.route`, a suspended edition (`.inEffect` with
    status code `5`) routes to `.checkSuspension`, does not describe cessation,
    is not `latestInactive`, and has a route distinct from every `.ceased`
    edition. -/
theorem suspended_distinct_from_repeal (e r : Edition)
    (he_status : e.status = .inEffect) (he_code : e.statusCode = some 5)
    (hr_ceased : r.status = .ceased) :
    e.route = .checkSuspension ∧
    e.describesCessation = false ∧
    e.latestInactive = false ∧
    e.route ≠ r.route := by
  have he_route : e.route = .checkSuspension := suspended_route e he_status he_code
  refine ⟨he_route, ?_, ?_, ?_⟩
  · simp [Edition.describesCessation, he_status]
  · simp [Edition.latestInactive, Edition.describesCessation, he_status]
  · rw [he_route]
    cases hrc : r.statusCode with
    | none => simp [Edition.route, hr_ceased, hrc]
    | some n =>
      unfold Edition.route
      rw [hr_ceased, hrc]
      split <;> first | decide | contradiction

/-- Every `suspended_target` pair in `results/release-review.tsv` carries
    target status code `5`, routes to `.checkSuspension`, and does not describe
    cessation. -/
theorem suspended_pairs_checked :
    suspendedPairs.all (fun p =>
      let e := suspendedTargetEdition p
      p.targetStatusCode == 5 &&
      e.route == .checkSuspension &&
      !e.describesCessation &&
      !e.latestInactive) = true := by
  decide +kernel

end HKLaw.ReleaseReviewTriage
