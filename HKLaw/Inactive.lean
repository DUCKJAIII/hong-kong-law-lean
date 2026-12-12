import HKLaw.AddressData
import HKLaw.Timeline

/-!
# Sixty references to non-operational or untagged provisions

See docs/INACTIVE.md and results/inactive-review.tsv for the bilingual sources,
commencement notices and scope limits. Snapshot checks verify that the sixty
reviewed entries cover every `.checkStatus` lookup in HKLaw.AddressData.
-/

namespace HKLaw.Inactive
open HKLaw.Addresses
open HKLaw.Addresses.Snapshot

set_option maxRecDepth 8192
set_option maxHeartbeats 12000000

inductive Decision where
  | staleCandidate
  | expressSaving
  | externalContext
  | conditionalSuspension
  | partialTarget
  | stagedSource
  | stagedLink
  | spentOmission
  | missingStatus
  deriving Repr, DecidableEq, BEq

def allDecisions : List Decision :=
  [.staleCandidate, .expressSaving, .externalContext, .conditionalSuspension,
   .partialTarget, .stagedSource, .stagedLink, .spentOmission, .missingStatus]

structure Reviewed where
  hit : Hit
  state : State
  decision : Decision
  deriving Repr, DecidableEq

def reviewed : List Reviewed := [
  ⟨⟨"575", "s14_1A", "s8A", 1⟩, .noStatus, .missingStatus⟩,
  ⟨⟨"571N", "s60_3", "s1", 1⟩, .omitted, .spentOmission⟩,
  ⟨⟨"374Z", "s1_2_a", "s4", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"374Z", "s1_2_b", "s4", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"374Z", "s3_6", "s4", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"374Z", "s5_1_b", "s4", 1⟩, .pending, .stagedSource⟩,
  ⟨⟨"466", "s2", "s12", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"466", "s25_6", "s12", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"466", "s27_1_c", "s12", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"549", "s146_5", "s90_7", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"549", "s158_4", "s90_7", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"549", "s158_6_a", "s90_7", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"549", "s158_6_b", "s90_7", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"549", "s2_1", "s90", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"549", "s2_1", "s90_7", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"549", "s61_1_b", "s90", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"549", "s91_1", "s90", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"549", "s91_2", "s90", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"549", "s91_2_a", "s90_3_a", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"549", "s92_1_a", "s90", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"571", "s101A", "s101K", 1⟩, .pending, .stagedSource⟩,
  ⟨⟨"571", "s101A", "s101R_2", 2⟩, .pending, .stagedSource⟩,
  ⟨⟨"571", "s101A", "s101S_1", 1⟩, .pending, .stagedSource⟩,
  ⟨⟨"622", "s28_1", "s27", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"622", "s28_2", "s27_1", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"622", "s28_3", "s27_1", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"622", "s28_5", "s27_1", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"622", "s2_1", "s27", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"622", "s345_6_a_ii", "s27_1", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"622", "s54_1_c", "s27_1", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"625", "s2_1", "s17_1_a", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"625", "s2_1", "s54", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"625", "s3_5_g", "s17_1_a", 1⟩, .pending, .stagedSource⟩,
  ⟨⟨"625", "s3_5_h", "s17_1_b", 1⟩, .pending, .stagedSource⟩,
  ⟨⟨"625", "s49_1_g", "s29", 1⟩, .pending, .stagedSource⟩,
  ⟨⟨"625", "s58_c", "s29", 1⟩, .pending, .stagedSource⟩,
  ⟨⟨"628", "s176_d", "s147_2", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"633", "s188", "s12", 1⟩, .pending, .externalContext⟩,
  ⟨⟨"646", "s2_1", "s22", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"658", "s28_1", "s8_1_a", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"658", "s28_2", "s8_1_a", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"658", "s28_3", "s8_1_a", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"658", "s29_1", "s8_1_b", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"658", "s29_2", "s8_1_b", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"658", "s29_3", "s8_1_b", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"658", "s34_1", "s8_1_a", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"658", "s34_2", "s8_1_a", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"658", "s34_3", "s8_1_a", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"658", "s34_4", "s8_1_a", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"660", "s14", "s15_1", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"660", "s14", "s17_a", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"132", "s105B_1", "s105F", 1⟩, .repealed, .staleCandidate⟩,
  ⟨⟨"133", "s23_2", "s16", 1⟩, .repealed, .expressSaving⟩,
  ⟨⟨"133", "s23_3", "s16", 1⟩, .repealed, .expressSaving⟩,
  ⟨⟨"155", "s151_3_d", "s148A", 1⟩, .repealed, .expressSaving⟩,
  ⟨⟨"155M", "s28_2_b", "s63", 1⟩, .repealed, .externalContext⟩,
  ⟨⟨"347", "s31_7", "s33", 1⟩, .repealed, .staleCandidate⟩,
  ⟨⟨"514", "s9B_6", "s94", 1⟩, .repealed, .expressSaving⟩,
  ⟨⟨"548K", "s5_1", "s3", 3⟩, .repealed, .expressSaving⟩,
  ⟨⟨"372", "s2_1", "s15", 1⟩, .suspended, .conditionalSuspension⟩]

