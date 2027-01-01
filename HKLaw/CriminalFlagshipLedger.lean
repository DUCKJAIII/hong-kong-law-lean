import HKLaw.AppointmentsData
import HKLaw.FineData

/-!
# Criminal flagship ordinances cross-ledger summary · 刑事法主體條例罰款與委任跨帳冊核對

Cross-checks five principal criminal, procedure, and magistrates ordinances in
the `a06088fd2679d2bf48262ac6` snapshot across two ledgers without duplicating
any row literal:

* `Cap. 200` — *Crimes Ordinance* / 《刑事罪行條例》 (`2026-11-16`): `17` matched
  Schedule 8 fine mentions in `batch009` + `1` appointment row `cap200_s159AAL_7`.
* `Cap. 210` — *Theft Ordinance* / 《盜竊罪條例》 (`2021-06-24`): `2` matched
  Schedule 8 fine mentions in `batch009`.
* `Cap. 221` — *Criminal Procedure Ordinance* / 《刑事訴訟程序條例》 (`2026-05-14`):
  `8` matched Schedule 8 fine mentions in `batch010`.
* `Cap. 227` — *Magistrates Ordinance* / 《裁判官條例》 (`2026-05-14`): `4` matched
  Schedule 8 fine mentions in `batch010`.
* `Cap. 455` — *Organized and Serious Crimes Ordinance* / 《有組織及嚴重罪行條例》
  (`2025-09-19`): `9` matched Schedule 8 fine mentions in `batch035`.

Total: `40` principal-ordinance fine rows across `batch009`, `batch010`, and
`batch035` (`FineData` blocks are sorted lexicographically by chapter, and the
adjacent blocks `batch008`, `batch011`, `batch034`, and `batch036` each contain
`0` rows for these five chapters) plus `1` personal-appointment row in
`HKLaw.Appointments.Snapshot`. In `results/fines.json`, all five principal
ordinances have `0` withheld locations (`0` also across subsidiary prefixes).

No verbatim statutory text from any of these five ordinances is reproduced here.
Official bilingual texts (Department of Justice, Hong Kong e-Legislation, via
DATA.GOV.HK; source rights remain with the HKSAR Government and relevant
organisations):

* Cap. 200: https://www.elegislation.gov.hk/hk/cap200!en · https://www.elegislation.gov.hk/hk/cap200!zh-Hant-HK
* Cap. 210: https://www.elegislation.gov.hk/hk/cap210!en · https://www.elegislation.gov.hk/hk/cap210!zh-Hant-HK
* Cap. 221: https://www.elegislation.gov.hk/hk/cap221!en · https://www.elegislation.gov.hk/hk/cap221!zh-Hant-HK
* Cap. 221 Schedule 8: https://www.elegislation.gov.hk/hk/cap221/sch8!en · https://www.elegislation.gov.hk/hk/cap221/sch8!zh-Hant-HK
* Cap. 227: https://www.elegislation.gov.hk/hk/cap227!en · https://www.elegislation.gov.hk/hk/cap227!zh-Hant-HK
* Cap. 455: https://www.elegislation.gov.hk/hk/cap455!en · https://www.elegislation.gov.hk/hk/cap455!zh-Hant-HK

Caveat: these theorems verify only the extracted snapshot rows, principal
ordinances only (excluding subsidiary legislation chapters such as `200A` or
`221A`), their Schedule 8 lookup amounts, lexical cues, section-wide flag
tokens, and cross-ledger key alignment. `FineData` captures only explicit
paired Schedule 8 `level 1–6` mentions in operational main sections—excluding
custodial-only offences, direct HK-dollar fines and indictable maxima above
HK$100,000 (for example, `Cap. 455 s. 25(3)`), and schedules—so bounds such as
`criminal_chapter_hkd_bounds` describe extracted Schedule 8 rows only, not
statutory maxima across each ordinance. They do not establish offence elements,
guilt, defences, commencement, or sentencing discretion.
-/

namespace HKLaw.CriminalFlagshipLedger

open HKLaw.Fines
open HKLaw.Fines.Snapshot
open HKLaw.Appointments

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

def release : String := "a06088fd2679d2bf48262ac6"
def criminalChapters : List String := ["200", "210", "221", "227", "455"]

def isCriminalChapter (ch : String) : Bool :=
  criminalChapters.elem ch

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

def endsWithB (s : String) : Bool :=
  endsWithChars ['_', 'b'] s.toList

