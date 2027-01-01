import HKLaw.AppointmentsData
import HKLaw.FineData

/-!
# IP, competition and consumer flagship ordinances · 知識產權、競爭及消費者保護條例跨帳冊核對

Cross-checks four principal Hong Kong ordinances (release
`a06088fd2679d2bf48262ac6`) across two snapshot ledgers without duplicating
any row literal:

* `Cap. 528` — *Copyright Ordinance* · 《版權條例》 (`2026-08-01` bilingual editions;
  `8` fine rows in `batch043`; `0` appointment rows).
* `Cap. 514` — *Patents Ordinance* · 《專利條例》 (`2025-08-24` bilingual editions;
  `4` fine rows in `batch041`; `0` appointment rows).
* `Cap. 619` — *Competition Ordinance* · 《競爭條例》 (`2020-11-29` bilingual editions;
  `11` fine rows in `batch066`; `0` appointment rows).
* `Cap. 362` — *Trade Descriptions Ordinance* · 《商品說明條例》 (`2026-08-24` bilingual
  editions; `4` fine rows in `batch023`; `1` paired appointment row
  `cap362_s14_1` in `HKLaw.Appointments.Snapshot`).

Total scope: `27` principal-ordinance Schedule 8 fine rows across `batch023`,
`batch041`, `batch043`, and `batch066`, plus `1` personal-appointment row.
Adjacent blocks (`batch022`, `batch024`, `batch040`, `batch042`, `batch044`,
`batch065`, `batch067`) contain `0` rows for these four chapters, and each host
block contains `0` rows for the other three target chapters.

In `results/fines.json`, `0` locations are recorded under `withheld` for all
four principal ordinances (`362`, `514`, `528`, `619`), and `0` for `Cap. 362`
subsidiary legislation (`362A`, `362C`, `362M`, `362N`, `362O`, which appear in
`data/fines_20261207.tsv` outside this principal-ordinance scope).

No verbatim statutory text from `Cap. 528`, `Cap. 514`, `Cap. 619`, or
`Cap. 362` is reproduced here. Official bilingual texts (Department of Justice,
Hong Kong e-Legislation, via DATA.GOV.HK; source rights remain with the HKSAR
Government and relevant organisations):
* Cap. 528: https://www.elegislation.gov.hk/hk/cap528!en · https://www.elegislation.gov.hk/hk/cap528!zh-Hant-HK
* Cap. 514: https://www.elegislation.gov.hk/hk/cap514!en · https://www.elegislation.gov.hk/hk/cap514!zh-Hant-HK
* Cap. 619: https://www.elegislation.gov.hk/hk/cap619!en · https://www.elegislation.gov.hk/hk/cap619!zh-Hant-HK
* Cap. 362: https://www.elegislation.gov.hk/hk/cap362!en · https://www.elegislation.gov.hk/hk/cap362!zh-Hant-HK
* Cap. 221 Schedule 8: https://www.elegislation.gov.hk/hk/cap221/sch8!en · https://www.elegislation.gov.hk/hk/cap221/sch8!zh-Hant-HK

Caveat: these theorems verify only the extracted snapshot rows, their Schedule 8
lookup amounts, lexical cues, section-wide flag tokens, and cross-ledger key
alignment within principal-ordinance scope. They do not establish offence
elements, guilt, defences, commencement, or sentencing discretion.
-/

namespace HKLaw.IpCompConsumerLedger

open HKLaw.Fines
open HKLaw.Fines.Snapshot
open HKLaw.Appointments

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

def snapshotRelease : String := "a06088fd2679d2bf48262ac6"

def cap528Chapter : String := "528"
def cap528Edition : String := "2026-08-01"

def cap514Chapter : String := "514"
def cap514Edition : String := "2025-08-24"

def cap619Chapter : String := "619"
def cap619Edition : String := "2020-11-29"

def cap362Chapter : String := "362"
def cap362Edition : String := "2026-08-24"

def targetChapters : List String :=
  [cap528Chapter, cap514Chapter, cap619Chapter, cap362Chapter]