def checkStatusBlocks : List Block :=
  [batch008, batch009, batch243, batch244, batch245]

def snapshotEntries : List (Hit × State) :=
  checkStatusBlocks.flatMap fun b => b.rows.map fun h => (h, b.en)

def blockProjection (bs : List Block) : List (State × State × List Hit) :=
  bs.map fun b => (b.en, b.tc, b.rows)

theorem checkStatus_partition :
    blockProjection (blocks.filter fun b => decide (b.result = .checkStatus)) =
      blockProjection checkStatusBlocks := by
  decide +kernel

theorem review_covers_snapshot :
    reviewed.map (fun r => (r.hit, r.state)) = snapshotEntries ∧
    (reviewed.map Reviewed.hit).Nodup := by
  decide +kernel

def tally (d : Decision) : Nat × Nat :=
  let matching := reviewed.filter fun r => r.decision == d
  (matching.length, (matching.map fun r => r.hit.occurrences).sum)

theorem decision_totals :
    reviewed.length = 60 ∧
    (reviewed.map fun r => r.hit.occurrences).sum = 63 ∧
    (reviewed.map fun r => r.hit.chapter).eraseDups.length = 21 ∧
    allDecisions.map tally =
      [(2, 2), (5, 7), (2, 2), (1, 1), (18, 18), (8, 9), (22, 22), (1, 1), (1, 1)] := by
  decide +kernel

/-- The XML target status alone cannot determine the review category:
repealed targets split across stale candidates, express savings and
references governed by an earlier external-instrument cue. -/
theorem status_tag_cannot_route :
    ¬ ∃ f : State → Decision, ∀ r ∈ reviewed, f r.state = r.decision := by
  rintro ⟨f, hf⟩
  let stadium : Reviewed := ⟨⟨"132", "s105B_1", "s105F", 1⟩, .repealed, .staleCandidate⟩
  let patents : Reviewed := ⟨⟨"514", "s9B_6", "s94", 1⟩, .repealed, .expressSaving⟩
  have h1 : f .repealed = .staleCandidate := hf stadium (by decide)
  have h2 : f .repealed = .expressSaving := hf patents (by decide)
  have clash : Decision.staleCandidate = Decision.expressSaving := h1.symm.trans h2
  exact (by decide : Decision.staleCandidate ≠ Decision.expressSaving) clash

/-! ## Cap. 132 s. 105B(1) → repealed s. 105F and Cap. 552 s. 8(2)(j)

Section 105B(1) opens with "Subject to section 105F", while s. 105F records
repeal by 78 of 1999 s. 7. Identifying the Director of Leisure and Cultural
Services as Authority under Cap. 132 s. 3 and the Third Schedule is separate
from whether Cap. 552 s. 8(2)(j) applies and whether any corresponding
enactment exists.
-/

inductive Authority132 where
  | dlcs
  | substitutedUnder3_2
  deriving Repr, DecidableEq

structure Reorganization105F where
  authority : Authority132
  within552_8_2 : Option Bool
  correspondingEnactmentExists : Option Bool
  contraryIntention : Option Bool
  deriving Repr, DecidableEq

inductive Qualification105F where
  | applyCorresponding
  | noCorrespondingFound
  | unresolvedQualification
  deriving Repr, DecidableEq

def screen105F (f : Reorganization105F) : Qualification105F :=
  match f.within552_8_2, f.contraryIntention, f.correspondingEnactmentExists with
  | some true, some false, some true => .applyCorresponding
  | some true, some false, some false => .noCorrespondingFound
  | some false, _, _ => .noCorrespondingFound
  | _, _, _ => .unresolvedQualification

theorem unresolved_105F_when_open (a : Authority132) (c : Option Bool) :
    screen105F ⟨a, none, c, some false⟩ = .unresolvedQualification := rfl

