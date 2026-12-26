import HKLaw.AddressData

/-!
# Thirty differing or ambiguous bilingual lookup groups · 三十組差異或重複識別碼提述

See docs/ALIGNMENT.md and results/alignment-review.tsv for the 7 December 2026
HKeL snapshot (`a06088fd2679d2bf48262ac6`), printed paths and key collisions.
Every row maps to one exact `.different` or `.notUnique` group in
`HKLaw.Addresses.Snapshot`.

Paired historical-qualifier check (`Cap. 122 s. 4A(1)(a)` & `(4)`, 24 August 2025):
- EN: "former section 4A(1)" / subsection (4) directs readers to the text in
  force immediately before 24 August 2025 (Ord. 31/2025 ss. 1, 45).
- ZH: 「原有第4A(1)條」／第(4)款指向緊接 2025 年 8 月 24 日前有效的條文。
-/

namespace HKLaw.AlignmentReview
open HKLaw.Addresses
open HKLaw.Addresses.Snapshot

set_option maxRecDepth 8192
set_option maxHeartbeats 12000000

inductive Route where
  | formerText
  | emptyDuplicate
  | sharedKey
  | otherKey
  deriving Repr, DecidableEq, BEq

def allRoutes : List Route :=
  [.formerText, .emptyDuplicate, .sharedKey, .otherKey]

structure Reviewed where
  hit : Hit
  en : State
  tc : State
  enKey : String
  tcKey : String
  route : Route
  deriving Repr, DecidableEq

def reviewed : List Reviewed := [
  ⟨⟨"122", "s4A_1_a", "s4A_1", 1⟩, .ambiguous, .ambiguous, "s4A_1", "s4A_1", .formerText⟩,
  ⟨⟨"295", "s5AA_1_b", "s5_1_b", 1⟩, .ambiguous, .ambiguous, "s5_1_b", "s5_1_b", .sharedKey⟩,
  ⟨⟨"413P", "s56_2", "s39_2", 1⟩, .ambiguous, .ambiguous, "s39_2", "s39_2", .sharedKey⟩,
  ⟨⟨"155M", "s16A_a", "s3_1", 1⟩, .missing, .operational, "s3_3", "s3_1", .otherKey⟩,
  ⟨⟨"155M", "s17_a", "s3_1", 1⟩, .missing, .operational, "s3_3", "s3_1", .otherKey⟩,
  ⟨⟨"155M", "s4", "s3_1", 1⟩, .missing, .operational, "s3_3", "s3_1", .otherKey⟩,
  ⟨⟨"359", "s29_1C_a", "s12_1_a_i", 1⟩, .missing, .operational, "s12_1_a_1", "s12_1_a_i", .otherKey⟩,
  ⟨⟨"115", "s37", "s32_1", 1⟩, .operational, .ambiguous, "s32_1", "s32_1", .sharedKey⟩,
  ⟨⟨"115", "s4B_2", "s11_2", 1⟩, .operational, .ambiguous, "s11_2", "s11_2", .sharedKey⟩,
  ⟨⟨"155L", "s226BZE_5", "s226M_6", 1⟩, .operational, .ambiguous, "s226M_6", "s226M_6", .sharedKey⟩,
  ⟨⟨"279", "s60_2_a", "s30_1", 1⟩, .operational, .ambiguous, "s30_1", "s30_1", .emptyDuplicate⟩,
  ⟨⟨"528", "s35_7_g", "s41_5", 1⟩, .operational, .ambiguous, "s41_5", "s41_5", .sharedKey⟩,
  ⟨⟨"581", "s33_2", "s32_5", 1⟩, .operational, .ambiguous, "s32_5", "s32_5", .sharedKey⟩,
  ⟨⟨"622", "s358_7_b", "s403", 1⟩, .operational, .ambiguous, "s403", "s403", .emptyDuplicate⟩,
  ⟨⟨"622", "s396_3_b", "s403", 1⟩, .operational, .ambiguous, "s403", "s403", .emptyDuplicate⟩,
  ⟨⟨"622", "s398_1_b_ii", "s403", 1⟩, .operational, .ambiguous, "s403", "s403", .emptyDuplicate⟩,
  ⟨⟨"622", "s425_3_b_ii", "s403", 1⟩, .operational, .ambiguous, "s403", "s403", .emptyDuplicate⟩,
  ⟨⟨"155L", "s15A_1", "s15_4_a", 1⟩, .operational, .missing, "s15_4_a", "s15_1_a", .sharedKey⟩,
  ⟨⟨"374", "s102C_1A_a_1_D", "s102B_2_a_iv", 1⟩, .operational, .missing, "s102B_2_a_iv", "s102B_2_a_4", .otherKey⟩,
  ⟨⟨"374", "s102C_1_a_1_D", "s102B_2_a_iv", 1⟩, .operational, .missing, "s102B_2_a_iv", "s102B_2_a_4", .otherKey⟩,
  ⟨⟨"374", "s102F_1_b_4", "s102B_2_a_iv", 1⟩, .operational, .missing, "s102B_2_a_iv", "s102B_2_a_4", .otherKey⟩,
  ⟨⟨"442", "s30_b", "s21_1_l", 1⟩, .operational, .missing, "s21_1_l", "s21_1_50", .otherKey⟩,
  ⟨⟨"514", "s110A_1_b", "s110_1A", 1⟩, .operational, .missing, "s110_1A", "s110_3A", .sharedKey⟩,
  ⟨⟨"514", "s114B_1", "s113_1A_b", 1⟩, .operational, .missing, "s113_1A_b", "s113_1_b", .sharedKey⟩,
  ⟨⟨"514", "s114B_3_a", "s113_1A_b", 1⟩, .operational, .missing, "s113_1A_b", "s113_1_b", .sharedKey⟩,
  ⟨⟨"528", "s239", "s238_1A", 1⟩, .operational, .missing, "s238_1A", "s238_1a", .otherKey⟩,
  ⟨⟨"537AE", "s10B_2", "s10A_2D", 1⟩, .operational, .missing, "s10A_2D", "s10A_2", .sharedKey⟩,
  ⟨⟨"537AE", "s10B_2_a", "s10E_1", 1⟩, .operational, .missing, "s10E_1", "s10E_3", .sharedKey⟩,
  ⟨⟨"571D", "s6", "s3_c", 1⟩, .operational, .missing, "s3_c", "s3_a", .sharedKey⟩,
  ⟨⟨"571D", "s7", "s3_d", 1⟩, .operational, .missing, "s3_d", "s3_a", .sharedKey⟩]

