import HKLaw.FineData
import HKLaw.RegistryData

/-!
# Full-catalogue HKeL tier classification · 全目錄香港法例分層與附表 8 快照分類

Shared balanced-tree chapter classification across all `100` parts (`3,174`
editions) of `HKLaw.Registry.Snapshot.parts` and all `73` blocks (`778` distinct
chapters) of `HKLaw.Fines.Snapshot.blocks` for the 7 December 2026 Hong Kong
e-Legislation release (`a06088fd2679d2bf48262ac6`).

* Source portal: Department of Justice, Hong Kong e-Legislation (`https://www.elegislation.gov.hk/`)
  via DATA.GOV.HK. Source intellectual property rights remain with the HKSAR Government
  and relevant organisations.
* Zero verbatim statutory quotations are reproduced in this module.

## Classification semantics and extraction boundaries

1. **Snapshot-presence labels for `3C`, `3D`, and `3E`**:
   - `.t3CFineSnapshotOrdinance` (`352` ordinances) and `.t3DNoFineSnapshotOrdinance`
     (`341` ordinances) partition the `693` non-flagship `.inEffect` `.ordinance`
     editions strictly by whether the chapter has at least one extracted row in
     `HKLaw.Fines.Snapshot` (`Cap. 221` ss. 113B(1)–(2) and Schedule 8 `level 1–6`
     mentions in unique operational main-body sections).
   - Presence in `3C` includes rulemaking `.prescription` cues (for example, `Cap. 128`
     contributes a `.prescription` row to `HKLaw.Fines.Snapshot` without an appointment
     row in `HKLaw.AppointmentsData`).
   - Absence from `HKLaw.Fines.Snapshot` (`3D` or `3E` non-fine) never implies an
     enactment is civil-only or penalty-free: `3D` includes `Cap. 511` (`11` withheld
     repetition pairs in `results/fines.json`), `Cap. 132` (direct monetary penalties
     outside Schedule 8 level wording), and `64` fine-bearing `3E` subsidiary chapters
     (`366` Schedule 8 rows) made under `3D` parent ordinances.
2. **Full-catalogue lookup with explicit `.unlisted` result**:
   - `classifyChapter` looks up any chapter string across the full `3,174`-edition
     `HKLaw.RegistryData` catalogue (split across two balanced shortlex-ordered
     half-catalogue trees `part001..part050` through `"354A"` and `part051..part100`
     from `"354B"` onward), returning `.unlisted` only when a chapter string is absent
     from `HKLaw.RegistryData` (never conflating unlisted chapters with `.t3GCeased`;
     e.g., `classifyChapter "128" = .t3CFineSnapshotOrdinance`).
-/

namespace HKLaw.OrdinanceTierClassification

open HKLaw.Current
open HKLaw.Fines
open HKLaw.Fines.Snapshot
open HKLaw.Registry
open HKLaw.Registry.Snapshot

set_option maxRecDepth 8192
set_option maxHeartbeats 16000000

/-! ## 1. Pure balanced `StrTree` with `Ord.compare` soundness and completeness bridge -/

inductive StrTree where
  | empty
  | node (key : String) (left right : StrTree)
  deriving Repr, DecidableEq

def StrTree.force : StrTree → Bool
  | .empty => true
  | .node _ l r => l.force && r.force

def StrTree.contains (s : String) : StrTree → Bool
  | .empty => false
  | .node k l r =>
    match compare s k with
    | .eq => true
    | .lt => l.contains s
    | .gt => r.contains s

def StrTree.toList : StrTree → List String
  | .empty => []
  | .node k l r => l.toList ++ k :: r.toList

def StrTree.bounded (lo hi : Option String) : StrTree → Bool
  | .empty => true
  | .node k l r =>
    (match lo with | none => true | some a => compare a k == .lt) &&
    (match hi with | none => true | some b => compare k b == .lt) &&
    l.bounded lo (some k) &&
    r.bounded (some k) hi

