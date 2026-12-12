import HKLaw.Companies
import HKLaw.Continuity

/-!
# Two structural questions about legislation · 法例結構的兩種查核

For a comparable, unambiguous local XML key, scripts/hkel.py counts matching
IDs across the whole document. A separate, stronger claim about a numbered
provision needs a scoped index of the main text. The current paired lookup is in HKLaw.Addresses and the all-edition
hierarchy check is in HKLaw.Provisions. This module gives an independent model.

The archived example uses the heading invariant checked by scripts/companies.py
and the generated list Companies.labels. See docs/LEGISLATION.md.
-/

namespace HKLaw.Legislation

inductive Multiplicity where
  | missing
  | unique
  | ambiguous
  deriving Repr, DecidableEq

/-- For an XML ID, supply the document-wide count of matching elements.
This branch presupposes a usable key. It does not parse links or compare URIs. -/
def multiplicity : Nat → Multiplicity
  | 0 => .missing
  | 1 => .unique
  | _ => .ambiguous

theorem missing_iff_zero (n : Nat) : multiplicity n = .missing ↔ n = 0 := by
  cases n with
  | zero => simp [multiplicity]
  | succ k => cases k <;> simp [multiplicity]

inductive Language where
  | en
  | tc
  deriving Repr, DecidableEq

/-- Edition identity only. A reviewer assigns the same HKeL token only to the
same reviewed version. The WIPO edition cannot stand for a particular date. -/
inductive Edition where
  | wipo2014
  | hkel (versionKey : Nat)
  | synthetic (sample : Nat)
  deriving Repr, DecidableEq

/-- Scope restricted to principal ordinances with numeric chapter numbers.
None denotes missing version evidence, including an undated observation. -/
structure Document where
  chapter : Nat
  language : Language
  edition : Option Edition
  deriving Repr, DecidableEq

/-- Positive numeric labels only. Never strip a suffix to fit this type. -/
inductive Address where
  | sectionNo (n : Nat)
  | subsectionNo (parent child : Nat)
  deriving Repr, DecidableEq

inductive Coverage where
  | unindexed
  | headings
  | throughSubsections
  deriving Repr, DecidableEq

def Coverage.covers (depth : Coverage) : Address → Bool
  | .sectionNo n => decide (0 < n ∧ depth ≠ .unindexed)
  | .subsectionNo n k => decide (0 < n ∧ 0 < k ∧ depth = .throughSubsections)

/-- A complete count is promised only at covered levels. The count's
argument includes the parent section of any requested subsection. -/
structure Index where
  document : Document
  depth : Coverage
  mainCount : Address → Nat

structure Query where
  document : Document
  address : Address
  deriving Repr, DecidableEq

/-- None means unchecked. Some missing is a scoped zero in the main text. -/
def classify (i : Index) (q : Query) : Option Multiplicity :=
  if i.document = q.document ∧ i.document.edition ≠ none ∧
      i.depth.covers q.address = true then
    some (multiplicity (i.mainCount q.address))
  else none

theorem assessed_iff (i : Index) (q : Query) (m : Multiplicity) :
    classify i q = some m ↔
      (i.document = q.document ∧ i.document.edition ≠ none ∧
        i.depth.covers q.address = true) ∧ multiplicity (i.mainCount q.address) = m := by
  unfold classify
  split
  · rename_i ready
    exact ⟨fun h => ⟨ready, Option.some.inj h⟩, fun h => congrArg some h.2⟩
  · rename_i blocked
    constructor
    · intro h
      cases h
    · intro h
      exact False.elim (blocked h.1)

theorem missing_iff (i : Index) (q : Query) :
    classify i q = some .missing ↔
      (i.document = q.document ∧ i.document.edition ≠ none ∧
        i.depth.covers q.address = true) ∧ i.mainCount q.address = 0 := by
  rw [assessed_iff, missing_iff_zero]

theorem wrong_chapter (i : Index) (q : Query)
    (different : i.document.chapter ≠ q.document.chapter) : classify i q = none := by
  have mismatch : i.document ≠ q.document :=
    fun eq => different (congrArg Document.chapter eq)
  simp [classify, mismatch]

theorem no_undated_result (i : Index) (q : Query) (h : i.document.edition = none) :
    classify i q = none := by
  simp [classify, h]

theorem headings_cannot_check_children (i : Index) (doc : Document) (n k : Nat)
    (h : i.depth = .headings) : classify i ⟨doc, .subsectionNo n k⟩ = none := by
  simp [classify, h, Coverage.covers]

/-! ## Archived Cap. 622 · WIPO Lex 15683, 2014
https://www.wipo.int/wipolex/en/legislation/details/15683

The 1–921 range is the parser's checked precondition, encoded here directly.
Subsections and schedules are outside the projected index.
-/