def alignmentBlocks : List Block :=
  [batch001, batch007, batch010, batch011]

def snapshotEntries : List (Hit × State × State) :=
  alignmentBlocks.flatMap fun b => b.rows.map fun h => (h, b.en, b.tc)

def blockProjection (bs : List Block) : List (State × State × List Hit) :=
  bs.map fun b => (b.en, b.tc, b.rows)

theorem alignment_partition :
    blockProjection (blocks.filter fun b => decide (b.result = .notUnique || b.result = .different)) =
      blockProjection alignmentBlocks := by
  decide +kernel

theorem review_covers_snapshot :
    reviewed.map (fun r => (r.hit, r.en, r.tc)) = snapshotEntries ∧
    (reviewed.map Reviewed.hit).Nodup := by
  decide +kernel

def tally (rt : Route) : Nat × Nat :=
  let matching := reviewed.filter fun r => r.route == rt
  (matching.length, (matching.map fun r => r.hit.occurrences).sum)

theorem route_totals :
    reviewed.length = 30 ∧
    (reviewed.map fun r => r.hit.occurrences).sum = 30 ∧
    (reviewed.map fun r => r.hit.chapter).eraseDups.length = 16 ∧
    (reviewed.map fun r => (r.hit.chapter, r.hit.target)).eraseDups.length = 22 ∧
    allRoutes.map tally = [(1, 1), (5, 5), (15, 15), (9, 9)] := by
  decide +kernel

/-- Initial lookup states alone cannot select the review route: both Cap. 122
`s4A_1_a` and Cap. 295 `s5AA_1_b` are `.ambiguous / .ambiguous`, yet one
points to a former text while the other is a shared XML key collision. -/
theorem lookup_states_cannot_route :
    ¬ ∃ f : State → State → Route, ∀ r ∈ reviewed, f r.en r.tc = r.route := by
  rintro ⟨f, hf⟩
  let cap122 : Reviewed :=
    ⟨⟨"122", "s4A_1_a", "s4A_1", 1⟩, .ambiguous, .ambiguous, "s4A_1", "s4A_1", .formerText⟩
  let cap295 : Reviewed :=
    ⟨⟨"295", "s5AA_1_b", "s5_1_b", 1⟩, .ambiguous, .ambiguous, "s5_1_b", "s5_1_b", .sharedKey⟩
  have h1 : f .ambiguous .ambiguous = .formerText := hf cap122 (by decide)
  have h2 : f .ambiguous .ambiguous = .sharedKey := hf cap295 (by decide)
  have clash : Route.formerText = Route.sharedKey := h1.symm.trans h2
  exact (by decide : Route.formerText ≠ Route.sharedKey) clash

/-- Screen for Cap. 122 s. 4A(1)(a), where s. 4A(4) refers to the text in force
immediately before 24 August 2025 rather than the substituted subsection (1). -/
structure AuditSalaryFacts where
  citesFormerText : Bool
  priorTextRetrieved : Option Bool
  usesPost20250824Text : Bool
  deriving Repr, DecidableEq

inductive AuditSalaryOutcome where
  | usePre20250824Text
  | needsPriorText
  | rejectCurrentSubstitution
  | outsideHistoricalQualifier
  deriving Repr, DecidableEq

def auditSalaryScreen (f : AuditSalaryFacts) : AuditSalaryOutcome :=
  if !f.citesFormerText then .outsideHistoricalQualifier
  else if f.usesPost20250824Text then .rejectCurrentSubstitution
  else match f.priorTextRetrieved with
    | some true => .usePre20250824Text
    | _ => .needsPriorText

theorem cap122_current_substitution_rejected :
    auditSalaryScreen ⟨true, some true, true⟩ = .rejectCurrentSubstitution ∧
    auditSalaryScreen ⟨true, some true, false⟩ = .usePre20250824Text ∧
    auditSalaryScreen ⟨true, none, false⟩ = .needsPriorText ∧
    auditSalaryScreen ⟨false, none, true⟩ = .outsideHistoricalQualifier := by
  decide

end HKLaw.AlignmentReview
