import HKLaw.AppointmentsData
import HKLaw.FineData

/-!
# Cap. 374 fine-level and appointment ledger · 第 374 章罰款級數及委任紀錄

Cross-ledger verification of every Road Traffic Ordinance (`Cap. 374`,
`《道路交通條例》`) entry in the committed 7 December 2026 snapshots
(`release a06088fd2679d2bf48262ac6`), reusing `HKLaw.FineData` and
`HKLaw.AppointmentsData` directly with zero duplicated row literals.

* Source credit: Department of Justice, Hong Kong e-Legislation (HKeL) via
  DATA.GOV.HK. Source rights remain with the HKSAR Government and providers.
* Verified editions:
  - Cap. 374 (EN & zh-Hant): `2026-08-03`
    - EN: https://www.elegislation.gov.hk/hk/cap374!en
    - TC: https://www.elegislation.gov.hk/hk/cap374!zh-Hant-HK
  - Cap. 221 Schedule 8 (EN & zh-Hant): `2026-05-14`
    - EN: https://www.elegislation.gov.hk/hk/cap221/sch8!en
    - TC: https://www.elegislation.gov.hk/hk/cap221/sch8!zh-Hant-HK
* Scope and copyright note: this module encodes structured ledger metadata
  only and contains zero verbatim Cap. 374 statutory quotes.
* Withheld review entry (`results/fines.json`): `Cap. 374 s15` is withheld
  from the paired fine ledger (`en = [4]`, `tc = []`) and is absent from
  `cap374FineRows`.
* Legal caveat: rows record extracted snapshot mentions and conditional
  Schedule 8 amounts or appointment mandates only; they do not establish
  offence elements, guilt, defences, applicability, or sentencing discretion.
  This module is for research only and is not legal advice.
-/

namespace HKLaw.Cap374FinesLedger

open HKLaw
open HKLaw.Fines
open HKLaw.Fines.Snapshot

set_option maxRecDepth 8192
set_option maxHeartbeats 8000000

/-! ## 1. Snapshot derivation and batch provenance · 資料來源與批次劃分 -/

/-- Fine-level occurrences for Cap. 374 derived directly from `batch026` and `batch027`. -/
def cap374FineRows : List Occurrence :=
  (batch026.rows ++ batch027.rows).filter fun r => r.chapter == "374"

/-- Personal-appointment rows for Cap. 374 derived directly from `HKLaw.AppointmentsData`. -/
def cap374Appointments : List Appointments.Row :=
  Appointments.Snapshot.rows.filter fun r => r.loc.chapter == "374"

/-- Adjacent batches contain zero Cap. 374 rows; `batch026` holds 55 and `batch027` holds 59. -/
theorem cap374_batch_provenance :
    (batch025.rows.filter fun r => r.chapter == "374").length = 0 ∧
    (batch026.rows.filter fun r => r.chapter == "374").length = 55 ∧
    (batch027.rows.filter fun r => r.chapter == "374").length = 59 ∧
    (batch028.rows.filter fun r => r.chapter == "374").length = 0 ∧
    cap374FineRows.length = 114 := by
  decide +kernel

/-- Every Cap. 374 fine row belongs to edition `2026-08-03`. -/
theorem cap374_all_chapter_and_version :
    ∀ r ∈ cap374FineRows, r.chapter = "374" ∧ r.version = "2026-08-03" := by
  intro r hr
  have hall : cap374FineRows.all (fun x => x.chapter == "374" && x.version == "2026-08-03") = true := by
    decide +kernel
  have h := List.all_eq_true.mp hall r hr
  exact ⟨eq_of_beq (Bool.and_eq_true_iff.mp h).1, eq_of_beq (Bool.and_eq_true_iff.mp h).2⟩

/-- Ordinals take only values 1 (101 rows) and 2 (13 rows), and `(source, ordinal)` is unique. -/
theorem cap374_ordinals_and_keys :
    (cap374FineRows.filter fun r => r.ordinal == 1).length = 101 ∧
    (cap374FineRows.filter fun r => r.ordinal == 2).length = 13 ∧
    (cap374FineRows.filter fun r => r.ordinal != 1 && r.ordinal != 2).length = 0 ∧
    (cap374FineRows.map Occurrence.source).eraseDups.length = 101 ∧
    (cap374FineRows.map fun r => (r.source, r.ordinal)).Nodup := by
  decide +kernel

