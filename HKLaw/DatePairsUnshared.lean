import HKLaw.DatePairs

/-!
# Unshared bilingual date-pair review cases · 中英日期序列未能配對的覆核個案

Derived from `results/date-pairs.json` and `HKLaw.DatePairs.Snapshot` for Hong
Kong e-Legislation release `a06088fd2679d2bf48262ac6`.

Source credit: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK.
The Government of the Hong Kong Special Administrative Region and relevant
organisations retain intellectual property rights in the data.

資料來源：律政司「電子版香港法例」（經 DATA.GOV.HK 發布）。香港特別行政區
政府及有關機構保留資料的知識產權。
-/

namespace HKLaw.DatePairsUnshared

open HKLaw.Charter (validDate)
open HKLaw.DatePairs

/-- Snapshot release identifier recorded in `results/date-pairs.json`. -/
def releaseId : String := "a06088fd2679d2bf48262ac6"

/-- Matches `legal_date_selected` in `results/date-pairs.json`: the dataset
    never selects an operative legal date from unmatched tokens. -/
def legalDateSelected : Bool := false

/-- Whether a paired date sequence came from provision body text or an editorial note.
    日期序列出自條文正文（`body`）或編者註釋（`note`）。 -/
inductive Channel where
  | body
  | note
  deriving DecidableEq, BEq, Repr

/-- Summary comparison counts for one channel, excluding invalid tokens.
    單一渠道的日期序列比較統計（不含無效日期）。 -/
structure ChannelCounts where
  chineseOnly : Nat
  different : Nat
  englishOnly : Nat
  multiplicity : Nat
  reordered : Nat
  same : Nat
  subset : Nat
  deriving DecidableEq, Repr

def ChannelCounts.zero : ChannelCounts :=
  { chineseOnly := 0
    different := 0
    englishOnly := 0
    multiplicity := 0
    reordered := 0
    same := 0
    subset := 0 }

def ChannelCounts.add (a b : ChannelCounts) : ChannelCounts :=
  { chineseOnly := a.chineseOnly + b.chineseOnly
    different := a.different + b.different
    englishOnly := a.englishOnly + b.englishOnly
    multiplicity := a.multiplicity + b.multiplicity
    reordered := a.reordered + b.reordered
    same := a.same + b.same
    subset := a.subset + b.subset }

def ChannelCounts.total (c : ChannelCounts) : Nat :=
  c.chineseOnly + c.different + c.englishOnly + c.multiplicity + c.reordered + c.same + c.subset

/-- Extract single-channel counts from a `DatePairs.Group`.
    直接從 `DatePairs.Group` 提取單一渠道（正文或註釋）的統計。 -/
def groupChannelCounts (ch : Channel) (g : Group) : ChannelCounts :=
  let n := match ch with | .body => g.body | .note => g.note
  let weight := fun k => if g.expected == k then n else 0
  { chineseOnly := weight .chineseOnly
    different := weight .different
    englishOnly := weight .englishOnly
    multiplicity := weight .multiplicity
    reordered := weight .reordered
    same := weight .same
    subset := weight .subset }

/-- Derive comparison counts for one channel directly from `DatePairs.Snapshot.batches`.
    直接從 `DatePairs.Snapshot.batches` 計算指定渠道的統計。 -/
def channelCounts (ch : Channel) : ChannelCounts :=
  Snapshot.batches.foldl
    (fun acc batch => batch.foldl (fun z g => z.add (groupChannelCounts ch g)) acc)
    ChannelCounts.zero

/-- Body-channel comparison counts derived from `DatePairs.Snapshot.batches`. -/
def bodyCounts : ChannelCounts := channelCounts .body

/-- Note-channel comparison counts derived from `DatePairs.Snapshot.batches`. -/
def noteCounts : ChannelCounts := channelCounts .note

/-- One `contextual_review` record from `results/date-pairs.json` with all fields preserved.
    Note rows carry the parent section in `address` (matching `scripts/date_pairs.py`'s
    section-level note grouping) and the referenced sub-provision in `source`. -/
structure UnsharedCase where
  chapter : String
  address : String
  source : String
  channel : Channel
  control : String
  question : Context
  enUnmatched : List Nat
  tcUnmatched : List Nat
  deriving DecidableEq, Repr

def UnsharedCase.key (r : UnsharedCase) : String × String × String × Channel :=
  (r.chapter, r.address, r.source, r.channel)

