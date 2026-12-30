import HKLaw.AppointmentsData
import HKLaw.FineData

/-!
# Cap. 123 cross-ledger summary: fines and personal appointments · 第 123 章罰款級數與個人委任跨帳冊核對

Cross-checks the *Buildings Ordinance* (`Cap. 123`, `2026-03-01` bilingual
editions, release `a06088fd2679d2bf48262ac6`) across two snapshot ledgers
without duplicating any row literal:

* `HKLaw.Fines.Snapshot` (`batch003`, `27` matched Schedule 8 mentions across
  `27` unique printed locations; `batch002` and `batch004` contain `0`
  principal Cap. 123 rows).
* `HKLaw.Appointments.Snapshot` (`2` paired personal-appointment rows:
  `cap123_s5_2A` and `cap123_s11_3A`).

Scope: principal ordinance `chapter == "123"` only, excluding subsidiary
legislation `123A`–`123Q`. In `batch003`, `10` additional rows belong to
subsidiary chapters (`123C`: 4, `123F`: 2, `123J`: 2, `123K`: 1, `123N`: 1)
and are excluded from `cap123FineRows`. `data/appointments_20261207.tsv`
contains no `123A`–`123Q` rows, and `results/fines.json` lists `0` withheld
locations for principal Cap. `123` (or `123A`–`123Q`).

No verbatim Cap. 123 statutory text is reproduced here. Official bilingual
texts (Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK; source
rights remain with the HKSAR Government and relevant organisations):
* Cap. 123: https://www.elegislation.gov.hk/hk/cap123!en · https://www.elegislation.gov.hk/hk/cap123!zh-Hant-HK
* Cap. 221 Schedule 8: https://www.elegislation.gov.hk/hk/cap221/sch8!en · https://www.elegislation.gov.hk/hk/cap221/sch8!zh-Hant-HK

Caveat: these theorems verify only the extracted snapshot rows, their Schedule 8
lookup amounts, lexical cues, section-wide flag tokens, and cross-ledger key
alignment. They do not establish offence elements, guilt, defences,
commencement, or sentencing discretion.
-/

namespace HKLaw.Cap123FinesLedger

open HKLaw.Fines
open HKLaw.Fines.Snapshot
open HKLaw.Appointments

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

def cap123Release : String := "a06088fd2679d2bf48262ac6"
def cap123Chapter : String := "123"
def cap123Edition : String := "2026-03-01"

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
  else ((splitCommaChars flags.toList).filter fun p => !p.isEmpty).map String.ofList

def hasFlag (token : String) (r : Occurrence) : Bool :=
  (flagTokens r.flags).elem token

def endsWithChars (suffix cs : List Char) : Bool :=
  cs.reverse.take suffix.length == suffix.reverse

def endsWithA (s : String) : Bool :=
  endsWithChars ['_', 'a'] s.toList

def endsWithI (s : String) : Bool :=
  endsWithChars ['_', 'i'] s.toList

def isPrefixChars (pre cs : List Char) : Bool :=
  cs.take pre.length == pre

def sourcePrefix (s : String) : List Char :=
  s.toList.takeWhile (fun c => c != '_')

def sourcePrefixString (s : String) : String :=
  String.ofList (sourcePrefix s)

/-! ## 2. Derivation from `HKLaw.FineData` · 由罰款快照導出 -/

def cap123FineRows : List Occurrence :=
  batch003.rows.filter (fun r => r.chapter == cap123Chapter)

def cap123SubsidiaryRowsInBatch003 : List Occurrence :=
  batch003.rows.filter (fun r =>
    isPrefixChars ['1', '2', '3'] r.chapter.toList && r.chapter != cap123Chapter)

theorem cap123_block_counts :
    (batch002.rows.filter (fun r => r.chapter == cap123Chapter)).length = 0 ∧
    cap123FineRows.length = 27 ∧
    cap123SubsidiaryRowsInBatch003.length = 10 ∧
    (batch004.rows.filter (fun r => r.chapter == cap123Chapter)).length = 0 := by
  decide +kernel

theorem cap123_fine_metadata_and_uniqueness :
    cap123FineRows.all (fun r =>
      r.chapter == cap123Chapter &&
      r.version == cap123Edition &&
      r.ordinal == 1) = true ∧
    (cap123FineRows.map Occurrence.source).Nodup ∧
    (cap123FineRows.map fun r => (r.source, r.ordinal)).Nodup := by
  decide +kernel

def cap123SectionPrefixes : List String := ["s38", "s40", "s53B"]

