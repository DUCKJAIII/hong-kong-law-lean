import HKLaw.ExchangeData
import HKLaw.Paired

/-!
# Ten paired bilingual citation review cases · 十宗中英雙語提述覆核個案

See docs/PAIRED.md and results/paired-review.tsv for the 7 December 2026 HKeL
release (`a06088fd2679d2bf48262ac6`). Each entry links directly to its frozen
`HKLaw.Exchange.Snapshot` witness and records the primary review category.
No language receives mechanical priority.
-/

namespace HKLaw.PairedReview
open HKLaw.Exchange
open HKLaw.Exchange.Snapshot

inductive Category where
  | address
  | level
  | historical
  | glyph
  deriving Repr, DecidableEq, BEq

def allCategories : List Category :=
  [.address, .level, .historical, .glyph]

inductive LanguageSide where
  | english
  | chinese
  deriving Repr, DecidableEq, BEq

structure ReviewedPair where
  witness : Witness
  category : Category
  enRef : String
  tcRef : String

def reviewed : List ReviewedPair := [
  ⟨cap290_s28_1_b, .address, "27A(3)", "27(3)"⟩,
  ⟨cap622_s619_6_b, .address, "481(1)", "483(1)"⟩,
  ⟨cap375_s2_2_a_1, .level, "(4)", "4"⟩,
  ⟨cap7_s141_2, .historical, "3(b)", "3(a)"⟩,
  ⟨cap113_s11_5, .glyph, "5(1)", "5(l)"⟩,
  ⟨cap6_s129_3, .glyph, "(1)(i)", "(l)(i)"⟩,
  ⟨cap6_s129_4, .glyph, "(1)(i)", "(l)(i)"⟩,
  ⟨cap51D_s28_1_a_i, .glyph, "7(l)(a)", "7(1)(a)"⟩,
  ⟨cap51D_s28_2_b_i, .glyph, "7(l)(a)", "7(1)(a)"⟩,
  ⟨cap51D_s28_2_b_iii, .glyph, "26(l)(a)", "26(1)(a)"⟩]

def categoryCount (c : Category) : Nat :=
  (reviewed.filter fun r => r.category == c).length

theorem reviewed_totals :
    reviewed.length = 10 ∧
    (reviewed.map fun r => r.witness.chapter).eraseDups.length = 7 ∧
    (reviewed.map fun r => (r.witness.chapter, r.witness.temporalId)).Nodup ∧
    allCategories.map categoryCount = [2, 1, 1, 6] := by
  decide +kernel

structure GlyphCase where
  witness : Witness
  printedMatch : LanguageSide

/-- The six digit-1 vs lowercase-l review rows with the side whose glyph
matches the surrounding numbered/lettered structure. -/
def glyphCases : List GlyphCase := [
  ⟨cap113_s11_5, .chinese⟩,
  ⟨cap6_s129_3, .english⟩,
  ⟨cap6_s129_4, .english⟩,
  ⟨cap51D_s28_1_a_i, .chinese⟩,
  ⟨cap51D_s28_2_b_i, .chinese⟩,
  ⟨cap51D_s28_2_b_iii, .chinese⟩]

/-- Neither language side can be preferred uniformly for 1-vs-l glyph checks:
English matches the printed hierarchy in Cap. 6, while Chinese matches in
Cap. 113 and Cap. 51D. -/
theorem glyph_direction_not_uniform :
    ¬ ∃ side : LanguageSide, ∀ g ∈ glyphCases, g.printedMatch = side := by
  rintro ⟨side, h⟩
  have h1 : LanguageSide.english = side := h ⟨cap6_s129_3, .english⟩ (by simp [glyphCases])
  have h2 : LanguageSide.chinese = side := h ⟨cap113_s11_5, .chinese⟩ (by simp [glyphCases])
  have clash : LanguageSide.english = LanguageSide.chinese := h1.trans h2.symm
  exact (by decide : LanguageSide.english ≠ LanguageSide.chinese) clash

/-- Historical screen for Cap. 7 s. 141(2) (`3(b)` vs `3(a)` for agreements
lodged under s. 18(2)(c) before 1 July 1985 citing Ord. 32/1985 ss. 3, 28
and Cap. 7 s. 18). -/
structure Cap7HistoricalFacts where
  beforeJuly1985 : Bool
  lodgedUnderSection18_2_c : Bool
  ord1985Sections3And28Retrieved : Option Bool
  cap7s18TextVerified : Option Bool
  deriving Repr, DecidableEq

inductive Cap7Outcome where
  | outsideHistoricalException
  | unresolved
  | readyToReconcile
  deriving Repr, DecidableEq

def cap7HistoricalScreen (f : Cap7HistoricalFacts) : Cap7Outcome :=
  if !f.beforeJuly1985 || !f.lodgedUnderSection18_2_c then .outsideHistoricalException
  else match f.ord1985Sections3And28Retrieved, f.cap7s18TextVerified with
    | some true, some true => .readyToReconcile
    | _, _ => .unresolved

theorem cap7_requires_s18_2_c_route (o c : Option Bool) :
    cap7HistoricalScreen ⟨true, false, o, c⟩ = .outsideHistoricalException := by
  rfl

theorem cap7_missing_1985_text_stays_unresolved :
    cap7HistoricalScreen ⟨true, true, none, some true⟩ = .unresolved ∧
    cap7HistoricalScreen ⟨true, true, some true, none⟩ = .unresolved ∧
    cap7HistoricalScreen ⟨true, true, some true, some true⟩ = .readyToReconcile ∧
    cap7HistoricalScreen ⟨true, false, some true, some true⟩ = .outsideHistoricalException ∧
    cap7HistoricalScreen ⟨false, true, none, none⟩ = .outsideHistoricalException := by
  decide

end HKLaw.PairedReview
