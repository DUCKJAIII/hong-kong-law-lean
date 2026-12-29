import HKLaw.Renumbering

/-!
# Renumbering host counts, controls and citation-routing guards · 條號重編附註統計、排除對照與提述轉介守衛

Extends `HKLaw.Renumbering` over the 7 December 2026 release
(`a06088fd2679d2bf48262ac6`, matching `results/renumbering.json` and
`docs/RENUMBERING.md`):

- Derives all 34 paired-note host addresses, per-chapter host counts,
  per-`Event` and `by_kind` totals, and per-`(chapter, event)` operational
  former addition counts directly from `HKLaw.Renumbering.moves`.
- Models the 5 excluded controls as a typed catalogue distinguishing the
  single operational `editorialNote` cue hit (`599/s17`, accounting for the
  difference between 35 Chinese and 34 English cue hits), the two `sourceNote`
  / repeal controls (`1/s81`, `1/s92`), and the two citing sites (`1117/s2`,
  `290/s20J_2_a`) whose local homonym/cited targets (`1117/s5`, `290/s25`)
  do appear in `history`.
- Wraps `Renumbering.consult` with `guardedConsult`, blocking citations outside
  `m.former`'s own domestic Hong Kong Ordinance (both treaties/conventions and
  other Hong Kong enactments) and unverified child suffixes (such as a
  subsection number absent at the destination).

本模組直接由 `HKLaw.Renumbering.moves` 推導 34 個附註宿主位址、各章及各修訂事件統計，
將五宗排除對照（包括唯一額外中文關鍵詞命中 `599/s17`、兩宗廢除對照及兩處提述點）
類型化，並在 `Renumbering.consult` 外加上 `guardedConsult` 守衛，阻截非本條例提述及未經
核實的子條款後綴。

Official bilingual texts (HKeL / 電子版香港法例, no verbatim statutory quotations
reproduced here because these chapters are outside `contribute/sample/`):
* Cap. 1: https://www.elegislation.gov.hk/hk/cap1!en · https://www.elegislation.gov.hk/hk/cap1!zh-Hant-HK
* Cap. 2: https://www.elegislation.gov.hk/hk/cap2!en · https://www.elegislation.gov.hk/hk/cap2!zh-Hant-HK
* Cap. 8: https://www.elegislation.gov.hk/hk/cap8!en · https://www.elegislation.gov.hk/hk/cap8!zh-Hant-HK
* Cap. 23: https://www.elegislation.gov.hk/hk/cap23!en · https://www.elegislation.gov.hk/hk/cap23!zh-Hant-HK
* Cap. 221: https://www.elegislation.gov.hk/hk/cap221!en · https://www.elegislation.gov.hk/hk/cap221!zh-Hant-HK
* Cap. 290: https://www.elegislation.gov.hk/hk/cap290!en · https://www.elegislation.gov.hk/hk/cap290!zh-Hant-HK
* Cap. 599: https://www.elegislation.gov.hk/hk/cap599!en · https://www.elegislation.gov.hk/hk/cap599!zh-Hant-HK
* Cap. 1117: https://www.elegislation.gov.hk/hk/cap1117!en · https://www.elegislation.gov.hk/hk/cap1117!zh-Hant-HK
-/

namespace HKLaw.RenumberingControls
open HKLaw.Renumbering

/-! ## Host addresses and counts derived directly from `moves` -/

/-- Paired-note host addresses contributed by a single move: only the
destination carries a paired note for `.igco` re-enactments, whereas both
former and destination carry paired notes for renumberings. -/
def moveHosts (m : Move) : List Address :=
  if m.event == .igco then [m.destination] else [m.former, m.destination]

/-- All paired-note host addresses derived directly from `moves`. -/
def allHosts : List Address := moves.flatMap moveHosts

/-- Number of paired-note hosts in chapter `cap`, derived from `allHosts`. -/
def hostsInChapter (cap : Nat) : Nat :=
  (allHosts.filter (·.chapter == cap)).length

