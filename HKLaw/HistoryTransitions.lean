import HKLaw.AddressData
import HKLaw.EditionData
import HKLaw.Provisions
import HKLaw.Stale
import HKLaw.Timeline

/-!
# Remaining five `history` missing-key transitions (Caps. 131, 588B, 591, 599)

Across the 400 `.noExactKey` groups in `HKLaw.AddressData`, fifteen carry the
`history` review route (`19` matched bilingual occurrences across six chapters):

* `1` group in `batch003` (`Cap. 372 s. 24 → s. 10(1)(c)`), modeled in
  `HKLaw.Stale`;
* `9` groups (`13` occurrences) in `batch002` (`Cap. 155S` Part 9 exposure-limit
  deeming rules under `L.N. 221 of 2018`); and
* `5` remaining groups (`5` occurrences) formalized here:
  1. `Cap. 131 s. 29(13)(b) → s. 8(1A)` (`batch002`, `Ord. 25 of 2023 s. 66`,
     commenced `1 September 2023`): partial draft-plan submissions under new
     `s. 8(1)(b)` revive pre-amended `s. 8(1A)` solely for a pre-`20230901`
     exhibited plan whose *submitted part* attracted qualifying representations
     or amendments.
  2. `Cap. 588B s. 16(3) → s. 20T` and `s. 16(3) → s. 20X` (`batch004`,
     `L.N. 66 of 2022`, commenced `1 October 2022`): pre-transition HKICPA
     revocation or suspension decisions not yet effective under pre-amended
     `Cap. 588 s. 37ZD` take effect against deemed AFRC registration (`s. 16`),
     whereas undecided pre-transition grounds pass to the AFRC under amended
     `Cap. 588` (`s. 17`).
  3. `Cap. 591 s. 2(1) → s. 1(2)` and `Cap. 599 s. 17(a) → s. 16(1)` (`batch004`):
     two DoJ `"omitted as spent"` edits that produce opposite `Provisions.Scope`
     classifications on the nearest surviving XML node (`Cap. 599 s16` marked
     `.omitted` → `Scope.checkStatus` under `E.R. 1 of 2013`, versus `Cap. 591
     s1_2...3` unmarked range collapse → `Scope.operationalPath` after
     `L.N. 138 of 2007`), without extinguishing either substantive statutory
     rule.
-/

namespace HKLaw.HistoryTransitions

open HKLaw.Addresses
open HKLaw.Addresses.Snapshot
open HKLaw.Provisions
open HKLaw.Current

/-! ## 1. Snapshot capture of the five rows and 15-group `history` closure -/

def remainingHistoryHits : List Hit := [
  ⟨"131", "s29_13_b", "s8_1A", 1⟩,
  ⟨"588B", "s16_3", "s20T", 1⟩,
  ⟨"588B", "s16_3", "s20X", 1⟩,
  ⟨"591", "s2_1", "s1_2", 1⟩,
  ⟨"599", "s17_a", "s16_1", 1⟩
]