/-- All 7 `contextual_review` unshared bilingual date-sequence pairs.
    全部 7 宗未能配對的中英日期序列覆核個案。 -/
def contextualReview : List UnsharedCase := [
  { chapter := "282", address := "s55", source := "s55_7", channel := .note,
    control := "doubleDagger", question := .editorial,
    enUnmatched := [19970101], tcUnmatched := [19970701] },
  { chapter := "386", address := "s7", source := "s7_2_a", channel := .note,
    control := "asterisk", question := .editorial,
    enUnmatched := [19910101], tcUnmatched := [19910901] },
  { chapter := "413H", address := "s16_1", source := "s16_1", channel := .body,
    control := "exclusiveVersusInclusive", question := .interval,
    enUnmatched := [20020701], tcUnmatched := [20020630] },
  { chapter := "413H", address := "s19B_1", source := "s19B_1", channel := .body,
    control := "exclusiveVersusInclusive", question := .interval,
    enUnmatched := [20020701], tcUnmatched := [20020630] },
  { chapter := "50A", address := "s38_4", source := "s38_4", channel := .body,
    control := "readWith38_3", question := .body,
    enUnmatched := [20020101], tcUnmatched := [20010101] },
  { chapter := "558N", address := "s2", source := "s2", channel := .body,
    control := "annexXV", question := .sharedYear,
    enUnmatched := [19771004], tcUnmatched := [19770926] },
  { chapter := "60A", address := "s6H", source := "s6H_2", channel := .note,
    control := "asterisk", question := .editorial,
    enUnmatched := [20030505], tcUnmatched := [20030530] }
]

/-- Outcome of routing an unshared bilingual date pair by its `Context` regime.
    按覆核類型分流處理未能配對的雙語日期個案的結果。 -/
inductive SelectionOutcome where
  | selectedEn (date : Nat)
  | selectedTc (date : Nat)
  | appointedFromGazette (date : Nat)
  | withheldUnverifiedSource
  | withheldIntervalControl
  | withheldSharedYearControl
  | withheldNeedsGazetteAppointment
  | withheldNeedsCap1S10BReconciliation
  | withheldNoVerifiedSide
  | withheldNonSingletonTokens
  | invalidDate
  deriving DecidableEq, Repr

/-- Whether an outcome selected a date directly from either language side or a Gazette notice. -/
def SelectionOutcome.selectedAny : SelectionOutcome → Bool
  | .selectedEn _ | .selectedTc _ | .appointedFromGazette _ => true
  | _ => false

/-- Route an unshared date pair strictly by `row.question` (`Context`) after
    requiring an affirmatively verified enacted source (`some true`):

    - `.interval` (Cap. 413H ss. 16(1), 19B(1)): always withheld as an
      interval-bound control; never returns an endpoint (such as `20020630`
      or `20020701`) as an enacted date.
    - `.sharedYear` (Cap. 558N s. 2): always withheld as a same-year endpoint
      control; never picks `19771004` vs `19770926` by language side.
    - `.editorial` (Caps. 282 s. 55(7), 386 s. 7(2)(a), 60A reg. 6H(2)):
      editorial notes lack legislative force, so never picks a note side;
      requires an external Gazette `appointedDay`.
    - `.body` (Cap. 50A s. 38(4)): both texts are equally authentic under
      Cap. 1 s. 10B, so verifying the enacted copy alone cannot pick one side;
      requires `cap1S10BReconciled = some true`, an explicit `verifiedSide`,
      and a valid singleton unmatched token list. Non-singleton lists return
      `.withheldNonSingletonTokens`, distinct from `.withheldNoVerifiedSide`. -/
def selectEnactedDate
    (row : UnsharedCase)
    (enactedSourceVerified : Option Bool)
    (verifiedSide : Option Side)
    (appointedDay : Option Nat := none)
    (cap1S10BReconciled : Option Bool := none) : SelectionOutcome :=
  match enactedSourceVerified with
  | none | some false => .withheldUnverifiedSource
  | some true =>
    match row.question with
    | .interval => .withheldIntervalControl
    | .sharedYear => .withheldSharedYearControl
    | .editorial =>
      match appointedDay with
      | none => .withheldNeedsGazetteAppointment
      | some d => if validDate d then .appointedFromGazette d else .invalidDate
    | .body =>
      match cap1S10BReconciled with
      | none | some false => .withheldNeedsCap1S10BReconciliation
      | some true =>
        match verifiedSide with
        | none => .withheldNoVerifiedSide
        | some .en =>
          match row.enUnmatched with
          | [d] => if validDate d then .selectedEn d else .invalidDate
          | _ => .withheldNonSingletonTokens
        | some .tc =>
          match row.tcUnmatched with
          | [d] => if validDate d then .selectedTc d else .invalidDate
          | _ => .withheldNonSingletonTokens

