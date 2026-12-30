import HKLaw.AppointedDaysData
import HKLaw.FineData

/-!
# Property and immigration flagship ordinances: cross-ledger summary · 物業及入境旗艦條例跨帳冊核對

Cross-checks four principal Hong Kong ordinances across two snapshot ledgers
(release `a06088fd2679d2bf48262ac6`) without duplicating any row literal:

* `Cap. 344` — *Building Management Ordinance* · 《建築物管理條例》 (`2025-07-13`
  edition): `15` matched Schedule 8 fine mentions in `HKLaw.Fines.Snapshot`
  (`batch021`, `0` withheld in `results/fines.json`) and `1` heading entry
  (`0` rule entries) in `HKLaw.AppointedDays.Snapshot`.
* `Cap. 115` — *Immigration Ordinance* · 《入境條例》 (`2025-08-24` edition):
  `13` matched Schedule 8 fine mentions in `HKLaw.Fines.Snapshot` (`2` in
  `batch002` + `11` in `batch003`, `0` withheld in `results/fines.json`) and
  `1` heading entry (`0` rule entries) in `HKLaw.AppointedDays.Snapshot`.
  Note: `HKLaw/Appeal.lean` models `Cap. 115 ss. 37ZR–37ZT` only; none of the
  `13` fine locations in this ledger fall under `s37Z*`, so there is zero
  overlap with `HKLaw.Appeal`.
* `Cap. 219` — *Conveyancing and Property Ordinance* · 《物業轉易及財產條例》
  (`2018-12-13` edition): `0` matched Schedule 8 level 1–6 rows in
  `HKLaw.Fines.Snapshot` (`0` withheld in `results/fines.json`, verified
  globally across all 73 `Fines.Snapshot.blocks`) and `19` entries in
  `HKLaw.AppointedDays.Snapshot` (`1` heading + `18` `cap219_mark_*`
  comparison rules).
* `Cap. 347` — *Limitation Ordinance* · 《時效條例》 (`2020-07-09` edition):
  `0` matched Schedule 8 level 1–6 rows in `HKLaw.Fines.Snapshot` (`0`
  withheld in `results/fines.json`, verified globally across all 73
  `Fines.Snapshot.blocks`) and `2` entries in `HKLaw.AppointedDays.Snapshot`
  (`1` heading + `1` `cap347_mark_s38_4_a` comparison rule).

No verbatim statutory text from any of the four ordinances is reproduced here.
Official bilingual texts (Department of Justice, Hong Kong e-Legislation, via
DATA.GOV.HK; intellectual property rights remain with the HKSAR Government and
relevant organisations):
* Cap. 344: https://www.elegislation.gov.hk/hk/cap344!en · https://www.elegislation.gov.hk/hk/cap344!zh-Hant-HK
* Cap. 115: https://www.elegislation.gov.hk/hk/cap115!en · https://www.elegislation.gov.hk/hk/cap115!zh-Hant-HK
* Cap. 219: https://www.elegislation.gov.hk/hk/cap219!en · https://www.elegislation.gov.hk/hk/cap219!zh-Hant-HK
* Cap. 347: https://www.elegislation.gov.hk/hk/cap347!en · https://www.elegislation.gov.hk/hk/cap347!zh-Hant-HK
* Cap. 221 Schedule 8: https://www.elegislation.gov.hk/hk/cap221/sch8!en · https://www.elegislation.gov.hk/hk/cap221/sch8!zh-Hant-HK

Caveat: these theorems verify only the extracted snapshot rows, their Schedule 8
lookup amounts, lexical cues, section-wide flag tokens, and appointed-days
heading/comparison records for the four principal ordinances (excluding
subsidiary legislation). Outside these four principal-ordinance slices lie:
* direct HK-dollar fines (including major `Cap. 115` offences),
* daily continuing-offence rates (e.g., alongside `Cap. 344 s. 40B(2)`),
* custodial-only penalties,
* schedules, tables, notes, definitions, and marked quotations, and
* subsidiary chapters (notably `115M`, `115Q`, and `344B`, which carry their
  own `HKLaw.FineData` rows).
`sumHkd` (`397000` / `600000` / `997000`) is a ledger checksum only — never an
offence count or a sum payable (see `docs/FINES.md`). For
`HKLaw.AppointedDaysData`, local comparison rules depend on editorial-note
extraction limits and do not establish the identity of a referenced enactment,
the underlying event, the remainder of a clause, or the legal authority of an
editorial note (see `docs/APPOINTED-DAYS.md`). These theorems do not establish
offence elements, guilt, defences, commencement validity, statutory
interpretation, or sentencing discretion.
-/

namespace HKLaw.PropertyImmigLedger

open HKLaw.Fines
open HKLaw.Fines.Snapshot
open HKLaw.AppointedDays

set_option maxRecDepth 8192
set_option maxHeartbeats 8000000

def snapshotRelease : String := "a06088fd2679d2bf48262ac6"

def cap344Chapter : String := "344"
def cap115Chapter : String := "115"
def cap219Chapter : String := "219"
def cap347Chapter : String := "347"

def allChapters : List String :=
  [cap344Chapter, cap115Chapter, cap219Chapter, cap347Chapter]

def cap344FineEdition : String := "2025-07-13"
def cap115FineEdition : String := "2025-08-24"

def cap344DateEdition : Nat := 20250713
def cap115DateEdition : Nat := 20250824
def cap219DateEdition : Nat := 20181213
def cap347DateEdition : Nat := 20200709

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
  if flags == "" || flags == "-" then []
  else ((splitCommaChars flags.toList).filter fun cs => !cs.isEmpty).map String.ofList