/-! ## 2. Schedule 8 agreement via `Block.sound` · 附表 8 金額核對 -/

/-- All 114 Cap. 374 rows satisfy `0 < ordinal` and match `Fines.amount` (Cap. 221 Sch. 8),
proved by composing `Fines.Block.sound` on `batch026` and `batch027`. -/
theorem cap374_schedule8_sound :
    ∀ r ∈ cap374FineRows, 0 < r.ordinal ∧ Fines.amount r.level = some r.hkd := by
  intro r hr
  have hmem : r ∈ batch026.rows ++ batch027.rows := (List.mem_filter.mp hr).1
  cases List.mem_append.mp hmem with
  | inl h26 => exact Fines.Block.sound batch026 r h26
  | inr h27 => exact Fines.Block.sound batch027 r h27

/-! ## 3. Level and cue distributions · 級數及提示類別分佈 -/

def countLevel (lvl : Nat) : Nat :=
  (cap374FineRows.filter fun r => r.level == lvl).length

def countCue (c : Cue) : Nat :=
  (cap374FineRows.filter fun r => r.cue == c).length

def countCueLevel (c : Cue) (lvl : Nat) : Nat :=
  (cap374FineRows.filter fun r => r.cue == c && r.level == lvl).length

/-- Levels 1–5 occur `[25, 19, 32, 36, 2]` times; level 6 is absent; sum is 114. -/
theorem cap374_level_distribution :
    [1, 2, 3, 4, 5, 6].map countLevel = [25, 19, 32, 36, 2, 0] ∧
    (cap374FineRows.filter fun r => r.level < 1 || 6 < r.level).length = 0 ∧
    ([1, 2, 3, 4, 5, 6].map countLevel).sum = 114 := by
  decide +kernel

/-- Cue partition: 48 `.liability`, 66 `.context`, 0 `.prescription`, with per-cue level breakdown. -/
theorem cap374_cue_partition :
    countCue .liability = 48 ∧
    countCue .context = 66 ∧
    countCue .prescription = 0 ∧
    countCue .liability + countCue .context + countCue .prescription = cap374FineRows.length ∧
    [1, 2, 3, 4, 5, 6].map (countCueLevel .liability) = [15, 14, 16, 3, 0, 0] ∧
    [1, 2, 3, 4, 5, 6].map (countCueLevel .context) = [10, 5, 16, 33, 2, 0] ∧
    [1, 2, 3, 4, 5, 6].map (countCueLevel .prescription) = [0, 0, 0, 0, 0, 0] := by
  decide +kernel

/-- Both level-5 rows are `.context` rows at `s36A_1_a` and `s36_1_a`. -/
theorem cap374_level5_only_context :
    ∀ r ∈ cap374FineRows,
      r.level = 5 → r.cue = .context ∧ (r.source = "s36A_1_a" ∨ r.source = "s36_1_a") := by
  intro r hr h5
  have hall : cap374FineRows.all (fun x =>
    x.level != 5 || (x.cue == .context && (x.source == "s36A_1_a" || x.source == "s36_1_a"))) = true := by
    decide +kernel
  have hx := List.all_eq_true.mp hall r hr
  have h5b : (r.level != 5) = false := by simp [h5]
  simp [h5b] at hx
  exact ⟨hx.1, hx.2⟩

/-! ## 4. Pure `List Char` section-flag analysis · 條文標記組合分析 -/

/-- Split a character list on ASCII commas without relying on `String` slice helpers. -/
def splitCommaChars : List Char → List (List Char)
  | [] => []
  | cs => go [] cs
where
  go (acc : List Char) : List Char → List (List Char)
    | [] => [acc.reverse]
    | ',' :: rest => acc.reverse :: go [] rest
    | c :: rest => go (c :: acc) rest

/-- Tokenize a row's `flags` field into pure `List Char` tokens (`"-"` denotes no flags). -/
def flagTokens (s : String) : List (List Char) :=
  match s.toList with
  | [] => []
  | ['-'] => []
  | cs => splitCommaChars cs

def hasFlag (r : Occurrence) (tok : String) : Bool :=
  (flagTokens r.flags).contains tok.toList

