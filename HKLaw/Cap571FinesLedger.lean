import HKLaw.AppointmentsData
import HKLaw.FineData

/-!
# Cap. 571 cross-ledger fines and appointments snapshot · 第 571 章跨帳本罰款級數及委任條文核對

Cross-checks every Cap. 571 (*Securities and Futures Ordinance*) entry extracted
into `HKLaw.FineData` (`batch052`, `batch053`, `batch054`: `8 + 80 + 45 = 133`
rows, edition `2026-11-16`) and `HKLaw.AppointmentsData` (`cap571_s16_1`,
`cap571_s240_5`: `2` rows, edition `2026-11-16`) from the 7 December 2026
release `a06088fd2679d2bf48262ac6` (matching `data/fines_20261207.tsv` and
`data/appointments_20261207.tsv`).

Source credit: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK.
The Government of the Hong Kong Special Administrative Region and relevant
organisations retain intellectual property rights in the data.

Official bilingual texts (HKeL / 電子版香港法例). Because `571.json.gz` is
outside `contribute/sample/`, this module contains **zero verbatim Cap. 571
statutory quotations**—only snapshot ledger fields and official links:
* Cap. 571: https://www.elegislation.gov.hk/hk/cap571!en · https://www.elegislation.gov.hk/hk/cap571!zh-Hant-HK
* Cap. 221 Sch. 8: https://www.elegislation.gov.hk/hk/cap221/sch8!en · https://www.elegislation.gov.hk/hk/cap221/sch8!zh-Hant-HK

Withheld reference note (`results/fines.json`): one Cap. 571 location,
`s112ZP_4_b` (`en = [6]`, `tc = []`), is withheld from paired fine matching and
proven absent from `cap571FineRows`.

Caveat / 限制說明：All theorems concern extracted snapshot ledger rows only.
They do not determine offence elements, liability, guilt, statutory defences,
commencement, subsidiary regulations, or sentencing discretion.
-/

namespace HKLaw.Cap571FinesLedger

open HKLaw.Fines
open HKLaw.Fines.Snapshot
open HKLaw.Appointments
open HKLaw.Appointments.Snapshot

set_option maxRecDepth 8192
set_option maxHeartbeats 12000000

/-! ## 1. Derived snapshots and batch partition · 衍生帳本及批次分割 -/

/-- All Cap. 571 rows derived directly from `HKLaw.FineData` (`batch052`–`batch054`). -/
def cap571FineRows : List Occurrence :=
  (batch052.rows ++ batch053.rows ++ batch054.rows).filter (fun r => r.chapter == "571")

/-- All Cap. 571 rows derived directly from `HKLaw.AppointmentsData`. -/
def cap571Appointments : List Appointments.Row :=
  Appointments.Snapshot.rows.filter (fun r => r.loc.chapter == "571")

/-- Exact count of Cap. 571 rows across `batch051` through `batch055` (`0 + 8 + 80 + 45 + 0 = 133`). -/
theorem cap571_batch_partition :
    (batch051.rows.filter (fun r => r.chapter == "571")).length = 0 ∧
    (batch052.rows.filter (fun r => r.chapter == "571")).length = 8 ∧
    (batch053.rows.filter (fun r => r.chapter == "571")).length = 80 ∧
    (batch054.rows.filter (fun r => r.chapter == "571")).length = 45 ∧
    (batch055.rows.filter (fun r => r.chapter == "571")).length = 0 ∧
    cap571FineRows.length = 133 := by
  decide +kernel

/-- Every Cap. 571 fine row records chapter `"571"`, edition `"2026-11-16"`, and ordinal `1`. -/
theorem cap571_row_metadata :
    ∀ r ∈ cap571FineRows,
      r.chapter = "571" ∧ r.version = "2026-11-16" ∧ r.ordinal = 1 := by
  decide +kernel

/-- Source keys (and `(source, ordinal)` pairs) are duplicate-free across all `133` rows. -/
theorem cap571_sources_nodup :
    (cap571FineRows.map (·.source)).Nodup ∧
    (cap571FineRows.map (fun r => (r.source, r.ordinal))).Nodup := by
  decide +kernel

/-! ## 2. Schedule 8 soundness and level bounds · 附表 8 金額校核及級數分布 -/

