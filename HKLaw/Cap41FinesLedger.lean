import HKLaw.AppointmentsData
import HKLaw.FineData

/-!
# Cap. 41 cross-ledger summary: fines and personal appointments · 第 41 章罰款級數與個人委任跨帳冊核對

Cross-checks the *Insurance Ordinance* (`Cap. 41`, 《保險業條例》, principal
ordinance, `2026-11-16` bilingual editions, release `a06088fd2679d2bf48262ac6`)
across two snapshot ledgers without duplicating any row literal:

* `HKLaw.Fines.Snapshot` (`batch030` and `batch031`, `70` matched Schedule 8
  mentions across `70` unique printed locations and `57` distinct section
  prefixes; adjacent blocks `batch029` and `batch032` contain `0` Cap. 41 rows;
  `results/fines.json` records `0` withheld Cap. 41 locations).
* `HKLaw.Appointments.Snapshot` (`4` paired personal-appointment rows:
  `cap41_s5E_1`, `cap41_s41B_6`, `cap41_s64ZZF_6`, and `cap41_s95ZZE_6`).

No verbatim Cap. 41 statutory text is reproduced here. Official bilingual
texts (Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK; source
rights remain with the HKSAR Government and relevant organisations):
* Cap. 41: https://www.elegislation.gov.hk/hk/cap41!en · https://www.elegislation.gov.hk/hk/cap41!zh-Hant-HK
* Cap. 221 Schedule 8: https://www.elegislation.gov.hk/hk/cap221/sch8!en · https://www.elegislation.gov.hk/hk/cap221/sch8!zh-Hant-HK

Caveat: these theorems verify only the extracted principal-ordinance snapshot
rows, their Schedule 8 lookup amounts, lexical cues, section-wide flag tokens,
and cross-ledger key alignment. `FineData` extracts only explicit `level 1–6`
Schedule 8 phrases — excluding direct HK-dollar and daily monetary fines and
pecuniary penalties (including paired `(a)` indictment and `(b)` daily limbs
for `_b`/`_a` rows), schedules, and note-filtered sections; subsidiary
instruments (e.g., `Cap. 41P` in `batch033`) lie outside `"41"`; and section
disjointness holds over the grammar/note-filtered snapshots only. They do not
establish offence elements, guilt, defences, commencement, subsidiary
legislation, or sentencing discretion.
-/

namespace HKLaw.Cap41FinesLedger

open HKLaw.Fines
open HKLaw.Fines.Snapshot
open HKLaw.Appointments

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

def cap41Release : String := "a06088fd2679d2bf48262ac6"
def cap41Chapter : String := "41"
def cap41Edition : String := "2026-11-16"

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

def endsWithChars (suffix cs : List Char) : Bool :=
  cs.reverse.take suffix.length == suffix.reverse

def endsWithA (s : String) : Bool :=
  endsWithChars ['_', 'a'] s.toList

def endsWithB (s : String) : Bool :=
  endsWithChars ['_', 'b'] s.toList

def isPrefixChars (pre cs : List Char) : Bool :=
  cs.take pre.length == pre

def startsWithPrefix (pre s : String) : Bool :=
  isPrefixChars pre.toList s.toList

def sourcePrefix (s : String) : List Char :=
  s.toList.takeWhile (fun c => c != '_')

/-! ## 2. Derivation from `HKLaw.FineData` · 由罰款快照導出 -/

def cap41Batch030Rows : List Occurrence :=
  batch030.rows.filter (fun r => r.chapter == cap41Chapter)

def cap41Batch031Rows : List Occurrence :=
  batch031.rows.filter (fun r => r.chapter == cap41Chapter)

def cap41FineRows : List Occurrence :=
  cap41Batch030Rows ++ cap41Batch031Rows

