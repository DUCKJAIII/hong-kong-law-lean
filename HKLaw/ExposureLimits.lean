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
* `r. 103(1)–(3)` (`2` groups, `1` occurrence each) cites `"s87A_2_a"` via
  `"former section 87A(2)(a) approval"` (covering both express `s. 87A(2)(a)`
  approvals and approvals deemed granted via `s. 87A(3)`), deeming a `r. 24(1)`
  share-acquisition consent subject to a `30 September 2019` (`20190930`)
  completion deadline when shares were not yet held (`r. 103(1)(c)`), carrying
  over attached conditions only if they were themselves in effect immediately
  before `1 July 2019` (`r. 103(1)(b)`), and barring further share acquisitions
  under the deemed consent when the shares were already held before `1 July 2019`
  (`r. 103(2)`).
* `r. 122(1)(a)–(b)` (`3` groups, `1` occurrence each) cites `"s83_4A"` via
  `"former section 83(4A) permit"`, deeming a `r. 92(1)` connected-party
  consent (carrying over conditions in effect immediately before `1 July 2019`)
  that expires at the end of `30 September 2019` (`r. 122(2)`).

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
    replayDoc Current.Snapshot.block0043.rows[10]?
      [.absent, .operational, .operational, .repealed] =
      some (cap155SEnSha, .checkStatus) ∧
    replayDoc Current.Snapshot.block0043.rows[11]?
      [.absent, .operational, .operational, .repealed] =
      some (cap155SZhSha, .checkStatus) ∧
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
  | rule102
  | rule109
  | rule114
  | rule120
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

/-- The two verified bases covered by `screenDeemedRule6`: `.consolidated` and
`.unconsolidatedAndConsolidated`. Unconsolidated-only notices are excluded
(returning `none`) unless an explicit statutory saving or authority establishes
their validity immediately before `1 July 2019` (see HKMA SPM `CR-L-1`,
31 Aug 2001, `20010831-2-EN.pdf`, p. 2). -/
def isVerifiedRule6Basis : ConsolidationBasis → Bool
  | .unconsolidated => false
  | .consolidated => true
  | .unconsolidatedAndConsolidated => true

/-- Deeming screen for Cap. 155S rr. 102(1)–(2), 109(1)–(2), 114(1)–(2), and
120(1)–(2) (given to an authorized institution): a pre-1 July 2019 `Cap. 155
s. 79A` notice produces a deemed `r. 6(1)` notice on `20190701` iff it was in
effect immediately before `20190701`, its subrule `(2)` subject matches that
rule's former Part XV section, and its basis is one of the two verified bases
(`.consolidated` or `.unconsolidatedAndConsolidated`). -/
def screenDeemedRule6 (r : Referring79ARule) (inEffectBefore20190701 : Bool)
    (noticeSubject : FormerPartXVSection) (basis : ConsolidationBasis) :
    Option DeemedRule6Notice :=
  if inEffectBefore20190701 &&
      noticeSubject == requiredFormerSubject r &&
      isVerifiedRule6Basis basis then
    some ⟨mappedBelrTarget r, basis, belrCommencementDay⟩
  else
    none

theorem screenDeemedRule6_iff (r : Referring79ARule) (live : Bool)
    (subj : FormerPartXVSection) (basis : ConsolidationBasis) :
    screenDeemedRule6 r live subj basis =
      some ⟨mappedBelrTarget r, basis, 20190701⟩ ↔
      live = true ∧ subj = requiredFormerSubject r ∧
      isVerifiedRule6Basis basis = true := by
  cases r <;> cases live <;> cases subj <;> cases basis <;> decide

theorem screenDeemedRule6_boundaries :
    screenDeemedRule6 .rule102 true .s87A .consolidated =
      some ⟨.rule23, .consolidated, 20190701⟩ ∧
    screenDeemedRule6 .rule102 true .s87A .unconsolidatedAndConsolidated =
      some ⟨.rule23, .unconsolidatedAndConsolidated, 20190701⟩ ∧
    screenDeemedRule6 .rule102 true .s87A .unconsolidated = none ∧
    screenDeemedRule6 .rule109 true .s88 .unconsolidated = none ∧
    screenDeemedRule6 .rule114 true .s81 .unconsolidated = none ∧
    screenDeemedRule6 .rule120 true .s83 .unconsolidated = none := by
  decide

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

