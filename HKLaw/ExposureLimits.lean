import HKLaw.AddressData
import HKLaw.EditionData
import HKLaw.Provisions
import HKLaw.Timeline

/-!
# Cap. 155S Part 9 exposure-limit transitions and the double-`83` repeal trap

Nine `history` groups (`13` matched bilingual occurrences) in `batch002` of
`HKLaw.AddressData` arise inside Part 9 of the *Banking (Exposure Limits) Rules*
(`Cap. 155S`, enacted as `L.N. 221 of 2018`, commencing 1 July 2019 alongside
the Part XV amendments to the parent *Banking Ordinance*, `Cap. 155`, under
`Ord. 6 of 2018`):

* `rr. 102(1), 109(1), 114(1), 120(1)` (`2` occurrences each) cite `"s79A"` via
  the defined term `"former section 79A notice"` (`前第79A條通知`), fanning out
  to deemed `r. 6(1)` consolidation notices for `r. 23`, `r. 35`, `r. 44`, or
  `r. 87` according to which repealed `Cap. 155` section (`87A`, `88`, `81`, or
  `83`) subrule `(2)` specifies.
* `r. 103(1)–(2)` (`2` groups, `1` occurrence each) cites `"s87A_2_a"` via
  `"former section 87A(2)(a) approval"`, deeming a `r. 24(1)` share-acquisition
  consent subject to a `30 September 2019` (`20190930`) completion deadline
  when shares were not yet held (`r. 103(1)(c)`), while barring further share
  acquisitions under the deemed consent when the shares were already held
  before `1 July 2019` (`r. 103(2)`).
* `r. 122(1)(a)–(b)` (`3` groups, `1` occurrence each) cites `"s83_4A"` via
  `"former section 83(4A) permit"`, deeming a `r. 92(1)` connected-party
  consent that expires at the end of `30 September 2019` (`r. 122(2)`).

In the 7 December 2026 HKeL snapshot, stripping `"_4A"` from `"s83_4A"` hits a
real `.repealed` section key `"s83"` inside `Cap. 155S` itself—namely `Cap. 155S
r. 83` (*Overlap of coverage of recognized CRM* in Part 7 Division 6, repealed
years later by `L.N. 169 of 2023 r. 29`), distinct from repealed `Cap. 155 s. 83`
in the parent Ordinance.
-/

namespace HKLaw.ExposureLimits

open HKLaw.Addresses
open HKLaw.Addresses.Snapshot
open HKLaw.Provisions
open HKLaw.Current

/-! ## 1. Snapshot capture and `batch002` partition for Cap. 155S -/

def historyHits155S : List Hit := [
  ⟨"155S", "s102_1", "s79A", 2⟩,
  ⟨"155S", "s103_1", "s87A_2_a", 1⟩,
  ⟨"155S", "s103_2", "s87A_2_a", 1⟩,
  ⟨"155S", "s109_1", "s79A", 2⟩,
  ⟨"155S", "s114_1", "s79A", 2⟩,
  ⟨"155S", "s120_1", "s79A", 2⟩,
  ⟨"155S", "s122_1", "s83_4A", 1⟩,
  ⟨"155S", "s122_1_a", "s83_4A", 1⟩,
  ⟨"155S", "s122_1_b", "s83_4A", 1⟩
]

def batch002Cap155S : List Hit :=
  batch002.rows.filter (·.chapter == "155S")

theorem cap155S_history_captured :
    batch002.result = .noExactKey ∧
    historyHits155S.length = 9 ∧
    historyHits155S.Nodup ∧
    (historyHits155S.map Hit.occurrences).sum = 13 ∧
    (∀ h ∈ historyHits155S, h ∈ batch002Cap155S) := by
  decide +kernel

/-- Across all 400 `.noExactKey` groups, every Cap. 155S entry resides in
`batch002` (23 groups, 29 occurrences): the 9 Part 9 `history` groups (13
occurrences), 13 Roman-numeral leaf `printedPath` groups (15 occurrences), and
1 cross-rules `otherInstrument` group (`r. 81(5)(c) → Cap. 155L s. 99B(3)(a)`). -/
theorem cap155S_batch002_partition :
    batch002Cap155S.length = 23 ∧
    (batch002Cap155S.map Hit.occurrences).sum = 29 ∧
    (batch003.rows.filter (·.chapter == "155S")).isEmpty = true ∧
    (batch004.rows.filter (·.chapter == "155S")).isEmpty = true ∧
    (batch005.rows.filter (·.chapter == "155S")).isEmpty = true ∧
    (batch006.rows.filter (·.chapter == "155S")).isEmpty = true := by
  decide +kernel