def isPrefixChars (pre cs : List Char) : Bool :=
  cs.take pre.length == pre

def startsWithS159 (s : String) : Bool :=
  isPrefixChars ['s', '1', '5', '9'] s.toList

def sourcePrefix (s : String) : List Char :=
  s.toList.takeWhile (fun c => c != '_')

/-! ## 2. Derivation from `HKLaw.FineData` · 由罰款快照導出 -/

def cap200Rows : List Occurrence :=
  batch009.rows.filter (fun r => r.chapter == "200")

def cap210Rows : List Occurrence :=
  batch009.rows.filter (fun r => r.chapter == "210")

def cap221Rows : List Occurrence :=
  batch010.rows.filter (fun r => r.chapter == "221")

def cap227Rows : List Occurrence :=
  batch010.rows.filter (fun r => r.chapter == "227")

def cap455Rows : List Occurrence :=
  batch035.rows.filter (fun r => r.chapter == "455")

def criminalRows : List Occurrence :=
  cap200Rows ++ cap210Rows ++ cap221Rows ++ cap227Rows ++ cap455Rows

theorem criminal_block_counts :
    (batch008.rows.filter (fun r => isCriminalChapter r.chapter)).length = 0 ∧
    (batch009.rows.filter (fun r => isCriminalChapter r.chapter)).length = 19 ∧
    (batch010.rows.filter (fun r => isCriminalChapter r.chapter)).length = 12 ∧
    (batch011.rows.filter (fun r => isCriminalChapter r.chapter)).length = 0 ∧
    (batch034.rows.filter (fun r => isCriminalChapter r.chapter)).length = 0 ∧
    (batch035.rows.filter (fun r => isCriminalChapter r.chapter)).length = 9 ∧
    (batch036.rows.filter (fun r => isCriminalChapter r.chapter)).length = 0 ∧
    cap200Rows.length = 17 ∧
    cap210Rows.length = 2 ∧
    cap221Rows.length = 8 ∧
    cap227Rows.length = 4 ∧
    cap455Rows.length = 9 ∧
    criminalRows.length = 40 := by
  decide +kernel

theorem criminal_chapter_editions_and_ordinals :
    cap200Rows.all (fun r => r.chapter == "200" && r.version == "2026-11-16" && r.ordinal == 1) = true ∧
    cap210Rows.all (fun r => r.chapter == "210" && r.version == "2021-06-24" && r.ordinal == 1) = true ∧
    cap221Rows.all (fun r => r.chapter == "221" && r.version == "2026-05-14" && r.ordinal == 1) = true ∧
    cap227Rows.all (fun r => r.chapter == "227" && r.version == "2026-05-14" && r.ordinal == 1) = true ∧
    cap455Rows.all (fun r => r.chapter == "455" && r.version == "2025-09-19" && r.ordinal == 1) = true := by
  decide +kernel

private def rowsDisjoint (xs ys : List Occurrence) : Bool :=
  xs.all fun x => ys.all fun y => x.chapter != y.chapter

theorem criminal_chapters_pairwise_disjoint :
    rowsDisjoint cap200Rows cap210Rows = true ∧
    rowsDisjoint cap200Rows cap221Rows = true ∧
    rowsDisjoint cap200Rows cap227Rows = true ∧
    rowsDisjoint cap200Rows cap455Rows = true ∧
    rowsDisjoint cap210Rows cap221Rows = true ∧
    rowsDisjoint cap210Rows cap227Rows = true ∧
    rowsDisjoint cap210Rows cap455Rows = true ∧
    rowsDisjoint cap221Rows cap227Rows = true ∧
    rowsDisjoint cap221Rows cap455Rows = true ∧
    rowsDisjoint cap227Rows cap455Rows = true := by
  decide +kernel

theorem criminal_keys_nodup :
    (criminalRows.map fun r => (r.chapter, r.source, r.ordinal)).Nodup ∧
    (cap200Rows.map Occurrence.source).Nodup ∧
    (cap210Rows.map Occurrence.source).Nodup ∧
    (cap221Rows.map Occurrence.source).Nodup ∧
    (cap227Rows.map Occurrence.source).Nodup ∧
    (cap455Rows.map Occurrence.source).Nodup := by
  decide +kernel

/-! ## 3. Schedule 8 scale agreement · 第 221 章附表 8 款額核對 -/

