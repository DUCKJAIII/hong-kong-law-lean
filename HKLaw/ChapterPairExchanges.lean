import HKLaw.Links
import HKLaw.RegistryData

/-!
# Chapter-pair single exchanges · 章號配對單項互換

See `results/findings.tsv`, `results/findings.json`, `results/link-fixes.json`,
`docs/LINKS.md`, and `scripts/findings.py` for the 7 December 2026 HKeL release
(`a06088fd2679d2bf48262ac6`).

本模組將 `results/findings.tsv` 中兩宗 `chapter_pair` 單項互換直接連繫至
`HKLaw.Links` 的雙語連結候選個案及 `HKLaw.Registry.Snapshot` 的目錄紀錄，並核對
`results/findings.json` 的匯總恆等式。兩宗個案的修復方向相反，顯示在《釋義及通則條例》
（第 1 章）第 10B 條中英文本同等真確的原則下，不能機械地偏重英文或中文文本；
同時第 112 章一例的兩個目標章號在目錄中均標示為現行有效，不能僅憑狀態欄位自動揀選。
本模組僅作標記與數據核對，不裁定法律效力。

HKeL chapter links (bilingual):
- [Cap. 112 EN](https://www.elegislation.gov.hk/hk/cap112!en) / [第 112 章中文](https://www.elegislation.gov.hk/hk/cap112!zh-Hant-HK)
- [Cap. 117 EN](https://www.elegislation.gov.hk/hk/cap117!en) / [第 117 章中文](https://www.elegislation.gov.hk/hk/cap117!zh-Hant-HK)
- [Cap. 32 EN](https://www.elegislation.gov.hk/hk/cap32!en) / [第 32 章中文](https://www.elegislation.gov.hk/hk/cap32!zh-Hant-HK)
- [Cap. 622 EN](https://www.elegislation.gov.hk/hk/cap622!en) / [第 622 章中文](https://www.elegislation.gov.hk/hk/cap622!zh-Hant-HK)
- [Cap. 77 EN](https://www.elegislation.gov.hk/hk/cap77!en) / [第 77 章中文](https://www.elegislation.gov.hk/hk/cap77!zh-Hant-HK)
- [Cap. 177 EN](https://www.elegislation.gov.hk/hk/cap177!en) / [第 177 章中文](https://www.elegislation.gov.hk/hk/cap177!zh-Hant-HK)
-/

namespace HKLaw.ChapterPairExchanges

open HKLaw.Current

/-- Aggregate counts recorded in `results/findings.json` for `chapter_pair`. -/
structure ScanAggregates where
  chapterPairs : Nat
  sharedSources : Nat
  equalMultisets : Nat
  singleExchanges : Nat
  otherDifferences : Nat
  groupedReviewItems : Nat
  deriving Repr, DecidableEq

/-- Frozen `chapter_pair_*` summary values from `results/findings.json`. -/
def snapshotAggregates : ScanAggregates :=
  ⟨3174, 10511, 10447, 2, 62, 2⟩

/-- `snapshotAggregates.chapterPairs` matches the total record count proved for
`HKLaw.Registry.Snapshot`. -/
theorem aggregates_chapter_pairs_eq_registry_total :
    snapshotAggregates.chapterPairs =
      (Registry.total (Registry.Snapshot.parts.map Registry.Part.counts)).records := by
  rw [Registry.Snapshot.catalogue_totals]
  rfl

/-- Exact partition of shared chapter-pair sources in `results/findings.json`. -/
theorem aggregates_partition :
    snapshotAggregates.equalMultisets + snapshotAggregates.singleExchanges +
      snapshotAggregates.otherDifferences = snapshotAggregates.sharedSources ∧
    snapshotAggregates.singleExchanges = snapshotAggregates.groupedReviewItems ∧
    snapshotAggregates.chapterPairs =
      (Registry.total (Registry.Snapshot.parts.map Registry.Part.counts)).records := by
  refine ⟨by decide, by decide, aggregates_chapter_pairs_eq_registry_total⟩

/-- Chapter-level HKeL href prefix used by `HKLaw.Links`. -/
def chapterHref (cap : String) : String :=
  "/hk/cap" ++ cap

private def isAsciiDigit (c : Char) : Bool :=
  '0' ≤ c && c ≤ '9'

private def isAsciiUpper (c : Char) : Bool :=
  'A' ≤ c && c ≤ 'Z'

private def isAsciiLower (c : Char) : Bool :=
  'a' ≤ c && c ≤ 'z'

private def isAsciiAlphaNum (c : Char) : Bool :=
  isAsciiDigit c || isAsciiUpper c || isAsciiLower c

private def isValidNumberAndSuffix (cs : List Char) : Bool :=
  let digits := cs.takeWhile isAsciiDigit
  let rest := cs.dropWhile isAsciiDigit
  1 ≤ digits.length && rest.length ≤ 2 && rest.all isAsciiUpper

/-- Validate canonical uppercase HKeL chapter code syntax matching `scripts/scan.py`:
`^[0-9]+[A-Z]{0,2}$` or `^A[0-9]+[A-Z]{0,2}$`. -/
def isValidChapterCode (s : String) : Bool :=
  match s.toList with
  | 'A' :: rest => isValidNumberAndSuffix rest
  | cs => isValidNumberAndSuffix cs

private theorem length_dropWhile_le {α : Type} (p : α → Bool) :
    ∀ xs : List α, (xs.dropWhile p).length ≤ xs.length
  | [] => Nat.le_refl 0
  | x :: xs => by
    simp only [List.dropWhile]
    split
    · exact Nat.le_trans (length_dropWhile_le p xs) (Nat.le_succ _)
    · exact Nat.le_refl _

private def isValidAddressSegments : List Char → Bool
  | [] => true
  | '_' :: rest =>
    let seg := rest.takeWhile isAsciiAlphaNum
    let tail := rest.dropWhile isAsciiAlphaNum
    1 ≤ seg.length && seg.length ≤ 12 && isValidAddressSegments tail
  | _ => false
termination_by cs => cs.length
decreasing_by
  exact Nat.lt_succ_of_le (length_dropWhile_le isAsciiAlphaNum rest)

/-- Validate HKLM `ADDRESS` syntax matching `scripts/scan.py`:
`^s[0-9]+[A-Z]{0,5}(?:_[A-Za-z0-9]{1,12})*$`. -/
def isValidAddress (s : String) : Bool :=
  match s.toList with
  | 's' :: rest =>
    let digits := rest.takeWhile isAsciiDigit
    let afterDigits := rest.dropWhile isAsciiDigit
    let uppers := afterDigits.takeWhile isAsciiUpper
    let tail := afterDigits.dropWhile isAsciiUpper
    1 ≤ digits.length && uppers.length ≤ 5 && isValidAddressSegments tail
  | _ => false

/-- Lookup a chapter record directly inside a verified `HKLaw.Registry.Part`. -/
def lookupInPart (p : Registry.Part) (cap : String) : Option Edition :=
  p.rows.find? fun e => e.chapter == cap

/-- Any record found via `lookupInPart` in a part of `Registry.Snapshot.parts`
belongs to the full `Registry.Snapshot.catalogue`. -/
theorem mem_catalogue_of_lookup_in_part {p : Registry.Part} {cap : String} {e : Edition}
    (hp : p ∈ Registry.Snapshot.parts) (h : lookupInPart p cap = some e) :
    e ∈ Registry.Snapshot.catalogue := by
  exact List.mem_flatMap.mpr ⟨p, hp, List.mem_of_find?_eq_some h⟩

/-- Frozen `Edition` record for Cap. 112 drawn directly from `Registry.Snapshot.part014`. -/
def edition112 : Edition :=
  (lookupInPart Registry.Snapshot.part014 "112").get (by decide +kernel)

/-- Frozen `Edition` record for Cap. 117 drawn directly from `Registry.Snapshot.part019`. -/
def edition117 : Edition :=
  (lookupInPart Registry.Snapshot.part019 "117").get (by decide +kernel)

/-- Frozen `Edition` record for Cap. 32 drawn directly from `Registry.Snapshot.part004`. -/
def edition32 : Edition :=
  (lookupInPart Registry.Snapshot.part004 "32").get (by decide +kernel)

/-- Frozen `Edition` record for Cap. 622 drawn directly from `Registry.Snapshot.part089`. -/
def edition622 : Edition :=
  (lookupInPart Registry.Snapshot.part089 "622").get (by decide +kernel)

/-- Frozen `Edition` record for Cap. 77 drawn directly from `Registry.Snapshot.part010`. -/
def edition77 : Edition :=
  (lookupInPart Registry.Snapshot.part010 "77").get (by decide +kernel)

/-- Frozen `Edition` record for Cap. 177 drawn directly from `Registry.Snapshot.part030`. -/
def edition177 : Edition :=
  (lookupInPart Registry.Snapshot.part030 "177").get (by decide +kernel)

/-- A `chapter_pair` single-exchange observation anchored to frozen
`HKLaw.Registry.Snapshot` editions and its `HKLaw.Links` candidate. -/
structure ChapterPairCase where
  sourceEdition : Edition
  temporalId : String
  enObservedEdition : Edition
  tcObservedEdition : Edition
  candidate : Links.Candidate
  corroboratingNode : String
  deriving Repr, DecidableEq

/-- Source chapter code derived from the anchored `Registry.Snapshot` edition. -/
def ChapterPairCase.sourceChapter (x : ChapterPairCase) : String :=
  x.sourceEdition.chapter

/-- English-observed target chapter code derived from `enObservedEdition`. -/
def ChapterPairCase.enObservedChapter (x : ChapterPairCase) : String :=
  x.enObservedEdition.chapter

/-- Traditional Chinese-observed target chapter code derived from `tcObservedEdition`. -/
def ChapterPairCase.tcObservedChapter (x : ChapterPairCase) : String :=
  x.tcObservedEdition.chapter

/-- Proposed target edition (the peer edition's chapter record). -/
def ChapterPairCase.proposedTargetEdition (x : ChapterPairCase) : Edition :=
  if x.candidate.observed.language = .en then x.tcObservedEdition
  else x.enObservedEdition

/-- Proposed target edition version date derived from `proposedTargetEdition`. -/
def ChapterPairCase.targetVersionDate (x : ChapterPairCase) : String :=
  x.proposedTargetEdition.versionDate

/-- Cap. 112 s. 14A(4): EN href points to `/hk/cap32`, ZH href to `/hk/cap622`. -/
def cap112_s14A_4 : ChapterPairCase :=
  ⟨edition112, "s14A_4", edition32, edition622, Links.revenue, "s357_3"⟩

/-- Cap. 117 s. 29B(11)(a): EN href points to `/hk/cap177`, ZH href to `/hk/cap77`. -/
def cap117_s29B_11_a : ChapterPairCase :=
  ⟨edition117, "s29B_11_a", edition177, edition77, Links.stamp, "s1"⟩

/-- Both `chapter_pair` single-exchange rows in `results/findings.tsv`. -/
def singleExchanges : List ChapterPairCase :=
  [cap112_s14A_4, cap117_s29B_11_a]

/-- The English href carried by a linked chapter-pair case. -/
def caseEnHref (x : ChapterPairCase) : String :=
  if x.candidate.observed.language = .en then x.candidate.observed.href
  else x.candidate.peer.href

/-- The Traditional Chinese href carried by a linked chapter-pair case. -/
def caseTcHref (x : ChapterPairCase) : String :=
  if x.candidate.observed.language = .tc then x.candidate.observed.href
  else x.candidate.peer.href

/-- Every recorded `chapter_pair` row aligns with its `HKLaw.Links` candidate,
validates `corroboratingNode` against HKLM `ADDRESS` syntax, pins the exact
`(chapter, temporalId, corroboratingNode)` rows, and matches the aggregate
`singleExchanges` count in `results/findings.json`. -/
theorem single_exchanges_match_findings_and_links :
    singleExchanges.length = snapshotAggregates.singleExchanges ∧
    (singleExchanges.map fun x => (x.sourceEdition.chapter, x.temporalId)).Nodup ∧
    (singleExchanges.map fun x =>
      (x.sourceEdition.chapter, x.temporalId, x.corroboratingNode)) =
      [("112", "s14A_4", "s357_3"), ("117", "s29B_11_a", "s1")] ∧
    (singleExchanges.all fun x =>
      decide (isValidChapterCode x.sourceEdition.chapter = true ∧
        isValidChapterCode x.enObservedEdition.chapter = true ∧
        isValidChapterCode x.tcObservedEdition.chapter = true ∧
        isValidAddress x.corroboratingNode = true ∧
        x.candidate.observed.anchor.chapter = x.sourceEdition.chapter ∧
        x.candidate.observed.anchor.temporalId = x.temporalId ∧
        x.candidate.observed.anchor = x.candidate.peer.anchor ∧
        x.candidate.observed.language ≠ x.candidate.peer.language ∧
        caseEnHref x = chapterHref x.enObservedEdition.chapter ∧
        caseTcHref x = chapterHref x.tcObservedEdition.chapter ∧
        x.candidate.proposed = chapterHref x.proposedTargetEdition.chapter ∧
        x.candidate.proposed = x.candidate.peer.href ∧
        x.candidate.observed.href ≠ x.candidate.proposed)) = true := by
  decide +kernel

/-- The source chapters Cap. 112 and Cap. 117 exist in `HKLaw.Registry.Snapshot`
with version dates matching the `HKLaw.Links` anchors. -/
theorem registry_source_editions_match :
    (∃ e, lookupInPart Registry.Snapshot.part014 "112" = some e ∧
      e ∈ Registry.Snapshot.catalogue ∧
      e.versionDate = "2026-11-13T00:00:00" ∧
      e.status = .inEffect ∧ e.statusCode = some 1 ∧
      e.latest = some true ∧ e.pencilMarked = some true) ∧
    (∃ e, lookupInPart Registry.Snapshot.part019 "117" = some e ∧
      e ∈ Registry.Snapshot.catalogue ∧
      e.versionDate = "2026-11-16T00:00:00" ∧
      e.status = .inEffect ∧ e.statusCode = some 1 ∧
      e.latest = some true ∧ e.pencilMarked = some false) := by
  constructor
  · have hl : lookupInPart Registry.Snapshot.part014 "112" = some edition112 :=
      (Option.some_get _).symm
    exact ⟨edition112, hl, mem_catalogue_of_lookup_in_part (by simp [Registry.Snapshot.parts]) hl,
      by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩
  · have hl : lookupInPart Registry.Snapshot.part019 "117" = some edition117 :=
      (Option.some_get _).symm
    exact ⟨edition117, hl, mem_catalogue_of_lookup_in_part (by simp [Registry.Snapshot.parts]) hl,
      by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩

/-- Status, cessation, and routing summary of the four target chapters
(`32`, `622`, `77`, `177`) directly from `HKLaw.Registry.Snapshot`. -/
theorem registry_target_statuses :
    (∃ e, lookupInPart Registry.Snapshot.part004 "32" = some e ∧
      e ∈ Registry.Snapshot.catalogue ∧
      e.status = .inEffect ∧ e.statusCode = some 1 ∧
      e.latestInactive = false ∧ e.route = .examineOrdinary) ∧
    (∃ e, lookupInPart Registry.Snapshot.part089 "622" = some e ∧
      e ∈ Registry.Snapshot.catalogue ∧
      e.versionDate = "2026-11-16T00:00:00" ∧
      e.status = .inEffect ∧ e.statusCode = some 1 ∧
      e.latestInactive = false ∧ e.route = .examineOrdinary) ∧
    (∃ e, lookupInPart Registry.Snapshot.part010 "77" = some e ∧
      e ∈ Registry.Snapshot.catalogue ∧
      e.versionDate = "1997-07-01T00:00:00" ∧
      e.status = .ceased ∧ e.statusCode = some 12 ∧
      e.latestInactive = true ∧ e.route = .checkSavings) ∧
    (∃ e, lookupInPart Registry.Snapshot.part030 "177" = some e ∧
      e ∈ Registry.Snapshot.catalogue ∧
      e.versionDate = "2018-04-26T00:00:00" ∧
      e.status = .inEffect ∧ e.statusCode = some 1 ∧
      e.latestInactive = false ∧ e.route = .examineOrdinary) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · have hl : lookupInPart Registry.Snapshot.part004 "32" = some edition32 :=
      (Option.some_get _).symm
    exact ⟨edition32, hl, mem_catalogue_of_lookup_in_part (by simp [Registry.Snapshot.parts]) hl,
      by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩
  · have hl : lookupInPart Registry.Snapshot.part089 "622" = some edition622 :=
      (Option.some_get _).symm
    exact ⟨edition622, hl, mem_catalogue_of_lookup_in_part (by simp [Registry.Snapshot.parts]) hl,
      by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩
  · have hl : lookupInPart Registry.Snapshot.part010 "77" = some edition77 :=
      (Option.some_get _).symm
    exact ⟨edition77, hl, mem_catalogue_of_lookup_in_part (by simp [Registry.Snapshot.parts]) hl,
      by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩
  · have hl : lookupInPart Registry.Snapshot.part030 "177" = some edition177 :=
      (Option.some_get _).symm
    exact ⟨edition177, hl, mem_catalogue_of_lookup_in_part (by simp [Registry.Snapshot.parts]) hl,
      by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩

/-- Every `ChapterPairCase` in `singleExchanges` has all three anchored editions
in `Registry.Snapshot.catalogue`, source anchor date parity, and proposed-target
`versionDate` parity matching `results/link-fixes.json`. -/
theorem single_exchanges_registry_anchored :
    (∀ x ∈ singleExchanges,
      x.sourceEdition ∈ Registry.Snapshot.catalogue ∧
      x.enObservedEdition ∈ Registry.Snapshot.catalogue ∧
      x.tcObservedEdition ∈ Registry.Snapshot.catalogue ∧
      x.candidate.observed.anchor.date ++ "T00:00:00" = x.sourceEdition.versionDate) ∧
    cap112_s14A_4.proposedTargetEdition = edition622 ∧
    cap112_s14A_4.targetVersionDate = "2026-11-16T00:00:00" ∧
    cap117_s29B_11_a.proposedTargetEdition = edition177 ∧
    cap117_s29B_11_a.targetVersionDate = "2018-04-26T00:00:00" := by
  have hm112 : edition112 ∈ Registry.Snapshot.catalogue :=
    mem_catalogue_of_lookup_in_part (by simp [Registry.Snapshot.parts]) (Option.some_get _).symm
  have hm117 : edition117 ∈ Registry.Snapshot.catalogue :=
    mem_catalogue_of_lookup_in_part (by simp [Registry.Snapshot.parts]) (Option.some_get _).symm
  have hm32 : edition32 ∈ Registry.Snapshot.catalogue :=
    mem_catalogue_of_lookup_in_part (by simp [Registry.Snapshot.parts]) (Option.some_get _).symm
  have hm622 : edition622 ∈ Registry.Snapshot.catalogue :=
    mem_catalogue_of_lookup_in_part (by simp [Registry.Snapshot.parts]) (Option.some_get _).symm
  have hm77 : edition77 ∈ Registry.Snapshot.catalogue :=
    mem_catalogue_of_lookup_in_part (by simp [Registry.Snapshot.parts]) (Option.some_get _).symm
  have hm177 : edition177 ∈ Registry.Snapshot.catalogue :=
    mem_catalogue_of_lookup_in_part (by simp [Registry.Snapshot.parts]) (Option.some_get _).symm
  refine ⟨?_, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩
  intro x hx
  simp only [singleExchanges, List.mem_cons, List.not_mem_nil, or_false] at hx
  rcases hx with rfl | rfl
  · exact ⟨hm112, hm32, hm622, by decide +kernel⟩
  · exact ⟨hm117, hm177, hm77, by decide +kernel⟩

/-- `Links.revenue` updates the English href (`32` -> `622`), whereas `Links.stamp`
updates the Traditional Chinese href (`77` -> `177`). -/
theorem opposite_language_directions :
    cap112_s14A_4.candidate.observed.language = .en ∧
    cap112_s14A_4.candidate.peer.language = .tc ∧
    cap117_s29B_11_a.candidate.observed.language = .tc ∧
    cap117_s29B_11_a.candidate.peer.language = .en ∧
    Links.trial Links.revenue Links.verifiedInputs
      Links.revenue.observed Links.revenue.peer =
      some { Links.revenue.observed with href := "/hk/cap622" } ∧
    Links.trial Links.stamp Links.verifiedInputs
      Links.stamp.observed Links.stamp.peer =
      some { Links.stamp.observed with href := "/hk/cap177" } := by
  decide

/-- Neither English nor Traditional Chinese can receive uniform repair priority
across the two `chapter_pair` single exchanges (consistent with Cap. 1 s. 10B). -/
theorem no_uniform_language_direction_for_chapter_pairs :
    (¬ ∃ lang : Links.Language, ∀ x ∈ singleExchanges, x.candidate.observed.language = lang) ∧
    (¬ ∃ lang : Links.Language, ∀ x ∈ singleExchanges, x.candidate.peer.language = lang) := by
  constructor
  · rintro ⟨lang, h⟩
    have h1 : Links.Language.en = lang := h cap112_s14A_4 (by simp [singleExchanges])
    have h2 : Links.Language.tc = lang := h cap117_s29B_11_a (by simp [singleExchanges])
    exact (by decide : Links.Language.en ≠ Links.Language.tc) (h1.trans h2.symm)
  · rintro ⟨lang, h⟩
    have h1 : Links.Language.tc = lang := h cap112_s14A_4 (by simp [singleExchanges])
    have h2 : Links.Language.en = lang := h cap117_s29B_11_a (by simp [singleExchanges])
    exact (by decide : Links.Language.tc ≠ Links.Language.en) (h1.trans h2.symm)

/-- Projected registry status signature for a pair of candidate target chapters. -/
def statusPair (left right : Edition) : (Category × Bool) × (Category × Bool) :=
  ((left.status, left.latestInactive), (right.status, right.latestInactive))

/-- In Cap. 112 s. 14A(4), both Cap. 32 and Cap. 622 are in effect with
`latestInactive = false`, so swapping the order leaves `statusPair` unchanged. -/
theorem cap112_targets_same_status_pair {e32 e622 : Edition}
    (h32 : lookupInPart Registry.Snapshot.part004 "32" = some e32)
    (h622 : lookupInPart Registry.Snapshot.part089 "622" = some e622) :
    statusPair e32 e622 = statusPair e622 e32 := by
  obtain ⟨r32, hr32, _, hs32, _, li32, _⟩ := registry_target_statuses.1
  obtain ⟨r622, hr622, _, _, hs622, _, li622, _⟩ := registry_target_statuses.2.1
  have he32 : e32 = r32 := Option.some.inj (h32.symm.trans hr32)
  have he622 : e622 = r622 := Option.some.inj (h622.symm.trans hr622)
  subst he32; subst he622
  simp [statusPair, hs32, hs622, li32, li622]

/-- A selector seeing only `(status, latestInactive)` for each target chapter
cannot distinguish `(Cap. 32, Cap. 622)` from `(Cap. 622, Cap. 32)`. -/
theorem no_status_only_selector_for_cap112 :
    ¬ ∃ choose : ((Category × Bool) × (Category × Bool)) → Bool,
      ∀ e32 e622 : Edition,
        lookupInPart Registry.Snapshot.part004 "32" = some e32 →
        lookupInPart Registry.Snapshot.part089 "622" = some e622 →
        choose (statusPair e32 e622) = false ∧
        choose (statusPair e622 e32) = true := by
  rintro ⟨choose, hchoose⟩
  obtain ⟨e32, h32, _⟩ := registry_target_statuses.1
  obtain ⟨e622, h622, _⟩ := registry_target_statuses.2.1
  obtain ⟨hf, ht⟩ := hchoose e32 e622 h32 h622
  rw [cap112_targets_same_status_pair h32 h622] at hf
  exact Bool.false_ne_true (hf.symm.trans ht)

/-- Identifier for the two frozen `chapter_pair` single-exchange cases in
`singleExchanges`. -/
inductive FrozenCaseId where
  | revenue112
  | stamp117
  deriving Repr, DecidableEq

/-- Resolve a `FrozenCaseId` to its exact `Registry.Snapshot`-anchored record. -/
def FrozenCaseId.toCase : FrozenCaseId → ChapterPairCase
  | .revenue112 => cap112_s14A_4
  | .stamp117 => cap117_s29B_11_a

theorem frozen_case_id_mem (id : FrozenCaseId) : id.toCase ∈ singleExchanges := by
  cases id <;> simp [FrozenCaseId.toCase, singleExchanges]

/-- Rejection reason for the fail-closed chapter-pair conditional-trial screen. -/
inductive Rejection where
  | invalidChapterCode
  | unrecognizedFrozenCase
  | sourceMismatch
  | languageMismatch
  | targetMismatch
  | trialFailed
  deriving Repr, DecidableEq

/-- Outcome of the fail-closed chapter-pair substitution screen.
Because XML occurrence counts and edition/target confirmations in `Links.Checks`
are external verification inputs supplied by the caller rather than checked
against raw XML inside Lean, a passing result is described explicitly as a
`.conditionalTrial` conditioned on those caller-supplied checks. -/
inductive ScreenOutcome where
  | conditionalTrial (updated : Links.Link)
  | rejected (reason : Rejection)
  deriving Repr, DecidableEq

/-- Fail-closed conditional-trial screen for chapter-pair href substitutions.
Requires valid chapter codes, exact membership of `x` in the frozen
`singleExchanges` ledger (verifying the exact frozen `sourceEdition`,
`enObservedEdition`, `tcObservedEdition`, `temporalId`, `corroboratingNode`,
and `HKLaw.Links` candidate anchor and version date), matching
`(source, target, lang)`, and a passing `HKLaw.Links.trial` under
caller-supplied `checks? : Option Links.Checks`. Because `checks?` is supplied
externally by the caller, a passing outcome returns `.conditionalTrial updated`
rather than an unconditional approval. -/
def screenChapterSubstitution (x : ChapterPairCase)
    (sourceChapter targetChapter : String) (lang : Links.Language)
    (checks? : Option Links.Checks) (source parallel : Links.Link) : ScreenOutcome :=
  if !isValidChapterCode sourceChapter || !isValidChapterCode targetChapter then
    .rejected .invalidChapterCode
  else if !decide (x ∈ singleExchanges) then
    .rejected .unrecognizedFrozenCase
  else if sourceChapter ≠ x.sourceEdition.chapter then .rejected .sourceMismatch
  else if lang ≠ x.candidate.observed.language then .rejected .languageMismatch
  else if chapterHref targetChapter ≠ x.candidate.proposed then .rejected .targetMismatch
  else if !(x.candidate.observed.anchor.chapter == sourceChapter &&
            x.candidate.observed.anchor.temporalId == x.temporalId &&
            x.candidate.observed.anchor.date ++ "T00:00:00" == x.sourceEdition.versionDate &&
            caseEnHref x == chapterHref x.enObservedEdition.chapter &&
            caseTcHref x == chapterHref x.tcObservedEdition.chapter) then
    .rejected .trialFailed
  else match checks? with
    | none => .rejected .trialFailed
    | some checks =>
      match Links.trial x.candidate checks source parallel with
      | none => .rejected .trialFailed
      | some updated => .conditionalTrial updated

/-- Run `screenChapterSubstitution` directly by `FrozenCaseId`. -/
def screenFrozenCase (id : FrozenCaseId)
    (sourceChapter targetChapter : String) (lang : Links.Language)
    (checks? : Option Links.Checks) (source parallel : Links.Link) : ScreenOutcome :=
  screenChapterSubstitution id.toCase sourceChapter targetChapter lang checks? source parallel

/-- Soundness of a conditional trial: chapter codes are valid, `x` is one of the
exact frozen cases in `singleExchanges` (fixing editions, anchor, and
`corroboratingNode`), the request matches `(source, target, lang)`, the anchor
date matches `x.sourceEdition.versionDate`, caller-supplied `checks? = some checks`
passes `Links.trial`, and only `href` changes to `chapterHref targetChapter`. -/
theorem screen_conditional_trial_sound {x : ChapterPairCase}
    {sourceChapter targetChapter : String} {lang : Links.Language}
    {checks? : Option Links.Checks} {source parallel updated : Links.Link}
    (h : screenChapterSubstitution x sourceChapter targetChapter lang checks? source parallel =
           .conditionalTrial updated) :
    isValidChapterCode sourceChapter = true ∧
    isValidChapterCode targetChapter = true ∧
    x ∈ singleExchanges ∧
    sourceChapter = x.sourceEdition.chapter ∧
    lang = x.candidate.observed.language ∧
    chapterHref targetChapter = x.candidate.proposed ∧
    x.candidate.observed.anchor.chapter = sourceChapter ∧
    x.candidate.observed.anchor.temporalId = x.temporalId ∧
    x.candidate.observed.anchor.date ++ "T00:00:00" = x.sourceEdition.versionDate ∧
    caseEnHref x = chapterHref x.enObservedEdition.chapter ∧
    caseTcHref x = chapterHref x.tcObservedEdition.chapter ∧
    (∃ checks, checks? = some checks ∧
      Links.trial x.candidate checks source parallel = some updated) ∧
    updated.anchor = source.anchor ∧
    updated.anchor.chapter = sourceChapter ∧
    updated.language = source.language ∧
    updated.label = source.label ∧
    updated.href = parallel.href ∧
    updated.href = chapterHref targetChapter ∧
    updated.href ≠ source.href := by
  unfold screenChapterSubstitution at h
  split at h
  · contradiction
  · rename_i hcode
    simp only [Bool.or_eq_true, Bool.not_eq_true', not_or, Bool.not_eq_false] at hcode
    obtain ⟨hsrcValid, htgtValid⟩ := hcode
    split at h
    · contradiction
    · rename_i hmemRaw
      have hmem : x ∈ singleExchanges := by
        simpa using hmemRaw
      split at h
      · contradiction
      · rename_i hsrc
        split at h
        · contradiction
        · rename_i hlang
          split at h
          · contradiction
          · rename_i htgt
            split at h
            · contradiction
            · rename_i hinv
              simp only [Bool.not_eq_true', Bool.not_eq_false, Bool.and_eq_true,
                beq_iff_eq] at hinv
              obtain ⟨⟨⟨⟨hancCap, hancTid⟩, hancDate⟩, henHref⟩, htcHref⟩ := hinv
              cases checks? with
              | none => contradiction
              | some checks =>
                cases ht : Links.trial x.candidate checks source parallel with
                | none => simp [ht] at h
                | some u =>
                  have hu : u = updated := by
                    simp [ht] at h
                    exact h
                  subst hu
                  have hd := Links.only_destination ht
                  have hobs : source = x.candidate.observed := by
                    unfold Links.trial at ht
                    split at ht
                    · rename_i ok
                      exact ok.2.2.2.2.1
                    · contradiction
                  have hsrcEq : sourceChapter = x.sourceEdition.chapter := Decidable.not_not.mp hsrc
                  have hlangEq : lang = x.candidate.observed.language := Decidable.not_not.mp hlang
                  have htgtEq : chapterHref targetChapter = x.candidate.proposed :=
                    Decidable.not_not.mp htgt
                  have hparHref : parallel.href = x.candidate.proposed := by
                    unfold Links.trial at ht
                    split at ht
                    · rename_i ok
                      exact ok.2.2.2.2.2.2.2.2.2
                    · contradiction
                  have hupdCap : u.anchor.chapter = sourceChapter := by
                    rw [hd.1, hobs, hancCap]
                  have hupdHref : u.href = chapterHref targetChapter := by
                    rw [hd.2.2.2.1, hparHref, htgtEq]
                  exact ⟨hsrcValid, htgtValid, hmem, hsrcEq, hlangEq, htgtEq,
                    hancCap, hancTid, hancDate, henHref, htcHref,
                    ⟨checks, rfl, ht⟩,
                    hd.1, hupdCap, hd.2.1, hd.2.2.1, hd.2.2.2.1, hupdHref, hd.2.2.2.2⟩

/-- Invalid source or target chapter code is always rejected. -/
theorem screen_rejects_invalid_chapter_code (x : ChapterPairCase)
    {sourceChapter targetChapter : String} (lang : Links.Language)
    (checks? : Option Links.Checks) (source parallel : Links.Link)
    (h : isValidChapterCode sourceChapter = false ∨ isValidChapterCode targetChapter = false) :
    screenChapterSubstitution x sourceChapter targetChapter lang checks? source parallel =
      .rejected .invalidChapterCode := by
  unfold screenChapterSubstitution
  rcases h with hs | ht
  · simp [hs]
  · simp [ht]

/-- Any modified or non-frozen `ChapterPairCase` (including an altered
`corroboratingNode`, `Edition`, or `Anchor`) is rejected with
`.unrecognizedFrozenCase` when chapter codes are valid. -/
theorem screen_rejects_unrecognized_frozen_case (x : ChapterPairCase)
    {sourceChapter targetChapter : String} (lang : Links.Language)
    (checks? : Option Links.Checks) (source parallel : Links.Link)
    (hsrcValid : isValidChapterCode sourceChapter = true)
    (htgtValid : isValidChapterCode targetChapter = true)
    (hNotFrozen : x ∉ singleExchanges) :
    screenChapterSubstitution x sourceChapter targetChapter lang checks? source parallel =
      .rejected .unrecognizedFrozenCase := by
  simp [screenChapterSubstitution, hsrcValid, htgtValid, hNotFrozen]

/-- Wrong source chapter on a frozen case (when chapter codes are valid) is always rejected. -/
theorem screen_rejects_wrong_source (x : ChapterPairCase)
    {sourceChapter targetChapter : String} (lang : Links.Language)
    (checks? : Option Links.Checks) (source parallel : Links.Link)
    (hx : x ∈ singleExchanges)
    (hsrcValid : isValidChapterCode sourceChapter = true)
    (htgtValid : isValidChapterCode targetChapter = true)
    (h : sourceChapter ≠ x.sourceEdition.chapter) :
    screenChapterSubstitution x sourceChapter targetChapter lang checks? source parallel =
      .rejected .sourceMismatch := by
  simp [screenChapterSubstitution, hx, hsrcValid, htgtValid, h]

/-- Wrong language side on a frozen case (when chapter codes are valid) is always rejected. -/
theorem screen_rejects_wrong_language (x : ChapterPairCase)
    (targetChapter : String) {lang : Links.Language}
    (checks? : Option Links.Checks) (source parallel : Links.Link)
    (hx : x ∈ singleExchanges)
    (hsrcValid : isValidChapterCode x.sourceEdition.chapter = true)
    (htgtValid : isValidChapterCode targetChapter = true)
    (h : lang ≠ x.candidate.observed.language) :
    screenChapterSubstitution x x.sourceEdition.chapter targetChapter lang checks? source parallel =
      .rejected .languageMismatch := by
  simp [screenChapterSubstitution, hx, hsrcValid, htgtValid, h]

/-- Wrong proposed target chapter on a frozen case (when chapter codes are valid) is always rejected. -/
theorem screen_rejects_wrong_target (x : ChapterPairCase)
    {targetChapter : String}
    (checks? : Option Links.Checks) (source parallel : Links.Link)
    (hx : x ∈ singleExchanges)
    (hsrcValid : isValidChapterCode x.sourceEdition.chapter = true)
    (htgtValid : isValidChapterCode targetChapter = true)
    (h : chapterHref targetChapter ≠ x.candidate.proposed) :
    screenChapterSubstitution x x.sourceEdition.chapter targetChapter x.candidate.observed.language
      checks? source parallel = .rejected .targetMismatch := by
  simp [screenChapterSubstitution, hx, hsrcValid, htgtValid, h]

/-- Missing checks (`none`), unverified caller-supplied edition/target flags, or
non-unique occurrence counts fail closed with `.trialFailed` when chapter codes,
frozen case identity, and `(source, target, lang)` match. -/
theorem screen_rejects_unverified_repair (x : ChapterPairCase)
    {targetChapter : String} (checks? : Option Links.Checks) (source parallel : Links.Link)
    (hx : x ∈ singleExchanges)
    (hsrcValid : isValidChapterCode x.sourceEdition.chapter = true)
    (htgtValid : isValidChapterCode targetChapter = true)
    (htgt : chapterHref targetChapter = x.candidate.proposed)
    (h : checks? = none ∨ ∃ c, checks? = some c ∧
      (c.editionsVerified = false ∨ c.targetConfirmedInBoth = false ∨
        c.sourceCount ≠ 1 ∨ c.peerCount ≠ 1)) :
    screenChapterSubstitution x x.sourceEdition.chapter targetChapter x.candidate.observed.language
      checks? source parallel = .rejected .trialFailed := by
  unfold screenChapterSubstitution
  simp only [hx, decide_true, hsrcValid, htgtValid, htgt, Bool.not_true, Bool.or_self,
    Bool.false_eq_true, ↓reduceIte, ne_eq, not_true_eq_false]
  split
  · rfl
  · rcases h with rfl | ⟨c, rfl, hc⟩
    · rfl
    · rcases hc with hEd | hTgt | hSrc | hPeer
      · simp [Links.trial, hEd]
      · simp [Links.trial, hTgt]
      · simp [Links.trial, hSrc]
      · simp [Links.trial, hPeer]

/-- Missing checks (`none`), unverified caller-supplied edition/target flags, or
non-unique occurrence counts never yield a `.conditionalTrial` outcome. -/
theorem screen_never_yields_conditional_trial_unverified (x : ChapterPairCase)
    (sourceChapter targetChapter : String) (lang : Links.Language)
    (checks? : Option Links.Checks) (source parallel updated : Links.Link)
    (h : checks? = none ∨ ∃ c, checks? = some c ∧
      (c.editionsVerified = false ∨ c.targetConfirmedInBoth = false ∨
        c.sourceCount ≠ 1 ∨ c.peerCount ≠ 1)) :
    screenChapterSubstitution x sourceChapter targetChapter lang checks? source parallel ≠
      .conditionalTrial updated := by
  intro hap
  obtain ⟨_, _, _, _, _, _, _, _, _, _, _, ⟨checks, hchk, ht⟩, _⟩ :=
    screen_conditional_trial_sound hap
  rcases h with rfl | ⟨c, rfl, hc⟩
  · contradiction
  · have hce : c = checks := Option.some.inj hchk
    subst hce
    rcases hc with hEd | hTgt | hSrc | hPeer
    · simp [Links.trial, hEd] at ht
    · simp [Links.trial, hTgt] at ht
    · simp [Links.trial, hSrc] at ht
    · simp [Links.trial, hPeer] at ht

/-- A conditional trial result cannot be applied a second time to its own output. -/
theorem screen_no_repeat {x : ChapterPairCase}
    {sourceChapter targetChapter : String} {lang : Links.Language}
    {checks? : Option Links.Checks} {source parallel updated : Links.Link}
    (h : screenChapterSubstitution x sourceChapter targetChapter lang checks? source parallel =
           .conditionalTrial updated) :
    screenChapterSubstitution x sourceChapter targetChapter lang checks? updated parallel =
      .rejected .trialFailed := by
  obtain ⟨hsrcValid, htgtValid, hmem, hsrc, hlang, htgt, hancCap, hancTid, hancDate,
    henHref, htcHref, ⟨checks, hchk, ht⟩, _⟩ := screen_conditional_trial_sound h
  have hnr := Links.no_repeat ht
  have hsrcEdValid : isValidChapterCode x.sourceEdition.chapter = true := hsrc ▸ hsrcValid
  unfold screenChapterSubstitution
  simp [hmem, hsrc, hsrcEdValid, htgtValid, hlang, htgt, hancCap, hancTid, hancDate,
    henHref, htcHref, hchk, hnr]

/-- Positive conditional-trial witnesses and negative tampered-case checks
(changed `corroboratingNode`, changed `sourceEdition`, and changed `Anchor`). -/
theorem screen_positive_witnesses :
    screenChapterSubstitution cap112_s14A_4 "112" "622" .en
      (some Links.verifiedInputs) Links.revenue.observed Links.revenue.peer =
      .conditionalTrial { Links.revenue.observed with href := "/hk/cap622" } ∧
    screenFrozenCase .revenue112 "112" "622" .en
      (some Links.verifiedInputs) Links.revenue.observed Links.revenue.peer =
      .conditionalTrial { Links.revenue.observed with href := "/hk/cap622" } ∧
    screenChapterSubstitution cap117_s29B_11_a "117" "177" .tc
      (some Links.verifiedInputs) Links.stamp.observed Links.stamp.peer =
      .conditionalTrial { Links.stamp.observed with href := "/hk/cap177" } ∧
    screenFrozenCase .stamp117 "117" "177" .tc
      (some Links.verifiedInputs) Links.stamp.observed Links.stamp.peer =
      .conditionalTrial { Links.stamp.observed with href := "/hk/cap177" } ∧
    screenChapterSubstitution { cap112_s14A_4 with corroboratingNode := "s999" } "112" "622" .en
      (some Links.verifiedInputs) Links.revenue.observed Links.revenue.peer =
      .rejected .unrecognizedFrozenCase ∧
    screenChapterSubstitution { cap117_s29B_11_a with corroboratingNode := "s357_3" } "117" "177" .tc
      (some Links.verifiedInputs) Links.stamp.observed Links.stamp.peer =
      .rejected .unrecognizedFrozenCase ∧
    screenChapterSubstitution
      { cap112_s14A_4 with sourceEdition := { edition112 with versionDate := "2020-01-01T00:00:00" } }
      "112" "622" .en (some Links.verifiedInputs) Links.revenue.observed Links.revenue.peer =
      .rejected .unrecognizedFrozenCase := by
  decide +kernel

end HKLaw.ChapterPairExchanges
