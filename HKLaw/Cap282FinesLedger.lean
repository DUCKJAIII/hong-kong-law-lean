import HKLaw.AppointmentsData
import HKLaw.FineData

/-!
# Cap. 282 cross-ledger summary: fines and personal appointments · 第 282 章罰款級數與個人委任跨帳冊核對

Cross-checks the *Employees' Compensation Ordinance* (`Cap. 282`, `2026-05-14`
bilingual editions, release `a06088fd2679d2bf48262ac6`) across two snapshot
ledgers without duplicating any row literal:

* `HKLaw.Fines.Snapshot` (`batch013`, `25` matched Schedule 8 mentions across
  `25` unique printed locations and `20` section prefixes; `batch012` and
  `batch014` contain `0` Cap. 282 rows, and all three blocks contain `0`
  subsidiary `282*` rows).
* `HKLaw.Appointments.Snapshot` (`1` paired personal-appointment row:
  `cap282_s16E_6`, reading as a statutory `.duty`).

In `results/fines.json` (release `a06088fd2679d2bf48262ac6`), `0` locations are
listed under `withheld` for `Cap. 282` or any `282*` subsidiary chapter.
Principal-ordinance scope applies: subsidiary instruments (`Cap. 282A`,
`Cap. 282B`) are excluded from this ledger.

No verbatim Cap. 282 statutory text is reproduced here. Official bilingual
texts (Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK; source
rights remain with the HKSAR Government and relevant organisations):
* Cap. 282: https://www.elegislation.gov.hk/hk/cap282!en · https://www.elegislation.gov.hk/hk/cap282!zh-Hant-HK
* Cap. 221 Schedule 8: https://www.elegislation.gov.hk/hk/cap221/sch8!en · https://www.elegislation.gov.hk/hk/cap221/sch8!zh-Hant-HK

Caveat: these theorems verify only the extracted snapshot rows, their Schedule 8
lookup amounts, lexical cues, section-wide flag tokens, and cross-ledger key
alignment. They do not establish offence elements, guilt, defences,
commencement, or sentencing discretion. `HKLaw.FineData` captures only paired
explicit Schedule 8 level mentions in operational main-body sections (excluding
direct HK-dollar fines, daily fine dollar rates, schedules, notes, definitions,
and partial-commencement-flagged sections), and `HKLaw.AppointmentsData`
captures only clauses matching its restricted active-grant grammar, so these
bounds and `0` subsidiary rows do not exhaust monetary or continuing-offence
penalties.
-/

namespace HKLaw.Cap282FinesLedger

open HKLaw.Fines
open HKLaw.Fines.Snapshot
open HKLaw.Appointments

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

def cap282Release : String := "a06088fd2679d2bf48262ac6"
def cap282Chapter : String := "282"
def cap282Edition : String := "2026-05-14"

/-- Count of `Cap. 282` (or `282*`) locations listed under `withheld` in
`results/fines.json` for release `a06088fd2679d2bf48262ac6`. -/
def cap282WithheldCount : Nat := 0

/-! ## 1. Pure `List Char` helpers · 純字元列表輔助函數 -/

def splitCommaChars : List Char → List (List Char)
  | [] => [[]]
  | c :: cs =>
    if c == ',' then
      [] :: splitCommaChars cs
    else
      match splitCommaChars cs with
      | [] => [[c]]
      | part :: rest => (c :: part) :: rest

def flagTokens (flags : String) : List String :=
  if flags == "-" || flags.isEmpty then []
  else ((splitCommaChars flags.toList).filter (!·.isEmpty)).map String.ofList

def hasFlag (token : String) (r : Occurrence) : Bool :=
  (flagTokens r.flags).elem token

def isPrefixChars (pre cs : List Char) : Bool :=
  cs.take pre.length == pre

def endsWithChars (suffix cs : List Char) : Bool :=
  cs.reverse.take suffix.length == suffix.reverse

def isSub282 (chapter : String) : Bool :=
  chapter != cap282Chapter && isPrefixChars cap282Chapter.toList chapter.toList

def startsWithPrefix (pre : String) (s : String) : Bool :=
  isPrefixChars pre.toList s.toList

def sourcePrefix (s : String) : List Char :=
  s.toList.takeWhile (fun c => c != '_')

def sourcePrefixStr (s : String) : String :=
  String.ofList (sourcePrefix s)

def endsWithParagraphMarker (s : String) : Bool :=
  let cs := s.toList
  endsWithChars ['_', 'a'] cs ||
  endsWithChars ['_', 'b'] cs ||
  endsWithChars ['_', 'i'] cs ||
  endsWithChars ['_', 'i', 'i'] cs

