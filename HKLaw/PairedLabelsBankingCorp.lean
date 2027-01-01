import HKLaw.ExchangeData
import HKLaw.PairedLabelClassifier
import HKLaw.PairedReview

/-!
# High-volume paired-label exchange witnesses · 五條高數量中英雙語標籤對調樣本分類

Classifies all `168` paired-label exchange witnesses across the five chapters
in `HKLaw.Exchange.Snapshot.witnesses` with at least `18` witnesses each
(`Cap. 155L`, `Cap. 622`, `Cap. 480`, `Cap. 112`, `Cap. 571`), from the
7 December 2026 HKeL release (`a06088fd2679d2bf48262ac6`), delegating label
parsing, symmetric structural classification, malformed/overlong input rejection,
and the fail-closed verification guard to `HKLaw.PairedLabelClassifier`. Every
witness is drawn directly from `HKLaw.Exchange.Snapshot.witnesses` with zero
duplicated witness lists.

本模組將 `HKLaw.Exchange.Snapshot.witnesses` 中樣本數達 `18` 條或以上的五條章節（第 155L、622、
480、112、571 章，共 `168` 條）直接按共用分類器 `HKLaw.PairedLabelClassifier` 之
`(observed, comparison)` 結構規則分類，不設重複樣本表，亦不預設中文或英文任何一方優先；
所有差異均須先完成雙語原文及第 1 章第 10B 條核對，方可解除 `unresolved` 狀態。本模組不推斷法律效力。

Official bilingual texts (HKeL / 電子版香港法例; no verbatim statutory quotations
are reproduced here because these chapters are outside `contribute/sample/`):
* Cap. 155L (version `2026-01-01`): https://www.elegislation.gov.hk/hk/cap155L!en · https://www.elegislation.gov.hk/hk/cap155L!zh-Hant-HK
* Cap. 622 (version `2026-11-16`): https://www.elegislation.gov.hk/hk/cap622!en · https://www.elegislation.gov.hk/hk/cap622!zh-Hant-HK
* Cap. 480 (version `2026-08-01`): https://www.elegislation.gov.hk/hk/cap480!en · https://www.elegislation.gov.hk/hk/cap480!zh-Hant-HK
* Cap. 112 (version `2026-11-13`): https://www.elegislation.gov.hk/hk/cap112!en · https://www.elegislation.gov.hk/hk/cap112!zh-Hant-HK
* Cap. 571 (version `2026-11-16`): https://www.elegislation.gov.hk/hk/cap571!en · https://www.elegislation.gov.hk/hk/cap571!zh-Hant-HK
-/

namespace HKLaw.PairedLabelsBankingCorp

open HKLaw.Exchange
open HKLaw.Exchange.Snapshot
open HKLaw.PairedLabelClassifier

set_option maxRecDepth 8192
set_option maxHeartbeats 16000000

export HKLaw.PairedLabelClassifier
  (ExchangePattern allPatterns parseLabel classify classifyWitness
   classify_symmetric VerificationChecks VerificationOutcome
   verificationGuard fail_closed_verification_guard)

/-- The five chapters with at least 18 witnesses in `Snapshot.witnesses`. -/
def chapters : List String := ["155L", "622", "480", "112", "571"]

/-- All 168 witnesses anchored directly to `Snapshot.witnesses`. -/
def entries : List Witness :=
  Snapshot.witnesses.filter fun w => chapters.contains w.chapter

def countInSnapshot (c : String) : Nat :=
  (Snapshot.witnesses.filter fun w => w.chapter == c).length

def chapterCount (c : String) : Nat :=
  (entries.filter fun w => w.chapter == c).length

def levelNames : List String :=
  ["section", "subsection", "paragraph", "subparagraph"]

def levelCount (lvl : String) : Nat :=
  (entries.filter fun w => w.level == lvl).length

def patternCount (p : ExchangePattern) : Nat :=
  (entries.filter fun w => classifyWitness w == p).length

/-- Bare integer base extracted via `PairedLabelClassifier.parseLabel`. -/
def baseNat? (s : String) : Option Nat :=
  match parseLabel s.toList with
  | some (some (n, [], _), []) => some n
  | _ => none

/-- Child suffix tokens extracted via `PairedLabelClassifier.parseLabel`. -/
def childTokens? (s : String) : Option (List String) :=
  (parseLabel s.toList).map fun p => p.2.map String.ofList