theorem officeholder_does_not_resolve_105F :
    ¬ ∃ f : Authority132 → Qualification105F,
      ∀ q : Reorganization105F, f q.authority = screen105F q := by
  rintro ⟨f, hf⟩
  let withCorresponding : Reorganization105F := ⟨.dlcs, some true, some true, some false⟩
  let unestablished : Reorganization105F := ⟨.dlcs, none, none, none⟩
  have h1 : f .dlcs = .applyCorresponding := hf withCorresponding
  have h2 : f .dlcs = .unresolvedQualification := hf unestablished
  exact (by decide : Qualification105F.applyCorresponding ≠ .unresolvedQualification)
    (h1.symm.trans h2)

/-! ## Cap. 347 s. 31(7) → repealed s. 33 and s. 38A(2)–(3)

Section 33 records repeal in 1976 (67 of 1976 s. 5), whereas s. 31 was added
in 1991 (31 of 1991 s. 13, commencing 1 July 1991). Section 38A(2)–(3) bars
reopening claims already barred before 1 July 1991 and leaves pre-commencement
actions unaffected, without supplying a replacement target for s. 33.
-/

def repeal33Year : Nat := 1976
def added31Year : Nat := 1991
def commencement38ADay : Nat := 19910701

theorem cap347_captured_and_chronology :
    ⟨"347", "s31_7", "s33", 1⟩ ∈ batch244.rows ∧ repeal33Year < added31Year := by
  decide +kernel

def section38AReach (accruedDay : Nat)
    (barredBefore19910701 actionCommencedBefore19910701 : Bool) : Option Bool :=
  if Timeline.validDay accruedDay && accruedDay ≤ 20261207 then
    some (!barredBefore19910701 && !actionCommencedBefore19910701)
  else none

theorem section38A_controls :
    section38AReach 19910630 false false = some true ∧
    section38AReach 19910701 false false = some true ∧
    section38AReach 19910630 true false = some false ∧
    section38AReach 19910630 false true = some false ∧
    section38AReach 19910229 false false = none := by
  decide

/-! ## Partial commencement at subsection level · Cap. 622 s. 27 and Cap. 549 s. 90

Broad section-level `pending` markers cover eighteen `.partialTarget` groups
across Cap. 549 s. 90 (eleven groups) and Cap. 622 s. 27 (seven groups).
Under Companies Ordinance (Commencement) Notice 2013 para. (b)(i), the
uncommenced exception in Cap. 622 s. 27 is confined to subsections (3)–(6) in
relation to a director or reserve director; the Registrar's recordkeeping duty
in s. 27(1) is operational.
-/

inductive LimbState where
  | operational
  | deferred
  deriving Repr, DecidableEq

def status622_s27 (subsection : Nat) (directorOrReserveSubject : Bool) : Option LimbState :=
  if subsection = 1 ∨ subsection = 2 then
    some .operational
  else if 3 ≤ subsection ∧ subsection ≤ 6 then
    some (if directorOrReserveSubject then .deferred else .operational)
  else none

theorem cap622_s27_1_operational (directorFlag : Bool) :
    status622_s27 1 directorFlag = some .operational := by
  simp [status622_s27]

/-- A filter inspecting only the section-level `.pending` state of Cap. 622
s. 27 cannot agree with both operational s. 27(1) recordkeeping references
and deferred s. 27(3)–(6) director-address rules. -/
theorem section_pending_tag_misclassifies_s27 :
    ¬ ∃ f : State → Option LimbState,
      f batch243.en = status622_s27 1 false ∧
      f batch243.en = status622_s27 3 true := by
  rintro ⟨f, h1, h3⟩
  have clash : status622_s27 1 false = status622_s27 3 true := h1.symm.trans h3
  exact (by decide : status622_s27 1 false ≠ status622_s27 3 true) clash

inductive Cap549Route where
  | operationalList
  | closedTransitionalWindow
  | historicTransitionalApplication
  | deferredSubsection8
  deriving Repr, DecidableEq

/-- Cap. 549 s. 90: subsection (8) carries the pending note, whereas s. 90(7)
concerns the transitional class whose s. 90(5) window ended on 30 Dec 2000. -/
def status549_s90 (subsection : Nat) (applicationDay : Option Nat) : Option Cap549Route :=
  if 1 ≤ subsection ∧ subsection ≤ 6 then
    some .operationalList
  else if subsection = 7 then
    match applicationDay with
    | none => some .closedTransitionalWindow
    | some d =>
      if Timeline.validDay d && d ≤ 20261207 then
        some (if d ≤ 20001230 then .historicTransitionalApplication else .closedTransitionalWindow)
      else none
  else if subsection = 8 then
    some .deferredSubsection8
  else none

