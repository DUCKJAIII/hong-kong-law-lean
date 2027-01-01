import HKLaw.AppointedDaysData
import HKLaw.FineData
import HKLaw.OrdinanceTierClassification
import HKLaw.OrdinanceTierLists
import HKLaw.RegistryData
import HKLaw.TemporalPeriodsData

/-!
# Tier 3D no-fine-snapshot ordinances: temporal periods and appointed-days ledger ·
# 第 3D 層無附表 8 快照主體條例：期間與指定日期交叉帳冊

Cross-checks all `341` `.inEffect` non-flagship principal Hong Kong ordinances
that carry `0` extracted Schedule 8 fine rows in `HKLaw.Fines.Snapshot` across
four compiled snapshot ledgers (`7 December 2026` release `a06088fd2679d2bf48262ac6`,
Department of Justice via DATA.GOV.HK, `https://www.elegislation.gov.hk/`; source
rights remain with the HKSAR Government and providers), sharing canonical chapter
classification with `#73`–`#76` via `HKLaw.OrdinanceTierClassification`.

## Snapshot-presence labels and extraction boundaries

* **`3C` (`352` chapters) vs `3D` (`341` chapters)**: Partition the `693`
  non-flagship `.inEffect` `.ordinance` editions strictly by whether
  `HKLaw.Fines.Snapshot` has matching rows. `Cap. 128` contributes a `.prescription`
  row to `3C` (`classifyChapter "128" = .t3CFineSnapshotOrdinance`), whereas `3D`
  includes `Cap. 511` (`11` withheld repetition rows) and `Cap. 132` (`pencilMarked`
  and direct monetary penalties outside Schedule 8 level wording).
* **`TemporalPeriodsData` (`2,785` rows)**: `143` rows across `58` `3D` chapters
  (Cap. `652` accounts for all `8` non-ordinary working-day rows: `6`
  `.weatherSaturday` and `2` `.weather`).
* **`AppointedDaysData` (`2,277` headers, `458` rules)**: `330` headers + `11`
  missing (`3` `pencilMarked` Caps. `91`, `132`, `450` + `8` `docNumber`-conflict
  Caps. `626`, `627`, `628`, `633`, `634`, `640`, `647`, `656`) = `341`; `98`
  self-targeted rules (`75` `.comparison` + `23` `.clause`). Zero verbatim statutory
  text is reproduced.
-/

namespace HKLaw.Tier3DCivilOrdTemporalAppointedLedger

open HKLaw.Current (Edition Kind)
open HKLaw.Fines (Block)
open HKLaw.OrdinanceTierClassification (CatalogueTier classifyChapter flagship3BChapters)
open HKLaw.OrdinanceTierLists (fine3BChaptersAscii tier3CChaptersAscii tier3DChaptersAscii tier3EFineChaptersAscii mergeTwoAscii)
open HKLaw.TemporalPeriods (Profile Unit Origin)
open HKLaw.AppointedDays (Annotation Evidence Instrument Header Rule)

set_option maxRecDepth 8192
set_option maxHeartbeats 16000000

/-! ## Injective UTF-8 key encoding and adjacent deduplication -/

/-- Injective base-257 encoding of a byte list into a `Nat`. Each byte `b`
maps to `b.toNat + 1 ∈ [1, 256]`, so distinct byte lists always yield distinct
natural numbers with no character-set assumption. -/
def encBytes : List UInt8 → Nat
  | [] => 0
  | b :: bs => encBytes bs * 257 + (b.toNat + 1)

theorem encBytes_injective : ∀ {a b : List UInt8}, encBytes a = encBytes b → a = b
  | [], [], _ => rfl
  | [], x :: xs, h => by simp [encBytes] at h
  | x :: xs, [], h => by simp [encBytes] at h
  | x :: xs, y :: ys, h => by
    have hx : x.toNat < 256 := UInt8.toNat_lt x
    have hy : y.toNat < 256 := UInt8.toNat_lt y
    simp only [encBytes] at h
    have hxy : x.toNat = y.toNat := by omega
    have htail : encBytes xs = encBytes ys := by omega
    rw [UInt8.toNat_inj.mp hxy, encBytes_injective htail]

/-- Injective UTF-8 string encoding to `Nat` for fast kernel tree comparisons. -/
def enc (s : String) : Nat :=
  encBytes s.toByteArray.data.toList

theorem enc_injective {a b : String} (h : enc a = enc b) : a = b := by
  have hl : a.toByteArray.data.toList = b.toByteArray.data.toList := encBytes_injective h
  have hd : a.toByteArray.data = b.toByteArray.data := by
    have := congrArg List.toArray hl
    simpa using this
  have hba : a.toByteArray = b.toByteArray := ByteArray.ext_iff.mpr hd
  exact String.toByteArray_inj.mp hba

/-- Remove consecutive equal strings in linear time while preserving exact
membership. Used to collapse sorted chapter runs before tree construction. -/
def dedupAdj : List String → List String
  | [] => []
  | [x] => [x]
  | x :: y :: rest => if x == y then dedupAdj (y :: rest) else x :: dedupAdj (y :: rest)

theorem mem_dedupAdj_iff (xs : List String) (w : String) :
    w ∈ dedupAdj xs ↔ w ∈ xs := by
  induction xs with
  | nil => simp [dedupAdj]
  | cons x rest ih =>
    cases rest with
    | nil => simp [dedupAdj]
    | cons y ys =>
      simp only [dedupAdj]
      cases hxy : (x == y)
      · simp only [Bool.false_eq_true, ↓reduceIte, List.mem_cons, ih]
      · simp only [↓reduceIte, ih, List.mem_cons]
        have heq : x = y := beq_iff_eq.mp hxy
        subst heq
        grind

/-! ## Pure balanced red-black tree over `String` (`O(log M)` kernel lookup) -/

/-- Node colour for the pure functional red-black tree. -/
inductive Color where
  | red
  | black
  deriving Repr, DecidableEq

/-- Pure functional red-black tree storing injective `Nat`-encoded `String` keys
for fast `O(log M)` structural kernel membership tests. -/
inductive StrTree where
  | leaf
  | node (c : Color) (l : StrTree) (k : Nat) (r : StrTree)
  deriving Repr

namespace StrTree

/-- Structural membership specification (over encoded keys). -/
def MemKey (x : Nat) : StrTree → Prop
  | .leaf => False
  | .node _ l k r => x = k ∨ MemKey x l ∨ MemKey x r

/-- Strict binary search tree invariant over `Nat` keys. -/
def BST : StrTree → Prop
  | .leaf => True
  | .node _ l k r =>
    BST l ∧ BST r ∧ (∀ x, MemKey x l → x < k) ∧ (∀ x, MemKey x r → k < x)

/-- Number of distinct keys stored in the tree. -/
def size : StrTree → Nat
  | .leaf => 0
  | .node _ l _ r => 1 + l.size + r.size

