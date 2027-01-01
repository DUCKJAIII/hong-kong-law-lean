import HKLaw.AppointmentsData
import HKLaw.FineData

/-!
# Cap. 485 cross-ledger summary: fines and personal appointments · 第 485 章罰款級數與個人委任跨帳冊核對

Cross-checks the *Mandatory Provident Fund Schemes Ordinance*
《強制性公積金計劃條例》 (`Cap. 485`, `2026-10-05` bilingual editions, release
`a06088fd2679d2bf48262ac6`) across two snapshot ledgers without duplicating
any row literal:

* `HKLaw.Fines.Snapshot` (`batch039`, `28` matched Schedule 8 mentions across
  `28` unique printed locations; `batch038` and `batch040` contain `0` Cap. 485
  rows; `results/fines.json` records `0` withheld locations for Cap. 485).
* `HKLaw.Appointments.Snapshot` (`1` paired personal-appointment row:
  `cap485_s6D_2`; `0` subsidiary-legislation `485*` appointment rows).

Scope: principal ordinance `"485"` only. Subsidiary-legislation rows in
`batch039` (`24` rows total: `485A` = `22`, `485B` = `1`, `485G` = `1`) are
explicitly excluded from `cap485FineRows`.

No verbatim Cap. 485 statutory text is reproduced here. Official bilingual
texts (Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK; source
rights remain with the HKSAR Government and relevant organisations):
* Cap. 485: https://www.elegislation.gov.hk/hk/cap485!en · https://www.elegislation.gov.hk/hk/cap485!zh-Hant-HK
* Cap. 221 Schedule 8: https://www.elegislation.gov.hk/hk/cap221/sch8!en · https://www.elegislation.gov.hk/hk/cap221/sch8!zh-Hant-HK

Caveat: these theorems verify only the extracted snapshot rows, their Schedule 8
lookup amounts, lexical cues, section-wide flag tokens, and cross-ledger key
alignment. They do not establish offence elements, guilt, defences,
commencement, or sentencing discretion.
-/

namespace HKLaw.Cap485FinesLedger

open HKLaw.Fines
open HKLaw.Fines.Snapshot
open HKLaw.Appointments

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

def cap485Release : String := "a06088fd2679d2bf48262ac6"
def cap485Chapter : String := "485"
def cap485Edition : String := "2026-10-05"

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

def endsWithContextSuffix (s : String) : Bool :=
  let cs := s.toList
  endsWithChars ['_', 'a'] cs ||
  endsWithChars ['_', 'b'] cs ||
  endsWithChars ['_', 'i'] cs

def isPrefixChars (pre cs : List Char) : Bool :=
  cs.take pre.length == pre

def startsWithS3 (s : String) : Bool :=
  isPrefixChars ['s', '3'] s.toList

def startsWithS4 (s : String) : Bool :=
  isPrefixChars ['s', '4'] s.toList

def startsWithS6 (s : String) : Bool :=
  isPrefixChars ['s', '6'] s.toList

def startsWithS43 (s : String) : Bool :=
  isPrefixChars ['s', '4', '3'] s.toList

def sourcePrefix (s : String) : List Char :=
  s.toList.takeWhile (fun c => c != '_')

def isSubsidiary485 (chapter : String) : Bool :=
  isPrefixChars ['4', '8', '5'] chapter.toList && chapter != cap485Chapter

/-! ## 2. Derivation from `HKLaw.FineData` · 由罰款快照導出 -/

def cap485FineRows : List Occurrence :=
  batch039.rows.filter (fun r => r.chapter == cap485Chapter)

def cap485SubsidiaryRows : List Occurrence :=
  batch039.rows.filter (fun r => isSubsidiary485 r.chapter)

