import HKLaw.AppointedDaysData
import HKLaw.FineData
import HKLaw.TemporalPeriodsData

/-!
# Corporate, finance, tax & wages tail flagship ledger · 公司、金融、稅務及工資主力條例尾段跨帳冊核對

Cross-checks the four remaining active principal flagship ordinances in the
Corporate, Finance, Tax & Wages group across three snapshot ledgers (release
`a06088fd2679d2bf48262ac6`, snapshot date `2026-12-07`), without duplicating
any snapshot row literal:

* `Cap. 32` — *Companies (Winding Up and Miscellaneous Provisions) Ordinance* ·
  《公司(清盤及雜項條文)條例》 (`2025-07-14`, `299` paired main sections, `1`
  caution section): `0` paired Schedule 8 fines (`0` withheld), `40`
  `TemporalPeriodsData` rows, `5` `AppointedDaysData` entries (`1` heading +
  `4` comparison marks).
* `Cap. 155` — *Banking Ordinance* · 《銀行業條例》 (`2026-09-17`, `195` paired
  main sections): `0` paired Schedule 8 fines (`167` withheld keys in
  `results/fines.json`, all with `en: []` and non-empty `tc` — consistent with
  the separate Thirteenth Schedule tier scale vs `Cap. 221` Schedule 8; see
  `HKLaw.Fines.separateScales`), `8` `TemporalPeriodsData` rows, `3`
  `AppointedDaysData` entries (`1` heading + `2` comparison marks). Zero
  overlap with `HKLaw/ExposureLimits.lean`, which models subsidiary rules
  `Cap. 155S`.
* `Cap. 117` — *Stamp Duty Ordinance* · 《印花稅條例》 (`2026-11-16`, `176`
  paired main sections; `2` unpaired EN-only sections `s2A`, `s67` recorded in
  `results/coverage-unpaired.tsv`): `1` paired Schedule 8 fine in `batch003`
  (`s60`, level 6 = HK$100,000, `.liability`, `"custody"`) plus `9` withheld
  keys in `results/fines.json` (all `en: []`, `tc: [2]`), `20`
  `TemporalPeriodsData` rows, `1` `AppointedDaysData` heading (`0` rules).
* `Cap. 608` — *Minimum Wage Ordinance* · 《最低工資條例》 (`2026-08-01`, `18`
  paired main sections): `0` paired Schedule 8 fines (`0` withheld), `0`
  `TemporalPeriodsData` rows, `1` `AppointedDaysData` heading (`0` rules). Zero
  overlap with `HKLaw/Wages.lean`, which models `Cap. 608` wage-period
  minimum-wage calculations.

Note on `Cap. 112` — *Inland Revenue Ordinance* · 《税務條例》 (`2026-11-13`):
marked `pencil_marked=true` in `results/coverage.tsv` with `0` paired main
sections (`main_en=0`, `main_tc=0`), and accordingly has `0` entries in
`FineData` (all 73 blocks), `TemporalPeriodsData`, and
`AppointedDaysData`.

No verbatim statutory text is reproduced here. Official bilingual texts
(Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK; source rights
remain with the HKSAR Government and relevant organisations):
* Cap. 32: https://www.elegislation.gov.hk/hk/cap32!en · https://www.elegislation.gov.hk/hk/cap32!zh-Hant-HK
* Cap. 155: https://www.elegislation.gov.hk/hk/cap155!en · https://www.elegislation.gov.hk/hk/cap155!zh-Hant-HK
* Cap. 155 Schedule 13: https://www.elegislation.gov.hk/hk/cap155/sch13!en · https://www.elegislation.gov.hk/hk/cap155/sch13!zh-Hant-HK
* Cap. 117: https://www.elegislation.gov.hk/hk/cap117!en · https://www.elegislation.gov.hk/hk/cap117!zh-Hant-HK
* Cap. 608: https://www.elegislation.gov.hk/hk/cap608!en · https://www.elegislation.gov.hk/hk/cap608!zh-Hant-HK
* Cap. 112: https://www.elegislation.gov.hk/hk/cap112!en · https://www.elegislation.gov.hk/hk/cap112!zh-Hant-HK
* Cap. 221 Schedule 8: https://www.elegislation.gov.hk/hk/cap221/sch8!en · https://www.elegislation.gov.hk/hk/cap221/sch8!zh-Hant-HK

Caveat: these theorems verify only the extracted snapshot rows, Schedule 8
lookup amounts, temporal-period lexical classifications, appointed-day header
and comparison-mark records, and cross-ledger key consistency within the
principal-ordinance scope. `FineData` indexes only paired explicit `Cap. 221`
Schedule 8 `"level N"` mentions in operational main sections, so `0` rows does
not mean an ordinance lacks direct HK$ fines, daily/fixed/multiplied
penalties, separate-schedule tiers, or subsidiary-legislation Schedule 8 fines
(e.g., `Cap. 32J` in `batch020`). They do not establish offence elements, guilt,
defences, commencement, sentencing discretion, or substantive tax/banking/
winding-up/wage liability.
-/

