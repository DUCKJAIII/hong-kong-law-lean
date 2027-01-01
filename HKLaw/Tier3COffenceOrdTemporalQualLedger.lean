import HKLaw.AppointedDaysData
import HKLaw.FineData
import HKLaw.OrdinanceTierClassification
import HKLaw.OrdinanceTierLists
import HKLaw.Qualifications
import HKLaw.RegistryData
import HKLaw.TemporalPeriodsData

/-!
# Tier 3C fine-snapshot ordinances: temporal periods, appointed days and qualifications

Cross-ledger summary over all `352` `.inEffect` non-flagship principal ordinances
that carry at least one extracted Schedule 8 fine row in `HKLaw.Fines.Snapshot`,
sharing canonical chapter classification with `#73`, `#74`, `#76`, and `#77` via
`HKLaw.OrdinanceTierClassification` (`7 December 2026` release `a06088fd2679d2bf48262ac6`,
Department of Justice via DATA.GOV.HK, `https://www.elegislation.gov.hk/`).

## Snapshot-presence labels and extraction-boundary caveats

* **`3C` (`352` chapters) vs `3D` (`341` chapters)**: Partition the `693`
  non-flagship `.inEffect` `.ordinance` editions strictly by whether
  `HKLaw.Fines.Snapshot` has matching rows. `Cap. 128` contributes a `.prescription`
  row to `3C` (`classifyChapter "128" = .t3CFineSnapshotOrdinance`), while `3D`
  includes `Cap. 511` (`11` withheld repetition rows) and `Cap. 132` (direct monetary
  penalties outside Schedule 8 level wording).
* **`TemporalPeriodsData` (`2,785` rows)**: Direct-block grammar over operational
  main-body blocks without caution notes; `unresolved` profiles lack a local working-
  or business-day definition.
* **`AppointedDaysData` (`2,277` headers, `458` rules)**: Covers eligible active
  O/S pairs; heading dates are observations rather than commencement rules.
* **`Qualifications` (`127` rows)**: Records one principal review question per
  caution-screened cue location. Zero verbatim statutory text is reproduced.
-/

namespace HKLaw.Tier3COffenceOrdTemporalQualLedger

open HKLaw.Current
open HKLaw.Fines
open HKLaw.OrdinanceTierClassification (CatalogueTier classifyChapter flagship3BChapters)
open HKLaw.OrdinanceTierLists (fine3BChaptersAscii tier3CChaptersAscii tier3DChaptersAscii tier3EFineChaptersAscii tier3CChaptersRegHalf1 tier3CChaptersRegHalf2 mergeTwoAscii)
open HKLaw.TemporalPeriods
open HKLaw.AppointedDays
open HKLaw.Qualifications

set_option maxRecDepth 8192
set_option maxHeartbeats 16000000


/-! ## Provably-injective `Nat` key for fast kernel BST comparisons -/

/-- Bijective base-257 encoding of a UTF-8 byte list into `Nat`. -/
def encodeBytes : List UInt8 → Nat
  | [] => 0
  | b :: bs => (b.toNat + 1) + 257 * encodeBytes bs

/-- Collision-free key for any `String` (allows GMP `Nat` comparisons in the kernel). -/
def strKey (s : String) : Nat :=
  encodeBytes s.toByteArray.data.toList

theorem encodeBytes_inj : ∀ a b : List UInt8, encodeBytes a = encodeBytes b → a = b
  | [], [], _ => rfl
  | [], _ :: _, h => by simp [encodeBytes] at h; omega
  | _ :: _, [], h => by simp [encodeBytes] at h
  | x :: xs, y :: ys, h => by
    simp only [encodeBytes] at h
    have hx : x.toNat < 256 := x.toNat_lt
    have hy : y.toNat < 256 := y.toNat_lt
    have h1 : x.toNat = y.toNat := by omega
    have h2 : encodeBytes xs = encodeBytes ys := by omega
    have hxy : x = y := by
      cases x with | ofBitVec vx =>
      cases y with | ofBitVec vy =>
      exact congrArg UInt8.ofBitVec (BitVec.eq_of_toNat_eq h1)
    subst hxy
    rw [encodeBytes_inj xs ys h2]

theorem strKey_inj {a b : String} (h : strKey a = strKey b) : a = b := by
  have hl : a.toByteArray.data.toList = b.toByteArray.data.toList := encodeBytes_inj _ _ h
  have hd : a.toByteArray.data = b.toByteArray.data := by
    have := congrArg List.toArray hl
    simpa using this
  exact String.toByteArray_inj.mp (ByteArray.ext hd)

/-! ## Balanced `StrTree` (O(N) construction from sorted list, O(log N) lookup) -/

inductive StrTree where
  | empty
  | node (val : String) (key : Nat) (l r : StrTree)
  deriving Repr, DecidableEq

namespace StrTree

def size : StrTree → Nat
  | .empty => 0
  | .node _ _ l r => l.size + 1 + r.size

def toList : StrTree → List String
  | .empty => []
  | .node s _ l r => l.toList ++ [s] ++ r.toList

def toPairs : StrTree → List (String × Nat)
  | .empty => []
  | .node s k l r => l.toPairs ++ [(s, k)] ++ r.toPairs

def containsKey (t : StrTree) (q : Nat) : Bool :=
  match t with
  | .empty => false
  | .node _ k l r =>
    if q < k then l.containsKey q
    else if q == k then true
    else r.containsKey q

def contains (t : StrTree) (s : String) : Bool :=
  t.containsKey (strKey s)

def isBST (lo hi : Option Nat) : StrTree → Bool
  | .empty => true
  | .node s k l r =>
    (strKey s == k) &&
    (match lo with | none => true | some a => decide (a < k)) &&
    (match hi with | none => true | some b => decide (k < b)) &&
    l.isBST lo (some k) && r.isBST (some k) hi

private def optNatLt (a b : Option Nat) : Prop :=
  match a, b with
  | some x, some y => x < y
  | _, _ => True

private theorem isBST_iff (lo hi : Option Nat) (t : StrTree) :
    t.isBST lo hi = true ↔
      match t with
      | .empty => True
      | .node s k l r =>
        strKey s = k ∧ optNatLt lo (some k) ∧ optNatLt (some k) hi ∧
        l.isBST lo (some k) = true ∧ r.isBST (some k) hi = true := by
  cases t with
  | empty => simp [isBST]
  | node s k l r =>
    cases lo <;> cases hi <;> simp [isBST, optNatLt, Bool.and_eq_true, beq_iff_eq, and_assoc]

private theorem bounds_of_mem {t : StrTree} {lo hi : Option Nat}
    (ht : t.isBST lo hi = true) {s : String} (hs : s ∈ t.toList) :
    optNatLt lo (some (strKey s)) ∧ optNatLt (some (strKey s)) hi := by
  induction t generalizing lo hi with
  | empty => simp [toList] at hs
  | node v k l r ihl ihr =>
    rw [isBST_iff] at ht
    rcases ht with ⟨hvk, hlo, hhi, hl, hr⟩
    simp only [toList, List.mem_append, List.mem_singleton] at hs
    rcases hs with (hsl | rfl) | hsr
    · rcases ihl hl hsl with ⟨h1, h2⟩
      refine ⟨h1, ?_⟩
      cases hi with | none => trivial | some b => dsimp [optNatLt] at h2 hhi ⊢; omega
    · rw [hvk]; exact ⟨hlo, hhi⟩
    · rcases ihr hr hsr with ⟨h1, h2⟩
      refine ⟨?_, h2⟩
      cases lo with | none => trivial | some a => dsimp [optNatLt] at h1 hlo ⊢; omega

theorem containsKey_iff_mem {t : StrTree} {lo hi : Option Nat}
    (ht : t.isBST lo hi = true) (s : String) :
    t.containsKey (strKey s) = true ↔ s ∈ t.toList := by
  induction t generalizing lo hi with
  | empty => simp [containsKey, toList]
  | node v k l r ihl ihr =>
    rw [isBST_iff] at ht
    rcases ht with ⟨hvk, _, _, hl, hr⟩
    unfold containsKey
    simp only [toList, List.mem_append, List.mem_singleton]
    by_cases hlt : strKey s < k
    · simp only [hlt, ite_true]
      rw [ihl hl]
      constructor
      · intro h; exact Or.inl (Or.inl h)
      · rintro ((h | rfl) | h)
        · exact h
        · omega
        · have hb := (bounds_of_mem hr h).1
          dsimp [optNatLt] at hb; omega
    · by_cases heq : strKey s = k
      · rw [ite_eq_right hlt, ite_eq_left (beq_iff_eq.mpr heq)]
        have hsv : s = v := strKey_inj (by rw [heq, hvk])
        exact ⟨fun _ => Or.inl (Or.inr hsv), fun _ => rfl⟩
      · have hgt : k < strKey s := by omega
        rw [ite_eq_right hlt, ite_eq_right (fun h => heq (beq_iff_eq.mp h))]
        rw [ihr hr]
        constructor
        · intro h; exact Or.inr h
        · rintro ((h | rfl) | h)
          · have hb := (bounds_of_mem hl h).2
            dsimp [optNatLt] at hb; omega
          · omega
          · exact h

theorem contains_iff_mem {t : StrTree} (ht : t.isBST none none = true) (s : String) :
    t.contains s = true ↔ s ∈ t.toList :=
  containsKey_iff_mem ht s

theorem contains_eq_list {t : StrTree} (ht : t.isBST none none = true) (s : String) :
    t.contains s = t.toList.contains s := by
  apply Bool.eq_iff_iff.mpr
  rw [contains_iff_mem ht, List.contains_iff_mem]

theorem size_eq_toList_length (t : StrTree) : t.size = t.toList.length := by
  induction t with
  | empty => rfl
  | node _ _ l r ihl ihr =>
    simp [size, toList, ihl, ihr]; omega