/-- Complete 6-token dictionary used across the snapshot's `section_flags` column. -/
def knownFlagTokens : List String :=
  ["continuing", "custody", "mode", "qualification", "repeat", "rulemaking"]

/-- Exact token counts across all 114 Cap. 374 rows (`continuing` and `rulemaking` are absent). -/
theorem cap374_flag_dictionary_and_counts :
    cap374FineRows.all (fun r =>
      (flagTokens r.flags).all fun tok => (knownFlagTokens.map String.toList).contains tok) = true ∧
    knownFlagTokens.map (fun tok => (cap374FineRows.filter fun r => hasFlag r tok).length) =
      [0, 100, 44, 86, 68, 0] := by
  decide +kernel

/-- The 7 exact flag combinations occurring in Cap. 374. -/
def flagCombos : List String := [
  "-",
  "custody",
  "qualification",
  "custody,qualification",
  "custody,repeat",
  "custody,qualification,repeat",
  "custody,mode,qualification,repeat"
]

def countCombo (combo : String) : Nat :=
  (cap374FineRows.filter fun r => r.flags == combo).length

/-- Every Cap. 374 row falls into one of the 7 exact flag combinations summing to 114. -/
theorem cap374_flag_combo_partition :
    cap374FineRows.all (fun r => flagCombos.contains r.flags) = true ∧
    flagCombos.map countCombo = [6, 16, 8, 16, 6, 18, 44] ∧
    (flagCombos.map countCombo).sum = 114 := by
  decide +kernel

/-- Structural implications between flags, ordinals, and wording cues in Cap. 374. -/
theorem cap374_flag_implications :
    (∀ r ∈ cap374FineRows, hasFlag r "mode" = true →
      r.flags = "custody,mode,qualification,repeat") ∧
    (∀ r ∈ cap374FineRows, hasFlag r "repeat" = true →
      hasFlag r "custody" = true) ∧
    (∀ r ∈ cap374FineRows, r.ordinal = 2 →
      r.cue = .context ∧ hasFlag r "repeat" = true ∧ hasFlag r "custody" = true) ∧
    (∀ r ∈ cap374FineRows, (r.flags = "-" ∨ r.flags = "qualification") →
      r.cue = .liability) := by
  have h1 : cap374FineRows.all (fun r =>
    !hasFlag r "mode" || r.flags == "custody,mode,qualification,repeat") = true := by
    decide +kernel
  have h2 : cap374FineRows.all (fun r =>
    !hasFlag r "repeat" || hasFlag r "custody") = true := by
    decide +kernel
  have h3 : cap374FineRows.all (fun r =>
    r.ordinal != 2 || (r.cue == .context && hasFlag r "repeat" && hasFlag r "custody")) = true := by
    decide +kernel
  have h4 : cap374FineRows.all (fun r =>
    !(r.flags == "-" || r.flags == "qualification") || r.cue == .liability) = true := by
    decide +kernel
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro r hr hm
    have hx := List.all_eq_true.mp h1 r hr
    simp [hm] at hx
    exact hx
  · intro r hr hrep
    have hx := List.all_eq_true.mp h2 r hr
    simp [hrep] at hx
    exact hx
  · intro r hr ho
    have hx := List.all_eq_true.mp h3 r hr
    have hob : (r.ordinal != 2) = false := by simp [ho]
    simp [hob] at hx
    exact ⟨hx.1.1, hx.1.2, hx.2⟩
  · intro r hr hf
    have hx := List.all_eq_true.mp h4 r hr
    cases hf with
    | inl hdash => simp [hdash] at hx; exact hx
    | inr hqual => simp [hqual] at hx; exact hx

/-! ## 5. Sound and complete key lookup · 鍵值查找與完備性 -/

/-- Unique lookup by printed `source` and mention `ordinal` within Cap. 374. -/
def findBySourceAndOrdinal (source : String) (ordinal : Nat) : Option Occurrence :=
  cap374FineRows.find? fun r => r.source == source && r.ordinal == ordinal

theorem findBySourceAndOrdinal_sound (source : String) (ordinal : Nat) (r : Occurrence)
    (h : findBySourceAndOrdinal source ordinal = some r) :
    r ∈ cap374FineRows ∧ r.source = source ∧ r.ordinal = ordinal := by
  have hm := List.mem_of_find?_eq_some h
  have hp := List.find?_some h
  have ⟨hs, ho⟩ := Bool.and_eq_true_iff.mp hp
  exact ⟨hm, eq_of_beq hs, eq_of_beq ho⟩