namespace HKLaw.CorpFinTailLedger

open HKLaw.Fines
open HKLaw.TemporalPeriods
open HKLaw.AppointedDays

set_option maxRecDepth 8192
set_option maxHeartbeats 8000000

def snapshotRelease : String := "a06088fd2679d2bf48262ac6"

def cap32Chapter : String := "32"
def cap117Chapter : String := "117"
def cap155Chapter : String := "155"
def cap608Chapter : String := "608"
def cap112Chapter : String := "112"

def cap32EditionNat : Nat := 20250714
def cap117EditionStr : String := "2026-11-16"
def cap117EditionNat : Nat := 20261116
def cap155EditionNat : Nat := 20260917
def cap608EditionNat : Nat := 20260801

def isTargetChapter (ch : String) : Bool :=
  ch == cap32Chapter || ch == cap117Chapter || ch == cap155Chapter ||
  ch == cap608Chapter || ch == cap112Chapter

/-- Leading section stem before the first underscore (e.g. `"s228A_19"` → `['s','2','2','8','A']`). -/
def sourcePrefix (s : String) : List Char :=
  s.toList.takeWhile (fun c => c != '_')

/-- The nine Cap. 117 locations listed under `withheld` in `results/fines.json`
(all recording `en: []`, `tc: [2]`). -/
def cap117WithheldKeys : List String :=
  ["s15_2", "s18I_3_b", "s19_15", "s37", "s45_7", "s47H_5", "s47J_6", "s58", "s5AAB_8"]

/-- Count of Cap. 155 locations listed under `withheld` in `results/fines.json`
(all `167` unique keys record `en: []` and non-empty `tc`:
`82 × (5)`, `31 × (5, 2)`, `25 × (2)`, `24 × (3)`, `3 × (6)`, `2 × (4)`).
Individual keys are not duplicated into Lean source. -/
def cap155WithheldCount : Nat := 167

/-! ## 1. Fines ledger (`HKLaw.FineData`, all 73 blocks) · 罰款快照 -/

def allFineRows : List Occurrence :=
  Fines.Snapshot.blocks.flatMap Block.rows

def cap32FineRows : List Occurrence := allFineRows.filter (fun r => r.chapter == cap32Chapter)
def cap117FineRows : List Occurrence := allFineRows.filter (fun r => r.chapter == cap117Chapter)
def cap155FineRows : List Occurrence := allFineRows.filter (fun r => r.chapter == cap155Chapter)
def cap608FineRows : List Occurrence := allFineRows.filter (fun r => r.chapter == cap608Chapter)
def cap112FineRows : List Occurrence := allFineRows.filter (fun r => r.chapter == cap112Chapter)

private theorem blocks_split_batch003 :
    Fines.Snapshot.blocks =
      Fines.Snapshot.blocks.take 2 ++ [Fines.Snapshot.batch003] ++ Fines.Snapshot.blocks.drop 3 := rfl

private theorem filter_eq_nil_of_all_not {α : Type} {xs : List α} {p : α → Bool}
    (h : xs.all (fun x => !p x) = true) :
    xs.filter p = [] := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.all_cons, Bool.and_eq_true, Bool.not_eq_true'] at h
    simp only [List.filter_cons, h.1, Bool.false_eq_true, ↓reduceIte]
    exact ih h.2

private theorem flatMap_filter_eq_nil {α β : Type} {xs : List α} {f : α → List β} {p : β → Bool}
    (h : xs.all (fun x => (f x).all (fun y => !p y)) = true) :
    (xs.flatMap f).filter p = [] := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.all_cons, Bool.and_eq_true] at h
    simp only [List.flatMap_cons, List.filter_append, filter_eq_nil_of_all_not h.1,
      List.nil_append]
    exact ih h.2

theorem fine_snapshot_block_counts :
    Fines.Snapshot.blocks.length = 73 ∧
    (Fines.Snapshot.blocks.take 2).all (fun b =>
      b.rows.all (fun r => r.chapter != cap117Chapter)) = true ∧
    (Fines.Snapshot.batch003.rows.filter (fun r => r.chapter == cap117Chapter)).length = 1 ∧
    (Fines.Snapshot.blocks.drop 3).all (fun b =>
      b.rows.all (fun r => r.chapter != cap117Chapter)) = true ∧
    Fines.Snapshot.blocks.all (fun b =>
      b.rows.all (fun r =>
        r.chapter != cap32Chapter &&
        r.chapter != cap155Chapter &&
        r.chapter != cap608Chapter &&
        r.chapter != cap112Chapter)) = true := by
  decide +kernel

