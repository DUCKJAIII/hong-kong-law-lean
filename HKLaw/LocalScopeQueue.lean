import HKLaw.LocalScopeData

/-!
# Forty-one queued local-scope review pairs · 四十一組待覆核局部範圍詞配對

Anchors invariants from `results/local-scope.json` and screening checks directly
to `HKLaw.LocalScope.Snapshot.groups` and `HKLaw.LocalScope.Snapshot.queue`
(7 December 2026 release `a06088fd2679d2bf48262ac6`). See `docs/LOCAL-SCOPE.md`.

Under Cap. 1 ss. 10A–10B
(<https://www.elegislation.gov.hk/hk/cap1/s10B!en>,
<https://www.elegislation.gov.hk/hk/cap1/s10B!zh-Hant-HK>),
both authentic texts have equal standing and are presumed to share the same
meaning. Where ordinary statutory interpretation leaves a difference, the
reconciled meaning considers statutory object and purpose and need not equal
either literal scope word.

本模組將 `results/local-scope.json` 的統計不變量與篩查規則，直接對照至
`HKLaw.LocalScope.Snapshot` 所載之 41 組待覆核局部範圍詞配對（2026 年 12 月 7 日
版本）。依第 1 章第 10A、10B 條，兩份真確文本同等真確並推定意義相同；若經一般釋義
後仍有分歧，協調解釋須考慮立法目的及作用，未必採用任一字面範圍詞。
-/

namespace HKLaw.LocalScopeQueue
open HKLaw.LocalScope HKLaw.LocalScope.Snapshot

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

/-- Sum of recorded pair counts for one instrument class and route. -/
def groupSum (sub : Bool) (r : Route) : Nat :=
  ((groups.filter (fun g => g.phrase.subsidiary == sub && g.reported == r)).map Group.size).sum

/-- Total recorded pair count for one instrument class (`false` = Ordinance,
`true` = subsidiary legislation). -/
def typeTotal (sub : Bool) : Nat :=
  ((groups.filter (fun g => g.phrase.subsidiary == sub)).map Group.size).sum

/-- Core queue invariants directly over `Snapshot.queue`. -/
theorem queue_invariants :
    queue.length = 41 ∧
    (queue.map fun x => (x.chapter, x.printed, x.block)).Nodup ∧
    queue.all (·.pair.route.queue) = true ∧
    (queue.filter (·.pair.caution)).length = 2 ∧
    (queue.map Occurrence.chapter).eraseDups.length = 36 ∧
    (queue.filter (fun x => x.pair.caution && x.pair.route == .contrast)).length = 1 := by
  decide +kernel

/-- Caution-flagged cue count across all groups in `Snapshot.groups`, matching
`matched_cues_with_caution` in `results/local-scope.json`. -/
theorem matched_cues_with_caution_eq :
    ((groups.filter (·.phrase.caution)).map Group.size).sum = 166 := by
  decide +kernel

/-- Complete Ordinance route breakdown matching `results/local-scope.json`. -/
theorem ordinance_breakdown :
    groupSum false .same = 23618 ∧
    groupSum false .localNumber = 0 ∧
    groupSum false .collectiveOrSingle = 1 ∧
    groupSum false .layout = 0 ∧
    groupSum false .contrast = 31 ∧
    groupSum false .numbered = 1 ∧
    groupSum false .distributed = 1 ∧
    groupSum false .otherOrdinance = 0 ∧
    typeTotal false = 23652 := by
  decide +kernel

/-- Complete subsidiary-legislation route breakdown matching
`results/local-scope.json`. -/
theorem subsidiary_breakdown :
    groupSum true .same = 6340 ∧
    groupSum true .localNumber = 1816 ∧
    groupSum true .collectiveOrSingle = 1590 ∧
    groupSum true .layout = 102 ∧
    groupSum true .contrast = 5 ∧
    groupSum true .numbered = 0 ∧
    groupSum true .distributed = 0 ∧
    groupSum true .otherOrdinance = 3 ∧
    typeTotal true = 9856 := by
  decide +kernel

/-- Queued occurrences partitioned by instrument class and route. -/
theorem queue_by_type_and_route :
    (queue.filter (fun x => !x.pair.subsidiary && x.pair.route == .contrast)).length = 31 ∧
    (queue.filter (fun x => !x.pair.subsidiary && x.pair.route == .numbered)).length = 1 ∧
    (queue.filter (fun x => !x.pair.subsidiary && x.pair.route == .distributed)).length = 1 ∧
    (queue.filter (fun x => x.pair.subsidiary && x.pair.route == .contrast)).length = 5 ∧
    (queue.filter (fun x => x.pair.subsidiary && x.pair.route == .otherOrdinance)).length = 3 := by
  decide +kernel

/-- Grand total across both instrument classes matches `Snapshot.totals`. -/
theorem type_totals_sum :
    typeTotal false + typeTotal true = 33508 := by
  have hO := ordinance_breakdown.2.2.2.2.2.2.2.2
  have hS := subsidiary_breakdown.2.2.2.2.2.2.2.2
  omega

/-- Language side of an authentic bilingual pair. -/
inductive Side where
  | english
  | chinese
  deriving Repr, DecidableEq

/-- Structural containment side carrying the wider scope word for directly
comparable unit pairs (`ordinance`/`section`, `part`/`division`). -/
def widerSide : Pair → Option Side
  | ⟨_, .ordinance, .section, .plain, _⟩ => some .english
  | ⟨_, .section, .ordinance, .plain, _⟩ => some .chinese
  | ⟨_, .part, .division, .plain, _⟩ => some .english
  | ⟨_, .division, .part, .plain, _⟩ => some .chinese
  | _ => none

/-- The queued `.section`/`.ordinance` contrast pair in Cap. 522 s. 86(3)
(<https://www.elegislation.gov.hk/hk/cap522/s86!en>,
<https://www.elegislation.gov.hk/hk/cap522/s86!zh-Hant-HK>) and the reversed
`.ordinance`/`.section` contrast pair in Cap. 21 s. 7(3)(c)
(<https://www.elegislation.gov.hk/hk/cap21/s7!en>,
<https://www.elegislation.gov.hk/hk/cap21/s7!zh-Hant-HK>) both appear in
`Snapshot.queue`. No uniform language-side rule picks the wider word even for
that single unit pair; under Cap. 1 ss. 10A–10B, reconciliation considers object
and purpose and need not select either literal word. -/
theorem no_uniform_wider_side_section_ordinance :
    cap522_s86_3_content ∈ queue ∧
    cap21_s7_3_c_content ∈ queue ∧
    ¬ ∃ side : Side,
      ∀ x ∈ queue,
        (x.pair.en = .section ∧ x.pair.tc = .ordinance ∨
         x.pair.en = .ordinance ∧ x.pair.tc = .section) →
        widerSide x.pair = some side := by
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  rintro ⟨side, h⟩
  have h522 : some Side.chinese = some side :=
    h cap522_s86_3_content (by decide +kernel) (by decide +kernel)
  have h21 : some Side.english = some side :=
    h cap21_s7_3_c_content (by decide +kernel) (by decide +kernel)
  have clash : Side.chinese = Side.english :=
    Option.some.inj (h522.trans h21.symm)
  exact (by decide : Side.chinese ≠ Side.english) clash

/-- The queued `.part`/`.division` contrast pair in Cap. 571 s. 351(a)
(<https://www.elegislation.gov.hk/hk/cap571/s351!en>,
<https://www.elegislation.gov.hk/hk/cap571/s351!zh-Hant-HK>) and the reversed
`.division`/`.part` contrast pair in Cap. 622 s. 625
(<https://www.elegislation.gov.hk/hk/cap622/s625!en>,
<https://www.elegislation.gov.hk/hk/cap622/s625!zh-Hant-HK>) both appear in
`Snapshot.queue`. Again, no uniform language-side rule picks the wider word. -/
theorem no_uniform_wider_side_part_division :
    cap571_s351_a_content ∈ queue ∧
    cap622_s625_leadIn ∈ queue ∧
    ¬ ∃ side : Side,
      ∀ x ∈ queue,
        (x.pair.en = .part ∧ x.pair.tc = .division ∨
         x.pair.en = .division ∧ x.pair.tc = .part) →
        widerSide x.pair = some side := by
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  rintro ⟨side, h⟩
  have h571 : some Side.english = some side :=
    h cap571_s351_a_content (by decide +kernel) (by decide +kernel)
  have h622 : some Side.chinese = some side :=
    h cap622_s625_leadIn (by decide +kernel) (by decide +kernel)
  have clash : Side.english = Side.chinese :=
    Option.some.inj (h571.trans h622.symm)
  exact (by decide : Side.english ≠ Side.chinese) clash

/-- Across the entire queue, no uniform language-side rule matches `widerSide`
on comparable contrast pairs. -/
theorem no_uniform_wider_side_in_queue :
    ¬ ∃ side : Side,
      ∀ x ∈ queue, ∀ w : Side, widerSide x.pair = some w → w = side := by
  rintro ⟨side, h⟩
  have h522 : Side.chinese = side :=
    h cap522_s86_3_content (by decide +kernel) .chinese (by decide +kernel)
  have h21 : Side.english = side :=
    h cap21_s7_3_c_content (by decide +kernel) .english (by decide +kernel)
  exact (by decide : Side.chinese ≠ Side.english) (h522.trans h21.symm)

/-- Automatic positional probing is disabled outside plain main-Ordinance
readings. -/
theorem probe_none_of_subsidiary_or_nonplain (x : Occurrence) (o t : Place)
    (h : x.pair.subsidiary = true ∨ x.pair.context ≠ .plain) :
    probe x o t = ⟨none, none⟩ := by
  unfold probe
  split
  · rename_i gate
    rcases h with hs | hc
    · exact absurd gate.2.2.1 (by simp [hs])
    · exact absurd gate.2.2.2.1 hc
  · rfl

/-- In `Snapshot.queue`, exactly 10 rows lie outside plain main-Ordinance
`.contrast` readings (5 subsidiary `.contrast`, 3 subsidiary `.otherOrdinance`,
1 Ordinance `.numbered`, and 1 Ordinance `.distributed`). -/
theorem non_ordinance_contrast_queue_count :
    (queue.filter (fun x => x.pair.subsidiary || x.pair.route != .contrast)).length = 10 := by
  decide +kernel

/-- Every non-(Ordinance `.contrast`) row in `Snapshot.queue` is either
subsidiary legislation or non-`.plain` context. -/
private theorem queue_non_ord_contrast_gate :
    ∀ x ∈ queue,
      (x.pair.subsidiary = true ∨ x.pair.route ≠ .contrast) →
      (x.pair.subsidiary = true ∨ x.pair.context ≠ .plain) := by
  decide +kernel

/-- All 10 non-(Ordinance `.contrast`) queued rows return `⟨none, none⟩` under
`probe` for every pair of origin and test places. -/
theorem non_ordinance_contrast_all_blocked_by_probe (x : Occurrence) (o t : Place)
    (hx : x ∈ queue)
    (h : x.pair.subsidiary = true ∨ x.pair.route ≠ .contrast) :
    probe x o t = ⟨none, none⟩ :=
  probe_none_of_subsidiary_or_nonplain x o t (queue_non_ord_contrast_gate x hx h)

/-- Screening facts for the three subsidiary `.otherOrdinance` rows:
Cap. 162C s. 12(1) (<https://www.elegislation.gov.hk/hk/cap162C/s12!en>,
<https://www.elegislation.gov.hk/hk/cap162C/s12!zh-Hant-HK>),
Cap. 556A s. 15 (<https://www.elegislation.gov.hk/hk/cap556A/s15!en>,
<https://www.elegislation.gov.hk/hk/cap556A/s15!zh-Hant-HK>), and
Cap. 89A s. 29(1) (<https://www.elegislation.gov.hk/hk/cap89A/s29!en>,
<https://www.elegislation.gov.hk/hk/cap89A/s29!zh-Hant-HK>).

Under Cap. 1 s. 31(1) (<https://www.elegislation.gov.hk/hk/cap1/s31>), subject
to s. 2 and contrary intention, a reference to the Ordinance in subsidiary
legislation refers to the empowering Ordinance under which it is made. In these
three rows the English block references the empowering Ordinance separately from
the local subsidiary-legislation term. All three checks must be inspected and
true to treat the pair as an aligned parent reference:
1. `parentOrdinanceNamedInEnglish`: English separately references the parent Ordinance;
2. `chineseRefersToParentOrdinance`: Chinese refers to that same empowering Ordinance
   under Cap. 1 s. 31(1);
3. `englishLocalTermAlignedInChinese`: the English local subsidiary-legislation
   term also has an aligned counterpart in the Chinese block;
4. `genuineContrastConfirmed`: affirmative textual evidence establishes a genuine
   local-scope contrast rather than an unresolved structural asymmetry.

When all three alignment checks hold without contradictory contrast evidence,
the pair is classified as `.alignedParentReference`. When any of the three
alignment checks is `some false` (for example, both parent checks are `true`
while local-term alignment is `false`), the pair remains `.needsManualReview`
unless `genuineContrastConfirmed = some true`. -/
structure OtherOrdinanceFacts where
  subsidiaryInstrument : Bool
  parentOrdinanceNamedInEnglish : Option Bool
  chineseRefersToParentOrdinance : Option Bool
  englishLocalTermAlignedInChinese : Option Bool
  genuineContrastConfirmed : Option Bool
  deriving Repr, DecidableEq

inductive OtherOrdinanceOutcome where
  | notSubsidiary
  | parentReferenceUnverified
  | alignedParentReference
  | needsManualReview
  | genuineLocalContrast
  deriving Repr, DecidableEq

def otherOrdinanceScreen (f : OtherOrdinanceFacts) : OtherOrdinanceOutcome :=
  if !f.subsidiaryInstrument then .notSubsidiary
  else
    match f.parentOrdinanceNamedInEnglish,
          f.chineseRefersToParentOrdinance,
          f.englishLocalTermAlignedInChinese with
    | none, _, _ | _, none, _ | _, _, none => .parentReferenceUnverified
    | some true, some true, some true =>
      if f.genuineContrastConfirmed == some true then .needsManualReview
      else .alignedParentReference
    | some _, some _, some _ =>
      if f.genuineContrastConfirmed == some true then .genuineLocalContrast
      else .needsManualReview

/-- The exact three `.otherOrdinance` rows in `Snapshot.queue`. -/
theorem otherOrdinance_rows_eq :
    queue.filter (fun x => x.pair.route == .otherOrdinance) =
      [cap162C_s12_1_content, cap556A_s15_leadIn, cap89A_s29_1_leadIn] := by
  decide +kernel

/-- Without confirmed evidence of a genuine contrast, a failed local-term
alignment leaves the pair in `.needsManualReview`. -/
theorem failed_local_alignment_needs_manual_review (contrast? : Option Bool)
    (hNoContrast : contrast? ≠ some true) :
    otherOrdinanceScreen ⟨true, some true, some true, some false, contrast?⟩ =
      .needsManualReview := by
  rcases contrast? with _ | (_ | _)
  · rfl
  · rfl
  · exact absurd rfl hNoContrast

/-- `.genuineLocalContrast` is returned iff the instrument is subsidiary, all
three parent/local checks have been inspected with at least one `false`, and
affirmative evidence of a genuine contrast is supplied (`some true`). -/
theorem other_ordinance_genuine_contrast_requires_evidence (f : OtherOrdinanceFacts) :
    otherOrdinanceScreen f = .genuineLocalContrast ↔
      f.subsidiaryInstrument = true ∧
      f.genuineContrastConfirmed = some true ∧
      ∃ pEn pZh loc : Bool,
        f.parentOrdinanceNamedInEnglish = some pEn ∧
        f.chineseRefersToParentOrdinance = some pZh ∧
        f.englishLocalTermAlignedInChinese = some loc ∧
        (pEn = false ∨ pZh = false ∨ loc = false) := by
  rcases f with ⟨sub, pEn?, pZh?, loc?, c?⟩
  cases sub <;>
    (rcases pEn? with _ | (_ | _)) <;>
    (rcases pZh? with _ | (_ | _)) <;>
    (rcases loc? with _ | (_ | _)) <;>
    (rcases c? with _ | (_ | _)) <;>
    decide

theorem other_ordinance_requires_all_three_checks :
    otherOrdinanceScreen ⟨false, some true, some true, some true, some false⟩ = .notSubsidiary ∧
    otherOrdinanceScreen ⟨true, none, some true, some true, none⟩ = .parentReferenceUnverified ∧
    otherOrdinanceScreen ⟨true, none, some false, some true, some true⟩ = .parentReferenceUnverified ∧
    otherOrdinanceScreen ⟨true, some true, none, some true, none⟩ = .parentReferenceUnverified ∧
    otherOrdinanceScreen ⟨true, some false, none, some true, some true⟩ = .parentReferenceUnverified ∧
    otherOrdinanceScreen ⟨true, some true, some true, none, none⟩ = .parentReferenceUnverified ∧
    otherOrdinanceScreen ⟨true, some false, some false, none, some true⟩ = .parentReferenceUnverified ∧
    otherOrdinanceScreen ⟨true, some true, some true, some true, none⟩ = .alignedParentReference ∧
    otherOrdinanceScreen ⟨true, some true, some true, some true, some false⟩ = .alignedParentReference ∧
    otherOrdinanceScreen ⟨true, some true, some true, some true, some true⟩ = .needsManualReview ∧
    otherOrdinanceScreen ⟨true, some true, some true, some false, none⟩ = .needsManualReview ∧
    otherOrdinanceScreen ⟨true, some true, some true, some false, some false⟩ = .needsManualReview ∧
    otherOrdinanceScreen ⟨true, some false, some true, some true, none⟩ = .needsManualReview ∧
    otherOrdinanceScreen ⟨true, some true, some false, some true, some false⟩ = .needsManualReview ∧
    otherOrdinanceScreen ⟨true, some false, some true, some true, some true⟩ = .genuineLocalContrast ∧
    otherOrdinanceScreen ⟨true, some true, some false, some true, some true⟩ = .genuineLocalContrast ∧
    otherOrdinanceScreen ⟨true, some true, some true, some false, some true⟩ = .genuineLocalContrast := by
  decide

/-- Screening facts for the unique `.numbered` row in `Snapshot.queue`,
Cap. 1161 s. 14(2)(f) (<https://www.elegislation.gov.hk/hk/cap1161/s14!en>,
<https://www.elegislation.gov.hk/hk/cap1161/s14!zh-Hant-HK>), where the Chinese
term sits inside a longer numbered phrase pointing to the same subsection.
Subsection identifiers are alphanumeric strings matching `[0-9]+[A-Z]*`,
mirroring `qualification` in `scripts/local_scope.py` (e.g. `"2"`, `"2A"`). -/
structure NumberedRefFacts where
  enclosingSubsectionNumber : String
  englishSubsectionNumber : String
  chineseQualifyingSubsection : Option String
  sameEnclosingSection : Option Bool
  deriving Repr, DecidableEq

inductive NumberedRefOutcome where
  | matchesSubsection
  | subsectionMismatch
  | unresolved
  deriving Repr, DecidableEq

def numberedRefScreen (f : NumberedRefFacts) : NumberedRefOutcome :=
  match f.sameEnclosingSection, f.chineseQualifyingSubsection with
  | none, _ | _, none => .unresolved
  | some true, some n =>
      if f.enclosingSubsectionNumber == f.englishSubsectionNumber &&
         n == f.englishSubsectionNumber then
        .matchesSubsection
      else
        .subsectionMismatch
  | some false, some _ => .subsectionMismatch

/-- Cap. 1161 s. 14(2)(f) is the unique `.numbered` row in `Snapshot.queue`. -/
theorem numbered_rows_eq :
    queue.filter (fun x => x.pair.route == .numbered) = [cap1161_s14_2_f_leadIn] := by
  decide +kernel

theorem numbered_ref_screen_cases :
    numberedRefScreen ⟨"2", "2", some "2", some true⟩ = .matchesSubsection ∧
    numberedRefScreen ⟨"2A", "2A", some "2A", some true⟩ = .matchesSubsection ∧
    numberedRefScreen ⟨"3", "2", some "2", some true⟩ = .subsectionMismatch ∧
    numberedRefScreen ⟨"2", "2", some "3", some true⟩ = .subsectionMismatch ∧
    numberedRefScreen ⟨"2", "2", some "2A", some true⟩ = .subsectionMismatch ∧
    numberedRefScreen ⟨"2", "2", some "2", some false⟩ = .subsectionMismatch ∧
    numberedRefScreen ⟨"2", "2", none, some true⟩ = .unresolved ∧
    numberedRefScreen ⟨"2", "2", none, some false⟩ = .unresolved ∧
    numberedRefScreen ⟨"2", "2", some "2", none⟩ = .unresolved ∧
    numberedRefScreen ⟨"2", "2", none, none⟩ = .unresolved := by
  decide

/-- Distinct numbering spaces within Cap. 21
(<https://www.elegislation.gov.hk/hk/cap21/s7!en>,
<https://www.elegislation.gov.hk/hk/cap21/s7!zh-Hant-HK>). Main-body s. 7 and
Schedule Part I s. 7 share the local numeral `s7` but occupy separate spaces. -/
inductive Cap21Space where
  | mainBody
  | schedulePartI
  deriving Repr, DecidableEq

structure Cap21Addr where
  space : Cap21Space
  sectionNum : String
  deriving Repr, DecidableEq

def cap21MainS7 : Cap21Addr := ⟨.mainBody, "s7"⟩
def cap21SchedPartIS7 : Cap21Addr := ⟨.schedulePartI, "s7"⟩

/-- Keyed main-body place for Cap. 21 s. 7(3)(c), distinct from Schedule Part I s. 7. -/
def cap21MainPlace : Place := ⟨"21", [(.section, "s7")]⟩
/-- Keyed place for Schedule Part I s. 7 using a space-qualified key. -/
def cap21SchedPartIPlace : Place := ⟨"21", [(.section, "Sched.PtI.s7")]⟩
/-- Colliding place where both Cap. 21 sevens are collapsed to the bare label `s7`. -/
def cap21CollidingPlace : Place := ⟨"21", [(.section, "s7"), (.section, "s7")]⟩

/-- Separating numbering spaces preserves the positional contrast for
Cap. 21 s. 7(3)(c), while collapsing both sevens to a duplicate bare key makes
`Place.key` return `none` and hides the comparison under `probe`. -/
theorem cap21_section7_space_screen :
    cap21MainS7.sectionNum = cap21SchedPartIS7.sectionNum ∧
    cap21MainS7 ≠ cap21SchedPartIS7 ∧
    cap21CollidingPlace.key .section = none ∧
    probe cap21_s7_3_c_content cap21CollidingPlace cap21SchedPartIPlace = ⟨none, none⟩ ∧
    probe cap21_s7_3_c_content cap21MainPlace cap21SchedPartIPlace = ⟨some true, some false⟩ ∧
    (probe cap21_s7_3_c_content cap21MainPlace cap21SchedPartIPlace).apart = true ∧
    probe cap21_s7_3_c_content cap21MainPlace cap21MainPlace = ⟨some true, some true⟩ := by
  decide +kernel

end HKLaw.LocalScopeQueue