theorem toList_nodup {t : StrTree} {lo hi : Option Nat}
    (ht : t.isBST lo hi = true) : t.toList.Nodup := by
  induction t generalizing lo hi with
  | empty => simp [toList]
  | node v k l r ihl ihr =>
    rw [isBST_iff] at ht
    rcases ht with ⟨hvk, _, _, hl, hr⟩
    simp only [toList]
    rw [List.nodup_append]
    refine ⟨?_, ihr hr, ?_⟩
    · rw [List.nodup_append]
      refine ⟨ihl hl, by simp, ?_⟩
      intro a ha b hb heq
      subst heq
      have h2 := (bounds_of_mem hl ha).2
      simp only [List.mem_singleton] at hb
      subst hb
      dsimp [optNatLt] at h2; omega
    · intro a ha b hb heq
      subst heq
      have h1 := (bounds_of_mem hr hb).1
      simp only [List.mem_append, List.mem_singleton] at ha
      rcases ha with hal | rfl
      · have h2 := (bounds_of_mem hl hal).2
        dsimp [optNatLt] at h1 h2; omega
      · dsimp [optNatLt] at h1; omega

/-! ### O(N) balanced builder from key-sorted pairs (pure structural fuel) -/

private def splitAtAux : Nat → List (String × Nat) → List (String × Nat) → List (String × Nat) × List (String × Nat)
  | 0, acc, rest => (acc.reverse, rest)
  | _ + 1, acc, [] => (acc.reverse, [])
  | n + 1, acc, x :: xs => splitAtAux n (x :: acc) xs

private theorem splitAtAux_append (n : Nat) (acc xs : List (String × Nat)) :
    (splitAtAux n acc xs).1 ++ (splitAtAux n acc xs).2 = acc.reverse ++ xs := by
  induction n generalizing acc xs with
  | zero => simp [splitAtAux]
  | succ n ih =>
    cases xs with
    | nil => simp [splitAtAux]
    | cons x xs =>
      simp only [splitAtAux, ih, List.reverse_cons, List.append_assoc, List.singleton_append]

private theorem splitAtAux_fst_len (n : Nat) (acc xs : List (String × Nat)) :
    (splitAtAux n acc xs).1.length = acc.length + min n xs.length := by
  induction n generalizing acc xs with
  | zero => simp [splitAtAux]
  | succ n ih =>
    cases xs with
    | nil => simp [splitAtAux]
    | cons x xs =>
      simp only [splitAtAux, ih, List.length_cons]
      omega

private theorem splitAtAux_snd_len (n : Nat) (acc xs : List (String × Nat)) :
    (splitAtAux n acc xs).2.length = xs.length - n := by
  induction n generalizing acc xs with
  | zero => simp [splitAtAux]
  | succ n ih =>
    cases xs with
    | nil => simp [splitAtAux]
    | cons x xs =>
      simp only [splitAtAux, ih, List.length_cons]
      omega

def ofSortedPairsFuel : Nat → List (String × Nat) → StrTree
  | 0, _ => .empty
  | _, [] => .empty
  | f + 1, xs =>
    let p := splitAtAux (xs.length / 2) [] xs
    match p.2 with
    | [] => .empty
    | (s, k) :: r => .node s k (ofSortedPairsFuel f p.1) (ofSortedPairsFuel f r)

private theorem toPairs_ofSortedPairsFuel (f : Nat) (xs : List (String × Nat))
    (h : xs.length < 2 ^ f) : (ofSortedPairsFuel f xs).toPairs = xs := by
  induction f generalizing xs with
  | zero =>
    cases xs with
    | nil => rfl
    | cons _ _ => simp at h
  | succ f ih =>
    cases xs with
    | nil => rfl
    | cons hd tl =>
      have happ := splitAtAux_append ((hd :: tl).length / 2) [] (hd :: tl)
      have hfl := splitAtAux_fst_len ((hd :: tl).length / 2) [] (hd :: tl)
      have hsl := splitAtAux_snd_len ((hd :: tl).length / 2) [] (hd :: tl)
      dsimp only [ofSortedPairsFuel]
      generalize hp : splitAtAux ((hd :: tl).length / 2) [] (hd :: tl) = p at happ hfl hsl ⊢
      cases hp2 : p.2 with
      | nil =>
        rw [hp2] at hsl
        simp only [List.length_nil, List.length_cons] at hsl
        omega
      | cons mid r =>
        rcases mid with ⟨s, k⟩
        rw [hp2] at happ hsl
        simp only [List.reverse_nil, List.nil_append, List.length_nil, Nat.zero_add,
          List.length_cons] at happ hsl hfl
        have hlen1 : p.1.length < 2 ^ f := by
          simp only [List.length_cons] at h
          have hp2n : 2 ^ (f + 1) = 2 * 2 ^ f := by rw [Nat.pow_succ]; omega
          have hdiv : (tl.length + 1) / 2 ≤ tl.length + 1 := Nat.div_le_self _ _
          have hmin : min ((tl.length + 1) / 2) (tl.length + 1) = (tl.length + 1) / 2 :=
            Nat.min_eq_left hdiv
          rw [hmin] at hfl
          omega
        have hlen2 : r.length < 2 ^ f := by
          simp only [List.length_cons] at h
          have hp2n : 2 ^ (f + 1) = 2 * 2 ^ f := by rw [Nat.pow_succ]; omega
          omega
        simp only [toPairs, ih p.1 hlen1, ih r hlen2]
        simpa [List.append_assoc] using happ

private theorem toList_eq_map_toPairs (t : StrTree) : t.toList = t.toPairs.map Prod.fst := by
  induction t with
  | empty => rfl
  | node s k l r ihl ihr =>
    simp [toList, toPairs, ihl, ihr]

theorem ofSortedPairsFuel_toList (f : Nat) (xs : List (String × Nat))
    (h : xs.length < 2 ^ f) : (ofSortedPairsFuel f xs).toList = xs.map Prod.fst := by
  rw [toList_eq_map_toPairs, toPairs_ofSortedPairsFuel f xs h]

/-! ### Pure structural merge-sort + dedup on `(String × Nat)` pairs (zero `WellFounded.fix`) -/

private def mergePairsAux : Nat → List (String × Nat) → List (String × Nat) → List (String × Nat) → List (String × Nat)
  | 0, acc, xs, ys => acc.reverse ++ xs ++ ys
  | _ + 1, acc, [], ys => acc.reverse ++ ys
  | _ + 1, acc, xs, [] => acc.reverse ++ xs
  | f + 1, acc, (sa, ka) :: xs, (sb, kb) :: ys =>
    if ka < kb then mergePairsAux f ((sa, ka) :: acc) xs ((sb, kb) :: ys)
    else if ka == kb then mergePairsAux f ((sa, ka) :: acc) xs ys
    else mergePairsAux f ((sb, kb) :: acc) ((sa, ka) :: xs) ys