private theorem cap117FineRows_eq_batch003 :
    cap117FineRows =
      Fines.Snapshot.batch003.rows.filter (fun r => r.chapter == cap117Chapter) := by
  unfold cap117FineRows allFineRows
  rw [blocks_split_batch003]
  have htake : ((Fines.Snapshot.blocks.take 2).flatMap Block.rows).filter
      (fun r => r.chapter == cap117Chapter) = [] :=
    flatMap_filter_eq_nil fine_snapshot_block_counts.2.1
  have hdrop : ((Fines.Snapshot.blocks.drop 3).flatMap Block.rows).filter
      (fun r => r.chapter == cap117Chapter) = [] :=
    flatMap_filter_eq_nil fine_snapshot_block_counts.2.2.2.1
  simp only [List.flatMap_append, List.flatMap_cons, List.flatMap_nil, List.append_nil,
    List.filter_append, htake, hdrop, List.nil_append]

private theorem fine_zero_of_all_ne {ch : String}
    (h : Fines.Snapshot.blocks.all (fun b => b.rows.all (fun r => r.chapter != ch)) = true) :
    allFineRows.filter (fun r => r.chapter == ch) = [] :=
  flatMap_filter_eq_nil h

theorem cap117_fine_exact :
    cap117FineRows.length = 1 ∧
    cap117FineRows.all (fun r =>
      r.chapter == cap117Chapter &&
      r.version == cap117EditionStr &&
      r.source == "s60" &&
      r.ordinal == 1 &&
      r.level == 6 &&
      r.hkd == 100000 &&
      r.cue == .liability &&
      r.flags == "custody") = true ∧
    cap32FineRows = [] ∧
    cap155FineRows = [] ∧
    cap608FineRows = [] ∧
    cap112FineRows = [] := by
  have hall := List.all_eq_true.mp fine_snapshot_block_counts.2.2.2.2
  have h32 : cap32FineRows = [] := by
    apply fine_zero_of_all_ne
    refine List.all_eq_true.mpr fun b hb => List.all_eq_true.mpr fun r hr => ?_
    have hrow := List.all_eq_true.mp (hall b hb) r hr
    simp only [Bool.and_eq_true] at hrow
    exact hrow.1.1.1
  have h155 : cap155FineRows = [] := by
    apply fine_zero_of_all_ne
    refine List.all_eq_true.mpr fun b hb => List.all_eq_true.mpr fun r hr => ?_
    have hrow := List.all_eq_true.mp (hall b hb) r hr
    simp only [Bool.and_eq_true] at hrow
    exact hrow.1.1.2
  have h608 : cap608FineRows = [] := by
    apply fine_zero_of_all_ne
    refine List.all_eq_true.mpr fun b hb => List.all_eq_true.mpr fun r hr => ?_
    have hrow := List.all_eq_true.mp (hall b hb) r hr
    simp only [Bool.and_eq_true] at hrow
    exact hrow.1.2
  have h112 : cap112FineRows = [] := by
    apply fine_zero_of_all_ne
    refine List.all_eq_true.mpr fun b hb => List.all_eq_true.mpr fun r hr => ?_
    have hrow := List.all_eq_true.mp (hall b hb) r hr
    simp only [Bool.and_eq_true] at hrow
    exact hrow.2
  have h117 :
      (Fines.Snapshot.batch003.rows.filter (fun r => r.chapter == cap117Chapter)).all (fun r =>
        r.chapter == cap117Chapter &&
        r.version == cap117EditionStr &&
        r.source == "s60" &&
        r.ordinal == 1 &&
        r.level == 6 &&
        r.hkd == 100000 &&
        r.cue == .liability &&
        r.flags == "custody") = true := by
    decide +kernel
  rw [cap117FineRows_eq_batch003]
  exact ⟨fine_snapshot_block_counts.2.2.1, h117, h32, h155, h608, h112⟩

theorem cap117_fine_in_batch003 (r : Occurrence) (hr : r ∈ cap117FineRows) :
    r ∈ Fines.Snapshot.batch003.rows := by
  rw [cap117FineRows_eq_batch003] at hr
  exact (List.mem_filter.mp hr).1

theorem cap117_fine_schedule8_sound (r : Occurrence) (hr : r ∈ cap117FineRows) :
    0 < r.ordinal ∧ Fines.amount r.level = some r.hkd :=
  Fines.Block.sound Fines.Snapshot.batch003 r (cap117_fine_in_batch003 r hr)