/-! ## 2. Cross-edition status paths and the double-`83` repeal trap -/

def cap155EnSha : String :=
  "37ce6c97ac0f64f438632916f659a015deaff427f7ae75a4b46290d2fad8d40a"
def cap155ZhSha : String :=
  "b14e4b9e4271230fa212a3bf688999db80fd7269a6ff2da1e193bcbe96d8233c"
def cap155SEnSha : String :=
  "a41c1d38d71da437fdf4c9757d0d7fbed879b3ab51cf7b225376f68303423de1"
def cap155SZhSha : String :=
  "ea3e9c61289f356ee1c98871fc1f0eb362c4095436238bc51f96e9daa58a7bea"

private def replayDoc (docOpt : Option Document) (marks : List Mark) :
    Option (String × Scope) :=
  docOpt.map fun doc => (doc.digest.sha256, marks.foldl descend (start doc.edition))

/-- Kernel verification against `HKLaw.EditionData` (`block0042` for parent
Cap. 155 and `block0043` for subsidiary Cap. 155S):
1. Part 9 referring rules in Cap. 155S replay to `Scope.operationalPath`.
2. Both local `Cap. 155S r. 83` and parent `Cap. 155 s. 83` replay to
   `Scope.checkStatus` via `.repealed` in both English and Traditional Chinese.
3. Parent `Cap. 155 s. 79A` remains `Scope.operationalPath` (amended in 2018
   for remaining non-exposure Part XV rules), whereas `Cap. 155 s. 87A` replays
   to `Scope.checkStatus` via `.repealed`. -/
theorem double_83_and_parent_edition_paths :
    -- Subsidiary Cap. 155S (Editions 1355 & 1356): Part 9 sources operational
    replayDoc Current.Snapshot.block0043.rows[10]?
      [.absent, .operational, .operational, .operational, .absent] =
      some (cap155SEnSha, .operationalPath) ∧
    replayDoc Current.Snapshot.block0043.rows[11]?
      [.absent, .operational, .operational, .operational, .absent] =
      some (cap155SZhSha, .operationalPath) ∧
    replayDoc Current.Snapshot.block0043.rows[10]?
      [.absent, .operational, .operational, .operational, .operational, .absent] =
      some (cap155SEnSha, .operationalPath) ∧
    replayDoc Current.Snapshot.block0043.rows[11]?
      [.absent, .operational, .operational, .operational, .operational, .absent] =
      some (cap155SZhSha, .operationalPath) ∧
    -- Subsidiary Cap. 155S local r. 83 (CRM overlap, repealed L.N. 169 of 2023 r. 29)
    replayDoc Current.Snapshot.block0043.rows[10]?
      [.absent, .operational, .operational, .repealed] =
      some (cap155SEnSha, .checkStatus) ∧
    replayDoc Current.Snapshot.block0043.rows[11]?
      [.absent, .operational, .operational, .repealed] =
      some (cap155SZhSha, .checkStatus) ∧
    -- Parent Cap. 155 (Editions 1317 & 1318): s. 83 and s. 87A repealed, s. 79A operational
    replayDoc Current.Snapshot.block0042.rows[4]?
      [.absent, .operational, .repealed] =
      some (cap155EnSha, .checkStatus) ∧
    replayDoc Current.Snapshot.block0042.rows[5]?
      [.absent, .operational, .repealed] =
      some (cap155ZhSha, .checkStatus) ∧
    replayDoc Current.Snapshot.block0042.rows[4]?
      [.absent, .operational, .operational] =
      some (cap155EnSha, .operationalPath) ∧
    replayDoc Current.Snapshot.block0042.rows[5]?
      [.absent, .operational, .operational] =
      some (cap155ZhSha, .operationalPath) := by
  decide +kernel

inductive Provision83Identity where
  | parentOrdinanceConnectedPartyPermit   -- Cap. 155 s. 83(4A), repealed 1 Jul 2019 (Ord. 6 of 2018)
  | localRulesCrmOverlapValuation         -- Cap. 155S r. 83, repealed L.N. 169 of 2023 r. 29
  deriving Repr, DecidableEq, BEq

