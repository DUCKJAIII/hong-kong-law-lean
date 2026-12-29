import HKLaw.CorporateData

/-!
# Cap. 622 fines ledger reconciliation · 第 622 章罰款分類帳核對

Reconciles the 239 Companies Ordinance (Cap. 622) snapshot penalty rows in
`HKLaw.Fines.Snapshot` (`batch066`–`batch069`, edition `2026-11-16`, release
`a06088fd2679d2bf48262ac6`) against Cap. 221 Schedule 8 fine amounts and the
52 responsible-person contravention clauses in `HKLaw.CorporateBreach.rules`.

Source data: Department of Justice via DATA.GOV.HK.
The HKSAR Government and relevant organisations retain rights in the source data.
- Cap. 622 (EN): https://www.elegislation.gov.hk/hk/cap622!en
- Cap. 622 (TC): https://www.elegislation.gov.hk/hk/cap622!zh-Hant-HK
- Cap. 221 Sch. 8 (EN): https://www.elegislation.gov.hk/hk/cap221/sch8!en
- Cap. 221 Sch. 8 (TC): https://www.elegislation.gov.hk/hk/cap221/sch8!zh-Hant-HK

No verbatim Cap. 622 statutory text is quoted here. This module checks
structural agreement between extracted snapshot rows, Schedule 8 levels,
section-level flags, and the modelled corporate breach clauses. It does not
determine offence elements, defences, guilt, or sentencing discretion.
-/

namespace HKLaw.Cap622FinesLedger

open HKLaw.Fines
open HKLaw.Fines.Snapshot
open HKLaw.CorporateBreach

/-- Cap. 622 rows extracted from `batch066` (5 rows). -/
def cap622Batch66 : List Occurrence :=
  batch066.rows.filter (fun r => r.chapter == "622")

/-- Cap. 622 rows extracted from `batch067` (80 rows). -/
def cap622Batch67 : List Occurrence :=
  batch067.rows.filter (fun r => r.chapter == "622")

/-- Cap. 622 rows extracted from `batch068` (80 rows). -/
def cap622Batch68 : List Occurrence :=
  batch068.rows.filter (fun r => r.chapter == "622")

/-- Cap. 622 rows extracted from `batch069` (74 rows). -/
def cap622Batch69 : List Occurrence :=
  batch069.rows.filter (fun r => r.chapter == "622")

/-- All 239 Cap. 622 penalty rows derived directly from `HKLaw.Fines.Snapshot`. -/
def cap622FineRows : List Occurrence :=
  cap622Batch66 ++ cap622Batch67 ++ cap622Batch68 ++ cap622Batch69

/-- Split a character list on a delimiter, omitting empty segments. -/
private def splitChars (sep : Char) : List Char → List Char → List (List Char)
  | [], [] => []
  | [], acc => [acc.reverse]
  | c :: cs, acc =>
    if c == sep then
      if acc.isEmpty then splitChars sep cs []
      else acc.reverse :: splitChars sep cs []
    else splitChars sep cs (c :: acc)

/-- Comma-separated flag tokens as character lists; `"-"` represents no flags. -/
def flagTokenChars (s : String) : List (List Char) :=
  let cs := s.toList
  if cs == ['-'] then [] else splitChars ',' cs []

/-- Comma-separated flag tokens as strings; `"-"` yields `[]`. -/
def flagTokens (s : String) : List String :=
  (flagTokenChars s).map String.ofList

/-- Kernel-friendly exact token membership test over `flags`. -/
def hasFlag (tok s : String) : Bool :=
  (flagTokenChars s).contains tok.toList

/-- The five section-level flag tokens appearing in Cap. 622 snapshot rows. -/
def knownFlags : List String :=
  ["continuing", "custody", "mode", "qualification", "rulemaking"]

/-- Exact Cap. 622 source lookup over `cap622FineRows`. -/
def findBySource (src : String) : Option Occurrence :=
  cap622FineRows.find? (fun r => r.source == src)

/-- Exact lookup in `HKLaw.CorporateBreach.rules` by clause source citation. -/
def findCorporateClause (src : String) : Option Clause :=
  CorporateBreach.rules.find? (fun c => c.source == src)

/-- Predicate identifying Cap. 622 `.liability` rows covered by `CorporateBreach.rules`. -/
def isCorporateLiability (r : Occurrence) : Bool :=
  (r.cue == .liability) && (CorporateBreach.rules.any (fun c => c.source == r.source))

/-- Predicate identifying Cap. 622 `.liability` rows outside `CorporateBreach.rules`. -/
def isUnmodelledLiability (r : Occurrence) : Bool :=
  (r.cue == .liability) && !(CorporateBreach.rules.any (fun c => c.source == r.source))

/-- Count Cap. 622 rows matching a given fine level. -/
def levelCount (lvl : Nat) : Nat :=
  (cap622FineRows.filter (fun r => r.level == lvl)).length