/-! ## 1. Pure `List Char` helpers · 純字元列表輔助函數 -/

def splitCommaChars : List Char → List (List Char)
  | [] => []
  | c :: cs =>
    if c == ',' then
      match cs with
      | [] => []
      | _ => [] :: splitCommaChars cs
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
  suffix.length ≤ cs.length && cs.reverse.take suffix.length == suffix.reverse

def endsWithB (s : String) : Bool :=
  endsWithChars ['_', 'b'] s.toList

def sourcePrefix (s : String) : List Char :=
  s.toList.takeWhile (fun c => c != '_')

def levelHist (rows : List Occurrence) : List Nat :=
  [1, 2, 3, 4, 5, 6].map (fun lv => (rows.filter fun r => r.level == lv).length)

def cueCounts (rows : List Occurrence) : Nat × Nat × Nat :=
  ((rows.filter fun r => r.cue == .liability).length,
   (rows.filter fun r => r.cue == .prescription).length,
   (rows.filter fun r => r.cue == .context).length)

def isTargetChapter (ch : String) : Bool :=
  targetChapters.elem ch

/-! ## 2. Derivation from `HKLaw.FineData` · 由罰款快照導出 -/

def cap528Rows : List Occurrence :=
  batch043.rows.filter (fun r => r.chapter == cap528Chapter)

def cap514Rows : List Occurrence :=
  batch041.rows.filter (fun r => r.chapter == cap514Chapter)

def cap619Rows : List Occurrence :=
  batch066.rows.filter (fun r => r.chapter == cap619Chapter)

def cap362Rows : List Occurrence :=
  batch023.rows.filter (fun r => r.chapter == cap362Chapter)

def ipCompConsumerRows : List Occurrence :=
  cap528Rows ++ cap514Rows ++ cap619Rows ++ cap362Rows

theorem ipCompConsumer_boundary_blocks_empty :
    (batch022.rows.filter fun r => isTargetChapter r.chapter).length = 0 ∧
    (batch024.rows.filter fun r => isTargetChapter r.chapter).length = 0 ∧
    (batch040.rows.filter fun r => isTargetChapter r.chapter).length = 0 ∧
    (batch042.rows.filter fun r => isTargetChapter r.chapter).length = 0 ∧
    (batch044.rows.filter fun r => isTargetChapter r.chapter).length = 0 ∧
    (batch065.rows.filter fun r => isTargetChapter r.chapter).length = 0 ∧
    (batch067.rows.filter fun r => isTargetChapter r.chapter).length = 0 ∧
    (batch023.rows.filter fun r => isTargetChapter r.chapter && r.chapter != cap362Chapter).length = 0 ∧
    (batch041.rows.filter fun r => isTargetChapter r.chapter && r.chapter != cap514Chapter).length = 0 ∧
    (batch043.rows.filter fun r => isTargetChapter r.chapter && r.chapter != cap528Chapter).length = 0 ∧
    (batch066.rows.filter fun r => isTargetChapter r.chapter && r.chapter != cap619Chapter).length = 0 := by
  decide +kernel

theorem ipCompConsumer_chapter_counts :
    cap528Rows.length = 8 ∧
    cap514Rows.length = 4 ∧
    cap619Rows.length = 11 ∧
    cap362Rows.length = 4 ∧
    ipCompConsumerRows.length = 27 ∧
    cap528Rows.length + cap514Rows.length + cap619Rows.length + cap362Rows.length = 27 := by
  decide +kernel

theorem ipCompConsumer_editions_and_ordinals :
    cap528Rows.all (fun r => r.chapter == cap528Chapter && r.version == cap528Edition && r.ordinal == 1) = true ∧
    cap514Rows.all (fun r => r.chapter == cap514Chapter && r.version == cap514Edition && r.ordinal == 1) = true ∧
    cap619Rows.all (fun r => r.chapter == cap619Chapter && r.version == cap619Edition && r.ordinal == 1) = true ∧
    cap362Rows.all (fun r => r.chapter == cap362Chapter && r.version == cap362Edition && r.ordinal == 1) = true ∧
    ipCompConsumerRows.all (fun r => r.ordinal == 1) = true := by
  decide +kernel

