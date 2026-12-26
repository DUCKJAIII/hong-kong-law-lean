import HKLaw.LocalScope

/-!
# Forty-one queued local-scope review pairs · 四十一組待覆核局部範圍詞配對

Encodes all 41 queued rows from `results/local-scope.tsv` (7 December 2026
release `a06088fd2679d2bf48262ac6`) and verifies totals against
`results/local-scope.json`. See docs/LOCAL-SCOPE.md.
-/

namespace HKLaw.LocalScopeQueue
open HKLaw.LocalScope

structure QueuedRow where
  chapter : String
  printed : String
  subsidiary : Bool
  en : Word
  tc : Word
  route : Route
  caution : Bool
  deriving Repr, DecidableEq

def queued : List QueuedRow := [
  ⟨"115", "s37E_5", false, .«section», .subsection, .contrast, false⟩,
  ⟨"1161", "s14_2_f", false, .subsection, .«section», .numbered, false⟩,
  ⟨"1164", "s9_3_a", false, .ordinance, .«section», .contrast, false⟩,
  ⟨"136", "s44D_1_c", false, .«section», .part, .contrast, false⟩,
  ⟨"136", "s70_3", false, .«section», .ordinance, .contrast, false⟩,
  ⟨"145", "s12_4_b", false, .«section», .ordinance, .contrast, false⟩,
  ⟨"145", "s12_4_c", false, .«section», .ordinance, .contrast, false⟩,
  ⟨"155S", "s78", true, .division, .subdivision, .contrast, false⟩,
  ⟨"162C", "s12_1", true, .regulation, .ordinance, .otherOrdinance, false⟩,
  ⟨"172A", "s169A_3", true, .regulation, .ordinance, .contrast, false⟩,
  ⟨"179", "s11B_3_b", false, .subsection, .paragraph, .contrast, false⟩,
  ⟨"21", "s7_3_c", false, .ordinance, .«section», .contrast, false⟩,
  ⟨"257", "s9_4", false, .subsection, .«section», .contrast, false⟩,
  ⟨"282", "s6C_16", false, .«section», .ordinance, .contrast, false⟩,
  ⟨"311", "s43_4", false, .«section», .ordinance, .contrast, false⟩,
  ⟨"311", "s67_3", false, .«section», .ordinance, .contrast, false⟩,
  ⟨"318", "s25_3", false, .subsection, .«section», .contrast, false⟩,
  ⟨"364", "s12_1A", false, .«section», .subsection, .contrast, false⟩,
  ⟨"369BD", "s4_5", true, .«section», .ordinance, .contrast, false⟩,
  ⟨"374E", "s62B_1", true, .regulation, .ordinance, .contrast, false⟩,
  ⟨"389", "s7_5", false, .ordinance, .«section», .contrast, false⟩,
  ⟨"415", "s39_1", false, .ordinance, .«section», .contrast, false⟩,
  ⟨"477", "s7_5_c", false, .«section», .subsection, .contrast, false⟩,
  ⟨"480", "s56A_2", false, .«section», .ordinance, .contrast, false⟩,
  ⟨"485", "s32_8", false, .«section», .ordinance, .contrast, false⟩,
  ⟨"494", "s10_2_b", false, .subsection, .«section», .contrast, false⟩,
  ⟨"511", "s21_3_e", false, .ordinance, .«section», .contrast, false⟩,
  ⟨"511", "s48_3", false, .«section», .ordinance, .contrast, true⟩,
  ⟨"511", "s50_4", false, .«section», .ordinance, .contrast, false⟩,
  ⟨"514", "s159_1", false, .part, .schedule, .contrast, false⟩,
  ⟨"522", "s86_3", false, .«section», .ordinance, .contrast, false⟩,
  ⟨"528", "s124_1_a", false, .ordinance, .«section», .contrast, false⟩,
  ⟨"537A", "s1_4", true, .«section», .regulations, .contrast, false⟩,
  ⟨"542", "s20U_2_b_i", false, .ordinance, .subsection, .distributed, true⟩,
  ⟨"556A", "s15", true, .regulations, .ordinance, .otherOrdinance, false⟩,
  ⟨"564", "s17_7", false, .«section», .ordinance, .contrast, false⟩,
  ⟨"571", "s351_a", false, .part, .division, .contrast, false⟩,
  ⟨"588", "s20C", false, .division, .part, .contrast, false⟩,
  ⟨"622", "s625", false, .division, .part, .contrast, false⟩,
  ⟨"653", "s53_2", false, .«section», .ordinance, .contrast, false⟩,
  ⟨"89A", "s29_1", true, .regulation, .ordinance, .otherOrdinance, false⟩]

theorem queue_totals :
    queued.length = 41 ∧
    (queued.map QueuedRow.chapter).eraseDups.length = 36 ∧
    (queued.filter (·.caution)).length = 2 ∧
    (queued.filter (fun r => r.caution && r.route == .contrast)).length = 1 := by
  decide

theorem queue_by_type_and_route :
    (queued.filter (fun r => !r.subsidiary && r.route == .contrast)).length = 31 ∧
    (queued.filter (fun r => !r.subsidiary && r.route == .numbered)).length = 1 ∧
    (queued.filter (fun r => !r.subsidiary && r.route == .distributed)).length = 1 ∧
    (queued.filter (fun r => r.subsidiary && r.route == .contrast)).length = 5 ∧
    (queued.filter (fun r => r.subsidiary && r.route == .otherOrdinance)).length = 3 := by
  decide

theorem all_queued_routes_are_queueable :
    queued.all (fun r => r.route.queue) = true := by
  decide

/-- Identical surface scope-word pairs cannot by themselves determine whether
English or Chinese controls the legal scope; bilingual reading remains required. -/
theorem surface_scope_words_cannot_decide_meaning :
    ¬ ∃ choose : Word → Word → Bool,
      ∀ (en tc : Word) (intendedWider : Bool),
        en = .«section» → tc = .subsection → choose en tc = intendedWider := by
  rintro ⟨choose, h⟩
  have h1 : choose .«section» .subsection = true := h .«section» .subsection true rfl rfl
  have h2 : choose .«section» .subsection = false := h .«section» .subsection false rfl rfl
  exact (by decide : true ≠ false) (h1.symm.trans h2)

end HKLaw.LocalScopeQueue