theorem cap41_block_counts :
    (batch029.rows.filter (fun r => r.chapter == cap41Chapter)).length = 0 ∧
    cap41Batch030Rows.length = 6 ∧
    cap41Batch031Rows.length = 64 ∧
    (batch032.rows.filter (fun r => r.chapter == cap41Chapter)).length = 0 ∧
    cap41FineRows.length = 70 := by
  decide +kernel

theorem cap41_fine_metadata_and_uniqueness :
    cap41FineRows.all (fun r =>
      r.chapter == cap41Chapter &&
      r.version == cap41Edition &&
      r.ordinal == 1) = true ∧
    (cap41FineRows.map Occurrence.source).Nodup ∧
    (cap41FineRows.map fun r => (r.source, r.ordinal)).Nodup ∧
    (cap41FineRows.map fun r => sourcePrefix r.source).eraseDups.length = 57 := by
  decide +kernel

theorem cap41_batch_disjoint_and_section_split :
    cap41Batch030Rows.length + cap41Batch031Rows.length = 70 ∧
    (cap41Batch030Rows.all fun r => !(cap41Batch031Rows.map Occurrence.source).elem r.source) = true ∧
    (cap41Batch030Rows.filter fun r => hasFlag "rulemaking" r).length = 2 ∧
    (cap41Batch031Rows.filter fun r => hasFlag "rulemaking" r).length = 0 ∧
    (cap41FineRows.filter fun r => startsWithPrefix "s95" r.source).length = 20 ∧
    (cap41FineRows.filter fun r => startsWithPrefix "s64" r.source).length = 18 := by
  decide +kernel

/-! ## 3. Schedule 8 scale agreement · 第 221 章附表 8 款額核對 -/

theorem cap41_row_in_source_block (r : Occurrence) (hr : r ∈ cap41FineRows) :
    r ∈ batch030.rows ∨ r ∈ batch031.rows := by
  rw [cap41FineRows, List.mem_append] at hr
  rcases hr with h30 | h31
  · exact Or.inl (List.mem_filter.mp h30).1
  · exact Or.inr (List.mem_filter.mp h31).1

theorem cap41_schedule8_sound (r : Occurrence) (hr : r ∈ cap41FineRows) :
    0 < r.ordinal ∧ Fines.amount r.level = some r.hkd := by
  rcases cap41_row_in_source_block r hr with h30 | h31
  · exact Fines.Block.sound batch030 r h30
  · exact Fines.Block.sound batch031 r h31

def countLevel (lvl : Nat) : Nat :=
  (cap41FineRows.filter fun r => r.level == lvl).length

theorem cap41_level_distribution :
    [1, 2, 3, 4, 5, 6].map countLevel = [0, 0, 1, 19, 19, 31] ∧
    ([1, 2, 3, 4, 5, 6].map countLevel).sum = 70 := by
  decide +kernel

theorem cap41_levels_and_hkd_bounded :
    ∀ r ∈ cap41FineRows, 3 ≤ r.level ∧ r.level ≤ 6 ∧ 10000 ≤ r.hkd ∧ r.hkd ≤ 100000 := by
  have hall : cap41FineRows.all (fun r =>
      decide (3 ≤ r.level ∧ r.level ≤ 6 ∧ 10000 ≤ r.hkd ∧ r.hkd ≤ 100000)) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

