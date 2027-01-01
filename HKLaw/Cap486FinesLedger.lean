import HKLaw.AppointmentsData
import HKLaw.FineData

/-!
# Cap. 486 cross-ledger summary: fines and personal appointments · 第 486 章罰款級數與個人委任跨帳冊核對

Cross-checks the *Personal Data (Privacy) Ordinance* (`《個人資料(私隱)條例》`,
principal ordinance `Cap. 486`, `2022-10-01` bilingual editions, release
`a06088fd2679d2bf48262ac6`) across two snapshot ledgers without duplicating
any row literal:

* `HKLaw.Fines.Snapshot` (`batch039`, `26` matched Schedule 8 mentions across
  `26` unique printed locations and `19` distinct section prefixes; adjacent
  blocks `batch038` and `batch040` contain `0` Cap. 486 rows).
* `HKLaw.Appointments.Snapshot` (`1` paired personal-appointment row:
  `cap486_s5_3`, recording a duty reading).

Scope note: principal ordinance `Cap. 486` only (subsidiary legislation is not
part of either snapshot slice here). In `results/fines.json`, `0` Cap. 486
locations are listed under `withheld`.

No verbatim Cap. 486 statutory text is reproduced here. Official bilingual
texts (Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK; source
rights remain with the HKSAR Government and relevant organisations):
* Cap. 486: https://www.elegislation.gov.hk/hk/cap486!en · https://www.elegislation.gov.hk/hk/cap486!zh-Hant-HK
* Cap. 221 Schedule 8: https://www.elegislation.gov.hk/hk/cap221/sch8!en · https://www.elegislation.gov.hk/hk/cap221/sch8!zh-Hant-HK

Caveat: these theorems verify only the extracted snapshot rows, their Schedule 8
lookup amounts, lexical cues, section-wide flag tokens, and cross-ledger key
alignment; fines expressed directly in dollar amounts (e.g., Part 6A
direct-marketing maxima such as s. 35E(4) and s. 35J(5), the s. 64(3D)
$1,000,000 maximum above Schedule 8, or daily dollar rates) are outside
`FineData` by extractor design. They do not establish offence elements, guilt,
defences, commencement, or sentencing discretion.
-/

namespace HKLaw.Cap486FinesLedger

open HKLaw.Fines
open HKLaw.Fines.Snapshot
open HKLaw.Appointments

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

def cap486Release : String := "a06088fd2679d2bf48262ac6"
def cap486Chapter : String := "486"
def cap486Edition : String := "2022-10-01"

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

def sourcePrefix (s : String) : List Char :=
  s.toList.takeWhile (fun c => c != '_')

def sourcePrefixStr (s : String) : String :=
  String.ofList (sourcePrefix s)

/-! ## 2. Derivation from `HKLaw.FineData` · 由罰款快照導出 -/

def cap486FineRows : List Occurrence :=
  batch039.rows.filter (fun r => r.chapter == cap486Chapter)

theorem cap486_block_counts :
    (batch038.rows.filter (fun r => r.chapter == cap486Chapter)).length = 0 ∧
    batch039.rows.length = 80 ∧
    cap486FineRows.length = 26 ∧
    (batch040.rows.filter (fun r => r.chapter == cap486Chapter)).length = 0 := by
  decide +kernel

theorem cap486_fine_metadata_and_uniqueness :
    cap486FineRows.all (fun r =>
      r.chapter == cap486Chapter &&
      r.version == cap486Edition &&
      r.ordinal == 1) = true ∧
    (cap486FineRows.map Occurrence.source).Nodup ∧
    (cap486FineRows.map fun r => (r.source, r.ordinal)).Nodup := by
  decide +kernel

def cap486SectionPrefixes : List String := [
  "s14", "s14A", "s15", "s18", "s22", "s31", "s32", "s44", "s46",
  "s50A", "s50B", "s63B", "s64", "s64A", "s66E", "s66I", "s66O", "s66R", "s70"]

def countSectionPrefix (pre : String) : Nat :=
  (cap486FineRows.filter fun r => sourcePrefixStr r.source == pre).length