/-! ## 4. Rule 103(1)–(3) share-acquisition deadline, condition survival and pre-held bar (`s87A_2_a`) -/

/-- Rule 103(3)(a)–(b): "former section 87A(2)(a) approval" includes both an
express approval under `s. 87A(2)(a)` and an approval deemed granted under
`s. 87A(2)(a)` by virtue of `s. 87A(3)`. -/
inductive Approval87ASource where
  | express87A_2_a
  | deemedVia87A_3
  deriving Repr, DecidableEq, BEq

/-- Rules 103(1)(b) and 122(1)(b): an attached condition carries over to the
deemed consent only if the condition itself was in effect immediately before
1 July 2019. -/
def effectivePriorCondition (hadAttachedCondition conditionInEffectBefore20190701 : Bool) : Bool :=
  hadAttachedCondition && conditionInEffectBefore20190701

inductive Rule103Outcome where
  | noDeemedConsent
  | deemedRule24_1Valid (priorConditionsContinue : Bool)
  | breachedSept30Deadline (priorConditionsContinue : Bool)
  | noFurtherAcquisitionConsent (priorConditionsContinue : Bool)
  | unknownCompletionDate (priorConditionsContinue : Bool)
  | invalidOrOutOfWindowDate
  deriving Repr, DecidableEq, BEq

/-- Screen for Cap. 155S r. 103(1)–(3) (`former section 87A(2)(a) approval`):
separates missing completion-date observations (`none` → `.unknownCompletionDate`)
from invalid or pre-commencement dates (`.invalidOrOutOfWindowDate`), and carries
over prior attached conditions only if those conditions remained in effect
immediately before `20190701`. -/
def screen103 (_source : Approval87ASource)
    (inEffectBefore20190701 alreadyHeldBefore20190701
     hadAttachedCondition conditionInEffectBefore20190701 : Bool)
    (completionDay : Option Nat) : Rule103Outcome :=
  let condLive := effectivePriorCondition hadAttachedCondition conditionInEffectBefore20190701
  if !inEffectBefore20190701 then
    .noDeemedConsent
  else if alreadyHeldBefore20190701 then
    .noFurtherAcquisitionConsent condLive
  else
    match completionDay with
    | none => .unknownCompletionDate condLive
    | some d =>
      if Timeline.validDay d && decide (belrCommencementDay ≤ d) && decide (d ≤ 20261207) then
        if d ≤ belrTransitionalCutoffDay then
          .deemedRule24_1Valid condLive
        else
          .breachedSept30Deadline condLive
      else
        .invalidOrOutOfWindowDate

theorem both_87A_3_sources_qualify103
    (live preHeld hadCond condLive : Bool) (day : Option Nat) :
    screen103 .express87A_2_a live preHeld hadCond condLive day =
      screen103 .deemedVia87A_3 live preHeld hadCond condLive day := rfl

theorem screen103_valid_iff (src : Approval87ASource)
    (live preHeld hadCond condLive : Bool) (day : Option Nat) :
    screen103 src live preHeld hadCond condLive day =
      .deemedRule24_1Valid (effectivePriorCondition hadCond condLive) ↔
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
    (src : Approval87ASource) (hadCond condLive : Bool) (day : Option Nat) :
    screen103 src true true hadCond condLive day =
      .noFurtherAcquisitionConsent (effectivePriorCondition hadCond condLive) :=
  rfl

theorem screen103_boundaries :
    screen103 .express87A_2_a true false true true (some 20190701) = .deemedRule24_1Valid true ∧
    screen103 .express87A_2_a true false true false (some 20190701) = .deemedRule24_1Valid false ∧
    screen103 .deemedVia87A_3 true false false false (some 20190930) = .deemedRule24_1Valid false ∧
    screen103 .express87A_2_a true false true true (some 20191001) = .breachedSept30Deadline true ∧
    screen103 .express87A_2_a true false true true none = .unknownCompletionDate true ∧
    screen103 .express87A_2_a true false true true (some 20190931) = .invalidOrOutOfWindowDate ∧
    screen103 .express87A_2_a true false true true (some 20190630) = .invalidOrOutOfWindowDate ∧
    screen103 .express87A_2_a true true true true (some 20190815) = .noFurtherAcquisitionConsent true ∧
    screen103 .express87A_2_a false false true true (some 20190815) = .noDeemedConsent := by
  decide