theorem cap117_withheld_keys_absent :
    cap117WithheldKeys.length = 9 ∧
    cap117WithheldKeys.Nodup ∧
    ∀ k ∈ cap117WithheldKeys, ∀ r ∈ cap117FineRows, r.source ≠ k := by
  have hlen : cap117WithheldKeys.length = 9 ∧ cap117WithheldKeys.Nodup := by decide
  have hall : cap117WithheldKeys.all (fun k =>
      (Fines.Snapshot.batch003.rows.filter (fun r => r.chapter == cap117Chapter)).all
        (fun r => r.source != k)) = true := by
    decide +kernel
  refine ⟨hlen.1, hlen.2, ?_⟩
  intro k hk r hr
  rw [cap117FineRows_eq_batch003] at hr
  exact bne_iff_ne.mp (List.all_eq_true.mp (List.all_eq_true.mp hall k hk) r hr)

/-- Links `Cap. 155`'s empty Schedule 8 paired fine slice to the separate-scale
control proved in `HKLaw.Fines.separateScales` (`Cap. 155` Thirteenth Schedule
tier 5 is HK$100,000, distinct from `Cap. 221` Schedule 8 level 5 at HK$50,000).
The `167` withheld count comes from `results/fines.json`. -/
theorem cap155_no_paired_fines_separate_scale :
    cap155FineRows = [] ∧
    cap155WithheldCount = 167 ∧
    Fines.bankTier 5 = some 100000 ∧
    Fines.amount 5 = some 50000 ∧
    Fines.bankTier 5 ≠ Fines.amount 5 := by
  exact ⟨cap117_fine_exact.2.2.2.1, rfl, Fines.separateScales⟩

/-! ## 2. Temporal periods ledger (`HKLaw.TemporalPeriodsData`) · 時限條文快照 -/

def cap32TemporalRows : List TemporalPeriods.Row :=
  TemporalPeriods.Snapshot.rows.filter (fun r => r.chapter == cap32Chapter)

def cap117TemporalRows : List TemporalPeriods.Row :=
  TemporalPeriods.Snapshot.rows.filter (fun r => r.chapter == cap117Chapter)

def cap155TemporalRows : List TemporalPeriods.Row :=
  TemporalPeriods.Snapshot.rows.filter (fun r => r.chapter == cap155Chapter)

def cap608TemporalRows : List TemporalPeriods.Row :=
  TemporalPeriods.Snapshot.rows.filter (fun r => r.chapter == cap608Chapter)

def cap112TemporalRows : List TemporalPeriods.Row :=
  TemporalPeriods.Snapshot.rows.filter (fun r => r.chapter == cap112Chapter)

theorem temporal_row_valid_of_mem (r : TemporalPeriods.Row)
    (hr : r ∈ TemporalPeriods.Snapshot.rows) :
    r.valid = true :=
  List.all_eq_true.mp TemporalPeriods.Snapshot.checked r hr

theorem temporal_counts_editions_and_nodup :
    cap32TemporalRows.length = 40 ∧
    cap32TemporalRows.all (fun r => r.version == cap32EditionNat) = true ∧
    (cap32TemporalRows.map (·.printed)).Nodup ∧
    (cap32TemporalRows.map (·.temporalId)).Nodup ∧
    cap117TemporalRows.length = 20 ∧
    cap117TemporalRows.all (fun r => r.version == cap117EditionNat) = true ∧
    (cap117TemporalRows.map (·.printed)).Nodup ∧
    (cap117TemporalRows.map (·.temporalId)).Nodup ∧
    cap155TemporalRows.length = 8 ∧
    cap155TemporalRows.all (fun r => r.version == cap155EditionNat) = true ∧
    (cap155TemporalRows.map (·.printed)).Nodup ∧
    (cap155TemporalRows.map (·.temporalId)).Nodup ∧
    cap608TemporalRows = [] ∧
    cap112TemporalRows = [] := by
  decide +kernel

