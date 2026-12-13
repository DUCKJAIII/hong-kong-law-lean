import HKLaw.CharterEconomy
import HKLaw.CharterGovernment
import HKLaw.CharterRights

/-!
# Basic Law rule inventory and the effect of incomplete evidence

Coverage is a theorem about identifiers in the actual lists. It is independent
of the much stronger claim that all meanings of those articles were captured.
The stability theorem is conditional on preserving each known observation under
the same legal reading, person, event, office, time and version.
-/
namespace HKLaw.Charter

def basicLaw : List Rule := rights ++ government ++ economy

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem basicLaw_ids :
    (basicLaw.map Rule.article).eraseDups = List.range' 1 160 := by decide +kernel

/-- Every article number in the source index has at least one formal reading,
and no reading in this list refers to an article outside that interval. -/
theorem represented_iff (a : Nat) :
    (∃ r ∈ basicLaw, r.article = a) ↔ 1 ≤ a ∧ a ≤ 160 := by
  rw [← List.mem_map (f := Rule.article), ← List.mem_eraseDups, basicLaw_ids,
    List.mem_range'_1]
  omega

def Refines {α : Type} (a b : Option α) : Prop := a = none ∨ a = b

def World.extendsKnown (v w : World) : Prop :=
  (∀ k, Refines (unique? w.facts k) (unique? v.facts k)) ∧
  (∀ k, Refines (unique? w.numbers k) (unique? v.numbers k))

theorem Refines.map {α β : Type} {x y : Option α} (h : Refines x y) (f : α → β) :
    Refines (x.map f) (y.map f) := by
  rcases h with rfl | rfl
  · exact .inl rfl
  · exact .inr rfl

private theorem pairs {a a' b b' : Option Bool} (ha : Refines a a') (hb : Refines b b') :
    Refines (conj a b) (conj a' b') ∧ Refines (disj a b) (disj a' b') := by
  rcases ha with rfl | rfl <;> rcases hb with rfl | rfl
  · exact ⟨.inl rfl, .inl rfl⟩
  · cases b with
    | none => exact ⟨.inl rfl, .inl rfl⟩
    | some b => cases b <;> cases a' <;> simp [conj, disj, Refines] <;> grind
  · cases a with
    | none => exact ⟨.inl rfl, .inl rfl⟩
    | some a => cases a <;> cases b' <;> simp [conj, disj, Refines] <;> grind
  · exact ⟨.inr rfl, .inr rfl⟩

private theorem preserveRatio (p q : Nat) (f : Nat → Nat → Bool)
    {x x' y y' : Option Nat} (h : Refines x x') (k : Refines y y') :
    Refines (ratio x y p q f) (ratio x' y' p q f) := by
  rcases h with rfl | rfl
  · exact .inl rfl
  · rcases k with rfl | rfl
    · cases x <;> exact .inl rfl
    · exact .inr rfl

private theorem preserveSum (ks : List String) {w v : World} (e : v.extendsKnown w) :
    Refines (sumKnown w ks) (sumKnown v ks) := by
  induction ks with
  | nil => exact .inr rfl
  | cons k ks ih =>
    obtain a | a := e.2 k
    · left; simp [sumKnown, a]
    rcases ih with b | b
    · left; simp [sumKnown, b]
    · right; simp only [sumKnown, a, b]

theorem Guard.extendsKnown (g : Guard) {w v : World} (e : v.extendsKnown w) :
    Refines (g.eval w) (g.eval v) := by
  induction g with
  | no | yes => exact .inr rfl
  | fact k => exact e.1 k
  | neg g ih => exact ih.map (!·)
  | both _ _ a b => exact (pairs a b).1
  | either _ _ a b => exact (pairs a b).2
  | atLeast k n => exact (e.2 k).map (fun x => decide (n ≤ x))
  | atMost k n => exact (e.2 k).map (fun x => decide (x ≤ n))
  | equalTo k n => exact (e.2 k).map (· == n)
  | share k d p q => exact preserveRatio p q (fun x y => decide (x ≥ y)) (e.2 k) (e.2 d)
  | atMostShare k d p q => exact preserveRatio p q (fun x y => decide (x ≤ y)) (e.2 k) (e.2 d)
  | majority k d => exact preserveRatio 1 2 (fun x y => decide (x > y)) (e.2 k) (e.2 d)
  | sumEq n keys =>
    obtain a | a := e.2 n
    · left; simp [Guard.eval, equalKnown, a]
    obtain b | b := preserveSum keys e
    · left; simp [Guard.eval, equalKnown, b]
    · right; simp only [Guard.eval, a, b]

/-- A determinate result cannot be reversed by adding only unknown inputs.
Revising a known premise, interpretation or version is a different operation. -/
theorem Rule.stable (r : Rule) {w v : World} (e : v.extendsKnown w)
    (h : r.eval w ≠ .unknown) : r.eval v = r.eval w := by
  obtain a | a := r.trigger.extendsKnown e
  · simp [Rule.eval, a, outcome] at h
  obtain b | b := r.exception.extendsKnown e
  · unfold Rule.eval at h ⊢
    rw [a, b] at h
    rw [a, b]
    cases ht : r.trigger.eval v with
    | none => rfl
    | some x =>
      rw [ht] at h
      cases x <;> simp_all [outcome]
  · simp only [Rule.eval, a, b]

end HKLaw.Charter