/-- Per-group invariant: summing body and note channel counts reproduces every
    non-invalid category of `Group.tally`, and each channel's total equals that
    channel's weight whenever `g.expected ≠ .invalid`. -/
theorem channel_counts_partition_group (g : Group) (h : g.expected ≠ .invalid) :
    let b := groupChannelCounts .body g
    let n := groupChannelCounts .note g
    let t := g.tally
    b.total = g.body ∧
    n.total = g.note ∧
    b.same + n.same = t.same ∧
    b.reordered + n.reordered = t.reordered ∧
    b.multiplicity + n.multiplicity = t.multiplicity ∧
    b.englishOnly + n.englishOnly = t.englishOnly ∧
    b.chineseOnly + n.chineseOnly = t.chineseOnly ∧
    b.subset + n.subset = t.subset ∧
    b.different + n.different = t.different := by
  have hbeq : ∀ a b : Comparison, (a == b) = decide (a = b) := by
    intro a b; cases a <;> cases b <;> rfl
  cases he : g.expected <;>
    simp_all [groupChannelCounts, ChannelCounts.total, Group.tally, hbeq]

set_option maxRecDepth 8192 in
set_option maxHeartbeats 8000000 in
/-- Body and note counts derived from `DatePairs.Snapshot.batches` match the
    exact channel splits (`2310` body, `1154` note, `3464` total) and agree
    across every category with `DatePairs.Snapshot.totals`. -/
theorem body_note_counts_match_snapshot :
    bodyCounts = ⟨2, 4, 3, 14, 50, 2236, 1⟩ ∧
    noteCounts = ⟨4, 3, 8, 0, 2, 1137, 0⟩ ∧
    bodyCounts.total = 2310 ∧
    noteCounts.total = 1154 ∧
    bodyCounts.total + noteCounts.total = 3464 ∧
    bodyCounts.same + noteCounts.same = 3373 ∧
    bodyCounts.reordered + noteCounts.reordered = 52 ∧
    bodyCounts.multiplicity + noteCounts.multiplicity = 14 ∧
    bodyCounts.englishOnly + noteCounts.englishOnly = 11 ∧
    bodyCounts.chineseOnly + noteCounts.chineseOnly = 6 ∧
    bodyCounts.subset + noteCounts.subset = 1 ∧
    bodyCounts.different + noteCounts.different = 7 ∧
    (Snapshot.batches.map subtotal).foldl Counts.add {} =
      ⟨1612, bodyCounts.total, noteCounts.total, 4447, 4447,
       bodyCounts.same + noteCounts.same,
       bodyCounts.reordered + noteCounts.reordered,
       bodyCounts.multiplicity + noteCounts.multiplicity,
       bodyCounts.englishOnly + noteCounts.englishOnly,
       bodyCounts.chineseOnly + noteCounts.chineseOnly,
       bodyCounts.subset + noteCounts.subset,
       bodyCounts.different + noteCounts.different,
       0⟩ := by
  have hb : bodyCounts = ⟨2, 4, 3, 14, 50, 2236, 1⟩ := by decide +kernel
  have hn : noteCounts = ⟨4, 3, 8, 0, 2, 1137, 0⟩ := by decide +kernel
  rw [hb, hn]
  refine ⟨rfl, rfl, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · decide
  · decide
  · decide
  · decide
  · decide
  · decide
  · decide
  · decide
  · decide
  · decide
  · exact Snapshot.totals

/-- All 7 `contextual_review` cases are present with exact body/note split
    (4 body, 3 note), duplicate-free keys, valid Gregorian dates, and exact
    projection equality onto `HKLaw.DatePairs.Snapshot.questions`. -/
theorem contextual_review_totals :
    contextualReview.length = 7 ∧
    (contextualReview.filter (fun r => r.channel == .body)).length = 4 ∧
    (contextualReview.filter (fun r => r.channel == .note)).length = 3 ∧
    (contextualReview.map UnsharedCase.key).Nodup ∧
    contextualReview.all (fun r =>
      r.enUnmatched.all validDate && r.tcUnmatched.all validDate) = true ∧
    contextualReview.map (fun r =>
      match r.enUnmatched, r.tcUnmatched with
      | [e], [t] => some (⟨r.chapter, r.address, r.question, e, t⟩ : Question)
      | _, _ => none) = Snapshot.questions.map some := by
  decide +kernel