def hasFlag (token : String) (r : Occurrence) : Bool :=
  (flagTokens r.flags).elem token

def isPrefixChars (pre cs : List Char) : Bool :=
  cs.take pre.length == pre

def endsWithChars (suffix cs : List Char) : Bool :=
  cs.reverse.take suffix.length == suffix.reverse

def endsWithB (s : String) : Bool :=
  endsWithChars ['_', 'b'] s.toList

def startsWithS37Z (s : String) : Bool :=
  isPrefixChars ['s', '3', '7', 'Z'] s.toList

/-! ## 2. Fine-ledger derivation from `HKLaw.FineData` · 由罰款快照導出 -/

def cap344Rows : List Occurrence :=
  batch021.rows.filter fun r => r.chapter == cap344Chapter

def cap115Batch002Rows : List Occurrence :=
  batch002.rows.filter fun r => r.chapter == cap115Chapter

def cap115Batch003Rows : List Occurrence :=
  batch003.rows.filter fun r => r.chapter == cap115Chapter

def cap115Rows : List Occurrence :=
  cap115Batch002Rows ++ cap115Batch003Rows

def propertyImmigFineRows : List Occurrence :=
  cap344Rows ++ cap115Rows

private def blockChapterCount (b : Block) (cap : String) : Nat :=
  (b.rows.filter fun r => r.chapter == cap).length

theorem fine_block_counts :
    blockChapterCount batch001 cap115Chapter = 0 ∧
    cap115Batch002Rows.length = 2 ∧
    cap115Batch003Rows.length = 11 ∧
    blockChapterCount batch004 cap115Chapter = 0 ∧
    blockChapterCount batch020 cap344Chapter = 0 ∧
    cap344Rows.length = 15 ∧
    blockChapterCount batch022 cap344Chapter = 0 ∧
    cap115Rows.length = 13 ∧
    propertyImmigFineRows.length = 28 := by
  decide +kernel

theorem fine_adjacent_blocks_clean :
    ([batch001, batch004, batch020, batch022].all fun b =>
      allChapters.all fun cap => blockChapterCount b cap == 0) = true ∧
    ([batch002, batch003, batch021].all fun b =>
      [cap219Chapter, cap347Chapter].all fun cap => blockChapterCount b cap == 0) = true ∧
    blockChapterCount batch010 cap219Chapter = 0 ∧
    blockChapterCount batch022 cap347Chapter = 0 ∧
    blockChapterCount batch002 cap344Chapter = 0 ∧
    blockChapterCount batch003 cap344Chapter = 0 ∧
    blockChapterCount batch021 cap115Chapter = 0 := by
  decide +kernel

private theorem blocks_eq_three_chunks :
    Fines.Snapshot.blocks =
      Fines.Snapshot.blocks.take 25 ++
      ((Fines.Snapshot.blocks.drop 25).take 25 ++
      Fines.Snapshot.blocks.drop 50) := by
  have h50 : (Fines.Snapshot.blocks.drop 25).drop 25 = Fines.Snapshot.blocks.drop 50 := by
    exact List.drop_drop
  rw [← h50, List.take_append_drop, List.take_append_drop]

private theorem blocks_chunk1_chapter_counts :
    ((Fines.Snapshot.blocks.take 25).map (fun b =>
      (b.rows.filter fun r => r.chapter == cap344Chapter).length)).sum = 15 ∧
    ((Fines.Snapshot.blocks.take 25).map (fun b =>
      (b.rows.filter fun r => r.chapter == cap115Chapter).length)).sum = 13 := by
  decide +kernel

private theorem blocks_chunk2_chapter_counts :
    (((Fines.Snapshot.blocks.drop 25).take 25).map (fun b =>
      (b.rows.filter fun r => r.chapter == cap344Chapter).length)).sum = 0 ∧
    (((Fines.Snapshot.blocks.drop 25).take 25).map (fun b =>
      (b.rows.filter fun r => r.chapter == cap115Chapter).length)).sum = 0 := by
  decide +kernel

private theorem blocks_chunk3_chapter_counts :
    ((Fines.Snapshot.blocks.drop 50).map (fun b =>
      (b.rows.filter fun r => r.chapter == cap344Chapter).length)).sum = 0 ∧
    ((Fines.Snapshot.blocks.drop 50).map (fun b =>
      (b.rows.filter fun r => r.chapter == cap115Chapter).length)).sum = 0 := by
  decide +kernel

theorem fine_global_chapter_counts :
    (Fines.Snapshot.blocks.map (fun b =>
      (b.rows.filter fun r => r.chapter == cap344Chapter).length)).sum = 15 ∧
    (Fines.Snapshot.blocks.map (fun b =>
      (b.rows.filter fun r => r.chapter == cap115Chapter).length)).sum = 13 := by
  constructor
  · rw [blocks_eq_three_chunks, List.map_append, List.map_append,
      List.sum_append, List.sum_append,
      blocks_chunk1_chapter_counts.1, blocks_chunk2_chapter_counts.1,
      blocks_chunk3_chapter_counts.1]
  · rw [blocks_eq_three_chunks, List.map_append, List.map_append,
      List.sum_append, List.sum_append,
      blocks_chunk1_chapter_counts.2, blocks_chunk2_chapter_counts.2,
      blocks_chunk3_chapter_counts.2]