def cap155SHistoryHits : List Hit := [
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

def allHistoryHits : List Hit :=
  [Stale.hit .railway] ++ cap155SHistoryHits ++ remainingHistoryHits

theorem remaining_history_captured :
    batch002.result = .noExactKey ∧
    batch004.result = .noExactKey ∧
    remainingHistoryHits.length = 5 ∧
    remainingHistoryHits.Nodup ∧
    (remainingHistoryHits.map Hit.occurrences).sum = 5 ∧
    ⟨"131", "s29_13_b", "s8_1A", 1⟩ ∈ batch002.rows ∧
    ⟨"588B", "s16_3", "s20T", 1⟩ ∈ batch004.rows ∧
    ⟨"588B", "s16_3", "s20X", 1⟩ ∈ batch004.rows ∧
    ⟨"591", "s2_1", "s1_2", 1⟩ ∈ batch004.rows ∧
    ⟨"599", "s17_a", "s16_1", 1⟩ ∈ batch004.rows := by
  decide +kernel

theorem history_corpus_partition :
    allHistoryHits.length = 15 ∧
    allHistoryHits.Nodup ∧
    (allHistoryHits.map Hit.occurrences).sum = 19 ∧
    (allHistoryHits.map Hit.chapter).eraseDups =
      ["372", "155S", "131", "588B", "591", "599"] ∧
    (∀ h ∈ allHistoryHits,
      h ∈ batch002.rows ++ batch003.rows ++ batch004.rows) := by
  decide +kernel

private def replayDoc (docOpt : Option Document) (marks : List Mark) :
    Option (String × Scope) :=
  docOpt.map fun doc => (doc.digest.sha256, marks.foldl descend (start doc.edition))

/-! ## 2. Cap. 131 s. 29(1)–(13) partial-plan submission gate (`Ord. 25 of 2023`) -/

def townPlanning2023Day : Nat := 20230901

def cap131EnSha : String :=
  "67c408ba123ce94f1d98c20f2e7eed3d6818c5f6e7c9d91440fd7545f13d417e"
def cap131ZhSha : String :=
  "02f50466a759dfa7efba6129dbf0d13f5543d4f32ce30bf3ed1dfa0fe062c0af"

/-- Both `s. 29(13)(b)` and new partial-submission `s. 8(1)(b)` replay to
`Scope.operationalPath` in the verified bilingual XML editions of Cap. 131,
while repealed `s. 8(1A)` is absent (`.noExactKey` in `batch002`). -/
theorem cap131_edition_paths :
    replayDoc Current.Snapshot.block0031.rows[10]?
      [.absent, .operational, .absent, .absent] =
      some (cap131EnSha, .operationalPath) ∧
    replayDoc Current.Snapshot.block0031.rows[11]?
      [.absent, .operational, .absent, .absent] =
      some (cap131ZhSha, .operationalPath) := by
  decide +kernel

inductive PlanSubmission where
  | wholePlanUnder8_1_a
  | partialPlanUnder8_1_b
  deriving Repr, DecidableEq, BEq

inductive Section8_1ARoute where
  | outsideSection29
  | governedByPreAmended9_s29_6
  | complyPreAmended8_1AWholePlan
  | complyPreAmended8_1ASubmittedPart
  | newSection8WithoutOld8_1A
  | invalidDate
  deriving Repr, DecidableEq, BEq

/-- Transitional screen for Cap. 131 s. 29(1), (6), (8), and (13)(a)–(b)
(`20230901` commencement of `Ord. 25 of 2023` Part 5 Division 1):
* `s. 29(1)`: applies only if the first day of exhibition under `s. 5` preceded
  `1 September 2023` (`firstExhibitionDay < 20230901`).
* `s. 29(6)` vs. `(8)`: plans already submitted under `s. 8` before `20230901`
  follow pre-amended `s. 9`; plans not yet submitted before `20230901` use new
  `s. 8`, subject to `s. 29(13)`.
* `s. 29(13)(a)`: whole-plan submission under `s. 8(1)(a)` revives pre-amended
  `s. 8(1A)` if qualifying representations/amendments exist on any part of the
  exhibited plan (`repOnSubmittedPart || repOnUnsubmittedRemainder`).
* `s. 29(13)(b)`: partial submission under `s. 8(1)(b)` revives pre-amended
  `s. 8(1A)` *in so far as the submitted part is concerned* iff qualifying
  representations/amendments exist **in relation to the submitted part**
  (`repOnSubmittedPart = true`, pre-`20230901` under `(i)` or via `s. 29(3)` /
  `(5)` under `(ii)`). -/
def screenCap131_29_13 (firstExhibitionDay : Nat)
    (submittedBefore20230901 : Bool) (submission : PlanSubmission)
    (repOnSubmittedPart repOnUnsubmittedRemainder : Bool) : Section8_1ARoute :=
  if !Timeline.validDay firstExhibitionDay || 20261207 < firstExhibitionDay then
    .invalidDate
  else if !(firstExhibitionDay < townPlanning2023Day) then
    .outsideSection29
  else if submittedBefore20230901 then
    .governedByPreAmended9_s29_6
  else
    match submission with
    | .wholePlanUnder8_1_a =>
      if repOnSubmittedPart || repOnUnsubmittedRemainder then
        .complyPreAmended8_1AWholePlan
      else
        .newSection8WithoutOld8_1A
    | .partialPlanUnder8_1_b =>
      if repOnSubmittedPart then
        .complyPreAmended8_1ASubmittedPart
      else
        .newSection8WithoutOld8_1A

theorem screenCap131_submitted_part_iff (exhibitDay : Nat)
    (alreadySub : Bool) (submission : PlanSubmission)
    (partRep otherRep : Bool) :
    screenCap131_29_13 exhibitDay alreadySub submission partRep otherRep =
      .complyPreAmended8_1ASubmittedPart ↔
      Timeline.validDay exhibitDay = true ∧
      exhibitDay < 20230901 ∧
      alreadySub = false ∧
      submission = .partialPlanUnder8_1_b ∧
      partRep = true := by
  cases hv : Timeline.validDay exhibitDay with
  | false => simp [screenCap131_29_13, hv]
  | true =>
    by_cases hEx : exhibitDay < 20230901
    · have hNotAfterSnap : ¬ (20261207 < exhibitDay) := by omega
      cases alreadySub <;> cases submission <;> cases partRep <;> cases otherRep <;>
        simp [screenCap131_29_13, townPlanning2023Day, hv, hEx, hNotAfterSnap]
    · by_cases hAfterSnap : 20261207 < exhibitDay <;>
        simp [screenCap131_29_13, townPlanning2023Day, hv, hEx, hAfterSnap]

/-- Representations confined to an unsubmitted part of an exhibited draft plan
never affect `s. 29(13)(b)` on a partial submission, whereas they do trigger
`s. 29(13)(a)` on a whole-plan submission. -/
theorem unsubmitted_part_isolation (exhibitDay : Nat)
    (alreadySub partRep : Bool) :
    screenCap131_29_13 exhibitDay alreadySub .partialPlanUnder8_1_b partRep true =
      screenCap131_29_13 exhibitDay alreadySub .partialPlanUnder8_1_b partRep false ∧
    screenCap131_29_13 20230815 false .partialPlanUnder8_1_b false true =
      .newSection8WithoutOld8_1A ∧
    screenCap131_29_13 20230815 false .wholePlanUnder8_1_a false true =
      .complyPreAmended8_1AWholePlan := by
  refine ⟨?_, by decide, by decide⟩
  by_cases hInvalid : !Timeline.validDay exhibitDay || 20261207 < exhibitDay
  · simp [screenCap131_29_13, hInvalid]
  · by_cases hEx : !(exhibitDay < townPlanning2023Day)
    · simp [screenCap131_29_13, hInvalid, hEx]
    · cases alreadySub <;> cases partRep <;>
        simp [screenCap131_29_13, hInvalid, hEx]

/-! ## 3. Cap. 588B ss. 16–17 PIE auditor revocation/suspension transition -/

def afrcTransitionDay : Nat := 20221001

def cap588EnSha : String :=
  "45eb8bc505067b742244514a1610d99084d10ab203ffd32de65a001a270efce1"
def cap588ZhSha : String :=
  "0f47c19dfa556cf0c538114e3b834ed00aa4cf8832e084c831e598fda95c7ac4"
def cap588BEnSha : String :=
  "c8d1ccd4776c89a8525302a047b4710b531b852cccb935d45920ac854ab2558a"
def cap588BZhSha : String :=
  "4ef0d1d30f4d3ab089763927cfe1447dcfe63c85a02f063f95aa9f3b2f169608"

/-- Both `Cap. 588B s. 16(3)` (`block0174.rows[6..7]`) and parent `Cap. 588
ss. 20T, 20X` (`block0174.rows[2..3]`, amended in place under `Ord. 40 of 2021`)
replay to `Scope.operationalPath`; `s. 16(4)` of `Cap. 588B` pins `"section 20T
decision"` and `"section 20X decision"` specifically to the *pre-amended*
Ordinance rather than today's amended `Cap. 588 ss. 20T, 20X`. -/
theorem cap588_and_588B_edition_paths :
    replayDoc Current.Snapshot.block0174.rows[6]?
      [.absent, .operational, .operational, .operational, .absent] =
      some (cap588BEnSha, .operationalPath) ∧
    replayDoc Current.Snapshot.block0174.rows[7]?
      [.absent, .operational, .operational, .operational, .absent] =
      some (cap588BZhSha, .operationalPath) ∧
    replayDoc Current.Snapshot.block0174.rows[2]?
      [.absent, .operational, .operational, .operational, .operational] =
      some (cap588EnSha, .operationalPath) ∧
    replayDoc Current.Snapshot.block0174.rows[3]?
      [.absent, .operational, .operational, .operational, .operational] =
      some (cap588ZhSha, .operationalPath) := by
  decide +kernel

inductive RevocationGround where
  | section20T
  | section20X
  deriving Repr, DecidableEq, BEq

inductive SavedNoticeClause where
  | old20T_4_and_5
  | old20X_5_and_6
  deriving Repr, DecidableEq, BEq

def savedNoticeFor : RevocationGround → SavedNoticeClause
  | .section20T => .old20T_4_and_5
  | .section20X => .old20X_5_and_6

inductive AfrcTransitionRoute where
  | invalidDate
  | postTransitionMatter
  | alreadyEffectiveUnderOld37ZD
  | noDeemedRegistrationUnder6Or7
  | section16_2_and_3 (savedNotice : SavedNoticeClause)
  | section16_3_deemedEffectOnly
  | section17_handleUnderAmendedOrdinance
  deriving Repr, DecidableEq, BEq

/-- Screen for Cap. 588B ss. 16 and 17 (`20221001` transition date):
* Requires a pre-transition ground (`groundDay < 20221001`).
* If the HKICPA Council decided to revoke/suspend before `20221001` (`s. 16`):
  - if already effective under pre-amended `s. 37ZD`, `.alreadyEffectiveUnderOld37ZD`;
  - if not yet effective under `s. 37ZD` and the registration is deemed under
    `s. 6` or `s. 7`: saves pre-amended notification (`s. 20T(4)–(5)` or
    `s. 20X(5)–(6)`) when `notifiedAtTransition = false` (`s. 16(2)`), and
    applies the revocation/suspension to the deemed registration when effective
    (`s. 16(3)`).
* If no decision was made under the pre-amended Ordinance before `20221001`
  (`s. 17`), the AFRC handles the matter on and after `20221001` in accordance
  with the *amended* Ordinance. -/
def screen588B (groundDay : Nat) (ground : RevocationGround)
    (hkicpaDecidedPreTransition effectiveUnderOld37ZD
     deemedRegisteredUnder6Or7 notifiedAtTransition : Bool) :
    AfrcTransitionRoute :=
  if !Timeline.validDay groundDay || 20261207 < groundDay then
    .invalidDate
  else if !(groundDay < afrcTransitionDay) then
    .postTransitionMatter
  else if !hkicpaDecidedPreTransition then
    .section17_handleUnderAmendedOrdinance
  else if effectiveUnderOld37ZD then
    .alreadyEffectiveUnderOld37ZD
  else if !deemedRegisteredUnder6Or7 then
    .noDeemedRegistrationUnder6Or7
  else if !notifiedAtTransition then
    .section16_2_and_3 (savedNoticeFor ground)
  else
    .section16_3_deemedEffectOnly

theorem screen588B_s16_2_iff (groundDay : Nat) (ground : RevocationGround)
    (decided eff37ZD deemed notified : Bool) :
    screen588B groundDay ground decided eff37ZD deemed notified =
      .section16_2_and_3 (savedNoticeFor ground) ↔
      Timeline.validDay groundDay = true ∧
      groundDay < 20221001 ∧
      decided = true ∧
      eff37ZD = false ∧
      deemed = true ∧
      notified = false := by
  cases hv : Timeline.validDay groundDay with
  | false => simp [screen588B, hv]
  | true =>
    by_cases hPre : groundDay < 20221001
    · have hNotAfterSnap : ¬ (20261207 < groundDay) := by omega
      cases ground <;> cases decided <;> cases eff37ZD <;>
        cases deemed <;> cases notified <;>
        simp [screen588B, afrcTransitionDay, savedNoticeFor,
          hv, hPre, hNotAfterSnap]
    · by_cases hAfterSnap : 20261207 < groundDay <;>
        simp [screen588B, afrcTransitionDay, hv, hPre, hAfterSnap]

theorem screen588B_s17_iff (groundDay : Nat) (ground : RevocationGround)
    (decided eff37ZD deemed notified : Bool) :
    screen588B groundDay ground decided eff37ZD deemed notified =
      .section17_handleUnderAmendedOrdinance ↔
      Timeline.validDay groundDay = true ∧
      groundDay < 20221001 ∧
      decided = false := by
  cases hv : Timeline.validDay groundDay with
  | false => simp [screen588B, hv]
  | true =>
    by_cases hPre : groundDay < 20221001
    · have hNotAfterSnap : ¬ (20261207 < groundDay) := by omega
      cases decided <;> cases eff37ZD <;> cases deemed <;> cases notified <;>
        simp [screen588B, afrcTransitionDay, hv, hPre, hNotAfterSnap]
    · by_cases hAfterSnap : 20261207 < groundDay <;>
        simp [screen588B, afrcTransitionDay, hv, hPre, hAfterSnap]

/-- Even when the pre-transition ground date and section (`20T` or `20X`) are
known, no screen lacking the pre-transition decision state can separate `s. 16`
from `s. 17`. -/
theorem ground_date_alone_cannot_split_16_and_17 :
    ¬ ∃ f : Nat × RevocationGround → AfrcTransitionRoute,
      ∀ decided : Bool,
        f (20220915, .section20T) =
          screen588B 20220915 .section20T decided false true true := by
  rintro ⟨f, hf⟩
  have h16 := hf true
  have h17 := hf false
  exact (by decide :
    screen588B 20220915 .section20T true false true true ≠
      screen588B 20220915 .section20T false false true true)
    (h16.symm.trans h17)

/-! ## 4. Editorial spent-omission dichotomy: Cap. 599 s. 17(a) vs. Cap. 591 s. 2(1) -/

def shenzhenBayRelevantDay : Nat := 20070701
def diseaseOrdinanceStartDay : Nat := 20080714

def cap591EnSha : String :=
  "8ede90d685d14c84ff31e27d4a41d960dad3488d6cebf43ac00829a2357ce48f"
def cap591ZhSha : String :=
  "26928d2fb2ddc445a1316138c32bb8bdee02362b8fc6f48605e483f7ec08ea52"
def cap599EnSha : String :=
  "43baef8ab5127f8bdba22966e0e72bef08bd93a24a3ad8546e33b1aaf1e4eedf"
def cap599ZhSha : String :=
  "aa8f87ad6bd4f74d992febbede698cdd61f77a74888a17185ccc0089aab06697"

/-- Kernel proof of the editorial spent-omission dichotomy across `EditionData`:
* In `Cap. 599` (`block0175.rows[10..11]`), `E.R. 1 of 2013` omitted the whole
  `<section>` `s16` (`status="omitted"`), replaying to `Scope.checkStatus` and
  deleting child `s16_1`, while `s17_a` remains `Scope.operationalPath`.
* In `Cap. 591` (`block0174.rows[14..15]`), editorial omission collapsed
  subsections `(2)–(3)` into an unmarked range node `s1_2...3` (`[.absent,
  .operational, .operational, .absent]`), replaying to `Scope.operationalPath`
  even though child `s1_2` fails exact key lookup in `batch004`. -/
theorem spent_omission_scope_dichotomy :
    -- Cap. 599: referring s17_a operational, omitted parent s16 → checkStatus
    replayDoc Current.Snapshot.block0175.rows[10]?
      [.absent, .operational, .operational, .absent] =
      some (cap599EnSha, .operationalPath) ∧
    replayDoc Current.Snapshot.block0175.rows[11]?
      [.absent, .operational, .operational, .absent] =
      some (cap599ZhSha, .operationalPath) ∧
    replayDoc Current.Snapshot.block0175.rows[10]?
      [.absent, .operational, .omitted] =
      some (cap599EnSha, .checkStatus) ∧
    replayDoc Current.Snapshot.block0175.rows[11]?
      [.absent, .operational, .omitted] =
      some (cap599ZhSha, .checkStatus) ∧
    -- Cap. 591: referring s2_1 operational, range-collapsed s1_2...3 → operationalPath
    replayDoc Current.Snapshot.block0174.rows[14]?
      [.absent, .operational, .operational, .absent] =
      some (cap591EnSha, .operationalPath) ∧
    replayDoc Current.Snapshot.block0174.rows[15]?
      [.absent, .operational, .operational, .absent] =
      some (cap591ZhSha, .operationalPath) := by
  decide +kernel

inductive OmissionEncoding where
  | wholeSectionOmittedTag      -- e.g. Cap. 599 s. 16 (`Scope.checkStatus`)
  | collapsedSubsectionRange    -- e.g. Cap. 591 s. 1(2)–(3) (`Scope.operationalPath`)
  deriving Repr, DecidableEq, BEq

inductive PortAreaEpoch where
  | preExisting   -- Cap. 591 s. 2(1): acquired/accrued/made before Relevant Date (20070701)
  | future        -- Cap. 591 s. 2(1): on or after Relevant Date (20070701)
  deriving Repr, DecidableEq, BEq

/-- Cap. 591 s. 2(1) temporal classification anchored to the Relevant Date
(`1 July 2007`, appointed under `s. 1(2)` via `L.N. 138 of 2007`). Editorial
collapse of `s. 1(2)–(3)` into `s1_2...3` leaves the historical appointed date
unchanged. -/
def classifyCap591Epoch (_xmlEncoding : OmissionEncoding) (eventDay : Nat) :
    Option PortAreaEpoch :=
  if Timeline.validDay eventDay && eventDay ≤ 20261207 then
    some (if eventDay < shenzhenBayRelevantDay then .preExisting else .future)
  else
    none

/-- Cap. 591 s. 5(1): Hong Kong laws apply to the Shenzhen Bay Hong Kong Port
Area from `20070701`, except to the extent otherwise provided by an enactment
enacted (or subsidiary legislation made) on or after the Relevant Date. -/
def cap591LawApplies (queryDay : Nat)
    (carvedOutByEnactmentMadeOn : Option Nat) : Option Bool :=
  if !Timeline.validDay queryDay || queryDay < shenzhenBayRelevantDay || 20261207 < queryDay then
    none
  else
    match carvedOutByEnactmentMadeOn with
    | none => some true
    | some madeDay =>
      if Timeline.validDay madeDay && madeDay ≤ 20261207 then
        some (!(shenzhenBayRelevantDay ≤ madeDay))
      else
        none

/-- Cap. 599 s. 17(a)–(b): *Boats and Wharves (Supply of Water) Regulations*
(`Cap. 141A → Cap. 599B`) continue in operation from `20080714` notwithstanding
the `s. 16(1)` repeal of `Cap. 141` and are deemed made under `Cap. 599 s. 7`
unless subsequently repealed under `s. 7`, regardless of `E.R. 1 of 2013`
omitting `s. 16` as spent. -/
def cap599WaterRegInForce (_xmlEncoding : OmissionEncoding) (queryDay : Nat)
    (subsequentlyRepealedUnderSection7 : Bool) : Option Bool :=
  if Timeline.validDay queryDay && decide (diseaseOrdinanceStartDay ≤ queryDay) &&
      decide (queryDay ≤ 20261207) then
    some (!subsequentlyRepealedUnderSection7)
  else
    none

theorem editorial_omission_invariance (e1 e2 : OmissionEncoding)
    (day : Nat) (rep7 : Bool) :
    classifyCap591Epoch e1 day = classifyCap591Epoch e2 day ∧
    cap599WaterRegInForce e1 day rep7 = cap599WaterRegInForce e2 day rep7 :=
  ⟨rfl, rfl⟩

theorem cap591_and_599_boundaries :
    classifyCap591Epoch .collapsedSubsectionRange 20070630 = some .preExisting ∧
    classifyCap591Epoch .collapsedSubsectionRange 20070701 = some .future ∧
    cap591LawApplies 20070701 none = some true ∧
    cap591LawApplies 20200101 (some 20070630) = some true ∧
    cap591LawApplies 20200101 (some 20070701) = some false ∧
    cap599WaterRegInForce .wholeSectionOmittedTag 20080714 false = some true ∧
    cap599WaterRegInForce .wholeSectionOmittedTag 20260101 false = some true ∧
    cap599WaterRegInForce .wholeSectionOmittedTag 20260101 true = some false ∧
    cap599WaterRegInForce .wholeSectionOmittedTag 20080713 false = none := by
  decide

end HKLaw.HistoryTransitions