/-- Every editorial note row groups at the parent section (`address ≠ source`)
    and carries `question = .editorial`; every body row carries
    `address = source` and a non-editorial `question`. -/
theorem channel_source_address_invariant :
    contextualReview.all (fun r =>
      match r.channel with
      | .note => decide (r.address ≠ r.source) && (r.question == .editorial)
      | .body => (r.address == r.source) && (r.question != .editorial)) = true := by
  decide +kernel

/-- Unverified enacted sources always withhold selection across every regime. -/
theorem unmatched_date_requires_verified_source
    (row : UnsharedCase) (verified : Option Bool) (side : Option Side)
    (appointed : Option Nat) (reconciled : Option Bool)
    (h : verified = none ∨ verified = some false) :
    selectEnactedDate row verified side appointed reconciled = .withheldUnverifiedSource ∧
    (selectEnactedDate row verified side appointed reconciled).selectedAny = false := by
  rcases h with rfl | rfl <;> exact ⟨rfl, rfl⟩

/-- Interval-bound controls (`Cap. 413H ss. 16(1), 19B(1)`) never yield an
    enacted date or Gazette appointment regardless of flags supplied. -/
theorem interval_control_never_selected
    (row : UnsharedCase) (verified : Option Bool) (side : Option Side)
    (appointed : Option Nat) (reconciled : Option Bool)
    (hq : row.question = .interval) :
    (selectEnactedDate row verified side appointed reconciled).selectedAny = false ∧
    (verified = some true →
      selectEnactedDate row verified side appointed reconciled = .withheldIntervalControl) := by
  cases verified with
  | none => simp [selectEnactedDate, SelectionOutcome.selectedAny]
  | some b =>
    cases b <;> simp [selectEnactedDate, hq, SelectionOutcome.selectedAny]

/-- Same-year endpoint controls (`Cap. 558N s. 2`) never yield an enacted date
    or Gazette appointment regardless of flags supplied. -/
theorem shared_year_control_never_selected
    (row : UnsharedCase) (verified : Option Bool) (side : Option Side)
    (appointed : Option Nat) (reconciled : Option Bool)
    (hq : row.question = .sharedYear) :
    (selectEnactedDate row verified side appointed reconciled).selectedAny = false ∧
    (verified = some true →
      selectEnactedDate row verified side appointed reconciled = .withheldSharedYearControl) := by
  cases verified with
  | none => simp [selectEnactedDate, SelectionOutcome.selectedAny]
  | some b =>
    cases b <;> simp [selectEnactedDate, hq, SelectionOutcome.selectedAny]

/-- Editorial note rows lack legislative force: they never select a note `Side`,
    and when the source is verified they require an external Gazette
    `appointedDay`. -/
theorem editorial_note_never_selects_side
    (row : UnsharedCase) (verified : Option Bool) (side : Option Side)
    (appointed : Option Nat) (reconciled : Option Bool)
    (hq : row.question = .editorial) :
    (∀ d, selectEnactedDate row verified side appointed reconciled ≠ .selectedEn d ∧
          selectEnactedDate row verified side appointed reconciled ≠ .selectedTc d) ∧
    (verified = some true → appointed = none →
      selectEnactedDate row verified side appointed reconciled =
        .withheldNeedsGazetteAppointment) := by
  constructor
  · intro d
    cases verified with
    | none => simp [selectEnactedDate]
    | some b =>
      cases b with
      | false => simp [selectEnactedDate]
      | true =>
        cases appointed with
        | none => simp [selectEnactedDate, hq]
        | some a =>
          by_cases hv : validDate a = true <;> simp [selectEnactedDate, hq, hv]
  · intro hv ha
    subst hv ha
    simp [selectEnactedDate, hq]

/-- Body-text conflicts (`Cap. 50A s. 38(4)`) require explicit Cap. 1 s. 10B
    reconciliation before any language side can be selected. -/