/-- Count Cap. 622 rows matching a given cue classification. -/
def cueCount (c : Cue) : Nat :=
  (cap622FineRows.filter (fun r => r.cue == c)).length

/-- Count Cap. 622 rows carrying a given section-level flag token. -/
def flagCount (tok : String) : Nat :=
  (cap622FineRows.filter (fun r => hasFlag tok r.flags)).length

/-- Count Cap. 622 rows with an exact `flags` string. -/
def exactFlagsCount (raw : String) : Nat :=
  (cap622FineRows.filter (fun r => r.flags == raw)).length

/-- Count rows in a filtered subset matching a given fine level. -/
def subsetLevelCount (p : Occurrence → Bool) (lvl : Nat) : Nat :=
  (cap622FineRows.filter (fun r => p r && r.level == lvl)).length

/-! ## Batch boundaries, edition, and uniqueness · 批次邊界、版本及唯一性 -/

theorem cap622_batch_counts :
    cap622Batch66.length = 5 ∧
    cap622Batch67.length = 80 ∧
    cap622Batch68.length = 80 ∧
    cap622Batch69.length = 74 ∧
    cap622FineRows.length = 239 := by
  decide +kernel

theorem adjacent_batches_exclude_cap622 :
    batch065.rows.all (fun r => r.chapter != "622") = true ∧
    batch070.rows.all (fun r => r.chapter != "622") = true := by
  decide +kernel

private theorem mem_cap622_source_block (r : Occurrence) (h : r ∈ cap622FineRows) :
    (r ∈ batch066.rows ∨ r ∈ batch067.rows ∨ r ∈ batch068.rows ∨ r ∈ batch069.rows) ∧
    r.chapter = "622" := by
  simp only [cap622FineRows, cap622Batch66, cap622Batch67, cap622Batch68, cap622Batch69,
    List.mem_append, List.mem_filter, beq_iff_eq] at h
  rcases h with ((⟨hb, hc⟩ | ⟨hb, hc⟩) | ⟨hb, hc⟩) | ⟨hb, hc⟩
  · exact ⟨Or.inl hb, hc⟩
  · exact ⟨Or.inr (Or.inl hb), hc⟩
  · exact ⟨Or.inr (Or.inr (Or.inl hb)), hc⟩
  · exact ⟨Or.inr (Or.inr (Or.inr hb)), hc⟩

theorem cap622_rows_chapter (r : Occurrence) (h : r ∈ cap622FineRows) :
    r.chapter = "622" :=
  (mem_cap622_source_block r h).2

private theorem cap622_version_and_ordinal_all :
    cap622FineRows.all (fun r => r.version == "2026-11-16" && r.ordinal == 1) = true := by
  decide +kernel

theorem cap622_version_and_ordinal (r : Occurrence) (h : r ∈ cap622FineRows) :
    r.version = "2026-11-16" ∧ r.ordinal = 1 := by
  have hrow := List.all_eq_true.mp cap622_version_and_ordinal_all r h
  simpa using hrow

theorem cap622_sources_nodup :
    (cap622FineRows.map Occurrence.source).Nodup := by
  decide +kernel

theorem cap622_source_ordinal_nodup :
    (cap622FineRows.map fun r => (r.source, r.ordinal)).Nodup := by
  have h := cap622_sources_nodup
  rw [show (cap622FineRows.map fun r => (r.source, r.ordinal)) =
      (cap622FineRows.map Occurrence.source).map (fun s => (s, 1)) by
    rw [List.map_map]
    apply List.map_congr_left
    intro r hr
    simp [(cap622_version_and_ordinal r hr).2]]
  exact h.map (fun s => (s, 1)) (fun _ _ hne heq => hne (congrArg Prod.fst heq))

/-! ## Schedule 8 agreement and cue partition · 附表 8 核對及提示詞分類 -/

/-- Derived directly from `Block.sound` across `batch066`–`batch069`. -/
theorem cap622_schedule8_agreement (r : Occurrence) (h : r ∈ cap622FineRows) :
    0 < r.ordinal ∧ amount r.level = some r.hkd := by
  rcases (mem_cap622_source_block r h).1 with hb | hb | hb | hb
  · exact batch066.sound r hb
  · exact batch067.sound r hb
  · exact batch068.sound r hb
  · exact batch069.sound r hb

private theorem cap622_level_bounds_all :
    cap622FineRows.all (fun r => decide (3 ≤ r.level ∧ r.level ≤ 6)) = true := by
  decide +kernel

theorem cap622_level_bounds (r : Occurrence) (h : r ∈ cap622FineRows) :
    3 ≤ r.level ∧ r.level ≤ 6 := by
  exact of_decide_eq_true (List.all_eq_true.mp cap622_level_bounds_all r h)