theorem fine_metadata_and_uniqueness :
    cap344Rows.all (fun r =>
      r.chapter == cap344Chapter &&
      r.version == cap344FineEdition &&
      r.ordinal == 1) = true ∧
    cap115Rows.all (fun r =>
      r.chapter == cap115Chapter &&
      r.version == cap115FineEdition &&
      r.ordinal == 1) = true ∧
    (cap344Rows.map Occurrence.source).Nodup ∧
    (cap115Rows.map Occurrence.source).Nodup ∧
    (propertyImmigFineRows.map fun r => (r.chapter, r.source, r.ordinal)).Nodup ∧
    (cap115Batch002Rows.all fun r =>
      !(cap115Batch003Rows.map Occurrence.source).elem r.source) = true ∧
    (cap344Rows.all fun r =>
      !(cap115Rows.map Occurrence.source).elem r.source) = true := by
  decide +kernel

theorem cap115_disjoint_from_appeal_scope :
    ∀ r ∈ cap115Rows, startsWithS37Z r.source = false := by
  have hall : cap115Rows.all (fun r => !startsWithS37Z r.source) = true := by
    decide +kernel
  intro r hr
  have h := List.all_eq_true.mp hall r hr
  cases hb : startsWithS37Z r.source <;> simp_all

/-! ## 3. Schedule 8 scale agreement and level histograms · 第 221 章附表 8 款額與級數分布 -/

theorem fine_row_in_source_block (r : Occurrence) (hr : r ∈ propertyImmigFineRows) :
    r ∈ batch021.rows ∨ r ∈ batch002.rows ∨ r ∈ batch003.rows := by
  rw [propertyImmigFineRows, List.mem_append] at hr
  rcases hr with h344 | h115
  · exact Or.inl (List.mem_filter.mp h344).1
  · rw [cap115Rows, List.mem_append] at h115
    rcases h115 with h02 | h03
    · exact Or.inr (Or.inl (List.mem_filter.mp h02).1)
    · exact Or.inr (Or.inr (List.mem_filter.mp h03).1)

theorem fine_schedule8_sound (r : Occurrence) (hr : r ∈ propertyImmigFineRows) :
    0 < r.ordinal ∧ Fines.amount r.level = some r.hkd := by
  rcases fine_row_in_source_block r hr with h21 | h02 | h03
  · exact Fines.Block.sound batch021 r h21
  · exact Fines.Block.sound batch002 r h02
  · exact Fines.Block.sound batch003 r h03

def countLevel (rows : List Occurrence) (lvl : Nat) : Nat :=
  (rows.filter fun r => r.level == lvl).length

/-- Ledger checksum over matched Schedule 8 rows only; never an offence count
or a sum payable (see `docs/FINES.md`). -/
def sumHkd (rows : List Occurrence) : Nat :=
  (rows.map Occurrence.hkd).sum

theorem fine_level_histograms_and_totals :
    [1, 2, 3, 4, 5, 6].map (countLevel cap344Rows) = [1, 0, 2, 9, 3, 0] ∧
    [1, 2, 3, 4, 5, 6].map (countLevel cap115Rows) = [0, 3, 1, 1, 5, 3] ∧
    [1, 2, 3, 4, 5, 6].map (countLevel propertyImmigFineRows) = [1, 3, 3, 10, 8, 3] ∧
    ([1, 2, 3, 4, 5, 6].map (countLevel propertyImmigFineRows)).sum = 28 ∧
    sumHkd cap344Rows = 397000 ∧
    sumHkd cap115Rows = 600000 ∧
    sumHkd propertyImmigFineRows = 997000 := by
  decide +kernel

theorem cap344_level_and_hkd_bounds :
    ∀ r ∈ cap344Rows,
      1 ≤ r.level ∧ r.level ≤ 5 ∧ r.level ≠ 2 ∧ 2000 ≤ r.hkd ∧ r.hkd ≤ 50000 := by
  have hall : cap344Rows.all (fun r =>
      decide (1 ≤ r.level ∧ r.level ≤ 5 ∧ r.level ≠ 2 ∧ 2000 ≤ r.hkd ∧ r.hkd ≤ 50000)) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

theorem cap115_level_and_hkd_bounds :
    ∀ r ∈ cap115Rows,
      2 ≤ r.level ∧ r.level ≤ 6 ∧ 5000 ≤ r.hkd ∧ r.hkd ≤ 100000 := by
  have hall : cap115Rows.all (fun r =>
      decide (2 ≤ r.level ∧ r.level ≤ 6 ∧ 5000 ≤ r.hkd ∧ r.hkd ≤ 100000)) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