def archive622 (lang : Language) : Index :=
  ⟨⟨622, lang, some .wipo2014⟩, .headings, fun address =>
    match address with
    | .sectionNo n => if 1 ≤ n ∧ n ≤ 921 then 1 else 0
    | .subsectionNo _ _ => 0⟩

/-- At s.369 the two predecessor s.111 labels do not refer to the local
heading s.111. The section-level archive cannot resolve s.369(1) either. -/
theorem archived_369 :
    Companies.labels 369 = some [.s111, .s111, .s122] ∧
    classify (archive622 .en) ⟨⟨622, .en, some .wipo2014⟩, .sectionNo 111⟩ = some .unique ∧
    classify (archive622 .en) ⟨⟨622, .en, some .wipo2014⟩, .subsectionNo 369 1⟩ = none :=
  ⟨Companies.reviewed_examples.1, by decide⟩

theorem predecessor_111 (v : Option Edition) :
    classify (archive622 .en) ⟨⟨32, .en, v⟩, .sectionNo 111⟩ = none := by
  apply wrong_chapter
  show (622 : Nat) ≠ 32
  decide

/-! ## Synthetic controls · 模擬資料

Each row represents a numbered occurrence, never an actual XML ID.
Only the first context contributes to the main-text count.
-/

inductive Context where
  | body
  | quotation
  | excluded
  deriving Repr, DecidableEq

def mainCount (rows : List (Address × Context)) (address : Address) : Nat :=
  (rows.filter fun row => decide (row.1 = address ∧ row.2 = .body)).length

/-- Quotations and other excluded contexts cannot manufacture a main-text hit.
A different address includes the same subsection number under another parent. -/
theorem irrelevant_row (rows : List (Address × Context)) (row target : Address)
    (whereFound : Context) (ignored : row ≠ target ∨ whereFound ≠ .body) :
    mainCount ((row, whereFound) :: rows) target = mainCount rows target := by
  unfold mainCount
  rw [List.filter_cons]
  cases ignored with
  | inl different => simp [different]
  | inr outside => simp [outside]

def syntheticDocument : Document := ⟨32, .en, some (.synthetic 1)⟩

def syntheticIndex : Index :=
  ⟨syntheticDocument, .throughSubsections, mainCount
    [(.sectionNo 111, .body), (.sectionNo 114, .quotation),
     (.sectionNo 114, .excluded), (.subsectionNo 111 1, .body),
     (.subsectionNo 111 1, .body), (.subsectionNo 112 1, .body),
     (.sectionNo 112, .body)]⟩

theorem synthetic_controls :
    classify syntheticIndex ⟨syntheticDocument, .sectionNo 114⟩ = some .missing ∧
    classify syntheticIndex ⟨syntheticDocument, .subsectionNo 111 1⟩ = some .ambiguous ∧
    classify syntheticIndex ⟨syntheticDocument, .subsectionNo 112 1⟩ = some .unique ∧
    classify syntheticIndex ⟨⟨32, .en, some (.synthetic 2)⟩, .sectionNo 114⟩ = none ∧
    classify syntheticIndex ⟨⟨32, .tc, some (.synthetic 1)⟩, .sectionNo 114⟩ = none :=
  by decide +kernel

/-! ## A structural miss cannot choose the applicable notice rule
Cap. 622 Sch. 11 s.102(1) and ss.920–921. See docs/CONTINUITY.md.
-/

def oldNoticeTarget (i : Index) : Query :=
  ⟨⟨32, .en, i.document.edition⟩, .sectionNo 114⟩

/-- Hold all three additional legal assessments positive in this comparison.
The independent variable is the day notice was given, not the edition date. -/
def noticeScreen (noticeDate : Nat) : Continuity.Result :=
  Continuity.notice114 (some noticeDate) (some true) (some true) (some true)

/-- No rule using even the entire structural index can agree with the notice
screen for every missing-target case on both sides of the changeover. -/
theorem missing_cannot_choose :
    ¬ ∃ choose : Index → Continuity.Result,
      ∀ (i : Index) (noticeDate : Nat),
        classify i (oldNoticeTarget i) = some .missing →
        (noticeDate = 20140302 ∨ noticeDate = 20140303) →
        choose i = noticeScreen noticeDate := by
  rintro ⟨choose, agrees⟩
  have absent : classify syntheticIndex (oldNoticeTarget syntheticIndex) = some .missing :=
    synthetic_controls.1
  have early := agrees syntheticIndex 20140302 absent (Or.inl rfl)
  have later := agrees syntheticIndex 20140303 absent (Or.inr rfl)
  have distinct : noticeScreen 20140302 ≠ noticeScreen 20140303 := by decide
  exact distinct (early.symm.trans later)

end HKLaw.Legislation