theorem body_requires_cap1_s10b_reconciliation
    (row : UnsharedCase) (side : Option Side)
    (appointed : Option Nat) (reconciled : Option Bool)
    (hq : row.question = .body)
    (hr : reconciled = none ∨ reconciled = some false) :
    selectEnactedDate row (some true) side appointed reconciled =
      .withheldNeedsCap1S10BReconciliation ∧
    (selectEnactedDate row (some true) side appointed reconciled).selectedAny = false := by
  rcases hr with rfl | rfl <;>
    simp [selectEnactedDate, hq, SelectionOutcome.selectedAny]

/-- Even with a verified source and completed Cap. 1 s. 10B reconciliation,
    omitting the verified side on a `.body` row still withholds selection. -/
theorem body_reconciled_still_requires_side
    (row : UnsharedCase) (appointed : Option Nat)
    (hq : row.question = .body) :
    selectEnactedDate row (some true) none appointed (some true) =
      .withheldNoVerifiedSide := by
  simp [selectEnactedDate, hq]

/-- Non-singleton token lists on a reconciled `.body` row with an explicit side
    return `.withheldNonSingletonTokens`, distinct from `.withheldNoVerifiedSide`. -/
theorem non_singleton_tokens_withheld_distinctly
    (row : UnsharedCase) (side : Side) (appointed : Option Nat)
    (hq : row.question = .body)
    (hns : (match side with | .en => row.enUnmatched | .tc => row.tcUnmatched).length ≠ 1) :
    selectEnactedDate row (some true) (some side) appointed (some true) =
      .withheldNonSingletonTokens ∧
    selectEnactedDate row (some true) (some side) appointed (some true) ≠
      .withheldNoVerifiedSide := by
  cases side with
  | en =>
    cases h : row.enUnmatched with
    | nil => simp [selectEnactedDate, hq, h]
    | cons a rest =>
      cases rest with
      | nil => simp [h] at hns
      | cons b rest' => simp [selectEnactedDate, hq, h]
  | tc =>
    cases h : row.tcUnmatched with
    | nil => simp [selectEnactedDate, hq, h]
    | cons a rest =>
      cases rest with
      | nil => simp [h] at hns
      | cons b rest' => simp [selectEnactedDate, hq, h]

/-- Binds `legalDateSelected = false`: without external Gazette appointment or
    Cap. 1 s. 10B reconciliation, no row in `contextualReview` selects any date,
    even if `enactedSourceVerified = some true` and a side is supplied. -/
theorem no_contextual_review_date_auto_selected :
    legalDateSelected = false ∧
    contextualReview.all (fun r =>
      !(selectEnactedDate r none none).selectedAny &&
      !(selectEnactedDate r (some true) none).selectedAny &&
      !(selectEnactedDate r (some true) (some .en)).selectedAny &&
      !(selectEnactedDate r (some true) (some .tc)).selectedAny) = true := by
  decide +kernel

/-- Both `Cap. 413H` interval cases share the same valid-day interval under
    `DatePairs.equivalentIntervals`, confirming that neither endpoint should be
    selected as an enacted date. -/
theorem cap413h_interval_bound_equivalence (day : Nat) (h : validDate day = true) :
    (contextualReview.filter (fun r => r.chapter == "413H")).length = 2 ∧
    ((19840901 ≤ day ∧ day < 20020701) ↔ (19840901 ≤ day ∧ day ≤ 20020630)) :=
  ⟨by decide +kernel, equivalentIntervals day h⟩

/-- The `Cap. 558N s. 2` case recovers each full endpoint from the shared year
    via `DatePairs.sameYearEndpoint`, rejecting invalid month-day pairs. -/
theorem cap558n_shared_year_control :
    (contextualReview.filter (fun r => r.chapter == "558N")).length = 1 ∧
    sameYearEndpoint 19771004 926 = some 19770926 ∧
    sameYearEndpoint 19770926 1004 = some 19771004 ∧
    sameYearEndpoint 19770926 931 = none := by
  decide +kernel

/-- For `Cap. 50A s. 38(4)`, `s. 38(3)` imposes an independent 1999-2001 bar on
    the named examination (`Examination.independentBar`), so the `20020101` vs
    `20010101` difference cannot by itself settle admission for the May 2001
    example. -/
theorem cap50a_s38_3_independent_bar (f : Examination.Facts)
    (h : Examination.paragraph3 f = some true) (s : Side) :
    Examination.restricted f s = some true ∧
    Examination.restricted Examination.student .en = some true ∧
    Examination.restricted Examination.student .tc = some true :=
  ⟨Examination.independentBar f h s, by decide +kernel, by decide +kernel⟩

end HKLaw.DatePairsUnshared
