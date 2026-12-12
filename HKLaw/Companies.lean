import HKLaw.CompaniesData

/-!
# Predecessor section labels in the historical Cap. 622 projection

The data contains only the nonempty groups of named predecessor section numbers.
The projection preserves multiplicity, sorting the target labels within each
section. Theorems are about those two generated lists, not the archived texts
or the effect of a reference today. See docs/COMPANIES.md.
-/

namespace HKLaw.Companies

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

/-- All positive groups, independently extracted from each language. -/
theorem paired : en = tc := by rfl

def mentions (groups : List (Nat × List Old)) : List Old :=
  groups.flatMap fun row => row.2

theorem totals :
    en.length = 47 ∧ (mentions en).length = 97 := by decide +kernel

/-- Each source has one group, always nonempty and within the 921 main sections. -/
theorem grouped :
    (en.map Prod.fst).Nodup ∧
    (en.all fun row => decide (1 ≤ row.1 ∧ row.1 ≤ 921) && !row.2.isEmpty) = true :=
  by decide +kernel

/-- Failure to find a label here does not establish absence of a legal link. -/
def labels (n : Nat) : Option (List Old) :=
  (en.find? fun row => row.1 == n).map Prod.snd

theorem reviewed_examples :
    labels 369 = some [.s111, .s111, .s122] ∧
    labels 766 = some [.s291, .s291A] ∧
    labels 914 = some [.s304] ∧
    labels 921 = none := by decide +kernel

/-- The pre-amended qualifier is kept separately from the section number. -/
theorem pre_amended :
    enFixed = tcFixed ∧ enFixed = [(453, [.s153]), (454, [.s153A])] := by
  exact ⟨rfl, rfl⟩

/-- These are printed remarks in the archived version, never a current status. -/
theorem archived_remarks :
    enWhole = tcWhole ∧ enPartial = tcPartial ∧
    enWhole.length = 15 ∧ enPartial.length = 7 ∧ (enWhole ++ enPartial).Nodup :=
  by decide +kernel

end HKLaw.Companies