theorem cap486_section_prefix_partition :
    cap486SectionPrefixes.Nodup ∧
    cap486SectionPrefixes.length = 19 ∧
    cap486SectionPrefixes.map countSectionPrefix =
      [1, 3, 2, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 2, 1, 2, 1, 1] ∧
    (cap486SectionPrefixes.map countSectionPrefix).sum = 26 ∧
    (∀ r ∈ cap486FineRows, sourcePrefixStr r.source ∈ cap486SectionPrefixes) := by
  refine ⟨by decide, by decide, by decide +kernel, by decide +kernel, ?_⟩
  have hall : cap486FineRows.all (fun r =>
      cap486SectionPrefixes.elem (sourcePrefixStr r.source)) = true := by
    decide +kernel
  intro r hr
  exact List.elem_iff.mp (List.all_eq_true.mp hall r hr)

/-! ## 3. Schedule 8 scale agreement · 第 221 章附表 8 款額核對 -/

theorem cap486_row_in_batch039 (r : Occurrence) (hr : r ∈ cap486FineRows) :
    r ∈ batch039.rows :=
  (List.mem_filter.mp hr).1

theorem cap486_schedule8_sound (r : Occurrence) (hr : r ∈ cap486FineRows) :
    0 < r.ordinal ∧ Fines.amount r.level = some r.hkd :=
  Fines.Block.sound batch039 r (cap486_row_in_batch039 r hr)

def countLevel (lvl : Nat) : Nat :=
  (cap486FineRows.filter fun r => r.level == lvl).length

theorem cap486_level_distribution :
    [1, 2, 3, 4, 5, 6].map countLevel = [0, 0, 17, 0, 5, 4] ∧
    ([1, 2, 3, 4, 5, 6].map countLevel).sum = 26 := by
  decide +kernel