/-- Stripping a subsection suffix (`"s83_4A" → "s83"`) and checking only the
section key `"s83"` plus `Scope.checkStatus` cannot distinguish repealed parent
`Cap. 155 s. 83` from repealed local `Cap. 155S r. 83`, because both share key
`"s83"` and `Scope.checkStatus` on the verified snapshot. -/
def sectionPrefix (key : String) : String :=
  String.ofList (key.toList.takeWhile (· ≠ '_'))

theorem prefix_strip_collides_on_s83 :
    sectionPrefix "s83_4A" = "s83" ∧
    ¬ ∃ f : String × Scope → Provision83Identity,
      f (sectionPrefix "s83_4A", .checkStatus) = .parentOrdinanceConnectedPartyPermit ∧
      f ("s83", .checkStatus) = .localRulesCrmOverlapValuation := by
  refine ⟨by decide, ?_⟩
  rintro ⟨f, hParent, hLocal⟩
  have hEq : sectionPrefix "s83_4A" = "s83" := by decide
  rw [hEq] at hParent
  exact (by decide :
    Provision83Identity.parentOrdinanceConnectedPartyPermit ≠
      .localRulesCrmOverlapValuation) (hParent.symm.trans hLocal)

/-! ## 3. One-to-four `former section 79A notice` fan-out (`rr. 102, 109, 114, 120`) -/

def belrCommencementDay : Nat := 20190701
def belrTransitionalCutoffDay : Nat := 20190930

inductive ConsolidationBasis where
  | unconsolidated
  | consolidated
  | unconsolidatedAndConsolidated
  deriving Repr, DecidableEq, BEq

inductive Referring79ARule where
  | rule102   -- Part 9 Div 3: former Cap. 155 s. 87A (share capital) → apply r. 23
  | rule109   -- Part 9 Div 6: former Cap. 155 s. 88 (land) → apply r. 35
  | rule114   -- Part 9 Div 7: former Cap. 155 s. 81 (counterparty) → apply r. 44
  | rule120   -- Part 9 Div 8: former Cap. 155 s. 83 (connected party) → apply r. 87
  deriving Repr, DecidableEq, BEq

inductive FormerPartXVSection where
  | s87A
  | s88
  | s81
  | s83
  deriving Repr, DecidableEq, BEq

inductive ExposureLimitRule where
  | rule23
  | rule35
  | rule44
  | rule87
  deriving Repr, DecidableEq, BEq

def requiredFormerSubject : Referring79ARule → FormerPartXVSection
  | .rule102 => .s87A
  | .rule109 => .s88
  | .rule114 => .s81
  | .rule120 => .s83

def mappedBelrTarget : Referring79ARule → ExposureLimitRule
  | .rule102 => .rule23
  | .rule109 => .rule35
  | .rule114 => .rule44
  | .rule120 => .rule87

def rule79AHit : Referring79ARule → Hit
  | .rule102 => ⟨"155S", "s102_1", "s79A", 2⟩
  | .rule109 => ⟨"155S", "s109_1", "s79A", 2⟩
  | .rule114 => ⟨"155S", "s114_1", "s79A", 2⟩
  | .rule120 => ⟨"155S", "s120_1", "s79A", 2⟩

structure DeemedRule6Notice where
  applyRule : ExposureLimitRule
  basis : ConsolidationBasis
  deemedGivenDay : Nat
  deriving Repr, DecidableEq, BEq

/-- Deeming screen for Cap. 155S rr. 102(1)–(2), 109(1)–(2), 114(1)–(2), and
120(1)–(2): a pre-1 July 2019 `Cap. 155 s. 79A` notice produces a deemed
`r. 6(1)` notice on `20190701` for a given Part 9 rule iff it was in effect
immediately before `20190701` and its subrule `(2)` subject matches that rule's
former Part XV section. -/
def screenDeemedRule6 (r : Referring79ARule) (inEffectBefore20190701 : Bool)
    (noticeSubject : FormerPartXVSection) (basis : ConsolidationBasis) :
    Option DeemedRule6Notice :=
  if inEffectBefore20190701 && noticeSubject == requiredFormerSubject r then
    some ⟨mappedBelrTarget r, basis, belrCommencementDay⟩
  else
    none

theorem screenDeemedRule6_iff (r : Referring79ARule) (live : Bool)
    (subj : FormerPartXVSection) (basis : ConsolidationBasis) :
    screenDeemedRule6 r live subj basis =
      some ⟨mappedBelrTarget r, basis, 20190701⟩ ↔
      live = true ∧ subj = requiredFormerSubject r := by
  cases r <;> cases live <;> cases subj <;> cases basis <;> decide