theorem cap32_temporal_splits :
    (cap32TemporalRows.filter (fun r => r.part == "P5")).length = 34 ∧
    (cap32TemporalRows.filter (fun r => r.part == "P6")).length = 3 ∧
    (cap32TemporalRows.filter (fun r => r.part == "P2")).length = 2 ∧
    (cap32TemporalRows.filter (fun r => r.part == "P13")).length = 1 ∧
    (cap32TemporalRows.filter (fun r => r.block == "content")).length = 34 ∧
    (cap32TemporalRows.filter (fun r => r.block == "leadIn")).length = 6 ∧
    (cap32TemporalRows.filter (fun r => r.en.unit == .day)).length = 29 ∧
    (cap32TemporalRows.filter (fun r => r.en.unit == .month)).length = 7 ∧
    (cap32TemporalRows.filter (fun r => r.en.unit == .week)).length = 2 ∧
    (cap32TemporalRows.filter (fun r => r.en.unit == .business)).length = 2 ∧
    (cap32TemporalRows.filter (fun r => r.tc.unit == .officeDay)).length = 2 ∧
    (cap32TemporalRows.filter (fun r => r.en.wording == .within)).length = 32 ∧
    (cap32TemporalRows.filter (fun r => r.en.wording == .byDay)).length = 6 ∧
    (cap32TemporalRows.filter (fun r => r.en.wording == .beforeExpiry)).length = 2 ∧
    (cap32TemporalRows.filter (fun r => r.tc.wording == .within)).length = 38 ∧
    (cap32TemporalRows.filter (fun r => r.tc.wording == .beforeExpiry)).length = 2 ∧
    (cap32TemporalRows.filter (fun r => r.en.origin == .after)).length = 31 ∧
    (cap32TemporalRows.filter (fun r => r.en.origin == .fromDay)).length = 9 ∧
    (cap32TemporalRows.filter (fun r => r.route == .after)).length = 31 ∧
    (cap32TemporalRows.filter (fun r => r.route == .startReview)).length = 9 ∧
    (cap32TemporalRows.filter (fun r => r.profile == .ordinary)).length = 38 ∧
    (cap32TemporalRows.filter (fun r => r.profile == .unresolved)).length = 2 := by
  decide +kernel

theorem cap32_temporal_invariants :
    cap32TemporalRows.all (fun r =>
      r.en.n == r.tc.n &&
      r.en.origin == r.tc.origin &&
      r.definition == "-" &&
      ((r.route == .after) == (r.en.origin == .after)) &&
      ((r.en.unit != r.tc.unit) == (r.profile == .unresolved)) &&
      ((r.en.wording != r.tc.wording) == (r.en.wording == .byDay && r.tc.wording == .within)) &&
      ((r.profile == .unresolved) == (r.en.unit == .business && r.tc.unit == .officeDay))) = true ∧
    (cap32TemporalRows.filter (fun r => r.profile == .unresolved)).map (·.printed) =
      ["s207F_2_b", "s296E_6"] := by
  decide +kernel

theorem cap117_temporal_splits :
    (cap117TemporalRows.filter (fun r => r.part == "P2")).length = 6 ∧
    (cap117TemporalRows.filter (fun r => r.part == "P3A")).length = 4 ∧
    (cap117TemporalRows.filter (fun r => r.part == "P5B")).length = 4 ∧
    (cap117TemporalRows.filter (fun r => r.part == "P5A")).length = 3 ∧
    (cap117TemporalRows.filter (fun r => r.part == "P5")).length = 2 ∧
    (cap117TemporalRows.filter (fun r => r.part == "P3")).length = 1 ∧
    (cap117TemporalRows.filter (fun r => r.block == "content")).length = 17 ∧
    (cap117TemporalRows.filter (fun r => r.block == "leadIn")).length = 3 ∧
    (cap117TemporalRows.filter (fun r => r.en.unit == .day)).length = 12 ∧
    (cap117TemporalRows.filter (fun r => r.en.unit == .month)).length = 8 ∧
    (cap117TemporalRows.filter (fun r => r.en.wording == .within)).length = 16 ∧
    (cap117TemporalRows.filter (fun r => r.en.wording == .byDay)).length = 2 ∧
    (cap117TemporalRows.filter (fun r => r.en.wording == .beforeExpiry)).length = 1 ∧
    (cap117TemporalRows.filter (fun r => r.en.wording == .atExpiry)).length = 1 ∧
    (cap117TemporalRows.filter (fun r => r.tc.wording == .within)).length = 18 ∧
    (cap117TemporalRows.filter (fun r => r.en.origin == .after)).length = 10 ∧
    (cap117TemporalRows.filter (fun r => r.en.origin == .fromDay)).length = 10 ∧
    (cap117TemporalRows.filter (fun r => r.route == .after)).length = 10 ∧
    (cap117TemporalRows.filter (fun r => r.route == .startReview)).length = 10 ∧
    (cap117TemporalRows.filter (fun r => r.profile == .ordinary)).length = 20 := by
  decide +kernel

theorem cap117_temporal_invariants :
    cap117TemporalRows.all (fun r =>
      r.en.n == r.tc.n &&
      r.en.unit == r.tc.unit &&
      r.en.origin == r.tc.origin &&
      r.profile == .ordinary &&
      r.definition == "-" &&
      ((r.route == .after) == (r.en.origin == .after)) &&
      ((r.en.wording != r.tc.wording) == (r.en.wording == .byDay && r.tc.wording == .within))) = true ∧
    (cap117TemporalRows.filter (fun r => r.en.wording == .byDay)).map (·.printed) =
      ["s29DF_3_c", "s29DF_4_b"] ∧
    (cap117TemporalRows.filter (fun r => r.en.wording == .beforeExpiry)).map (·.printed) =
      ["s19A_1"] ∧
    (cap117TemporalRows.filter (fun r => r.en.wording == .atExpiry)).map (·.printed) =
      ["s47L_7_a"] := by
  decide +kernel