theorem criminal_row_in_source_block (r : Occurrence) (hr : r ∈ criminalRows) :
    r ∈ batch009.rows ∨ r ∈ batch010.rows ∨ r ∈ batch035.rows := by
  simp only [criminalRows, List.mem_append] at hr
  rcases hr with (((h200 | h210) | h221) | h227) | h455
  · exact Or.inl (List.mem_filter.mp h200).1
  · exact Or.inl (List.mem_filter.mp h210).1
  · exact Or.inr (Or.inl (List.mem_filter.mp h221).1)
  · exact Or.inr (Or.inl (List.mem_filter.mp h227).1)
  · exact Or.inr (Or.inr (List.mem_filter.mp h455).1)

theorem criminal_schedule8_sound (r : Occurrence) (hr : r ∈ criminalRows) :
    0 < r.ordinal ∧ Fines.amount r.level = some r.hkd := by
  rcases criminal_row_in_source_block r hr with h09 | h10 | h35
  · exact Fines.Block.sound batch009 r h09
  · exact Fines.Block.sound batch010 r h10
  · exact Fines.Block.sound batch035 r h35

def countLevelIn (rs : List Occurrence) (lvl : Nat) : Nat :=
  (rs.filter fun r => r.level == lvl).length

def countLevel (lvl : Nat) : Nat :=
  countLevelIn criminalRows lvl

theorem criminal_level_distribution :
    [1, 2, 3, 4, 5, 6].map countLevel = [8, 6, 9, 2, 8, 7] ∧
    ([1, 2, 3, 4, 5, 6].map countLevel).sum = 40 ∧
    [1, 2, 3, 4, 5, 6].map (countLevelIn cap200Rows) = [3, 3, 7, 2, 1, 1] ∧
    [1, 2, 3, 4, 5, 6].map (countLevelIn cap210Rows) = [2, 0, 0, 0, 0, 0] ∧
    [1, 2, 3, 4, 5, 6].map (countLevelIn cap221Rows) = [1, 3, 0, 0, 2, 2] ∧
    [1, 2, 3, 4, 5, 6].map (countLevelIn cap227Rows) = [2, 0, 2, 0, 0, 0] ∧
    [1, 2, 3, 4, 5, 6].map (countLevelIn cap455Rows) = [0, 0, 0, 0, 5, 4] := by
  decide +kernel

/-- Level and HK-dollar bounds over the extracted `FineData` Schedule 8 rows
only (explicit paired `level 1–6` mentions in operational main sections).
Excludes custodial-only offences, direct HK-dollar fines / indictable maxima
above HK$100,000 (e.g., `Cap. 455 s. 25(3)`), and schedules, so these are not
statutory maxima across each ordinance. -/
theorem criminal_chapter_hkd_bounds :
    (∀ r ∈ cap200Rows, 1 ≤ r.level ∧ r.level ≤ 6 ∧ 2000 ≤ r.hkd ∧ r.hkd ≤ 100000) ∧
    (∀ r ∈ cap210Rows, r.level = 1 ∧ r.hkd = 2000) ∧
    (∀ r ∈ cap221Rows, 1 ≤ r.level ∧ r.level ≤ 6 ∧ 2000 ≤ r.hkd ∧ r.hkd ≤ 100000) ∧
    (∀ r ∈ cap227Rows, 1 ≤ r.level ∧ r.level ≤ 3 ∧ 2000 ≤ r.hkd ∧ r.hkd ≤ 10000) ∧
    (∀ r ∈ cap455Rows, 5 ≤ r.level ∧ r.level ≤ 6 ∧ 50000 ≤ r.hkd ∧ r.hkd ≤ 100000) := by
  have h200 : cap200Rows.all (fun r =>
      decide (1 ≤ r.level ∧ r.level ≤ 6 ∧ 2000 ≤ r.hkd ∧ r.hkd ≤ 100000)) = true := by decide +kernel
  have h210 : cap210Rows.all (fun r =>
      decide (r.level = 1 ∧ r.hkd = 2000)) = true := by decide +kernel
  have h221 : cap221Rows.all (fun r =>
      decide (1 ≤ r.level ∧ r.level ≤ 6 ∧ 2000 ≤ r.hkd ∧ r.hkd ≤ 100000)) = true := by decide +kernel
  have h227 : cap227Rows.all (fun r =>
      decide (1 ≤ r.level ∧ r.level ≤ 3 ∧ 2000 ≤ r.hkd ∧ r.hkd ≤ 10000)) = true := by decide +kernel
  have h455 : cap455Rows.all (fun r =>
      decide (5 ≤ r.level ∧ r.level ≤ 6 ∧ 50000 ≤ r.hkd ∧ r.hkd ≤ 100000)) = true := by decide +kernel
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro r hr; exact of_decide_eq_true (List.all_eq_true.mp h200 r hr)
  · intro r hr; exact of_decide_eq_true (List.all_eq_true.mp h210 r hr)
  · intro r hr; exact of_decide_eq_true (List.all_eq_true.mp h221 r hr)
  · intro r hr; exact of_decide_eq_true (List.all_eq_true.mp h227 r hr)
  · intro r hr; exact of_decide_eq_true (List.all_eq_true.mp h455 r hr)

