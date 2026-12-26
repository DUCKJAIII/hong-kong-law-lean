import HKLaw.Renumbering

/-!
# Controls, host-chapter note counts and amendment breakdown · 移位提述對照、章號及修訂分佈

Extends `HKLaw.Renumbering` with the 5 `controls_outside_move_count`,
`hosts_by_chapter` note totals (34 paired section notes across 7 chapters),
`former_operational_addition` (17), and `by_amendment` (26) from
`results/renumbering.json` (7 December 2026 release `a06088fd2679d2bf48262ac6`).
-/

namespace HKLaw.RenumberingControls
open HKLaw.Renumbering

/-- The five editorial-note controls explicitly excluded from the 26 moves. -/
def controlsOutsideMoves : List Address := [
  ⟨1, "s81"⟩,
  ⟨1, "s92"⟩,
  ⟨1117, "s2"⟩,
  ⟨290, "s20J_2_a"⟩,
  ⟨599, "s17"⟩]

def hostNotesByChapter : List (Nat × Nat) := [
  (1, 1),
  (2, 6),
  (8, 1),
  (23, 1),
  (221, 9),
  (290, 2),
  (1117, 14)]

def formerOperationalAdditions : List (String × Nat) := [
  ("1995/88/2", 9),
  ("2004/28/32", 1),
  ("2008/5/8", 7)]

def movesByAmendment : List (String × Nat) := [
  ("1993/89/27", 18),
  ("2004/28/31", 1),
  ("2008/5/3", 7)]

theorem controls_outside_moves :
    controlsOutsideMoves.length = 5 ∧
    controlsOutsideMoves.all (fun a => (history a).isNone) = true := by
  decide

theorem host_notes_match_move_pairs :
    hostNotesByChapter.length = 7 ∧
    (hostNotesByChapter.map Prod.snd).sum = (moves.map notePairs).sum := by
  decide

theorem reused_additions_match_operational_former :
    (formerOperationalAdditions.map Prod.snd).sum =
      (moves.filter (·.formerStatus == .operational)).length := by
  decide

theorem amendment_counts_match_moves :
    (movesByAmendment.map Prod.snd).sum = moves.length := by
  decide

end HKLaw.RenumberingControls