/-- Every Cap. 571 row satisfies positive ordinal and `Cap. 221 Sch. 8` lookup,
composing `Fines.Block.sound` from `batch052`, `batch053`, and `batch054`. -/
theorem cap571_all_schedule8_sound (r : Occurrence) (h : r ∈ cap571FineRows) :
    0 < r.ordinal ∧ amount r.level = some r.hkd := by
  simp only [cap571FineRows, List.mem_filter, List.mem_append] at h
  rcases h.1 with (h1 | h2) | h3
  · exact batch052.sound r h1
  · exact batch053.sound r h2
  · exact batch054.sound r h3

/-- Every Cap. 571 fine row's matched level maps strictly within levels `1, 3, 5, 6`
(zero level 2 and zero level 4 rows). -/
theorem cap571_only_levels_1_3_5_6 :
    ∀ r ∈ cap571FineRows,
      r.level = 1 ∨ r.level = 3 ∨ r.level = 5 ∨ r.level = 6 := by
  decide +kernel

/-- Every Cap. 571 fine row's HKD figure falls in `[2000, 100000]`. -/
theorem cap571_hkd_bounds (r : Occurrence) (h : r ∈ cap571FineRows) :
    2000 ≤ r.hkd ∧ r.hkd ≤ 100000 := by
  have hs := (cap571_all_schedule8_sound r h).2
  have hl := cap571_only_levels_1_3_5_6 r h
  rcases hl with hl | hl | hl | hl <;> simp [hl, amount] at hs <;> omega

/-- Exact Schedule 8 level distribution across all `133` Cap. 571 rows. -/
theorem cap571_level_distribution :
    cap571FineRows.countP (fun r => r.level == 1) = 14 ∧
    cap571FineRows.countP (fun r => r.level == 2) = 0 ∧
    cap571FineRows.countP (fun r => r.level == 3) = 14 ∧
    cap571FineRows.countP (fun r => r.level == 4) = 0 ∧
    cap571FineRows.countP (fun r => r.level == 5) = 29 ∧
    cap571FineRows.countP (fun r => r.level == 6) = 76 ∧
    14 + 0 + 14 + 0 + 29 + 76 = 133 := by
  decide +kernel

/-! ## 3. Wording cues and prescription rows · 語境提示分類及授權訂明條文 -/

/-- Exact wording-cue partition across all `133` Cap. 571 rows. -/
theorem cap571_cue_partition :
    cap571FineRows.countP (fun r => r.cue == .liability) = 38 ∧
    cap571FineRows.countP (fun r => r.cue == .context) = 93 ∧
    cap571FineRows.countP (fun r => r.cue == .prescription) = 2 ∧
    38 + 93 + 2 = 133 := by
  decide +kernel

/-- Exact per-cue level breakdown for all three wording cues across levels `1, 3, 5, 6`. -/
theorem cap571_cue_level_breakdown :
    (cap571FineRows.countP (fun r => r.cue == .liability && r.level == 1) = 11 ∧
     cap571FineRows.countP (fun r => r.cue == .liability && r.level == 3) = 5 ∧
     cap571FineRows.countP (fun r => r.cue == .liability && r.level == 5) = 16 ∧
     cap571FineRows.countP (fun r => r.cue == .liability && r.level == 6) = 6) ∧
    (cap571FineRows.countP (fun r => r.cue == .context && r.level == 1) = 3 ∧
     cap571FineRows.countP (fun r => r.cue == .context && r.level == 3) = 8 ∧
     cap571FineRows.countP (fun r => r.cue == .context && r.level == 5) = 13 ∧
     cap571FineRows.countP (fun r => r.cue == .context && r.level == 6) = 69) ∧
    (cap571FineRows.countP (fun r => r.cue == .prescription && r.level == 1) = 0 ∧
     cap571FineRows.countP (fun r => r.cue == .prescription && r.level == 3) = 1 ∧
     cap571FineRows.countP (fun r => r.cue == .prescription && r.level == 5) = 0 ∧
     cap571FineRows.countP (fun r => r.cue == .prescription && r.level == 6) = 1) := by
  decide +kernel

/-- Both `.prescription` rows are `s112ZN_3` (level 6, HKD 100,000) and
`s112ZN_4` (level 3, HKD 10,000), sharing `"continuing,custody,mode,qualification"`
and carrying no `rulemaking` flag. -/
theorem cap571_prescription_rows :
    (cap571FineRows.filter (fun r => r.cue == .prescription)).map
      (fun r => (r.source, r.level, r.hkd, r.flags)) =
    [("s112ZN_3", 6, 100000, "continuing,custody,mode,qualification"),
     ("s112ZN_4", 3, 10000, "continuing,custody,mode,qualification")] := by
  decide +kernel