theorem ipCompConsumer_disjoint_and_nodup :
    (cap528Rows.map Occurrence.source).Nodup ∧
    (cap514Rows.map Occurrence.source).Nodup ∧
    (cap619Rows.map Occurrence.source).Nodup ∧
    (cap362Rows.map Occurrence.source).Nodup ∧
    (ipCompConsumerRows.map Occurrence.source).Nodup ∧
    (ipCompConsumerRows.map fun r => (r.chapter, r.source, r.ordinal)).Nodup ∧
    (cap528Rows.all fun r => !(cap514Rows.map Occurrence.source).elem r.source) = true ∧
    (cap528Rows.all fun r => !(cap619Rows.map Occurrence.source).elem r.source) = true ∧
    (cap528Rows.all fun r => !(cap362Rows.map Occurrence.source).elem r.source) = true ∧
    (cap514Rows.all fun r => !(cap619Rows.map Occurrence.source).elem r.source) = true ∧
    (cap514Rows.all fun r => !(cap362Rows.map Occurrence.source).elem r.source) = true ∧
    (cap619Rows.all fun r => !(cap362Rows.map Occurrence.source).elem r.source) = true := by
  decide +kernel

/-! ## 3. Schedule 8 scale agreement · 第 221 章附表 8 款額核對 -/

theorem ipCompConsumer_row_in_source_block (r : Occurrence) (hr : r ∈ ipCompConsumerRows) :
    r ∈ batch043.rows ∨ r ∈ batch041.rows ∨ r ∈ batch066.rows ∨ r ∈ batch023.rows := by
  simp only [ipCompConsumerRows, List.mem_append] at hr
  rcases hr with ((h528 | h514) | h619) | h362
  · exact Or.inl (List.mem_filter.mp h528).1
  · exact Or.inr (Or.inl (List.mem_filter.mp h514).1)
  · exact Or.inr (Or.inr (Or.inl (List.mem_filter.mp h619).1))
  · exact Or.inr (Or.inr (Or.inr (List.mem_filter.mp h362).1))

theorem ipCompConsumer_schedule8_sound (r : Occurrence) (hr : r ∈ ipCompConsumerRows) :
    0 < r.ordinal ∧ Fines.amount r.level = some r.hkd := by
  rcases ipCompConsumer_row_in_source_block r hr with h43 | h41 | h66 | h23
  · exact batch043.sound r h43
  · exact batch041.sound r h41
  · exact batch066.sound r h66
  · exact batch023.sound r h23

/-! ## 4. Level histograms, bounds and cue × level matrix · 級數分佈與提示詞矩陣 -/

theorem ipCompConsumer_combined_level_histogram :
    levelHist ipCompConsumerRows = [0, 2, 3, 5, 6, 11] ∧
    (levelHist ipCompConsumerRows).foldl (· + ·) 0 = 27 := by
  decide +kernel

theorem ipCompConsumer_per_chapter_level_histograms :
    levelHist cap528Rows = [0, 1, 0, 3, 4, 0] ∧
    levelHist cap514Rows = [0, 0, 2, 1, 1, 0] ∧
    levelHist cap619Rows = [0, 0, 0, 1, 1, 9] ∧
    levelHist cap362Rows = [0, 1, 1, 0, 0, 2] := by
  decide +kernel

theorem ipCompConsumer_levels_hkd_bounds_and_sum :
    ipCompConsumerRows.all (fun r => decide (2 ≤ r.level ∧ r.level ≤ 6)) = true ∧
    ipCompConsumerRows.all (fun r => decide (5000 ≤ r.hkd ∧ r.hkd ≤ 100000)) = true ∧
    (ipCompConsumerRows.map Occurrence.hkd).foldl (· + ·) 0 = 1565000 ∧
    (ipCompConsumerRows.filter fun r => r.level == 1).length = 0 := by
  decide +kernel