private theorem mem_mergePairsAux (f : Nat) (acc xs ys : List (String × Nat)) (p : String × Nat)
    (hkey_xs : ∀ q ∈ xs, strKey q.1 = q.2) (hkey_ys : ∀ q ∈ ys, strKey q.1 = q.2) :
    p ∈ mergePairsAux f acc xs ys ↔ p ∈ acc ∨ p ∈ xs ∨ p ∈ ys := by
  induction f generalizing acc xs ys with
  | zero =>
    simp [mergePairsAux, List.mem_append, List.mem_reverse]
  | succ f ih =>
    cases xs with
    | nil => simp [mergePairsAux, List.mem_append, List.mem_reverse]
    | cons a xs =>
      cases ys with
      | nil => simp [mergePairsAux, List.mem_append, List.mem_reverse]
      | cons b ys =>
        rcases a with ⟨sa, ka⟩
        rcases b with ⟨sb, kb⟩
        unfold mergePairsAux
        have hxs' : ∀ q ∈ xs, strKey q.1 = q.2 := fun q hq => hkey_xs q (List.mem_cons_of_mem _ hq)
        have hys' : ∀ q ∈ ys, strKey q.1 = q.2 := fun q hq => hkey_ys q (List.mem_cons_of_mem _ hq)
        by_cases hlt : ka < kb
        · simp only [hlt, ite_true]
          rw [ih _ _ _ hxs' hkey_ys]
          simp only [List.mem_cons]
          exact ⟨fun h => by rcases h with (h | h) | h | h
                             · exact Or.inr (Or.inl (Or.inl h))
                             · exact Or.inl h
                             · exact Or.inr (Or.inl (Or.inr h))
                             · exact Or.inr (Or.inr h),
                 fun h => by rcases h with h | (h | h) | h
                             · exact Or.inl (Or.inr h)
                             · exact Or.inl (Or.inl h)
                             · exact Or.inr (Or.inl h)
                             · exact Or.inr (Or.inr h)⟩
        · by_cases heq : ka = kb
          · rw [ite_eq_right hlt, ite_eq_left (beq_iff_eq.mpr heq)]
            rw [ih _ _ _ hxs' hys']
            have hka : strKey sa = kb := by rw [← heq]; exact hkey_xs (sa, ka) List.mem_cons_self
            have hkb : strKey sb = kb := hkey_ys (sb, kb) List.mem_cons_self
            have hsab : sa = sb := strKey_inj (by rw [hka, hkb])
            subst hsab; subst heq
            simp only [List.mem_cons]
            exact ⟨fun h => by rcases h with (h | h) | h | h
                               · exact Or.inr (Or.inl (Or.inl h))
                               · exact Or.inl h
                               · exact Or.inr (Or.inl (Or.inr h))
                               · exact Or.inr (Or.inr (Or.inr h)),
                   fun h => by rcases h with h | (h | h) | (h | h)
                               · exact Or.inl (Or.inr h)
                               · exact Or.inl (Or.inl h)
                               · exact Or.inr (Or.inl h)
                               · exact Or.inl (Or.inl h)
                               · exact Or.inr (Or.inr h)⟩
          · rw [ite_eq_right hlt, ite_eq_right (fun h => heq (beq_iff_eq.mp h))]
            rw [ih _ _ _ hkey_xs hys']
            simp only [List.mem_cons]
            exact ⟨fun h => by rcases h with (h | h) | h | h
                               · exact Or.inr (Or.inr (Or.inl h))
                               · exact Or.inl h
                               · exact Or.inr (Or.inl h)
                               · exact Or.inr (Or.inr (Or.inr h)),
                   fun h => by rcases h with h | h | (h | h)
                               · exact Or.inl (Or.inr h)
                               · exact Or.inr (Or.inl h)
                               · exact Or.inl (Or.inl h)
                               · exact Or.inr (Or.inr h)⟩

private theorem mergePairsAux_length_le (f : Nat) (acc xs ys : List (String × Nat)) :
    (mergePairsAux f acc xs ys).length ≤ acc.length + xs.length + ys.length := by
  induction f generalizing acc xs ys with
  | zero =>
    simp [mergePairsAux, List.length_append, List.length_reverse]; omega
  | succ f ih =>
    cases xs with
    | nil =>
      simp [mergePairsAux, List.length_append, List.length_reverse]
    | cons a xs =>
      cases ys with
      | nil =>
        simp [mergePairsAux, List.length_append, List.length_reverse]
      | cons b ys =>
        rcases a with ⟨sa, ka⟩
        rcases b with ⟨sb, kb⟩
        unfold mergePairsAux
        by_cases hlt : ka < kb
        · simp only [hlt, ite_true]
          have := ih ((sa, ka) :: acc) xs ((sb, kb) :: ys)
          simp only [List.length_cons] at this ⊢; omega
        · by_cases heq : ka = kb
          · rw [ite_eq_right hlt, ite_eq_left (beq_iff_eq.mpr heq)]
            have := ih ((sa, ka) :: acc) xs ys
            simp only [List.length_cons] at this ⊢; omega
          · rw [ite_eq_right hlt, ite_eq_right (fun h => heq (beq_iff_eq.mp h))]
            have := ih ((sb, kb) :: acc) ((sa, ka) :: xs) ys
            simp only [List.length_cons] at this ⊢; omega

private def mergePair (xs ys : List (String × Nat)) : List (String × Nat) :=
  mergePairsAux (xs.length + ys.length) [] xs ys

private theorem mem_mergePair (xs ys : List (String × Nat)) (p : String × Nat)
    (hkey_xs : ∀ q ∈ xs, strKey q.1 = q.2) (hkey_ys : ∀ q ∈ ys, strKey q.1 = q.2) :
    p ∈ mergePair xs ys ↔ p ∈ xs ∨ p ∈ ys := by
  have h := mem_mergePairsAux (xs.length + ys.length) [] xs ys p hkey_xs hkey_ys
  simpa [mergePair] using h

private theorem mergePair_length_le (xs ys : List (String × Nat)) :
    (mergePair xs ys).length ≤ xs.length + ys.length := by
  have h := mergePairsAux_length_le (xs.length + ys.length) [] xs ys
  simpa [mergePair] using h

private def mergePass : List (List (String × Nat)) → List (List (String × Nat))
  | a :: b :: rest => mergePair a b :: mergePass rest
  | xs => xs

private theorem mem_mergePass_flatten : ∀ (xss : List (List (String × Nat))) (p : String × Nat),
    (∀ q ∈ xss.flatten, strKey q.1 = q.2) →
    (p ∈ (mergePass xss).flatten ↔ p ∈ xss.flatten)
  | [], _, _ => by simp [mergePass]
  | [a], _, _ => by simp [mergePass]
  | a :: b :: rest, p, hkey => by
    simp only [mergePass, List.flatten_cons, List.mem_append]
    have ha : ∀ q ∈ a, strKey q.1 = q.2 := fun q hq =>
      hkey q (by simp [List.flatten_cons, hq])
    have hb : ∀ q ∈ b, strKey q.1 = q.2 := fun q hq =>
      hkey q (by simp [List.flatten_cons, hq])
    have hr : ∀ q ∈ rest.flatten, strKey q.1 = q.2 := fun q hq =>
      hkey q (by simp [List.flatten_cons, hq])
    rw [mem_mergePair a b p ha hb, mem_mergePass_flatten rest p hr, or_assoc]

private theorem mergePass_flatten_length_le : ∀ (xss : List (List (String × Nat))),
    (mergePass xss).flatten.length ≤ xss.flatten.length
  | [] => by simp [mergePass]
  | [a] => by simp [mergePass]
  | a :: b :: rest => by
    simp only [mergePass, List.flatten_cons, List.length_append]
    have h1 := mergePair_length_le a b
    have h2 := mergePass_flatten_length_le rest
    omega

private def mergeAllFuel : Nat → List (List (String × Nat)) → List (String × Nat)
  | _, [] => []
  | _, [xs] => xs
  | 0, xss => xss.flatten
  | f + 1, xs => mergeAllFuel f (mergePass xs)

private theorem mem_mergeAllFuel (f : Nat) (xss : List (List (String × Nat))) (p : String × Nat)
    (hkey : ∀ q ∈ xss.flatten, strKey q.1 = q.2) :
    p ∈ mergeAllFuel f xss ↔ p ∈ xss.flatten := by
  induction f generalizing xss with
  | zero =>
    cases xss with
    | nil => simp [mergeAllFuel]
    | cons a rest =>
      cases rest with
      | nil => simp [mergeAllFuel]
      | cons b rest' => simp [mergeAllFuel]
  | succ f ih =>
    cases xss with
    | nil => simp [mergeAllFuel]
    | cons a rest =>
      cases rest with
      | nil => simp [mergeAllFuel]
      | cons b rest' =>
        dsimp only [mergeAllFuel]
        have hkey' : ∀ q ∈ (mergePass (a :: b :: rest')).flatten, strKey q.1 = q.2 := fun q hq =>
          hkey q ((mem_mergePass_flatten (a :: b :: rest') q hkey).mp hq)
        rw [ih _ hkey', mem_mergePass_flatten (a :: b :: rest') p hkey]

private theorem mergeAllFuel_length_le (f : Nat) (xss : List (List (String × Nat))) :
    (mergeAllFuel f xss).length ≤ xss.flatten.length := by
  induction f generalizing xss with
  | zero =>
    cases xss with
    | nil => simp [mergeAllFuel]
    | cons a rest =>
      cases rest with
      | nil => simp [mergeAllFuel]
      | cons b rest' => simp [mergeAllFuel]
  | succ f ih =>
    cases xss with
    | nil => simp [mergeAllFuel]
    | cons a rest =>
      cases rest with
      | nil => simp [mergeAllFuel]
      | cons b rest' =>
        dsimp only [mergeAllFuel]
        exact Nat.le_trans (ih _) (mergePass_flatten_length_le (a :: b :: rest'))

def sortDedupPairs (xs : List (String × Nat)) : List (String × Nat) :=
  mergeAllFuel 12 (xs.map (fun p => [p]))

def ofList (xs : List String) : StrTree :=
  let pairs := sortDedupPairs (xs.map (fun s => (s, strKey s)))
  ofSortedPairsFuel 12 pairs

private theorem flatten_map_singleton (xs : List (String × Nat)) :
    (xs.map (fun p => [p])).flatten = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [ih]

theorem mem_ofList {xs : List String} (h : xs.length < 4096) (s : String) :
    s ∈ (ofList xs).toList ↔ s ∈ xs := by
  unfold ofList sortDedupPairs
  have hlen : (mergeAllFuel 12 ((xs.map (fun s => (s, strKey s))).map (fun p => [p]))).length < 2 ^ 12 := by
    have h1 := mergeAllFuel_length_le 12 ((xs.map (fun s => (s, strKey s))).map (fun p => [p]))
    rw [flatten_map_singleton, List.length_map] at h1
    omega
  rw [ofSortedPairsFuel_toList 12 _ hlen]
  have hkey : ∀ q ∈ ((xs.map (fun s => (s, strKey s))).map (fun p => [p])).flatten, strKey q.1 = q.2 := by
    intro q hq
    rw [flatten_map_singleton, List.mem_map] at hq
    rcases hq with ⟨t, _, rfl⟩
    rfl
  constructor
  · intro hm
    rw [List.mem_map] at hm
    rcases hm with ⟨⟨t, k⟩, hmem, rfl⟩
    rw [mem_mergeAllFuel 12 _ (t, k) hkey, flatten_map_singleton, List.mem_map] at hmem
    rcases hmem with ⟨u, hu, heq⟩
    cases heq
    exact hu
  · intro hs
    rw [List.mem_map]
    refine ⟨(s, strKey s), ?_, rfl⟩
    rw [mem_mergeAllFuel 12 _ (s, strKey s) hkey, flatten_map_singleton, List.mem_map]
    exact ⟨s, hs, rfl⟩

end StrTree

/-! ## Adjacent deduplication helper (shrinks sorted runs before keying) -/

def dedupAdj : List String → List String
  | [] => []
  | [x] => [x]
  | x :: y :: rest => if x == y then dedupAdj (y :: rest) else x :: dedupAdj (y :: rest)

private theorem mem_dedupAdj (xs : List String) (s : String) :
    s ∈ dedupAdj xs ↔ s ∈ xs := by
  match xs with
  | [] => simp [dedupAdj]
  | [x] => simp [dedupAdj]
  | x :: y :: rest =>
    unfold dedupAdj
    split
    · next hxy =>
      have heq : x = y := eq_of_beq hxy
      subst heq
      rw [mem_dedupAdj (x :: rest)]
      simp
    · simp [mem_dedupAdj (y :: rest)]

theorem dedupAdj_contains (xs : List String) (s : String) :
    (dedupAdj xs).contains s = xs.contains s := by
  apply Bool.eq_iff_iff.mpr
  simp [mem_dedupAdj]

/-! ## Shared `3C` cohort from `HKLaw.OrdinanceTierClassification` / `HKLaw.OrdinanceTierLists` -/

def fineChapterDedup : List String :=
  mergeTwoAscii (mergeTwoAscii fine3BChaptersAscii tier3CChaptersAscii) tier3EFineChaptersAscii

def flagship3BTree : StrTree :=
  StrTree.ofList flagship3BChapters

def fineChapterTree : StrTree :=
  StrTree.ofList fineChapterDedup

def cohort3CChapters : List String :=
  tier3CChaptersRegHalf1 ++ tier3CChaptersRegHalf2

def cohort3CTree : StrTree :=
  StrTree.ofList cohort3CChapters

def isCohort3C (ch : String) : Bool :=
  cohort3CTree.contains ch

structure PartitionStats where
  inEffectOrdinances : Nat
  cohort3C : Nat
  flagshipWithFine : Nat
  flagshipWithoutFine : Nat
  cohort3DNoFine : Nat
  deriving Repr, DecidableEq

def partitionStats : PartitionStats :=
  ⟨flagship3BChapters.length + tier3CChaptersAscii.length + tier3DChaptersAscii.length,
   tier3CChaptersAscii.length,
   fine3BChaptersAscii.length,
   flagship3BChapters.length - fine3BChaptersAscii.length,
   tier3DChaptersAscii.length⟩

def flagshipWithoutFineList : List String :=
  ["32", "112", "155", "219", "347", "608"].filter fun c =>
    flagship3BTree.contains c && !fineChapterTree.contains c

theorem cohort3C_partition :
    tier3CChaptersAscii = HKLaw.OrdinanceTierClassification.tier3CChaptersSorted ∧
    classifyChapter "128" = .t3CFineSnapshotOrdinance ∧
    classifyChapter "511" = .t3DNoFineSnapshotOrdinance ∧
    classifyChapter "132" = .t3DNoFineSnapshotOrdinance ∧
    flagship3BChapters.length = 30 ∧
    flagship3BTree.size = 30 ∧
    cohort3CChapters.length = 352 ∧
    cohort3CTree.size = 352 ∧
    partitionStats = ⟨723, 352, 24, 6, 341⟩ ∧
    flagshipWithoutFineList = ["32", "112", "155", "219", "347", "608"] := by
  have hb := HKLaw.OrdinanceTierClassification.boundary_chapter_controls
  refine ⟨HKLaw.OrdinanceTierLists.ascii_ordinance_lists_eq_shared.1,
          hb.1, hb.2.1, hb.2.2.1, ?_⟩
  decide +kernel


/-! ## Temporal Periods (`HKLaw.TemporalPeriods.Snapshot.rows`, 2,785 rows) -/

structure TemporalStats where
  rows : Nat
  lastCh : String
  lastHit : Bool
  chaptersRev : List String
  enDay : Nat
  enMonth : Nat
  enWeek : Nat
  enWorking : Nat
  enBusiness : Nat
  tcDay : Nat
  tcMonth : Nat
  tcWeek : Nat
  tcWorkDay : Nat
  enAfter : Nat
  enFromDay : Nat
  enInclusive : Nat
  tcAfter : Nat
  tcFromDay : Nat
  tcInclusive : Nat
  profileOrdinary : Nat
  profileUnresolved : Nat
  profileWeatherSaturday : Nat
  profileWeather : Nat
  profileSaturday : Nat
  routeAfter : Nat
  routeStartReview : Nat
  routeOrdinal : Nat
  routeReview : Nat
  enWithin : Nat
  enByDay : Nat
  enAtExpiry : Nat
  enBeforeExpiry : Nat
  enPosted : Nat
  tcWithin : Nat
  tcByDay : Nat
  tcAtExpiry : Nat
  tcBeforeExpiry : Nat
  tcPosted : Nat
  blockContent : Nat
  blockLeadIn : Nat
  blockContinued : Nat
  weatherSatRev : List String
  unresolvedRev : List String
  reviewRev : List (String × String)
  deriving Repr, DecidableEq

private def temporalZero : TemporalStats :=
  ⟨0, "", false, [],
   0, 0, 0, 0, 0,
   0, 0, 0, 0,
   0, 0, 0,
   0, 0, 0,
   0, 0, 0, 0, 0,
   0, 0, 0, 0,
   0, 0, 0, 0, 0,
   0, 0, 0, 0, 0,
   0, 0, 0,
   [], [], []⟩

private def bump (b : Bool) (n : Nat) : Nat := if b then n + 1 else n

private def temporalStep (s : TemporalStats) (r : TemporalPeriods.Row) : TemporalStats :=
  let sameCh := r.chapter == s.lastCh
  let hit := if sameCh then s.lastHit else isCohort3C r.chapter
  if !hit then
    if sameCh then s else { s with lastCh := r.chapter, lastHit := false }
  else
  let chs := if sameCh then s.chaptersRev else r.chapter :: s.chaptersRev
  { rows := s.rows + 1
    lastCh := r.chapter
    lastHit := true
    chaptersRev := chs
    enDay := bump (r.en.unit == .day) s.enDay
    enMonth := bump (r.en.unit == .month) s.enMonth
    enWeek := bump (r.en.unit == .week) s.enWeek
    enWorking := bump (r.en.unit == .working) s.enWorking
    enBusiness := bump (r.en.unit == .business) s.enBusiness
    tcDay := bump (r.tc.unit == .day) s.tcDay
    tcMonth := bump (r.tc.unit == .month) s.tcMonth
    tcWeek := bump (r.tc.unit == .week) s.tcWeek
    tcWorkDay := bump (r.tc.unit == .workDay) s.tcWorkDay
    enAfter := bump (r.en.origin == .after) s.enAfter
    enFromDay := bump (r.en.origin == .fromDay) s.enFromDay
    enInclusive := bump (r.en.origin == .inclusive) s.enInclusive
    tcAfter := bump (r.tc.origin == .after) s.tcAfter
    tcFromDay := bump (r.tc.origin == .fromDay) s.tcFromDay
    tcInclusive := bump (r.tc.origin == .inclusive) s.tcInclusive
    profileOrdinary := bump (r.profile == .ordinary) s.profileOrdinary
    profileUnresolved := bump (r.profile == .unresolved) s.profileUnresolved
    profileWeatherSaturday := bump (r.profile == .weatherSaturday) s.profileWeatherSaturday
    profileWeather := bump (r.profile == .weather) s.profileWeather
    profileSaturday := bump (r.profile == .saturday) s.profileSaturday
    routeAfter := bump (r.route == .after) s.routeAfter
    routeStartReview := bump (r.route == .startReview) s.routeStartReview
    routeOrdinal := bump (r.route == .ordinal) s.routeOrdinal
    routeReview := bump (r.route == .review) s.routeReview
    enWithin := bump (r.en.wording == .within) s.enWithin
    enByDay := bump (r.en.wording == .byDay) s.enByDay
    enAtExpiry := bump (r.en.wording == .atExpiry) s.enAtExpiry
    enBeforeExpiry := bump (r.en.wording == .beforeExpiry) s.enBeforeExpiry
    enPosted := bump (r.en.wording == .posted) s.enPosted
    tcWithin := bump (r.tc.wording == .within) s.tcWithin
    tcByDay := bump (r.tc.wording == .byDay) s.tcByDay
    tcAtExpiry := bump (r.tc.wording == .atExpiry) s.tcAtExpiry
    tcBeforeExpiry := bump (r.tc.wording == .beforeExpiry) s.tcBeforeExpiry
    tcPosted := bump (r.tc.wording == .posted) s.tcPosted
    blockContent := bump (r.block == "content") s.blockContent
    blockLeadIn := bump (r.block == "leadIn") s.blockLeadIn
    blockContinued := bump (r.block == "continued") s.blockContinued
    weatherSatRev := if r.profile == .weatherSaturday then r.chapter :: s.weatherSatRev else s.weatherSatRev
    unresolvedRev := if r.profile == .unresolved then r.chapter :: s.unresolvedRev else s.unresolvedRev
    reviewRev := if r.route == .review then (r.chapter, r.printed) :: s.reviewRev else s.reviewRev }

def temporal3CStats : TemporalStats :=
  HKLaw.TemporalPeriods.Snapshot.rows.foldl temporalStep temporalZero

def temporal3CChapters : StrTree :=
  StrTree.ofList temporal3CStats.chaptersRev

structure TemporalSummary where
  rows : Nat
  distinctChapters : Nat
  enDay : Nat
  enMonth : Nat
  enWeek : Nat
  enWorking : Nat
  enBusiness : Nat
  tcDay : Nat
  tcMonth : Nat
  tcWeek : Nat
  tcWorkDay : Nat
  enAfter : Nat
  enFromDay : Nat
  enInclusive : Nat
  tcAfter : Nat
  tcFromDay : Nat
  tcInclusive : Nat
  profileOrdinary : Nat
  profileUnresolved : Nat
  profileWeatherSaturday : Nat
  profileWeather : Nat
  profileSaturday : Nat
  routeAfter : Nat
  routeStartReview : Nat
  routeOrdinal : Nat
  routeReview : Nat
  enWithin : Nat
  enByDay : Nat
  enAtExpiry : Nat
  enBeforeExpiry : Nat
  enPosted : Nat
  tcWithin : Nat
  tcByDay : Nat
  tcAtExpiry : Nat
  tcBeforeExpiry : Nat
  tcPosted : Nat
  blockContent : Nat
  blockLeadIn : Nat
  blockContinued : Nat
  weatherSatChapters : List String
  unresolvedChapters : List String
  reviewLocations : List (String × String)
  deriving Repr, DecidableEq

def TemporalStats.summary (s : TemporalStats) : TemporalSummary :=
  ⟨s.rows, (StrTree.ofList s.chaptersRev).size,
   s.enDay, s.enMonth, s.enWeek, s.enWorking, s.enBusiness,
   s.tcDay, s.tcMonth, s.tcWeek, s.tcWorkDay,
   s.enAfter, s.enFromDay, s.enInclusive,
   s.tcAfter, s.tcFromDay, s.tcInclusive,
   s.profileOrdinary, s.profileUnresolved, s.profileWeatherSaturday, s.profileWeather, s.profileSaturday,
   s.routeAfter, s.routeStartReview, s.routeOrdinal, s.routeReview,
   s.enWithin, s.enByDay, s.enAtExpiry, s.enBeforeExpiry, s.enPosted,
   s.tcWithin, s.tcByDay, s.tcAtExpiry, s.tcBeforeExpiry, s.tcPosted,
   s.blockContent, s.blockLeadIn, s.blockContinued,
   (dedupAdj s.weatherSatRev.reverse), (dedupAdj s.unresolvedRev.reverse),
   s.reviewRev.reverse⟩

private theorem temporal_unpack {s : TemporalStats} {t : TemporalSummary} (h : s.summary = t) :
    s.rows = t.rows ∧ (StrTree.ofList s.chaptersRev).size = t.distinctChapters ∧
    s.enDay = t.enDay ∧ s.enMonth = t.enMonth ∧ s.enWeek = t.enWeek ∧
    s.enWorking = t.enWorking ∧ s.enBusiness = t.enBusiness ∧
    s.tcDay = t.tcDay ∧ s.tcMonth = t.tcMonth ∧ s.tcWeek = t.tcWeek ∧ s.tcWorkDay = t.tcWorkDay ∧
    s.enAfter = t.enAfter ∧ s.enFromDay = t.enFromDay ∧ s.enInclusive = t.enInclusive ∧
    s.tcAfter = t.tcAfter ∧ s.tcFromDay = t.tcFromDay ∧ s.tcInclusive = t.tcInclusive ∧
    s.profileOrdinary = t.profileOrdinary ∧ s.profileUnresolved = t.profileUnresolved ∧
    s.profileWeatherSaturday = t.profileWeatherSaturday ∧ s.profileWeather = t.profileWeather ∧
    s.profileSaturday = t.profileSaturday ∧
    s.routeAfter = t.routeAfter ∧ s.routeStartReview = t.routeStartReview ∧
    s.routeOrdinal = t.routeOrdinal ∧ s.routeReview = t.routeReview ∧
    s.enWithin = t.enWithin ∧ s.enByDay = t.enByDay ∧ s.enAtExpiry = t.enAtExpiry ∧
    s.enBeforeExpiry = t.enBeforeExpiry ∧ s.enPosted = t.enPosted ∧
    s.tcWithin = t.tcWithin ∧ s.tcByDay = t.tcByDay ∧ s.tcAtExpiry = t.tcAtExpiry ∧
    s.tcBeforeExpiry = t.tcBeforeExpiry ∧ s.tcPosted = t.tcPosted ∧
    s.blockContent = t.blockContent ∧ s.blockLeadIn = t.blockLeadIn ∧
    s.blockContinued = t.blockContinued ∧
    dedupAdj s.weatherSatRev.reverse = t.weatherSatChapters ∧
    dedupAdj s.unresolvedRev.reverse = t.unresolvedChapters ∧
    s.reviewRev.reverse = t.reviewLocations := by
  subst h
  simp [TemporalStats.summary]

theorem temporal3C_summary :
    temporal3CStats.summary =
      ⟨897, 214,
       550, 292, 23, 31, 1,
       550, 292, 23, 32,
       798, 99, 0,
       797, 100, 0,
       865, 26, 6, 0, 0,
       783, 111, 0, 3,
       779, 99, 8, 11, 0,
       881, 0, 8, 8, 0,
       797, 100, 0,
       ["621"],
       ["311", "465", "478", "542", "547", "569", "576", "583", "593", "595", "630"],
       [("272", "s10_2_c_ii"), ("463", "s13_3"), ("480", "s69_5")]⟩ := by
  decide +kernel

theorem temporal3C_overview :
    HKLaw.TemporalPeriods.Snapshot.rows.length = 2785 ∧
    temporal3CStats.rows = 897 ∧
    temporal3CChapters.size = 214 ∧
    cohort3CTree.size - temporal3CChapters.size = 138 := by
  have ht := temporal_unpack temporal3C_summary
  have hp := cohort3C_partition
  refine ⟨HKLaw.TemporalPeriods.Snapshot.size, ht.1, ht.2.1, ?_⟩
  rw [hp.2.2.2.2.2.2.2.1, show temporal3CChapters.size = 214 from ht.2.1]

theorem temporal3C_units_and_origins :
    temporal3CStats.enDay = 550 ∧ temporal3CStats.enMonth = 292 ∧
    temporal3CStats.enWeek = 23 ∧ temporal3CStats.enWorking = 31 ∧
    temporal3CStats.enBusiness = 1 ∧
    temporal3CStats.tcDay = 550 ∧ temporal3CStats.tcMonth = 292 ∧
    temporal3CStats.tcWeek = 23 ∧ temporal3CStats.tcWorkDay = 32 ∧
    temporal3CStats.enAfter = 798 ∧ temporal3CStats.enFromDay = 99 ∧
    temporal3CStats.enInclusive = 0 ∧
    temporal3CStats.tcAfter = 797 ∧ temporal3CStats.tcFromDay = 100 ∧
    temporal3CStats.tcInclusive = 0 := by
  have ht := temporal_unpack temporal3C_summary
  exact ⟨ht.2.2.1, ht.2.2.2.1, ht.2.2.2.2.1, ht.2.2.2.2.2.1, ht.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.1, ht.2.2.2.2.2.2.2.2.1, ht.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.1, ht.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.1, ht.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1, ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1⟩

theorem temporal3C_profiles_and_routes :
    temporal3CStats.profileOrdinary = 865 ∧
    temporal3CStats.profileUnresolved = 26 ∧
    temporal3CStats.profileWeatherSaturday = 6 ∧
    temporal3CStats.profileWeather = 0 ∧
    temporal3CStats.profileSaturday = 0 ∧
    temporal3CStats.routeAfter = 783 ∧
    temporal3CStats.routeStartReview = 111 ∧
    temporal3CStats.routeOrdinal = 0 ∧
    temporal3CStats.routeReview = 3 ∧
    temporal3CStats.blockContent = 797 ∧
    temporal3CStats.blockLeadIn = 100 ∧
    temporal3CStats.blockContinued = 0 := by
  have ht := temporal_unpack temporal3C_summary
  exact ⟨ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1⟩

theorem temporal3C_wording_split :
    temporal3CStats.enWithin = 779 ∧ temporal3CStats.enByDay = 99 ∧
    temporal3CStats.enAtExpiry = 8 ∧ temporal3CStats.enBeforeExpiry = 11 ∧
    temporal3CStats.enPosted = 0 ∧
    temporal3CStats.tcWithin = 881 ∧ temporal3CStats.tcByDay = 0 ∧
    temporal3CStats.tcAtExpiry = 8 ∧ temporal3CStats.tcBeforeExpiry = 8 ∧
    temporal3CStats.tcPosted = 0 := by
  have ht := temporal_unpack temporal3C_summary
  exact ⟨ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1⟩

theorem temporal3C_flagged_rows :
    dedupAdj temporal3CStats.weatherSatRev.reverse = ["621"] ∧
    dedupAdj temporal3CStats.unresolvedRev.reverse =
      ["311", "465", "478", "542", "547", "569", "576", "583", "593", "595", "630"] ∧
    temporal3CStats.reviewRev.reverse =
      [("272", "s10_2_c_ii"), ("463", "s13_3"), ("480", "s69_5")] := by
  have ht := temporal_unpack temporal3C_summary
  exact ⟨ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    ht.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2⟩

/-! ## Appointed Days (`HKLaw.AppointedDays.Snapshot.headers` 2,277 & `rules` 458) -/

structure HeaderStats where
  rows : Nat
  lastCh : String
  lastHit : Bool
  chaptersRev : List String
  ordinanceLaw : Nat
  subsidiaryLaw : Nat
  bare : Nat
  citation : Nat
  mixed : Nat
  star : Nat
  absent : Nat
  unpaired : Nat
  pairedDate : Nat
  mixedRev : List String
  deriving Repr, DecidableEq

private def headerZero : HeaderStats :=
  ⟨0, "", false, [], 0, 0, 0, 0, 0, 0, 0, 0, 0, []⟩

private def headerStep (s : HeaderStats) (h : Header) : HeaderStats :=
  let sameCh := h.chapter == s.lastCh
  let hit := if sameCh then s.lastHit else isCohort3C h.chapter
  if !hit then
    if sameCh then s else { s with lastCh := h.chapter, lastHit := false }
  else
  let chs := if sameCh then s.chaptersRev else h.chapter :: s.chaptersRev
  { rows := s.rows + 1
    lastCh := h.chapter
    lastHit := true
    chaptersRev := chs
    ordinanceLaw := bump (h.law == .ordinance) s.ordinanceLaw
    subsidiaryLaw := bump (h.law == .subsidiary) s.subsidiaryLaw
    bare := bump (h.style == .bare) s.bare
    citation := bump (h.style == .citation) s.citation
    mixed := bump (h.style == .mixed) s.mixed
    star := bump (h.style == .star) s.star
    absent := bump (h.style == .absent) s.absent
    unpaired := bump (h.style == .unpaired) s.unpaired
    pairedDate := bump h.date.isSome s.pairedDate
    mixedRev := if h.style == .mixed then h.chapter :: s.mixedRev else s.mixedRev }

def header3CStats : HeaderStats :=
  HKLaw.AppointedDays.Snapshot.headers.foldl headerStep headerZero

structure HeaderSummary where
  rows : Nat
  distinctChapters : Nat
  ordinanceLaw : Nat
  subsidiaryLaw : Nat
  bare : Nat
  citation : Nat
  mixed : Nat
  star : Nat
  absent : Nat
  unpaired : Nat
  pairedDate : Nat
  mixedChapters : List String
  deriving Repr, DecidableEq

def HeaderStats.summary (s : HeaderStats) : HeaderSummary :=
  ⟨s.rows, (StrTree.ofList s.chaptersRev).size, s.ordinanceLaw, s.subsidiaryLaw,
   s.bare, s.citation, s.mixed, s.star, s.absent, s.unpaired, s.pairedDate,
   s.mixedRev.reverse⟩

theorem appointed3C_headers :
    HKLaw.AppointedDays.Snapshot.headers.length = 2277 ∧
    header3CStats.summary = ⟨352, 352, 352, 0, 167, 184, 1, 0, 0, 0, 352, ["509"]⟩ := by
  exact ⟨HKLaw.AppointedDays.Snapshot.headers_length, by decide +kernel⟩

structure RuleStats where
  targeted : Nat
  issued : Nat
  selfTargeted : Nat
  externalIssuer : Nat
  issuedOutside : Nat
  targetChaptersRev : List String
  sourceComparison : Nat
  sourceClause : Nat
  sourceNotice : Nat
  compChaptersRev : List String
  clauseChaptersRev : List String
  noticeChaptersRev : List String
  anchorPaired : Nat
  anchorMissing : Nat
  compBefore : Nat
  compAfter : Nat
  compFromDay : Nat
  compThrough : Nat
  routeBefore : Nat
  routeAfter : Nat
  routeFromDay : Nat
  routeThrough : Nat
  routeApplication : Nat
  routeGazette : Nat
  routeProclamation : Nat
  routePublication : Nat
  routeDeemed : Nat
  routeFollowing : Nat
  routeExpiry18 : Nat
  routeDependency : Nat
  routeSpecified : Nat
  routePostponable : Nat
  routeOther : Nat
  deriving Repr, DecidableEq

private def ruleZero : RuleStats :=
  ⟨0, 0, 0, 0, 0, [], 0, 0, 0, [], [], [], 0, 0,
   0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0⟩

private def isTrackedRoute : AppointedDays.Route → Bool
  | .before | .after | .fromDay | .through | .application | .gazette
  | .proclamation | .publication | .deemed | .following | .expiry18
  | .dependency | .specified | .postponable => true
  | _ => false

private def ruleStep (s : RuleStats) (r : Rule) : RuleStats :=
  let tIn := isCohort3C r.target.chapter
  let iIn := if r.issuer == r.target.chapter then tIn else isCohort3C r.issuer
  let s1 :=
    { s with
      issued := bump iIn s.issued
      issuedOutside := bump (iIn && !tIn) s.issuedOutside }
  if !tIn then s1 else
  let isSelf := r.issuer == r.target.chapter
  let isComp := r.source == .comparison
  let isClause := r.source == .clause
  let isNotice := r.source == .notice
  { s1 with
    targeted := s1.targeted + 1
    selfTargeted := bump isSelf s1.selfTargeted
    externalIssuer := bump (!isSelf) s1.externalIssuer
    targetChaptersRev := r.target.chapter :: s1.targetChaptersRev
    sourceComparison := bump isComp s1.sourceComparison
    sourceClause := bump isClause s1.sourceClause
    sourceNotice := bump isNotice s1.sourceNotice
    compChaptersRev := if isComp then r.target.chapter :: s1.compChaptersRev else s1.compChaptersRev
    clauseChaptersRev := if isClause then r.target.chapter :: s1.clauseChaptersRev else s1.clauseChaptersRev
    noticeChaptersRev := if isNotice then r.target.chapter :: s1.noticeChaptersRev else s1.noticeChaptersRev
    anchorPaired := bump r.anchor.isSome s1.anchorPaired
    anchorMissing := bump r.anchor.isNone s1.anchorMissing
    compBefore := bump (isComp && r.route == .before) s1.compBefore
    compAfter := bump (isComp && r.route == .after) s1.compAfter
    compFromDay := bump (isComp && r.route == .fromDay) s1.compFromDay
    compThrough := bump (isComp && r.route == .through) s1.compThrough
    routeBefore := bump (r.route == .before) s1.routeBefore
    routeAfter := bump (r.route == .after) s1.routeAfter
    routeFromDay := bump (r.route == .fromDay) s1.routeFromDay
    routeThrough := bump (r.route == .through) s1.routeThrough
    routeApplication := bump (r.route == .application) s1.routeApplication
    routeGazette := bump (r.route == .gazette) s1.routeGazette
    routeProclamation := bump (r.route == .proclamation) s1.routeProclamation
    routePublication := bump (r.route == .publication) s1.routePublication
    routeDeemed := bump (r.route == .deemed) s1.routeDeemed
    routeFollowing := bump (r.route == .following) s1.routeFollowing
    routeExpiry18 := bump (r.route == .expiry18) s1.routeExpiry18
    routeDependency := bump (r.route == .dependency) s1.routeDependency
    routeSpecified := bump (r.route == .specified) s1.routeSpecified
    routePostponable := bump (r.route == .postponable) s1.routePostponable
    routeOther := bump (!isTrackedRoute r.route) s1.routeOther }

def rule3CStats : RuleStats :=
  HKLaw.AppointedDays.Snapshot.rules.foldl ruleStep ruleZero

def rule3CTargetChapters : StrTree :=
  StrTree.ofList rule3CStats.targetChaptersRev

structure RuleSummary where
  targeted : Nat
  issued : Nat
  selfTargeted : Nat
  externalIssuer : Nat
  issuedOutside : Nat
  targetChapters : Nat
  sourceComparison : Nat
  sourceClause : Nat
  sourceNotice : Nat
  compChapters : Nat
  clauseChapters : Nat
  noticeChapters : Nat
  anchorPaired : Nat
  anchorMissing : Nat
  compBefore : Nat
  compAfter : Nat
  compFromDay : Nat
  compThrough : Nat
  routeBefore : Nat
  routeAfter : Nat
  routeFromDay : Nat
  routeThrough : Nat
  routeApplication : Nat
  routeGazette : Nat
  routeProclamation : Nat
  routePublication : Nat
  routeDeemed : Nat
  routeFollowing : Nat
  routeExpiry18 : Nat
  routeDependency : Nat
  routeSpecified : Nat
  routePostponable : Nat
  routeOther : Nat
  deriving Repr, DecidableEq

def RuleStats.summary (s : RuleStats) : RuleSummary :=
  ⟨s.targeted, s.issued, s.selfTargeted, s.externalIssuer, s.issuedOutside,
   (StrTree.ofList s.targetChaptersRev).size,
   s.sourceComparison, s.sourceClause, s.sourceNotice,
   (StrTree.ofList s.compChaptersRev).size,
   (StrTree.ofList s.clauseChaptersRev).size,
   (StrTree.ofList s.noticeChaptersRev).size,
   s.anchorPaired, s.anchorMissing,
   s.compBefore, s.compAfter, s.compFromDay, s.compThrough,
   s.routeBefore, s.routeAfter, s.routeFromDay, s.routeThrough, s.routeApplication,
   s.routeGazette, s.routeProclamation, s.routePublication, s.routeDeemed,
   s.routeFollowing, s.routeExpiry18, s.routeDependency, s.routeSpecified,
   s.routePostponable, s.routeOther⟩

private theorem rule_unpack {s : RuleStats} {t : RuleSummary} (h : s.summary = t) :
    s.targeted = t.targeted ∧ s.issued = t.issued ∧ s.selfTargeted = t.selfTargeted ∧
    s.externalIssuer = t.externalIssuer ∧ s.issuedOutside = t.issuedOutside ∧
    (StrTree.ofList s.targetChaptersRev).size = t.targetChapters ∧
    s.sourceComparison = t.sourceComparison ∧ s.sourceClause = t.sourceClause ∧
    s.sourceNotice = t.sourceNotice ∧
    (StrTree.ofList s.compChaptersRev).size = t.compChapters ∧
    (StrTree.ofList s.clauseChaptersRev).size = t.clauseChapters ∧
    (StrTree.ofList s.noticeChaptersRev).size = t.noticeChapters ∧
    s.anchorPaired = t.anchorPaired ∧ s.anchorMissing = t.anchorMissing ∧
    s.compBefore = t.compBefore ∧ s.compAfter = t.compAfter ∧
    s.compFromDay = t.compFromDay ∧ s.compThrough = t.compThrough ∧
    s.routeBefore = t.routeBefore ∧ s.routeAfter = t.routeAfter ∧
    s.routeFromDay = t.routeFromDay ∧ s.routeThrough = t.routeThrough ∧
    s.routeApplication = t.routeApplication ∧ s.routeGazette = t.routeGazette ∧
    s.routeProclamation = t.routeProclamation ∧ s.routePublication = t.routePublication ∧
    s.routeDeemed = t.routeDeemed ∧ s.routeFollowing = t.routeFollowing ∧
    s.routeExpiry18 = t.routeExpiry18 ∧ s.routeDependency = t.routeDependency ∧
    s.routeSpecified = t.routeSpecified ∧ s.routePostponable = t.routePostponable ∧
    s.routeOther = t.routeOther := by
  subst h
  simp [RuleStats.summary]

theorem appointed3C_rules_summary :
    rule3CStats.summary =
      ⟨126, 117, 117, 9, 0,
       67,
       93, 24, 9,
       53, 14, 1,
       108, 18,
       62, 19, 11, 1,
       62, 19, 13, 1, 9, 9, 6, 1, 1, 1, 1, 1, 1, 1, 0⟩ := by
  decide +kernel

theorem appointed3C_rules_totals :
    HKLaw.AppointedDays.Snapshot.rules.length = 458 ∧
    rule3CStats.targeted = 126 ∧
    rule3CStats.issued = 117 ∧
    rule3CStats.selfTargeted = 117 ∧
    rule3CStats.externalIssuer = 9 ∧
    rule3CStats.issuedOutside = 0 ∧
    rule3CTargetChapters.size = 67 ∧
    rule3CStats.sourceComparison = 93 ∧
    rule3CStats.sourceClause = 24 ∧
    rule3CStats.sourceNotice = 9 ∧
    rule3CStats.anchorPaired = 108 ∧
    rule3CStats.anchorMissing = 18 := by
  have h := rule_unpack appointed3C_rules_summary
  exact ⟨HKLaw.AppointedDays.Snapshot.rules_length,
    h.1, h.2.1, h.2.2.1, h.2.2.2.1, h.2.2.2.2.1, h.2.2.2.2.2.1,
    h.2.2.2.2.2.2.1, h.2.2.2.2.2.2.2.1, h.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.1, h.2.2.2.2.2.2.2.2.2.2.2.2.2.1⟩

theorem appointed3C_comparison_routes :
    rule3CStats.sourceComparison = 93 ∧
    (StrTree.ofList rule3CStats.compChaptersRev).size = 53 ∧
    rule3CStats.compBefore = 62 ∧
    rule3CStats.compAfter = 19 ∧
    rule3CStats.compFromDay = 11 ∧
    rule3CStats.compThrough = 1 := by
  have h := rule_unpack appointed3C_rules_summary
  exact ⟨h.2.2.2.2.2.2.1, h.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1, h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1, h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1⟩

theorem appointed3C_all_routes :
    rule3CStats.routeBefore = 62 ∧ rule3CStats.routeAfter = 19 ∧
    rule3CStats.routeFromDay = 13 ∧ rule3CStats.routeThrough = 1 ∧
    rule3CStats.routeApplication = 9 ∧ rule3CStats.routeGazette = 9 ∧
    rule3CStats.routeProclamation = 6 ∧ rule3CStats.routePublication = 1 ∧
    rule3CStats.routeDeemed = 1 ∧ rule3CStats.routeFollowing = 1 ∧
    rule3CStats.routeExpiry18 = 1 ∧ rule3CStats.routeDependency = 1 ∧
    rule3CStats.routeSpecified = 1 ∧ rule3CStats.routePostponable = 1 ∧
    rule3CStats.routeOther = 0 := by
  have h := rule_unpack appointed3C_rules_summary
  exact ⟨h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2⟩

theorem appointed3C_external_notices_cap354 :
    (HKLaw.AppointedDays.Snapshot.rules.filter (fun r =>
      isCohort3C r.target.chapter && r.issuer != r.target.chapter)).all (fun r =>
        r.target.chapter == "354" && r.law == .subsidiary &&
        r.source == .notice && r.route == .application) = true ∧
    (HKLaw.AppointedDays.Snapshot.rules.filter (fun r =>
      isCohort3C r.target.chapter && r.issuer != r.target.chapter)).map (·.issuer) =
      ["354E", "354E", "354E", "354F", "354F", "354F", "354Q", "354R", "354W"] := by
  decide +kernel

/-! ## Qualifications (`HKLaw.Qualifications.inventory`, 127 rows) -/

structure QualStats where
  rows : Nat
  chaptersRev : List String
  kTransition : Nat
  kExternalTransition : Nat
  kPartialAddition : Nat
  kPartialAmendment : Nat
  kPendingPart : Nat
  kPendingWhole : Nat
  kExternalPending : Nat
  kSuspension : Nat
  kEndedSuspension : Nat
  kProceeding : Nat
  kLand : Nat
  kTransfer : Nat
  kResidential : Nat
  kDesertion : Nat
  kMarriage : Nat
  kAccident : Nat
  kStruckOff : Nat
  kExceptConnection : Nat
  kOnlyConnection : Nat
  eBothCues : Nat
  eSingleCue : Nat
  eEnglishNoteOnly : Nat
  rReadSaving : Nat
  rReadCommencement : Nat
  rTraceMarker : Nat
  rTraceOrders : Nat
  rTraceHistory : Nat
  rTestConditions : Nat
  singleCueRev : List (String × String)
  in3BRows : Nat
  otherRows : Nat
  deriving Repr, DecidableEq

private def qualZero : QualStats :=
  ⟨0, [],
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0,
   0, 0, 0, 0, 0, 0,
   [], 0, 0⟩

private def qualStep (s : QualStats) (a : Qualifications.Annotation) : QualStats :=
  if !isCohort3C a.chapter then
    if flagship3BTree.contains a.chapter then { s with in3BRows := s.in3BRows + 1 }
    else { s with otherRows := s.otherRows + 1 }
  else
  let rv := Qualifications.review a.kind
  { rows := s.rows + 1
    chaptersRev := a.chapter :: s.chaptersRev
    kTransition := bump (a.kind == .transition) s.kTransition
    kExternalTransition := bump (a.kind == .externalTransition) s.kExternalTransition
    kPartialAddition := bump (a.kind == .partialAddition) s.kPartialAddition
    kPartialAmendment := bump (a.kind == .partialAmendment) s.kPartialAmendment
    kPendingPart := bump (a.kind == .pendingPart) s.kPendingPart
    kPendingWhole := bump (a.kind == .pendingWhole) s.kPendingWhole
    kExternalPending := bump (a.kind == .externalPending) s.kExternalPending
    kSuspension := bump (a.kind == .suspension) s.kSuspension
    kEndedSuspension := bump (a.kind == .endedSuspension) s.kEndedSuspension
    kProceeding := bump (a.kind == .proceeding) s.kProceeding
    kLand := bump (a.kind == .land) s.kLand
    kTransfer := bump (a.kind == .transfer) s.kTransfer
    kResidential := bump (a.kind == .residential) s.kResidential
    kDesertion := bump (a.kind == .desertion) s.kDesertion
    kMarriage := bump (a.kind == .marriage) s.kMarriage
    kAccident := bump (a.kind == .accident) s.kAccident
    kStruckOff := bump (a.kind == .struckOff) s.kStruckOff
    kExceptConnection := bump (a.kind == .exceptConnection) s.kExceptConnection
    kOnlyConnection := bump (a.kind == .onlyConnection) s.kOnlyConnection
    eBothCues := bump (a.evidence == .bothCues) s.eBothCues
    eSingleCue := bump (a.evidence == .singleCue) s.eSingleCue
    eEnglishNoteOnly := bump (a.evidence == .englishNoteOnly) s.eEnglishNoteOnly
    rReadSaving := bump (rv == .readSaving) s.rReadSaving
    rReadCommencement := bump (rv == .readCommencement) s.rReadCommencement
    rTraceMarker := bump (rv == .traceMarker) s.rTraceMarker
    rTraceOrders := bump (rv == .traceOrders) s.rTraceOrders
    rTraceHistory := bump (rv == .traceHistory) s.rTraceHistory
    rTestConditions := bump (rv == .testConditions) s.rTestConditions
    singleCueRev := if a.evidence == .singleCue then (a.chapter, a.sectionKey) :: s.singleCueRev else s.singleCueRev
    in3BRows := s.in3BRows
    otherRows := s.otherRows }

def qual3CStats : QualStats :=
  HKLaw.Qualifications.inventory.foldl qualStep qualZero

def qual3CChapters : StrTree :=
  StrTree.ofList qual3CStats.chaptersRev

structure QualSummary where
  rows : Nat
  distinctChapters : Nat
  kTransition : Nat
  kExternalTransition : Nat
  kPartialAddition : Nat
  kPartialAmendment : Nat
  kPendingPart : Nat
  kPendingWhole : Nat
  kExternalPending : Nat
  kSuspension : Nat
  kEndedSuspension : Nat
  kProceeding : Nat
  kLand : Nat
  kTransfer : Nat
  kResidential : Nat
  kDesertion : Nat
  kMarriage : Nat
  kAccident : Nat
  kStruckOff : Nat
  kExceptConnection : Nat
  kOnlyConnection : Nat
  eBothCues : Nat
  eSingleCue : Nat
  eEnglishNoteOnly : Nat
  rReadSaving : Nat
  rReadCommencement : Nat
  rTraceMarker : Nat
  rTraceOrders : Nat
  rTraceHistory : Nat
  rTestConditions : Nat
  singleCues : List (String × String)
  in3BRows : Nat
  otherRows : Nat
  deriving Repr, DecidableEq

def QualStats.summary (s : QualStats) : QualSummary :=
  ⟨s.rows, (StrTree.ofList s.chaptersRev).size,
   s.kTransition, s.kExternalTransition, s.kPartialAddition, s.kPartialAmendment,
   s.kPendingPart, s.kPendingWhole, s.kExternalPending, s.kSuspension,
   s.kEndedSuspension, s.kProceeding, s.kLand, s.kTransfer, s.kResidential,
   s.kDesertion, s.kMarriage, s.kAccident, s.kStruckOff, s.kExceptConnection,
   s.kOnlyConnection,
   s.eBothCues, s.eSingleCue, s.eEnglishNoteOnly,
   s.rReadSaving, s.rReadCommencement, s.rTraceMarker, s.rTraceOrders,
   s.rTraceHistory, s.rTestConditions,
   s.singleCueRev.reverse, s.in3BRows, s.otherRows⟩

private theorem qual_unpack {s : QualStats} {t : QualSummary} (h : s.summary = t) :
    s.rows = t.rows ∧ (StrTree.ofList s.chaptersRev).size = t.distinctChapters ∧
    s.kTransition = t.kTransition ∧ s.kExternalTransition = t.kExternalTransition ∧
    s.kPartialAddition = t.kPartialAddition ∧ s.kPartialAmendment = t.kPartialAmendment ∧
    s.kPendingPart = t.kPendingPart ∧ s.kPendingWhole = t.kPendingWhole ∧
    s.kExternalPending = t.kExternalPending ∧ s.kSuspension = t.kSuspension ∧
    s.kEndedSuspension = t.kEndedSuspension ∧ s.kProceeding = t.kProceeding ∧
    s.kLand = t.kLand ∧ s.kTransfer = t.kTransfer ∧ s.kResidential = t.kResidential ∧
    s.kDesertion = t.kDesertion ∧ s.kMarriage = t.kMarriage ∧ s.kAccident = t.kAccident ∧
    s.kStruckOff = t.kStruckOff ∧ s.kExceptConnection = t.kExceptConnection ∧
    s.kOnlyConnection = t.kOnlyConnection ∧
    s.eBothCues = t.eBothCues ∧ s.eSingleCue = t.eSingleCue ∧
    s.eEnglishNoteOnly = t.eEnglishNoteOnly ∧
    s.rReadSaving = t.rReadSaving ∧ s.rReadCommencement = t.rReadCommencement ∧
    s.rTraceMarker = t.rTraceMarker ∧ s.rTraceOrders = t.rTraceOrders ∧
    s.rTraceHistory = t.rTraceHistory ∧ s.rTestConditions = t.rTestConditions ∧
    s.singleCueRev.reverse = t.singleCues ∧
    s.in3BRows = t.in3BRows ∧ s.otherRows = t.otherRows := by
  subst h
  simp [QualStats.summary]

theorem qual3C_summary :
    qual3CStats.summary =
      ⟨71, 31,
       18, 1, 14, 5, 6, 1, 0, 3, 1, 3, 0, 17, 0, 1, 1, 0, 0, 0, 0,
       69, 2, 0,
       19, 19, 7, 3, 1, 22,
       [("179", "s20"), ("25", "s23")],
       6, 50⟩ := by
  decide +kernel

theorem qual3C_overview :
    HKLaw.Qualifications.inventory.length = 127 ∧
    qual3CStats.rows = 71 ∧
    qual3CChapters.size = 31 ∧
    qual3CStats.in3BRows = 6 ∧
    qual3CStats.otherRows = 50 := by
  have h := qual_unpack qual3C_summary
  exact ⟨HKLaw.Qualifications.reviewed.1, h.1, h.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2⟩

theorem qual3C_kinds :
    qual3CStats.kTransition = 18 ∧ qual3CStats.kExternalTransition = 1 ∧
    qual3CStats.kPartialAddition = 14 ∧ qual3CStats.kPartialAmendment = 5 ∧
    qual3CStats.kPendingPart = 6 ∧ qual3CStats.kPendingWhole = 1 ∧
    qual3CStats.kExternalPending = 0 ∧ qual3CStats.kSuspension = 3 ∧
    qual3CStats.kEndedSuspension = 1 ∧ qual3CStats.kProceeding = 3 ∧
    qual3CStats.kLand = 0 ∧ qual3CStats.kTransfer = 17 ∧
    qual3CStats.kResidential = 0 ∧ qual3CStats.kDesertion = 1 ∧
    qual3CStats.kMarriage = 1 ∧ qual3CStats.kAccident = 0 ∧
    qual3CStats.kStruckOff = 0 ∧ qual3CStats.kExceptConnection = 0 ∧
    qual3CStats.kOnlyConnection = 0 := by
  have h := qual_unpack qual3C_summary
  exact ⟨h.2.2.1, h.2.2.2.1, h.2.2.2.2.1, h.2.2.2.2.2.1, h.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.1, h.2.2.2.2.2.2.2.2.1, h.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.1, h.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.1, h.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1, h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1, h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1, h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1⟩

theorem qual3C_evidence_and_review :
    qual3CStats.eBothCues = 69 ∧
    qual3CStats.eSingleCue = 2 ∧
    qual3CStats.eEnglishNoteOnly = 0 ∧
    qual3CStats.singleCueRev.reverse = [("179", "s20"), ("25", "s23")] ∧
    qual3CStats.rReadSaving = 19 ∧
    qual3CStats.rReadCommencement = 19 ∧
    qual3CStats.rTraceMarker = 7 ∧
    qual3CStats.rTraceOrders = 3 ∧
    qual3CStats.rTraceHistory = 1 ∧
    qual3CStats.rTestConditions = 22 := by
  have h := qual_unpack qual3C_summary
  exact ⟨h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1⟩

/-! ## Kernel-checked BST and length invariants for every `StrTree` -/

private def treesCheck : Bool :=
  flagship3BTree.isBST none none &&
  fineChapterTree.isBST none none &&
  cohort3CTree.isBST none none &&
  temporal3CChapters.isBST none none &&
  (StrTree.ofList header3CStats.chaptersRev).isBST none none &&
  rule3CTargetChapters.isBST none none &&
  (StrTree.ofList rule3CStats.compChaptersRev).isBST none none &&
  (StrTree.ofList rule3CStats.clauseChaptersRev).isBST none none &&
  (StrTree.ofList rule3CStats.noticeChaptersRev).isBST none none &&
  qual3CChapters.isBST none none &&
  decide (flagship3BChapters.length < 4096) &&
  decide (fineChapterDedup.length < 4096) &&
  decide (cohort3CChapters.length < 4096) &&
  decide (temporal3CStats.chaptersRev.length < 4096) &&
  decide (header3CStats.chaptersRev.length < 4096) &&
  decide (rule3CStats.targetChaptersRev.length < 4096) &&
  decide (rule3CStats.compChaptersRev.length < 4096) &&
  decide (rule3CStats.clauseChaptersRev.length < 4096) &&
  decide (rule3CStats.noticeChaptersRev.length < 4096) &&
  decide (qual3CStats.chaptersRev.length < 4096) &&
  (flagship3BTree.size == 30) &&
  (fineChapterTree.size == 778) &&
  (cohort3CTree.size == 352)

private theorem treesCheck_ok : treesCheck = true := by decide +kernel

/-- Kernel-checked BST and `< 4096` input-length invariants for all 10
balanced `StrTree`s (3 cohort trees and 7 study-chapter trees), formally
linking `StrTree.contains_iff_mem`, `StrTree.toList_nodup`, and
`StrTree.mem_ofList` to every underlying source chapter list. -/
theorem trees_valid :
    flagship3BTree.isBST none none = true ∧
    fineChapterTree.isBST none none = true ∧
    cohort3CTree.isBST none none = true ∧
    temporal3CChapters.isBST none none = true ∧
    (StrTree.ofList header3CStats.chaptersRev).isBST none none = true ∧
    rule3CTargetChapters.isBST none none = true ∧
    (StrTree.ofList rule3CStats.compChaptersRev).isBST none none = true ∧
    (StrTree.ofList rule3CStats.clauseChaptersRev).isBST none none = true ∧
    (StrTree.ofList rule3CStats.noticeChaptersRev).isBST none none = true ∧
    qual3CChapters.isBST none none = true ∧
    flagship3BTree.size = 30 ∧
    fineChapterTree.size = 778 ∧
    cohort3CTree.size = 352 ∧
    (∀ s, flagship3BTree.contains s = true ↔ s ∈ flagship3BChapters) ∧
    (∀ s, fineChapterTree.contains s = true ↔ s ∈ fineChapterDedup) ∧
    (∀ s, cohort3CTree.contains s = true ↔ s ∈ cohort3CChapters) ∧
    (∀ s, temporal3CChapters.contains s = true ↔ s ∈ temporal3CStats.chaptersRev) ∧
    (∀ s, (StrTree.ofList header3CStats.chaptersRev).contains s = true ↔ s ∈ header3CStats.chaptersRev) ∧
    (∀ s, rule3CTargetChapters.contains s = true ↔ s ∈ rule3CStats.targetChaptersRev) ∧
    (∀ s, (StrTree.ofList rule3CStats.compChaptersRev).contains s = true ↔ s ∈ rule3CStats.compChaptersRev) ∧
    (∀ s, (StrTree.ofList rule3CStats.clauseChaptersRev).contains s = true ↔ s ∈ rule3CStats.clauseChaptersRev) ∧
    (∀ s, (StrTree.ofList rule3CStats.noticeChaptersRev).contains s = true ↔ s ∈ rule3CStats.noticeChaptersRev) ∧
    (∀ s, qual3CChapters.contains s = true ↔ s ∈ qual3CStats.chaptersRev) := by
  have hc := treesCheck_ok
  simp only [treesCheck, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at hc
  rcases hc with
    ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩, h7⟩, h8⟩, h9⟩, h10⟩,
     hl1⟩, hl2⟩, hl3⟩, hl4⟩, hl5⟩, hl6⟩, hl7⟩, hl8⟩, hl9⟩, hl10⟩,
     hs1⟩, hs2⟩, hs3⟩
  refine ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, hs1, hs2, hs3, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro s; exact (StrTree.contains_iff_mem h1 s).trans (StrTree.mem_ofList hl1 s)
  · intro s; exact (StrTree.contains_iff_mem h2 s).trans (StrTree.mem_ofList hl2 s)
  · intro s; exact (StrTree.contains_iff_mem h3 s).trans (StrTree.mem_ofList hl3 s)
  · intro s; exact (StrTree.contains_iff_mem h4 s).trans (StrTree.mem_ofList hl4 s)
  · intro s; exact (StrTree.contains_iff_mem h5 s).trans (StrTree.mem_ofList hl5 s)
  · intro s; exact (StrTree.contains_iff_mem h6 s).trans (StrTree.mem_ofList hl6 s)
  · intro s; exact (StrTree.contains_iff_mem h7 s).trans (StrTree.mem_ofList hl7 s)
  · intro s; exact (StrTree.contains_iff_mem h8 s).trans (StrTree.mem_ofList hl8 s)
  · intro s; exact (StrTree.contains_iff_mem h9 s).trans (StrTree.mem_ofList hl9 s)
  · intro s; exact (StrTree.contains_iff_mem h10 s).trans (StrTree.mem_ofList hl10 s)

/-! ## Cross-study overlap across all 352 `3C` chapters -/

structure OverlapStats where
  inAny : Nat
  inNone : Nat
  inAllThree : Nat
  tpAndQual : Nat
  tpAndApRule : Nat
  qualAndApRule : Nat
  allThreeRev : List String
  deriving Repr, DecidableEq

private def overlapZero : OverlapStats := ⟨0, 0, 0, 0, 0, 0, []⟩

def overlap3CStats : OverlapStats :=
  cohort3CChapters.foldl (fun s ch =>
    let hasTp := temporal3CChapters.contains ch
    let hasQ := qual3CChapters.contains ch
    let hasAp := rule3CTargetChapters.contains ch
    { inAny := bump (hasTp || hasQ || hasAp) s.inAny
      inNone := bump (!(hasTp || hasQ || hasAp)) s.inNone
      inAllThree := bump (hasTp && hasQ && hasAp) s.inAllThree
      tpAndQual := bump (hasTp && hasQ) s.tpAndQual
      tpAndApRule := bump (hasTp && hasAp) s.tpAndApRule
      qualAndApRule := bump (hasQ && hasAp) s.qualAndApRule
      allThreeRev := if hasTp && hasQ && hasAp then ch :: s.allThreeRev else s.allThreeRev })
    overlapZero

theorem cross3C_coverage_overlap :
    overlap3CStats.inAny = 241 ∧
    overlap3CStats.inNone = 111 ∧
    overlap3CStats.inAllThree = 11 ∧
    overlap3CStats.tpAndQual = 22 ∧
    overlap3CStats.tpAndApRule = 46 ∧
    overlap3CStats.qualAndApRule = 14 ∧
    overlap3CStats.allThreeRev.reverse =
      ["56", "104", "109", "279", "360", "365", "380", "400", "463", "465", "484"] := by
  decide +kernel

end HKLaw.Tier3COffenceOrdTemporalQualLedger