/-! ## 4. Pure `List Char` section-flag dictionary and combo partition · 條文標記辭典及組合分割 -/

/-- Split a `List Char` on `','`, omitting empty segments. -/
def splitCommaChars : List Char → List (List Char)
  | [] => []
  | cs => go [] [] cs
where
  go (acc : List (List Char)) (cur : List Char) : List Char → List (List Char)
    | [] =>
      let acc' := if cur.isEmpty then acc else cur.reverse :: acc
      acc'.reverse
    | c :: rest =>
      if c == ',' then
        let acc' := if cur.isEmpty then acc else cur.reverse :: acc
        go acc' [] rest
      else
        go acc (c :: cur) rest

/-- Extract comma-separated flag tokens as `List Char` values; `"-"` represents no flags. -/
def flagTokens (flags : String) : List (List Char) :=
  if flags == "-" then [] else splitCommaChars flags.toList

/-- Closed dictionary of the five `section_flags` tokens appearing in Cap. 571. -/
inductive FlagToken where
  | continuing | custody | mode | qualification | rulemaking
  deriving Repr, DecidableEq

/-- Canonical character list for each `FlagToken`. -/
def FlagToken.chars : FlagToken → List Char
  | .continuing => "continuing".toList
  | .custody => "custody".toList
  | .mode => "mode".toList
  | .qualification => "qualification".toList
  | .rulemaking => "rulemaking".toList

/-- Parse a `List Char` token into `FlagToken` without `String.startsWith`/`endsWith`. -/
def parseFlagToken (cs : List Char) : Option FlagToken :=
  if cs == "continuing".toList then some .continuing
  else if cs == "custody".toList then some .custody
  else if cs == "mode".toList then some .mode
  else if cs == "qualification".toList then some .qualification
  else if cs == "rulemaking".toList then some .rulemaking
  else none

/-- Test whether a fine row carries a given `FlagToken`. -/
def hasFlag (tok : FlagToken) (r : Occurrence) : Bool :=
  (flagTokens r.flags).any (fun cs => cs == tok.chars)

/-- All `14` distinct `section_flags` combinations present in Cap. 571 with exact counts. -/
def knownFlagCombos : List (String × Nat) := [
  ("-", 7),
  ("continuing", 5),
  ("continuing,custody,mode,qualification", 13),
  ("continuing,qualification", 8),
  ("continuing,rulemaking", 3),
  ("custody", 3),
  ("custody,mode", 10),
  ("custody,mode,qualification", 48),
  ("custody,mode,qualification,rulemaking", 15),
  ("custody,qualification", 5),
  ("mode", 4),
  ("qualification", 9),
  ("qualification,rulemaking", 2),
  ("rulemaking", 1)
]

/-- Every token parsed from `r.flags` belongs to the closed 5-token dictionary,
no row repeats a token, and the `repeat` flag occurs `0` times in Cap. 571. -/
theorem cap571_flag_tokens_closed :
    (∀ r ∈ cap571FineRows,
      (flagTokens r.flags).Nodup ∧
      ∀ cs ∈ flagTokens r.flags, (parseFlagToken cs).isSome = true) ∧
    cap571FineRows.countP (fun r => (flagTokens r.flags).any (fun cs => cs == "repeat".toList)) = 0 := by
  decide +kernel

/-- Exact occurrence counts for all five present tokens and unflagged rows (`"-"`). -/
theorem cap571_flag_token_counts :
    cap571FineRows.countP (hasFlag .continuing) = 29 ∧
    cap571FineRows.countP (hasFlag .custody) = 94 ∧
    cap571FineRows.countP (hasFlag .mode) = 90 ∧
    cap571FineRows.countP (hasFlag .qualification) = 100 ∧
    cap571FineRows.countP (hasFlag .rulemaking) = 21 ∧
    cap571FineRows.countP (fun r => r.flags == "-") = 7 := by
  decide +kernel

/-- The `14` listed `section_flags` combinations partition all `133` Cap. 571 rows exactly. -/
theorem cap571_flag_combo_partition :
    knownFlagCombos.length = 14 ∧
    (knownFlagCombos.map Prod.snd).sum = 133 ∧
    (∀ p ∈ knownFlagCombos, cap571FineRows.countP (fun r => r.flags == p.1) = p.2) ∧
    (∀ r ∈ cap571FineRows, knownFlagCombos.any (fun p => r.flags == p.1) = true) := by
  decide +kernel