/-- Because all four Part 9 rules emit the identical bare target `"s79A"` (with
`occurrences = 2`), no resolver inspecting only `(hit.target, basis)` can choose
the deemed `Cap. 155S` exposure-limit rule without the subrule `(2)` definition
context. -/
theorem bare_s79A_target_cannot_route :
    (∀ r : Referring79ARule, (rule79AHit r).target = "s79A" ∧
      rule79AHit r ∈ historyHits155S) ∧
    ¬ ∃ f : String × ConsolidationBasis → ExposureLimitRule,
      ∀ r : Referring79ARule,
        f ((rule79AHit r).target, .consolidated) = mappedBelrTarget r := by
  refine ⟨fun r => by cases r <;> decide, ?_⟩
  rintro ⟨f, hf⟩
  have h102 : f ("s79A", .consolidated) = .rule23 := hf .rule102
  have h120 : f ("s79A", .consolidated) = .rule87 := hf .rule120
  exact (by decide : ExposureLimitRule.rule23 ≠ .rule87) (h102.symm.trans h120)

/-! ## 4. Rule 103(1)–(2) share-acquisition deadline and pre-held bar (`s87A_2_a`) -/

inductive Rule103Outcome where
  | noDeemedConsent
  | deemedRule24_1Valid (priorConditionsContinue : Bool)
  | breachedSept30Deadline (priorConditionsContinue : Bool)
  | noFurtherAcquisitionConsent (priorConditionsContinue : Bool)
  | unassessedDate
  deriving Repr, DecidableEq, BEq

/-- Screen for Cap. 155S r. 103(1)–(2) (`former section 87A(2)(a) approval`):
* If not in effect immediately before `20190701`: `.noDeemedConsent`.
* If the approved share capital was already held before `20190701` (`r. 103(2)`):
  no deemed `r. 24(1)` consent for acquiring further share capital, while any
  pre-existing `r. 103(1)(b)` conditions continue to bind the holding.
* If not yet held before `20190701` (`r. 103(1)(a)–(c)`): deemed `r. 24(1)`
  consent given on `20190701` subject to an automatic condition requiring the
  institution to come to hold the approved share capital on or before
  `20190930` (`30 September 2019`). -/
def screen103 (inEffectBefore20190701 alreadyHeldBefore20190701 hadPriorCondition : Bool)
    (completionDay : Option Nat) : Rule103Outcome :=
  if !inEffectBefore20190701 then
    .noDeemedConsent
  else if alreadyHeldBefore20190701 then
    .noFurtherAcquisitionConsent hadPriorCondition
  else
    match completionDay with
    | none => .unassessedDate
    | some d =>
      if Timeline.validDay d && decide (belrCommencementDay ≤ d) && decide (d ≤ 20261207) then
        if d ≤ belrTransitionalCutoffDay then
          .deemedRule24_1Valid hadPriorCondition
        else
          .breachedSept30Deadline hadPriorCondition
      else
        .unassessedDate

theorem screen103_valid_iff (live preHeld priorCond : Bool) (day : Option Nat) :
    screen103 live preHeld priorCond day = .deemedRule24_1Valid priorCond ↔
      live = true ∧
      preHeld = false ∧
      ∃ d : Nat,
        day = some d ∧
        Timeline.validDay d = true ∧
        20190701 ≤ d ∧
        d ≤ 20190930 := by
  cases live with
  | false => simp [screen103]
  | true =>
    cases preHeld with
    | true => simp [screen103]
    | false =>
      cases day with
      | none => simp [screen103]
      | some d =>
        cases hv : Timeline.validDay d with
        | false => simp [screen103, hv]
        | true =>
          by_cases hStart : 20190701 ≤ d
          · by_cases hCut : d ≤ 20190930
            · have hSnap : d ≤ 20261207 := by omega
              simp [screen103, belrCommencementDay, belrTransitionalCutoffDay,
                hv, hStart, hCut, hSnap]
            · by_cases hSnap : d ≤ 20261207 <;>
                simp [screen103, belrCommencementDay, belrTransitionalCutoffDay,
                  hv, hStart, hCut, hSnap]
          · simp [screen103, belrCommencementDay, hv, hStart]