private def buildBalancedAux : Nat → List String → Nat → StrTree × List String
  | 0, xs, _ => (.empty, xs)
  | _, xs, 0 => (.empty, xs)
  | fuel + 1, xs, n =>
    let leftN := n / 2
    match buildBalancedAux fuel xs leftN with
    | (l, []) => (l, [])
    | (l, k :: rest') =>
      match buildBalancedAux fuel rest' (n - leftN - 1) with
      | (r, rest'') => (.node k l r, rest'')

def StrTree.fromSorted (xs : List String) : StrTree :=
  match buildBalancedAux (xs.length + 1) xs xs.length with
  | (t, _) => t

def dedupAdj : List String → List String
  | [] => []
  | [x] => [x]
  | x :: y :: rest => if x == y then dedupAdj (y :: rest) else x :: dedupAdj (y :: rest)

def isStrictlySorted : List String → Bool
  | [] => true
  | [_] => true
  | x :: y :: rest => (compare x y == .lt) && isStrictlySorted (y :: rest)

private def mergeStrAux : Nat → List String → List String → List String
  | 0, xs, ys => xs ++ ys
  | _, [], ys => ys
  | _, xs, [] => xs
  | fuel + 1, x :: xs, y :: ys =>
    match compare x y with
    | .gt => y :: mergeStrAux fuel (x :: xs) ys
    | _   => x :: mergeStrAux fuel xs (y :: ys)

private def splitHalfAux : List String → List String → List String → List String × List String
  | [], acc1, acc2 => (acc1, acc2)
  | [x], acc1, acc2 => (x :: acc1, acc2)
  | x :: y :: rest, acc1, acc2 => splitHalfAux rest (x :: acc1) (y :: acc2)

private def sortStrAux : Nat → List String → List String
  | 0, xs => xs
  | _, [] => []
  | _, [x] => [x]
  | fuel + 1, xs =>
    match splitHalfAux xs [] [] with
    | (l, r) => mergeStrAux xs.length (sortStrAux fuel l) (sortStrAux fuel r)

def sortStr (xs : List String) : List String :=
  sortStrAux 13 xs

private def sortedDiffAux : Nat → List String → List String → List String
  | 0, xs, _ => xs
  | _, [], _ => []
  | _, xs, [] => xs
  | fuel + 1, x :: xs, y :: ys =>
    match compare x y with
    | .lt => x :: sortedDiffAux fuel xs (y :: ys)
    | .eq => sortedDiffAux fuel xs ys
    | .gt => sortedDiffAux fuel (x :: xs) ys

def sortedDiff (xs ys : List String) : List String :=
  sortedDiffAux (xs.length + ys.length) xs ys

private def sortedInterAux : Nat → List String → List String → List String
  | 0, _, _ => []
  | _, [], _ => []
  | _, _, [] => []
  | fuel + 1, x :: xs, y :: ys =>
    match compare x y with
    | .lt => sortedInterAux fuel xs (y :: ys)
    | .eq => x :: sortedInterAux fuel xs ys
    | .gt => sortedInterAux fuel (x :: xs) ys

def sortedInter (xs ys : List String) : List String :=
  sortedInterAux (xs.length + ys.length) xs ys

private theorem bounded_mem {t : StrTree} {lo hi : Option String} {s : String}
    (hb : t.bounded lo hi = true) (hm : s ∈ t.toList) :
    (∀ a, lo = some a → compare a s = .lt) ∧
    (∀ b, hi = some b → compare s b = .lt) := by
  induction t generalizing lo hi with
  | empty => simp [StrTree.toList] at hm
  | node k l r ihl ihr =>
    simp only [StrTree.bounded, Bool.and_eq_true] at hb
    obtain ⟨⟨⟨hlo, hhi⟩, hbl⟩, hbr⟩ := hb
    simp only [StrTree.toList, List.mem_append, List.mem_cons] at hm
    rcases hm with hl | rfl | hr
    · obtain ⟨h1, h2⟩ := ihl hbl hl
      refine ⟨h1, ?_⟩
      intro b hbi
      have hsk : compare s k = .lt := h2 k rfl
      have hkb : compare k b = .lt := by simpa [hbi] using hhi
      exact Std.TransCmp.lt_trans hsk hkb
    · constructor
      · intro a hai; simpa [hai] using hlo
      · intro b hbi; simpa [hbi] using hhi
    · obtain ⟨h1, h2⟩ := ihr hbr hr
      refine ⟨?_, h2⟩
      intro a hai
      have hak : compare a k = .lt := by simpa [hai] using hlo
      have hks : compare k s = .lt := h1 k rfl
      exact Std.TransCmp.lt_trans hak hks

theorem StrTree.contains_sound {t : StrTree} {s : String}
    (h : t.contains s = true) : s ∈ t.toList := by
  induction t with
  | empty => simp [StrTree.contains] at h
  | node k l r ihl ihr =>
    unfold StrTree.contains at h
    split at h
    · rename_i heq
      have hsk : s = k := Std.LawfulEqCmp.eq_of_compare heq
      simp [StrTree.toList, hsk]
    · simp [StrTree.toList, ihl h]
    · simp [StrTree.toList, ihr h]

theorem StrTree.contains_iff_mem_of_bounded {t : StrTree} {lo hi : Option String} {s : String}
    (hb : t.bounded lo hi = true)
    (hlo : ∀ a, lo = some a → compare a s = .lt)
    (hhi : ∀ b, hi = some b → compare s b = .lt) :
    t.contains s = true ↔ s ∈ t.toList := by
  refine ⟨StrTree.contains_sound, ?_⟩
  intro hm
  induction t generalizing lo hi with
  | empty => simp [StrTree.toList] at hm
  | node k l r ihl ihr =>
    simp only [StrTree.bounded, Bool.and_eq_true] at hb
    obtain ⟨⟨⟨_, _⟩, hbl⟩, hbr⟩ := hb
    simp only [StrTree.toList, List.mem_append, List.mem_cons] at hm
    unfold StrTree.contains
    rcases hm with hl | rfl | hr
    · obtain ⟨_, hsk⟩ := bounded_mem hbl hl
      have hlt : compare s k = .lt := hsk k rfl
      rw [hlt]
      exact ihl hbl hlo (fun b hb' => by cases hb'; exact hlt) hl
    · rw [Std.ReflCmp.compare_self (cmp := compare)]
    · obtain ⟨hks, _⟩ := bounded_mem hbr hr
      have hlt : compare k s = .lt := hks k rfl
      have hgt : compare s k = .gt := by
        rw [Std.OrientedCmp.gt_iff_lt]; exact hlt
      rw [hgt]
      exact ihr hbr (fun a ha' => by cases ha'; exact hlt) hhi hr

theorem StrTree.contains_iff_mem_top {t : StrTree} (hb : t.bounded none none = true) (s : String) :
    t.contains s = true ↔ s ∈ t.toList :=
  StrTree.contains_iff_mem_of_bounded hb (by simp) (by simp)

/-! ## 2. Canonical HKeL shortlex chapter comparator -/

private def isDigitChar (c : Char) : Bool :=
  '0' ≤ c && c ≤ '9'

private def spanDigitsAux (acc : Nat) (nDigits : Nat) : List Char → Nat × Nat × List Char
  | [] => (nDigits, acc, [])
  | c :: cs =>
    if isDigitChar c then
      spanDigitsAux (acc * 10 + (c.toNat - '0'.toNat)) (nDigits + 1) cs
    else
      (nDigits, acc, c :: cs)

private def cmpLex (c1 : Ordering) (c2 : Unit → Ordering) : Ordering :=
  match c1 with
  | .eq => c2 ()
  | o => o

def cmpHkelChapter (a b : String) : Ordering :=
  let parseKey (s : String) : Nat × Nat × Nat × Nat × List Char :=
    match s.toList with
    | 'A' :: rest =>
      match spanDigitsAux 0 0 rest with
      | (nd, num, suf) => (if nd > 0 then 1 else 2, num, nd, suf.length, suf)
    | cs =>
      match spanDigitsAux 0 0 cs with
      | (nd, num, suf) => (if nd > 0 then 0 else 2, num, nd, suf.length, suf)
  match parseKey a, parseKey b with
  | (t1, n1, d1, l1, s1), (t2, n2, d2, l2, s2) =>
    cmpLex (compare t1 t2) fun () =>
    cmpLex (compare n1 n2) fun () =>
    cmpLex (compare d1 d2) fun () =>
    cmpLex (compare l1 l2) fun () =>
    cmpLex (compare s1 s2) fun () =>
    compare a b

/-! ## 3. Canonical full-catalogue tier classification (`3,174` editions + `.unlisted`) -/

def flagship3BChapters : List String :=
  ["112", "115", "117", "123", "155", "200", "210", "219", "221", "227",
   "228", "282", "32", "344", "347", "362", "374", "41", "455", "485",
   "486", "514", "528", "57", "571", "59", "608", "615", "619", "622"]

def flagship3BTree : StrTree :=
  StrTree.fromSorted flagship3BChapters

def fineChapterList : List String :=
  dedupAdj (Fines.Snapshot.blocks.flatMap (fun b => b.rows.map (·.chapter)))

def fineChapterTree : StrTree :=
  StrTree.fromSorted fineChapterList

private def collectInEffectOrdParts : List Part → List String → List String
  | [], acc => acc
  | p :: ps, acc =>
    let acc' := p.rows.foldl (fun xs e =>
      match e.status, e.kind with
      | .inEffect, .ordinance => e.chapter :: xs
      | _, _ => xs) acc
    collectInEffectOrdParts ps acc'

