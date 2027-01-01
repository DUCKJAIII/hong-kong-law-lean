import HKLaw.ExchangeData
import HKLaw.PairedLabelClassifier
import HKLaw.PairedReview

/-!
# Seventy-nine singleton paired-label chapters · 七十九個單項雙語標籤差異章節

Classifies the 79 witnesses from `HKLaw.Exchange.Snapshot` whose chapter has
exactly one paired-label exchange in the frozen 7 December 2026 HKeL snapshot
(`a06088fd2679d2bf48262ac6`), sharing `HKLaw.PairedLabelClassifier` across all
four paired-label ledgers for structural classification, malformed and overlong
input rejection, and fail-closed verification outcomes.

本模組從 `HKLaw.Exchange.Snapshot` 直接篩選出於該凍結版本中僅出現一次雙語標籤
差異的 79 個章節個案，並採用共用分類器 `HKLaw.PairedLabelClassifier` 就全量 471 個證據與
10 宗已覆核個案作完整性分劃、差異型態分類及階層統計；同時對未經雙語及第 1 章第 10B 條
核實之個案實施失敗關閉保護。

Scope is defined intensionally over `HKLaw.Exchange.Snapshot.witnesses` with no
duplicated witness table. No language side receives mechanical priority, and no
source text is reproduced or modified.
-/

namespace HKLaw.PairedLabelsSingle

open HKLaw.Exchange
open HKLaw.Exchange.Snapshot
open HKLaw.PairedLabelClassifier

set_option maxRecDepth 8192
set_option maxHeartbeats 16000000

export HKLaw.PairedLabelClassifier
  (ExchangePattern allPatterns parseLabel classifyChars classifyChars_symmetric
   VerificationChecks VerificationOutcome verificationGuard
   fail_closed_verification_guard)

abbrev classifyPattern : String → String → ExchangePattern :=
  PairedLabelClassifier.classify

theorem classifyPattern_symmetric (observed comparison : String) :
    classifyPattern observed comparison = classifyPattern comparison observed :=
  PairedLabelClassifier.classify_symmetric observed comparison

abbrev witnessPattern : Witness → ExchangePattern :=
  PairedLabelClassifier.classifyWitness

/-- Unique lookup key for a frozen exchange witness. -/
def witnessKey (w : Witness) : String × String :=
  (w.chapter, w.temporalId)

/-- Number of witnesses in `HKLaw.Exchange.Snapshot.witnesses` belonging to `ch`. -/
def countInSnapshot (ch : String) : Nat :=
  (Snapshot.witnesses.filter fun w => w.chapter == ch).length

/-- The singleton-chapter slice: witnesses whose chapter appears exactly once. -/
def entries : List Witness :=
  Snapshot.witnesses.filter fun w => countInSnapshot w.chapter == 1



def allLevels : List String :=
  ["section", "subsection", "paragraph", "subparagraph"]

/-!
### Linear-time frequency proof bridge

`Snapshot.witnesses` is grouped contiguously by chapter. Run-length encoding
its chapter list lets the kernel check exact counts in linear time while all
public definitions and theorems stay stated over `countInSnapshot` and `entries`.
-/

private def rleAux (cur : String) (k : Nat) : List String → List (String × Nat)
  | [] => [(cur, k)]
  | x :: xs =>
    if x == cur then rleAux cur (k + 1) xs
    else (cur, k) :: rleAux x 1 xs

private def rle : List String → List (String × Nat)
  | [] => []
  | x :: xs => rleAux x 1 xs

private def flatRle (ps : List (String × Nat)) : List String :=
  ps.flatMap fun p => List.replicate p.2 p.1