theorem cap549_s90_contrasts :
    status549_s90 1 none = some .operationalList ∧
    status549_s90 7 (some 20001230) = some .historicTransitionalApplication ∧
    status549_s90 7 (some 20001231) = some .closedTransitionalWindow ∧
    status549_s90 8 none = some .deferredSubsection8 := by
  decide

/-! ## Priority `.staleCandidate` isolation, Cap. 552 s. 8(2)(j) carrier gate, and Cap. 347 s. 31(7) knowledge screen

1. Isolates the exact two `.staleCandidate` entries and partitions all eight
   `.repealed` targets (`2` `.staleCandidate`, `5` `.expressSaving`, `1` `.externalContext`).
2. Refines `within552_8_2` under Cap. 552 s. 8(2)(j) (`20000101` commencement):
   redirection applies only to pre-`20000101` references in a `"document, form or
   instrument"` (`文件、表格、格式或文書`) pointing to a `"corresponding enactment
   (if any)"`, never automatically rewriting a primary statutory `enactment`
   (`成文法則`) such as Cap. 132 s. 105B(1).
3. Models Cap. 347 s. 31(7) constructive knowledge and its expert-advice proviso
   across `section31` and the deleted `section33` limb (Limitation (Amendment)
   Bill 1990 Clause 13; 8 May 1991 Committee Stage deletion after *Murphy v.
   Brentwood D.C.*), proving expert-advice safe-harbor protection and exact
   invariance of s. 31 outcomes while s. 33 remains non-operational.
-/

def staleCandidates : List Reviewed :=
  reviewed.filter (·.decision == .staleCandidate)

theorem staleCandidates_exact :
    staleCandidates =
      [⟨⟨"132", "s105B_1", "s105F", 1⟩, .repealed, .staleCandidate⟩,
       ⟨⟨"347", "s31_7", "s33", 1⟩, .repealed, .staleCandidate⟩] := by
  decide +kernel

def repealedEntries : List Reviewed :=
  reviewed.filter fun r => decide (r.state = .repealed)

theorem repealed_decision_counts :
    repealedEntries.length = 8 ∧
    (repealedEntries.filter (·.decision == .staleCandidate)).length = 2 ∧
    (repealedEntries.filter (·.decision == .expressSaving)).length = 5 ∧
    (repealedEntries.filter (·.decision == .externalContext)).length = 1 ∧
    (repealedEntries.all fun r =>
      r.decision == .staleCandidate ||
      r.decision == .expressSaving ||
      r.decision == .externalContext) = true := by
  decide +kernel

def commencement552Day : Nat := 20000101

inductive Carrier552 where
  | primaryEnactment
  | documentFormOrInstrument
  deriving Repr, DecidableEq, BEq

inductive MunicipalRoute where
  | redirectTo (target : String)
  | preserveHistorical
  | needsReview
  deriving Repr, DecidableEq, BEq

/-- Statutory eligibility predicate for Cap. 552 s. 8(2)(j): `some false` for
primary statutory enactments (governed by s. 7 and Schedules 1–7 rather than
s. 8(2)(j)) or post-commencement instruments, `some true` for valid pre-2000
documents/forms/instruments, and `none` for out-of-range dates. -/
def within552_8_2_j (carrier : Carrier552) (madeDay : Nat) : Option Bool :=
  match carrier with
  | .primaryEnactment => some false
  | .documentFormOrInstrument =>
    if Timeline.validDay madeDay && madeDay ≤ 20261207 then
      some (decide (madeDay < commencement552Day))
    else none

def screen552_8_2_j (carrier : Carrier552) (madeDay : Nat)
    (consistentWith552 : Option Bool) (correspondingTarget : Option String) :
    MunicipalRoute :=
  match within552_8_2_j carrier madeDay with
  | some true =>
    match correspondingTarget, consistentWith552 with
    | some target, some true => .redirectTo target
    | some _, some false => .preserveHistorical
    | _, _ => .needsReview
  | _ => .needsReview