/-- All `21` `rulemaking`-flagged rows carry the `.context` cue, spanning levels `1, 3, 5, 6`. -/
theorem cap571_rulemaking_profile :
    (∀ r ∈ cap571FineRows, hasFlag .rulemaking r = true → r.cue = .context) ∧
    cap571FineRows.countP (fun r => hasFlag .rulemaking r && r.level == 1) = 3 ∧
    cap571FineRows.countP (fun r => hasFlag .rulemaking r && r.level == 3) = 2 ∧
    cap571FineRows.countP (fun r => hasFlag .rulemaking r && r.level == 5) = 1 ∧
    cap571FineRows.countP (fun r => hasFlag .rulemaking r && r.level == 6) = 15 := by
  decide +kernel

/-- All `7` unflagged (`"-"`) rows carry the `.liability` cue (levels `1, 5, 6`). -/
theorem cap571_unflagged_profile :
    (∀ r ∈ cap571FineRows, r.flags = "-" → r.cue = .liability) ∧
    cap571FineRows.countP (fun r => r.flags == "-" && r.level == 1) = 4 ∧
    cap571FineRows.countP (fun r => r.flags == "-" && r.level == 3) = 0 ∧
    cap571FineRows.countP (fun r => r.flags == "-" && r.level == 5) = 1 ∧
    cap571FineRows.countP (fun r => r.flags == "-" && r.level == 6) = 2 := by
  decide +kernel

/-- Cue and level breakdown for `continuing`, `custody`, `mode`, and `qualification` flags,
highlighting zero level 1 occurrences for `custody` and `mode` and overlap with `continuing`. -/
theorem cap571_continuing_custody_mode_qualification_profiles :
    (cap571FineRows.countP (fun r => hasFlag .continuing r && r.cue == .context) = 14 ∧
     cap571FineRows.countP (fun r => hasFlag .continuing r && r.cue == .liability) = 13 ∧
     cap571FineRows.countP (fun r => hasFlag .continuing r && r.cue == .prescription) = 2 ∧
     cap571FineRows.countP (fun r => hasFlag .continuing r && hasFlag .custody r) = 13 ∧
     cap571FineRows.countP (fun r => hasFlag .continuing r && hasFlag .rulemaking r) = 3) ∧
    (cap571FineRows.countP (fun r => hasFlag .custody r && r.cue == .context) = 83 ∧
     cap571FineRows.countP (fun r => hasFlag .custody r && r.cue == .liability) = 9 ∧
     cap571FineRows.countP (fun r => hasFlag .custody r && r.cue == .prescription) = 2 ∧
     cap571FineRows.countP (fun r => hasFlag .custody r && r.level == 1) = 0) ∧
    (cap571FineRows.countP (fun r => hasFlag .mode r && r.cue == .context) = 87 ∧
     cap571FineRows.countP (fun r => hasFlag .mode r && r.cue == .liability) = 1 ∧
     cap571FineRows.countP (fun r => hasFlag .mode r && r.cue == .prescription) = 2 ∧
     cap571FineRows.countP (fun r => hasFlag .mode r && r.level == 1) = 0) ∧
    (cap571FineRows.countP (fun r => hasFlag .qualification r && r.cue == .context) = 76 ∧
     cap571FineRows.countP (fun r => hasFlag .qualification r && r.cue == .liability) = 22 ∧
     cap571FineRows.countP (fun r => hasFlag .qualification r && r.cue == .prescription) = 2) := by
  decide +kernel

/-! ## 5. Sound and complete lookups · 健全及完備檢索 -/

private theorem find?_eq_some_of_nodup_map {α β : Type} [BEq β] [LawfulBEq β]
    (f : α → β) : ∀ (xs : List α), (xs.map f).Nodup → ∀ x ∈ xs,
      xs.find? (fun y => f y == f x) = some x
  | [], _, _, h => nomatch h
  | y :: ys, hnd, x, hmem => by
    simp only [List.map_cons, List.nodup_cons] at hnd
    cases hmem with
    | head =>
      simp [List.find?]
    | tail _ htail =>
      have hne : (f y == f x) = false := by
        apply beq_false_of_ne
        intro heq
        exact hnd.1 (heq ▸ List.mem_map_of_mem htail)
      simp only [List.find?_cons, hne]
      exact find?_eq_some_of_nodup_map f ys hnd.2 x htail