/-- `O(log M)` boolean membership lookup by raw encoded key. -/
def containsKey (t : StrTree) (x : Nat) : Bool :=
  match t with
  | .leaf => false
  | .node _ l k r =>
    if x < k then l.containsKey x
    else if k < x then r.containsKey x
    else true

/-- `O(log M)` boolean membership lookup by `String`. -/
def contains (t : StrTree) (s : String) : Bool :=
  t.containsKey (enc s)

theorem containsKey_iff_memKey {t : StrTree} (h : BST t) (x : Nat) :
    t.containsKey x = true ↔ MemKey x t := by
  induction t with
  | leaf => simp [containsKey, MemKey]
  | node c l k r ihl ihr =>
    rcases h with ⟨hbl, hbr, hl, hr⟩
    simp only [containsKey, MemKey]
    by_cases hxk : x < k
    · simp only [hxk, ↓reduceIte, ihl hbl]
      constructor
      · exact fun hm => Or.inr (Or.inl hm)
      · rintro (rfl | hm | hmr)
        · omega
        · exact hm
        · have := hr x hmr; omega
    · simp only [hxk, ↓reduceIte]
      by_cases hkx : k < x
      · simp only [hkx, ↓reduceIte, ihr hbr]
        constructor
        · exact fun hm => Or.inr (Or.inr hm)
        · rintro (rfl | hml | hm)
          · omega
          · have := hl x hml; omega
          · exact hm
      · have heq : x = k := by omega
        subst heq
        simp only [Nat.lt_irrefl, ↓reduceIte, true_or]

/-- Okasaki red-black balancing rotation. -/
private def balance : Color → StrTree → Nat → StrTree → StrTree
  | .black, .node .red (.node .red a x b) y c, z, d =>
      .node .red (.node .black a x b) y (.node .black c z d)
  | .black, .node .red a x (.node .red b y c), z, d =>
      .node .red (.node .black a x b) y (.node .black c z d)
  | .black, a, x, .node .red (.node .red b y c) z d =>
      .node .red (.node .black a x b) y (.node .black c z d)
  | .black, a, x, .node .red b y (.node .red c z d) =>
      .node .red (.node .black a x b) y (.node .black c z d)
  | c, a, x, b => .node c a x b

private theorem memKey_balance (c : Color) (l : StrTree) (k : Nat) (r : StrTree)
    (w : Nat) :
    MemKey w (balance c l k r) ↔ w = k ∨ MemKey w l ∨ MemKey w r := by
  fun_cases balance c l k r <;> simp only [MemKey] <;> grind

private theorem bst_balance {c : Color} {l : StrTree} {k : Nat} {r : StrTree}
    (hl : BST l) (hr : BST r)
    (hll : ∀ w, MemKey w l → w < k) (hrr : ∀ w, MemKey w r → k < w) :
    BST (balance c l k r) := by
  fun_cases balance c l k r
  · rcases hl with ⟨⟨ha, hb, hax, hbx⟩, hc, hxy, hcy⟩
    refine ⟨⟨ha, hb, hax, hbx⟩, ⟨hc, hr, ?_, hrr⟩, ?_, ?_⟩
    · intro w hw; exact hll w (Or.inr (Or.inr hw))
    · intro w hw
      rcases hw with rfl | hwa | hwb
      · exact hxy _ (Or.inl rfl)
      · exact Nat.lt_trans (hax w hwa) (hxy _ (Or.inl rfl))
      · exact hxy _ (Or.inr (Or.inr hwb))
    · intro w hw
      rcases hw with rfl | hwc | hwd
      · exact hll _ (Or.inl rfl)
      · exact hcy w hwc
      · exact Nat.lt_trans (hll _ (Or.inl rfl)) (hrr w hwd)
  · rcases hl with ⟨ha, ⟨hb, hc, hby, hcy⟩, hax, hbcx⟩
    refine ⟨⟨ha, hb, hax, ?_⟩, ⟨hc, hr, ?_, hrr⟩, ?_, ?_⟩
    · intro w hw; exact hbcx w (Or.inr (Or.inl hw))
    · intro w hw; exact hll w (Or.inr (Or.inr (Or.inr (Or.inr hw))))
    · intro w hw
      rcases hw with rfl | hwa | hwb
      · exact hbcx _ (Or.inl rfl)
      · exact Nat.lt_trans (hax w hwa) (hbcx _ (Or.inl rfl))
      · exact hby w hwb
    · intro w hw
      rcases hw with rfl | hwc | hwd
      · exact hll _ (Or.inr (Or.inr (Or.inl rfl)))
      · exact hcy w hwc
      · exact Nat.lt_trans (hll _ (Or.inr (Or.inr (Or.inl rfl)))) (hrr w hwd)
  · rcases hr with ⟨⟨hb, hc, hby, hcy⟩, hd, hbcz, hdz⟩
    refine ⟨⟨hl, hb, hll, ?_⟩, ⟨hc, hd, ?_, hdz⟩, ?_, ?_⟩
    · intro w hw; exact hrr w (Or.inr (Or.inl (Or.inr (Or.inl hw))))
    · intro w hw; exact hbcz w (Or.inr (Or.inr hw))
    · intro w hw
      rcases hw with rfl | hwl | hwb
      · exact hrr _ (Or.inr (Or.inl (Or.inl rfl)))
      · exact Nat.lt_trans (hll w hwl) (hrr _ (Or.inr (Or.inl (Or.inl rfl))))
      · exact hby w hwb
    · intro w hw
      rcases hw with rfl | hwc | hwd
      · exact hbcz _ (Or.inl rfl)
      · exact hcy w hwc
      · exact Nat.lt_trans (hbcz _ (Or.inl rfl)) (hdz w hwd)
  · rcases hr with ⟨hb, ⟨hc, hd, hcz, hdz⟩, hby, hcdy⟩
    refine ⟨⟨hl, hb, hll, ?_⟩, ⟨hc, hd, hcz, hdz⟩, ?_, ?_⟩
    · intro w hw; exact hrr w (Or.inr (Or.inl hw))
    · intro w hw
      rcases hw with rfl | hwl | hwb
      · exact hrr _ (Or.inl rfl)
      · exact Nat.lt_trans (hll w hwl) (hrr _ (Or.inl rfl))
      · exact hby w hwb
    · intro w hw
      rcases hw with rfl | hwc | hwd
      · exact hcdy _ (Or.inl rfl)
      · exact hcdy w (Or.inr (Or.inl hwc))
      · exact Nat.lt_trans (hcdy _ (Or.inl rfl)) (hdz w hwd)
  · exact ⟨hl, hr, hll, hrr⟩

private def insKey (x : Nat) : StrTree → StrTree
  | .leaf => .node .red .leaf x .leaf
  | .node c l k r =>
    if x < k then balance c (insKey x l) k r
    else if k < x then balance c l k (insKey x r)
    else .node c l k r