theorem cap486_levels_and_hkd_exact_set :
    ∀ r ∈ cap486FineRows,
      3 ≤ r.level ∧ r.level ≤ 6 ∧ r.level ≠ 4 ∧
      10000 ≤ r.hkd ∧ r.hkd ≤ 100000 ∧
      ((r.level = 3 ∧ r.hkd = 10000) ∨
       (r.level = 5 ∧ r.hkd = 50000) ∨
       (r.level = 6 ∧ r.hkd = 100000)) := by
  have hall : cap486FineRows.all (fun r =>
      decide (3 ≤ r.level ∧ r.level ≤ 6 ∧ r.level ≠ 4 ∧
        10000 ≤ r.hkd ∧ r.hkd ≤ 100000 ∧
        ((r.level = 3 ∧ r.hkd = 10000) ∨
         (r.level = 5 ∧ r.hkd = 50000) ∨
         (r.level = 6 ∧ r.hkd = 100000)))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

/-! ## 4. Cue partition and cue–level matrix · 語境標記劃分與級數矩陣 -/

def countCue (c : Cue) : Nat :=
  (cap486FineRows.filter fun r => r.cue == c).length

def countCueLevel (c : Cue) (lvl : Nat) : Nat :=
  (cap486FineRows.filter fun r => r.cue == c && r.level == lvl).length

theorem cap486_cue_partition :
    [.liability, .context, .prescription].map countCue = [17, 8, 1] ∧
    ([.liability, .context, .prescription].map countCue).sum = 26 := by
  decide +kernel

theorem cap486_cue_level_matrix :
    [3, 5, 6].map (countCueLevel .liability) = [15, 1, 1] ∧
    [3, 5, 6].map (countCueLevel .context) = [1, 4, 3] ∧
    [3, 5, 6].map (countCueLevel .prescription) = [1, 0, 0] := by
  decide +kernel

theorem cap486_cue_outlier_witnesses :
    ∀ r ∈ cap486FineRows,
      (r.cue = .prescription ↔ r.source = "s70_3") ∧
      (r.source = "s70_3" →
        r.level = 3 ∧ r.hkd = 10000 ∧ r.flags = "continuing,custody,rulemaking") ∧
      (r.cue = .context ∧ r.level = 3 ↔ r.source = "s44_10") ∧
      (r.source = "s44_10" →
        r.hkd = 10000 ∧ r.flags = "custody,rulemaking") ∧
      (r.cue = .liability ∧ 5 ≤ r.level ↔
        r.source = "s63B_5" ∨ r.source = "s64_3B") ∧
      (r.source = "s63B_5" →
        r.level = 5 ∧ r.hkd = 50000 ∧ r.flags = "custody") ∧
      (r.source = "s64_3B" →
        r.level = 6 ∧ r.hkd = 100000 ∧ r.flags = "custody,mode,qualification") := by
  have hall : cap486FineRows.all (fun r =>
      decide ((r.cue = .prescription ↔ r.source = "s70_3") ∧
        (r.source = "s70_3" →
          r.level = 3 ∧ r.hkd = 10000 ∧ r.flags = "continuing,custody,rulemaking") ∧
        (r.cue = .context ∧ r.level = 3 ↔ r.source = "s44_10") ∧
        (r.source = "s44_10" →
          r.hkd = 10000 ∧ r.flags = "custody,rulemaking") ∧
        (r.cue = .liability ∧ 5 ≤ r.level ↔
          r.source = "s63B_5" ∨ r.source = "s64_3B") ∧
        (r.source = "s63B_5" →
          r.level = 5 ∧ r.hkd = 50000 ∧ r.flags = "custody") ∧
        (r.source = "s64_3B" →
          r.level = 6 ∧ r.hkd = 100000 ∧ r.flags = "custody,mode,qualification"))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

/-! ## 5. Section-flag tokens, combos and structural implications · 條文標記詞彙與組合劃分 -/

def cap486FlagTokens : List String :=
  ["custody", "qualification", "continuing", "repeat", "mode", "rulemaking"]

def cap486FlagCombos : List String := [
  "-",
  "continuing,custody,qualification,repeat",
  "continuing,custody,rulemaking",
  "custody",
  "custody,mode,qualification",
  "custody,qualification",
  "custody,rulemaking",
  "qualification"]

def countFlagToken (tok : String) : Nat :=
  (cap486FineRows.filter fun r => hasFlag tok r).length

def countFlagCombo (combo : String) : Nat :=
  (cap486FineRows.filter fun r => r.flags == combo).length

theorem cap486_flag_token_dictionary_complete :
    cap486FlagTokens.Nodup ∧
    (∀ r ∈ cap486FineRows, ∀ t ∈ flagTokens r.flags, t ∈ cap486FlagTokens) := by
  refine ⟨by decide, ?_⟩
  have hall : cap486FineRows.all (fun r =>
      (flagTokens r.flags).all fun t => cap486FlagTokens.elem t) = true := by
    decide +kernel
  intro r hr t ht
  exact List.elem_iff.mp (List.all_eq_true.mp (List.all_eq_true.mp hall r hr) t ht)

theorem cap486_flag_token_counts :
    cap486FlagTokens.map countFlagToken = [24, 15, 6, 5, 3, 2] ∧
    countFlagCombo "-" = 1 := by
  decide +kernel

theorem cap486_flag_combo_partition :
    cap486FlagCombos.Nodup ∧
    cap486FlagCombos.map countFlagCombo = [1, 5, 1, 8, 3, 6, 1, 1] ∧
    (cap486FlagCombos.map countFlagCombo).sum = 26 ∧
    (∀ r ∈ cap486FineRows, r.flags ∈ cap486FlagCombos) := by
  refine ⟨by decide, by decide +kernel, by decide +kernel, ?_⟩
  have hall : cap486FineRows.all (fun r => cap486FlagCombos.elem r.flags) = true := by
    decide +kernel
  intro r hr
  exact List.elem_iff.mp (List.all_eq_true.mp hall r hr)

theorem cap486_flag_structural_implications :
    ∀ r ∈ cap486FineRows,
      (hasFlag "repeat" r = true →
        r.cue = .context ∧ (r.level = 5 ∨ r.level = 6) ∧
        r.flags = "continuing,custody,qualification,repeat" ∧
        (sourcePrefixStr r.source = "s50A" ∨ sourcePrefixStr r.source = "s66O")) ∧
      (hasFlag "mode" r = true →
        (r.level = 5 ∨ r.level = 6) ∧
        r.flags = "custody,mode,qualification" ∧
        (sourcePrefixStr r.source = "s64" ∨ sourcePrefixStr r.source = "s66E")) ∧
      (hasFlag "rulemaking" r = true ↔ r.source = "s44_10" ∨ r.source = "s70_3") ∧
      (hasFlag "continuing" r = true →
        hasFlag "repeat" r = true ∨ hasFlag "rulemaking" r = true) ∧
      (hasFlag "custody" r = false ↔ r.source = "s32_5" ∨ r.source = "s64A_1") ∧
      (r.flags = "-" ↔ r.source = "s32_5") ∧
      (r.cue = .context → hasFlag "custody" r = true) ∧
      (5 ≤ r.level →
        hasFlag "custody" r = true ∧
        (hasFlag "repeat" r = true ∨ hasFlag "mode" r = true ∨ r.source = "s63B_5")) := by
  have hall : cap486FineRows.all (fun r =>
      decide ((hasFlag "repeat" r = true →
          r.cue = .context ∧ (r.level = 5 ∨ r.level = 6) ∧
          r.flags = "continuing,custody,qualification,repeat" ∧
          (sourcePrefixStr r.source = "s50A" ∨ sourcePrefixStr r.source = "s66O")) ∧
        (hasFlag "mode" r = true →
          (r.level = 5 ∨ r.level = 6) ∧
          r.flags = "custody,mode,qualification" ∧
          (sourcePrefixStr r.source = "s64" ∨ sourcePrefixStr r.source = "s66E")) ∧
        (hasFlag "rulemaking" r = true ↔ r.source = "s44_10" ∨ r.source = "s70_3") ∧
        (hasFlag "continuing" r = true →
          hasFlag "repeat" r = true ∨ hasFlag "rulemaking" r = true) ∧
        (hasFlag "custody" r = false ↔ r.source = "s32_5" ∨ r.source = "s64A_1") ∧
        (r.flags = "-" ↔ r.source = "s32_5") ∧
        (r.cue = .context → hasFlag "custody" r = true) ∧
        (5 ≤ r.level →
          hasFlag "custody" r = true ∧
          (hasFlag "repeat" r = true ∨ hasFlag "mode" r = true ∨ r.source = "s63B_5")))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

/-! ## 6. Sound and complete lookup · 檢索健全性與完備性 -/

def findBySource (src : String) : Option Occurrence :=
  cap486FineRows.find? (fun r => r.source == src)

def findBySourceAndOrdinal (src : String) (ord : Nat) : Option Occurrence :=
  cap486FineRows.find? (fun r => r.source == src && r.ordinal == ord)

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
    r ∈ cap486FineRows ∧ r.source = src := by
  have hm := List.mem_of_find?_eq_some h
  have hp := List.find?_some h
  exact ⟨hm, eq_of_beq hp⟩

theorem findBySource_complete (r : Occurrence) (hr : r ∈ cap486FineRows) :
    findBySource r.source = some r :=
  find?_eq_some_of_mem_nodup cap486_fine_metadata_and_uniqueness.2.1 hr

theorem findBySource_none_iff (src : String) :
    findBySource src = none ↔ ∀ r ∈ cap486FineRows, r.source ≠ src := by
  unfold findBySource
  rw [List.find?_eq_none]
  constructor
  · intro h r hr heq
    exact h r hr (beq_iff_eq.mpr heq)
  · intro h r hr hp
    exact h r hr (eq_of_beq hp)

theorem findBySourceAndOrdinal_sound (src : String) (ord : Nat) (r : Occurrence)
    (h : findBySourceAndOrdinal src ord = some r) :
    r ∈ cap486FineRows ∧ r.source = src ∧ r.ordinal = ord := by
  have hm := List.mem_of_find?_eq_some h
  have hp := List.find?_some h
  simp only [Bool.and_eq_true, beq_iff_eq] at hp
  exact ⟨hm, hp.1, hp.2⟩

theorem findBySourceAndOrdinal_complete (r : Occurrence) (hr : r ∈ cap486FineRows) :
    findBySourceAndOrdinal r.source r.ordinal = some r := by
  have heq : (fun y : Occurrence => y.source == r.source && y.ordinal == r.ordinal) =
      (fun y : Occurrence => (y.source, y.ordinal) == (r.source, r.ordinal)) := by
    funext y
    apply Bool.eq_iff_iff.mpr
    simp only [Bool.and_eq_true, beq_iff_eq, Prod.mk.injEq]
  unfold findBySourceAndOrdinal
  rw [heq]
  exact find?_eq_some_of_mem_nodup cap486_fine_metadata_and_uniqueness.2.2 hr

/-! ## 7. Cross-ledger alignment with `HKLaw.AppointmentsData` · 與委任權力快照跨帳冊核對 -/

def cap486Appointments : List Appointments.Row :=
  Appointments.Snapshot.rows.filter (fun r => r.loc.chapter == cap486Chapter)

theorem cap486_appointments_exact :
    cap486Appointments = [Appointments.Snapshot.cap486_s5_3] ∧
    cap486Appointments.length = 1 := by
  decide +kernel

theorem cap486_appointments_fields_and_mandate :
    Appointments.Snapshot.cap486_s5_3.loc = ⟨"486", "2022-10-01", "s5_3", 131, 131⟩ ∧
    Appointments.Snapshot.cap486_s5_3.actorEN = "Chief Executive" ∧
    Appointments.Snapshot.cap486_s5_3.actorTC = "行政長官" ∧
    Appointments.Snapshot.cap486_s5_3.en = .shall ∧
    Appointments.Snapshot.cap486_s5_3.tc = .xu ∧
    Appointments.Snapshot.cap486_s5_3.objectEN = .person ∧
    Appointments.Snapshot.cap486_s5_3.objectTC = .person ∧
    Appointments.Snapshot.cap486_s5_3.hintEN = .unmarked ∧
    Appointments.Snapshot.cap486_s5_3.hintTC = .unmarked ∧
    Appointments.Snapshot.cap486_s5_3.maxYearsEN = none ∧
    Appointments.Snapshot.cap486_s5_3.maxYearsTC = none ∧
    Appointments.Snapshot.cap486_s5_3.mandate = some .duty := by
  decide +kernel

theorem cap486_cross_ledger_edition_consistent :
    ∀ a ∈ cap486Appointments, ∀ f ∈ cap486FineRows,
      a.loc.chapter = f.chapter ∧ a.loc.version = f.version := by
  have ha : cap486Appointments.all (fun a =>
      a.loc.chapter == cap486Chapter && a.loc.version == cap486Edition) = true := by
    decide +kernel
  have hf := cap486_fine_metadata_and_uniqueness.1
  intro a haMem f hfMem
  have haOk := List.all_eq_true.mp ha a haMem
  have hfOk := List.all_eq_true.mp hf f hfMem
  simp only [Bool.and_eq_true, beq_iff_eq] at haOk hfOk
  exact ⟨haOk.1.trans hfOk.1.1.symm, haOk.2.trans hfOk.1.2.symm⟩

theorem cap486_cross_ledger_sections_disjoint :
    ∀ a ∈ cap486Appointments, ∀ f ∈ cap486FineRows,
      a.loc.printed ≠ f.source ∧
      sourcePrefixStr a.loc.printed ≠ sourcePrefixStr f.source := by
  have hall : cap486Appointments.all (fun a =>
      cap486FineRows.all (fun f =>
        decide (a.loc.printed ≠ f.source ∧
          sourcePrefixStr a.loc.printed ≠ sourcePrefixStr f.source))) = true := by
    decide +kernel
  intro a haMem f hfMem
  exact of_decide_eq_true (List.all_eq_true.mp (List.all_eq_true.mp hall a haMem) f hfMem)

end HKLaw.Cap486FinesLedger