theorem cap155_temporal_splits :
    (cap155TemporalRows.filter (fun r => r.part == "P4")).length = 2 ∧
    (cap155TemporalRows.filter (fun r => r.part == "P11")).length = 2 ∧
    (cap155TemporalRows.filter (fun r => r.part == "P8")).length = 1 ∧
    (cap155TemporalRows.filter (fun r => r.part == "P13")).length = 1 ∧
    (cap155TemporalRows.filter (fun r => r.part == "P20A")).length = 1 ∧
    (cap155TemporalRows.filter (fun r => r.part == "P21")).length = 1 ∧
    (cap155TemporalRows.filter (fun r => r.block == "content")).length = 6 ∧
    (cap155TemporalRows.filter (fun r => r.block == "leadIn")).length = 2 ∧
    (cap155TemporalRows.filter (fun r => r.en.unit == .month)).length = 5 ∧
    (cap155TemporalRows.filter (fun r => r.en.unit == .day)).length = 2 ∧
    (cap155TemporalRows.filter (fun r => r.en.unit == .business)).length = 1 ∧
    (cap155TemporalRows.filter (fun r => r.en.wording == .byDay)).length = 4 ∧
    (cap155TemporalRows.filter (fun r => r.en.wording == .within)).length = 3 ∧
    (cap155TemporalRows.filter (fun r => r.en.wording == .beforeExpiry)).length = 1 ∧
    (cap155TemporalRows.filter (fun r => r.tc.wording == .within)).length = 7 ∧
    (cap155TemporalRows.filter (fun r => r.en.origin == .after)).length = 7 ∧
    (cap155TemporalRows.filter (fun r => r.en.origin == .fromDay)).length = 1 ∧
    (cap155TemporalRows.filter (fun r => r.route == .after)).length = 7 ∧
    (cap155TemporalRows.filter (fun r => r.route == .startReview)).length = 1 ∧
    (cap155TemporalRows.filter (fun r => r.profile == .ordinary)).length = 7 ∧
    (cap155TemporalRows.filter (fun r => r.profile == .unresolved)).length = 1 := by
  decide +kernel

theorem cap155_temporal_invariants :
    cap155TemporalRows.all (fun r =>
      r.en.n == r.tc.n &&
      r.en.unit == r.tc.unit &&
      r.en.origin == r.tc.origin &&
      r.definition == "-" &&
      ((r.route == .after) == (r.en.origin == .after)) &&
      ((r.en.wording != r.tc.wording) == (r.en.wording == .byDay && r.tc.wording == .within)) &&
      ((r.profile == .unresolved) == (r.en.unit == .business))) = true ∧
    (cap155TemporalRows.filter (fun r => r.profile == .unresolved)).map (·.printed) = ["s20_4_b"] ∧
    (cap155TemporalRows.filter (fun r => r.route == .startReview)).map (·.printed) = ["s70_4"] := by
  decide +kernel

/-- Across all four active ordinances, every `.business` row remains
`.unresolved` (`definition = "-"`) under `TemporalPeriods.dictionary`.
Notably, `Cap. 32` pairs EN `.business` with TC `.officeDay` (2 rows), while
`Cap. 155` pairs EN `.business` with TC `.business` (1 row). -/
theorem business_unit_rows_all_unresolved :
    let allRows := cap32TemporalRows ++ cap117TemporalRows ++ cap155TemporalRows ++ cap608TemporalRows
    (allRows.filter (fun r => r.en.unit == .business)).length = 3 ∧
    allRows.all (fun r =>
      (r.en.unit != .business) || (r.profile == .unresolved && r.definition == "-")) = true := by
  decide +kernel

/-! ## 3. Appointed days ledger (`HKLaw.AppointedDaysData`) · 指定日期快照 -/

def cap32Headers : List AppointedDays.Header :=
  AppointedDays.Snapshot.headers.filter (fun h => h.chapter == cap32Chapter)

def cap117Headers : List AppointedDays.Header :=
  AppointedDays.Snapshot.headers.filter (fun h => h.chapter == cap117Chapter)

def cap155Headers : List AppointedDays.Header :=
  AppointedDays.Snapshot.headers.filter (fun h => h.chapter == cap155Chapter)

def cap608Headers : List AppointedDays.Header :=
  AppointedDays.Snapshot.headers.filter (fun h => h.chapter == cap608Chapter)