theorem entries_count_and_nodup :
    entries.length = 168 ∧
    (entries.map fun w => (w.chapter, w.temporalId)).Nodup ∧
    chapters.map chapterCount = [61, 31, 30, 28, 18] ∧
    entries.map (fun w => (w.chapter, w.temporalId)) = PairedLabelClassifier.batchHighVolume.map (fun w => (w.chapter, w.temporalId)) := by
  decide +kernel

private def bump (acc : List (String × Nat)) (k : String) : List (String × Nat) :=
  match acc with
  | [] => [(k, 1)]
  | (x, n) :: rest => if x == k then (x, n + 1) :: rest else (x, n) :: bump rest k

private def lookupCount (acc : List (String × Nat)) (k : String) : Nat :=
  match acc with
  | [] => 0
  | (x, n) :: rest => if x == k then n else lookupCount rest k

private theorem lookupCount_bump (acc : List (String × Nat)) (k q : String) :
    lookupCount (bump acc k) q = lookupCount acc q + (if k == q then 1 else 0) := by
  induction acc with
  | nil =>
    simp [bump, lookupCount]
  | cons pair rest ih =>
    rcases pair with ⟨x, n⟩
    by_cases hxk : x == k
    · by_cases hxq : x == q
      · have hkq : k == q := by simp_all
        simp [bump, lookupCount, hxk, hxq, hkq]
      · have hkq : (k == q) = false := by simp_all
        simp [bump, lookupCount, hxk, hxq, hkq]
    · by_cases hxq : x == q
      · have hkq : k ≠ q := by
          intro h; apply hxk; simp [h, hxq]
        simp [bump, lookupCount, hxk, hxq, hkq]
      · simp [bump, lookupCount, hxk, hxq, ih]

private def foldCounts (ws : List Witness) (acc : List (String × Nat)) : List (String × Nat) :=
  ws.foldl (fun a w => bump a w.chapter) acc

private theorem lookupCount_foldCounts (ws : List Witness) (acc : List (String × Nat)) (q : String) :
    lookupCount (foldCounts ws acc) q =
      lookupCount acc q + (ws.filter fun w => w.chapter == q).length := by
  induction ws generalizing acc with
  | nil => simp [foldCounts]
  | cons w rest ih =>
    change lookupCount (foldCounts rest (bump acc w.chapter)) q = _
    rw [ih, lookupCount_bump]
    simp only [List.filter_cons]
    by_cases h : w.chapter == q
    · simp [h]; omega
    · simp [h]

private def chapterTally : List (String × Nat) :=
  foldCounts Snapshot.witnesses []

private theorem countInSnapshot_eq_lookup (c : String) :
    countInSnapshot c = lookupCount chapterTally c := by
  have h := lookupCount_foldCounts Snapshot.witnesses [] c
  simp [chapterTally, lookupCount, countInSnapshot] at h ⊢
  exact h.symm

private theorem mem_of_lookupCount_pos {acc : List (String × Nat)} {q : String}
    (h : lookupCount acc q > 0) : ∃ n, (q, n) ∈ acc ∧ n = lookupCount acc q := by
  induction acc with
  | nil => simp [lookupCount] at h
  | cons pair rest ih =>
    rcases pair with ⟨x, n⟩
    unfold lookupCount at h
    split at h
    · rename_i hxq
      have : x = q := beq_iff_eq.mp hxq
      subst this
      exact ⟨n, List.mem_cons_self, by simp [lookupCount]⟩
    · rename_i hxq
      obtain ⟨m, hm, heq⟩ := ih h
      exact ⟨m, List.mem_cons_of_mem _ hm, by simp [lookupCount, hxq, heq]⟩

private theorem tally_high_volume_check :
    chapterTally.all (fun p => if p.2 ≥ 18 then chapters.contains p.1 else true) = true ∧
    chapters.all (fun c => decide (lookupCount chapterTally c ≥ 18)) = true := by
  decide +kernel

