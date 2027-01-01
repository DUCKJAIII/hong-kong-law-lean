import HKLaw.AppointmentsData
import HKLaw.FineData

/-!
# Cap. 615 cross-ledger summary: fines and personal appointments · 第 615 章罰款級數與個人委任跨帳冊核對

Cross-checks the *Anti-Money Laundering and Counter-Terrorist Financing
Ordinance* (`Cap. 615`, `2026-09-24` bilingual editions, release
`a06088fd2679d2bf48262ac6`) across two snapshot ledgers without duplicating
any row literal:

* `HKLaw.Fines.Snapshot` (`batch064` and `batch065`, `73` matched Schedule 8
  mentions across `73` unique printed locations; `batch063` and `batch066`
  contain `0` Cap. 615 rows).
* `HKLaw.Appointments.Snapshot` (`2` paired personal-appointment rows:
  `cap615_s46` and `cap615_s53ZE`).

Also checks that the single Cap. 615 location withheld in `results/fines.json`
(`s53ZVK_3`, where the snapshot extraction recorded `en: []` and `tc: [5]`) is
absent from the paired fine ledger.

No verbatim Cap. 615 statutory text is reproduced here. Official bilingual
texts (Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK; source
rights remain with the HKSAR Government and relevant organisations):
* Cap. 615: https://www.elegislation.gov.hk/hk/cap615!en · https://www.elegislation.gov.hk/hk/cap615!zh-Hant-HK
* Cap. 221 Schedule 8: https://www.elegislation.gov.hk/hk/cap221/sch8!en · https://www.elegislation.gov.hk/hk/cap221/sch8!zh-Hant-HK

Caveat: these theorems verify only the extracted snapshot rows, their Schedule 8
lookup amounts, lexical cues, section-wide flag tokens, and cross-ledger key
alignment. They do not establish offence elements, guilt, defences,
commencement, or sentencing discretion.
-/

namespace HKLaw.Cap615FinesLedger

open HKLaw.Fines
open HKLaw.Fines.Snapshot
open HKLaw.Appointments

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

def cap615Release : String := "a06088fd2679d2bf48262ac6"
def cap615Chapter : String := "615"
def cap615Edition : String := "2026-09-24"

/-- The sole Cap. 615 location listed in `results/fines.json` under `withheld`
(`en: []`, `tc: [5]`). -/
def withheldFineSource : String := "s53ZVK_3"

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
  if flags == "-" then []
  else (splitCommaChars flags.toList).map String.ofList

def hasFlag (token : String) (r : Occurrence) : Bool :=
  (flagTokens r.flags).elem token

def endsWithChars (suffix cs : List Char) : Bool :=
  cs.reverse.take suffix.length == suffix.reverse

def endsWithB (s : String) : Bool :=
  endsWithChars ['_', 'b'] s.toList

def isPrefixChars (pre cs : List Char) : Bool :=
  cs.take pre.length == pre

def startsWithS53 (s : String) : Bool :=
  isPrefixChars ['s', '5', '3'] s.toList

def sourcePrefix (s : String) : List Char :=
  s.toList.takeWhile (fun c => c != '_')

/-! ## 2. Derivation from `HKLaw.FineData` · 由罰款快照導出 -/

def cap615Batch064Rows : List Occurrence :=
  batch064.rows.filter (fun r => r.chapter == cap615Chapter)

def cap615Batch065Rows : List Occurrence :=
  batch065.rows.filter (fun r => r.chapter == cap615Chapter)

def cap615FineRows : List Occurrence :=
  cap615Batch064Rows ++ cap615Batch065Rows

theorem cap615_block_counts :
    (batch063.rows.filter (fun r => r.chapter == cap615Chapter)).length = 0 ∧
    cap615Batch064Rows.length = 44 ∧
    cap615Batch065Rows.length = 29 ∧
    (batch066.rows.filter (fun r => r.chapter == cap615Chapter)).length = 0 ∧
    cap615FineRows.length = 73 := by
  decide +kernel