/-! ## 4. Cue partition and cue × level matrix · 語境標記劃分與級數矩陣 -/

def countCueIn (rs : List Occurrence) (c : Cue) : Nat :=
  (rs.filter fun r => r.cue == c).length

def countCue (c : Cue) : Nat :=
  countCueIn criminalRows c

def countCueLevel (c : Cue) (lvl : Nat) : Nat :=
  (criminalRows.filter fun r => r.cue == c && r.level == lvl).length

theorem criminal_cue_partition :
    [.liability, .context, .prescription].map countCue = [28, 11, 1] ∧
    ([.liability, .context, .prescription].map countCue).sum = 40 ∧
    [.liability, .context, .prescription].map (countCueIn cap200Rows) = [10, 6, 1] ∧
    [.liability, .context, .prescription].map (countCueIn cap210Rows) = [2, 0, 0] ∧
    [.liability, .context, .prescription].map (countCueIn cap221Rows) = [7, 1, 0] ∧
    [.liability, .context, .prescription].map (countCueIn cap227Rows) = [3, 1, 0] ∧
    [.liability, .context, .prescription].map (countCueIn cap455Rows) = [6, 3, 0] := by
  decide +kernel

theorem criminal_cue_level_matrix :
    [1, 2, 3, 4, 5, 6].map (countCueLevel .liability) = [7, 2, 7, 0, 7, 5] ∧
    [1, 2, 3, 4, 5, 6].map (countCueLevel .context) = [1, 3, 2, 2, 1, 2] ∧
    [1, 2, 3, 4, 5, 6].map (countCueLevel .prescription) = [0, 1, 0, 0, 0, 0] := by
  decide +kernel

theorem criminal_ends_with_b_context_split :
    (criminalRows.filter fun r => endsWithB r.source).length = 3 ∧
    (criminalRows.filter fun r => r.cue == .context && !endsWithB r.source).length = 8 ∧
    (∀ r ∈ criminalRows, endsWithB r.source = true →
      r.cue = .context ∧ r.flags = "custody,mode,qualification") := by
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  have hall : criminalRows.all (fun r =>
      decide (endsWithB r.source = true →
        r.cue = .context ∧ r.flags = "custody,mode,qualification")) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