/-! ## 2. Derivation from `HKLaw.FineData` · 由罰款快照導出 -/

def cap282FineRows : List Occurrence :=
  batch013.rows.filter (fun r => r.chapter == cap282Chapter)

theorem cap282_block_counts :
    (batch012.rows.filter (fun r => r.chapter == cap282Chapter)).length = 0 ∧
    (batch012.rows.filter (fun r => isSub282 r.chapter)).length = 0 ∧
    cap282FineRows.length = 25 ∧
    (batch013.rows.filter (fun r => isSub282 r.chapter)).length = 0 ∧
    (batch014.rows.filter (fun r => r.chapter == cap282Chapter)).length = 0 ∧
    (batch014.rows.filter (fun r => isSub282 r.chapter)).length = 0 := by
  decide +kernel

theorem cap282_fine_metadata_and_uniqueness :
    cap282FineRows.all (fun r =>
      r.chapter == cap282Chapter &&
      r.version == cap282Edition &&
      r.ordinal == 1) = true ∧
    (cap282FineRows.map Occurrence.source).Nodup ∧
    (cap282FineRows.map fun r => (r.source, r.ordinal)).Nodup := by
  decide +kernel

theorem cap282_section_prefix_counts :
    (cap282FineRows.map fun r => sourcePrefixStr r.source).eraseDups.length = 20 ∧
    (cap282FineRows.filter fun r => sourcePrefixStr r.source == "s40").length = 2 ∧
    (cap282FineRows.filter fun r => sourcePrefixStr r.source == "s41").length = 2 ∧
    (cap282FineRows.filter fun r => sourcePrefixStr r.source == "s45C").length = 4 ∧
    (cap282FineRows.filter fun r => startsWithPrefix "s6" r.source).length = 4 ∧
    (cap282FineRows.filter fun r => startsWithPrefix "s45" r.source).length = 6 ∧
    (cap282FineRows.filter fun r => startsWithPrefix "s16" r.source).length = 3 := by
  decide +kernel

theorem cap282_multi_row_prefixes_exact :
    let prefixes := cap282FineRows.map fun r => sourcePrefixStr r.source
    prefixes.eraseDups.filter (fun p => (prefixes.filter (· == p)).length > 1) =
      ["s40", "s41", "s45C"] := by
  decide +kernel

/-! ## 3. Schedule 8 scale agreement · 第 221 章附表 8 款額核對 -/

theorem cap282_row_in_source_block (r : Occurrence) (hr : r ∈ cap282FineRows) :
    r ∈ batch013.rows :=
  (List.mem_filter.mp hr).1

theorem cap282_schedule8_sound (r : Occurrence) (hr : r ∈ cap282FineRows) :
    0 < r.ordinal ∧ Fines.amount r.level = some r.hkd :=
  Fines.Block.sound batch013 r (cap282_row_in_source_block r hr)

def countLevel (lvl : Nat) : Nat :=
  (cap282FineRows.filter fun r => r.level == lvl).length

theorem cap282_level_distribution :
    [1, 2, 3, 4, 5, 6].map countLevel = [0, 0, 6, 1, 8, 10] ∧
    ([1, 2, 3, 4, 5, 6].map countLevel).sum = 25 := by
  decide +kernel

theorem cap282_levels_and_hkd_bounded :
    ∀ r ∈ cap282FineRows, 3 ≤ r.level ∧ r.level ≤ 6 ∧ 10000 ≤ r.hkd ∧ r.hkd ≤ 100000 := by
  have hall : cap282FineRows.all (fun r =>
      decide (3 ≤ r.level ∧ r.level ≤ 6 ∧ 10000 ≤ r.hkd ∧ r.hkd ≤ 100000)) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

