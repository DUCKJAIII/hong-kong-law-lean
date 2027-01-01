import HKLaw.ExchangeData
import HKLaw.PairedLabelClassifier
import HKLaw.PairedReview

/-!
# Multi-row paired-label witnesses (2–5 per chapter) · 每章二至五項的中英成對標籤異常分類

Intensionally slices every witness in `HKLaw.Exchange.Snapshot.witnesses`
whose chapter appears between `2` and `5` times (inclusive; equivalently `2..7`
since zero chapters have multiplicity `6` or `7`) in the frozen 7 December 2026
HKeL snapshot (`141` witnesses across `48` chapters, zero duplicated witness
lists). Shares `HKLaw.PairedLabelClassifier` for symmetric structural
classification, malformed and overlong input rejection, and the fail-closed
verification guard across all four paired-label ledgers.

本模組直接由凍結快照 `HKLaw.Exchange.Snapshot.witnesses` 篩選出每章出現二至五次
的中英雙語提述異常紀錄（共 `141` 宗，橫跨 `48` 章），不複製證據清單，並採用共用分類器
`HKLaw.PairedLabelClassifier` 證明分類與層級分布、與 `HKLaw.PairedReview` 十宗覆核個案的重疊，
以及「未核實即保留待決」的核查守門條件。

No verbatim statutory text is reproduced here (these chapters are outside
`contribute/sample/`), and no legal effect or mechanical language priority is
inferred.
-/

namespace HKLaw.PairedLabelsMulti

open HKLaw.Exchange
open HKLaw.Exchange.Snapshot
open HKLaw.PairedLabelClassifier

set_option maxRecDepth 8192
set_option maxHeartbeats 16000000

export HKLaw.PairedLabelClassifier
  (ExchangePattern allPatterns parseLabel classifyWitness
   VerificationChecks VerificationOutcome verificationGuard
   fail_closed_verification_guard)

abbrev classifyPair : String → String → ExchangePattern :=
  PairedLabelClassifier.classify

theorem classifyPair_symmetric (a b : String) : classifyPair a b = classifyPair b a :=
  PairedLabelClassifier.classify_symmetric a b

/-- Number of witnesses for `ch` in the full frozen snapshot. -/
def countInSnapshot (ch : String) : Nat :=
  (Snapshot.witnesses.filter fun w => w.chapter == ch).length

def lookupCount (acc : List (String × Nat)) (ch : String) : Nat :=
  match acc with
  | (k, n) :: rest => if k == ch then n else lookupCount rest ch
  | [] => 0

private def bumpCount (acc : List (String × Nat)) (ch : String) : List (String × Nat) :=
  match acc with
  | (k, n) :: rest => if k == ch then (k, n + 1) :: rest else (k, n) :: bumpCount rest ch
  | [] => [(ch, 1)]

private theorem lookupCount_bump (acc : List (String × Nat)) (ch target : String) :
    lookupCount (bumpCount acc ch) target =
      lookupCount acc target + if ch == target then 1 else 0 := by
  induction acc with
  | nil =>
    simp only [bumpCount, lookupCount]
    by_cases h : (ch == target) = true <;> simp [h]
  | cons hd rest ih =>
    obtain ⟨k, n⟩ := hd
    unfold bumpCount
    cases hk : (k == ch)
    · simp only [Bool.false_eq_true, ↓reduceIte]
      unfold lookupCount
      cases ht : (k == target)
      · simp only [Bool.false_eq_true, ↓reduceIte, ih]
      · simp only [↓reduceIte]
        cases hct : (ch == target)
        · simp only [Bool.false_eq_true, ↓reduceIte, Nat.add_zero]
        · exfalso
          have h1 : k = target := eq_of_beq ht
          have h2 : ch = target := eq_of_beq hct
          have : (k == ch) = true := by simp [h1, h2]
          rw [hk] at this
          cases this
    · simp only [↓reduceIte]
      have hkeq : k = ch := eq_of_beq hk
      subst hkeq
      unfold lookupCount
      cases ht : (k == target) <;> simp

private theorem lookupCount_foldl (ws : List Witness) (acc : List (String × Nat)) (target : String) :
    lookupCount (ws.foldl (fun a w => bumpCount a w.chapter) acc) target =
      lookupCount acc target + (ws.filter fun w => w.chapter == target).length := by
  induction ws generalizing acc with
  | nil => simp
  | cons w rest ih =>
    simp only [List.foldl_cons, List.filter_cons, ih, lookupCount_bump]
    by_cases h : w.chapter == target <;> simp [h] <;> omega