private theorem memKey_insKey (x : Nat) (t : StrTree) (w : Nat) :
    MemKey w (insKey x t) ↔ w = x ∨ MemKey w t := by
  induction t with
  | leaf => simp [insKey, MemKey]
  | node c l k r ihl ihr =>
    simp only [insKey]
    by_cases hxk : x < k
    · simp only [hxk, ↓reduceIte, memKey_balance, ihl, MemKey]; grind
    · simp only [hxk, ↓reduceIte]
      by_cases hkx : k < x
      · simp only [hkx, ↓reduceIte, memKey_balance, ihr, MemKey]; grind
      · have heq : x = k := by omega
        subst heq
        simp only [Nat.lt_irrefl, ↓reduceIte, MemKey]
        grind

private theorem bst_insKey (x : Nat) {t : StrTree} (h : BST t) :
    BST (insKey x t) := by
  induction t with
  | leaf => simp [insKey, BST, MemKey]
  | node c l k r ihl ihr =>
    rcases h with ⟨hbl, hbr, hl, hr⟩
    simp only [insKey]
    by_cases hxk : x < k
    · simp only [hxk, ↓reduceIte]
      apply bst_balance (ihl hbl) hbr
      · intro w hw
        rw [memKey_insKey] at hw
        rcases hw with rfl | hwl
        · exact hxk
        · exact hl w hwl
      · exact hr
    · simp only [hxk, ↓reduceIte]
      by_cases hkx : k < x
      · simp only [hkx, ↓reduceIte]
        apply bst_balance hbl (ihr hbr) hl
        intro w hw
        rw [memKey_insKey] at hw
        rcases hw with rfl | hwr
        · exact hkx
        · exact hr w hwr
      · simp only [hkx, ↓reduceIte]
        exact ⟨hbl, hbr, hl, hr⟩

private def makeBlack : StrTree → StrTree
  | .node _ l k r => .node .black l k r
  | .leaf => .leaf

private theorem memKey_makeBlack (t : StrTree) (w : Nat) :
    MemKey w (makeBlack t) ↔ MemKey w t := by
  cases t <;> simp [makeBlack, MemKey]

private theorem bst_makeBlack {t : StrTree} (h : BST t) :
    BST (makeBlack t) := by
  cases t <;> exact h

/-- Insert an encoded `Nat` key while preserving balance and `BST`. -/
def insertKey (t : StrTree) (x : Nat) : StrTree :=
  makeBlack (insKey x t)

/-- Insert a `String` key while preserving balance and `BST`. -/
def insert (t : StrTree) (s : String) : StrTree :=
  t.insertKey (enc s)

theorem memKey_insertKey (t : StrTree) (x w : Nat) :
    MemKey w (t.insertKey x) ↔ w = x ∨ MemKey w t := by
  simp [insertKey, memKey_makeBlack, memKey_insKey]

theorem bst_insertKey {t : StrTree} (h : BST t) (x : Nat) :
    BST (t.insertKey x) :=
  bst_makeBlack (bst_insKey x h)

/-- Build a balanced red-black tree from a list of `String` keys. -/
def ofList (xs : List String) : StrTree :=
  xs.foldl insert .leaf

private theorem bst_foldl_insert (xs : List String) {t : StrTree} (h : BST t) :
    BST (xs.foldl insert t) := by
  induction xs generalizing t with
  | nil => exact h
  | cons x xs ih => exact ih (bst_insertKey h (enc x))

theorem bst_ofList (xs : List String) : BST (ofList xs) :=
  bst_foldl_insert xs trivial

private theorem memKey_foldl_insert (xs : List String) (t : StrTree) (w : Nat) :
    MemKey w (xs.foldl insert t) ↔ (∃ s ∈ xs, w = enc s) ∨ MemKey w t := by
  induction xs generalizing t with
  | nil => simp
  | cons x xs ih =>
    simp only [List.foldl_cons, ih, insert, memKey_insertKey, List.mem_cons]
    constructor
    · rintro (⟨s, hs, rfl⟩ | rfl | ht)
      · exact Or.inl ⟨s, Or.inr hs, rfl⟩
      · exact Or.inl ⟨x, Or.inl rfl, rfl⟩
      · exact Or.inr ht
    · rintro (⟨s, rfl | hs, rfl⟩ | ht)
      · exact Or.inr (Or.inl rfl)
      · exact Or.inl ⟨s, hs, rfl⟩
      · exact Or.inr (Or.inr ht)

/-- Soundness bridge: `StrTree.ofList xs` matches exact `String` list membership. -/
theorem ofList_contains_iff (xs : List String) (s : String) :
    (ofList xs).contains s = true ↔ s ∈ xs := by
  rw [contains, containsKey_iff_memKey (bst_ofList xs), ofList, memKey_foldl_insert]
  simp only [MemKey, or_false]
  constructor
  · rintro ⟨t, ht, heq⟩
    have := enc_injective heq
    subst this; exact ht
  · intro hs
    exact ⟨s, hs, rfl⟩

theorem ofList_contains_eq_list_contains (xs : List String) (s : String) :
    (ofList xs).contains s = xs.contains s := by
  apply Bool.eq_iff_iff.mpr
  rw [ofList_contains_iff, List.contains_iff_mem]

/-- Linear-log duplicate-free check using a balanced `StrTree`. -/
def allDistinct (xs : List String) : Bool :=
  (xs.foldl (fun (ok, seen) s =>
    let k := enc s
    (ok && !seen.containsKey k, seen.insertKey k)) (true, StrTree.leaf)).1