theorem cap615_fine_metadata_and_uniqueness :
    cap615FineRows.all (fun r =>
      r.chapter == cap615Chapter &&
      r.version == cap615Edition &&
      r.ordinal == 1) = true ∧
    (cap615FineRows.map Occurrence.source).Nodup ∧
    (cap615FineRows.map fun r => (r.source, r.ordinal)).Nodup := by
  decide +kernel

theorem cap615_batch_and_section_split :
    cap615Batch064Rows.length + cap615Batch065Rows.length = 73 ∧
    (cap615Batch064Rows.all fun r => !(cap615Batch065Rows.map Occurrence.source).elem r.source) = true ∧
    (cap615FineRows.filter fun r => startsWithS53 r.source).length = 45 ∧
    (cap615FineRows.filter fun r => !startsWithS53 r.source).length = 28 := by
  decide +kernel

/-! ## 3. Schedule 8 scale agreement · 第 221 章附表 8 款額核對 -/

theorem cap615_row_in_source_block (r : Occurrence) (hr : r ∈ cap615FineRows) :
    r ∈ batch064.rows ∨ r ∈ batch065.rows := by
  rw [cap615FineRows, List.mem_append] at hr
  rcases hr with h64 | h65
  · exact Or.inl (List.mem_filter.mp h64).1
  · exact Or.inr (List.mem_filter.mp h65).1

theorem cap615_schedule8_sound (r : Occurrence) (hr : r ∈ cap615FineRows) :
    0 < r.ordinal ∧ Fines.amount r.level = some r.hkd := by
  rcases cap615_row_in_source_block r hr with h64 | h65
  · exact Fines.Block.sound batch064 r h64
  · exact Fines.Block.sound batch065 r h65

def countLevel (lvl : Nat) : Nat :=
  (cap615FineRows.filter fun r => r.level == lvl).length

theorem cap615_level_distribution :
    [1, 2, 3, 4, 5, 6].map countLevel = [0, 0, 0, 1, 37, 35] ∧
    ([1, 2, 3, 4, 5, 6].map countLevel).sum = 73 := by
  decide +kernel

theorem cap615_levels_and_hkd_bounded :
    ∀ r ∈ cap615FineRows, 4 ≤ r.level ∧ r.level ≤ 6 ∧ 25000 ≤ r.hkd ∧ r.hkd ≤ 100000 := by
  have hall : cap615FineRows.all (fun r =>
      decide (4 ≤ r.level ∧ r.level ≤ 6 ∧ 25000 ≤ r.hkd ∧ r.hkd ≤ 100000)) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