/-- Lookup a Cap. 571 fine row by printed source key. -/
def findBySource (s : String) : Option Occurrence :=
  cap571FineRows.find? (fun r => r.source == s)

/-- Lookup a Cap. 571 fine row by `(source, ordinal)`. -/
def findBySourceAndOrdinal (s : String) (o : Nat) : Option Occurrence :=
  cap571FineRows.find? (fun r => (r.source, r.ordinal) == (s, o))

/-- Soundness of `findBySource`. -/
theorem cap571_find_by_source_sound (s : String) (r : Occurrence)
    (h : findBySource s = some r) :
    r ∈ cap571FineRows ∧ r.source = s := by
  unfold findBySource at h
  exact ⟨List.mem_of_find?_eq_some h, by simpa [beq_iff_eq] using List.find?_some h⟩

/-- Completeness of `findBySource`, using `cap571_sources_nodup`. -/
theorem cap571_find_by_source_complete (r : Occurrence) (h : r ∈ cap571FineRows) :
    findBySource r.source = some r := by
  unfold findBySource
  exact find?_eq_some_of_nodup_map (fun x : Occurrence => x.source)
    cap571FineRows cap571_sources_nodup.1 r h

/-- Soundness and completeness of `findBySourceAndOrdinal`. -/
theorem cap571_find_by_source_and_ordinal_iff (s : String) (o : Nat) (r : Occurrence) :
    findBySourceAndOrdinal s o = some r ↔
      r ∈ cap571FineRows ∧ r.source = s ∧ r.ordinal = o := by
  unfold findBySourceAndOrdinal
  constructor
  · intro h
    have hmem := List.mem_of_find?_eq_some h
    have heq : r.source = s ∧ r.ordinal = o := by
      simpa [beq_iff_eq] using List.find?_some h
    exact ⟨hmem, heq.1, heq.2⟩
  · rintro ⟨hmem, rfl, rfl⟩
    exact find?_eq_some_of_nodup_map (fun x : Occurrence => (x.source, x.ordinal))
      cap571FineRows cap571_sources_nodup.2 r hmem

/-- The withheld `results/fines.json` key `s112ZP_4_b` (`en = [6]`, `tc = []`) and both
Cap. 571 appointment keys (`s16_1`, `s240_5`) are absent from `cap571FineRows`. -/
theorem cap571_withheld_and_appointment_sources_absent :
    findBySource "s112ZP_4_b" = none ∧
    findBySource "s16_1" = none ∧
    findBySource "s240_5" = none := by
  decide +kernel

/-! ## 6. Cross-ledger link with Cap. 571 appointments · 跨帳本委任條文對照 -/

/-- Exact Cap. 571 entries in `HKLaw.AppointmentsData`: two Commission auditor
duties (`s16_1` with `fsApproval` and `s240_5` unmarked), both edition `2026-11-16`. -/
theorem cap571_appointments_exact :
    cap571Appointments = [cap571_s16_1, cap571_s240_5] ∧
    cap571Appointments.length = 2 ∧
    cap571_s16_1.loc = ⟨"571", "2026-11-16", "s16_1", 145, 145⟩ ∧
    cap571_s16_1.actorEN = "Commission" ∧
    cap571_s16_1.actorTC = "證監會" ∧
    cap571_s16_1.objectEN = .auditor ∧
    cap571_s16_1.hintEN = .fsApproval ∧
    cap571_s16_1.maxYearsEN = none ∧
    cap571_s16_1.maxYearsTC = none ∧
    cap571_s16_1.mandate = some .duty ∧
    cap571_s240_5.loc = ⟨"571", "2026-11-16", "s240_5", 5330, 5335⟩ ∧
    cap571_s240_5.actorEN = "Commission" ∧
    cap571_s240_5.actorTC = "證監會" ∧
    cap571_s240_5.objectEN = .auditor ∧
    cap571_s240_5.hintEN = .unmarked ∧
    cap571_s240_5.maxYearsEN = none ∧
    cap571_s240_5.maxYearsTC = none ∧
    cap571_s240_5.mandate = some .duty := by
  decide +kernel

/-- Every Cap. 571 fine row and every Cap. 571 appointment row share the same
edition date `"2026-11-16"`. -/
theorem cap571_cross_ledger_edition_match :
    ∀ r ∈ cap571FineRows, ∀ a ∈ cap571Appointments, r.version = a.loc.version := by
  decide +kernel

end HKLaw.Cap571FinesLedger