theorem cap622_level_distribution :
    [1, 2, 3, 4, 5, 6].map levelCount = [0, 0, 73, 74, 65, 27] ∧
    73 + 74 + 65 + 27 = cap622FineRows.length := by
  decide +kernel

theorem cap622_cue_partition :
    cueCount .liability = 207 ∧
    cueCount .context = 32 ∧
    cueCount .prescription = 0 ∧
    207 + 32 + 0 = cap622FineRows.length := by
  decide +kernel

/-! ## Lookup soundness and uniqueness · 查表健全性及唯一性 -/

theorem findBySource_mem (src : String) (r : Occurrence)
    (h : findBySource src = some r) : r ∈ cap622FineRows :=
  List.mem_of_find?_eq_some h

theorem findBySource_source (src : String) (r : Occurrence)
    (h : findBySource src = some r) : r.source = src := by
  unfold findBySource at h
  have hp := List.find?_some (p := fun (x : Occurrence) => x.source == src) h
  exact eq_of_beq hp

private theorem find?_eq_some_of_nodup_map {α β : Type} [DecidableEq β]
    (l : List α) (f : α → β) (hnd : (l.map f).Nodup) (x : α) (hx : x ∈ l) :
    l.find? (fun y => decide (f y = f x)) = some x := by
  induction l with
  | nil => cases hx
  | cons a as ih =>
    simp only [List.map_cons, List.nodup_cons, List.mem_map] at hnd
    simp only [List.mem_cons] at hx
    rcases hx with rfl | hxs
    · simp
    · have hne : f a ≠ f x := by
        intro heq
        exact hnd.1 ⟨x, hxs, heq.symm⟩
      simp [hne, ih hnd.2 hxs]

theorem findBySource_complete (r : Occurrence) (hr : r ∈ cap622FineRows) :
    findBySource r.source = some r := by
  unfold findBySource
  have hpred : (fun y : Occurrence => y.source == r.source) =
      (fun y => decide (y.source = r.source)) := by
    funext y
    exact Bool.eq_iff_iff.mpr (by simp [beq_iff_eq])
  rw [hpred]
  exact find?_eq_some_of_nodup_map cap622FineRows Occurrence.source cap622_sources_nodup r hr

theorem findCorporateClause_mem (src : String) (c : Clause)
    (h : findCorporateClause src = some c) :
    c ∈ CorporateBreach.rules ∧ c.source = src := by
  unfold findCorporateClause at h
  have hp := List.find?_some (p := fun (x : Clause) => x.source == src) h
  exact ⟨List.mem_of_find?_eq_some h, eq_of_beq hp⟩

/-! ## Reconciliation with `HKLaw.CorporateBreach.rules` · 與責任人違規條款核對 -/

/-- Composes `CorporateBreach.allChecked` without duplicating it. -/
theorem corporate_all_checked_sound (p : Clause × Option Occurrence)
    (hp : p ∈ CorporateBreach.observed) : p.1.check p.2 = true :=
  List.all_eq_true.mp CorporateBreach.allChecked p hp

private theorem corporate_rules_reconcile_all :
    CorporateBreach.rules.all (fun c =>
      match findBySource c.source with
      | none => false
      | some r =>
        (r.source == c.source) && (r.cue == .liability) &&
        (r.level == c.level) && (amount c.level == some r.hkd)) = true := by
  decide +kernel

theorem corporate_rules_reconcile (c : Clause) (hc : c ∈ CorporateBreach.rules) :
    ∃ r ∈ cap622FineRows,
      r.source = c.source ∧ r.cue = .liability ∧
      r.level = c.level ∧ amount c.level = some r.hkd := by
  have hall := List.all_eq_true.mp corporate_rules_reconcile_all c hc
  cases hf : findBySource c.source with
  | none => simp [hf] at hall
  | some r =>
    simp only [hf, Bool.and_eq_true, beq_iff_eq] at hall
    exact ⟨r, findBySource_mem c.source r hf, hall.1.1.1, hall.1.1.2, hall.1.2, hall.2⟩

theorem corporate_coverage_partition :
    (cap622FineRows.filter isCorporateLiability).length = 52 ∧
    (cap622FineRows.filter isUnmodelledLiability).length = 155 ∧
    52 + 155 = cueCount .liability := by
  decide +kernel

theorem partition_level_distributions :
    [3, 4, 5, 6].map (subsetLevelCount isCorporateLiability) = [24, 16, 9, 3] ∧
    [3, 4, 5, 6].map (subsetLevelCount isUnmodelledLiability) = [47, 58, 43, 7] ∧
    [3, 4, 5, 6].map (subsetLevelCount (fun r => r.cue == .context)) = [2, 0, 13, 17] := by
  decide +kernel