def cap112Headers : List AppointedDays.Header :=
  AppointedDays.Snapshot.headers.filter (fun h => h.chapter == cap112Chapter)

def cap32Rules : List AppointedDays.Rule := AppointedDays.Snapshot.bySource cap32Chapter
def cap117Rules : List AppointedDays.Rule := AppointedDays.Snapshot.bySource cap117Chapter
def cap155Rules : List AppointedDays.Rule := AppointedDays.Snapshot.bySource cap155Chapter
def cap608Rules : List AppointedDays.Rule := AppointedDays.Snapshot.bySource cap608Chapter
def cap112Rules : List AppointedDays.Rule := AppointedDays.Snapshot.bySource cap112Chapter

theorem appointed_headers_exact :
    cap32Headers.length = 1 ∧
    cap32Headers.all (fun h =>
      h.law == .ordinance && h.version == cap32EditionNat &&
      h.style == .bare && h.date == some 19330701) = true ∧
    cap155Headers.length = 1 ∧
    cap155Headers.all (fun h =>
      h.law == .ordinance && h.version == cap155EditionNat &&
      h.style == .citation && h.date == some 19860901) = true ∧
    cap117Headers.length = 1 ∧
    cap117Headers.all (fun h =>
      h.law == .ordinance && h.version == cap117EditionNat &&
      h.style == .citation && h.date == some 19810701) = true ∧
    cap608Headers.length = 1 ∧
    cap608Headers.all (fun h =>
      h.law == .ordinance && h.version == cap608EditionNat &&
      h.style == .citation && h.date == some 20101112) = true ∧
    cap112Headers = [] := by
  decide +kernel

private def ruleEq (a b : AppointedDays.Rule) : Bool :=
  a.issuer == b.issuer && decide (a.law = b.law) && a.version == b.version &&
  decide (a.source = b.source) && a.location == b.location && decide (a.route = b.route) &&
  a.target.chapter == b.target.chapter && a.target.version == b.target.version &&
  a.target.provision == b.target.provision && a.target.limit == b.target.limit &&
  a.en == b.en && a.tc == b.tc

private theorem ruleEq_iff (a b : AppointedDays.Rule) : ruleEq a b = true ↔ a = b := by
  cases a with
  | mk i1 l1 v1 s1 loc1 r1 t1 en1 tc1 =>
    cases b with
    | mk i2 l2 v2 s2 loc2 r2 t2 en2 tc2 =>
      cases t1; cases t2
      simp only [ruleEq, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq,
        AppointedDays.Rule.mk.injEq, AppointedDays.Scope.mk.injEq]
      constructor
      · intro ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩, h7⟩, h8⟩, h9⟩, h10⟩, h11⟩, h12⟩
        exact ⟨h1, h2, h3, h4, h5, h6, ⟨h7, h8, h9, h10⟩, h11, h12⟩
      · intro ⟨h1, h2, h3, h4, h5, h6, ⟨h7, h8, h9, h10⟩, h11, h12⟩
        exact ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩, h7⟩, h8⟩, h9⟩, h10⟩, h11⟩, h12⟩

private local instance : DecidableEq AppointedDays.Rule :=
  fun a b => decidable_of_iff (ruleEq a b = true) (ruleEq_iff a b)

theorem appointed_rules_exact :
    cap32Rules = [
      AppointedDays.Snapshot.cap32_mark_s228A_19,
      AppointedDays.Snapshot.cap32_mark_s300A_8,
      AppointedDays.Snapshot.cap32_mark_s300B_7,
      AppointedDays.Snapshot.cap32_mark_s40A_1
    ] ∧
    cap155Rules = [
      AppointedDays.Snapshot.cap155_mark_s3_1_c_ii,
      AppointedDays.Snapshot.cap155_mark_s3_5_b
    ] ∧
    cap117Rules = [] ∧
    cap608Rules = [] ∧
    cap112Rules = [] ∧
    (cap32Headers.length + cap32Rules.length = 5) ∧
    (cap155Headers.length + cap155Rules.length = 3) ∧
    (cap117Headers.length + cap117Rules.length = 1) ∧
    (cap608Headers.length + cap608Rules.length = 1) ∧
    (cap112Headers.length + cap112Rules.length = 0) := by
  decide +kernel

theorem appointed_boundaries_and_marks :
    AppointedDays.Snapshot.cap32_mark_s228A_19.boundary = some 20040213 ∧
    AppointedDays.Snapshot.cap32_mark_s300A_8.boundary = some 19840831 ∧
    AppointedDays.Snapshot.cap32_mark_s300B_7.boundary = some 19840831 ∧
    AppointedDays.Snapshot.cap32_mark_s40A_1.boundary = some 19730301 ∧
    AppointedDays.Snapshot.cap155_mark_s3_1_c_ii.boundary = some 20140303 ∧
    AppointedDays.Snapshot.cap155_mark_s3_5_b.boundary = some 20140303 ∧
    cap32Rules.all (fun r => r.source == .comparison && r.target.limit == "#" && r.version == cap32EditionNat) = true ∧
    cap155Rules.all (fun r => r.source == .comparison && r.target.limit == "*" && r.version == cap155EditionNat) = true := by
  decide +kernel