/-- Expected `hosts_by_chapter` from `results/renumbering.json`. -/
def hostNotesByChapter : List (Nat × Nat) := [
  (1, 1),
  (2, 6),
  (8, 1),
  (23, 1),
  (221, 9),
  (290, 2),
  (1117, 14)]

/-- Total paired-note hosts match `notePairs`, contain no duplicates, and
equal the expected `hosts_by_chapter` breakdown for every chapter. -/
theorem hosts_derived_from_moves :
    allHosts.Nodup ∧
    allHosts.length = 34 ∧
    allHosts.length = (moves.map notePairs).sum ∧
    hostNotesByChapter.map Prod.fst = [1, 2, 8, 23, 221, 290, 1117] ∧
    hostNotesByChapter.all (fun (cap, n) => hostsInChapter cap == n) = true ∧
    allHosts.all (fun a => hostNotesByChapter.any (fun (cap, _) => cap == a.chapter)) = true ∧
    (hostNotesByChapter.map Prod.snd).sum = allHosts.length := by
  decide +kernel

/-- High-level movement kind reported in `results/renumbering.json` `by_kind`. -/
inductive MoveKind where
  | reenacted
  | renumbered
  deriving Repr, DecidableEq, BEq

/-- Map each legislative `Event` to its movement kind. -/
def eventKind : Event → MoveKind
  | .igco => .reenacted
  | .adoption => .renumbered
  | .schools => .renumbered

/-- Map each legislative `Event` to its amending-provision citation. -/
def eventAmendment : Event → String
  | .igco => "1993/89/27"
  | .adoption => "2004/28/31"
  | .schools => "2008/5/3"

/-- Expected per-`Event` counts matching `results/renumbering.json` `by_amendment`. -/
def movesByEvent : List (Event × String × Nat) := [
  (.igco, "1993/89/27", 18),
  (.adoption, "2004/28/31", 1),
  (.schools, "2008/5/3", 7)]

/-- Expected `by_kind` counts matching `results/renumbering.json`. -/
def movesByKind : List (MoveKind × Nat) := [
  (.reenacted, 18),
  (.renumbered, 8)]

/-- Per-`Event`, per-amendment, and per-kind move counts derived directly
from `moves`. -/
theorem event_and_kind_counts :
    (moves.filter (·.event == .igco)).length = 18 ∧
    (moves.filter (·.event == .adoption)).length = 1 ∧
    (moves.filter (·.event == .schools)).length = 7 ∧
    movesByEvent.all (fun (e, cite, n) =>
      eventAmendment e == cite && (moves.filter (·.event == e)).length == n) = true ∧
    (moves.filter (fun m => eventKind m.event == .reenacted)).length = 18 ∧
    (moves.filter (fun m => eventKind m.event == .renumbered)).length = 8 ∧
    movesByKind.all (fun (k, n) =>
      (moves.filter (fun m => eventKind m.event == k)).length == n) = true ∧
    (movesByEvent.map (fun (_, _, n) => n)).sum = moves.length ∧
    (movesByKind.map Prod.snd).sum = moves.length := by
  decide +kernel

/-- Source-note citation evidencing later additions at operational former numbers. -/
def formerAdditionBasis : Event → String
  | .igco => "1995/88/2"
  | .adoption => "2004/28/32"
  | .schools => "2008/5/8"

/-- Count of operational former numbers in `moves` for `(cap, e)`. -/
def operationalFormerCount (cap : Nat) (e : Event) : Nat :=
  (moves.filter (fun m =>
    m.formerStatus == .operational && m.former.chapter == cap && m.event == e)).length

/-- Expected `former_operational_addition` counts keyed by `(former.chapter, event)`. -/
def formerOperationalAdditions : List (Nat × Event × String × Nat) := [
  (1, .igco, "1995/88/2", 9),
  (290, .adoption, "2004/28/32", 1),
  (1117, .schools, "2008/5/8", 7)]