private theorem find?_eq_some_of_mem_nodup_key {xs : List Occurrence} {r : Occurrence}
    (hnodup : (xs.map fun x => (x.source, x.ordinal)).Nodup)
    (hmem : r ∈ xs) :
    xs.find? (fun x => x.source == r.source && x.ordinal == r.ordinal) = some r := by
  induction xs with
  | nil => cases hmem
  | cons x xs ih =>
    simp only [List.map_cons, List.nodup_cons] at hnodup
    cases hmem with
    | head =>
      simp
    | tail _ htail =>
      have hne : (x.source == r.source && x.ordinal == r.ordinal) = false := by
        cases hcmp : (x.source == r.source && x.ordinal == r.ordinal) with
        | false => rfl
        | true =>
          have ⟨hs, ho⟩ := Bool.and_eq_true_iff.mp hcmp
          have hpair : (x.source, x.ordinal) = (r.source, r.ordinal) := by
            exact Prod.ext (eq_of_beq hs) (eq_of_beq ho)
          have hmemPair : (x.source, x.ordinal) ∈ xs.map (fun y => (y.source, y.ordinal)) := by
            rw [hpair]
            exact List.mem_map_of_mem htail
          exact absurd hmemPair hnodup.1
      simp only [List.find?_cons, hne]
      exact ih hnodup.2 htail

theorem findBySourceAndOrdinal_complete (r : Occurrence) (h : r ∈ cap374FineRows) :
    findBySourceAndOrdinal r.source r.ordinal = some r :=
  find?_eq_some_of_mem_nodup_key cap374_ordinals_and_keys.2.2.2.2 h

/-! ## 6. Multi-ordinal sources and withheld `s15` · 多序號條文及未配對條文 -/

/-- The 13 printed locations carrying both ordinal 1 and ordinal 2 mentions. -/
def multiOrdinalSources : List String :=
  (cap374FineRows.filter fun r => r.ordinal == 2).map Occurrence.source

def multiOrdinalPairLe (s : String) : Bool :=
  match findBySourceAndOrdinal s 1, findBySourceAndOrdinal s 2 with
  | some r1, some r2 => r1.level ≤ r2.level
  | _, _ => false

def multiOrdinalPairStepOne (s : String) : Bool :=
  match findBySourceAndOrdinal s 1, findBySourceAndOrdinal s 2 with
  | some r1, some r2 => r2.level == r1.level + 1
  | _, _ => false

def multiOrdinalPairEqual (s : String) : Bool :=
  match findBySourceAndOrdinal s 1, findBySourceAndOrdinal s 2 with
  | some r1, some r2 => r1.level == r2.level
  | _, _ => false

/-- All 13 multi-ordinal sources are monotone non-decreasing (`9` step up by 1, `4` stay equal). -/
theorem cap374_multi_ordinal_monotone :
    multiOrdinalSources.length = 13 ∧
    multiOrdinalSources.Nodup ∧
    multiOrdinalSources.all multiOrdinalPairLe = true ∧
    (multiOrdinalSources.filter multiOrdinalPairStepOne).length = 9 ∧
    (multiOrdinalSources.filter multiOrdinalPairEqual).length = 4 ∧
    (∀ s ∈ multiOrdinalSources,
      ∃ r1 r2, findBySourceAndOrdinal s 1 = some r1 ∧
        findBySourceAndOrdinal s 2 = some r2 ∧
        r1.level ≤ r2.level ∧ r2.level ≤ r1.level + 1) := by
  have hmeta :
      multiOrdinalSources.length = 13 ∧
      multiOrdinalSources.Nodup ∧
      multiOrdinalSources.all multiOrdinalPairLe = true ∧
      (multiOrdinalSources.filter multiOrdinalPairStepOne).length = 9 ∧
      (multiOrdinalSources.filter multiOrdinalPairEqual).length = 4 ∧
      multiOrdinalSources.all (fun s => multiOrdinalPairStepOne s || multiOrdinalPairEqual s) = true := by
    decide +kernel
  refine ⟨hmeta.1, hmeta.2.1, hmeta.2.2.1, hmeta.2.2.2.1, hmeta.2.2.2.2.1, ?_⟩
  intro s hs
  have hstep := List.all_eq_true.mp hmeta.2.2.2.2.2 s hs
  unfold multiOrdinalPairStepOne multiOrdinalPairEqual at hstep
  cases h1 : findBySourceAndOrdinal s 1 with
  | none => simp [h1] at hstep
  | some r1 =>
    cases h2 : findBySourceAndOrdinal s 2 with
    | none => simp [h1, h2] at hstep
    | some r2 =>
      simp [h1, h2] at hstep
      exact ⟨r1, r2, rfl, rfl, by omega, by omega⟩