theorem appointed_no_external_rules_targeting_group :
    (AppointedDays.Snapshot.rules.filter (fun r =>
      isTargetChapter r.target.chapter && r.issuer != r.target.chapter)) = [] := by
  decide +kernel

/-! ## 4. Cross-ledger consistency & location disjointness · 跨帳冊一致性及位置互斥 -/

theorem cross_ledger_editions_consistent :
    (cap32TemporalRows.all (fun r => r.version == cap32EditionNat) &&
      cap32Headers.all (fun h => h.version == cap32EditionNat) &&
      cap32Rules.all (fun r => r.version == cap32EditionNat)) = true ∧
    (cap117FineRows.all (fun r => r.version == cap117EditionStr) &&
      cap117TemporalRows.all (fun r => r.version == cap117EditionNat) &&
      cap117Headers.all (fun h => h.version == cap117EditionNat)) = true ∧
    (cap155TemporalRows.all (fun r => r.version == cap155EditionNat) &&
      cap155Headers.all (fun h => h.version == cap155EditionNat) &&
      cap155Rules.all (fun r => r.version == cap155EditionNat)) = true ∧
    cap608Headers.all (fun h => h.version == cap608EditionNat) = true := by
  rw [cap117FineRows_eq_batch003]
  decide +kernel

theorem cap117_fine_disjoint_from_temporal :
    ∀ f ∈ cap117FineRows, ∀ t ∈ cap117TemporalRows,
      f.source ≠ t.printed ∧ sourcePrefix f.source ≠ sourcePrefix t.printed := by
  have hall : (Fines.Snapshot.batch003.rows.filter (fun r => r.chapter == cap117Chapter)).all (fun f =>
      cap117TemporalRows.all (fun t =>
        decide (f.source ≠ t.printed ∧ sourcePrefix f.source ≠ sourcePrefix t.printed))) = true := by
    decide +kernel
  intro f hf t ht
  rw [cap117FineRows_eq_batch003] at hf
  exact of_decide_eq_true (List.all_eq_true.mp (List.all_eq_true.mp hall f hf) t ht)

theorem cap117_withheld_exact_disjoint_from_temporal :
    ∀ k ∈ cap117WithheldKeys, ∀ t ∈ cap117TemporalRows, k ≠ t.printed := by
  have hall : cap117WithheldKeys.all (fun k =>
      cap117TemporalRows.all (fun t => k != t.printed)) = true := by
    decide +kernel
  intro k hk t ht
  exact bne_iff_ne.mp (List.all_eq_true.mp (List.all_eq_true.mp hall k hk) t ht)

theorem cap32_temporal_exact_disjoint_from_appointed_marks :
    (∀ t ∈ cap32TemporalRows, ∀ r ∈ cap32Rules, t.printed ≠ r.target.provision) ∧
    (cap32TemporalRows.filter (fun t =>
      cap32Rules.any (fun r => sourcePrefix t.printed == sourcePrefix r.target.provision))).length = 8 := by
  have hall : cap32TemporalRows.all (fun t =>
      cap32Rules.all (fun r => t.printed != r.target.provision)) = true := by
    decide +kernel
  have hpref : (cap32TemporalRows.filter (fun t =>
      cap32Rules.any (fun r => sourcePrefix t.printed == sourcePrefix r.target.provision))).length = 8 := by
    decide +kernel
  refine ⟨?_, hpref⟩
  intro t ht r hr
  exact bne_iff_ne.mp (List.all_eq_true.mp (List.all_eq_true.mp hall t ht) r hr)

theorem cap155_temporal_disjoint_from_appointed_marks :
    ∀ t ∈ cap155TemporalRows, ∀ r ∈ cap155Rules,
      t.printed ≠ r.target.provision ∧ sourcePrefix t.printed ≠ sourcePrefix r.target.provision := by
  have hall : cap155TemporalRows.all (fun t =>
      cap155Rules.all (fun r =>
        decide (t.printed ≠ r.target.provision ∧
          sourcePrefix t.printed ≠ sourcePrefix r.target.provision))) = true := by
    decide +kernel
  intro t ht r hr
  exact of_decide_eq_true (List.all_eq_true.mp (List.all_eq_true.mp hall t ht) r hr)

end HKLaw.CorpFinTailLedger
