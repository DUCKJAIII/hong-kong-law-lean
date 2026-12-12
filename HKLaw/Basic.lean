import Std

/-!
# The objects in the Hong Kong Basic Law index

A target is qualified by instrument and level. In particular, Article 31 of
the PRC Constitution is not Article 31 of the Basic Law. A reference points
to a text. Its legal function is a separate, reviewable hypothesis.
-/

namespace HKLaw

inductive Target where
  | article (number : Nat)
  | paragraph (articleNumber number : Nat)
  | category (articleNumber paragraphNumber number : Nat)
  | chapter (number : Nat)
  | annex (number : Nat)
  | constitution (number : Nat)
  deriving Repr, DecidableEq, BEq

/-- Function of a cross-reference in context. These are research labels. -/
inductive Role where
  | ground
  | consequence
  | scope
  | procedure
  | exceptionRule
  | constraint
  | authority
  | definition
  | mixed
  | review
  deriving Repr, DecidableEq, BEq

structure Citation where
  source : Nat
  target : Target
  mentionsEN : Nat
  mentionsTC : Nat
  role : Role
  deriving Repr, DecidableEq, BEq

def validArticle (n : Nat) : Bool := decide (1 ≤ n ∧ n ≤ 160)

/-- An internal partition. Check that the article exists before looking up a chapter. -/
private def chapterNumber (n : Nat) : Nat :=
  if n ≤ 11 then 1
  else if n ≤ 23 then 2
  else if n ≤ 42 then 3
  else if n ≤ 104 then 4
  else if n ≤ 135 then 5
  else if n ≤ 149 then 6
  else if n ≤ 157 then 7
  else if n ≤ 159 then 8
  else 9

def chapterOf (n : Nat) : Option Nat :=
  if validArticle n then some (chapterNumber n) else none

/-- Explicit whitelist for the only paragraph targets in this snapshot.
    No inference about arbitrary paragraph numbers is made. -/
def indexedParagraph (a p : Nat) : Bool :=
  p == 1 && (a == 39 || a == 53 || a == 132)

inductive Resolution where
  | indexed
  | external
  | missing
  deriving Repr, DecidableEq, BEq

def resolve (t : Target) : Resolution :=
  match t with
  | .constitution _ => .external
  | .article n => if validArticle n then .indexed else .missing
  | .paragraph a p => if indexedParagraph a p then .indexed else .missing
  | .category a p n => if a = 24 ∧ p = 2 ∧ 1 ≤ n ∧ n ≤ 6 then .indexed else .missing
  | .chapter n => if 1 ≤ n ∧ n ≤ 9 then .indexed else .missing
  | .annex n => if 1 ≤ n ∧ n ≤ 3 then .indexed else .missing

def Citation.inScope (c : Citation) : Bool :=
  validArticle c.source && resolve c.target != .missing

def Citation.bilingual (c : Citation) : Bool :=
  decide (0 < c.mentionsEN ∧ 0 < c.mentionsTC)

theorem chapter_exists_iff (n : Nat) :
    (chapterOf n).isSome = true ↔ 1 ≤ n ∧ n ≤ 160 := by
  unfold chapterOf
  split <;> simp_all [validArticle]

theorem article_resolves_iff (n : Nat) :
    resolve (.article n) = .indexed ↔ 1 ≤ n ∧ n ≤ 160 := by
  simp only [resolve]
  split <;> simp_all [validArticle]

theorem external_ne_internal (n : Nat) :
    resolve (.constitution n) ≠ resolve (.article n) := by
  simp only [resolve]
  split <;> decide

end HKLaw