theorem criminal_single_prescription_witness :
    ∀ r ∈ criminalRows,
      (r.cue = .prescription ↔ r.chapter = "200" ∧ r.source = "s23_2") ∧
      (r.cue = .prescription →
        r.level = 2 ∧ r.hkd = 5000 ∧ r.flags = "custody,rulemaking") := by
  have hall : criminalRows.all (fun r =>
      decide ((r.cue = .prescription ↔ r.chapter = "200" ∧ r.source = "s23_2") ∧
        (r.cue = .prescription →
          r.level = 2 ∧ r.hkd = 5000 ∧ r.flags = "custody,rulemaking"))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

/-! ## 5. Section-flag tokens, combos and structural invariants · 條文標記詞彙與組合劃分 -/

def criminalFlagTokens : List String :=
  ["custody", "mode", "qualification", "rulemaking"]

def criminalFlagCombos : List String := [
  "-",
  "custody",
  "custody,mode",
  "custody,mode,qualification",
  "custody,qualification",
  "custody,rulemaking",
  "mode,qualification"]

def countFlagToken (tok : String) : Nat :=
  (criminalRows.filter fun r => hasFlag tok r).length

def countFlagCombo (combo : String) : Nat :=
  (criminalRows.filter fun r => r.flags == combo).length

theorem criminal_flag_token_dictionary_complete :
    criminalFlagTokens.Nodup ∧
    countFlagToken "continuing" = 0 ∧
    countFlagToken "repeat" = 0 ∧
    (∀ r ∈ criminalRows, ∀ t ∈ flagTokens r.flags, t ∈ criminalFlagTokens) := by
  refine ⟨by decide, by decide +kernel, by decide +kernel, ?_⟩
  have hall : criminalRows.all (fun r =>
      (flagTokens r.flags).all fun t => criminalFlagTokens.elem t) = true := by
    decide +kernel
  intro r hr t ht
  exact List.elem_iff.mp (List.all_eq_true.mp (List.all_eq_true.mp hall r hr) t ht)

theorem criminal_flag_token_counts :
    criminalFlagTokens.map countFlagToken = [37, 24, 21, 1] ∧
    countFlagCombo "-" = 1 := by
  decide +kernel

theorem criminal_flag_combo_partition :
    criminalFlagCombos.Nodup ∧
    criminalFlagCombos.map countFlagCombo = [1, 6, 11, 11, 8, 1, 2] ∧
    (criminalFlagCombos.map countFlagCombo).sum = 40 ∧
    (∀ r ∈ criminalRows, r.flags ∈ criminalFlagCombos) := by
  refine ⟨by decide, by decide +kernel, by decide +kernel, ?_⟩
  have hall : criminalRows.all (fun r => criminalFlagCombos.elem r.flags) = true := by
    decide +kernel
  intro r hr
  exact List.elem_iff.mp (List.all_eq_true.mp hall r hr)

theorem criminal_flag_structural_implications :
    ∀ r ∈ criminalRows,
      (r.flags = "-" ↔ r.chapter = "210" ∧ r.source = "s25") ∧
      (hasFlag "rulemaking" r = true ↔ r.cue = .prescription) ∧
      (hasFlag "custody" r = false ↔
        (r.chapter = "210" ∧ r.source = "s25") ∨
        (r.chapter = "227" ∧ (r.source = "s59_d" ∨ r.source = "s59_e"))) ∧
      (hasFlag "custody" r = false → r.cue = .liability ∧ r.level = 1) ∧
      (r.cue = .context → hasFlag "custody" r = true) ∧
      (r.level = 4 → r.chapter = "200" ∧ r.cue = .context ∧ r.flags = "custody,mode") := by
  have hall : criminalRows.all (fun r =>
      decide ((r.flags = "-" ↔ r.chapter = "210" ∧ r.source = "s25") ∧
        (hasFlag "rulemaking" r = true ↔ r.cue = .prescription) ∧
        (hasFlag "custody" r = false ↔
          (r.chapter = "210" ∧ r.source = "s25") ∨
          (r.chapter = "227" ∧ (r.source = "s59_d" ∨ r.source = "s59_e"))) ∧
        (hasFlag "custody" r = false → r.cue = .liability ∧ r.level = 1) ∧
        (r.cue = .context → hasFlag "custody" r = true) ∧
        (r.level = 4 → r.chapter = "200" ∧ r.cue = .context ∧ r.flags = "custody,mode"))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

/-! ## 6. Sound and complete key lookup · 鍵值檢索健全性與完備性 -/

def findByKey (ch src : String) (ord : Nat) : Option Occurrence :=
  criminalRows.find? (fun r => r.chapter == ch && r.source == src && r.ordinal == ord)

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

theorem findByKey_sound (ch src : String) (ord : Nat) (r : Occurrence)
    (h : findByKey ch src ord = some r) :
    r ∈ criminalRows ∧ r.chapter = ch ∧ r.source = src ∧ r.ordinal = ord := by
  have hm := List.mem_of_find?_eq_some h
  have hp := List.find?_some h
  simp only [Bool.and_eq_true, beq_iff_eq] at hp
  exact ⟨hm, hp.1.1, hp.1.2, hp.2⟩

theorem findByKey_complete (r : Occurrence) (hr : r ∈ criminalRows) :
    findByKey r.chapter r.source r.ordinal = some r := by
  have heq : (fun y : Occurrence => y.chapter == r.chapter && y.source == r.source && y.ordinal == r.ordinal) =
      (fun y : Occurrence => (y.chapter, y.source, y.ordinal) == (r.chapter, r.source, r.ordinal)) := by
    funext y
    apply Bool.eq_iff_iff.mpr
    simp only [Bool.and_eq_true, beq_iff_eq, Prod.mk.injEq, and_assoc]
  unfold findByKey
  rw [heq]
  exact find?_eq_some_of_mem_nodup criminal_keys_nodup.1 hr

theorem findByKey_none_iff (ch src : String) (ord : Nat) :
    findByKey ch src ord = none ↔
      ∀ r ∈ criminalRows, ¬(r.chapter = ch ∧ r.source = src ∧ r.ordinal = ord) := by
  unfold findByKey
  rw [List.find?_eq_none]
  constructor
  · intro h r hr ⟨hch, hsrc, hord⟩
    have hp : (r.chapter == ch && r.source == src && r.ordinal == ord) = true := by
      simp [hch, hsrc, hord]
    exact h r hr hp
  · intro h r hr hp
    simp only [Bool.and_eq_true, beq_iff_eq] at hp
    exact h r hr ⟨hp.1.1, hp.1.2, hp.2⟩

/-! ## 7. Cross-ledger alignment with `HKLaw.AppointmentsData` · 與委任權力快照跨帳冊核對 -/

def criminalAppointments : List Appointments.Row :=
  Appointments.Snapshot.rows.filter (fun r => isCriminalChapter r.loc.chapter)

theorem criminal_appointments_exact :
    criminalAppointments = [Appointments.Snapshot.cap200_s159AAL_7] ∧
    criminalAppointments.length = 1 := by
  decide +kernel

theorem cap200_appointment_fields_and_mandate :
    Appointments.Snapshot.cap200_s159AAL_7.loc = ⟨"200", "2026-11-16", "s159AAL_7", 1203, 1202⟩ ∧
    Appointments.Snapshot.cap200_s159AAL_7.actorEN = "Secretary for Justice" ∧
    Appointments.Snapshot.cap200_s159AAL_7.actorTC = "律政司司長" ∧
    Appointments.Snapshot.cap200_s159AAL_7.en = .may ∧
    Appointments.Snapshot.cap200_s159AAL_7.tc = .ke ∧
    Appointments.Snapshot.cap200_s159AAL_7.objectEN = .person ∧
    Appointments.Snapshot.cap200_s159AAL_7.objectTC = .person ∧
    Appointments.Snapshot.cap200_s159AAL_7.hintEN = .unmarked ∧
    Appointments.Snapshot.cap200_s159AAL_7.hintTC = .unmarked ∧
    Appointments.Snapshot.cap200_s159AAL_7.maxYearsEN = none ∧
    Appointments.Snapshot.cap200_s159AAL_7.maxYearsTC = none ∧
    Appointments.Snapshot.cap200_s159AAL_7.mandate = some .authority := by
  decide +kernel

theorem cap200_appointment_edition_matches_fines :
    ∀ f ∈ cap200Rows,
      Appointments.Snapshot.cap200_s159AAL_7.loc.chapter = f.chapter ∧
      Appointments.Snapshot.cap200_s159AAL_7.loc.version = f.version := by
  have ha := cap200_appointment_fields_and_mandate.1
  have h200 := criminal_chapter_editions_and_ordinals.1
  intro f hf
  have hok := List.all_eq_true.mp h200 f hf
  simp only [Bool.and_eq_true, beq_iff_eq] at hok
  exact ⟨(congrArg (·.chapter) ha).trans hok.1.1.symm,
         (congrArg (·.version) ha).trans hok.1.2.symm⟩

theorem cap200_appointment_section_disjoint :
    ∀ f ∈ cap200Rows,
      Appointments.Snapshot.cap200_s159AAL_7.loc.printed ≠ f.source ∧
      sourcePrefix Appointments.Snapshot.cap200_s159AAL_7.loc.printed ≠ sourcePrefix f.source := by
  have hall : cap200Rows.all (fun f =>
      decide (Appointments.Snapshot.cap200_s159AAL_7.loc.printed ≠ f.source ∧
        sourcePrefix Appointments.Snapshot.cap200_s159AAL_7.loc.printed ≠ sourcePrefix f.source)) = true := by
    decide +kernel
  intro f hf
  exact of_decide_eq_true (List.all_eq_true.mp hall f hf)

theorem cap200_appointment_s159_neighbor :
    (cap200Rows.filter fun f => startsWithS159 f.source).map (fun f =>
      (f.source, f.level, f.hkd, f.cue, f.flags)) =
      [("s159AAO_2", 6, 100000, .liability, "custody,mode,qualification")] ∧
    sourcePrefix Appointments.Snapshot.cap200_s159AAL_7.loc.printed ≠ sourcePrefix "s159AAO_2" := by
  decide +kernel

end HKLaw.CriminalFlagshipLedger