theorem cap485_block_counts :
    (batch038.rows.filter (fun r => r.chapter == cap485Chapter)).length = 0 ∧
    (batch038.rows.filter (fun r => isSubsidiary485 r.chapter)).length = 0 ∧
    cap485FineRows.length = 28 ∧
    cap485SubsidiaryRows.length = 24 ∧
    (cap485SubsidiaryRows.filter (fun r => r.chapter == "485A")).length = 22 ∧
    (cap485SubsidiaryRows.filter (fun r => r.chapter == "485B")).length = 1 ∧
    (cap485SubsidiaryRows.filter (fun r => r.chapter == "485G")).length = 1 ∧
    (batch040.rows.filter (fun r => r.chapter == cap485Chapter)).length = 0 ∧
    (batch040.rows.filter (fun r => isSubsidiary485 r.chapter)).length = 0 := by
  decide +kernel

theorem cap485_fine_metadata_and_uniqueness :
    cap485FineRows.all (fun r =>
      r.chapter == cap485Chapter &&
      r.version == cap485Edition &&
      r.ordinal == 1) = true ∧
    (cap485FineRows.map Occurrence.source).Nodup ∧
    (cap485FineRows.map fun r => (r.source, r.ordinal)).Nodup := by
  decide +kernel

theorem cap485_subsidiary_scope_excluded :
    ∀ r ∈ cap485FineRows, r.chapter = cap485Chapter ∧ isSubsidiary485 r.chapter = false := by
  have hall : cap485FineRows.all (fun r =>
      r.chapter == cap485Chapter && !isSubsidiary485 r.chapter) = true := by
    decide +kernel
  intro r hr
  have h := List.all_eq_true.mp hall r hr
  simp only [Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true'] at h
  exact h

theorem cap485_section_range_split :
    (cap485FineRows.filter fun r => startsWithS3 r.source).length = 11 ∧
    (cap485FineRows.filter fun r => startsWithS4 r.source).length = 17 ∧
    (cap485FineRows.filter fun r => !startsWithS3 r.source && !startsWithS4 r.source).length = 0 ∧
    (cap485FineRows.filter fun r => startsWithS43 r.source).length = 9 := by
  decide +kernel

/-! ## 3. Schedule 8 scale agreement · 第 221 章附表 8 款額核對 -/

theorem cap485_row_in_source_block (r : Occurrence) (hr : r ∈ cap485FineRows) :
    r ∈ batch039.rows :=
  (List.mem_filter.mp hr).1

theorem cap485_schedule8_sound (r : Occurrence) (hr : r ∈ cap485FineRows) :
    0 < r.ordinal ∧ Fines.amount r.level = some r.hkd :=
  Fines.Block.sound batch039 r (cap485_row_in_source_block r hr)

def countLevel (lvl : Nat) : Nat :=
  (cap485FineRows.filter fun r => r.level == lvl).length

theorem cap485_level_distribution :
    [1, 2, 3, 4, 5, 6].map countLevel = [0, 1, 0, 7, 4, 16] ∧
    ([1, 2, 3, 4, 5, 6].map countLevel).sum = 28 := by
  decide +kernel

theorem cap485_levels_and_hkd_bounded :
    ∀ r ∈ cap485FineRows,
      2 ≤ r.level ∧ r.level ≤ 6 ∧ r.level ≠ 3 ∧ 5000 ≤ r.hkd ∧ r.hkd ≤ 100000 := by
  have hall : cap485FineRows.all (fun r =>
      decide (2 ≤ r.level ∧ r.level ≤ 6 ∧ r.level ≠ 3 ∧ 5000 ≤ r.hkd ∧ r.hkd ≤ 100000)) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

theorem cap485_single_level2_witness :
    ∀ r ∈ cap485FineRows,
      (r.level = 2 ↔ r.source = "s30_3") ∧
      (r.source = "s30_3" →
        r.hkd = 5000 ∧ r.cue = .liability ∧ r.flags = "mode,qualification") := by
  have hall : cap485FineRows.all (fun r =>
      decide ((r.level = 2 ↔ r.source = "s30_3") ∧
        (r.source = "s30_3" →
          r.hkd = 5000 ∧ r.cue = .liability ∧ r.flags = "mode,qualification"))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

/-! ## 4. Cue partition and structural suffix correspondence · 語境標記劃分與段落後綴對應 -/

def countCue (c : Cue) : Nat :=
  (cap485FineRows.filter fun r => r.cue == c).length

def countCueLevel (c : Cue) (lvl : Nat) : Nat :=
  (cap485FineRows.filter fun r => r.cue == c && r.level == lvl).length

theorem cap485_cue_partition :
    [.liability, .context, .prescription].map countCue = [12, 14, 2] ∧
    ([.liability, .context, .prescription].map countCue).sum = 28 := by
  decide +kernel

theorem cap485_cue_level_matrix :
    [2, 4, 5, 6].map (countCueLevel .liability) = [1, 6, 2, 3] ∧
    [2, 4, 5, 6].map (countCueLevel .context) = [0, 0, 2, 12] ∧
    [2, 4, 5, 6].map (countCueLevel .prescription) = [0, 1, 0, 1] := by
  decide +kernel

theorem cap485_context_iff_paragraph_suffix :
    ∀ r ∈ cap485FineRows, r.cue = .context ↔ endsWithContextSuffix r.source = true := by
  have hall : cap485FineRows.all (fun r =>
      decide (r.cue = .context ↔ endsWithContextSuffix r.source = true)) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

theorem cap485_prescription_iff_rulemaking :
    ∀ r ∈ cap485FineRows,
      (r.cue = .prescription ↔ hasFlag "rulemaking" r = true) ∧
      (r.cue = .prescription ↔ r.source = "s46_2" ∨ r.source = "s47_3") := by
  have hall : cap485FineRows.all (fun r =>
      decide ((r.cue = .prescription ↔ hasFlag "rulemaking" r = true) ∧
        (r.cue = .prescription ↔ r.source = "s46_2" ∨ r.source = "s47_3"))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

/-! ## 5. Section-flag tokens, combos and structural implications · 條文標記詞彙與組合劃分 -/

def cap485FlagTokens : List String :=
  ["qualification", "custody", "mode", "repeat", "continuing", "rulemaking"]

def cap485FlagCombos : List String := [
  "-",
  "continuing,custody,mode,qualification",
  "continuing,custody,qualification,repeat",
  "custody,mode,qualification",
  "custody,qualification,repeat",
  "custody,qualification,rulemaking",
  "custody,repeat",
  "mode,qualification",
  "qualification"]

def countFlagToken (tok : String) : Nat :=
  (cap485FineRows.filter fun r => hasFlag tok r).length

def countFlagCombo (combo : String) : Nat :=
  (cap485FineRows.filter fun r => r.flags == combo).length

theorem cap485_flag_token_dictionary_complete :
    cap485FlagTokens.Nodup ∧
    (∀ r ∈ cap485FineRows, ∀ t ∈ flagTokens r.flags, t ∈ cap485FlagTokens) := by
  refine ⟨by decide, ?_⟩
  have hall : cap485FineRows.all (fun r =>
      (flagTokens r.flags).all fun t => cap485FlagTokens.elem t) = true := by
    decide +kernel
  intro r hr t ht
  exact List.elem_iff.mp (List.all_eq_true.mp (List.all_eq_true.mp hall r hr) t ht)

theorem cap485_flag_token_counts :
    cap485FlagTokens.map countFlagToken = [23, 18, 10, 9, 5, 2] ∧
    countFlagCombo "-" = 3 := by
  decide +kernel

theorem cap485_flag_combo_partition :
    cap485FlagCombos.Nodup ∧
    cap485FlagCombos.map countFlagCombo = [3, 2, 3, 5, 4, 2, 2, 3, 4] ∧
    (cap485FlagCombos.map countFlagCombo).sum = 28 ∧
    (∀ r ∈ cap485FineRows, r.flags ∈ cap485FlagCombos) := by
  refine ⟨by decide, by decide +kernel, by decide +kernel, ?_⟩
  have hall : cap485FineRows.all (fun r => cap485FlagCombos.elem r.flags) = true := by
    decide +kernel
  intro r hr
  exact List.elem_iff.mp (List.all_eq_true.mp hall r hr)

theorem cap485_flag_structural_implications :
    ∀ r ∈ cap485FineRows,
      (hasFlag "repeat" r = true ↔ startsWithS43 r.source = true) ∧
      (hasFlag "repeat" r = true →
        r.cue = .context ∧ hasFlag "custody" r = true ∧ (r.level = 5 ∨ r.level = 6)) ∧
      (hasFlag "continuing" r = true →
        r.level = 6 ∧ hasFlag "custody" r = true ∧ hasFlag "qualification" r = true) ∧
      (r.cue = .context → hasFlag "custody" r = true ∧ (r.level = 5 ∨ r.level = 6)) ∧
      (r.cue = .prescription → hasFlag "custody" r = true ∧ hasFlag "qualification" r = true) ∧
      (r.flags = "-" → r.cue = .liability ∧ r.level = 4) ∧
      (hasFlag "mode" r = true → hasFlag "qualification" r = true) ∧
      (hasFlag "mode" r = true ∧ hasFlag "custody" r = false → r.cue = .liability) := by
  have hall : cap485FineRows.all (fun r =>
      decide ((hasFlag "repeat" r = true ↔ startsWithS43 r.source = true) ∧
        (hasFlag "repeat" r = true →
          r.cue = .context ∧ hasFlag "custody" r = true ∧ (r.level = 5 ∨ r.level = 6)) ∧
        (hasFlag "continuing" r = true →
          r.level = 6 ∧ hasFlag "custody" r = true ∧ hasFlag "qualification" r = true) ∧
        (r.cue = .context → hasFlag "custody" r = true ∧ (r.level = 5 ∨ r.level = 6)) ∧
        (r.cue = .prescription → hasFlag "custody" r = true ∧ hasFlag "qualification" r = true) ∧
        (r.flags = "-" → r.cue = .liability ∧ r.level = 4) ∧
        (hasFlag "mode" r = true → hasFlag "qualification" r = true) ∧
        (hasFlag "mode" r = true ∧ hasFlag "custody" r = false → r.cue = .liability))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

/-! ## 6. Sound and complete lookup · 檢索健全性與完備性 -/

def findBySource (src : String) : Option Occurrence :=
  cap485FineRows.find? (fun r => r.source == src)

def findBySourceAndOrdinal (src : String) (ord : Nat) : Option Occurrence :=
  cap485FineRows.find? (fun r => r.source == src && r.ordinal == ord)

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
    r ∈ cap485FineRows ∧ r.source = src := by
  have hm := List.mem_of_find?_eq_some h
  have hp := List.find?_some h
  exact ⟨hm, eq_of_beq hp⟩

theorem findBySource_complete (r : Occurrence) (hr : r ∈ cap485FineRows) :
    findBySource r.source = some r :=
  find?_eq_some_of_mem_nodup cap485_fine_metadata_and_uniqueness.2.1 hr

theorem findBySource_none_iff (src : String) :
    findBySource src = none ↔ ∀ r ∈ cap485FineRows, r.source ≠ src := by
  unfold findBySource
  rw [List.find?_eq_none]
  constructor
  · intro h r hr heq
    exact h r hr (beq_iff_eq.mpr heq)
  · intro h r hr hp
    exact h r hr (eq_of_beq hp)

theorem findBySourceAndOrdinal_sound (src : String) (ord : Nat) (r : Occurrence)
    (h : findBySourceAndOrdinal src ord = some r) :
    r ∈ cap485FineRows ∧ r.source = src ∧ r.ordinal = ord := by
  have hm := List.mem_of_find?_eq_some h
  have hp := List.find?_some h
  simp only [Bool.and_eq_true, beq_iff_eq] at hp
  exact ⟨hm, hp.1, hp.2⟩

theorem findBySourceAndOrdinal_complete (r : Occurrence) (hr : r ∈ cap485FineRows) :
    findBySourceAndOrdinal r.source r.ordinal = some r := by
  have heq : (fun y : Occurrence => y.source == r.source && y.ordinal == r.ordinal) =
      (fun y : Occurrence => (y.source, y.ordinal) == (r.source, r.ordinal)) := by
    funext y
    apply Bool.eq_iff_iff.mpr
    simp only [Bool.and_eq_true, beq_iff_eq, Prod.mk.injEq]
  unfold findBySourceAndOrdinal
  rw [heq]
  exact find?_eq_some_of_mem_nodup cap485_fine_metadata_and_uniqueness.2.2 hr

/-! ## 7. Cross-ledger alignment with `HKLaw.AppointmentsData` · 與委任權力快照跨帳冊核對 -/

def cap485Appointments : List Appointments.Row :=
  Appointments.Snapshot.rows.filter (fun r => r.loc.chapter == cap485Chapter)

theorem cap485_appointments_exact :
    cap485Appointments = [Appointments.Snapshot.cap485_s6D_2] ∧
    cap485Appointments.length = 1 ∧
    (Appointments.Snapshot.rows.filter fun r => isSubsidiary485 r.loc.chapter).length = 0 := by
  decide +kernel

theorem cap485_appointments_fields_and_mandate :
    Appointments.Snapshot.cap485_s6D_2.loc = ⟨"485", "2026-10-05", "s6D_2", 247, 247⟩ ∧
    Appointments.Snapshot.cap485_s6D_2.actorEN = "Authority" ∧
    Appointments.Snapshot.cap485_s6D_2.actorTC = "管理局" ∧
    Appointments.Snapshot.cap485_s6D_2.en = .may ∧
    Appointments.Snapshot.cap485_s6D_2.tc = .ke ∧
    Appointments.Snapshot.cap485_s6D_2.objectEN = .person ∧
    Appointments.Snapshot.cap485_s6D_2.objectTC = .person ∧
    Appointments.Snapshot.cap485_s6D_2.hintEN = .unmarked ∧
    Appointments.Snapshot.cap485_s6D_2.hintTC = .unmarked ∧
    Appointments.Snapshot.cap485_s6D_2.maxYearsEN = none ∧
    Appointments.Snapshot.cap485_s6D_2.maxYearsTC = none ∧
    Appointments.Snapshot.cap485_s6D_2.mandate = some .authority := by
  decide +kernel

theorem cap485_cross_ledger_edition_consistent :
    ∀ a ∈ cap485Appointments, ∀ f ∈ cap485FineRows,
      a.loc.chapter = f.chapter ∧ a.loc.version = f.version := by
  have ha : cap485Appointments.all (fun a =>
      a.loc.chapter == cap485Chapter && a.loc.version == cap485Edition) = true := by
    decide +kernel
  have hf := cap485_fine_metadata_and_uniqueness.1
  intro a haMem f hfMem
  have haOk := List.all_eq_true.mp ha a haMem
  have hfOk := List.all_eq_true.mp hf f hfMem
  simp only [Bool.and_eq_true, beq_iff_eq] at haOk hfOk
  exact ⟨haOk.1.trans hfOk.1.1.symm, haOk.2.trans hfOk.1.2.symm⟩

theorem cap485_cross_ledger_sections_disjoint :
    ∀ a ∈ cap485Appointments, ∀ f ∈ cap485FineRows,
      a.loc.printed ≠ f.source ∧ sourcePrefix a.loc.printed ≠ sourcePrefix f.source := by
  have hall : cap485Appointments.all (fun a =>
      cap485FineRows.all (fun f =>
        decide (a.loc.printed ≠ f.source ∧ sourcePrefix a.loc.printed ≠ sourcePrefix f.source))) = true := by
    decide +kernel
  intro a haMem f hfMem
  exact of_decide_eq_true (List.all_eq_true.mp (List.all_eq_true.mp hall a haMem) f hfMem)

theorem cap485_cross_ledger_prefix_gap :
    startsWithS6 Appointments.Snapshot.cap485_s6D_2.loc.printed = true ∧
    ∀ f ∈ cap485FineRows,
      startsWithS6 f.source = false ∧ (startsWithS3 f.source = true ∨ startsWithS4 f.source = true) := by
  refine ⟨by decide +kernel, ?_⟩
  have hall : cap485FineRows.all (fun f =>
      !startsWithS6 f.source && (startsWithS3 f.source || startsWithS4 f.source)) = true := by
    decide +kernel
  intro f hf
  have h := List.all_eq_true.mp hall f hf
  simp only [Bool.and_eq_true, Bool.not_eq_true', Bool.or_eq_true] at h
  exact h

end HKLaw.Cap485FinesLedger