def countSectionPrefix (pre : String) : Nat :=
  (cap123FineRows.filter fun r => sourcePrefixString r.source == pre).length

theorem cap123_section_prefix_partition :
    cap123SectionPrefixes.Nodup ∧
    cap123SectionPrefixes.map countSectionPrefix = [1, 25, 1] ∧
    (cap123SectionPrefixes.map countSectionPrefix).sum = 27 ∧
    (∀ r ∈ cap123FineRows, sourcePrefixString r.source ∈ cap123SectionPrefixes) := by
  refine ⟨by decide, by decide +kernel, by decide +kernel, ?_⟩
  have hall : cap123FineRows.all (fun r =>
      cap123SectionPrefixes.elem (sourcePrefixString r.source)) = true := by
    decide +kernel
  intro r hr
  exact List.elem_iff.mp (List.all_eq_true.mp hall r hr)

/-! ## 3. Schedule 8 scale agreement · 第 221 章附表 8 款額核對 -/

theorem cap123_row_in_source_block (r : Occurrence) (hr : r ∈ cap123FineRows) :
    r ∈ batch003.rows :=
  (List.mem_filter.mp hr).1

theorem cap123_schedule8_sound (r : Occurrence) (hr : r ∈ cap123FineRows) :
    0 < r.ordinal ∧ Fines.amount r.level = some r.hkd :=
  Fines.Block.sound batch003 r (cap123_row_in_source_block r hr)

def countLevel (lvl : Nat) : Nat :=
  (cap123FineRows.filter fun r => r.level == lvl).length

theorem cap123_level_distribution :
    [1, 2, 3, 4, 5, 6].map countLevel = [1, 1, 4, 2, 9, 10] ∧
    ([1, 2, 3, 4, 5, 6].map countLevel).sum = 27 := by
  decide +kernel

theorem cap123_all_six_levels_present :
    (∀ lvl ∈ [1, 2, 3, 4, 5, 6], 0 < countLevel lvl) ∧
    (∀ r ∈ cap123FineRows, 1 ≤ r.level ∧ r.level ≤ 6 ∧ 2000 ≤ r.hkd ∧ r.hkd ≤ 100000) := by
  constructor
  · have hpos : ([1, 2, 3, 4, 5, 6].all fun lvl => decide (0 < countLevel lvl)) = true := by
      decide +kernel
    intro lvl hlvl
    exact of_decide_eq_true (List.all_eq_true.mp hpos lvl hlvl)
  · have hall : cap123FineRows.all (fun r =>
        decide (1 ≤ r.level ∧ r.level ≤ 6 ∧ 2000 ≤ r.hkd ∧ r.hkd ≤ 100000)) = true := by
      decide +kernel
    intro r hr
    exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