/-- Precomputed per-chapter counts folded once over `Snapshot.witnesses`. -/
def chapterCounts : List (String × Nat) :=
  Snapshot.witnesses.foldl (fun acc w => bumpCount acc w.chapter) []

theorem chapterCounts_lookup_eq (ch : String) :
    lookupCount chapterCounts ch = countInSnapshot ch := by
  simpa [chapterCounts, countInSnapshot, lookupCount] using
    lookupCount_foldl Snapshot.witnesses [] ch

/-- Intensional scope: all snapshot witnesses whose chapter has `2` to `5` rows. -/
def entries : List Witness :=
  Snapshot.witnesses.filter fun w =>
    let n := lookupCount chapterCounts w.chapter
    2 ≤ n && n ≤ 5

/-- Equivalence between the folded-count implementation and direct `countInSnapshot`. -/
theorem entries_eq_countInSnapshot :
    entries = Snapshot.witnesses.filter fun w =>
      let n := countInSnapshot w.chapter
      2 ≤ n && n ≤ 5 := by
  simp only [entries, chapterCounts_lookup_eq]

/-- Distinct chapters represented in `entries`, preserving first-seen order. -/
def uniqueChapters : List String :=
  (entries.map (·.chapter)).eraseDups

/-- Unique identifying key for a snapshot witness. -/
def witnessKey (w : Witness) : String × String :=
  (w.chapter, w.temporalId)


abbrev classify (w : Witness) : ExchangePattern :=
  PairedLabelClassifier.classifyWitness w

def patternCount (p : ExchangePattern) : Nat :=
  (entries.filter fun w => classify w == p).length

def snapshotPatternCount (p : ExchangePattern) : Nat :=
  (Snapshot.witnesses.filter fun w => classify w == p).length

def allLevels : List String :=
  ["section", "subsection", "paragraph", "subparagraph"]

def levelCount (lvl : String) : Nat :=
  (entries.filter fun w => w.level == lvl).length

def reviewedKeys : List (String × String) :=
  PairedReview.reviewed.map fun r => witnessKey r.witness

def inPairedReview (w : Witness) : Bool :=
  reviewedKeys.contains (witnessKey w)

def reviewedEntries : List Witness :=
  entries.filter inPairedReview

def unreviewedEntries : List Witness :=
  entries.filter fun w => !inPairedReview w

def reviewedChapterBreakdown : List (String × Nat) :=
  (reviewedEntries.map (·.chapter)).eraseDups.map fun ch =>
    (ch, (reviewedEntries.filter fun w => w.chapter == ch).length)

def multiGlyphEntries : List Witness :=
  entries.filter fun w => classify w == .glyph1VsL

def multiGlyphCases : List PairedReview.GlyphCase :=
  PairedReview.glyphCases.filter fun g =>
    multiGlyphEntries.any fun w => witnessKey w == witnessKey g.witness


theorem entries_count_and_nodup :
    entries.length = 141 ∧
    uniqueChapters.length = 48 ∧
    (entries.map witnessKey).Nodup ∧
    entries.all (fun w =>
      let n := countInSnapshot w.chapter
      2 ≤ n && n ≤ 5) = true := by
  simp only [← chapterCounts_lookup_eq]
  decide +kernel

private def tallyGo (ps : List ExchangePattern)
    (g s p i b l o : Nat) : List Nat :=
  match ps with
  | [] => [g, s, p, i, b, l, o]
  | .glyph1VsL :: rest => tallyGo rest (g + 1) s p i b l o
  | .sameBaseDiffChild :: rest => tallyGo rest g (s + 1) p i b l o
  | .prefixDepth :: rest => tallyGo rest g s (p + 1) i b l o
  | .offByOneInt :: rest => tallyGo rest g s p (i + 1) b l o
  | .offByOneBase :: rest => tallyGo rest g s p i (b + 1) l o
  | .insertedLetterSuffix :: rest => tallyGo rest g s p i b (l + 1) o
  | .other :: rest => tallyGo rest g s p i b l (o + 1)

private theorem tallyGo_eq (ps : List ExchangePattern) (g s p i b l o : Nat) :
    tallyGo ps g s p i b l o =
      [g + (ps.filter (· == .glyph1VsL)).length,
       s + (ps.filter (· == .sameBaseDiffChild)).length,
       p + (ps.filter (· == .prefixDepth)).length,
       i + (ps.filter (· == .offByOneInt)).length,
       b + (ps.filter (· == .offByOneBase)).length,
       l + (ps.filter (· == .insertedLetterSuffix)).length,
       o + (ps.filter (· == .other)).length] := by
  induction ps generalizing g s p i b l o with
  | nil => simp [tallyGo]
  | cons hd rest ih =>
    have hbeq : ∀ a b : ExchangePattern, (a == b) = decide (a = b) := by
      intro a b; cases a <;> cases b <;> rfl
    cases hd <;> simp [tallyGo, ih, hbeq, Nat.add_assoc, Nat.add_comm]