theorem s8_2_j_redirects_iff (carrier : Carrier552) (madeDay : Nat)
    (consistent : Option Bool) (corr : Option String) (target : String) :
    screen552_8_2_j carrier madeDay consistent corr = .redirectTo target ↔
      carrier = .documentFormOrInstrument ∧
      Timeline.validDay madeDay = true ∧
      madeDay < 20000101 ∧
      consistent = some true ∧
      corr = some target := by
  cases carrier with
  | primaryEnactment =>
    simp [screen552_8_2_j, within552_8_2_j]
  | documentFormOrInstrument =>
    cases hv : Timeline.validDay madeDay with
    | false =>
      simp [screen552_8_2_j, within552_8_2_j, hv]
    | true =>
      by_cases h2000 : madeDay < 20000101
      · have hSnap : madeDay ≤ 20261207 := by omega
        cases corr with
        | none =>
          simp [screen552_8_2_j, within552_8_2_j, commencement552Day, hv, hSnap, h2000]
        | some candidate =>
          cases consistent with
          | none =>
            simp [screen552_8_2_j, within552_8_2_j, commencement552Day, hv, hSnap, h2000]
          | some b =>
            cases b <;>
              simp [screen552_8_2_j, within552_8_2_j, commencement552Day, hv, hSnap, h2000]
      · by_cases hSnap : madeDay ≤ 20261207 <;>
          simp [screen552_8_2_j, within552_8_2_j, commencement552Day, hv, hSnap, h2000]

theorem primary_enactment_blocks_8_2_j
    (auth : Authority132) (madeDay : Nat)
    (consistent corrExists contrary : Option Bool) (corr : Option String) :
    screen552_8_2_j .primaryEnactment madeDay consistent corr = .needsReview ∧
    screen552_8_2_j .documentFormOrInstrument madeDay consistent none = .needsReview ∧
    screen105F ⟨auth, within552_8_2_j .primaryEnactment madeDay, corrExists, contrary⟩ =
      .noCorrespondingFound := by
  refine ⟨rfl, ?_, rfl⟩
  cases hv : Timeline.validDay madeDay with
  | false =>
    simp [screen552_8_2_j, within552_8_2_j, hv]
  | true =>
    by_cases hSnap : madeDay ≤ 20261207
    · by_cases h2000 : madeDay < 20000101 <;>
        simp [screen552_8_2_j, within552_8_2_j, commencement552Day, hv, hSnap, h2000]
    · simp [screen552_8_2_j, within552_8_2_j, hv, hSnap]

theorem section38AReach_true_iff (accruedDay : Nat) (barred commenced : Bool) :
    section38AReach accruedDay barred commenced = some true ↔
      Timeline.validDay accruedDay = true ∧
      accruedDay ≤ 20261207 ∧
      barred = false ∧
      commenced = false := by
  cases hv : Timeline.validDay accruedDay with
  | false =>
    simp [section38AReach, hv]
  | true =>
    by_cases hSnap : accruedDay ≤ 20261207
    · cases barred <;> cases commenced <;> simp [section38AReach, hv, hSnap]
    · simp [section38AReach, hv, hSnap]

structure KnowledgeFacts where
  directlyObservable : Bool
  ascertainableWithExpert : Bool
  reasonableToSeekExpert : Bool
  tookAllReasonableSteps : Bool
  deriving Repr, DecidableEq, BEq

inductive CallerPurpose where
  | section31
  | section33
  deriving Repr, DecidableEq, BEq

def constructiveKnowledgeCore (k : KnowledgeFacts) : Bool :=
  k.directlyObservable ||
    (k.ascertainableWithExpert && k.reasonableToSeekExpert &&
      !(!k.directlyObservable && k.tookAllReasonableSteps))

def constructiveKnowledge31_7 (purpose : CallerPurpose)
    (section33Operational : Bool) (k : KnowledgeFacts) : Option Bool :=
  match purpose with
  | .section31 => some (constructiveKnowledgeCore k)
  | .section33 =>
    if section33Operational then some (constructiveKnowledgeCore k)
    else none

def constructiveKnowledgePure31 (k : KnowledgeFacts) : Option Bool :=
  some (constructiveKnowledgeCore k)

theorem expert_proviso_protects
    (reasonableToSeekExpert section33Operational : Bool) :
    constructiveKnowledge31_7 .section31 section33Operational
      ⟨false, true, reasonableToSeekExpert, true⟩ = some false := by
  cases reasonableToSeekExpert <;> rfl

theorem section31_invariant_under_deleted_s33 (k : KnowledgeFacts) :
    constructiveKnowledge31_7 .section31 false k = constructiveKnowledgePure31 k ∧
    constructiveKnowledge31_7 .section33 false k = none :=
  ⟨rfl, rfl⟩

end HKLaw.Inactive