theorem cap123_extreme_level_witnesses :
    ∀ r ∈ cap123FineRows,
      (r.level = 1 ↔ r.source = "s40_1C") ∧
      (r.source = "s40_1C" →
        r.hkd = 2000 ∧ r.cue = .liability ∧ r.flags = "continuing,custody,qualification") ∧
      (r.level = 2 ↔ r.source = "s40_1A") ∧
      (r.source = "s40_1A" →
        r.hkd = 5000 ∧ r.cue = .liability ∧ r.flags = "continuing,custody,qualification") := by
  have hall : cap123FineRows.all (fun r =>
      decide ((r.level = 1 ↔ r.source = "s40_1C") ∧
        (r.source = "s40_1C" →
          r.hkd = 2000 ∧ r.cue = .liability ∧ r.flags = "continuing,custody,qualification") ∧
        (r.level = 2 ↔ r.source = "s40_1A") ∧
        (r.source = "s40_1A" →
          r.hkd = 5000 ∧ r.cue = .liability ∧ r.flags = "continuing,custody,qualification"))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

/-! ## 4. Cue partition and paragraph-suffix correspondence · 語境標記劃分與段尾對應 -/

def countCue (c : Cue) : Nat :=
  (cap123FineRows.filter fun r => r.cue == c).length

def countCueLevel (c : Cue) (lvl : Nat) : Nat :=
  (cap123FineRows.filter fun r => r.cue == c && r.level == lvl).length

theorem cap123_cue_partition :
    [.liability, .context, .prescription].map countCue = [15, 12, 0] ∧
    ([.liability, .context, .prescription].map countCue).sum = 27 := by
  decide +kernel

theorem cap123_cue_level_matrix :
    [1, 2, 3, 4, 5, 6].map (countCueLevel .liability) = [1, 1, 4, 1, 6, 2] ∧
    [1, 2, 3, 4, 5, 6].map (countCueLevel .context) = [0, 0, 0, 1, 3, 8] ∧
    [1, 2, 3, 4, 5, 6].map (countCueLevel .prescription) = [0, 0, 0, 0, 0, 0] := by
  decide +kernel

theorem cap123_context_iff_ends_with_a_or_i :
    ∀ r ∈ cap123FineRows,
      r.cue = .context ↔ (endsWithA r.source = true ∨ endsWithI r.source = true) := by
  have hall : cap123FineRows.all (fun r =>
      decide (r.cue = .context ↔ (endsWithA r.source = true ∨ endsWithI r.source = true))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

theorem cap123_single_i_context_witness :
    ∀ r ∈ cap123FineRows,
      (endsWithI r.source = true ↔ r.source = "s40_1B_i") ∧
      (r.source = "s40_1B_i" →
        r.level = 5 ∧ r.hkd = 50000 ∧ r.cue = .context ∧
        r.flags = "continuing,custody,qualification") := by
  have hall : cap123FineRows.all (fun r =>
      decide ((endsWithI r.source = true ↔ r.source = "s40_1B_i") ∧
        (r.source = "s40_1B_i" →
          r.level = 5 ∧ r.hkd = 50000 ∧ r.cue = .context ∧
          r.flags = "continuing,custody,qualification"))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

theorem cap123_context_levels_at_least_4 :
    ∀ r ∈ cap123FineRows,
      (r.cue = .context → 4 ≤ r.level ∧ 25000 ≤ r.hkd) ∧
      (r.level ≤ 3 → r.cue = .liability) := by
  have hall : cap123FineRows.all (fun r =>
      decide ((r.cue = .context → 4 ≤ r.level ∧ 25000 ≤ r.hkd) ∧
        (r.level ≤ 3 → r.cue = .liability))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

theorem cap123_no_prescription_cues :
    ∀ r ∈ cap123FineRows, r.cue ≠ .prescription := by
  have hall : cap123FineRows.all (fun r => r.cue != .prescription) = true := by
    decide +kernel
  intro r hr
  exact bne_iff_ne.mp (List.all_eq_true.mp hall r hr)

/-! ## 5. Section-flag tokens, combos and structural implications · 條文標記詞彙與組合劃分 -/

def cap123FlagTokens : List String :=
  ["custody", "qualification", "continuing", "rulemaking"]

def cap123FlagCombos : List String := [
  "continuing,custody,qualification",
  "continuing,custody,qualification,rulemaking",
  "custody,qualification"]

def countFlagToken (tok : String) : Nat :=
  (cap123FineRows.filter fun r => hasFlag tok r).length

def countFlagCombo (combo : String) : Nat :=
  (cap123FineRows.filter fun r => r.flags == combo).length

theorem cap123_flag_token_dictionary_complete :
    cap123FlagTokens.Nodup ∧
    countFlagToken "mode" = 0 ∧
    countFlagToken "repeat" = 0 ∧
    countFlagCombo "-" = 0 ∧
    (∀ r ∈ cap123FineRows, ∀ t ∈ flagTokens r.flags, t ∈ cap123FlagTokens) := by
  refine ⟨by decide, by decide +kernel, by decide +kernel, by decide +kernel, ?_⟩
  have hall : cap123FineRows.all (fun r =>
      (flagTokens r.flags).all fun t => cap123FlagTokens.elem t) = true := by
    decide +kernel
  intro r hr t ht
  exact List.elem_iff.mp (List.all_eq_true.mp (List.all_eq_true.mp hall r hr) t ht)

theorem cap123_flag_token_counts :
    cap123FlagTokens.map countFlagToken = [27, 27, 26, 1] := by
  decide +kernel

theorem cap123_flag_combo_partition :
    cap123FlagCombos.Nodup ∧
    cap123FlagCombos.map countFlagCombo = [25, 1, 1] ∧
    (cap123FlagCombos.map countFlagCombo).sum = 27 ∧
    (∀ r ∈ cap123FineRows, r.flags ∈ cap123FlagCombos) := by
  refine ⟨by decide, by decide +kernel, by decide +kernel, ?_⟩
  have hall : cap123FineRows.all (fun r => cap123FlagCombos.elem r.flags) = true := by
    decide +kernel
  intro r hr
  exact List.elem_iff.mp (List.all_eq_true.mp hall r hr)

theorem cap123_flag_structural_implications :
    ∀ r ∈ cap123FineRows,
      (hasFlag "custody" r = true ∧ hasFlag "qualification" r = true) ∧
      (hasFlag "rulemaking" r = true ↔ r.source = "s38_4_a") ∧
      (r.source = "s38_4_a" → r.cue = .context ∧ r.level = 6 ∧ r.hkd = 100000) ∧
      (hasFlag "continuing" r = false ↔ r.source = "s53B") ∧
      (r.source = "s53B" → r.cue = .liability ∧ r.level = 3 ∧ r.hkd = 10000) ∧
      (r.flags = "continuing,custody,qualification" ↔ sourcePrefixString r.source = "s40") := by
  have hall : cap123FineRows.all (fun r =>
      decide ((hasFlag "custody" r = true ∧ hasFlag "qualification" r = true) ∧
        (hasFlag "rulemaking" r = true ↔ r.source = "s38_4_a") ∧
        (r.source = "s38_4_a" → r.cue = .context ∧ r.level = 6 ∧ r.hkd = 100000) ∧
        (hasFlag "continuing" r = false ↔ r.source = "s53B") ∧
        (r.source = "s53B" → r.cue = .liability ∧ r.level = 3 ∧ r.hkd = 10000) ∧
        (r.flags = "continuing,custody,qualification" ↔ sourcePrefixString r.source = "s40"))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

/-! ## 6. Sound and complete lookup · 檢索健全性與完備性 -/

def findBySource (src : String) : Option Occurrence :=
  cap123FineRows.find? (fun r => r.source == src)

def findBySourceAndOrdinal (src : String) (ord : Nat) : Option Occurrence :=
  cap123FineRows.find? (fun r => r.source == src && r.ordinal == ord)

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
    r ∈ cap123FineRows ∧ r.source = src := by
  have hm := List.mem_of_find?_eq_some h
  have hp := List.find?_some h
  exact ⟨hm, eq_of_beq hp⟩

theorem findBySource_complete (r : Occurrence) (hr : r ∈ cap123FineRows) :
    findBySource r.source = some r :=
  find?_eq_some_of_mem_nodup cap123_fine_metadata_and_uniqueness.2.1 hr

theorem findBySource_none_iff (src : String) :
    findBySource src = none ↔ ∀ r ∈ cap123FineRows, r.source ≠ src := by
  unfold findBySource
  rw [List.find?_eq_none]
  constructor
  · intro h r hr heq
    exact h r hr (beq_iff_eq.mpr heq)
  · intro h r hr hp
    exact h r hr (eq_of_beq hp)

theorem findBySourceAndOrdinal_sound (src : String) (ord : Nat) (r : Occurrence)
    (h : findBySourceAndOrdinal src ord = some r) :
    r ∈ cap123FineRows ∧ r.source = src ∧ r.ordinal = ord := by
  have hm := List.mem_of_find?_eq_some h
  have hp := List.find?_some h
  simp only [Bool.and_eq_true, beq_iff_eq] at hp
  exact ⟨hm, hp.1, hp.2⟩

theorem findBySourceAndOrdinal_complete (r : Occurrence) (hr : r ∈ cap123FineRows) :
    findBySourceAndOrdinal r.source r.ordinal = some r := by
  have heq : (fun y : Occurrence => y.source == r.source && y.ordinal == r.ordinal) =
      (fun y : Occurrence => (y.source, y.ordinal) == (r.source, r.ordinal)) := by
    funext y
    apply Bool.eq_iff_iff.mpr
    simp only [Bool.and_eq_true, beq_iff_eq, Prod.mk.injEq]
  unfold findBySourceAndOrdinal
  rw [heq]
  exact find?_eq_some_of_mem_nodup cap123_fine_metadata_and_uniqueness.2.2 hr

/-! ## 7. Cross-ledger alignment with `HKLaw.AppointmentsData` · 與委任權力快照跨帳冊核對 -/

def cap123Appointments : List Appointments.Row :=
  Appointments.Snapshot.rows.filter (fun r => r.loc.chapter == cap123Chapter)

theorem cap123_appointments_exact :
    cap123Appointments =
      [Appointments.Snapshot.cap123_s5_2A, Appointments.Snapshot.cap123_s11_3A] ∧
    cap123Appointments.length = 2 ∧
    (cap123Appointments.map fun r => r.loc.printed).Nodup := by
  decide +kernel

theorem cap123_appointments_fields_and_mandates :
    Appointments.Snapshot.cap123_s5_2A.loc = ⟨"123", "2026-03-01", "s5_2A", 315, 314⟩ ∧
    Appointments.Snapshot.cap123_s5_2A.actorEN = "chairman of a disciplinary board" ∧
    Appointments.Snapshot.cap123_s5_2A.actorTC = "紀律委員會主席" ∧
    Appointments.Snapshot.cap123_s5_2A.en = .shall ∧
    Appointments.Snapshot.cap123_s5_2A.tc = .xu ∧
    Appointments.Snapshot.cap123_s5_2A.objectEN = .legalAdviser ∧
    Appointments.Snapshot.cap123_s5_2A.objectTC = .legalAdviser ∧
    Appointments.Snapshot.cap123_s5_2A.hintEN = .unmarked ∧
    Appointments.Snapshot.cap123_s5_2A.hintTC = .unmarked ∧
    Appointments.Snapshot.cap123_s5_2A.maxYearsEN = none ∧
    Appointments.Snapshot.cap123_s5_2A.maxYearsTC = none ∧
    Appointments.Snapshot.cap123_s5_2A.mandate = some .duty ∧
    Appointments.Snapshot.cap123_s11_3A.loc = ⟨"123", "2026-03-01", "s11_3A", 561, 560⟩ ∧
    Appointments.Snapshot.cap123_s11_3A.actorEN = "chairman of a disciplinary board" ∧
    Appointments.Snapshot.cap123_s11_3A.actorTC = "紀律委員會主席" ∧
    Appointments.Snapshot.cap123_s11_3A.en = .shall ∧
    Appointments.Snapshot.cap123_s11_3A.tc = .xu ∧
    Appointments.Snapshot.cap123_s11_3A.objectEN = .legalAdviser ∧
    Appointments.Snapshot.cap123_s11_3A.objectTC = .legalAdviser ∧
    Appointments.Snapshot.cap123_s11_3A.hintEN = .unmarked ∧
    Appointments.Snapshot.cap123_s11_3A.hintTC = .unmarked ∧
    Appointments.Snapshot.cap123_s11_3A.maxYearsEN = none ∧
    Appointments.Snapshot.cap123_s11_3A.maxYearsTC = none ∧
    Appointments.Snapshot.cap123_s11_3A.mandate = some .duty := by
  decide +kernel

theorem cap123_appointments_symmetric_profile :
    let a := Appointments.Snapshot.cap123_s5_2A
    let b := Appointments.Snapshot.cap123_s11_3A
    a.loc.version = b.loc.version ∧
    a.actorEN = b.actorEN ∧
    a.actorTC = b.actorTC ∧
    a.en = b.en ∧
    a.tc = b.tc ∧
    a.objectEN = b.objectEN ∧
    a.objectTC = b.objectTC ∧
    a.hintEN = b.hintEN ∧
    a.hintTC = b.hintTC ∧
    a.maxYearsEN = b.maxYearsEN ∧
    a.maxYearsTC = b.maxYearsTC ∧
    a.mandate = b.mandate ∧
    a.loc.enPosition = a.loc.tcPosition + 1 ∧
    b.loc.enPosition = b.loc.tcPosition + 1 ∧
    a.loc.enPosition < b.loc.enPosition := by
  decide +kernel

theorem cap123_cross_ledger_edition_consistent :
    ∀ a ∈ cap123Appointments, ∀ f ∈ cap123FineRows,
      a.loc.chapter = f.chapter ∧ a.loc.version = f.version := by
  have ha : cap123Appointments.all (fun a =>
      a.loc.chapter == cap123Chapter && a.loc.version == cap123Edition) = true := by
    decide +kernel
  have hf := cap123_fine_metadata_and_uniqueness.1
  intro a haMem f hfMem
  have haOk := List.all_eq_true.mp ha a haMem
  have hfOk := List.all_eq_true.mp hf f hfMem
  simp only [Bool.and_eq_true, beq_iff_eq] at haOk hfOk
  exact ⟨haOk.1.trans hfOk.1.1.symm, haOk.2.trans hfOk.1.2.symm⟩

theorem cap123_cross_ledger_sections_disjoint :
    ∀ a ∈ cap123Appointments, ∀ f ∈ cap123FineRows,
      a.loc.printed ≠ f.source ∧
      sourcePrefixString a.loc.printed ≠ sourcePrefixString f.source := by
  have hall : cap123Appointments.all (fun a =>
      cap123FineRows.all (fun f =>
        decide (a.loc.printed ≠ f.source ∧
          sourcePrefixString a.loc.printed ≠ sourcePrefixString f.source))) = true := by
    decide +kernel
  intro a haMem f hfMem
  exact of_decide_eq_true (List.all_eq_true.mp (List.all_eq_true.mp hall a haMem) f hfMem)

end HKLaw.Cap123FinesLedger