theorem ipCompConsumer_cue_partition :
    cueCounts ipCompConsumerRows = (12, 0, 15) ∧
    cueCounts cap528Rows = (4, 0, 4) ∧
    cueCounts cap514Rows = (3, 0, 1) ∧
    cueCounts cap619Rows = (3, 0, 8) ∧
    cueCounts cap362Rows = (2, 0, 2) := by
  decide +kernel

theorem ipCompConsumer_cue_level_matrix :
    levelHist (ipCompConsumerRows.filter fun r => r.cue == .liability) = [0, 2, 3, 5, 0, 2] ∧
    levelHist (ipCompConsumerRows.filter fun r => r.cue == .prescription) = [0, 0, 0, 0, 0, 0] ∧
    levelHist (ipCompConsumerRows.filter fun r => r.cue == .context) = [0, 0, 0, 0, 6, 9] ∧
    ipCompConsumerRows.all (fun r =>
      decide ((r.level ≤ 4 → r.cue = .liability) ∧
              (r.level = 5 → r.cue = .context) ∧
              (r.cue = .context → 5 ≤ r.level))) = true := by
  decide +kernel

theorem ipCompConsumer_endsWithB_vs_context :
    (ipCompConsumerRows.filter fun r => endsWithB r.source).length = 9 ∧
    ipCompConsumerRows.all (fun r => !endsWithB r.source || r.cue == .context) = true ∧
    cap619Rows.all (fun r => (r.cue == .context) == endsWithB r.source) = true ∧
    ((ipCompConsumerRows.filter fun r => r.cue == .context && !endsWithB r.source).map
      fun r => (r.chapter, r.source)) =
      [("528", "s119A_6"), ("528", "s119B_17"), ("528", "s119_1"), ("528", "s119_3"),
       ("514", "s141_i"), ("362", "s4_4")] := by
  decide +kernel

/-! ## 5. Section-flag dictionary, combos and structural invariants · 條文標記組合與結構不變量 -/

def knownFlagTokens : List String := ["custody", "mode", "qualification"]

theorem ipCompConsumer_flag_dictionary_and_counts :
    ipCompConsumerRows.all (fun r =>
      r.flags != "" &&
      r.flags != "-" &&
      !(flagTokens r.flags).isEmpty &&
      (flagTokens r.flags).all (fun t => knownFlagTokens.elem t)) = true ∧
    (ipCompConsumerRows.filter fun r => hasFlag "custody" r).length = 23 ∧
    (ipCompConsumerRows.filter fun r => hasFlag "mode" r).length = 20 ∧
    (ipCompConsumerRows.filter fun r => hasFlag "qualification" r).length = 10 ∧
    (ipCompConsumerRows.filter fun r => hasFlag "continuing" r).length = 0 ∧
    (ipCompConsumerRows.filter fun r => hasFlag "repeat" r).length = 0 ∧
    (ipCompConsumerRows.filter fun r => hasFlag "rulemaking" r).length = 0 := by
  decide +kernel

def knownFlagCombos : List String :=
  ["custody,mode", "custody,mode,qualification", "custody",
   "custody,qualification", "mode,qualification", "mode"]

theorem ipCompConsumer_flag_combo_partition :
    ipCompConsumerRows.all (fun r => knownFlagCombos.elem r.flags) = true ∧
    (ipCompConsumerRows.filter fun r => r.flags == "custody,mode").length = 12 ∧
    (ipCompConsumerRows.filter fun r => r.flags == "custody,mode,qualification").length = 4 ∧
    (ipCompConsumerRows.filter fun r => r.flags == "custody").length = 4 ∧
    (ipCompConsumerRows.filter fun r => r.flags == "custody,qualification").length = 3 ∧
    (ipCompConsumerRows.filter fun r => r.flags == "mode,qualification").length = 3 ∧
    (ipCompConsumerRows.filter fun r => r.flags == "mode").length = 1 ∧
    12 + 4 + 4 + 3 + 3 + 1 = 27 := by
  decide +kernel