theorem cap615_single_level4_witness :
    ∀ r ∈ cap615FineRows,
      (r.level = 4 ↔ r.source = "s76E_6") ∧
      (r.source = "s76E_6" →
        r.hkd = 25000 ∧ r.cue = .liability ∧ r.flags = "qualification") := by
  have hall : cap615FineRows.all (fun r =>
      decide ((r.level = 4 ↔ r.source = "s76E_6") ∧
        (r.source = "s76E_6" →
          r.hkd = 25000 ∧ r.cue = .liability ∧ r.flags = "qualification"))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

/-! ## 4. Cue partition and `_b` paragraph correspondence · 語境標記劃分與 `(b)` 段對應 -/

def countCue (c : Cue) : Nat :=
  (cap615FineRows.filter fun r => r.cue == c).length

def countCueLevel (c : Cue) (lvl : Nat) : Nat :=
  (cap615FineRows.filter fun r => r.cue == c && r.level == lvl).length

theorem cap615_cue_partition :
    [.liability, .context, .prescription].map countCue = [40, 33, 0] ∧
    ([.liability, .context, .prescription].map countCue).sum = 73 := by
  decide +kernel

theorem cap615_cue_level_matrix :
    [4, 5, 6].map (countCueLevel .liability) = [1, 30, 9] ∧
    [4, 5, 6].map (countCueLevel .context) = [0, 7, 26] ∧
    [4, 5, 6].map (countCueLevel .prescription) = [0, 0, 0] := by
  decide +kernel

theorem cap615_context_iff_ends_with_b :
    ∀ r ∈ cap615FineRows, r.cue = .context ↔ endsWithB r.source = true := by
  have hall : cap615FineRows.all (fun r =>
      decide (r.cue = .context ↔ endsWithB r.source = true)) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

theorem cap615_no_prescription_cues :
    ∀ r ∈ cap615FineRows, r.cue ≠ .prescription := by
  have hall : cap615FineRows.all (fun r => r.cue != .prescription) = true := by
    decide +kernel
  intro r hr
  exact bne_iff_ne.mp (List.all_eq_true.mp hall r hr)

/-! ## 5. Section-flag tokens, combos and structural implications · 條文標記詞彙與組合劃分 -/

def cap615FlagTokens : List String :=
  ["custody", "qualification", "mode", "continuing", "rulemaking"]

def cap615FlagCombos : List String := [
  "-",
  "continuing,custody,mode,qualification",
  "continuing,qualification",
  "custody",
  "custody,mode",
  "custody,mode,qualification",
  "custody,mode,qualification,rulemaking",
  "custody,qualification",
  "qualification"]

def countFlagToken (tok : String) : Nat :=
  (cap615FineRows.filter fun r => hasFlag tok r).length

def countFlagCombo (combo : String) : Nat :=
  (cap615FineRows.filter fun r => r.flags == combo).length

theorem cap615_flag_token_dictionary_complete :
    cap615FlagTokens.Nodup ∧
    countFlagToken "repeat" = 0 ∧
    (∀ r ∈ cap615FineRows, ∀ t ∈ flagTokens r.flags, t ∈ cap615FlagTokens) := by
  refine ⟨by decide, by decide +kernel, ?_⟩
  have hall : cap615FineRows.all (fun r =>
      (flagTokens r.flags).all fun t => cap615FlagTokens.elem t) = true := by
    decide +kernel
  intro r hr t ht
  exact List.elem_iff.mp (List.all_eq_true.mp (List.all_eq_true.mp hall r hr) t ht)

theorem cap615_flag_token_counts :
    cap615FlagTokens.map countFlagToken = [56, 48, 34, 3, 1] ∧
    countFlagCombo "-" = 3 := by
  decide +kernel

theorem cap615_flag_combo_partition :
    cap615FlagCombos.Nodup ∧
    cap615FlagCombos.map countFlagCombo = [3, 2, 1, 10, 12, 19, 1, 12, 13] ∧
    (cap615FlagCombos.map countFlagCombo).sum = 73 ∧
    (∀ r ∈ cap615FineRows, r.flags ∈ cap615FlagCombos) := by
  refine ⟨by decide, by decide +kernel, by decide +kernel, ?_⟩
  have hall : cap615FineRows.all (fun r => cap615FlagCombos.elem r.flags) = true := by
    decide +kernel
  intro r hr
  exact List.elem_iff.mp (List.all_eq_true.mp hall r hr)

theorem cap615_flag_structural_implications :
    ∀ r ∈ cap615FineRows,
      (hasFlag "mode" r = true → hasFlag "custody" r = true) ∧
      (r.cue = .context → hasFlag "custody" r = true ∧ hasFlag "mode" r = true) ∧
      (r.flags = "-" → r.cue = .liability ∧ (r.level = 5 ∨ r.level = 6)) ∧
      (hasFlag "continuing" r = true → r.level = 6) ∧
      (hasFlag "rulemaking" r = true →
        r.source = "s53ZTL_8_b" ∧ r.cue = .context ∧ r.level = 6) ∧
      (hasFlag "mode" r = true ∧ r.cue = .liability ↔ r.source = "s53ZS_6") := by
  have hall : cap615FineRows.all (fun r =>
      decide ((hasFlag "mode" r = true → hasFlag "custody" r = true) ∧
        (r.cue = .context → hasFlag "custody" r = true ∧ hasFlag "mode" r = true) ∧
        (r.flags = "-" → r.cue = .liability ∧ (r.level = 5 ∨ r.level = 6)) ∧
        (hasFlag "continuing" r = true → r.level = 6) ∧
        (hasFlag "rulemaking" r = true →
          r.source = "s53ZTL_8_b" ∧ r.cue = .context ∧ r.level = 6) ∧
        (hasFlag "mode" r = true ∧ r.cue = .liability ↔ r.source = "s53ZS_6"))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

/-! ## 6. Sound and complete lookup & withheld entry check · 檢索健全性與未配對項目核對 -/

def findBySource (src : String) : Option Occurrence :=
  cap615FineRows.find? (fun r => r.source == src)

def findBySourceAndOrdinal (src : String) (ord : Nat) : Option Occurrence :=
  cap615FineRows.find? (fun r => r.source == src && r.ordinal == ord)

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
    r ∈ cap615FineRows ∧ r.source = src := by
  have hm := List.mem_of_find?_eq_some h
  have hp := List.find?_some h
  exact ⟨hm, eq_of_beq hp⟩

theorem findBySource_complete (r : Occurrence) (hr : r ∈ cap615FineRows) :
    findBySource r.source = some r :=
  find?_eq_some_of_mem_nodup cap615_fine_metadata_and_uniqueness.2.1 hr

theorem findBySource_none_iff (src : String) :
    findBySource src = none ↔ ∀ r ∈ cap615FineRows, r.source ≠ src := by
  unfold findBySource
  rw [List.find?_eq_none]
  constructor
  · intro h r hr heq
    exact h r hr (beq_iff_eq.mpr heq)
  · intro h r hr hp
    exact h r hr (eq_of_beq hp)

theorem findBySourceAndOrdinal_sound (src : String) (ord : Nat) (r : Occurrence)
    (h : findBySourceAndOrdinal src ord = some r) :
    r ∈ cap615FineRows ∧ r.source = src ∧ r.ordinal = ord := by
  have hm := List.mem_of_find?_eq_some h
  have hp := List.find?_some h
  simp only [Bool.and_eq_true, beq_iff_eq] at hp
  exact ⟨hm, hp.1, hp.2⟩

theorem findBySourceAndOrdinal_complete (r : Occurrence) (hr : r ∈ cap615FineRows) :
    findBySourceAndOrdinal r.source r.ordinal = some r := by
  have heq : (fun y : Occurrence => y.source == r.source && y.ordinal == r.ordinal) =
      (fun y : Occurrence => (y.source, y.ordinal) == (r.source, r.ordinal)) := by
    funext y
    apply Bool.eq_iff_iff.mpr
    simp only [Bool.and_eq_true, beq_iff_eq, Prod.mk.injEq]
  unfold findBySourceAndOrdinal
  rw [heq]
  exact find?_eq_some_of_mem_nodup cap615_fine_metadata_and_uniqueness.2.2 hr

theorem withheld_s53ZVK_3_absent :
    findBySource withheldFineSource = none ∧
    ∀ r ∈ cap615FineRows, r.source ≠ withheldFineSource := by
  have hnone : findBySource withheldFineSource = none := by decide +kernel
  exact ⟨hnone, (findBySource_none_iff withheldFineSource).mp hnone⟩

/-! ## 7. Cross-ledger alignment with `HKLaw.AppointmentsData` · 與委任權力快照跨帳冊核對 -/

def cap615Appointments : List Appointments.Row :=
  Appointments.Snapshot.rows.filter (fun r => r.loc.chapter == cap615Chapter)

theorem cap615_appointments_exact :
    cap615Appointments =
      [Appointments.Snapshot.cap615_s46, Appointments.Snapshot.cap615_s53ZE] ∧
    cap615Appointments.length = 2 := by
  decide +kernel

theorem cap615_appointments_fields_and_mandates :
    Appointments.Snapshot.cap615_s46.loc = ⟨"615", "2026-09-24", "s46", 793, 794⟩ ∧
    Appointments.Snapshot.cap615_s46.actorEN = "Commissioner" ∧
    Appointments.Snapshot.cap615_s46.actorTC = "關長" ∧
    Appointments.Snapshot.cap615_s46.en = .may ∧
    Appointments.Snapshot.cap615_s46.tc = .ke ∧
    Appointments.Snapshot.cap615_s46.objectEN = .publicOfficer ∧
    Appointments.Snapshot.cap615_s46.objectTC = .publicOfficer ∧
    Appointments.Snapshot.cap615_s46.hintEN = .unmarked ∧
    Appointments.Snapshot.cap615_s46.hintTC = .unmarked ∧
    Appointments.Snapshot.cap615_s46.maxYearsEN = none ∧
    Appointments.Snapshot.cap615_s46.maxYearsTC = none ∧
    Appointments.Snapshot.cap615_s46.mandate = some .authority ∧
    Appointments.Snapshot.cap615_s53ZE.loc = ⟨"615", "2026-09-24", "s53ZE", 1154, 1155⟩ ∧
    Appointments.Snapshot.cap615_s53ZE.actorEN = "Registrar" ∧
    Appointments.Snapshot.cap615_s53ZE.actorTC = "處長" ∧
    Appointments.Snapshot.cap615_s53ZE.en = .may ∧
    Appointments.Snapshot.cap615_s53ZE.tc = .ke ∧
    Appointments.Snapshot.cap615_s53ZE.objectEN = .publicOfficer ∧
    Appointments.Snapshot.cap615_s53ZE.objectTC = .publicOfficer ∧
    Appointments.Snapshot.cap615_s53ZE.hintEN = .unmarked ∧
    Appointments.Snapshot.cap615_s53ZE.hintTC = .unmarked ∧
    Appointments.Snapshot.cap615_s53ZE.maxYearsEN = none ∧
    Appointments.Snapshot.cap615_s53ZE.maxYearsTC = none ∧
    Appointments.Snapshot.cap615_s53ZE.mandate = some .authority := by
  decide +kernel

theorem cap615_cross_ledger_edition_consistent :
    ∀ a ∈ cap615Appointments, ∀ f ∈ cap615FineRows,
      a.loc.chapter = f.chapter ∧ a.loc.version = f.version := by
  have ha : cap615Appointments.all (fun a =>
      a.loc.chapter == cap615Chapter && a.loc.version == cap615Edition) = true := by
    decide +kernel
  have hf := cap615_fine_metadata_and_uniqueness.1
  intro a haMem f hfMem
  have haOk := List.all_eq_true.mp ha a haMem
  have hfOk := List.all_eq_true.mp hf f hfMem
  simp only [Bool.and_eq_true, beq_iff_eq] at haOk hfOk
  exact ⟨haOk.1.trans hfOk.1.1.symm, haOk.2.trans hfOk.1.2.symm⟩

theorem cap615_cross_ledger_sections_disjoint :
    ∀ a ∈ cap615Appointments, ∀ f ∈ cap615FineRows,
      a.loc.printed ≠ f.source ∧ a.loc.printed.toList ≠ sourcePrefix f.source := by
  have hall : cap615Appointments.all (fun a =>
      cap615FineRows.all (fun f =>
        decide (a.loc.printed ≠ f.source ∧ a.loc.printed.toList ≠ sourcePrefix f.source))) = true := by
    decide +kernel
  intro a haMem f hfMem
  exact of_decide_eq_true (List.all_eq_true.mp (List.all_eq_true.mp hall a haMem) f hfMem)

theorem cap615_appointments_distinct_from_withheld :
    ∀ a ∈ cap615Appointments, a.loc.printed ≠ withheldFineSource := by
  have hall : cap615Appointments.all (fun a => a.loc.printed != withheldFineSource) = true := by
    decide +kernel
  intro a haMem
  exact bne_iff_ne.mp (List.all_eq_true.mp hall a haMem)

end HKLaw.Cap615FinesLedger