/-- `s15` is withheld in `results/fines.json` (`en = [4]`, `tc = []`) and absent from `cap374FineRows`. -/
theorem cap374_withheld_s15_absent :
    findBySourceAndOrdinal "s15" 1 = none ∧
    ∀ r ∈ cap374FineRows, r.source ≠ "s15" := by
  have hnone : findBySourceAndOrdinal "s15" 1 = none := by decide +kernel
  have hall : cap374FineRows.all (fun r => r.source != "s15") = true := by decide +kernel
  refine ⟨hnone, ?_⟩
  intro r hr
  have hx := List.all_eq_true.mp hall r hr
  simpa using hx

/-! ## 7. Cross-ledger link to `HKLaw.AppointmentsData` · 委任條文交叉核對 -/

/-- Exactly one Cap. 374 appointment row exists (`cap374_s58_1`), with all key fields verified. -/
theorem cap374_appointments_exact :
    cap374Appointments = [Appointments.Snapshot.cap374_s58_1] ∧
    cap374Appointments.length = 1 ∧
    Appointments.Snapshot.cap374_s58_1.loc = ⟨"374", "2026-08-03", "s58_1", 1822, 1823⟩ ∧
    Appointments.Snapshot.cap374_s58_1.actorEN = "Commissioner of Police" ∧
    Appointments.Snapshot.cap374_s58_1.actorTC = "警務處處長" ∧
    Appointments.Snapshot.cap374_s58_1.en = .may ∧
    Appointments.Snapshot.cap374_s58_1.tc = .ke ∧
    Appointments.Snapshot.cap374_s58_1.objectEN = .person ∧
    Appointments.Snapshot.cap374_s58_1.objectTC = .person ∧
    Appointments.Snapshot.cap374_s58_1.hintEN = .unmarked ∧
    Appointments.Snapshot.cap374_s58_1.hintTC = .unmarked ∧
    Appointments.Snapshot.cap374_s58_1.maxYearsEN = none ∧
    Appointments.Snapshot.cap374_s58_1.maxYearsTC = none ∧
    Appointments.Snapshot.cap374_s58_1.mandate = some .authority := by
  decide +kernel

/-- Both ledgers share Cap. 374 edition `2026-08-03`, and their printed locations are disjoint. -/
theorem cap374_cross_ledger_edition_and_disjoint :
    (∀ a ∈ cap374Appointments, ∀ r ∈ cap374FineRows,
      a.loc.version = r.version ∧ a.loc.printed ≠ r.source) := by
  intro a ha r hr
  have h2 : cap374FineRows.all (fun x => x.version == "2026-08-03" && x.source != "s58_1") = true := by
    decide +kernel
  have haeq : a = Appointments.Snapshot.cap374_s58_1 := by
    have hx := cap374_appointments_exact.1
    rw [hx] at ha
    exact List.mem_singleton.mp ha
  subst haeq
  have hv : Appointments.Snapshot.cap374_s58_1.loc.version = "2026-08-03" :=
    congrArg Appointments.Location.version cap374_appointments_exact.2.2.1
  have hp : Appointments.Snapshot.cap374_s58_1.loc.printed = "s58_1" :=
    congrArg Appointments.Location.printed cap374_appointments_exact.2.2.1
  have hrp := Bool.and_eq_true_iff.mp (List.all_eq_true.mp h2 r hr)
  refine ⟨?_, ?_⟩
  · exact hv.trans (eq_of_beq hrp.1).symm
  · rw [hp]
    intro heq
    have hne : r.source ≠ "s58_1" := by simpa using hrp.2
    exact hne heq.symm

end HKLaw.Cap374FinesLedger
