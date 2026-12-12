import HKLaw.SubsectionData

/-!
These totals are over all paired groups exported after exclusions. A source
can appear in just one rendering, so 1,351 is a union of source locations.
-/

namespace HKLaw.Subsections.Archive

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

theorem source_and_occurrence_totals :
    (blocks.map Block.count).sum = 1351 ∧
    (blocks.map Block.enTotal).sum = 1986 ∧
    (blocks.map Block.tcTotal).sum = 2003 := by decide +kernel

/-- A reciprocal reference in the dormant-company provision in both texts.
The direction 1 → 2 occurs twice, the direction 2 → 1 once. -/
theorem reciprocal_5 :
    (⟨5, 8, 1, [2, 2], [2, 2]⟩ : Group) ∈ group01.rows ∧
    (⟨5, 8, 2, [1], [1]⟩ : Group) ∈ group01.rows := by decide +kernel

end HKLaw.Subsections.Archive