private theorem daily_implies_continuing_all :
    CorporateBreach.rules.all (fun c =>
      !c.daily.isSome ||
        match findBySource c.source with
        | none => false
        | some r => hasFlag "continuing" r.flags) = true := by
  decide +kernel

/-- Every modelled clause with a daily fine matches a row carrying `"continuing"`. -/
theorem daily_implies_continuing_flag (c : Clause) (hc : c ∈ CorporateBreach.rules)
    (hd : c.daily.isSome = true) :
    ∃ r ∈ cap622FineRows, r.source = c.source ∧ hasFlag "continuing" r.flags = true := by
  have hall := List.all_eq_true.mp daily_implies_continuing_all c hc
  simp [hd] at hall
  cases hf : findBySource c.source with
  | none => simp [hf] at hall
  | some r =>
    simp [hf] at hall
    exact ⟨r, findBySource_mem c.source r hf, findBySource_source c.source r hf, hall⟩

/-- The converse fails: exactly three non-daily clauses sit in sections flagged `"continuing"`. -/
theorem continuing_flag_without_daily_counterexamples :
    (CorporateBreach.rules.filter (fun c =>
      c.daily.isNone &&
        match findBySource c.source with
        | none => false
        | some r => hasFlag "continuing" r.flags)).map Clause.source =
      ["s218_4", "s261_4", "s543_6"] := by
  decide +kernel

private theorem corporate_excludes_flags_all :
    CorporateBreach.rules.all (fun c =>
      match findBySource c.source with
      | none => false
      | some r =>
        !hasFlag "custody" r.flags && !hasFlag "mode" r.flags &&
        !hasFlag "rulemaking" r.flags) = true := by
  decide +kernel

theorem corporate_clauses_exclude_custody_mode_rulemaking
    (c : Clause) (hc : c ∈ CorporateBreach.rules)
    (r : Occurrence) (hr : r ∈ cap622FineRows) (hsrc : r.source = c.source) :
    hasFlag "custody" r.flags = false ∧
    hasFlag "mode" r.flags = false ∧
    hasFlag "rulemaking" r.flags = false := by
  have hfind : findBySource c.source = some r := by
    rw [← hsrc]; exact findBySource_complete r hr
  have hall := List.all_eq_true.mp corporate_excludes_flags_all c hc
  simp [hfind] at hall
  exact ⟨hall.1.1, hall.1.2, hall.2⟩

/-! ## Section-level flag classification · 條文旗標分類 -/

private theorem cap622_flag_tokens_known_all :
    cap622FineRows.all (fun r =>
      (flagTokenChars r.flags).all (fun t =>
        (knownFlags.map String.toList).contains t)) = true := by
  decide +kernel

theorem cap622_flag_tokens_known (r : Occurrence) (hr : r ∈ cap622FineRows)
    (t : List Char) (ht : t ∈ flagTokenChars r.flags) :
    t ∈ knownFlags.map String.toList := by
  have hall := List.all_eq_true.mp cap622_flag_tokens_known_all r hr
  have htok := List.all_eq_true.mp hall t ht
  simpa using htok

theorem cap622_flag_token_counts :
    exactFlagsCount "-" = 47 ∧
    flagCount "continuing" = 155 ∧
    flagCount "custody" = 34 ∧
    flagCount "mode" = 30 ∧
    flagCount "qualification" = 66 ∧
    flagCount "rulemaking" = 4 := by
  decide +kernel

theorem cap622_flag_combo_partition :
    [ ("-", 47),
      ("continuing", 113),
      ("continuing,custody", 1),
      ("continuing,custody,mode,qualification", 7),
      ("continuing,custody,mode,qualification,rulemaking", 1),
      ("continuing,qualification", 30),
      ("continuing,qualification,rulemaking", 2),
      ("continuing,rulemaking", 1),
      ("custody", 1),
      ("custody,mode", 10),
      ("custody,mode,qualification", 12),
      ("custody,qualification", 2),
      ("qualification", 12) ].all (fun p => exactFlagsCount p.1 == p.2) = true ∧
    47 + 113 + 1 + 7 + 1 + 30 + 2 + 1 + 1 + 10 + 12 + 2 + 12 = cap622FineRows.length := by
  decide +kernel

private theorem cap622_rulemaking_context_l5_all :
    cap622FineRows.all (fun r =>
      !hasFlag "rulemaking" r.flags || (r.cue == .context && r.level == 5)) = true := by
  decide +kernel

theorem cap622_rulemaking_only_context_l5 (r : Occurrence) (hr : r ∈ cap622FineRows)
    (hf : hasFlag "rulemaking" r.flags = true) :
    r.cue = .context ∧ r.level = 5 := by
  have hall := List.all_eq_true.mp cap622_rulemaking_context_l5_all r hr
  simp [hf] at hall
  exact hall

end HKLaw.Cap622FinesLedger