theorem screen103_preheld_bars_further_acquisition
    (priorCond : Bool) (day : Option Nat) :
    screen103 true true priorCond day = .noFurtherAcquisitionConsent priorCond :=
  rfl

theorem screen103_boundaries :
    screen103 true false true (some 20190701) = .deemedRule24_1Valid true ∧
    screen103 true false false (some 20190930) = .deemedRule24_1Valid false ∧
    screen103 true false true (some 20191001) = .breachedSept30Deadline true ∧
    screen103 true false true (some 20190931) = .unassessedDate ∧
    screen103 true true true (some 20190815) = .noFurtherAcquisitionConsent true ∧
    screen103 false false true (some 20190815) = .noDeemedConsent := by
  decide

/-! ## 5. Rule 122(1)–(2) connected-party permit sunset (`s83_4A`) -/

inductive Rule122Outcome where
  | noDeemedConsent
  | activeDeemedRule92_1 (priorConditionsContinue : Bool)
  | expiredAfter20190930
  | outOfRangeDate
  deriving Repr, DecidableEq, BEq

/-- Screen for Cap. 155S r. 122(1)–(2) (`former section 83(4A) permit`):
a permit under `Cap. 155 s. 83(4A)` in effect immediately before `20190701` is
deemed to be a `r. 92(1)` consent given on `20190701` (with prior conditions
preserved under `r. 122(1)(b)`), and ceases to have effect at the end of
`30 September 2019` (`r. 122(2)`). -/
def screen122 (inEffectBefore20190701 hadPriorCondition : Bool)
    (queryDay : Nat) : Rule122Outcome :=
  if !Timeline.validDay queryDay || queryDay < belrCommencementDay || 20261207 < queryDay then
    .outOfRangeDate
  else if !inEffectBefore20190701 then
    .noDeemedConsent
  else if queryDay ≤ belrTransitionalCutoffDay then
    .activeDeemedRule92_1 hadPriorCondition
  else
    .expiredAfter20190930

theorem screen122_active_iff (live priorCond : Bool) (queryDay : Nat) :
    screen122 live priorCond queryDay = .activeDeemedRule92_1 priorCond ↔
      live = true ∧
      Timeline.validDay queryDay = true ∧
      20190701 ≤ queryDay ∧
      queryDay ≤ 20190930 := by
  cases hv : Timeline.validDay queryDay with
  | false => simp [screen122, hv]
  | true =>
    by_cases hStart : queryDay < 20190701
    · have hNotGe : ¬ (20190701 ≤ queryDay) := by omega
      simp [screen122, belrCommencementDay, hv, hStart, hNotGe]
    · have hGe : 20190701 ≤ queryDay := by omega
      by_cases hSnap : 20261207 < queryDay
      · have hNotCut : ¬ (queryDay ≤ 20190930) := by omega
        simp [screen122, belrCommencementDay, hv, hStart, hSnap, hNotCut]
      · cases live with
        | false =>
          simp [screen122, belrCommencementDay, hv, hStart, hSnap]
        | true =>
          by_cases hCut : queryDay ≤ 20190930 <;>
            simp [screen122, belrCommencementDay, belrTransitionalCutoffDay,
              hv, hStart, hGe, hSnap, hCut]

theorem screen122_sunset (priorCond : Bool) (queryDay : Nat)
    (hValid : Timeline.validDay queryDay = true)
    (hAfter : 20191001 ≤ queryDay) (hSnap : queryDay ≤ 20261207) :
    screen122 true priorCond queryDay = .expiredAfter20190930 := by
  have hNotBefore : ¬ (queryDay < 20190701) := by omega
  have hNotAfterSnap : ¬ (20261207 < queryDay) := by omega
  have hNotCut : ¬ (queryDay ≤ 20190930) := by omega
  simp [screen122, belrCommencementDay, belrTransitionalCutoffDay,
    hValid, hNotBefore, hNotAfterSnap, hNotCut]

theorem screen122_boundaries :
    screen122 true true 20190701 = .activeDeemedRule92_1 true ∧
    screen122 true false 20190930 = .activeDeemedRule92_1 false ∧
    screen122 true true 20191001 = .expiredAfter20190930 ∧
    screen122 false true 20190801 = .noDeemedConsent ∧
    screen122 true true 20190630 = .outOfRangeDate ∧
    screen122 true true 20190931 = .outOfRangeDate := by
  decide

end HKLaw.ExposureLimits