/-! ## 5. Rule 122(1)–(2) connected-party permit sunset (`s83_4A`) -/

inductive Rule122Outcome where
  | invalidOrPostSnapshotDate
  | beforeBelrCommencement
  | noDeemedConsent
  | activeDeemedRule92_1 (priorConditionsContinue : Bool)
  | expiredAfter20190930
  deriving Repr, DecidableEq, BEq

/-- Screen for Cap. 155S r. 122(1)–(2) (`former section 83(4A) permit`):
separates invalid/post-snapshot dates from pre-commencement queries
(`queryDay < 20190701`), preserves attached conditions only if they were in
effect immediately before `20190701` (`r. 122(1)(b)`), and expires the deemed
consent after `20190930` (`r. 122(2)`). -/
def screen122 (inEffectBefore20190701 hadAttachedCondition conditionInEffectBefore20190701 : Bool)
    (queryDay : Nat) : Rule122Outcome :=
  let condLive := effectivePriorCondition hadAttachedCondition conditionInEffectBefore20190701
  if !Timeline.validDay queryDay || 20261207 < queryDay then
    .invalidOrPostSnapshotDate
  else if queryDay < belrCommencementDay then
    .beforeBelrCommencement
  else if !inEffectBefore20190701 then
    .noDeemedConsent
  else if queryDay ≤ belrTransitionalCutoffDay then
    .activeDeemedRule92_1 condLive
  else
    .expiredAfter20190930

theorem screen122_active_iff (live hadCond condLive : Bool) (queryDay : Nat) :
    screen122 live hadCond condLive queryDay =
      .activeDeemedRule92_1 (effectivePriorCondition hadCond condLive) ↔
      live = true ∧
      Timeline.validDay queryDay = true ∧
      20190701 ≤ queryDay ∧
      queryDay ≤ 20190930 := by
  cases hv : Timeline.validDay queryDay with
  | false => simp [screen122, hv]
  | true =>
    by_cases hSnap : 20261207 < queryDay
    · have hNotCut : ¬ (queryDay ≤ 20190930) := by omega
      simp [screen122, hv, hSnap, hNotCut]
    · by_cases hStart : queryDay < 20190701
      · have hNotGe : ¬ (20190701 ≤ queryDay) := by omega
        simp [screen122, belrCommencementDay, hv, hSnap, hStart, hNotGe]
      · have hGe : 20190701 ≤ queryDay := by omega
        cases live with
        | false =>
          simp [screen122, belrCommencementDay, hv, hSnap, hStart]
        | true =>
          by_cases hCut : queryDay ≤ 20190930 <;>
            simp [screen122, belrCommencementDay, belrTransitionalCutoffDay,
              hv, hSnap, hStart, hGe, hCut]

theorem screen122_sunset (hadCond condLive : Bool) (queryDay : Nat)
    (hValid : Timeline.validDay queryDay = true)
    (hAfter : 20191001 ≤ queryDay) (hSnap : queryDay ≤ 20261207) :
    screen122 true hadCond condLive queryDay = .expiredAfter20190930 := by
  have hNotBefore : ¬ (queryDay < 20190701) := by omega
  have hNotAfterSnap : ¬ (20261207 < queryDay) := by omega
  have hNotCut : ¬ (queryDay ≤ 20190930) := by omega
  simp [screen122, belrCommencementDay, belrTransitionalCutoffDay,
    hValid, hNotBefore, hNotAfterSnap, hNotCut]

theorem screen122_boundaries :
    screen122 true true true 20190701 = .activeDeemedRule92_1 true ∧
    screen122 true true false 20190701 = .activeDeemedRule92_1 false ∧
    screen122 true false false 20190930 = .activeDeemedRule92_1 false ∧
    screen122 true true true 20191001 = .expiredAfter20190930 ∧
    screen122 false true true 20190801 = .noDeemedConsent ∧
    screen122 true true true 20190630 = .beforeBelrCommencement ∧
    screen122 true true true 20190931 = .invalidOrPostSnapshotDate := by
  decide

end HKLaw.ExposureLimits