theorem cap282_single_level4_witness :
    ∀ r ∈ cap282FineRows,
      (r.level = 4 ↔ r.source = "s45D_2") ∧
      (r.source = "s45D_2" →
        r.hkd = 25000 ∧ r.cue = .prescription ∧ r.flags = "custody,rulemaking") := by
  have hall : cap282FineRows.all (fun r =>
      decide ((r.level = 4 ↔ r.source = "s45D_2") ∧
        (r.source = "s45D_2" →
          r.hkd = 25000 ∧ r.cue = .prescription ∧ r.flags = "custody,rulemaking"))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

/-! ## 4. Cue partition and structural matrix · 語境標記劃分與層級矩陣 -/

def countCue (c : Cue) : Nat :=
  (cap282FineRows.filter fun r => r.cue == c).length

def countCueLevel (c : Cue) (lvl : Nat) : Nat :=
  (cap282FineRows.filter fun r => r.cue == c && r.level == lvl).length

def cap282ContextSources : List String :=
  ["s40_2_a", "s40_2_b", "s45C_2_a_i", "s45C_2_a_ii", "s45C_2_b", "s49_2"]

theorem cap282_cue_partition :
    [.liability, .context, .prescription].map countCue = [18, 6, 1] ∧
    ([.liability, .context, .prescription].map countCue).sum = 25 := by
  decide +kernel

theorem cap282_cue_level_matrix :
    [1, 2, 3, 4, 5, 6].map (countCueLevel .liability) = [0, 0, 5, 0, 7, 6] ∧
    [1, 2, 3, 4, 5, 6].map (countCueLevel .context) = [0, 0, 1, 0, 1, 4] ∧
    [1, 2, 3, 4, 5, 6].map (countCueLevel .prescription) = [0, 0, 0, 1, 0, 0] := by
  decide +kernel

theorem cap282_cue_structural_witnesses :
    ∀ r ∈ cap282FineRows,
      (r.cue = .prescription ↔ r.source = "s45D_2") ∧
      (r.cue = .context ↔ r.source ∈ cap282ContextSources) ∧
      (endsWithParagraphMarker r.source = true → r.cue = .context) ∧
      (r.cue = .context ∧ endsWithParagraphMarker r.source = false ↔ r.source = "s49_2") := by
  have hall : cap282FineRows.all (fun r =>
      decide ((r.cue = .prescription ↔ r.source = "s45D_2") ∧
        (r.cue = .context ↔ r.source ∈ cap282ContextSources) ∧
        (endsWithParagraphMarker r.source = true → r.cue = .context) ∧
        (r.cue = .context ∧ endsWithParagraphMarker r.source = false ↔ r.source = "s49_2"))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

/-! ## 5. Section-flag tokens, combos and structural implications · 條文標記詞彙與組合劃分 -/

def cap282FlagTokens : List String :=
  ["qualification", "custody", "mode", "rulemaking", "continuing"]

def cap282FlagCombos : List String := [
  "-",
  "continuing,custody,mode,rulemaking",
  "custody,mode",
  "custody,mode,qualification",
  "custody,rulemaking",
  "qualification"]

def countFlagToken (tok : String) : Nat :=
  (cap282FineRows.filter fun r => hasFlag tok r).length

def countFlagCombo (combo : String) : Nat :=
  (cap282FineRows.filter fun r => r.flags == combo).length

theorem cap282_flag_token_dictionary_complete :
    cap282FlagTokens.Nodup ∧
    countFlagToken "repeat" = 0 ∧
    (∀ r ∈ cap282FineRows, ∀ t ∈ flagTokens r.flags, t ∈ cap282FlagTokens) := by
  refine ⟨by decide, by decide +kernel, ?_⟩
  have hall : cap282FineRows.all (fun r =>
      (flagTokens r.flags).all fun t => cap282FlagTokens.elem t) = true := by
    decide +kernel
  intro r hr t ht
  exact List.elem_iff.mp (List.all_eq_true.mp (List.all_eq_true.mp hall r hr) t ht)

theorem cap282_flag_token_counts :
    cap282FlagTokens.map countFlagToken = [21, 9, 8, 2, 1] ∧
    countFlagCombo "-" = 1 := by
  decide +kernel

theorem cap282_flag_combo_partition :
    cap282FlagCombos.Nodup ∧
    cap282FlagCombos.map countFlagCombo = [1, 1, 1, 6, 1, 15] ∧
    (cap282FlagCombos.map countFlagCombo).sum = 25 ∧
    (∀ r ∈ cap282FineRows, r.flags ∈ cap282FlagCombos) := by
  refine ⟨by decide, by decide +kernel, by decide +kernel, ?_⟩
  have hall : cap282FineRows.all (fun r => cap282FlagCombos.elem r.flags) = true := by
    decide +kernel
  intro r hr
  exact List.elem_iff.mp (List.all_eq_true.mp hall r hr)

theorem cap282_flag_structural_implications :
    ∀ r ∈ cap282FineRows,
      (hasFlag "mode" r = true → hasFlag "custody" r = true) ∧
      (hasFlag "custody" r = true ∧ hasFlag "mode" r = false ↔ r.source = "s45D_2") ∧
      (r.cue = .context → hasFlag "custody" r = true ∧ hasFlag "mode" r = true) ∧
      (r.cue = .prescription →
        hasFlag "rulemaking" r = true ∧ hasFlag "custody" r = true ∧
        hasFlag "qualification" r = false) ∧
      (hasFlag "rulemaking" r = true ↔ r.source = "s45D_2" ∨ r.source = "s49_2") ∧
      (hasFlag "continuing" r = true ↔ r.source = "s49_2") ∧
      (r.flags = "-" ↔ r.source = "s48_2") ∧
      (r.flags = "-" → r.cue = .liability ∧ r.level = 6) ∧
      (hasFlag "qualification" r = false ↔
        r.source = "s45D_2" ∨ r.source = "s47_1" ∨ r.source = "s48_2" ∨ r.source = "s49_2") := by
  have hall : cap282FineRows.all (fun r =>
      decide ((hasFlag "mode" r = true → hasFlag "custody" r = true) ∧
        (hasFlag "custody" r = true ∧ hasFlag "mode" r = false ↔ r.source = "s45D_2") ∧
        (r.cue = .context → hasFlag "custody" r = true ∧ hasFlag "mode" r = true) ∧
        (r.cue = .prescription →
          hasFlag "rulemaking" r = true ∧ hasFlag "custody" r = true ∧
          hasFlag "qualification" r = false) ∧
        (hasFlag "rulemaking" r = true ↔ r.source = "s45D_2" ∨ r.source = "s49_2") ∧
        (hasFlag "continuing" r = true ↔ r.source = "s49_2") ∧
        (r.flags = "-" ↔ r.source = "s48_2") ∧
        (r.flags = "-" → r.cue = .liability ∧ r.level = 6) ∧
        (hasFlag "qualification" r = false ↔
          r.source = "s45D_2" ∨ r.source = "s47_1" ∨ r.source = "s48_2" ∨ r.source = "s49_2"))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

/-! ## 6. Sound and complete lookup & withheld count · 檢索健全性與未配對計數 -/

def findBySource (src : String) : Option Occurrence :=
  cap282FineRows.find? (fun r => r.source == src)

def findBySourceAndOrdinal (src : String) (ord : Nat) : Option Occurrence :=
  cap282FineRows.find? (fun r => r.source == src && r.ordinal == ord)

private theorem find?_eq_some_of_mem_nodup {α β : Type} [BEq β] [LawfulBEq β]
    {xs : List α} {key : α → β} (hn : (xs.map key).Nodup) {x : α} (hx : x ∈ xs) :
    xs.find? (fun y => key y == key x) = some x := by
  induction xs with
  | nil => cases hx
  | cons a t ih =>
    simp only [List.map_cons, List.nodup_cons] at hn
    simp only [List.find?_cons]
    cases hx with
    | head =>
      simp
    | tail _ ht =>
      have hne : key a ≠ key x := fun heq =>
        hn.1 (heq ▸ List.mem_map_of_mem ht)
      have hbeq : (key a == key x) = false := beq_false_of_ne hne
      simp [hbeq, ih hn.2 ht]

theorem findBySource_sound (src : String) (r : Occurrence)
    (h : findBySource src = some r) :
    r ∈ cap282FineRows ∧ r.source = src := by
  have hm := List.mem_of_find?_eq_some h
  have hp := List.find?_some h
  exact ⟨hm, eq_of_beq hp⟩

theorem findBySource_complete (r : Occurrence) (hr : r ∈ cap282FineRows) :
    findBySource r.source = some r :=
  find?_eq_some_of_mem_nodup cap282_fine_metadata_and_uniqueness.2.1 hr

theorem findBySource_none_iff (src : String) :
    findBySource src = none ↔ ∀ r ∈ cap282FineRows, r.source ≠ src := by
  unfold findBySource
  rw [List.find?_eq_none]
  constructor
  · intro h r hr heq
    exact h r hr (beq_iff_eq.mpr heq)
  · intro h r hr hp
    exact h r hr (eq_of_beq hp)

theorem findBySourceAndOrdinal_sound (src : String) (ord : Nat) (r : Occurrence)
    (h : findBySourceAndOrdinal src ord = some r) :
    r ∈ cap282FineRows ∧ r.source = src ∧ r.ordinal = ord := by
  have hm := List.mem_of_find?_eq_some h
  have hp := List.find?_some h
  simp only [Bool.and_eq_true, beq_iff_eq] at hp
  exact ⟨hm, hp.1, hp.2⟩

theorem findBySourceAndOrdinal_complete (r : Occurrence) (hr : r ∈ cap282FineRows) :
    findBySourceAndOrdinal r.source r.ordinal = some r := by
  have heq : (fun y : Occurrence => y.source == r.source && y.ordinal == r.ordinal) =
      (fun y : Occurrence => (y.source, y.ordinal) == (r.source, r.ordinal)) := by
    funext y
    apply Bool.eq_iff_iff.mpr
    simp only [Bool.and_eq_true, beq_iff_eq, Prod.mk.injEq]
  unfold findBySourceAndOrdinal
  rw [heq]
  exact find?_eq_some_of_mem_nodup cap282_fine_metadata_and_uniqueness.2.2 hr

theorem cap282_withheld_count_zero : cap282WithheldCount = 0 := rfl

/-! ## 7. Cross-ledger alignment with `HKLaw.AppointmentsData` · 與委任權力快照跨帳冊核對 -/

def cap282Appointments : List Appointments.Row :=
  Appointments.Snapshot.rows.filter (fun r => r.loc.chapter == cap282Chapter)

theorem cap282_appointments_exact :
    cap282Appointments = [Appointments.Snapshot.cap282_s16E_6] ∧
    cap282Appointments.length = 1 := by
  decide +kernel

theorem cap282_appointments_fields_and_mandate :
    Appointments.Snapshot.cap282_s16E_6.loc = ⟨"282", "2026-05-14", "s16E_6", 729, 730⟩ ∧
    Appointments.Snapshot.cap282_s16E_6.actorEN = "Commissioner" ∧
    Appointments.Snapshot.cap282_s16E_6.actorTC = "處長" ∧
    Appointments.Snapshot.cap282_s16E_6.en = .shall ∧
    Appointments.Snapshot.cap282_s16E_6.tc = .xu ∧
    Appointments.Snapshot.cap282_s16E_6.objectEN = .member ∧
    Appointments.Snapshot.cap282_s16E_6.objectTC = .member ∧
    Appointments.Snapshot.cap282_s16E_6.hintEN = .unmarked ∧
    Appointments.Snapshot.cap282_s16E_6.hintTC = .unmarked ∧
    Appointments.Snapshot.cap282_s16E_6.maxYearsEN = none ∧
    Appointments.Snapshot.cap282_s16E_6.maxYearsTC = none ∧
    Appointments.Snapshot.cap282_s16E_6.mandate = some .duty := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_,
    Appointments.Snapshot.cap282_s16E_6_reading⟩ <;> decide +kernel

theorem cap282_cross_ledger_edition_consistent :
    ∀ a ∈ cap282Appointments, ∀ f ∈ cap282FineRows,
      a.loc.chapter = f.chapter ∧ a.loc.version = f.version := by
  have ha : cap282Appointments.all (fun a =>
      a.loc.chapter == cap282Chapter && a.loc.version == cap282Edition) = true := by
    decide +kernel
  have hf := cap282_fine_metadata_and_uniqueness.1
  intro a haMem f hfMem
  have haOk := List.all_eq_true.mp ha a haMem
  have hfOk := List.all_eq_true.mp hf f hfMem
  simp only [Bool.and_eq_true, beq_iff_eq] at haOk hfOk
  exact ⟨haOk.1.trans hfOk.1.1.symm, haOk.2.trans hfOk.1.2.symm⟩

theorem cap282_cross_ledger_sections_disjoint :
    ∀ a ∈ cap282Appointments, ∀ f ∈ cap282FineRows,
      a.loc.printed ≠ f.source ∧ sourcePrefix a.loc.printed ≠ sourcePrefix f.source := by
  have hall : cap282Appointments.all (fun a =>
      cap282FineRows.all (fun f =>
        decide (a.loc.printed ≠ f.source ∧ sourcePrefix a.loc.printed ≠ sourcePrefix f.source))) = true := by
    decide +kernel
  intro a haMem f hfMem
  exact of_decide_eq_true (List.all_eq_true.mp (List.all_eq_true.mp hall a haMem) f hfMem)

theorem cap282_s16E_6_absent_from_fines :
    findBySource "s16E_6" = none ∧
    ∀ r ∈ cap282FineRows, r.source ≠ "s16E_6" := by
  have hnone : findBySource "s16E_6" = none := by decide +kernel
  exact ⟨hnone, (findBySource_none_iff "s16E_6").mp hnone⟩

end HKLaw.Cap282FinesLedger