theorem ipCompConsumer_flag_structural_invariants :
    ipCompConsumerRows.all (fun r => hasFlag "custody" r || hasFlag "mode" r) = true ∧
    cap528Rows.all (fun r => hasFlag "custody" r) = true ∧
    cap514Rows.all (fun r => hasFlag "mode" r) = true ∧
    cap362Rows.all (fun r => hasFlag "custody" r && !hasFlag "qualification" r) = true ∧
    (cap619Rows.filter fun r => hasFlag "custody" r).length = 10 ∧
    (cap619Rows.filter fun r => hasFlag "mode" r).length = 8 ∧
    (cap619Rows.filter fun r => hasFlag "qualification" r).length = 3 := by
  decide +kernel

/-! ## 6. Lookup soundness and completeness · 檢索健全性與完備性 -/

private theorem find?_eq_some_of_mem_nodup {α β : Type} [DecidableEq β]
    {xs : List α} {f : α → β} (hnd : (xs.map f).Nodup) {x : α} (hx : x ∈ xs) :
    xs.find? (fun y => f y == f x) = some x := by
  induction xs with
  | nil => cases hx
  | cons a as ih =>
    simp only [List.map_cons, List.nodup_cons] at hnd
    rw [List.find?_cons]
    cases hx with
    | head =>
      simp
    | tail _ hmem =>
      have hne : f a ≠ f x := by
        intro heq
        apply hnd.1
        rw [heq]
        exact List.mem_map_of_mem hmem
      have hbeq : (f a == f x) = false := beq_false_of_ne hne
      simp only [hbeq]
      exact ih hnd.2 hmem

def findBySource (src : String) : Option Occurrence :=
  ipCompConsumerRows.find? (fun r => r.source == src)

def findByChapterSourceOrdinal (ch src : String) (ord : Nat) : Option Occurrence :=
  ipCompConsumerRows.find? (fun r => r.chapter == ch && r.source == src && r.ordinal == ord)

theorem findBySource_sound (src : String) (r : Occurrence)
    (h : findBySource src = some r) :
    r ∈ ipCompConsumerRows ∧ r.source = src := by
  have hm := List.mem_of_find?_eq_some h
  have hp := List.find?_some h
  exact ⟨hm, eq_of_beq hp⟩

theorem findBySource_complete (r : Occurrence) (hr : r ∈ ipCompConsumerRows) :
    findBySource r.source = some r :=
  find?_eq_some_of_mem_nodup ipCompConsumer_disjoint_and_nodup.2.2.2.2.1 hr

theorem findByChapterSourceOrdinal_sound (ch src : String) (ord : Nat) (r : Occurrence)
    (h : findByChapterSourceOrdinal ch src ord = some r) :
    r ∈ ipCompConsumerRows ∧ r.chapter = ch ∧ r.source = src ∧ r.ordinal = ord := by
  have hm := List.mem_of_find?_eq_some h
  have hp := List.find?_some h
  simp only [Bool.and_eq_true, beq_iff_eq] at hp
  exact ⟨hm, hp.1.1, hp.1.2, hp.2⟩

theorem findByChapterSourceOrdinal_complete (r : Occurrence) (hr : r ∈ ipCompConsumerRows) :
    findByChapterSourceOrdinal r.chapter r.source r.ordinal = some r := by
  have heq : (fun y : Occurrence => y.chapter == r.chapter && y.source == r.source && y.ordinal == r.ordinal) =
      (fun y : Occurrence => (y.chapter, y.source, y.ordinal) == (r.chapter, r.source, r.ordinal)) := by
    funext y
    apply Bool.eq_iff_iff.mpr
    simp only [Bool.and_eq_true, beq_iff_eq, Prod.mk.injEq, and_assoc]
  unfold findByChapterSourceOrdinal
  rw [heq]
  exact find?_eq_some_of_mem_nodup ipCompConsumer_disjoint_and_nodup.2.2.2.2.2.1 hr