theorem cap41_single_level3_witness :
    ∀ r ∈ cap41FineRows,
      (r.level = 3 ↔ r.source = "s72_5") ∧
      (r.source = "s72_5" →
        r.hkd = 10000 ∧ r.cue = .liability ∧ r.flags = "continuing") := by
  have hall : cap41FineRows.all (fun r =>
      decide ((r.level = 3 ↔ r.source = "s72_5") ∧
        (r.source = "s72_5" →
          r.hkd = 10000 ∧ r.cue = .liability ∧ r.flags = "continuing"))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

/-! ## 4. Cue partition and `_a` / `_b` paragraph correspondence · 語境標記劃分與 `(a)` / `(b)` 段對應 -/

def countCue (c : Cue) : Nat :=
  (cap41FineRows.filter fun r => r.cue == c).length

def countCueLevel (c : Cue) (lvl : Nat) : Nat :=
  (cap41FineRows.filter fun r => r.cue == c && r.level == lvl).length

theorem cap41_cue_partition :
    [.liability, .context, .prescription].map countCue = [28, 42, 0] ∧
    ([.liability, .context, .prescription].map countCue).sum = 70 := by
  decide +kernel

theorem cap41_cue_level_matrix :
    [3, 4, 5, 6].map (countCueLevel .liability) = [1, 11, 11, 5] ∧
    [3, 4, 5, 6].map (countCueLevel .context) = [0, 8, 8, 26] ∧
    [3, 4, 5, 6].map (countCueLevel .prescription) = [0, 0, 0, 0] := by
  decide +kernel

theorem cap41_context_iff_ends_with_a_or_b :
    ∀ r ∈ cap41FineRows,
      r.cue = .context ↔ (endsWithA r.source = true ∨ endsWithB r.source = true) := by
  have hall : cap41FineRows.all (fun r =>
      decide (r.cue = .context ↔ (endsWithA r.source = true ∨ endsWithB r.source = true))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

theorem cap41_context_suffix_split :
    (cap41FineRows.filter fun r => endsWithA r.source).length = 8 ∧
    (cap41FineRows.filter fun r => endsWithB r.source).length = 34 ∧
    (∀ r ∈ cap41FineRows,
      (endsWithA r.source = true →
        r.cue = .context ∧ r.level = 4 ∧ r.hkd = 25000 ∧
        hasFlag "continuing" r = true ∧ hasFlag "custody" r = false ∧ hasFlag "mode" r = false) ∧
      (endsWithB r.source = true →
        r.cue = .context ∧ (r.level = 5 ∨ r.level = 6) ∧ hasFlag "mode" r = true)) := by
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  have hall : cap41FineRows.all (fun r =>
      decide ((endsWithA r.source = true →
        r.cue = .context ∧ r.level = 4 ∧ r.hkd = 25000 ∧
        hasFlag "continuing" r = true ∧ hasFlag "custody" r = false ∧ hasFlag "mode" r = false) ∧
      (endsWithB r.source = true →
        r.cue = .context ∧ (r.level = 5 ∨ r.level = 6) ∧ hasFlag "mode" r = true))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

theorem cap41_no_prescription_cues :
    ∀ r ∈ cap41FineRows, r.cue ≠ .prescription := by
  have hall : cap41FineRows.all (fun r => r.cue != .prescription) = true := by
    decide +kernel
  intro r hr
  exact bne_iff_ne.mp (List.all_eq_true.mp hall r hr)

/-! ## 5. Section-flag tokens, combos and structural implications · 條文標記詞彙與組合劃分 -/

def cap41FlagTokens : List String :=
  ["continuing", "custody", "mode", "qualification", "rulemaking"]

def cap41FlagCombos : List String := [
  "-",
  "continuing",
  "continuing,custody",
  "continuing,custody,mode",
  "continuing,custody,mode,qualification",
  "continuing,mode,qualification",
  "continuing,qualification",
  "custody",
  "custody,mode",
  "custody,mode,qualification",
  "custody,mode,rulemaking",
  "qualification"]

def countFlagToken (tok : String) : Nat :=
  (cap41FineRows.filter fun r => hasFlag tok r).length

def countFlagCombo (combo : String) : Nat :=
  (cap41FineRows.filter fun r => r.flags == combo).length

theorem cap41_flag_token_dictionary_complete :
    cap41FlagTokens.Nodup ∧
    countFlagToken "repeat" = 0 ∧
    (∀ r ∈ cap41FineRows, ∀ t ∈ flagTokens r.flags, t ∈ cap41FlagTokens) := by
  refine ⟨by decide, by decide +kernel, ?_⟩
  have hall : cap41FineRows.all (fun r =>
      (flagTokens r.flags).all fun t => cap41FlagTokens.elem t) = true := by
    decide +kernel
  intro r hr t ht
  exact List.elem_iff.mp (List.all_eq_true.mp (List.all_eq_true.mp hall r hr) t ht)

theorem cap41_flag_token_counts :
    cap41FlagTokens.map countFlagToken = [23, 45, 35, 38, 2] ∧
    countFlagCombo "-" = 2 := by
  decide +kernel

theorem cap41_flag_combo_partition :
    cap41FlagCombos.Nodup ∧
    cap41FlagCombos.map countFlagCombo = [2, 7, 1, 4, 3, 1, 7, 10, 6, 19, 2, 8] ∧
    (cap41FlagCombos.map countFlagCombo).sum = 70 ∧
    (∀ r ∈ cap41FineRows, r.flags ∈ cap41FlagCombos) := by
  refine ⟨by decide, by decide +kernel, by decide +kernel, ?_⟩
  have hall : cap41FineRows.all (fun r => cap41FlagCombos.elem r.flags) = true := by
    decide +kernel
  intro r hr
  exact List.elem_iff.mp (List.all_eq_true.mp hall r hr)

theorem cap41_flag_structural_implications :
    ∀ r ∈ cap41FineRows,
      (hasFlag "mode" r = true ∧ hasFlag "custody" r = false ↔ r.source = "s95ZJ_5_b") ∧
      (hasFlag "mode" r = true ∧ r.cue = .liability ↔ r.source = "s64I_2") ∧
      (hasFlag "rulemaking" r = true ↔ r.source = "s128_7_b" ∨ r.source = "s129A_3_b") ∧
      (hasFlag "rulemaking" r = true →
        r.cue = .context ∧ r.level = 6 ∧
        hasFlag "custody" r = true ∧ hasFlag "mode" r = true ∧ hasFlag "continuing" r = false) ∧
      (r.flags = "-" ↔ r.source = "s25_5" ∨ r.source = "s64R_6") ∧
      (r.flags = "-" → r.cue = .liability ∧ (r.level = 4 ∨ r.level = 5)) ∧
      (r.cue = .liability → hasFlag "rulemaking" r = false) := by
  have hall : cap41FineRows.all (fun r =>
      decide ((hasFlag "mode" r = true ∧ hasFlag "custody" r = false ↔ r.source = "s95ZJ_5_b") ∧
        (hasFlag "mode" r = true ∧ r.cue = .liability ↔ r.source = "s64I_2") ∧
        (hasFlag "rulemaking" r = true ↔ r.source = "s128_7_b" ∨ r.source = "s129A_3_b") ∧
        (hasFlag "rulemaking" r = true →
          r.cue = .context ∧ r.level = 6 ∧
          hasFlag "custody" r = true ∧ hasFlag "mode" r = true ∧ hasFlag "continuing" r = false) ∧
        (r.flags = "-" ↔ r.source = "s25_5" ∨ r.source = "s64R_6") ∧
        (r.flags = "-" → r.cue = .liability ∧ (r.level = 4 ∨ r.level = 5)) ∧
        (r.cue = .liability → hasFlag "rulemaking" r = false))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

/-! ## 6. Sound and complete lookup · 檢索健全性與完備性 -/

def findBySource (src : String) : Option Occurrence :=
  cap41FineRows.find? (fun r => r.source == src)

def findBySourceAndOrdinal (src : String) (ord : Nat) : Option Occurrence :=
  cap41FineRows.find? (fun r => r.source == src && r.ordinal == ord)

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
    r ∈ cap41FineRows ∧ r.source = src := by
  have hm := List.mem_of_find?_eq_some h
  have hp := List.find?_some h
  exact ⟨hm, eq_of_beq hp⟩

theorem findBySource_complete (r : Occurrence) (hr : r ∈ cap41FineRows) :
    findBySource r.source = some r :=
  find?_eq_some_of_mem_nodup cap41_fine_metadata_and_uniqueness.2.1 hr

theorem findBySource_none_iff (src : String) :
    findBySource src = none ↔ ∀ r ∈ cap41FineRows, r.source ≠ src := by
  unfold findBySource
  rw [List.find?_eq_none]
  constructor
  · intro h r hr heq
    exact h r hr (beq_iff_eq.mpr heq)
  · intro h r hr hp
    exact h r hr (eq_of_beq hp)

theorem findBySourceAndOrdinal_sound (src : String) (ord : Nat) (r : Occurrence)
    (h : findBySourceAndOrdinal src ord = some r) :
    r ∈ cap41FineRows ∧ r.source = src ∧ r.ordinal = ord := by
  have hm := List.mem_of_find?_eq_some h
  have hp := List.find?_some h
  simp only [Bool.and_eq_true, beq_iff_eq] at hp
  exact ⟨hm, hp.1, hp.2⟩

theorem findBySourceAndOrdinal_complete (r : Occurrence) (hr : r ∈ cap41FineRows) :
    findBySourceAndOrdinal r.source r.ordinal = some r := by
  have heq : (fun y : Occurrence => y.source == r.source && y.ordinal == r.ordinal) =
      (fun y : Occurrence => (y.source, y.ordinal) == (r.source, r.ordinal)) := by
    funext y
    apply Bool.eq_iff_iff.mpr
    simp only [Bool.and_eq_true, beq_iff_eq, Prod.mk.injEq]
  unfold findBySourceAndOrdinal
  rw [heq]
  exact find?_eq_some_of_mem_nodup cap41_fine_metadata_and_uniqueness.2.2.1 hr

/-! ## 7. Cross-ledger alignment with `HKLaw.AppointmentsData` · 與委任權力快照跨帳冊核對 -/

def cap41Appointments : List Appointments.Row :=
  Appointments.Snapshot.rows.filter (fun r => r.loc.chapter == cap41Chapter)

theorem cap41_appointments_exact :
    cap41Appointments =
      [Appointments.Snapshot.cap41_s5E_1,
       Appointments.Snapshot.cap41_s41B_6,
       Appointments.Snapshot.cap41_s64ZZF_6,
       Appointments.Snapshot.cap41_s95ZZE_6] ∧
    cap41Appointments.length = 4 ∧
    (cap41Appointments.map fun r => r.loc.printed).Nodup := by
  decide +kernel

theorem cap41_appointments_fields_and_mandates :
    Appointments.Snapshot.cap41_s5E_1.loc = ⟨"41", "2026-11-16", "s5E_1", 408, 407⟩ ∧
    Appointments.Snapshot.cap41_s5E_1.en = .must ∧
    Appointments.Snapshot.cap41_s5E_1.tc = .xu ∧
    Appointments.Snapshot.cap41_s5E_1.objectEN = .auditor ∧
    Appointments.Snapshot.cap41_s5E_1.objectTC = .auditor ∧
    Appointments.Snapshot.cap41_s5E_1.hintEN = .fsApproval ∧
    Appointments.Snapshot.cap41_s5E_1.hintTC = .fsApproval ∧
    Appointments.Snapshot.cap41_s5E_1.hintEN.required = some ⟨.approval, "Financial Secretary", false⟩ ∧
    Appointments.Snapshot.cap41_s5E_1.mandate = some .duty ∧
    Appointments.Snapshot.cap41_s41B_6.loc = ⟨"41", "2026-11-16", "s41B_6", 1802, 1801⟩ ∧
    Appointments.Snapshot.cap41_s41B_6.en = .may ∧
    Appointments.Snapshot.cap41_s41B_6.tc = .ke ∧
    Appointments.Snapshot.cap41_s41B_6.objectEN = .person ∧
    Appointments.Snapshot.cap41_s41B_6.objectTC = .person ∧
    Appointments.Snapshot.cap41_s41B_6.hintEN = .unmarked ∧
    Appointments.Snapshot.cap41_s41B_6.hintTC = .unmarked ∧
    Appointments.Snapshot.cap41_s41B_6.mandate = some .authority ∧
    Appointments.Snapshot.cap41_s64ZZF_6.loc = ⟨"41", "2026-11-16", "s64ZZF_6", 3034, 3034⟩ ∧
    Appointments.Snapshot.cap41_s64ZZF_6.en = .may ∧
    Appointments.Snapshot.cap41_s64ZZF_6.tc = .ke ∧
    Appointments.Snapshot.cap41_s64ZZF_6.objectEN = .person ∧
    Appointments.Snapshot.cap41_s64ZZF_6.objectTC = .person ∧
    Appointments.Snapshot.cap41_s64ZZF_6.hintEN = .unmarked ∧
    Appointments.Snapshot.cap41_s64ZZF_6.hintTC = .unmarked ∧
    Appointments.Snapshot.cap41_s64ZZF_6.mandate = some .authority ∧
    Appointments.Snapshot.cap41_s95ZZE_6.loc = ⟨"41", "2026-11-16", "s95ZZE_6", 4564, 4564⟩ ∧
    Appointments.Snapshot.cap41_s95ZZE_6.en = .may ∧
    Appointments.Snapshot.cap41_s95ZZE_6.tc = .ke ∧
    Appointments.Snapshot.cap41_s95ZZE_6.objectEN = .person ∧
    Appointments.Snapshot.cap41_s95ZZE_6.objectTC = .person ∧
    Appointments.Snapshot.cap41_s95ZZE_6.hintEN = .unmarked ∧
    Appointments.Snapshot.cap41_s95ZZE_6.hintTC = .unmarked ∧
    Appointments.Snapshot.cap41_s95ZZE_6.mandate = some .authority := by
  decide +kernel

theorem cap41_appointments_actor_and_modal_split :
    cap41Appointments.all (fun a =>
      a.actorEN == "Authority" &&
      a.actorTC == "保監局" &&
      a.maxYearsEN.isNone &&
      a.maxYearsTC.isNone &&
      a.loc.tcPosition ≤ a.loc.enPosition &&
      a.mandate.isSome) = true ∧
    (cap41Appointments.filter fun a => a.mandate == some .duty).length = 1 ∧
    (cap41Appointments.filter fun a => a.mandate == some .authority).length = 3 := by
  decide +kernel

theorem cap41_cross_ledger_edition_consistent :
    ∀ a ∈ cap41Appointments, ∀ f ∈ cap41FineRows,
      a.loc.chapter = f.chapter ∧ a.loc.version = f.version := by
  have ha : cap41Appointments.all (fun a =>
      a.loc.chapter == cap41Chapter && a.loc.version == cap41Edition) = true := by
    decide +kernel
  have hf := cap41_fine_metadata_and_uniqueness.1
  intro a haMem f hfMem
  have haOk := List.all_eq_true.mp ha a haMem
  have hfOk := List.all_eq_true.mp hf f hfMem
  simp only [Bool.and_eq_true, beq_iff_eq] at haOk hfOk
  exact ⟨haOk.1.trans hfOk.1.1.symm, haOk.2.trans hfOk.1.2.symm⟩

theorem cap41_cross_ledger_sections_disjoint :
    ∀ a ∈ cap41Appointments, ∀ f ∈ cap41FineRows,
      a.loc.printed ≠ f.source ∧
      sourcePrefix a.loc.printed ≠ sourcePrefix f.source := by
  have hall : cap41Appointments.all (fun a =>
      cap41FineRows.all (fun f =>
        decide (a.loc.printed ≠ f.source ∧
          sourcePrefix a.loc.printed ≠ sourcePrefix f.source))) = true := by
    decide +kernel
  intro a haMem f hfMem
  exact of_decide_eq_true (List.all_eq_true.mp (List.all_eq_true.mp hall a haMem) f hfMem)

end HKLaw.Cap41FinesLedger