theorem cap344_single_level1_witness :
    ∀ r ∈ cap344Rows,
      (r.level = 1 ↔ r.source = "s11_3") ∧
      (r.source = "s11_3" →
        r.hkd = 2000 ∧ r.cue = .liability ∧ r.flags = "qualification") := by
  have hall : cap344Rows.all (fun r =>
      decide ((r.level = 1 ↔ r.source = "s11_3") ∧
        (r.source = "s11_3" →
          r.hkd = 2000 ∧ r.cue = .liability ∧ r.flags = "qualification"))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

/-! ## 4. Cue partition and cue × level matrix · 語境標記劃分與級數交叉表 -/

def countCue (rows : List Occurrence) (c : Cue) : Nat :=
  (rows.filter fun r => r.cue == c).length

def countCueLevel (rows : List Occurrence) (c : Cue) (lvl : Nat) : Nat :=
  (rows.filter fun r => r.cue == c && r.level == lvl).length

theorem fine_cue_partitions :
    [.liability, .context, .prescription].map (countCue cap344Rows) = [15, 0, 0] ∧
    [.liability, .context, .prescription].map (countCue cap115Rows) = [10, 3, 0] ∧
    [.liability, .context, .prescription].map (countCue propertyImmigFineRows) = [25, 3, 0] ∧
    ([.liability, .context, .prescription].map (countCue propertyImmigFineRows)).sum = 28 := by
  decide +kernel

theorem fine_cue_level_matrices :
    [1, 2, 3, 4, 5, 6].map (countCueLevel cap344Rows .liability) = [1, 0, 2, 9, 3, 0] ∧
    [1, 2, 3, 4, 5, 6].map (countCueLevel cap344Rows .context) = [0, 0, 0, 0, 0, 0] ∧
    [1, 2, 3, 4, 5, 6].map (countCueLevel cap115Rows .liability) = [0, 2, 1, 1, 5, 1] ∧
    [1, 2, 3, 4, 5, 6].map (countCueLevel cap115Rows .context) = [0, 1, 0, 0, 0, 2] ∧
    [1, 2, 3, 4, 5, 6].map (countCueLevel propertyImmigFineRows .prescription) = [0, 0, 0, 0, 0, 0] := by
  decide +kernel

theorem cap115_context_classification :
    ∀ r ∈ cap115Rows,
      (r.cue = .context ↔ r.source = "s13H_7" ∨ r.source = "s42_4_b" ∨ r.source = "s6A_4") ∧
      (r.cue = .context ∧ endsWithB r.source = false ↔
        r.source = "s13H_7" ∨ r.source = "s6A_4") ∧
      (endsWithB r.source = true ↔ r.source = "s42_4_b") := by
  have hall : cap115Rows.all (fun r =>
      decide ((r.cue = .context ↔ r.source = "s13H_7" ∨ r.source = "s42_4_b" ∨ r.source = "s6A_4") ∧
        (r.cue = .context ∧ endsWithB r.source = false ↔
          r.source = "s13H_7" ∨ r.source = "s6A_4") ∧
        (endsWithB r.source = true ↔ r.source = "s42_4_b"))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

theorem fine_no_prescription_cues :
    ∀ r ∈ propertyImmigFineRows, r.cue ≠ .prescription := by
  have hall : propertyImmigFineRows.all (fun r => r.cue != .prescription) = true := by
    decide +kernel
  intro r hr
  exact bne_iff_ne.mp (List.all_eq_true.mp hall r hr)

/-! ## 5. Section-flag tokens, combos and structural invariants · 條文標記詞彙與組合不變量 -/

def fineFlagTokens : List String :=
  ["continuing", "custody", "mode", "qualification", "rulemaking"]

def cap344FlagCombos : List String := [
  "-",
  "continuing,qualification",
  "custody",
  "qualification"]

def cap115FlagCombos : List String := [
  "-",
  "custody",
  "custody,mode,qualification",
  "custody,qualification",
  "custody,rulemaking",
  "qualification",
  "rulemaking"]

def combinedFlagCombos : List String := [
  "-",
  "continuing,qualification",
  "custody",
  "custody,mode,qualification",
  "custody,qualification",
  "custody,rulemaking",
  "qualification",
  "rulemaking"]

def countFlagToken (rows : List Occurrence) (tok : String) : Nat :=
  (rows.filter fun r => hasFlag tok r).length

def countFlagCombo (rows : List Occurrence) (combo : String) : Nat :=
  (rows.filter fun r => r.flags == combo).length

theorem fine_flag_token_dictionary_and_counts :
    fineFlagTokens.Nodup ∧
    countFlagToken propertyImmigFineRows "repeat" = 0 ∧
    fineFlagTokens.map (countFlagToken cap344Rows) = [1, 1, 0, 12, 0] ∧
    fineFlagTokens.map (countFlagToken cap115Rows) = [0, 10, 2, 7, 2] ∧
    fineFlagTokens.map (countFlagToken propertyImmigFineRows) = [1, 11, 2, 19, 2] ∧
    (∀ r ∈ propertyImmigFineRows, ∀ t ∈ flagTokens r.flags, t ∈ fineFlagTokens) := by
  refine ⟨by decide, by decide +kernel, by decide +kernel, by decide +kernel,
    by decide +kernel, ?_⟩
  have hall : propertyImmigFineRows.all (fun r =>
      (flagTokens r.flags).all fun t => fineFlagTokens.elem t) = true := by
    decide +kernel
  intro r hr t ht
  exact List.elem_iff.mp (List.all_eq_true.mp (List.all_eq_true.mp hall r hr) t ht)

theorem fine_flag_combo_partitions :
    cap344FlagCombos.Nodup ∧
    cap344FlagCombos.map (countFlagCombo cap344Rows) = [2, 1, 1, 11] ∧
    (cap344FlagCombos.map (countFlagCombo cap344Rows)).sum = 15 ∧
    (∀ r ∈ cap344Rows, r.flags ∈ cap344FlagCombos) ∧
    cap115FlagCombos.Nodup ∧
    cap115FlagCombos.map (countFlagCombo cap115Rows) = [1, 3, 2, 4, 1, 1, 1] ∧
    (cap115FlagCombos.map (countFlagCombo cap115Rows)).sum = 13 ∧
    (∀ r ∈ cap115Rows, r.flags ∈ cap115FlagCombos) ∧
    combinedFlagCombos.Nodup ∧
    combinedFlagCombos.map (countFlagCombo propertyImmigFineRows) = [3, 1, 4, 2, 4, 1, 12, 1] ∧
    (combinedFlagCombos.map (countFlagCombo propertyImmigFineRows)).sum = 28 ∧
    (∀ r ∈ propertyImmigFineRows, r.flags ∈ combinedFlagCombos) := by
  have h344 : cap344Rows.all (fun r => cap344FlagCombos.elem r.flags) = true := by
    decide +kernel
  have h115 : cap115Rows.all (fun r => cap115FlagCombos.elem r.flags) = true := by
    decide +kernel
  have hall : propertyImmigFineRows.all (fun r => combinedFlagCombos.elem r.flags) = true := by
    decide +kernel
  refine ⟨by decide, by decide +kernel, by decide +kernel, ?_,
    by decide, by decide +kernel, by decide +kernel, ?_,
    by decide, by decide +kernel, by decide +kernel, ?_⟩
  · intro r hr; exact List.elem_iff.mp (List.all_eq_true.mp h344 r hr)
  · intro r hr; exact List.elem_iff.mp (List.all_eq_true.mp h115 r hr)
  · intro r hr; exact List.elem_iff.mp (List.all_eq_true.mp hall r hr)

theorem fine_flag_structural_invariants :
    (∀ r ∈ cap344Rows,
      (hasFlag "continuing" r = true ↔ r.source = "s40B_2") ∧
      (hasFlag "custody" r = true ↔ r.source = "s36")) ∧
    (∀ r ∈ cap115Rows,
      (hasFlag "rulemaking" r = true ↔ r.source = "s13H_7" ∨ r.source = "s6A_4") ∧
      (hasFlag "rulemaking" r = true → r.cue = .context ∧ (r.level = 2 ∨ r.level = 6)) ∧
      (hasFlag "mode" r = true ↔ r.source = "s38_1" ∨ r.source = "s42_4_b") ∧
      (hasFlag "mode" r = true → hasFlag "custody" r = true ∧ hasFlag "qualification" r = true)) := by
  have h344 : cap344Rows.all (fun r =>
      decide ((hasFlag "continuing" r = true ↔ r.source = "s40B_2") ∧
        (hasFlag "custody" r = true ↔ r.source = "s36"))) = true := by
    decide +kernel
  have h115 : cap115Rows.all (fun r =>
      decide ((hasFlag "rulemaking" r = true ↔ r.source = "s13H_7" ∨ r.source = "s6A_4") ∧
        (hasFlag "rulemaking" r = true → r.cue = .context ∧ (r.level = 2 ∨ r.level = 6)) ∧
        (hasFlag "mode" r = true ↔ r.source = "s38_1" ∨ r.source = "s42_4_b") ∧
        (hasFlag "mode" r = true →
          hasFlag "custody" r = true ∧ hasFlag "qualification" r = true))) = true := by
    decide +kernel
  constructor
  · intro r hr; exact of_decide_eq_true (List.all_eq_true.mp h344 r hr)
  · intro r hr; exact of_decide_eq_true (List.all_eq_true.mp h115 r hr)

/-! ## 6. Verified fine lookups · 罰款紀錄查詢之健全性與完備性 -/

private theorem find?_eq_some_of_mem_nodup {α β : Type} [DecidableEq β]
    {key : α → β} {xs : List α} (hnd : (xs.map key).Nodup)
    {x : α} (hx : x ∈ xs) :
    xs.find? (fun y => key y == key x) = some x := by
  induction xs with
  | nil => cases hx
  | cons a rest ih =>
    simp only [List.map_cons, List.nodup_cons, List.mem_map] at hnd
    simp only [List.find?_cons]
    rcases List.mem_cons.mp hx with rfl | hmem
    · simp
    · have hne : key a ≠ key x := fun heq => hnd.1 ⟨x, hmem, heq.symm⟩
      have hbeq : (key a == key x) = false := beq_false_of_ne hne
      rw [hbeq]
      exact ih hnd.2 hmem

def findFineBySource (cap src : String) : Option Occurrence :=
  propertyImmigFineRows.find? fun r => r.chapter == cap && r.source == src

def findFineByKey (cap src : String) (ord : Nat) : Option Occurrence :=
  propertyImmigFineRows.find? fun r => r.chapter == cap && r.source == src && r.ordinal == ord

theorem findFineBySource_sound (cap src : String) (r : Occurrence)
    (h : findFineBySource cap src = some r) :
    r ∈ propertyImmigFineRows ∧ r.chapter = cap ∧ r.source = src := by
  have hm := List.mem_of_find?_eq_some h
  have hp := List.find?_some h
  simp only [Bool.and_eq_true, beq_iff_eq] at hp
  exact ⟨hm, hp.1, hp.2⟩

theorem findFineByKey_sound (cap src : String) (ord : Nat) (r : Occurrence)
    (h : findFineByKey cap src ord = some r) :
    r ∈ propertyImmigFineRows ∧ r.chapter = cap ∧ r.source = src ∧ r.ordinal = ord := by
  have hm := List.mem_of_find?_eq_some h
  have hp := List.find?_some h
  simp only [Bool.and_eq_true, beq_iff_eq] at hp
  exact ⟨hm, hp.1.1, hp.1.2, hp.2⟩

theorem findFineByKey_complete (r : Occurrence) (hr : r ∈ propertyImmigFineRows) :
    findFineByKey r.chapter r.source r.ordinal = some r := by
  have heq : (fun y : Occurrence =>
      y.chapter == r.chapter && y.source == r.source && y.ordinal == r.ordinal) =
    (fun y : Occurrence => (y.chapter, y.source, y.ordinal) == (r.chapter, r.source, r.ordinal)) := by
    funext y
    apply Bool.eq_iff_iff.mpr
    simp only [Bool.and_eq_true, beq_iff_eq, Prod.mk.injEq]
    exact and_assoc
  unfold findFineByKey
  rw [heq]
  exact find?_eq_some_of_mem_nodup fine_metadata_and_uniqueness.2.2.2.2.1 hr

theorem findFineBySource_none_iff (cap src : String) :
    findFineBySource cap src = none ↔
      ∀ r ∈ propertyImmigFineRows, r.chapter = cap → r.source ≠ src := by
  unfold findFineBySource
  rw [List.find?_eq_none]
  constructor
  · intro h r hr hcap hsrc
    exact h r hr (by simp [hcap, hsrc])
  · intro h r hr hp
    simp only [Bool.and_eq_true, beq_iff_eq] at hp
    exact h r hr hp.1 hp.2

private theorem blocks_chunk1_no_219_347 :
    (Fines.Snapshot.blocks.take 25).all (fun b =>
      b.rows.all fun r => r.chapter != cap219Chapter && r.chapter != cap347Chapter) = true := by
  decide +kernel

private theorem blocks_chunk2_no_219_347 :
    ((Fines.Snapshot.blocks.drop 25).take 25).all (fun b =>
      b.rows.all fun r => r.chapter != cap219Chapter && r.chapter != cap347Chapter) = true := by
  decide +kernel

private theorem blocks_chunk3_no_219_347 :
    (Fines.Snapshot.blocks.drop 50).all (fun b =>
      b.rows.all fun r => r.chapter != cap219Chapter && r.chapter != cap347Chapter) = true := by
  decide +kernel

/-- Neither `Cap. 219` nor `Cap. 347` has any matched Schedule 8 level 1–6 row
anywhere in the 73 blocks of `HKLaw.Fines.Snapshot` (including `batch010`,
where `"219"` sits lexicographically, and `batch022`, where `"347"` sits). -/
theorem cap219_and_cap347_no_snapshot_fines :
    ∀ b ∈ Fines.Snapshot.blocks, ∀ r ∈ b.rows,
      r.chapter ≠ cap219Chapter ∧ r.chapter ≠ cap347Chapter := by
  have hall : Fines.Snapshot.blocks.all (fun b =>
      b.rows.all fun r => r.chapter != cap219Chapter && r.chapter != cap347Chapter) = true := by
    rw [blocks_eq_three_chunks, List.all_append, List.all_append,
      blocks_chunk1_no_219_347, blocks_chunk2_no_219_347, blocks_chunk3_no_219_347]
    rfl
  intro b hb r hr
  have hrow := List.all_eq_true.mp (List.all_eq_true.mp hall b hb) r hr
  simp only [Bool.and_eq_true, bne_iff_ne] at hrow
  exact hrow

/-! ## 7. Appointed-days ledger anchor (`HKLaw.AppointedDaysData`) · 指定日期快照錨定 -/

def headersFor (cap : String) : List Header :=
  AppointedDays.Snapshot.headers.filter fun h => h.chapter == cap

def cap344Headers : List Header := headersFor cap344Chapter
def cap115Headers : List Header := headersFor cap115Chapter
def cap219Headers : List Header := headersFor cap219Chapter
def cap347Headers : List Header := headersFor cap347Chapter

def cap344Rules : List Rule := AppointedDays.Snapshot.bySource cap344Chapter
def cap115Rules : List Rule := AppointedDays.Snapshot.bySource cap115Chapter
def cap219Rules : List Rule := AppointedDays.Snapshot.bySource cap219Chapter
def cap347Rules : List Rule := AppointedDays.Snapshot.bySource cap347Chapter

def cap219ExpectedRules : List Rule := [
  AppointedDays.Snapshot.cap219_mark_s11_1,
  AppointedDays.Snapshot.cap219_mark_s13_5,
  AppointedDays.Snapshot.cap219_mark_s15,
  AppointedDays.Snapshot.cap219_mark_s19_3,
  AppointedDays.Snapshot.cap219_mark_s20_4,
  AppointedDays.Snapshot.cap219_mark_s23A_3,
  AppointedDays.Snapshot.cap219_mark_s31_4,
  AppointedDays.Snapshot.cap219_mark_s35_3,
  AppointedDays.Snapshot.cap219_mark_s44_1,
  AppointedDays.Snapshot.cap219_mark_s44_2,
  AppointedDays.Snapshot.cap219_mark_s44_7,
  AppointedDays.Snapshot.cap219_mark_s48,
  AppointedDays.Snapshot.cap219_mark_s50_9,
  AppointedDays.Snapshot.cap219_mark_s51_5,
  AppointedDays.Snapshot.cap219_mark_s56_6,
  AppointedDays.Snapshot.cap219_mark_s58_8,
  AppointedDays.Snapshot.cap219_mark_s7_b,
  AppointedDays.Snapshot.cap219_mark_s9_2]

def cap347ExpectedRules : List Rule :=
  [AppointedDays.Snapshot.cap347_mark_s38_4_a]

def propertyImmigRules : List Rule :=
  cap219Rules ++ cap347Rules

private def listEqBool {α : Type} (eq : α → α → Bool) : List α → List α → Bool
  | [], [] => true
  | x :: xs, y :: ys => eq x y && listEqBool eq xs ys
  | _, _ => false

private theorem listEqBool_sound {α : Type} (eq : α → α → Bool)
    (hs : ∀ a b : α, eq a b = true → a = b) {xs ys : List α}
    (h : listEqBool eq xs ys = true) : xs = ys := by
  induction xs generalizing ys with
  | nil => cases ys <;> simp [listEqBool] at h ⊢
  | cons x xs ih =>
    cases ys with
    | nil => simp [listEqBool] at h
    | cons y ys =>
      simp only [listEqBool, Bool.and_eq_true] at h
      rw [hs x y h.1, ih h.2]

private def headerEq (a b : Header) : Bool :=
  decide (a.chapter = b.chapter) && decide (a.law = b.law) &&
  decide (a.version = b.version) && decide (a.style = b.style) &&
  decide (a.en = b.en) && decide (a.tc = b.tc)

private theorem headerEq_sound (a b : Header) (h : headerEq a b = true) : a = b := by
  cases a; cases b
  simp only [headerEq, Bool.and_eq_true, decide_eq_true_eq] at h
  rcases h with ⟨⟨⟨⟨⟨rfl, rfl⟩, rfl⟩, rfl⟩, rfl⟩, rfl⟩
  rfl

private def ruleEq (a b : Rule) : Bool :=
  decide (a.issuer = b.issuer) && decide (a.law = b.law) &&
  decide (a.version = b.version) && decide (a.source = b.source) &&
  decide (a.location = b.location) && decide (a.route = b.route) &&
  decide (a.target = b.target) && decide (a.en = b.en) &&
  decide (a.tc = b.tc)

private theorem ruleEq_sound (a b : Rule) (h : ruleEq a b = true) : a = b := by
  cases a; cases b
  simp only [ruleEq, Bool.and_eq_true, decide_eq_true_eq] at h
  rcases h with ⟨⟨⟨⟨⟨⟨⟨⟨rfl, rfl⟩, rfl⟩, rfl⟩, rfl⟩, rfl⟩, rfl⟩, rfl⟩, rfl⟩
  rfl

theorem appointed_days_headings_exact :
    cap344Headers = [⟨"344", .ordinance, cap344DateEdition, .bare, some 19700619, some 19700619⟩] ∧
    cap115Headers = [⟨"115", .ordinance, cap115DateEdition, .citation, some 19720401, some 19720401⟩] ∧
    cap219Headers = [⟨"219", .ordinance, cap219DateEdition, .bare, some 19841101, some 19841101⟩] ∧
    cap347Headers = [⟨"347", .ordinance, cap347DateEdition, .bare, some 19650611, some 19650611⟩] := by
  refine ⟨listEqBool_sound headerEq headerEq_sound ?_,
    listEqBool_sound headerEq headerEq_sound ?_,
    listEqBool_sound headerEq headerEq_sound ?_,
    listEqBool_sound headerEq headerEq_sound ?_⟩ <;> decide +kernel

theorem appointed_days_headings_valid :
    ∀ h ∈ cap344Headers ++ cap115Headers ++ cap219Headers ++ cap347Headers,
      h.valid = true := by
  have hall := List.all_eq_true.mp AppointedDays.Snapshot.headers_valid
  intro h hh
  simp only [List.mem_append, cap344Headers, cap115Headers, cap219Headers, cap347Headers,
    headersFor, List.mem_filter] at hh
  rcases hh with ((⟨hm, _⟩ | ⟨hm, _⟩) | ⟨hm, _⟩) | ⟨hm, _⟩
  · exact hall h hm
  · exact hall h hm
  · exact hall h hm
  · exact hall h hm

theorem appointed_days_rules_exact :
    cap344Rules = [] ∧
    cap115Rules = [] ∧
    cap219Rules = cap219ExpectedRules ∧
    cap347Rules = cap347ExpectedRules ∧
    cap219Rules.length = 18 ∧
    cap347Rules.length = 1 ∧
    propertyImmigRules.length = 19 := by
  refine ⟨listEqBool_sound ruleEq ruleEq_sound ?_,
    listEqBool_sound ruleEq ruleEq_sound ?_,
    listEqBool_sound ruleEq ruleEq_sound ?_,
    listEqBool_sound ruleEq ruleEq_sound ?_,
    ?_, ?_, ?_⟩ <;> decide +kernel

theorem appointed_days_total_entries :
    cap344Headers.length + cap344Rules.length = 1 ∧
    cap115Headers.length + cap115Rules.length = 1 ∧
    cap219Headers.length + cap219Rules.length = 19 ∧
    cap347Headers.length + cap347Rules.length = 2 ∧
    (cap344Headers.length + cap344Rules.length) +
      (cap115Headers.length + cap115Rules.length) +
      (cap219Headers.length + cap219Rules.length) +
      (cap347Headers.length + cap347Rules.length) = 23 := by
  decide +kernel

theorem appointed_days_no_external_targets :
    (AppointedDays.Snapshot.rules.filter fun r =>
      allChapters.elem r.target.chapter && !allChapters.elem r.issuer).length = 0 := by
  decide +kernel

theorem appointed_days_rules_valid (r : Rule) (hr : r ∈ propertyImmigRules) :
    r.valid = true := by
  have hall := List.all_eq_true.mp AppointedDays.Snapshot.rules_valid
  rw [propertyImmigRules, List.mem_append] at hr
  rcases hr with h219 | h347
  · exact hall r (List.mem_filter.mp h219).1
  · exact hall r (List.mem_filter.mp h347).1

theorem appointed_days_rules_metadata_and_uniqueness :
    cap219Rules.all (fun r =>
      r.issuer == cap219Chapter &&
      r.law == .ordinance &&
      r.version == cap219DateEdition &&
      r.source == .comparison &&
      r.target.chapter == cap219Chapter &&
      r.target.version == cap219DateEdition &&
      r.target.limit == "*") = true ∧
    cap347Rules.all (fun r =>
      r.issuer == cap347Chapter &&
      r.law == .ordinance &&
      r.version == cap347DateEdition &&
      r.source == .comparison &&
      r.target.chapter == cap347Chapter &&
      r.target.version == cap347DateEdition &&
      r.target.limit == "*") = true ∧
    (cap219Rules.map fun r => r.target.provision).Nodup ∧
    (cap347Rules.map fun r => r.target.provision).Nodup ∧
    (propertyImmigRules.map fun r => (r.issuer, r.target.provision)).Nodup := by
  decide +kernel

def countRuleRoute (rows : List Rule) (rt : Route) : Nat :=
  (rows.filter fun r => r.route == rt).length

def countRuleAnchor (rows : List Rule) (d : Nat) : Nat :=
  (rows.filter fun r => r.anchor == some d).length

def countRuleLocation (rows : List Rule) (loc : String) : Nat :=
  (rows.filter fun r => r.location == loc).length

theorem cap219_route_anchor_and_location_summary :
    [.after, .before, .fromDay].map (countRuleRoute cap219Rules) = [8, 9, 1] ∧
    ([.after, .before, .fromDay].map (countRuleRoute cap219Rules)).sum = 18 ∧
    countRuleAnchor cap219Rules 19841101 = 17 ∧
    countRuleAnchor cap219Rules 20030509 = 1 ∧
    (cap219Rules.map Rule.location).eraseDups.length = 16 ∧
    countRuleLocation cap219Rules "s44" = 3 ∧
    (∀ r ∈ cap219Rules,
      (r.anchor = some 20030509 ↔ r.target.provision = "s23A_3") ∧
      (r.route = .fromDay ↔ r.target.provision = "s23A_3") ∧
      (r.location = "s44" ↔
        r.target.provision = "s44_1" ∨
        r.target.provision = "s44_2" ∨
        r.target.provision = "s44_7")) := by
  refine ⟨by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel,
    by decide +kernel, by decide +kernel, ?_⟩
  have hall : cap219Rules.all (fun r =>
      decide ((r.anchor = some 20030509 ↔ r.target.provision = "s23A_3") ∧
        (r.route = .fromDay ↔ r.target.provision = "s23A_3") ∧
        (r.location = "s44" ↔
          r.target.provision = "s44_1" ∨
          r.target.provision = "s44_2" ∨
          r.target.provision = "s44_7"))) = true := by
    decide +kernel
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hall r hr)

theorem cap347_rule_summary :
    AppointedDays.Snapshot.cap347_mark_s38_4_a.route = .before ∧
    AppointedDays.Snapshot.cap347_mark_s38_4_a.anchor = some 19650611 ∧
    AppointedDays.Snapshot.cap347_mark_s38_4_a.location = "s38" ∧
    AppointedDays.Snapshot.cap347_mark_s38_4_a.target.provision = "s38_4_a" := by
  decide +kernel

def findRuleByProvision (cap prov : String) : Option Rule :=
  propertyImmigRules.find? fun r => r.issuer == cap && r.target.provision == prov

theorem findRuleByProvision_sound (cap prov : String) (r : Rule)
    (h : findRuleByProvision cap prov = some r) :
    r ∈ propertyImmigRules ∧ r.issuer = cap ∧ r.target.provision = prov := by
  have hm := List.mem_of_find?_eq_some h
  have hp := List.find?_some h
  simp only [Bool.and_eq_true, beq_iff_eq] at hp
  exact ⟨hm, hp.1, hp.2⟩

theorem findRuleByProvision_complete (r : Rule) (hr : r ∈ propertyImmigRules) :
    findRuleByProvision r.issuer r.target.provision = some r := by
  have heq : (fun y : Rule => y.issuer == r.issuer && y.target.provision == r.target.provision) =
      (fun y : Rule => (y.issuer, y.target.provision) == (r.issuer, r.target.provision)) := by
    funext y
    apply Bool.eq_iff_iff.mpr
    simp only [Bool.and_eq_true, beq_iff_eq, Prod.mk.injEq]
  unfold findRuleByProvision
  rw [heq]
  exact find?_eq_some_of_mem_nodup appointed_days_rules_metadata_and_uniqueness.2.2.2.2 hr

/-- Hypothetical complete review used strictly to illustrate `Rule.assess`
boundary behaviour; never inferred from the snapshot XML. -/
private def hypotheticalReview : Review :=
  ⟨some true, some true, some true, some true, some true⟩

theorem comparison_boundary_examples :
    AppointedDays.Snapshot.cap219_mark_s23A_3.assess
      AppointedDays.Snapshot.cap219_mark_s23A_3.target hypotheticalReview 20030508 = some false ∧
    AppointedDays.Snapshot.cap219_mark_s23A_3.assess
      AppointedDays.Snapshot.cap219_mark_s23A_3.target hypotheticalReview 20030509 = some true ∧
    AppointedDays.Snapshot.cap219_mark_s44_1.assess
      AppointedDays.Snapshot.cap219_mark_s44_1.target hypotheticalReview 19841101 = none ∧
    AppointedDays.Snapshot.cap219_mark_s44_1.assess
      AppointedDays.Snapshot.cap219_mark_s44_1.target hypotheticalReview 19841102 = some true ∧
    AppointedDays.Snapshot.cap219_mark_s44_2.assess
      AppointedDays.Snapshot.cap219_mark_s44_2.target hypotheticalReview 19841031 = some true ∧
    AppointedDays.Snapshot.cap219_mark_s44_2.assess
      AppointedDays.Snapshot.cap219_mark_s44_2.target hypotheticalReview 19841101 = some false ∧
    AppointedDays.Snapshot.cap347_mark_s38_4_a.assess
      AppointedDays.Snapshot.cap347_mark_s38_4_a.target hypotheticalReview 19650610 = some true ∧
    AppointedDays.Snapshot.cap347_mark_s38_4_a.assess
      AppointedDays.Snapshot.cap347_mark_s38_4_a.target hypotheticalReview 19650611 = some false ∧
    AppointedDays.Snapshot.cap347_mark_s38_4_a.assess
      AppointedDays.Snapshot.cap347_mark_s38_4_a.target {} 19650610 = none := by
  decide +kernel

end HKLaw.PropertyImmigLedger