/-- Every operational former number matches the exact `(former.chapter, event)`
addition count in `results/renumbering.json`, and no operational former lies
outside those three groups. -/
theorem former_operational_additions_derived :
    formerOperationalAdditions.all (fun (cap, e, cite, n) =>
      formerAdditionBasis e == cite && operationalFormerCount cap e == n) = true ∧
    (moves.filter (·.formerStatus == .operational)).all (fun m =>
      formerOperationalAdditions.any (fun (cap, e, _, _) =>
        m.former.chapter == cap && m.event == e)) = true ∧
    (formerOperationalAdditions.map (fun (_, _, _, n) => n)).sum =
      (moves.filter (·.formerStatus == .operational)).length := by
  decide +kernel

/-- Every non-`.igco` move (all renumberings) has an operational former number. -/
theorem former_non_igco_is_operational :
    ∀ m ∈ moves, m.event ≠ .igco → m.formerStatus = .operational := by
  have h : moves.all (fun m => decide (m.event = .igco) || decide (m.formerStatus = .operational)) = true := by
    decide +kernel
  intro m hm hne
  have hm' := List.all_eq_true.mp h m hm
  simpa [hne] using hm'

/-! ## Typed catalogue of the five excluded controls -/

/-- Classification matching `scripts/renumbering.py` and `docs/RENUMBERING.md`. -/
inductive ControlKind where
  | repealedDestination
  | separateRepealAndAddition
  | currentCitationNoDestinationChild
  | externalInstrumentReference
  | unpairedInstrumentNote
  deriving Repr, DecidableEq, BEq

/-- A single control excluded from the 26 moves. `site` is the location
examined; `citedCandidate` records a local move-table former address referenced
or homonymous with the citation (if any); `candidateDestination` records the
paired destination for that control (outside `allHosts` for repeal controls
with `citedCandidate = none`, and equal to `(history target).map Move.destination`
inside `allHosts` when `citedCandidate = some target`). -/
structure ControlEntry where
  site : Address
  kind : ControlKind
  /-- Whether an operational `editorialNote` cue matched at `site`. -/
  hasOperationalCueHit : Bool
  citedCandidate : Option Address := none
  candidateDestination : Option Address := none
  deriving Repr, DecidableEq, BEq

/-- The five controls from `results/renumbering.json` `controls_outside_move_count`.
Only `599/s17` has an operational `editorialNote` cue hit; `1/s81` and `1/s92`
are `sourceNote`/repeal controls; `1117/s2` and `290/s20J_2_a` are citing
sites whose cited or homonymous targets (`1117/s5`, `290/s25`) are in `history`. -/
def controlsOutsideMoves : List ControlEntry := [
  ⟨⟨1, "s81"⟩, .repealedDestination, false, none, some ⟨221, "s101B"⟩⟩,
  ⟨⟨1, "s92"⟩, .separateRepealAndAddition, false, none, some ⟨221, "s101J"⟩⟩,
  ⟨⟨1117, "s2"⟩, .currentCitationNoDestinationChild, false, some ⟨1117, "s5"⟩, some ⟨1117, "s18"⟩⟩,
  ⟨⟨290, "s20J_2_a"⟩, .externalInstrumentReference, false, some ⟨290, "s25"⟩, some ⟨290, "s33"⟩⟩,
  ⟨⟨599, "s17"⟩, .unpairedInstrumentNote, true, none, none⟩]

/-- Operational `editorialNote` cue hits reported in `results/renumbering.json`. -/
def cueHitsEn : Nat := 34
def cueHitsZhHant : Nat := 35

