import HKLaw.ExchangeData
import HKLaw.PairedLabelClassifier
import HKLaw.PairedReview

/-!
# Mid-tier paired bilingual citation witnesses · 中量級中英雙語提述對照個案

This module classifies the 83 `HKLaw.Exchange.Snapshot` witnesses belonging to
the seven mid-tier chapters (6 to 17 witnesses each) from the 7 December 2026
HKeL release (`a06088fd2679d2bf48262ac6`), sharing `HKLaw.PairedLabelClassifier`
across all four paired-label ledgers for structural classification, malformed and
overlong input rejection, and fail-closed verification outcomes. Every entry is
filtered directly from `HKLaw.Exchange.Snapshot.witnesses` with no duplicated
witness table and no mechanical priority given to either language text.

本模組按 2026 年 12 月 7 日電子版香港法例版本（`a06088fd2679d2bf48262ac6`），
直接由 `HKLaw.Exchange.Snapshot.witnesses` 篩選出七條中量級章節（每章 6 至 17 宗）
共 83 宗中英雙語標記對照個案，並採用共用分類器 `HKLaw.PairedLabelClassifier` 分類。
模組不另設重複個案表，亦不預設任何一種語言具有優先地位。

## Chapters covered · 涵蓋章節

- **Cap. 602** (17, version `2026-08-01`) — Race Discrimination Ordinance / 《種族歧視條例》:
  [English](https://www.elegislation.gov.hk/hk/cap602!en) ·
  [中文](https://www.elegislation.gov.hk/hk/cap602!zh-Hant-HK)
- **Cap. 487** (15, version `2024-08-18`) — Disability Discrimination Ordinance / 《殘疾歧視條例》:
  [English](https://www.elegislation.gov.hk/hk/cap487!en) ·
  [中文](https://www.elegislation.gov.hk/hk/cap487!zh-Hant-HK)
- **Cap. 586** (12, version `2025-08-24`) — Protection of Endangered Species of Animals and Plants Ordinance / 《保護瀕危動植物物種條例》:
  [English](https://www.elegislation.gov.hk/hk/cap586!en) ·
  [中文](https://www.elegislation.gov.hk/hk/cap586!zh-Hant-HK)
- **Cap. 588** (11, version `2026-09-24`) — Accounting and Financial Reporting Council Ordinance / 《會計及財務匯報局條例》:
  [English](https://www.elegislation.gov.hk/hk/cap588!en) ·
  [中文](https://www.elegislation.gov.hk/hk/cap588!zh-Hant-HK)
- **Cap. 621** (11, version `2023-09-01`) — Residential Properties (First-hand Sales) Ordinance / 《一手住宅物業銷售條例》:
  [English](https://www.elegislation.gov.hk/hk/cap621!en) ·
  [中文](https://www.elegislation.gov.hk/hk/cap621!zh-Hant-HK)
- **Cap. 618** (9, version `2024-03-14`) — Lifts and Escalators Ordinance / 《升降機及自動梯條例》:
  [English](https://www.elegislation.gov.hk/hk/cap618!en) ·
  [中文](https://www.elegislation.gov.hk/hk/cap618!zh-Hant-HK)
- **Cap. 529B** (8, version `2022-07-01`) — Veterinary Surgeons Board (Election of Members) Regulation / 《獸醫管理局(選舉成員)規例》:
  [English](https://www.elegislation.gov.hk/hk/cap529B!en) ·
  [中文](https://www.elegislation.gov.hk/hk/cap529B!zh-Hant-HK)
-/

namespace HKLaw.PairedLabelsMidTier

open HKLaw.Exchange
open HKLaw.Exchange.Snapshot
open HKLaw.PairedLabelClassifier

set_option maxRecDepth 8192
set_option maxHeartbeats 16000000

export HKLaw.PairedLabelClassifier
  (ExchangePattern allPatterns parseLabel classify classifyWitness
   VerificationChecks VerificationOutcome verificationGuard
   fail_closed_verification_guard)

abbrev classifyPair : String → String → ExchangePattern :=
  PairedLabelClassifier.classify

theorem classifyPair_symmetric (a b : String) : classifyPair a b = classifyPair b a :=
  PairedLabelClassifier.classify_symmetric a b

/-- The seven mid-tier chapters ordered by witness count (descending). -/
def chapters : List String :=
  ["602", "487", "586", "588", "621", "618", "529B"]

/-- All mid-tier witnesses anchored directly to `HKLaw.Exchange.Snapshot.witnesses`. -/
def entries : List Witness :=
  Snapshot.witnesses.filter fun w => chapters.contains w.chapter

/-- Distinct chapter identifiers appearing anywhere in `Snapshot.witnesses`. -/
def snapshotChapters : List String :=
  (Snapshot.witnesses.map (·.chapter)).eraseDups

/-- Count of witnesses for chapter `c` across all of `Snapshot.witnesses`. -/
def countInSnapshot (c : String) : Nat :=
  (Snapshot.witnesses.filter fun w => w.chapter == c).length

/-- Count of witnesses for chapter `c` inside `entries`. -/
def countInEntries (c : String) : Nat :=
  (entries.filter fun w => w.chapter == c).length

/-- Exact entry count, uniqueness of `(chapter, temporalId)`, and per-chapter breakdown. -/
theorem entries_count_and_nodup :
    entries.length = 83 ∧
    (entries.map fun w => (w.chapter, w.temporalId)).Nodup ∧
    chapters.map countInEntries = [17, 15, 12, 11, 11, 9, 8] := by
  decide +kernel

private theorem count_zero_of_not_mem {c : String} (h : c ∉ snapshotChapters) :
    countInSnapshot c = 0 := by
  unfold countInSnapshot
  rw [List.length_eq_zero_iff, List.filter_eq_nil_iff]
  intro w hw hbeq
  apply h
  have hc : w.chapter = c := eq_of_beq hbeq
  subst hc
  exact List.mem_eraseDups.mpr (List.mem_map_of_mem hw)

private theorem chapters_subset_snapshot :
    ∀ x ∈ chapters, x ∈ snapshotChapters := by
  decide +kernel

private theorem snapshot_mid_tier_iff :
    ∀ x ∈ snapshotChapters,
      decide (x ∈ chapters) = decide (6 ≤ countInSnapshot x ∧ countInSnapshot x ≤ 17) := by
  decide +kernel

/-- Across all chapters in `Snapshot.witnesses` (and vacuously outside it),
`chapters` contains exactly those with 6 to 17 witnesses inclusive. -/
theorem entries_all_mid_tier (c : String) :
    c ∈ chapters ↔ 6 ≤ countInSnapshot c ∧ countInSnapshot c ≤ 17 := by
  by_cases h : c ∈ snapshotChapters
  · exact decide_eq_decide.mp (snapshot_mid_tier_iff c h)
  · have hz := count_zero_of_not_mem h
    have hnc : c ∉ chapters := fun hc => h (chapters_subset_snapshot c hc)
    simp [hnc, hz]

/-- Symmetric syntactic pattern classification over a pair of unmatched labels. -/

def patternCount (p : ExchangePattern) : Nat :=
  (entries.filter fun w => classifyWitness w == p).length

private theorem pattern_counts :
    allPatterns.map patternCount = [0, 0, 0, 44, 0, 2, 37] ∧
    (allPatterns.map patternCount).sum = 83 ∧
    entries.map (fun w => (w.chapter, w.temporalId)) = PairedLabelClassifier.batchMidTier.map (fun w => (w.chapter, w.temporalId)) := by
  decide +kernel

/-- Exact partition of the 83 mid-tier witnesses across shared `ExchangePattern`:
44 `offByOneInt`, 2 `insertedLetterSuffix`, and 37 `other`. -/
theorem pattern_partition :
    allPatterns.map patternCount = [0, 0, 0, 44, 0, 2, 37] ∧
    (allPatterns.map patternCount).sum = 83 ∧
    ∀ w ∈ entries, classifyWitness w ∈ allPatterns := by
  refine ⟨pattern_counts.1, pattern_counts.2.1, ?_⟩
  intro w _
  cases classifyWitness w <;> simp [allPatterns]

def allLevels : List String :=
  ["subsection", "paragraph", "section", "subparagraph"]

def levelCount (lvl : String) : Nat :=
  (entries.filter fun w => w.level == lvl).length

private theorem level_counts :
    allLevels.map levelCount = [37, 30, 15, 1] ∧
    (allLevels.map levelCount).sum = 83 ∧
    (entries.map (·.level)).all (fun lvl => allLevels.contains lvl) = true := by
  decide +kernel

/-- Exact breakdown of the 83 mid-tier witnesses by XML structural level. -/
theorem level_breakdown :
    allLevels.map levelCount = [37, 30, 15, 1] ∧
    (allLevels.map levelCount).sum = 83 ∧
    ∀ w ∈ entries, w.level ∈ allLevels := by
  refine ⟨level_counts.1, level_counts.2.1, ?_⟩
  intro w hw
  have h := List.all_eq_true.mp level_counts.2.2 w.level (List.mem_map_of_mem hw)
  simpa using h

/-- Keys already covered by `HKLaw.PairedReview.reviewed`. -/
def reviewedKeys : List (String × String) :=
  PairedReview.reviewed.map fun r => (r.witness.chapter, r.witness.temporalId)

/-- None of the 83 mid-tier witnesses overlap with `PairedReview.reviewed`. -/
theorem paired_review_overlap_empty :
    (entries.filter fun w => reviewedKeys.contains (w.chapter, w.temporalId)) = [] := by
  decide +kernel

inductive OffByOneDirection where
  | observedHigher
  | comparisonHigher
  deriving Repr, DecidableEq, BEq

def offByOneDirection (w : Witness) : Option OffByOneDirection :=
  match parseLabel w.observed.toList, parseLabel w.comparison.toList with
  | some (some (na, [], _), []), some (some (nb, [], _), []) =>
    if na == nb + 1 then some .observedHigher
    else if nb == na + 1 then some .comparisonHigher
    else none
  | _, _ => none

private theorem off_by_one_counts :
    (entries.filter fun w => offByOneDirection w == some .observedHigher).length = 44 ∧
    (entries.filter fun w => offByOneDirection w == some .comparisonHigher).length = 0 ∧
    (Snapshot.witnesses.filter fun w => offByOneDirection w == some .observedHigher).length = 135 ∧
    (Snapshot.witnesses.filter fun w => offByOneDirection w == some .comparisonHigher).length = 8 := by
  decide +kernel

/-- Within the 83 mid-tier witnesses all 44 `offByOneInt` rows point in the
`observedHigher` direction (`observed = comparison + 1`), yet across the full
471-witness snapshot `offByOneInt` occurs in both directions (135 vs 8).
Neither side may therefore be shifted blindly. -/
theorem off_by_one_direction_not_uniform :
    (entries.filter fun w => offByOneDirection w == some .observedHigher).length = 44 ∧
    (entries.filter fun w => offByOneDirection w == some .comparisonHigher).length = 0 ∧
    (Snapshot.witnesses.filter fun w => offByOneDirection w == some .observedHigher).length = 135 ∧
    (Snapshot.witnesses.filter fun w => offByOneDirection w == some .comparisonHigher).length = 8 ∧
    ¬ ∃ d : OffByOneDirection, ∀ w ∈ Snapshot.witnesses,
      (offByOneDirection w).isSome = true → offByOneDirection w = some d := by
  refine ⟨off_by_one_counts.1, off_by_one_counts.2.1, off_by_one_counts.2.2.1,
    off_by_one_counts.2.2.2, ?_⟩
  rintro ⟨d, hd⟩
  have hmem1 : Snapshot.cap602_s41_1_a ∈ Snapshot.witnesses := by simp [Snapshot.witnesses]
  have hmem2 : Snapshot.cap112_s23AAA_2A ∈ Snapshot.witnesses := by simp [Snapshot.witnesses]
  have hdir1 : offByOneDirection Snapshot.cap602_s41_1_a = some .observedHigher := by decide +kernel
  have hdir2 : offByOneDirection Snapshot.cap112_s23AAA_2A = some .comparisonHigher := by decide +kernel
  have heq1 : some OffByOneDirection.observedHigher = some d := by
    simpa [hdir1] using hd Snapshot.cap602_s41_1_a hmem1 (by simp [hdir1])
  have heq2 : some OffByOneDirection.comparisonHigher = some d := by
    simpa [hdir2] using hd Snapshot.cap112_s23AAA_2A hmem2 (by simp [hdir2])
  have clash : OffByOneDirection.observedHigher = OffByOneDirection.comparisonHigher :=
    Option.some.inj (heq1.trans heq2.symm)
  exact (by decide : OffByOneDirection.observedHigher ≠ OffByOneDirection.comparisonHigher) clash

abbrev VerificationState := VerificationChecks
abbrev ResolutionOutcome := VerificationOutcome
abbrev resolveGuard : VerificationChecks → VerificationOutcome := verificationGuard

theorem fail_closed_resolution_guard (s : VerificationChecks) :
    verificationGuard s = .readyToReconcile ↔
    s.enVerified = some true ∧
    s.tcVerified = some true ∧
    s.cap1S10BReconciled = some true :=
  fail_closed_verification_guard s

end HKLaw.PairedLabelsMidTier