private theorem allDistinct_foldl_sound (xs : List String) (seen : StrTree)
    (hbst : BST seen) (ok : Bool)
    (h : (xs.foldl (fun (ok, t) s =>
      let k := enc s
      (ok && !t.containsKey k, t.insertKey k)) (ok, seen)).1 = true) :
    ok = true ∧ xs.Nodup ∧ (∀ s ∈ xs, ¬ MemKey (enc s) seen) := by
  induction xs generalizing seen ok with
  | nil =>
    simp only [List.foldl_nil] at h
    exact ⟨h, List.nodup_nil, by simp⟩
  | cons x xs ih =>
    simp only [List.foldl_cons] at h
    have ⟨hstep, hnd, hfresh⟩ := ih (seen.insertKey (enc x)) (bst_insertKey hbst _) (ok && !seen.containsKey (enc x)) h
    simp only [Bool.and_eq_true, Bool.not_eq_true'] at hstep
    have hx_not_mem : ¬ MemKey (enc x) seen := by
      intro hm
      have := (containsKey_iff_memKey hbst (enc x)).mpr hm
      simp [this] at hstep
    have hx_not_xs : x ∉ xs := by
      intro hm
      have := hfresh x hm
      exact this ((memKey_insertKey seen (enc x) (enc x)).mpr (Or.inl rfl))
    refine ⟨hstep.1, List.nodup_cons.mpr ⟨hx_not_xs, hnd⟩, ?_⟩
    intro s hs
    rcases List.mem_cons.mp hs with rfl | hxs
    · exact hx_not_mem
    · intro hm
      exact hfresh s hxs ((memKey_insertKey seen (enc x) (enc s)).mpr (Or.inr hm))

theorem allDistinct_sound {xs : List String} (h : allDistinct xs = true) : xs.Nodup :=
  (allDistinct_foldl_sound xs .leaf trivial true h).2.1

end StrTree

/-! ## Standalone Tier 3D partition definition -/


/-- Every chapter identifier appearing in `HKLaw.Fines.Snapshot.blocks`. -/
def fineChapterList : List String :=
  (HKLaw.Fines.Snapshot.blocks.flatMap Block.rows).map (·.chapter)

/-- Canonical fine-presence predicate over `HKLaw.Fines.Snapshot.blocks`. -/
def hasFine (c : String) : Bool :=
  fineChapterList.contains c

/-- Adjacent-deduplicated chapter list from `FineData` (`5,812 → 778` runs),
pre-verified in `HKLaw.OrdinanceTierLists.fine_ascii_partition_exact`. -/
def fineChapterRuns : List String :=
  mergeTwoAscii (mergeTwoAscii fine3BChaptersAscii tier3CChaptersAscii) tier3EFineChaptersAscii

/-- Balanced red-black tree index of all `778` distinct chapters in `FineData`. -/
def fineTree : StrTree :=
  StrTree.ofList fineChapterRuns

/-- Balanced red-black tree index of the `30` `flagship3BChapters`. -/
def flagship3BTree : StrTree :=
  StrTree.ofList flagship3BChapters

private theorem mem_dedupAdj_shared : ∀ (xs : List String) (s : String),
    s ∈ HKLaw.OrdinanceTierClassification.dedupAdj xs ↔ s ∈ xs
  | [], _ => Iff.rfl
  | [_], _ => Iff.rfl
  | x :: y :: rest, s => by
    unfold HKLaw.OrdinanceTierClassification.dedupAdj
    by_cases hxy : x = y
    · subst hxy; simp [mem_dedupAdj_shared (x :: rest) s]
    · have hne : (x == y) = false := beq_false_of_ne hxy
      simp [hne, mem_dedupAdj_shared (y :: rest) s]

/-- Soundness bridge: `O(log M)` `fineTree.contains` equals `hasFine`. -/
theorem fineTree_contains_eq_hasFine (c : String) :
    fineTree.contains c = hasFine c := by
  apply Bool.eq_iff_iff.mpr
  rw [fineTree, StrTree.ofList_contains_iff, fineChapterRuns,
      HKLaw.OrdinanceTierLists.fine_ascii_partition_exact.2.2.2.2.2,
      HKLaw.OrdinanceTierClassification.fineChapterList, mem_dedupAdj_shared]
  simp only [hasFine, fineChapterList, List.contains_iff_mem, List.mem_flatMap, List.mem_map]
  grind

/-- Soundness bridge: `flagship3BTree.contains` equals `flagship3BChapters.contains`. -/
theorem flagship3BTree_contains_eq (c : String) :
    flagship3BTree.contains c = flagship3BChapters.contains c :=
  StrTree.ofList_contains_eq_list_contains flagship3BChapters c

/-- All `.inEffect` principal `.ordinance` chapter IDs in `Registry.Snapshot.catalogue`. -/
def inEffectOrdinances : List String :=
  (HKLaw.Registry.Snapshot.catalogue.filter fun e =>
    e.status == .inEffect && e.kind == .ordinance).map (·.chapter)

/-- Canonical Tier 3D predicate: active principal ordinance outside
`flagship3BChapters` with no matched row in `HKLaw.Fines.Snapshot`. -/
def isTier3D (c : String) : Bool :=
  inEffectOrdinances.contains c && !flagship3BChapters.contains c && !hasFine c

/-- The `341` Tier 3D chapter IDs in catalogue order. -/
def tier3DChapters : List String :=
  inEffectOrdinances.filter fun c => !flagship3BTree.contains c && !fineTree.contains c

/-- Balanced red-black tree index of all `341` Tier 3D chapter IDs. -/
def tier3DTree : StrTree :=
  StrTree.ofList tier3DChapters

/-- Canonical list equality: tree-filtered `tier3DChapters` matches
`inEffectOrdinances.filter` over the canonical `hasFine` predicate. -/
theorem tier3DChapters_eq_filter :
    tier3DChapters = inEffectOrdinances.filter fun c => !flagship3BChapters.contains c && !hasFine c := by
  simp only [tier3DChapters, flagship3BTree_contains_eq, fineTree_contains_eq_hasFine]

/-- Soundness bridge: `O(log M)` `tier3DTree.contains` equals `isTier3D`. -/
theorem tier3DTree_contains_eq_isTier3D (c : String) :
    tier3DTree.contains c = isTier3D c := by
  rw [tier3DTree, StrTree.ofList_contains_eq_list_contains, Bool.eq_iff_iff,
      List.contains_iff_mem, tier3DChapters_eq_filter, List.mem_filter]
  simp only [isTier3D, Bool.and_eq_true, List.contains_iff_mem, and_assoc]

/-! ## Compact summary record (single kernel reduction pass) -/

/-- Exact counts for the `flagship3BChapters` and `tier3DChapters` partition. -/
structure PartitionCounts where
  inEffectOrdinances : Nat
  noFineInEffect : Nat
  flagshipTotal : Nat
  flagshipWithFine : Nat
  flagshipWithoutFine : Nat
  tier3DTotal : Nat
  tier3DAllDistinct : Bool
  flagshipAllDistinct : Bool
  flagshipAllInEffect : Bool
  deriving Repr, DecidableEq

/-- Exact counts for `HKLaw.TemporalPeriods.Snapshot.rows` restricted to 3D. -/
structure Temporal3DCounts where
  rows : Nat
  distinctChapters : Nat
  enDay : Nat
  enWeek : Nat
  enMonth : Nat
  enBusiness : Nat
  enWorking : Nat
  enWorkDay : Nat
  enOfficeDay : Nat
  tcDay : Nat
  tcWeek : Nat
  tcMonth : Nat
  tcBusiness : Nat
  tcWorking : Nat
  tcWorkDay : Nat
  tcOfficeDay : Nat
  enAfter : Nat
  enFromDay : Nat
  enInclusive : Nat
  tcAfter : Nat
  tcFromDay : Nat
  tcInclusive : Nat
  originAfterAfter : Nat
  originFromFrom : Nat
  originFromAfter : Nat
  originAfterFrom : Nat
  originMismatch : Nat
  profileOrdinary : Nat
  profileUnresolved : Nat
  profileWeather : Nat
  profileSaturday : Nat
  profileWeatherSaturday : Nat
  routeAfter : Nat
  routeStartReview : Nat
  routeOrdinal : Nat
  routeReview : Nat
  deriving Repr, DecidableEq

/-- Exact counts for `HKLaw.AppointedDays.Snapshot.headers` restricted to 3D. -/
structure Header3DCounts where
  total : Nat
  missing : Nat
  ordinanceLaw : Nat
  subsidiaryLaw : Nat
  bare : Nat
  citation : Nat
  mixed : Nat
  star : Nat
  absent : Nat
  unpaired : Nat
  dated : Nat
  deriving Repr, DecidableEq

/-- Exact counts for `HKLaw.AppointedDays.Snapshot.rules` restricted to 3D. -/
structure Rule3DCounts where
  issuerIn3D : Nat
  targetIn3D : Nat
  selfTargeted : Nat
  externalIssuer : Nat
  outboundFrom3D : Nat
  comparison : Nat
  clause : Nat
  notice : Nat
  compChapters : Nat
  clauseChapters : Nat
  anyRuleChapters : Nat
  compBefore : Nat
  compAfter : Nat
  compThrough : Nat
  compFromDay : Nat
  clauseGazette : Nat
  clausePublication : Nat
  clauseDeemed : Nat
  clauseEarlier : Nat
  clauseExtended : Nat
  clausePortMidnight : Nat
  clausePortEnd : Nat
  clauseOther : Nat
  deriving Repr, DecidableEq

/-- Exact 4-way chapter coverage matrix over the `341` Tier 3D chapters. -/
structure CoverageMatrix where
  both : Nat
  temporalOnly : Nat
  ruleOnly : Nat
  neither : Nat
  neitherDatedHeader : Nat
  neitherAbsentHeader : Nat
  neitherMissingHeader : Nat
  deriving Repr, DecidableEq

/-- Full single-pass summary computed strictly via `StrTree` lookups. -/
structure Summary where
  partition : PartitionCounts
  temporal : Temporal3DCounts
  headers : Header3DCounts
  rules : Rule3DCounts
  compMatrix : CoverageMatrix
  allRuleMatrix : CoverageMatrix
  deriving Repr, DecidableEq

private def emptyTemporal : Temporal3DCounts :=
  ⟨0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0⟩

private def stepTemporal (acc : Temporal3DCounts) (r : HKLaw.TemporalPeriods.Row) : Temporal3DCounts :=
  let en := r.en
  let tc := r.tc
  { acc with
    rows := acc.rows + 1
    enDay := acc.enDay + (if en.unit == .day then 1 else 0)
    enWeek := acc.enWeek + (if en.unit == .week then 1 else 0)
    enMonth := acc.enMonth + (if en.unit == .month then 1 else 0)
    enBusiness := acc.enBusiness + (if en.unit == .business then 1 else 0)
    enWorking := acc.enWorking + (if en.unit == .working then 1 else 0)
    enWorkDay := acc.enWorkDay + (if en.unit == .workDay then 1 else 0)
    enOfficeDay := acc.enOfficeDay + (if en.unit == .officeDay then 1 else 0)
    tcDay := acc.tcDay + (if tc.unit == .day then 1 else 0)
    tcWeek := acc.tcWeek + (if tc.unit == .week then 1 else 0)
    tcMonth := acc.tcMonth + (if tc.unit == .month then 1 else 0)
    tcBusiness := acc.tcBusiness + (if tc.unit == .business then 1 else 0)
    tcWorking := acc.tcWorking + (if tc.unit == .working then 1 else 0)
    tcWorkDay := acc.tcWorkDay + (if tc.unit == .workDay then 1 else 0)
    tcOfficeDay := acc.tcOfficeDay + (if tc.unit == .officeDay then 1 else 0)
    enAfter := acc.enAfter + (if en.origin == .after then 1 else 0)
    enFromDay := acc.enFromDay + (if en.origin == .fromDay then 1 else 0)
    enInclusive := acc.enInclusive + (if en.origin == .inclusive then 1 else 0)
    tcAfter := acc.tcAfter + (if tc.origin == .after then 1 else 0)
    tcFromDay := acc.tcFromDay + (if tc.origin == .fromDay then 1 else 0)
    tcInclusive := acc.tcInclusive + (if tc.origin == .inclusive then 1 else 0)
    originAfterAfter := acc.originAfterAfter + (if en.origin == .after && tc.origin == .after then 1 else 0)
    originFromFrom := acc.originFromFrom + (if en.origin == .fromDay && tc.origin == .fromDay then 1 else 0)
    originFromAfter := acc.originFromAfter + (if en.origin == .fromDay && tc.origin == .after then 1 else 0)
    originAfterFrom := acc.originAfterFrom + (if en.origin == .after && tc.origin == .fromDay then 1 else 0)
    originMismatch := acc.originMismatch + (if en.origin != tc.origin then 1 else 0)
    profileOrdinary := acc.profileOrdinary + (if r.profile == .ordinary then 1 else 0)
    profileUnresolved := acc.profileUnresolved + (if r.profile == .unresolved then 1 else 0)
    profileWeather := acc.profileWeather + (if r.profile == .weather then 1 else 0)
    profileSaturday := acc.profileSaturday + (if r.profile == .saturday then 1 else 0)
    profileWeatherSaturday := acc.profileWeatherSaturday + (if r.profile == .weatherSaturday then 1 else 0)
    routeAfter := acc.routeAfter + (if r.route == .after then 1 else 0)
    routeStartReview := acc.routeStartReview + (if r.route == .startReview then 1 else 0)
    routeOrdinal := acc.routeOrdinal + (if r.route == .ordinal then 1 else 0)
    routeReview := acc.routeReview + (if r.route == .review then 1 else 0) }

private def emptyHeaders : Header3DCounts :=
  ⟨0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0⟩

private def stepHeader (acc : Header3DCounts) (h : Header) : Header3DCounts :=
  { acc with
    total := acc.total + 1
    ordinanceLaw := acc.ordinanceLaw + (if h.law == .ordinance then 1 else 0)
    subsidiaryLaw := acc.subsidiaryLaw + (if h.law == .subsidiary then 1 else 0)
    bare := acc.bare + (if h.style == .bare then 1 else 0)
    citation := acc.citation + (if h.style == .citation then 1 else 0)
    mixed := acc.mixed + (if h.style == .mixed then 1 else 0)
    star := acc.star + (if h.style == .star then 1 else 0)
    absent := acc.absent + (if h.style == .absent then 1 else 0)
    unpaired := acc.unpaired + (if h.style == .unpaired then 1 else 0)
    dated := acc.dated + (if h.date.isSome then 1 else 0) }

private def emptyRules : Rule3DCounts :=
  ⟨0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0⟩

private def stepRule (iss tgt : Bool) (acc : Rule3DCounts) (r : Rule) : Rule3DCounts :=
  let isComp := r.source == .comparison
  let isClause := r.source == .clause
  let isKnownClause :=
    r.route == .gazette || r.route == .publication || r.route == .deemed ||
    r.route == .earlier || r.route == .extended || r.route == .portMidnight ||
    r.route == .portEnd
  { acc with
    issuerIn3D := acc.issuerIn3D + (if iss then 1 else 0)
    targetIn3D := acc.targetIn3D + (if tgt then 1 else 0)
    selfTargeted := acc.selfTargeted + (if iss && tgt && r.issuer == r.target.chapter then 1 else 0)
    externalIssuer := acc.externalIssuer + (if tgt && !iss then 1 else 0)
    outboundFrom3D := acc.outboundFrom3D + (if iss && !tgt then 1 else 0)
    comparison := acc.comparison + (if isComp then 1 else 0)
    clause := acc.clause + (if isClause then 1 else 0)
    notice := acc.notice + (if r.source == .notice then 1 else 0)
    compBefore := acc.compBefore + (if isComp && r.route == .before then 1 else 0)
    compAfter := acc.compAfter + (if isComp && r.route == .after then 1 else 0)
    compThrough := acc.compThrough + (if isComp && r.route == .through then 1 else 0)
    compFromDay := acc.compFromDay + (if isComp && r.route == .fromDay then 1 else 0)
    clauseGazette := acc.clauseGazette + (if isClause && r.route == .gazette then 1 else 0)
    clausePublication := acc.clausePublication + (if isClause && r.route == .publication then 1 else 0)
    clauseDeemed := acc.clauseDeemed + (if isClause && r.route == .deemed then 1 else 0)
    clauseEarlier := acc.clauseEarlier + (if isClause && r.route == .earlier then 1 else 0)
    clauseExtended := acc.clauseExtended + (if isClause && r.route == .extended then 1 else 0)
    clausePortMidnight := acc.clausePortMidnight + (if isClause && r.route == .portMidnight then 1 else 0)
    clausePortEnd := acc.clausePortEnd + (if isClause && r.route == .portEnd then 1 else 0)
    clauseOther := acc.clauseOther + (if isClause && !isKnownClause then 1 else 0) }

private def stepPart (ft fbt : StrTree) (st : Nat × List Nat × StrTree × Bool) (c : String) :
    Nat × List Nat × StrTree × Bool :=
  let (nf, ks, tr, nd) := st
  let k := enc c
  let hasF := ft.containsKey k
  let nf' := if hasF then nf else nf + 1
  if hasF || fbt.containsKey k then (nf', ks, tr, nd)
  else (nf', k :: ks, tr.insertKey k, nd && !tr.containsKey k)

private def buildMatrix (keys : List Nat)
    (hasTP hasR datedHdr absentHdr : StrTree) : CoverageMatrix :=
  keys.foldl (fun acc k =>
    let tp := hasTP.containsKey k
    let ru := hasR.containsKey k
    let d := datedHdr.containsKey k
    let a := absentHdr.containsKey k
    if tp && ru then { acc with both := acc.both + 1 }
    else if tp then { acc with temporalOnly := acc.temporalOnly + 1 }
    else if ru then { acc with ruleOnly := acc.ruleOnly + 1 }
    else
      { acc with
        neither := acc.neither + 1
        neitherDatedHeader := acc.neitherDatedHeader + (if d then 1 else 0)
        neitherAbsentHeader := acc.neitherAbsentHeader + (if a then 1 else 0)
        neitherMissingHeader := acc.neitherMissingHeader + (if !d && !a then 1 else 0) })
    ⟨0, 0, 0, 0, 0, 0, 0⟩

/-- Single-pass `O(N log M)` ledger computation using `Nat`-encoded `StrTree`
indexes, adjacent run deduplication on `FineData`, and run-length lookup
memoization on `TemporalPeriodsData`. -/
def computeSummary : Summary :=
  let ft := fineTree
  let fbt := flagship3BTree
  let inEff := inEffectOrdinances
  let inEffTree := StrTree.ofList inEff
  let (noFineCnt, t3dKeys, t3dTree, t3dNodup) :=
    inEff.foldl (stepPart ft fbt) (0, [], StrTree.leaf, true)
  let fbWith := flagship3BChapters.foldl (fun n c => n + (if ft.contains c then 1 else 0)) 0
  let fbWithout := flagship3BChapters.length - fbWith
  let fbInEff := flagship3BChapters.all inEffTree.contains
  let fbNodup := StrTree.allDistinct flagship3BChapters
  let part : PartitionCounts :=
    ⟨inEff.length, noFineCnt, flagship3BChapters.length, fbWith, fbWithout,
     t3dKeys.length, t3dNodup, fbNodup, fbInEff⟩
  -- Run-length memoization avoids repeating identical tree lookups inside chapter runs.
  let (tpCounts, tpTree, _, _) :=
    HKLaw.TemporalPeriods.Snapshot.rows.foldl (fun (acc, seen, prevChap, prevHit) r =>
      let (hit, seen') :=
        if r.chapter == prevChap then (prevHit, seen)
        else
          let k := enc r.chapter
          if t3dTree.containsKey k then (true, seen.insertKey k) else (false, seen)
      let acc' := if hit then stepTemporal acc r else acc
      (acc', seen', r.chapter, hit)) (emptyTemporal, StrTree.leaf, "", false)
  let tpFinal := { tpCounts with distinctChapters := tpTree.size }
  let (hdrCounts, datedTree, absentTree) :=
    HKLaw.AppointedDays.Snapshot.headers.foldl (fun (acc, dT, aT) h =>
      let k := enc h.chapter
      if t3dTree.containsKey k then
        let dT' := if h.date.isSome then dT.insertKey k else dT
        let aT' := if h.style == .absent then aT.insertKey k else aT
        (stepHeader acc h, dT', aT')
      else (acc, dT, aT)) (emptyHeaders, StrTree.leaf, StrTree.leaf)
  let hdrFinal := { hdrCounts with missing := t3dKeys.length - hdrCounts.total }
  let (ruleCounts, compTree, clauseTree, anyRuleTree) :=
    HKLaw.AppointedDays.Snapshot.rules.foldl (fun (acc, cT, lT, aT) r =>
      let ik := enc r.issuer
      let tk := enc r.target.chapter
      let iss := t3dTree.containsKey ik
      let tgt := if r.issuer == r.target.chapter then iss else t3dTree.containsKey tk
      if !(iss || tgt) then (acc, cT, lT, aT) else
      let acc' := stepRule iss tgt acc r
      let ck := if tgt then tk else ik
      let cT' := if r.source == .comparison then cT.insertKey ck else cT
      let lT' := if r.source == .clause then lT.insertKey ck else lT
      (acc', cT', lT', aT.insertKey ck)) (emptyRules, StrTree.leaf, StrTree.leaf, StrTree.leaf)
  let ruleFinal :=
    { ruleCounts with
      compChapters := compTree.size
      clauseChapters := clauseTree.size
      anyRuleChapters := anyRuleTree.size }
  let compM := buildMatrix t3dKeys tpTree compTree datedTree absentTree
  let allM := buildMatrix t3dKeys tpTree anyRuleTree datedTree absentTree
  ⟨part, tpFinal, hdrFinal, ruleFinal, compM, allM⟩

/-- Verified expected summary matching the compiled snapshots. -/
def expectedSummary : Summary :=
  { partition := ⟨723, 347, 30, 24, 6, 341, true, true, true⟩
    temporal :=
      { rows := 143, distinctChapters := 58
        enDay := 70, enWeek := 1, enMonth := 64, enBusiness := 0
        enWorking := 8, enWorkDay := 0, enOfficeDay := 0
        tcDay := 70, tcWeek := 1, tcMonth := 64, tcBusiness := 0
        tcWorking := 0, tcWorkDay := 8, tcOfficeDay := 0
        enAfter := 126, enFromDay := 17, enInclusive := 0
        tcAfter := 127, tcFromDay := 16, tcInclusive := 0
        originAfterAfter := 125, originFromFrom := 15
        originFromAfter := 2, originAfterFrom := 1, originMismatch := 3
        profileOrdinary := 135, profileUnresolved := 0
        profileWeather := 2, profileSaturday := 0, profileWeatherSaturday := 6
        routeAfter := 123, routeStartReview := 16, routeOrdinal := 0, routeReview := 4 }
    headers :=
      { total := 330, missing := 11, ordinanceLaw := 330, subsidiaryLaw := 0
        bare := 256, citation := 73, mixed := 0, star := 0, absent := 1, unpaired := 0
        dated := 329 }
    rules :=
      { issuerIn3D := 98, targetIn3D := 98, selfTargeted := 98
        externalIssuer := 0, outboundFrom3D := 0
        comparison := 75, clause := 23, notice := 0
        compChapters := 47, clauseChapters := 12, anyRuleChapters := 57
        compBefore := 49, compAfter := 10, compThrough := 0, compFromDay := 16
        clauseGazette := 8, clausePublication := 5, clauseDeemed := 4
        clauseEarlier := 3, clauseExtended := 1, clausePortMidnight := 1
        clausePortEnd := 1, clauseOther := 0 }
    compMatrix :=
      { both := 16, temporalOnly := 42, ruleOnly := 31, neither := 252
        neitherDatedHeader := 241, neitherAbsentHeader := 0, neitherMissingHeader := 11 }
    allRuleMatrix :=
      { both := 18, temporalOnly := 40, ruleOnly := 39, neither := 244
        neitherDatedHeader := 233, neitherAbsentHeader := 0, neitherMissingHeader := 11 } }

/-! ## Global verified theorems -/

theorem summary_verified : computeSummary = expectedSummary := by
  decide +kernel

theorem flagship3B_nodup_and_inEffect :
    flagship3BChapters.length = 30 ∧
    flagship3BChapters.Nodup ∧
    flagship3BChapters.all (fun c => inEffectOrdinances.contains c) = true := by
  have hlen : flagship3BChapters.length = 30 := by decide +kernel
  have hnodup : StrTree.allDistinct flagship3BChapters = true := by
    have h1 : computeSummary.partition.flagshipAllDistinct = StrTree.allDistinct flagship3BChapters := by
      simp only [computeSummary]
    rw [← h1, summary_verified]; rfl
  have hin : flagship3BChapters.all (StrTree.ofList inEffectOrdinances).contains = true := by
    have h1 : computeSummary.partition.flagshipAllInEffect =
        flagship3BChapters.all (StrTree.ofList inEffectOrdinances).contains := by
      simp only [computeSummary]
    rw [← h1, summary_verified]; rfl
  refine ⟨hlen, StrTree.allDistinct_sound hnodup, ?_⟩
  have hfun : (StrTree.ofList inEffectOrdinances).contains = fun c => inEffectOrdinances.contains c :=
    funext (StrTree.ofList_contains_eq_list_contains inEffectOrdinances)
  rw [hfun] at hin
  exact hin

theorem tier3D_partition_counts :
    computeSummary.partition = ⟨723, 347, 30, 24, 6, 341, true, true, true⟩ ∧
    tier3DChapters.length = 341 := by
  refine ⟨by rw [summary_verified]; rfl, ?_⟩
  have hfold : ∀ (xs : List String) (st : Nat × List Nat × StrTree × Bool),
      (xs.foldl (stepPart fineTree flagship3BTree) st).2.1.length =
      st.2.1.length + (xs.filter fun c => !flagship3BTree.containsKey (enc c) && !fineTree.containsKey (enc c)).length := by
    intro xs
    induction xs with
    | nil => intro st; simp
    | cons x xs ih =>
      intro ⟨nf, ks, tr, nd⟩
      simp only [List.foldl_cons, List.filter_cons, stepPart]
      cases hf : fineTree.containsKey (enc x) <;> cases hfb : flagship3BTree.containsKey (enc x)
      · simp only [Bool.or_false, Bool.false_eq_true, ↓reduceIte, Bool.not_false,
          Bool.and_true, List.length_cons, ih]
        omega
      · simp only [Bool.or_true, ↓reduceIte, Bool.not_true, Bool.false_and,
          Bool.false_eq_true, ih]
      · simp only [Bool.or_false, ↓reduceIte, Bool.not_true, Bool.and_false,
          Bool.false_eq_true, ih]
      · simp only [Bool.or_true, ↓reduceIte, Bool.not_true, Bool.false_and,
          Bool.false_eq_true, ih]
  have h1 : computeSummary.partition.tier3DTotal =
      (inEffectOrdinances.foldl (stepPart fineTree flagship3BTree) (0, [], StrTree.leaf, true)).2.1.length := by
    simp only [computeSummary]
  have hlen : (inEffectOrdinances.foldl (stepPart fineTree flagship3BTree)
      (0, [], StrTree.leaf, true)).2.1.length = 341 := by
    rw [← h1, summary_verified]; rfl
  rw [hfold] at hlen
  simpa [tier3DChapters, StrTree.contains] using hlen

theorem tier3D_disjoint_from_flagship_and_fines (c : String) (h : c ∈ tier3DChapters) :
    c ∉ flagship3BChapters ∧ hasFine c = false := by
  rw [tier3DChapters_eq_filter, List.mem_filter] at h
  rcases h with ⟨_, hcond⟩
  simp only [Bool.and_eq_true, Bool.not_eq_true'] at hcond
  refine ⟨?_, hcond.2⟩
  intro hm
  have hc : flagship3BChapters.contains c = true := List.contains_iff_mem.mpr hm
  rw [hcond.1] at hc
  cases hc

theorem temporal_3d_totals :
    computeSummary.temporal.rows = 143 ∧
    computeSummary.temporal.distinctChapters = 58 := by
  rw [summary_verified]; exact ⟨rfl, rfl⟩

theorem temporal_3d_unit_split :
    let t := computeSummary.temporal
    t.enDay = 70 ∧ t.enWeek = 1 ∧ t.enMonth = 64 ∧ t.enBusiness = 0 ∧
    t.enWorking = 8 ∧ t.enWorkDay = 0 ∧ t.enOfficeDay = 0 ∧
    t.tcDay = 70 ∧ t.tcWeek = 1 ∧ t.tcMonth = 64 ∧ t.tcBusiness = 0 ∧
    t.tcWorking = 0 ∧ t.tcWorkDay = 8 ∧ t.tcOfficeDay = 0 ∧
    t.enDay + t.enWeek + t.enMonth + t.enBusiness + t.enWorking + t.enWorkDay + t.enOfficeDay = t.rows ∧
    t.tcDay + t.tcWeek + t.tcMonth + t.tcBusiness + t.tcWorking + t.tcWorkDay + t.tcOfficeDay = t.rows := by
  rw [summary_verified]; decide

theorem temporal_3d_origin_split :
    let t := computeSummary.temporal
    t.enAfter = 126 ∧ t.enFromDay = 17 ∧ t.enInclusive = 0 ∧
    t.tcAfter = 127 ∧ t.tcFromDay = 16 ∧ t.tcInclusive = 0 ∧
    t.originAfterAfter = 125 ∧ t.originFromFrom = 15 ∧
    t.originFromAfter = 2 ∧ t.originAfterFrom = 1 ∧ t.originMismatch = 3 ∧
    t.enAfter + t.enFromDay + t.enInclusive = t.rows ∧
    t.tcAfter + t.tcFromDay + t.tcInclusive = t.rows := by
  rw [summary_verified]; decide

theorem temporal_3d_profile_and_route_split :
    let t := computeSummary.temporal
    t.profileOrdinary = 135 ∧ t.profileUnresolved = 0 ∧
    t.profileWeather = 2 ∧ t.profileSaturday = 0 ∧ t.profileWeatherSaturday = 6 ∧
    t.routeAfter = 123 ∧ t.routeStartReview = 16 ∧ t.routeOrdinal = 0 ∧ t.routeReview = 4 ∧
    t.profileOrdinary + t.profileUnresolved + t.profileWeather + t.profileSaturday +
      t.profileWeatherSaturday = t.rows ∧
    t.routeAfter + t.routeStartReview + t.routeOrdinal + t.routeReview = t.rows := by
  rw [summary_verified]; decide

theorem temporal_3d_all_rows_valid :
    (HKLaw.TemporalPeriods.Snapshot.rows.filter fun r => tier3DTree.contains r.chapter).all
      HKLaw.TemporalPeriods.Row.valid = true := by
  apply List.all_eq_true.mpr
  intro r hr
  rw [List.mem_filter] at hr
  exact List.all_eq_true.mp HKLaw.TemporalPeriods.Snapshot.checked r hr.1

theorem appointed_3d_header_counts :
    let h := computeSummary.headers
    h.total = 330 ∧ h.missing = 11 ∧ h.total + h.missing = 341 ∧
    h.ordinanceLaw = 330 ∧ h.subsidiaryLaw = 0 ∧
    h.bare = 256 ∧ h.citation = 73 ∧ h.mixed = 0 ∧ h.star = 0 ∧
    h.absent = 1 ∧ h.unpaired = 0 ∧ h.dated = 329 ∧
    h.bare + h.citation + h.mixed + h.star + h.absent + h.unpaired = h.total := by
  rw [summary_verified]; decide

theorem appointed_3d_rule_source_and_target_counts :
    let r := computeSummary.rules
    r.issuerIn3D = 98 ∧ r.targetIn3D = 98 ∧
    r.selfTargeted = 98 ∧ r.externalIssuer = 0 ∧ r.outboundFrom3D = 0 ∧
    r.comparison = 75 ∧ r.clause = 23 ∧ r.notice = 0 ∧
    r.compChapters = 47 ∧ r.clauseChapters = 12 ∧ r.anyRuleChapters = 57 ∧
    r.comparison + r.clause + r.notice = r.targetIn3D := by
  rw [summary_verified]; decide

theorem appointed_3d_route_splits :
    let r := computeSummary.rules
    r.compBefore = 49 ∧ r.compAfter = 10 ∧ r.compThrough = 0 ∧ r.compFromDay = 16 ∧
    r.compBefore + r.compAfter + r.compThrough + r.compFromDay = r.comparison ∧
    r.clauseGazette = 8 ∧ r.clausePublication = 5 ∧ r.clauseDeemed = 4 ∧
    r.clauseEarlier = 3 ∧ r.clauseExtended = 1 ∧ r.clausePortMidnight = 1 ∧
    r.clausePortEnd = 1 ∧ r.clauseOther = 0 ∧
    r.clauseGazette + r.clausePublication + r.clauseDeemed + r.clauseEarlier +
      r.clauseExtended + r.clausePortMidnight + r.clausePortEnd + r.clauseOther = r.clause := by
  rw [summary_verified]; decide

theorem tier3d_coverage_matrix_comparison :
    let m := computeSummary.compMatrix
    m.both = 16 ∧ m.temporalOnly = 42 ∧ m.ruleOnly = 31 ∧ m.neither = 252 ∧
    m.neitherDatedHeader = 241 ∧ m.neitherAbsentHeader = 0 ∧ m.neitherMissingHeader = 11 ∧
    m.both + m.temporalOnly + m.ruleOnly + m.neither = 341 ∧
    m.neitherDatedHeader + m.neitherAbsentHeader + m.neitherMissingHeader = m.neither := by
  rw [summary_verified]; decide

theorem tier3d_coverage_matrix_all_rules :
    let m := computeSummary.allRuleMatrix
    m.both = 18 ∧ m.temporalOnly = 40 ∧ m.ruleOnly = 39 ∧ m.neither = 244 ∧
    m.neitherDatedHeader = 233 ∧ m.neitherAbsentHeader = 0 ∧ m.neitherMissingHeader = 11 ∧
    m.both + m.temporalOnly + m.ruleOnly + m.neither = 341 ∧
    m.neitherDatedHeader + m.neitherAbsentHeader + m.neitherMissingHeader = m.neither := by
  rw [summary_verified]; decide


theorem tier3D_shared_classifier_controls :
    tier3DChaptersAscii = HKLaw.OrdinanceTierClassification.tier3DChaptersSorted ∧
    classifyChapter "128" = .t3CFineSnapshotOrdinance ∧
    classifyChapter "511" = .t3DNoFineSnapshotOrdinance ∧
    classifyChapter "132" = .t3DNoFineSnapshotOrdinance ∧
    classifyChapter "UNLISTED_CHAPTER" = .unlisted := by
  have hb := HKLaw.OrdinanceTierClassification.boundary_chapter_controls
  exact ⟨HKLaw.OrdinanceTierLists.ascii_ordinance_lists_eq_shared.2,
         hb.1, hb.2.1, hb.2.2.1, hb.2.2.2.2.2.2.2.2⟩

end HKLaw.Tier3DCivilOrdTemporalAppointedLedger