theorem pattern_partition :
    allPatterns.map patternCount = [5, 1, 21, 31, 1, 6, 76] ∧
    (allPatterns.map patternCount).sum = entries.length ∧
    patternCount .glyph1VsL = 5 ∧
    snapshotPatternCount .glyph1VsL = 6 := by
  have hall : allPatterns.map patternCount = [5, 1, 21, 31, 1, 6, 76] := by
    have hmap : allPatterns.map patternCount = tallyGo (entries.map classify) 0 0 0 0 0 0 0 := by
      rw [tallyGo_eq]
      simp [allPatterns, patternCount, List.filter_map, Function.comp_def]
    rw [hmap]
    decide +kernel
  have hglyph : patternCount .glyph1VsL = 5 := by
    have := congrArg List.head? hall
    simpa [allPatterns] using this
  refine ⟨hall, ?_, hglyph, by decide +kernel⟩
  rw [hall]
  decide +kernel

theorem level_breakdown :
    allLevels.map levelCount = [8, 66, 51, 16] ∧
    (allLevels.map levelCount).sum = entries.length ∧
    entries.all (fun w => allLevels.contains w.level) = true := by
  decide +kernel

theorem paired_review_overlap :
    reviewedEntries.length = 6 ∧
    unreviewedEntries.length = 135 ∧
    reviewedEntries.length + unreviewedEntries.length = entries.length ∧
    reviewedChapterBreakdown = [("51D", 3), ("6", 2), ("7", 1)] := by
  decide +kernel

theorem glyph_direction_not_uniform_in_multi :
    multiGlyphEntries.length = 5 ∧
    multiGlyphCases.length = 5 ∧
    (multiGlyphCases.filter fun g => g.printedMatch == .english).length = 2 ∧
    (multiGlyphCases.filter fun g => g.printedMatch == .chinese).length = 3 ∧
    multiGlyphCases.map (fun g => (g.witness.chapter, g.printedMatch)) =
      [("6", .english), ("6", .english), ("51D", .chinese), ("51D", .chinese), ("51D", .chinese)] ∧
    ¬ ∃ side : PairedReview.LanguageSide, ∀ g ∈ multiGlyphCases, g.printedMatch = side := by
  have hmap : multiGlyphCases.map (fun g => (g.witness.chapter, g.printedMatch)) =
      [("6", .english), ("6", .english), ("51D", .chinese), ("51D", .chinese), ("51D", .chinese)] := by
    decide +kernel
  have hlen : multiGlyphCases.length = 5 := by
    have := congrArg List.length hmap
    simpa using this
  have hcount (s : PairedReview.LanguageSide) :
      (multiGlyphCases.filter fun g => g.printedMatch == s).length =
        ([("6", PairedReview.LanguageSide.english), ("6", .english),
          ("51D", .chinese), ("51D", .chinese), ("51D", .chinese)].filter
          fun p => p.2 == s).length := by
    rw [← hmap, List.filter_map, List.length_map]
    rfl
  refine ⟨by decide +kernel, hlen, ?_, ?_, hmap, ?_⟩
  · rw [hcount .english]; decide
  · rw [hcount .chinese]; decide
  · rintro ⟨side, h⟩
    have hproj : ∀ p ∈ multiGlyphCases.map (fun g => (g.witness.chapter, g.printedMatch)),
        p.2 = side := by
      intro p hp
      rcases List.mem_map.mp hp with ⟨g, hg, rfl⟩
      exact h g hg
    rw [hmap] at hproj
    have h1 : PairedReview.LanguageSide.english = side := hproj ("6", .english) (by simp)
    have h2 : PairedReview.LanguageSide.chinese = side := hproj ("51D", .chinese) (by simp)
    have clash : PairedReview.LanguageSide.english = PairedReview.LanguageSide.chinese :=
      h1.trans h2.symm
    exact (by decide : PairedReview.LanguageSide.english ≠ PairedReview.LanguageSide.chinese) clash


abbrev ResolutionFacts := VerificationChecks
abbrev ResolutionDecision := VerificationOutcome
abbrev resolveDecision : VerificationChecks → VerificationOutcome := verificationGuard

theorem fail_closed_resolution_guard (f : VerificationChecks) :
    verificationGuard f = .readyToReconcile ↔
      f.enVerified = some true ∧
      f.tcVerified = some true ∧
      f.cap1S10BReconciled = some true :=
  fail_closed_verification_guard f

end HKLaw.PairedLabelsMulti