def inEffectOrdChaptersSorted : List String :=
  sortStr (collectInEffectOrdParts Registry.Snapshot.parts [])

def nonFlagshipOrdChaptersSorted : List String :=
  sortedDiff inEffectOrdChaptersSorted flagship3BChapters

def tier3CChaptersSorted : List String :=
  sortedInter nonFlagshipOrdChaptersSorted fineChapterList

def tier3CTree : StrTree :=
  StrTree.fromSorted tier3CChaptersSorted

def tier3DChaptersSorted : List String :=
  sortedDiff nonFlagshipOrdChaptersSorted fineChapterList

def tier3DTree : StrTree :=
  StrTree.fromSorted tier3DChaptersSorted

inductive CatalogueTier where
  | t3AInstrument
  | t3BFlagshipOrdinance
  | t3CFineSnapshotOrdinance
  | t3DNoFineSnapshotOrdinance
  | t3EFineSnapshotSubsidiary
  | t3ENoFineSnapshotSubsidiary
  | t3FNotYet
  | t3GCeased
  | otherCategory
  | unlisted
  deriving Repr, DecidableEq, BEq

def classifyEditionWith (flagTree fineTree : StrTree) (e : Edition) : CatalogueTier :=
  match e.status with
  | .inEffect =>
    match e.kind with
    | .instrument => .t3AInstrument
    | .ordinance =>
      if flagTree.contains e.chapter then .t3BFlagshipOrdinance
      else if fineTree.contains e.chapter then .t3CFineSnapshotOrdinance
      else .t3DNoFineSnapshotOrdinance
    | .subsidiary =>
      if fineTree.contains e.chapter then .t3EFineSnapshotSubsidiary
      else .t3ENoFineSnapshotSubsidiary
  | .notYet => .t3FNotYet
  | .ceased => .t3GCeased
  | .other _ => .otherCategory