private theorem flatRle_rleAux (cur : String) (k : Nat) (xs : List String) :
    flatRle (rleAux cur k xs) = List.replicate k cur ++ xs := by
  induction xs generalizing cur k with
  | nil => simp [rleAux, flatRle]
  | cons x xs ih =>
    unfold rleAux
    split
    · rename_i h
      have hx : x = cur := beq_iff_eq.mp h
      subst hx
      rw [ih]
      simp [List.replicate_succ', List.append_assoc]
    · have hcons : flatRle ((cur, k) :: rleAux x 1 xs) =
          List.replicate k cur ++ flatRle (rleAux x 1 xs) := rfl
      rw [hcons, ih x 1]
      simp [List.replicate_succ]

private theorem flatRle_rle (xs : List String) : flatRle (rle xs) = xs := by
  cases xs with
  | nil => rfl
  | cons x xs => simp [rle, flatRle_rleAux, List.replicate_succ]

private def chapterRuns : List (String × Nat) :=
  rle (Snapshot.witnesses.map (·.chapter))

private def fastCountFrom (ps : List (String × Nat)) (ch : String) : Nat :=
  ((ps.find? fun p => p.1 == ch).map Prod.snd).getD 0

private def fastCount (ch : String) : Nat :=
  fastCountFrom chapterRuns ch

private theorem filter_flatRle_nil (ps : List (String × Nat)) (s : String)
    (h : s ∉ ps.map Prod.fst) :
    (flatRle ps).filter (· == s) = [] := by
  induction ps with
  | nil => rfl
  | cons p ps ih =>
    simp only [List.map_cons, List.mem_cons, not_or] at h
    have hne : (p.1 == s) = false := beq_false_of_ne (Ne.symm h.1)
    simp only [flatRle, List.flatMap_cons, List.filter_append]
    have hrep : (List.replicate p.2 p.1).filter (· == s) = [] := by
      induction p.2 with
      | zero => rfl
      | succ n ihn => simp [List.replicate_succ, hne, ihn]
    rw [hrep, List.nil_append]
    exact ih h.2

private theorem count_flatRle_eq (ps : List (String × Nat))
    (hn : (ps.map Prod.fst).Nodup) (s : String) :
    ((flatRle ps).filter (· == s)).length = fastCountFrom ps s := by
  induction ps with
  | nil => rfl
  | cons p ps ih =>
    have hcons : flatRle (p :: ps) = List.replicate p.2 p.1 ++ flatRle ps := rfl
    simp only [List.map_cons, List.nodup_cons] at hn
    rw [hcons, List.filter_append, List.length_append]
    simp only [fastCountFrom, List.find?_cons]
    by_cases h : p.1 == s
    · have heq : p.1 = s := beq_iff_eq.mp h
      subst heq
      rw [h]
      have hrest : (flatRle ps).filter (· == p.1) = [] :=
        filter_flatRle_nil ps p.1 hn.1
      rw [hrest, List.length_nil, Nat.add_zero]
      simp only [Option.map_some, Option.getD_some]
      induction p.2 with
      | zero => rfl
      | succ n _ => simp [List.replicate_succ]
    · have hfalse : (p.1 == s) = false := Bool.eq_false_iff.mpr h
      rw [hfalse]
      have hrep : (List.replicate p.2 p.1).filter (· == s) = [] := by
        induction p.2 with
        | zero => rfl
        | succ n ihn => simp [List.replicate_succ, hfalse, ihn]
      rw [hrep, List.length_nil, Nat.zero_add]
      exact ih hn.2

private theorem chapterRuns_nodup : (chapterRuns.map Prod.fst).Nodup := by
  decide +kernel

private theorem countInSnapshot_eq_fastCount (ch : String) :
    countInSnapshot ch = fastCount ch := by
  unfold countInSnapshot fastCount
  have hmap : (Snapshot.witnesses.filter fun w => w.chapter == ch).length =
      ((Snapshot.witnesses.map (·.chapter)).filter (· == ch)).length := by
    rw [List.filter_map, List.length_map]
    rfl
  rw [hmap, ← flatRle_rle (Snapshot.witnesses.map (·.chapter))]
  exact count_flatRle_eq chapterRuns chapterRuns_nodup ch

private theorem filter_flatRle_count_length (ps : List (String × Nat))
    (hn : (ps.map Prod.fst).Nodup) (q : Nat → Bool) :
    ((flatRle ps).filter fun s => q (fastCountFrom ps s)).length =
      ((ps.filter fun p => q p.2).map Prod.snd).sum := by
  have haux : ∀ (full : List (String × Nat)) (tail : List (String × Nat)),
      (∀ p ∈ tail, fastCountFrom full p.1 = p.2) →
      ((flatRle tail).filter fun s => q (fastCountFrom full s)).length =
        ((tail.filter fun p => q p.2).map Prod.snd).sum := by
    intro full tail hmatch
    induction tail with
    | nil => rfl
    | cons p rest ih =>
      have hcons : flatRle (p :: rest) = List.replicate p.2 p.1 ++ flatRle rest := rfl
      rw [hcons, List.filter_append, List.length_append]
      have hp : fastCountFrom full p.1 = p.2 := hmatch p (List.mem_cons_self ..)
      have hrep : ((List.replicate p.2 p.1).filter fun s => q (fastCountFrom full s)).length =
          if q p.2 then p.2 else 0 := by
        have hgo : ∀ n, ((List.replicate n p.1).filter fun s => q (fastCountFrom full s)).length =
            if q p.2 then n else 0 := by
          intro n
          induction n with
          | zero => simp
          | succ n ihn =>
            simp only [List.replicate_succ, List.filter_cons, hp]
            split <;> simp [*]
        exact hgo p.2
      rw [hrep, ih (fun r hr => hmatch r (List.mem_cons_of_mem p hr))]
      simp only [List.filter_cons]
      split <;> simp [*]
  apply haux ps ps
  intro p hp
  have hnodup : ∀ (xs : List (String × Nat)), (xs.map Prod.fst).Nodup →
      ∀ r ∈ xs, fastCountFrom xs r.1 = r.2 := by
    intro xs hxs r hr
    induction xs with
    | nil => cases hr
    | cons x rest ih =>
      simp only [List.map_cons, List.nodup_cons] at hxs
      simp only [fastCountFrom, List.find?_cons]
      cases hr with
      | head => simp
      | tail _ hmem =>
        have hmem_fst : r.1 ∈ rest.map Prod.fst := List.mem_map_of_mem hmem
        have hne : x.1 ≠ r.1 := fun heq => hxs.1 (heq ▸ hmem_fst)
        have hfalse : (x.1 == r.1) = false := beq_false_of_ne hne
        rw [hfalse]
        exact ih hxs.2 hmem
  exact hnodup ps hn p hp

private theorem snapshot_bucket_count_eq (q : Nat → Bool) :
    (Snapshot.witnesses.filter fun w => q (countInSnapshot w.chapter)).length =
      ((chapterRuns.filter fun p => q p.2).map Prod.snd).sum := by
  have h1 : (Snapshot.witnesses.filter fun w => q (countInSnapshot w.chapter)).length =
      (Snapshot.witnesses.filter fun w => q (fastCount w.chapter)).length := by
    congr 2; funext w
    rw [countInSnapshot_eq_fastCount]
  rw [h1]
  have h2 : (Snapshot.witnesses.filter fun w => q (fastCount w.chapter)).length =
      ((Snapshot.witnesses.map (·.chapter)).filter fun s => q (fastCount s)).length := by
    rw [List.filter_map, List.length_map]
    rfl
  rw [h2, ← flatRle_rle (Snapshot.witnesses.map (·.chapter))]
  exact filter_flatRle_count_length chapterRuns chapterRuns_nodup q

private theorem entries_eq_fast :
    entries = Snapshot.witnesses.filter fun w => fastCount w.chapter == 1 := by
  unfold entries
  congr 1; funext w
  rw [countInSnapshot_eq_fastCount]

/-- Concrete chapter-keyed view of `entries` computed once via `chapterRuns`. -/
def fastEntries : List Witness :=
  Snapshot.witnesses.filter fun w => fastCount w.chapter == 1

theorem entries_eq_fastEntries : entries = fastEntries :=
  entries_eq_fast

/-- Every witness in `entries` is unique by chapter and there are exactly 79 of them. -/
theorem entries_count_and_nodup :
    entries.length = 79 ∧ (entries.map (·.chapter)).Nodup := by
  constructor
  · have h := snapshot_bucket_count_eq (fun n => n == 1)
    have hr : ((chapterRuns.filter fun p => p.2 == 1).map Prod.snd).sum = 79 := by
      decide +kernel
    exact h.trans hr
  · rw [entries_eq_fastEntries]
    decide +kernel

/-- Exact partition of all 471 `HKLaw.Exchange.Snapshot.witnesses` across the four
Tier 2 Batch 2 chapter-frequency slices (`n ≥ 18`, `6 ≤ n ≤ 17`, `2 ≤ n ≤ 5`, `n = 1`). -/
theorem global_tier2_batch2_partition :
    (Snapshot.witnesses.filter fun w => countInSnapshot w.chapter ≥ 18).length = 168 ∧
    (Snapshot.witnesses.filter fun w =>
      6 ≤ countInSnapshot w.chapter && countInSnapshot w.chapter ≤ 17).length = 83 ∧
    (Snapshot.witnesses.filter fun w =>
      2 ≤ countInSnapshot w.chapter && countInSnapshot w.chapter ≤ 5).length = 141 ∧
    (Snapshot.witnesses.filter fun w => countInSnapshot w.chapter == 1).length = 79 ∧
    168 + 83 + 141 + 79 = 471 ∧
    471 = Snapshot.witnesses.length := by
  refine ⟨?_, ?_, ?_, ?_, by decide, by decide +kernel⟩
  · exact (snapshot_bucket_count_eq (fun n => decide (n ≥ 18))).trans (by decide +kernel)
  · exact (snapshot_bucket_count_eq (fun n => decide (6 ≤ n) && decide (n ≤ 17))).trans
      (by decide +kernel)
  · exact (snapshot_bucket_count_eq (fun n => decide (2 ≤ n) && decide (n ≤ 5))).trans
      (by decide +kernel)
  · exact (snapshot_bucket_count_eq (fun n => n == 1)).trans (by decide +kernel)

/-- Number of singleton entries classified into pattern `p`. -/
def patternCount (p : ExchangePattern) : Nat :=
  (entries.filter fun w => witnessPattern w == p).length

/-- Exact pattern breakdown of the 79 singleton witnesses, including the lone
`glyph1VsL` case `cap113_s11_5`. -/
theorem pattern_partition :
    allPatterns.map patternCount = [1, 2, 22, 15, 1, 1, 37] ∧
    (allPatterns.map patternCount).sum = 79 ∧
    (entries.filter fun w => witnessPattern w == .glyph1VsL).map witnessKey =
      [("113", "s11_5")] := by
  unfold patternCount
  rw [entries_eq_fastEntries]
  decide +kernel

/-- Number of singleton entries at structural level `lvl`. -/
def levelCount (lvl : String) : Nat :=
  (entries.filter fun w => w.level == lvl).length

/-- Exact structural-level breakdown of the 79 singleton witnesses. -/
theorem level_breakdown :
    allLevels.map levelCount = [13, 36, 25, 5] ∧
    (allLevels.map levelCount).sum = 79 := by
  unfold levelCount
  rw [entries_eq_fastEntries]
  decide +kernel

/-- Check whether witness `w` appears in `HKLaw.PairedReview.reviewed`. -/
def isReviewed (w : Witness) : Bool :=
  PairedReview.reviewed.any fun r => witnessKey r.witness == witnessKey w

/-- Overlap between the 79 singleton witnesses and the 10 reviewed pairs in
`HKLaw.PairedReview.reviewed`, together with the global bucket distribution of
all 10 reviewed pairs (`1 + 0 + 6 + 3 = 10`). -/
theorem paired_review_overlap :
    (entries.filter isReviewed).length = 3 ∧
    (entries.filter fun w => !isReviewed w).length = 76 ∧
    (entries.filter isReviewed).map witnessKey =
      [("113", "s11_5"), ("290", "s28_1_b"), ("375", "s2_2_a_1")] ∧
    (PairedReview.reviewed.filter fun r => countInSnapshot r.witness.chapter ≥ 18).length = 1 ∧
    (PairedReview.reviewed.filter fun r =>
      6 ≤ countInSnapshot r.witness.chapter && countInSnapshot r.witness.chapter ≤ 17).length = 0 ∧
    (PairedReview.reviewed.filter fun r =>
      2 ≤ countInSnapshot r.witness.chapter && countInSnapshot r.witness.chapter ≤ 5).length = 6 ∧
    (PairedReview.reviewed.filter fun r => countInSnapshot r.witness.chapter == 1).length = 3 ∧
    1 + 0 + 6 + 3 = PairedReview.reviewed.length := by
  rw [entries_eq_fastEntries]
  simp only [countInSnapshot_eq_fastCount]
  decide +kernel

/-- The three reviewed singleton chapters span three distinct review categories
(`.glyph`, `.address`, `.level`), so chapter uniqueness does not imply a single
resolution category. -/
theorem single_chapter_does_not_imply_same_category :
    (PairedReview.reviewed.filter fun r => countInSnapshot r.witness.chapter == 1).map
      (·.category) = [.address, .level, .glyph] ∧
    ([PairedReview.Category.address, .level, .glyph]).Nodup ∧
    ¬ ∃ c : PairedReview.Category,
        ∀ r ∈ PairedReview.reviewed, countInSnapshot r.witness.chapter = 1 → r.category = c := by
  have hcats :
      (PairedReview.reviewed.filter fun r => countInSnapshot r.witness.chapter == 1).map
        (·.category) = [.address, .level, .glyph] := by
    have hfun : (PairedReview.reviewed.filter fun r => countInSnapshot r.witness.chapter == 1) =
        (PairedReview.reviewed.filter fun r => fastCount r.witness.chapter == 1) := by
      congr 1; funext r
      rw [countInSnapshot_eq_fastCount]
    rw [hfun]
    decide +kernel
  refine ⟨hcats, by decide, ?_⟩
  rintro ⟨c, hc⟩
  have h113 : countInSnapshot "113" = 1 := by
    rw [countInSnapshot_eq_fastCount]; decide +kernel
  have h290 : countInSnapshot "290" = 1 := by
    rw [countInSnapshot_eq_fastCount]; decide +kernel
  have h375 : countInSnapshot "375" = 1 := by
    rw [countInSnapshot_eq_fastCount]; decide +kernel
  have cg : PairedReview.Category.glyph = c :=
    hc ⟨cap113_s11_5, .glyph, "5(1)", "5(l)"⟩ (by simp [PairedReview.reviewed]) h113
  have ca : PairedReview.Category.address = c :=
    hc ⟨cap290_s28_1_b, .address, "27A(3)", "27(3)"⟩ (by simp [PairedReview.reviewed]) h290
  have _cl : PairedReview.Category.level = c :=
    hc ⟨cap375_s2_2_a_1, .level, "(4)", "4"⟩ (by simp [PairedReview.reviewed]) h375
  have clash : PairedReview.Category.glyph = PairedReview.Category.address :=
    cg.trans ca.symm
  exact (by decide : PairedReview.Category.glyph ≠ PairedReview.Category.address) clash


abbrev ResolutionChecks := VerificationChecks
abbrev ResolutionOutcome := VerificationOutcome
abbrev resolutionGuard : VerificationChecks → VerificationOutcome := verificationGuard

theorem fail_closed_resolution_guard (c : VerificationChecks) :
    verificationGuard c = .readyToReconcile ↔
      c.enVerified = some true ∧
      c.tcVerified = some true ∧
      c.cap1S10BReconciled = some true :=
  fail_closed_verification_guard c

theorem resolution_guard_unresolved_on_missing_or_false (c : VerificationChecks)
    (h : c.enVerified ≠ some true ∨ c.tcVerified ≠ some true ∨ c.cap1S10BReconciled ≠ some true) :
    verificationGuard c = .unresolved := by
  rcases c with ⟨e, t, s⟩
  rcases e with _ | (_ | _) <;>
    rcases t with _ | (_ | _) <;>
    rcases s with _ | (_ | _) <;>
    simp [verificationGuard] at h ⊢

end HKLaw.PairedLabelsSingle