/-! ## 7. Cross-ledger alignment with `HKLaw.AppointmentsData` · 與委任權力快照跨帳冊核對 -/

def cap528Appointments : List Appointments.Row :=
  Appointments.Snapshot.rows.filter (fun r => r.loc.chapter == cap528Chapter)

def cap514Appointments : List Appointments.Row :=
  Appointments.Snapshot.rows.filter (fun r => r.loc.chapter == cap514Chapter)

def cap619Appointments : List Appointments.Row :=
  Appointments.Snapshot.rows.filter (fun r => r.loc.chapter == cap619Chapter)

def cap362Appointments : List Appointments.Row :=
  Appointments.Snapshot.rows.filter (fun r => r.loc.chapter == cap362Chapter)

theorem ipCompConsumer_appointments_exact :
    cap528Appointments = [] ∧
    cap514Appointments = [] ∧
    cap619Appointments = [] ∧
    cap362Appointments = [Appointments.Snapshot.cap362_s14_1] ∧
    cap362Appointments.length = 1 := by
  decide +kernel

theorem cap362_appointment_fields_and_mandate :
    Appointments.Snapshot.cap362_s14_1.loc = ⟨"362", "2026-08-24", "s14_1", 309, 309⟩ ∧
    Appointments.Snapshot.cap362_s14_1.loc.enPosition =
      Appointments.Snapshot.cap362_s14_1.loc.tcPosition ∧
    Appointments.Snapshot.cap362_s14_1.actorEN = "Commissioner" ∧
    Appointments.Snapshot.cap362_s14_1.actorTC = "關長" ∧
    Appointments.Snapshot.cap362_s14_1.en = .may ∧
    Appointments.Snapshot.cap362_s14_1.tc = .ke ∧
    Appointments.Snapshot.cap362_s14_1.objectEN = .publicOfficer ∧
    Appointments.Snapshot.cap362_s14_1.objectTC = .publicOfficer ∧
    Appointments.Snapshot.cap362_s14_1.hintEN = .unmarked ∧
    Appointments.Snapshot.cap362_s14_1.hintTC = .unmarked ∧
    Appointments.Snapshot.cap362_s14_1.maxYearsEN = none ∧
    Appointments.Snapshot.cap362_s14_1.maxYearsTC = none ∧
    Appointments.Snapshot.cap362_s14_1.mandate = some .authority := by
  decide +kernel

theorem cap362_cross_ledger_edition_consistent :
    ∀ a ∈ cap362Appointments, ∀ f ∈ cap362Rows,
      a.loc.chapter = f.chapter ∧ a.loc.version = f.version := by
  have ha : cap362Appointments.all (fun a =>
      a.loc.chapter == cap362Chapter && a.loc.version == cap362Edition) = true := by
    decide +kernel
  have hf : cap362Rows.all (fun f =>
      f.chapter == cap362Chapter && f.version == cap362Edition) = true := by
    decide +kernel
  intro a haMem f hfMem
  have haOk := List.all_eq_true.mp ha a haMem
  have hfOk := List.all_eq_true.mp hf f hfMem
  simp only [Bool.and_eq_true, beq_iff_eq] at haOk hfOk
  exact ⟨haOk.1.trans hfOk.1.symm, haOk.2.trans hfOk.2.symm⟩

theorem cap362_cross_ledger_sections_disjoint :
    ∀ a ∈ cap362Appointments, ∀ f ∈ ipCompConsumerRows,
      a.loc.printed ≠ f.source ∧
      sourcePrefix a.loc.printed ≠ sourcePrefix f.source := by
  have hall : cap362Appointments.all (fun a =>
      ipCompConsumerRows.all (fun f =>
        decide (a.loc.printed ≠ f.source ∧
                sourcePrefix a.loc.printed ≠ sourcePrefix f.source))) = true := by
    decide +kernel
  intro a haMem f hfMem
  exact of_decide_eq_true (List.all_eq_true.mp (List.all_eq_true.mp hall a haMem) f hfMem)

end HKLaw.IpCompConsumerLedger