/-- All five control sites are distinct, distinct in kind, and absent from both
`history` and `allHosts`. The single operational cue hit at `599/s17` accounts
for the gap between 35 Chinese and 34 English cue hits. -/
theorem controls_outside_moves :
    controlsOutsideMoves.length = 5 ∧
    (controlsOutsideMoves.map ControlEntry.site).Nodup ∧
    (controlsOutsideMoves.map ControlEntry.kind).Nodup ∧
    controlsOutsideMoves.all (fun c => (history c.site).isNone && !allHosts.contains c.site) = true ∧
    (controlsOutsideMoves.filter (·.hasOperationalCueHit)).map ControlEntry.site = [⟨599, "s17"⟩] ∧
    cueHitsEn = allHosts.length ∧
    cueHitsZhHant = allHosts.length + (controlsOutsideMoves.filter (·.hasOperationalCueHit)).length := by
  decide +kernel

/-- Across all five excluded controls, when `citedCandidate` is `none`
(`1/s81`, `1/s92`), any `candidateDestination` lies outside `allHosts`; when
`citedCandidate = some target` (`1117/s2`, `290/s20J_2_a`),
`candidateDestination` equals `(history target).map Move.destination` and lies
inside `allHosts`. -/
theorem repeal_control_destinations_outside_hosts :
    ∀ c ∈ controlsOutsideMoves,
      match c.citedCandidate, c.candidateDestination with
      | none, some d => !allHosts.contains d = true
      | none, none => True
      | some target, some d =>
          (history target).map Move.destination = some d ∧
          allHosts.contains d = true
      | some _, none => False := by
  intro c hc
  simp only [controlsOutsideMoves, List.mem_cons, List.not_mem_nil, or_false] at hc
  rcases hc with rfl | rfl | rfl | rfl | rfl <;> decide

/-- Unlike the citing sites themselves (`1117/s2`, `290/s20J_2_a`), every
`citedCandidate` recorded on a control IS present in `history`. -/
theorem control_cited_targets_in_history :
    ∀ c ∈ controlsOutsideMoves,
      match c.citedCandidate with
      | some target => (history target).isSome = true
      | none => True := by
  intro c hc
  simp only [controlsOutsideMoves, List.mem_cons, List.not_mem_nil, or_false] at hc
  rcases hc with rfl | rfl | rfl | rfl | rfl <;> decide

/-! ## Citation-routing guard wrapping `Renumbering.consult` -/

/-- Extended context adding two citation-level checks absent from raw
`Renumbering.Context`:
- `localInstrument`: whether the citation targets `m.former`'s own domestic
  Hong Kong Ordinance (excluding both treaties/conventions and other Hong Kong
  enactments such as `Cap. 279 s. 5` cited inside `Cap. 1117`).
- `childSuffix` / `destinationChildVerified`: whether any attached child
  suffix (such as a subsection number) has been verified at the destination. -/
structure GuardedContext extends Context where
  /-- True only when the citation targets `m.former`'s own domestic Hong Kong
  Ordinance, excluding both treaties/conventions and other Hong Kong enactments
  (e.g. `Cap. 279 s. 5` cited inside `Cap. 1117`). -/
  localInstrument : Bool := false
  childSuffix : Option String := none
  destinationChildVerified : Bool := false
  deriving Repr

/-- Guarded wrapper over `Renumbering.consult`. Returns `none` for citations
outside `m.former`'s own domestic Hong Kong Ordinance and for citations carrying
an unverified child suffix. Returning `some m.destination` identifies only the
section to consult and never rewrites printed wording or carries over
`childSuffix`. -/
def guardedConsult (m : Move) (day : Nat) (ctx : GuardedContext) : Option Address :=
  if ctx.localInstrument && (ctx.childSuffix.isNone || ctx.destinationChildVerified) then
    consult m day ctx.toContext
  else
    none

theorem guardedConsult_iff (m : Move) (day : Nat) (ctx : GuardedContext) (a : Address) :
    guardedConsult m day ctx = some a ↔
      ctx.localInstrument = true ∧
      (ctx.childSuffix = none ∨ ctx.destinationChildVerified = true) ∧
      consult m day ctx.toContext = some a := by
  cases h : ctx.childSuffix <;> simp [guardedConsult, h, and_assoc]

