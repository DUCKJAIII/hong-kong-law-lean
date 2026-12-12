import Std

/-!
# Four historical corrections in Hong Kong legislation

See docs/CORRECTIONS.md for the Gazette and LegCo references.
These definitions start after extracting the selected words and paths.
Alignment, the checked layout of a section, and a document's classification
are inputs. A flag asks for review. No legal effect follows from a flag.
-/

namespace HKLaw.Corrections

inductive Result where
  | flag
  | noMatch
  | unassessed
  deriving Repr, DecidableEq

/-- Compare values only if both were extracted and aligned at the same version.
For citations, alignment also requires identifying the same target instrument. -/
def paired [DecidableEq α] (aligned : Option Bool) (en tc : Option α) : Result :=
  match aligned, en, tc with
  | some true, some a, some b => if a = b then .noMatch else .flag
  | _, _, _ => .unassessed

theorem paired_flag_iff [DecidableEq α] (aligned : Option Bool) (x y : α) :
    paired aligned (some x) (some y) = .flag ↔ aligned = some true ∧ x ≠ y := by
  by_cases h : x = y <;> cases aligned with
  | none => simp [paired]
  | some b => cases b <;> simp [paired, h]

theorem missing_text [DecidableEq α] (aligned : Option Bool) (other : Option α) :
    paired aligned none other = .unassessed ∧ paired aligned other none = .unassessed := by
  cases aligned with
  | none => exact ⟨rfl, rfl⟩
  | some b => cases b <;> cases other <;> exact ⟨rfl, rfl⟩

/-- Cap. 522A s.20(2), Ord. 21/2024 s.105. The third pair is a control. -/
theorem designs :
    paired (some true) (some 33) (some 34) = .flag ∧
    paired (some true) (some 33) (some 33) = .noMatch ∧
    paired (some true) (some 34) (some 34) = .noMatch ∧
    paired none (some 33) (some 34) = .unassessed := by decide

inductive Meaning where
  | individual
  | category
  deriving Repr, DecidableEq

/-- Cap. 480 s.46(3), Ord. 21/2024 s.96. Preserve the order of the two occurrences. -/
theorem act_scope :
    let repeated : Meaning × Meaning := (.individual, .individual)
    let mixedPair : Meaning × Meaning := (.individual, .category)
    paired (some true) (some mixedPair) (some repeated) = .flag ∧
    paired (some true) (some mixedPair) (some mixedPair) = .noMatch ∧
    paired (some true) (some repeated) (some repeated) = .noMatch ∧
    paired (some true) (some mixedPair) (some (.category, .category)) = .flag := by decide

structure Point where
  number : String
  subsection : Option String
  paragraph : Option String
  deriving Repr, DecidableEq

/-- Insert exactly one intermediate subsection, keeping the section and paragraph. -/
def possible (ref target : Point) : Bool :=
  decide (ref.number = target.number ∧ ref.subsection = none ∧ target.subsection ≠ none ∧
    ref.paragraph ≠ none ∧ target.paragraph = ref.paragraph)

/-- A reviewer supplies the relevant branch for that instrument and version.
An exact reference always takes priority over a longer possible reference. -/
def level (checked : Option Bool) (ref : Point) (paths : List Point) : Result :=
  if checked = some true then
    if ref ∈ paths then .noMatch
    else if paths.any (possible ref) then .flag else .unassessed
  else .unassessed

theorem level_flag_iff (checked : Option Bool) (ref : Point) (paths : List Point) :
    level checked ref paths = .flag ↔
      checked = some true ∧ ref ∉ paths ∧ paths.any (possible ref) = true := by
  by_cases h : checked = some true
  · by_cases mem : ref ∈ paths
    · simp [level, h, mem]
    · cases anyLead : paths.any (possible ref) <;> simp [level, h, mem, anyLead]
  · simp [level, h]

theorem exact_path_wins (ref : Point) (paths : List Point) (h : ref ∈ paths) :
    level (some true) ref paths = .noMatch := by simp [level, h]

/-- Cap. 192 s.10(1)(a), Ord. 31/2025 s.79. The paths are a minimal projection. -/
theorem matrimonial :
    let short : Point := ⟨"6", none, some "a"⟩
    let full : Point := ⟨"6", some "1", some "a"⟩
    level (some true) short [full] = .flag ∧
    level (some true) full [full] = .noMatch ∧
    level (some true) short [short, full] = .noMatch ∧
    level none short [full] = .unassessed := by decide

/-- The first input records whether a subsidiary-legislation label was observed.
The second is an independently established classification of the named document. -/
def label (printed classified : Option Bool) : Result :=
  match printed, classified with
  | some false, _ => .noMatch
  | some true, some false => .flag
  | some true, some true => .noMatch
  | _, _ => .unassessed

theorem label_flag_iff (printed classified : Option Bool) :
    label printed classified = .flag ↔ printed = some true ∧ classified = some false := by
  cases printed with
  | none => simp [label]
  | some b =>
    cases classified with
    | none => cases b <;> decide
    | some c => cases b <;> cases c <;> decide

/-- Cap. 520A s.8(2)(b), Ord. 31/2025 s.149. -/
theorem memorandum :
    label (some true) (some false) = .flag ∧
    label (some false) (some false) = .noMatch ∧
    label (some true) (some true) = .noMatch ∧
    label (some true) none = .unassessed := by decide

end HKLaw.Corrections