def classifyEdition (e : Edition) : CatalogueTier :=
  if flagship3BTree.force && fineChapterTree.force then
    classifyEditionWith flagship3BTree fineChapterTree e
  else
    .unlisted

inductive TierMapTree where
  | empty
  | node (key : String) (val : CatalogueTier) (left right : TierMapTree)
  deriving Repr, DecidableEq

def TierMapTree.force : TierMapTree → Bool
  | .empty => true
  | .node _ _ l r => l.force && r.force

def TierMapTree.lookup (s : String) : TierMapTree → CatalogueTier
  | .empty => .unlisted
  | .node k v l r =>
    match cmpHkelChapter s k with
    | .eq => v
    | .lt => l.lookup s
    | .gt => r.lookup s

def TierMapTree.bounded (lo hi : Option String) : TierMapTree → Bool
  | .empty => true
  | .node k _ l r =>
    (match lo with | none => true | some a => cmpHkelChapter a k == .lt) &&
    (match hi with | none => true | some b => cmpHkelChapter k b == .lt) &&
    l.bounded lo (some k) &&
    r.bounded (some k) hi

private def buildMapAux : Nat → List (String × CatalogueTier) → Nat →
    TierMapTree × List (String × CatalogueTier)
  | 0, xs, _ => (.empty, xs)
  | _, xs, 0 => (.empty, xs)
  | fuel + 1, xs, n =>
    let leftN := n / 2
    match buildMapAux fuel xs leftN with
    | (l, []) => (l, [])
    | (l, (k, v) :: rest') =>
      match buildMapAux fuel rest' (n - leftN - 1) with
      | (r, rest'') => (.node k v l r, rest'')

private def collectRowsRev (flagTree fineTree : StrTree) :
    List Edition → Nat → List (String × CatalogueTier) → Nat × List (String × CatalogueTier)
  | [], n, acc => (n, acc)
  | e :: es, n, acc =>
    collectRowsRev flagTree fineTree es (n + 1)
      ((e.chapter, classifyEditionWith flagTree fineTree e) :: acc)

private def collectPartsRev (flagTree fineTree : StrTree) :
    List Part → Nat → List (String × CatalogueTier) → Nat × List (String × CatalogueTier)
  | [], n, acc => (n, acc.reverse)
  | p :: ps, n, acc =>
    match collectRowsRev flagTree fineTree p.rows n acc with
    | (n', acc') => collectPartsRev flagTree fineTree ps n' acc'

private def buildSliceMap (ps : List Part) : TierMapTree :=
  let flagT := flagship3BTree
  let fineT := fineChapterTree
  if flagT.force && fineT.force then
    match collectPartsRev flagT fineT ps 0 [] with
    | (len, pairs) =>
      match buildMapAux (len + 1) pairs len with
      | (t, _) => t
  else
    .empty

def tierMapHalf1 : TierMapTree :=
  buildSliceMap (Registry.Snapshot.parts.take 50)

def tierMapHalf2 : TierMapTree :=
  buildSliceMap (Registry.Snapshot.parts.drop 50)

/-- Public `O(log 1600)` full-catalogue chapter classifier returning `.unlisted` outside `RegistryData`. -/
def classifyChapter (ch : String) : CatalogueTier :=
  match tierMapHalf1.lookup ch with
  | .unlisted => tierMapHalf2.lookup ch
  | t => t

/-! ## 4. Two-half kernel verification (`<= 50` parts per `decide +kernel`) -/

structure CountAcc where
  catLen : Nat
  t3ALen : Nat
  t3BLen : Nat
  t3CLen : Nat
  t3DLen : Nat
  t3EFineLen : Nat
  t3ENonFineLen : Nat
  t3FLen : Nat
  t3GLen : Nat
  otherLen : Nat
  deriving Repr, DecidableEq

private def stepCount (c : CountAcc) (t : CatalogueTier) : CountAcc :=
  match c with
  | ⟨n, a, b, cc, d, ef, en, f, g, oth⟩ =>
    match t with
    | .t3AInstrument => ⟨n + 1, a + 1, b, cc, d, ef, en, f, g, oth⟩
    | .t3BFlagshipOrdinance => ⟨n + 1, a, b + 1, cc, d, ef, en, f, g, oth⟩
    | .t3CFineSnapshotOrdinance => ⟨n + 1, a, b, cc + 1, d, ef, en, f, g, oth⟩
    | .t3DNoFineSnapshotOrdinance => ⟨n + 1, a, b, cc, d + 1, ef, en, f, g, oth⟩
    | .t3EFineSnapshotSubsidiary => ⟨n + 1, a, b, cc, d, ef + 1, en, f, g, oth⟩
    | .t3ENoFineSnapshotSubsidiary => ⟨n + 1, a, b, cc, d, ef, en + 1, f, g, oth⟩
    | .t3FNotYet => ⟨n + 1, a, b, cc, d, ef, en, f + 1, g, oth⟩
    | .t3GCeased => ⟨n + 1, a, b, cc, d, ef, en, f, g + 1, oth⟩
    | .otherCategory | .unlisted => ⟨n + 1, a, b, cc, d, ef, en, f, g, oth + 1⟩

def addCounts (x y : CountAcc) : CountAcc :=
  match x, y with
  | ⟨n1, a1, b1, c1, d1, ef1, en1, f1, g1, o1⟩,
    ⟨n2, a2, b2, c2, d2, ef2, en2, f2, g2, o2⟩ =>
    ⟨n1 + n2, a1 + a2, b1 + b2, c1 + c2, d1 + d2,
     ef1 + ef2, en1 + en2, f1 + f2, g1 + g2, o1 + o2⟩

private def countTree : TierMapTree → CountAcc → CountAcc
  | .empty, acc => acc
  | .node _ v l r, acc => countTree r (stepCount (countTree l acc) v)

structure BaseSummary where
  partsLen : Nat
  flagLen : Nat
  fineBlocksLen : Nat
  fineLen : Nat
  fineChaps3B : Nat
  t3CLen : Nat
  t3DLen : Nat
  flagBounded : Bool
  fineBounded : Bool
  t3CBounded : Bool
  t3DBounded : Bool
  deriving Repr, DecidableEq

private def computeBase : BaseSummary :=
  let fineChs := fineChapterList
  let flagT := flagship3BTree
  let fineT := StrTree.fromSorted fineChs
  let cChs := tier3CChaptersSorted
  let dChs := tier3DChaptersSorted
  let cT := StrTree.fromSorted cChs
  let dT := StrTree.fromSorted dChs
  if flagT.force && fineT.force then
    { partsLen := Registry.Snapshot.parts.length
      flagLen := flagship3BChapters.length
      fineBlocksLen := Fines.Snapshot.blocks.length
      fineLen := fineChs.length
      fineChaps3B := fineChs.foldl (fun n ch => if flagT.contains ch then n + 1 else n) 0
      t3CLen := cChs.length
      t3DLen := dChs.length
      flagBounded := flagT.bounded none none
      fineBounded := fineT.bounded none none
      t3CBounded := cT.bounded none none
      t3DBounded := dT.bounded none none }
  else
    ⟨0, 0, 0, 0, 0, 0, 0, false, false, false, false⟩

theorem base_verified :
    computeBase = ⟨100, 30, 73, 778, 24, 352, 341, true, true, true, true⟩ := by
  decide +kernel

structure HalfSummary where
  bounded : Bool
  counts : CountAcc
  samples : List CatalogueTier
  deriving Repr, DecidableEq

def halfQueries : List String :=
  ["128", "511", "132", "A101", "139B", "372A", "585", "A111", "UNLISTED_CHAPTER"]

private def evalTreeSummary (t : TierMapTree) (lo hi : Option String) : HalfSummary :=
  if t.force then
    ⟨t.bounded lo hi,
     countTree t ⟨0, 0, 0, 0, 0, 0, 0, 0, 0, 0⟩,
     halfQueries.map t.lookup⟩
  else
    ⟨false, ⟨0, 0, 0, 0, 0, 0, 0, 0, 0, 0⟩, []⟩

theorem evalTreeSummary_samples (t : TierMapTree) (lo hi : Option String)
    (h : (evalTreeSummary t lo hi).bounded = true) :
    (evalTreeSummary t lo hi).samples = halfQueries.map t.lookup := by
  unfold evalTreeSummary at h ⊢
  split at h
  · rename_i hf
    simp [hf]
  · cases h

private def computeHalf1 : HalfSummary :=
  evalTreeSummary tierMapHalf1 none (some "354B")

private def computeHalf2 : HalfSummary :=
  evalTreeSummary tierMapHalf2 (some "354A") none

private def expectedHalf1 : HalfSummary := {
  bounded := true
  counts := ⟨1600, 0, 18, 168, 95, 199, 625, 11, 484, 0⟩
  samples := [
    .t3CFineSnapshotOrdinance,
    .unlisted,
    .t3DNoFineSnapshotOrdinance,
    .unlisted,
    .t3EFineSnapshotSubsidiary,
    .unlisted,
    .unlisted,
    .unlisted,
    .unlisted
  ]
}

private def expectedHalf2 : HalfSummary := {
  bounded := true
  counts := ⟨1574, 60, 12, 184, 246, 203, 551, 13, 305, 0⟩
  samples := [
    .unlisted,
    .t3DNoFineSnapshotOrdinance,
    .unlisted,
    .t3AInstrument,
    .unlisted,
    .t3ENoFineSnapshotSubsidiary,
    .t3FNotYet,
    .t3GCeased,
    .unlisted
  ]
}

theorem half1_verified : computeHalf1 = expectedHalf1 := by
  decide +kernel

theorem half2_verified : computeHalf2 = expectedHalf2 := by
  decide +kernel

theorem trees_strictly_bounded :
    computeBase.partsLen = 100 ∧
    computeBase.fineBlocksLen = 73 ∧
    computeBase.flagLen = 30 ∧
    computeBase.fineLen = 778 ∧
    computeBase.t3CLen = 352 ∧
    computeBase.t3DLen = 341 ∧
    computeBase.flagBounded = true ∧
    computeBase.fineBounded = true ∧
    computeBase.t3CBounded = true ∧
    computeBase.t3DBounded = true ∧
    computeHalf1.bounded = true ∧
    computeHalf2.bounded = true ∧
    cmpHkelChapter "354A" "354B" = .lt :=
  ⟨congrArg BaseSummary.partsLen base_verified,
   congrArg BaseSummary.fineBlocksLen base_verified,
   congrArg BaseSummary.flagLen base_verified,
   congrArg BaseSummary.fineLen base_verified,
   congrArg BaseSummary.t3CLen base_verified,
   congrArg BaseSummary.t3DLen base_verified,
   congrArg BaseSummary.flagBounded base_verified,
   congrArg BaseSummary.fineBounded base_verified,
   congrArg BaseSummary.t3CBounded base_verified,
   congrArg BaseSummary.t3DBounded base_verified,
   congrArg HalfSummary.bounded half1_verified,
   congrArg HalfSummary.bounded half2_verified,
   by decide +kernel⟩

theorem boundary_chapter_controls :
    classifyChapter "128" = .t3CFineSnapshotOrdinance ∧
    classifyChapter "511" = .t3DNoFineSnapshotOrdinance ∧
    classifyChapter "132" = .t3DNoFineSnapshotOrdinance ∧
    classifyChapter "A101" = .t3AInstrument ∧
    classifyChapter "139B" = .t3EFineSnapshotSubsidiary ∧
    classifyChapter "372A" = .t3ENoFineSnapshotSubsidiary ∧
    classifyChapter "585" = .t3FNotYet ∧
    classifyChapter "A111" = .t3GCeased ∧
    classifyChapter "UNLISTED_CHAPTER" = .unlisted := by
  have hb1 : (evalTreeSummary tierMapHalf1 none (some "354B")).bounded = true :=
    congrArg HalfSummary.bounded half1_verified
  have hb2 : (evalTreeSummary tierMapHalf2 (some "354A") none).bounded = true :=
    congrArg HalfSummary.bounded half2_verified
  have hs1 : halfQueries.map tierMapHalf1.lookup = expectedHalf1.samples := by
    rw [← evalTreeSummary_samples tierMapHalf1 none (some "354B") hb1]
    exact congrArg HalfSummary.samples half1_verified
  have hs2 : halfQueries.map tierMapHalf2.lookup = expectedHalf2.samples := by
    rw [← evalTreeSummary_samples tierMapHalf2 (some "354A") none hb2]
    exact congrArg HalfSummary.samples half2_verified
  dsimp only [halfQueries, List.map, expectedHalf1, expectedHalf2] at hs1 hs2
  injection hs1 with a1 hs1; injection hs1 with a2 hs1; injection hs1 with a3 hs1
  injection hs1 with a4 hs1; injection hs1 with a5 hs1; injection hs1 with a6 hs1
  injection hs1 with a7 hs1; injection hs1 with a8 hs1; injection hs1 with a9 _
  injection hs2 with b1 hs2; injection hs2 with b2 hs2; injection hs2 with b3 hs2
  injection hs2 with b4 hs2; injection hs2 with b5 hs2; injection hs2 with b6 hs2
  injection hs2 with b7 hs2; injection hs2 with b8 hs2; injection hs2 with b9 _
  unfold classifyChapter
  rw [a1, a2, b2, a3, a4, b4, a5, a6, b6, a7, b7, a8, b8, a9, b9]
  decide +kernel

theorem full_catalogue_tier_partition :
    addCounts computeHalf1.counts computeHalf2.counts =
      ⟨3174, 60, 30, 352, 341, 402, 1176, 24, 789, 0⟩ ∧
    computeBase.fineChaps3B = 24 := by
  refine ⟨?_, congrArg BaseSummary.fineChaps3B base_verified⟩
  rw [congrArg HalfSummary.counts half1_verified,
      congrArg HalfSummary.counts half2_verified]
  rfl

end HKLaw.OrdinanceTierClassification