theorem guardedConsult_blocks_external_instrument (m : Move) (day : Nat) (ctx : GuardedContext) :
    guardedConsult m day {ctx with localInstrument := false} = none := by
  simp [guardedConsult]

theorem guardedConsult_blocks_unverified_child (m : Move) (day : Nat) (ctx : GuardedContext)
    (sfx : String) :
    guardedConsult m day {ctx with childSuffix := some sfx, destinationChildVerified := false} = none := by
  simp [guardedConsult]

theorem guardedConsult_implies_consult (m : Move) (day : Nat) (ctx : GuardedContext)
    (a : Address) (h : guardedConsult m day ctx = some a) :
    consult m day ctx.toContext = some a :=
  ((guardedConsult_iff m day ctx a).mp h).2.2

/-- Example local renumbering context with transition checks cleared and no
child suffix attached. -/
def confirmedGuarded : GuardedContext :=
  { referent := .earlierProvision
    authority := .renumbering true
    transitionClear := true
    localInstrument := true }

/-- Sample `.igco` move used for undated-commencement boundary verification. -/
def igcoSample : Move := ⟨⟨1, "s82"⟩, ⟨221, "s101C"⟩, .igco, .operational⟩

/-- Sample `.igco` context with all premises satisfied except `externalStart`. -/
def confirmedIgcoNoStart : GuardedContext :=
  { referent := .earlierProvision
    authority := .reenactment true true false
    transitionClear := true
    externalStart := none
    localInstrument := true }

/-- Sample `.igco` context with a separately supplied commencement date
(`19940325`) used for boundary verification. -/
def confirmedIgcoDated : GuardedContext :=
  { confirmedIgcoNoStart with externalStart := some 19940325 }

/-- Date boundaries for `adoption` (`20060124`/`20060125`), `school`
(`20080417`/`20080418`), dated and undated `.igco` (`19940324`/`19940325`), and
post-snapshot `20261208` (both query day and `externalStart`). -/
theorem guarded_date_boundaries :
    guardedConsult adoption 20060124 confirmedGuarded = none ∧
    guardedConsult adoption 20060125 confirmedGuarded = some ⟨290, "s33"⟩ ∧
    guardedConsult school 20080417 confirmedGuarded = none ∧
    guardedConsult school 20080418 confirmedGuarded = some ⟨1117, "s18"⟩ ∧
    guardedConsult igcoSample 19940324 confirmedIgcoDated = none ∧
    guardedConsult igcoSample 19940325 confirmedIgcoDated = some ⟨221, "s101C"⟩ ∧
    guardedConsult igcoSample snapshot confirmedIgcoNoStart = none ∧
    guardedConsult adoption 20261208 confirmedGuarded = none ∧
    guardedConsult school 20261208 confirmedGuarded = none ∧
    guardedConsult igcoSample 20261208 confirmedIgcoDated = none ∧
    guardedConsult igcoSample snapshot
      { confirmedIgcoNoStart with externalStart := some 20261208 } = none := by
  decide

/-- Treaty references (such as Convention Article 25 at `290/s20J_2_a`),
unverified child suffixes (such as subsection `(1)` carried from `1117/s5` to
`1117/s18`), and `referent := .currentEntry` (even with `destinationChildVerified := true`)
are not routed to moved domestic destinations. -/
theorem guarded_negative_routing_boundaries :
    guardedConsult adoption 20060125 { confirmedGuarded with localInstrument := false } = none ∧
    guardedConsult school 20080418
      { confirmedGuarded with childSuffix := some "_1", destinationChildVerified := false } = none ∧
    guardedConsult school 20080418
      { confirmedGuarded with
          referent := .currentEntry
          childSuffix := some "_1"
          destinationChildVerified := true } = none := by
  decide

end HKLaw.RenumberingControls