/-- The five chapters in `chapters` are exactly the chapters in all of
`Snapshot.witnesses` with at least 18 witnesses (the next highest is Cap. 602
with 17). -/
theorem entries_all_high_volume :
    ∀ c : String, c ∈ chapters ↔ countInSnapshot c ≥ 18 := by
  intro c
  rw [countInSnapshot_eq_lookup]
  obtain ⟨hAll, hCh⟩ := tally_high_volume_check
  constructor
  · intro hmem
    have := List.all_eq_true.mp hCh c hmem
    exact of_decide_eq_true this
  · intro hge
    have hpos : lookupCount chapterTally c > 0 := by omega
    obtain ⟨n, hn, heq⟩ := mem_of_lookupCount_pos hpos
    have h := List.all_eq_true.mp hAll (c, n) hn
    have hnge : n ≥ 18 := by omega
    simp [hnge] at h
    exact h

theorem pattern_partition :
    allPatterns.map patternCount = [0, 0, 4, 53, 1, 0, 110] ∧
    (allPatterns.map patternCount).sum = entries.length := by
  decide +kernel

theorem level_breakdown :
    levelNames.map levelCount = [14, 98, 42, 14] ∧
    (levelNames.map levelCount).sum = entries.length := by
  decide +kernel

def reviewedKeys : List (String × String) :=
  PairedReview.reviewed.map fun r => (r.witness.chapter, r.witness.temporalId)

def inPairedReview (w : Witness) : Bool :=
  reviewedKeys.contains (w.chapter, w.temporalId)

def reviewedOverlap : List Witness :=
  entries.filter inPairedReview

def unreviewedEntries : List Witness :=
  entries.filter fun w => !inPairedReview w

/-- Exactly one witness in this slice (`Cap. 622 s. 619(6)(b)`) overlaps with
`HKLaw.PairedReview.reviewed`, leaving 167 unreviewed witnesses in scope. -/
theorem paired_review_overlap :
    reviewedOverlap.map (fun w => (w.chapter, w.temporalId)) = [("622", "s619_6_b")] ∧
    reviewedOverlap.length = 1 ∧
    unreviewedEntries.length = 167 ∧
    reviewedOverlap.length + unreviewedEntries.length = entries.length := by
  decide +kernel

/-- Concrete bidirectional contrast inside `entries`: neither `observed` nor
`comparison` is uniformly smaller in `offByOneInt` or uniformly deeper in
`prefixDepth`. -/
theorem no_mechanical_language_priority :
    cap112_s23_4B ∈ entries ∧
    cap155L_s198_1_c ∈ entries ∧
    classifyWitness cap112_s23_4B = .offByOneInt ∧
    classifyWitness cap155L_s198_1_c = .offByOneInt ∧
    baseNat? cap112_s23_4B.observed = some 7 ∧
    baseNat? cap112_s23_4B.comparison = some 8 ∧
    baseNat? cap155L_s198_1_c.observed = some 6 ∧
    baseNat? cap155L_s198_1_c.comparison = some 5 ∧
    cap112_s26C_3_b ∈ entries ∧
    cap112_s75_4 ∈ entries ∧
    classifyWitness cap112_s26C_3_b = .prefixDepth ∧
    classifyWitness cap112_s75_4 = .prefixDepth ∧
    childTokens? cap112_s26C_3_b.observed = some ["2"] ∧
    childTokens? cap112_s26C_3_b.comparison = some [] ∧
    childTokens? cap112_s75_4.observed = some [] ∧
    childTokens? cap112_s75_4.comparison = some ["4B", "a"] := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · exact List.mem_filter.mpr ⟨by simp [Snapshot.witnesses], by decide⟩
  · exact List.mem_filter.mpr ⟨by simp [Snapshot.witnesses], by decide⟩
  · decide +kernel
  · decide +kernel
  · decide +kernel
  · decide +kernel
  · decide +kernel
  · decide +kernel
  · exact List.mem_filter.mpr ⟨by simp [Snapshot.witnesses], by decide⟩
  · exact List.mem_filter.mpr ⟨by simp [Snapshot.witnesses], by decide⟩
  · decide +kernel
  · decide +kernel
  · decide +kernel
  · decide +kernel
  · decide +kernel
  · decide +kernel

theorem fail_closed_resolution_guard (v : VerificationChecks) :
    verificationGuard v = .readyToReconcile ↔
      v.enVerified = some true ∧
      v.tcVerified = some true ∧
      v.cap1S10BReconciled = some true :=
  fail_closed_verification_guard v

end HKLaw.PairedLabelsBankingCorp
