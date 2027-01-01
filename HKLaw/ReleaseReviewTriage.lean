import HKLaw.EditionData
import HKLaw.Links
import HKLaw.RegistryData
import HKLaw.Timeline

/-!
# Release-review triage partition

Source: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK.
The Government of the Hong Kong Special Administrative Region and relevant
organisations retain intellectual property rights in the data.
Release: `a06088fd2679d2bf48262ac6`.

See `results/release-review.tsv`, `results/release.json`, `docs/LINKS.md`,
and `docs/INACTIVE.md`. This module anchors the six-code triage partition
(`719` rows), the asymmetric `inactive_target` split (`252` paired entries
plus one `zh-Hant`-only and one `en`-only entry), the sole `chapter_unlisted`
entry (`Cap. 594B` `zh-Hant` -> `594D`), the eight `suspended_target` pairs
(target status code `5`), and the five `future_target` pairs (target status
code `6`) directly to `HKLaw.Registry.Snapshot` and `HKLaw.Current.Snapshot`.
It bridges verified href repairs to `HKLaw.Links.trial` and adds date-guarded
Concession-Period boundaries for Cap. 372 s. 40(1)-(3) without stating any
legal conclusion about individual cases.
-/

namespace HKLaw.ReleaseReviewTriage

open HKLaw.Current

/-- The six triage codes emitted in `results/release-review.tsv`. -/
inductive TriageCode where
  | inactiveTarget
  | filenameWithoutStamp
  | differentStructure
  | suspendedTarget
  | futureTarget
  | chapterUnlisted
  deriving Repr, DecidableEq, BEq

/-- The six remediation actions matching `FIX` in `scripts/current.py`. -/
inductive TriageAction where
  | checkInactiveTarget
  | useSuppliedVersionDate
  | alignMainBody
  | checkSuspension
  | checkCommencement
  | manualHistoricCheck
  deriving Repr, DecidableEq, BEq

/-- One-to-one mapping from `TriageCode` to `TriageAction`. -/
def actionFor : TriageCode → TriageAction
  | .inactiveTarget => .checkInactiveTarget
  | .filenameWithoutStamp => .useSuppliedVersionDate
  | .differentStructure => .alignMainBody
  | .suspendedTarget => .checkSuspension
  | .futureTarget => .checkCommencement
  | .chapterUnlisted => .manualHistoricCheck

/-- Exact `FIX` guidance text emitted by `scripts/current.py`. -/
def actionText : TriageAction → String
  | .checkInactiveTarget =>
      "Check source status, citation date and transitional provisions. " ++
      "The latest record describes cessation. A historic citation may be intentional."
  | .useSuppliedVersionDate =>
      "Use the supplied version date. The filename has a placeholder."
  | .alignMainBody =>
      "Align versions and compare main-body nodes against both verified PDFs. " ++
      "Inspect tables, inserted and repealed provisions."
  | .checkSuspension =>
      "Check the suspension, its effective period and any substitute instrument. " ++
      "The broad category alone does not determine operation."
  | .checkCommencement =>
      "Check commencement notices and any provisions contingent on future operation."
  | .manualHistoricCheck =>
      "Check historic chapter numbers, repeals, re-enactments and savings. " ++
      "Do not silently redirect a chapter."

/-- Inverse mapping proving `actionFor` is a bijection on the six triage codes. -/
def codeForAction : TriageAction → TriageCode
  | .checkInactiveTarget => .inactiveTarget
  | .useSuppliedVersionDate => .filenameWithoutStamp
  | .alignMainBody => .differentStructure
  | .checkSuspension => .suspendedTarget
  | .checkCommencement => .futureTarget
  | .manualHistoricCheck => .chapterUnlisted

/-- Language column values in `results/release-review.tsv`
    (`""` represents a bilingual structural pair). -/
inductive EntryLanguage where
  | en
  | zhHant
  | bilingual
  deriving Repr, DecidableEq, BEq

/-- Row count broken down by triage code and language. -/
structure TriageRow where
  code : TriageCode
  count : Nat
  enCount : Nat
  zhHantCount : Nat
  bilingualCount : Nat
  deriving Repr, DecidableEq

/-- Exact six-code triage partition from `results/release-review.tsv`. -/
def triageCounts : List TriageRow := [
  ⟨.inactiveTarget, 506, 253, 253, 0⟩,
  ⟨.filenameWithoutStamp, 134, 67, 67, 0⟩,
  ⟨.differentStructure, 52, 0, 0, 52⟩,
  ⟨.suspendedTarget, 16, 8, 8, 0⟩,
  ⟨.futureTarget, 10, 5, 5, 0⟩,
  ⟨.chapterUnlisted, 1, 0, 1, 0⟩]

/-- Row count for one value of the `language` column. -/
structure LanguageRow where
  language : EntryLanguage
  count : Nat
  deriving Repr, DecidableEq

/-- Exact language partition from `results/release-review.tsv`. -/
def languageCounts : List LanguageRow := [
  ⟨.zhHant, 334⟩,
  ⟨.en, 333⟩,
  ⟨.bilingual, 52⟩]

/-- Total rows recorded in `results/release-review.tsv`. -/
def totalRows : Nat := 719

/-- Asymmetric breakdown of the `506` `inactive_target` rows:
    `252` paired `(source, target)` entries (not `253` bilingual pairs),
    plus one `zh-Hant`-only entry (`117 -> 77`) and one `en`-only entry
    (`448C -> 369AC`). -/
structure InactiveSplit where
  pairedEntries : Nat
  zhHantOnlyChapter : String
  zhHantOnlyTarget : String
  zhHantOnlyStatusCode : Nat
  enOnlyChapter : String
  enOnlyTarget : String
  enOnlyStatusCode : Nat
  deriving Repr, DecidableEq

def inactiveTargetSplit : InactiveSplit :=
  ⟨252, "117", "77", 12, "448C", "369AC", 17⟩

/-- Bundled external verification inputs passed to `HKLaw.Links.trial`. -/
structure VerifiedRepair where
  candidate : Links.Candidate
  checks : Links.Checks
  source : Links.Link
  parallel : Links.Link
  deriving Repr, DecidableEq

/-- Routing decision for a release-review entry.
    `verifiedHrefRepair` retains the full `Links.Link` returned by
    `HKLaw.Links.trial` (including `anchor.date` edition, `anchor.temporalId`
    and `anchor.container` occurrence, `language`, `label`, and repaired `href`)
    because a grouped `(source, target, lang)` row in `release-review.tsv` can
    cover more than one reference. -/
inductive RedirectDecision where
  | verifiedHrefRepair (repaired : Links.Link)
  | manualHistoricCheck (source target : String)
  | checkInactiveTarget (source target : String)
  | useSuppliedVersionDate
  | alignMainBody
  | checkSuspension (source target : String)
  | checkCommencement (source target : String)
  deriving Repr, DecidableEq

/-- True when a release-review row language matches a `Links.Language`.
    `.bilingual` rows never represent a single-language XML href repair. -/
def languageMatches (lang : EntryLanguage) (linkLang : Links.Language) : Bool :=
  match lang, linkLang with
  | .en, .en => true
  | .zhHant, .tc => true
  | _, _ => false

/-- Characters that terminate a chapter token in an e-Legislation `/hk/...` href. -/
def targetDelimiters : List Char := ['/', '!', '?', '#', '@']

/-- True when `href` starts with `pfx` (list-based for kernel decidability). -/
def hasStringPrefix (href pfx : String) : Bool :=
  pfx.toList.isPrefixOf href.toList

/-- Expected `/hk/` href base for a chapter code (`A...` uses `/hk/A...`,
    numbered chapters use `/hk/cap...`). -/
def targetHrefBase (target : String) : String :=
  if hasStringPrefix target "A" then "/hk/" ++ target else "/hk/cap" ++ target

/-- True when `href` targets `target` with a chapter boundary delimiter so a
    prefix like `"7"` cannot match `"/hk/cap77"`. -/
def hrefMatchesTarget (href target : String) : Bool :=
  if target.isEmpty then false
  else
    let base := targetHrefBase target
    if href == base then true
    else targetDelimiters.any (fun d => (base.toList ++ [d]).isPrefixOf href.toList)

/-- Route one release-review row using all six triage actions, allowing a
    href repair solely for `chapterUnlisted` or `inactiveTarget` entries whose
    repair matches `(source, target, lang)` and passes `HKLaw.Links.trial`,
    retaining the full verified `Links.Link` (edition and occurrence anchor). -/
def routeForRedirect (source target : String) (lang : EntryLanguage) (code : TriageCode)
    (repair : Option VerifiedRepair := none) : RedirectDecision :=
  let trialLink : Option Links.Link :=
    match repair with
    | none => none
    | some r =>
        if r.source.anchor.chapter == source &&
            languageMatches lang r.source.language &&
            hrefMatchesTarget r.source.href target then
          Links.trial r.candidate r.checks r.source r.parallel
        else none
  match code with
  | .chapterUnlisted =>
      match trialLink with
      | some out => .verifiedHrefRepair out
      | none => .manualHistoricCheck source target
  | .inactiveTarget =>
      match trialLink with
      | some out => .verifiedHrefRepair out
      | none => .checkInactiveTarget source target
  | .filenameWithoutStamp => .useSuppliedVersionDate
  | .differentStructure => .alignMainBody
  | .suspendedTarget => .checkSuspension source target
  | .futureTarget => .checkCommencement source target

/-- Disposition distinguishing a verified href typo from an intentional
    historical citation within `.inactiveTarget`. -/
inductive InactiveDisposition where
  | hrefRepair
  | historicCitationReview
  deriving Repr, DecidableEq, BEq

/-- An `inactive_target` row observed in `results/release-review.tsv`. -/
structure InactiveWitness where
  chapter : String
  language : EntryLanguage
  target : String
  targetStatusCode : Nat
  disposition : InactiveDisposition
  deriving Repr, DecidableEq

def cap117To77 : InactiveWitness :=
  ⟨"117", .zhHant, "77", 12, .hrefRepair⟩

def cap448CTo369AC : InactiveWitness :=
  ⟨"448C", .en, "369AC", 17, .historicCitationReview⟩

def cap556To270A : InactiveWitness :=
  ⟨"556", .en, "270A", 29, .historicCitationReview⟩

def cap237To237B : InactiveWitness :=
  ⟨"237", .en, "237B", 19, .historicCitationReview⟩

/-- Exact witness metadata for the sole `chapter_unlisted` entry in
    `results/release-review.tsv` (compare `docs/LINKS.md`, item 3). -/
structure ReviewWitness where
  chapter : String
  language : EntryLanguage
  sourceVersion : String
  sourceStatus : Category
  code : TriageCode
  target : String
  count : Nat
  targetVersion : Option String
  targetStatusCode : Option Nat
  deriving Repr, DecidableEq

def cap594BUnlisted : ReviewWitness :=
  ⟨"594B", .zhHant, "2021-07-02T00:00:00", .inEffect,
    .chapterUnlisted, "594D", 1, none, none⟩

/-- Look up an edition record by chapter code within a list of editions. -/
def lookupEdition (rows : List Edition) (chapter : String) : Option Edition :=
  rows.find? (fun e => e.chapter == chapter)

/-- One bilingual `(en, zh-Hant)` pair of `suspended_target` rows (code `5`). -/
structure SuspendedPair where
  sourceChapter : String
  targetChapter : String
  count : Nat
  targetVersion : String
  targetStatusCode : Nat
  deriving Repr, DecidableEq

/-- True when a suspended-target pair is a self-reference inside a suspended
    code-`5` instrument rather than a reference from an active code-`1` text. -/
def SuspendedPair.isSelfRef (p : SuspendedPair) : Bool :=
  p.sourceChapter == p.targetChapter

/-- All eight bilingual `suspended_target` pairs (`16` rows) from
    `results/release-review.tsv`. -/
def suspendedPairs : List SuspendedPair := [
  ⟨"1C", "372A", 1, "2023-03-02T00:00:00", 5⟩,
  ⟨"372", "372D", 1, "2023-03-02T00:00:00", 5⟩,
  ⟨"372A", "372A", 1, "2023-03-02T00:00:00", 5⟩,
  ⟨"372B", "372B", 2, "2025-08-24T00:00:00", 5⟩,
  ⟨"372D", "372D", 1, "2023-03-02T00:00:00", 5⟩,
  ⟨"372E", "372E", 1, "2023-02-16T00:00:00", 5⟩,
  ⟨"372I", "372B", 1, "2025-08-24T00:00:00", 5⟩,
  ⟨"374G", "372A", 1, "2023-03-02T00:00:00", 5⟩]

/-- Resolve a chapter occurring in the suspended-target pairs directly against
    the frozen `Registry.Snapshot` parts (`part001` and `part058`). -/
def lookupSuspendedSnapshot (chapter : String) : Option Edition :=
  lookupEdition Registry.Snapshot.part001.rows chapter <|>
  lookupEdition Registry.Snapshot.part058.rows chapter

/-- One bilingual `(en, zh-Hant)` pair of `future_target` rows (code `6`). -/
structure FuturePair where
  sourceChapter : String
  targetChapter : String
  enOccurrences : Nat
  zhHantOccurrences : Nat
  targetVersion : String
  targetStatusCode : Nat
  deriving Repr, DecidableEq

/-- All five bilingual `future_target` pairs (`10` rows) from
    `results/release-review.tsv`. -/
def futurePairs : List FuturePair := [
  ⟨"585", "585", 223, 227, "2004-07-23T00:00:00", 6⟩,
  ⟨"648", "585", 11, 11, "2004-07-23T00:00:00", 6⟩,
  ⟨"658", "585", 7, 7, "2004-07-23T00:00:00", 6⟩,
  ⟨"660", "585", 1, 1, "2004-07-23T00:00:00", 6⟩,
  ⟨"A303", "585", 2, 2, "2004-07-23T00:00:00", 6⟩]

/-- Resolve a chapter occurring in the future-target pairs directly against
    the frozen `Registry.Snapshot` parts (`part086`, `part091`, `part092`, `part099`). -/
def lookupFutureSnapshot (chapter : String) : Option Edition :=
  lookupEdition Registry.Snapshot.part086.rows chapter <|>
  lookupEdition Registry.Snapshot.part091.rows chapter <|>
  lookupEdition Registry.Snapshot.part092.rows chapter <|>
  lookupEdition Registry.Snapshot.part099.rows chapter

/-- Count adjacent English/Traditional Chinese `mainBody` mismatches across
    a flattened list of `Current.Document` rows. -/
def countMainBodyMismatches : List Document → Nat
  | en :: tc :: rest =>
      let mismatch :=
        if en.edition.chapter == tc.edition.chapter &&
            en.language == .english && tc.language == .traditionalChinese &&
            en.mainBody != tc.mainBody
        then 1 else 0
      mismatch + countMainBodyMismatches rest
  | _ => 0

/-- Check that every adjacent pair in a flattened document list is an aligned
    English followed by Traditional Chinese edition of the same chapter. -/
def allAdjacentBilingual : List Document → Bool
  | [] => true
  | en :: tc :: rest =>
      en.edition.chapter == tc.edition.chapter &&
      en.language == .english && tc.language == .traditionalChinese &&
      allAdjacentBilingual rest
  | [_] => false

/-! ## Cap. 372 s. 40(1)-(3) Concession-Period suspension screen -/

/-- Valid civil date within the 7 December 2026 extract ceiling. -/
def inSnapshot (day : Nat) : Bool :=
  Timeline.validDay day && decide (day ≤ 20261207)

/-- Applicable limb of Cap. 372 s. 40(1). Only `s40_1_a` is affected by the
    franchise-suspension exception in s. 40(2); s. 40(3) savings apply across
    all three limbs relative to the date of the relevant suspension
    (`https://www.elegislation.gov.hk/hk/cap372/s40`). -/
inductive Section40Limb where
  | s40_1_a
  | s40_1_b
  | s40_1_c
  deriving Repr, DecidableEq

/-- External factual context for screening Cap. 372 s. 40(1)-(3) around the
    rail merger date (`2007-12-02`) and any subsequent `s. 40(1)(a)`
    re-suspension following a `s. 40(2)` franchise-suspension period. -/
structure ConcessionContext where
  /-- Applicable limb of s. 40(1). -/
  limb : Section40Limb
  /-- Whether the Concession Period is active on the queried date. -/
  concessionActive : Bool
  /-- Whether the temporary franchise-suspension exception in s. 40(2)
      (Cap. 556) disapplies suspension on the queried date (`s40_1_a` only). -/
  franchiseSuspended : Bool
  /-- Effective civil date (`YYYYMMDD`) of the relevant suspension under s. 40:
      `20071202` for the initial rail-merger suspension, or a later
      re-suspension date (`20071202 ≤ relevantSuspensionDay ≤ day`) for a
      `s40_1_a` provision after a temporary `s. 40(2)` disapplication ended.
      For `s40_1_b` and `s40_1_c`, `s. 40(2)` never disapplies suspension, so
      the relevant suspension date during an active Concession Period is
      `20071202`. -/
  relevantSuspensionDay : Nat := 20071202
  /-- Optional civil date (`YYYYMMDD`) on which the right, obligation,
      liability, or pending matter accrued for s. 40(3) / Cap. 1 s. 23 saving:
      preserved iff `accruedDay < relevantSuspensionDay`. -/
  savingAccrualDay : Option Nat := none
  deriving Repr, DecidableEq, BEq

/-- True when `relevantSuspensionDay` and `savingAccrualDay` (if present) are
    valid civil dates consistent with the limb and query `day`. -/
def validSuspensionDates (day : Nat) (ctx : ConcessionContext) : Bool :=
  let suspOk :=
    Timeline.validDay ctx.relevantSuspensionDay &&
    decide (20071202 ≤ ctx.relevantSuspensionDay ∧ ctx.relevantSuspensionDay ≤ day) &&
    (ctx.limb == .s40_1_a || decide (ctx.relevantSuspensionDay = 20071202))
  let accrualOk :=
    match ctx.savingAccrualDay with
    | none => true
    | some a => Timeline.validDay a && decide (a ≤ day)
  suspOk && accrualOk

/-- True when an accrued right or pending matter predates `relevantSuspensionDay`
    under Cap. 372 s. 40(3). -/
def accruedBeforeRelevantSuspension (ctx : ConcessionContext) : Bool :=
  match ctx.savingAccrualDay with
  | none => false
  | some a => decide (a < ctx.relevantSuspensionDay)

/-- Screening outcome separating dates before the rail merger, inactive
    Concession-Period states, `s. 40(2)` franchise disapplication, `s. 40(3)`
    savings relative to `relevantSuspensionDay`, and active suspension. -/
inductive ConcessionScreen where
  | beforeMergerS40NotEngaged
  | concessionNotActive
  | franchiseExceptionS40_2
  | savingS40_3
  | suspendedDuringConcession
  deriving Repr, DecidableEq, BEq

/-- Screen Cap. 372 s. 40(1)-(3) at a civil date `YYYYMMDD`, returning `none`
    for invalid dates, dates past the `20261207` snapshot ceiling, or
    inconsistent `relevantSuspensionDay` / `savingAccrualDay` inputs. -/
def concessionSuspensionScreen (day : Nat) (ctx : ConcessionContext) :
    Option ConcessionScreen :=
  if !inSnapshot day then none
  else if day < 20071202 then some .beforeMergerS40NotEngaged
  else if !ctx.concessionActive then some .concessionNotActive
  else if ctx.limb == .s40_1_a && ctx.franchiseSuspended then some .franchiseExceptionS40_2
  else if !validSuspensionDates day ctx then none
  else if accruedBeforeRelevantSuspension ctx then some .savingS40_3
  else some .suspendedDuringConcession

/-! ## Theorems -/

/-- `actionFor` establishes a bijection between the six triage codes and the
    six `FIX` actions from `scripts/current.py`. -/
theorem triage_action_bijection :
    (∀ c : TriageCode, codeForAction (actionFor c) = c) ∧
    (∀ a : TriageAction, actionFor (codeForAction a) = a) := by
  constructor <;> intro x <;> cases x <;> rfl

/-- The six-code partition and the language partition both total `totalRows`
    (`719`), and each code row's language counts sum to its row count. -/
theorem release_review_totals :
    (triageCounts.map TriageRow.count).sum = totalRows ∧
    (languageCounts.map LanguageRow.count).sum = totalRows ∧
    totalRows = 719 ∧
    (triageCounts.map TriageRow.enCount).sum = 333 ∧
    (triageCounts.map TriageRow.zhHantCount).sum = 334 ∧
    (triageCounts.map TriageRow.bilingualCount).sum = 52 ∧
    triageCounts.all (fun r => r.enCount + r.zhHantCount + r.bilingualCount == r.count) = true ∧
    suspendedPairs.length * 2 = 16 ∧
    futurePairs.length * 2 = 10 := by
  decide +kernel

/-- The `506` `inactive_target` rows comprise `252` paired entries plus one
    `zh-Hant`-only witness (`117 -> 77`, code `12`) and one `en`-only witness
    (`448C -> 369AC`, code `17`), all anchored in `triageCounts` and `Registry.Snapshot`. -/
theorem inactive_target_asymmetric_split :
    ⟨.inactiveTarget,
      inactiveTargetSplit.pairedEntries * 2 + 2,
      inactiveTargetSplit.pairedEntries + 1,
      inactiveTargetSplit.pairedEntries + 1,
      0⟩ ∈ triageCounts ∧
    inactiveTargetSplit.pairedEntries * 2 + 1 + 1 = 506 ∧
    inactiveTargetSplit.pairedEntries + 1 = 253 ∧
    inactiveTargetSplit.zhHantOnlyChapter = cap117To77.chapter ∧
    inactiveTargetSplit.zhHantOnlyTarget = cap117To77.target ∧
    inactiveTargetSplit.zhHantOnlyStatusCode = cap117To77.targetStatusCode ∧
    cap117To77.language = .zhHant ∧
    cap117To77.disposition = .hrefRepair ∧
    inactiveTargetSplit.enOnlyChapter = cap448CTo369AC.chapter ∧
    inactiveTargetSplit.enOnlyTarget = cap448CTo369AC.target ∧
    inactiveTargetSplit.enOnlyStatusCode = cap448CTo369AC.targetStatusCode ∧
    cap448CTo369AC.language = .en ∧
    cap448CTo369AC.disposition = .historicCitationReview ∧
    (lookupEdition Registry.Snapshot.part019.rows cap117To77.chapter).map
      (fun e => (e.status, e.statusCode)) = some (.inEffect, some 1) ∧
    (lookupEdition Registry.Snapshot.part010.rows cap117To77.target).map
      (fun e => (e.status, e.statusCode)) = some (.ceased, some cap117To77.targetStatusCode) ∧
    (lookupEdition Registry.Snapshot.part066.rows cap448CTo369AC.chapter).map
      (fun e => (e.status, e.statusCode)) = some (.inEffect, some 1) ∧
    (lookupEdition Registry.Snapshot.part057.rows cap448CTo369AC.target).map
      (fun e => (e.status, e.statusCode)) = some (.ceased, some cap448CTo369AC.targetStatusCode) := by
  decide +kernel

/-- Any `.verifiedHrefRepair out` returned by `routeForRedirect` can only come
    from `.chapterUnlisted` or `.inactiveTarget` with a bundled repair matching
    `(source, target, lang)` that passes `HKLaw.Links.trial`, retaining the
    exact verified edition (`out.anchor.date`) and occurrence
    (`out.anchor.temporalId`, `out.anchor.container`). -/
theorem verified_repair_sound (source target : String) (lang : EntryLanguage)
    (code : TriageCode) (repair : Option VerifiedRepair) (out : Links.Link)
    (hres : routeForRedirect source target lang code repair = .verifiedHrefRepair out) :
    (code = .chapterUnlisted ∨ code = .inactiveTarget) ∧
    ∃ r : VerifiedRepair,
      repair = some r ∧
      r.source.anchor.chapter = source ∧
      languageMatches lang r.source.language = true ∧
      target.isEmpty = false ∧
      hrefMatchesTarget r.source.href target = true ∧
      Links.trial r.candidate r.checks r.source r.parallel = some out ∧
      out.anchor = r.source.anchor ∧
      out.language = r.source.language ∧
      out.label = r.source.label ∧
      out.href = r.parallel.href ∧
      out.href ≠ r.source.href := by
  have hnonempty : ∀ {href t : String}, hrefMatchesTarget href t = true → t.isEmpty = false := by
    intro href t hm
    cases he : t.isEmpty with
    | false => rfl
    | true => simp [hrefMatchesTarget, he] at hm
  cases code <;> try (simp [routeForRedirect] at hres)
  · cases repair with
    | none => simp at hres
    | some r =>
      dsimp only at hres
      split at hres
      · rename_i out' hmatch
        split at hmatch
        · rename_i hcond
          obtain ⟨⟨hch, hlang⟩, htgt⟩ := hcond
          injection hres with hout
          subst hout
          have hdest := Links.only_destination hmatch
          exact ⟨Or.inr rfl, r, rfl, hch, hlang, hnonempty htgt, htgt,
            hmatch, hdest.1, hdest.2.1, hdest.2.2.1, hdest.2.2.2.1, hdest.2.2.2.2⟩
        · simp at hmatch
      · contradiction
  · cases repair with
    | none => simp at hres
    | some r =>
      dsimp only at hres
      split at hres
      · rename_i out' hmatch
        split at hmatch
        · rename_i hcond
          obtain ⟨⟨hch, hlang⟩, htgt⟩ := hcond
          injection hres with hout
          subst hout
          have hdest := Links.only_destination hmatch
          exact ⟨Or.inl rfl, r, rfl, hch, hlang, hnonempty htgt, htgt,
            hmatch, hdest.1, hdest.2.1, hdest.2.2.1, hdest.2.2.2.1, hdest.2.2.2.2⟩
        · simp at hmatch
      · contradiction

/-- Without passing `HKLaw.Links.trial`, a `chapter_unlisted` row stays in
    manual historic check and never produces a href repair. -/
theorem unlisted_chapter_requires_verified_repair (source target : String) (lang : EntryLanguage) :
    routeForRedirect source target lang .chapterUnlisted none = .manualHistoricCheck source target ∧
    ∀ out, routeForRedirect source target lang .chapterUnlisted none ≠ .verifiedHrefRepair out := by
  refine ⟨rfl, ?_⟩
  intro out contra
  contradiction

/-- `Cap. 594B` `sch2A` (`zh-Hant` -> `594D`, Ord. 20/2021 s. 76) is anchored
    to `Current.Snapshot.block0174` (and `block0174.review = 1`), is absent from
    `Registry.Snapshot.catalogue`, rejects repair when `targetConfirmedInBoth = false`,
    and reaches `.verifiedHrefRepair` with the full verified `Links.Link`
    (`2021-07-02`, `sch2A`, `note`, `/hk/cap594B/s4D`) only when `HKLaw.Links.trial`
    accepts `HKLaw.Links.toll`. -/
theorem cap594B_anchored_and_gated :
    (Current.Snapshot.block0174.rows[28]?).map
      (fun d => (d.edition.chapter, d.language, d.links.chapterListed, d.links.chapterUnlisted)) =
      some (cap594BUnlisted.chapter, .english, 29, 0) ∧
    (Current.Snapshot.block0174.rows[29]?).map
      (fun d => (d.edition.chapter, d.edition.versionDate, d.edition.status,
        d.language, d.links.chapterListed, d.links.chapterUnlisted)) =
      some (cap594BUnlisted.chapter, cap594BUnlisted.sourceVersion, cap594BUnlisted.sourceStatus,
        .traditionalChinese, 28, cap594BUnlisted.count) ∧
    cap594BUnlisted.language = .zhHant ∧
    cap594BUnlisted.code = .chapterUnlisted ∧
    cap594BUnlisted.targetVersion = none ∧
    cap594BUnlisted.targetStatusCode = none ∧
    Current.Snapshot.block0174.review = cap594BUnlisted.count ∧
    (Current.Snapshot.blocks.map Current.Block.review).sum = cap594BUnlisted.count ∧
    (Registry.Snapshot.catalogue.filter (fun e => e.chapter == cap594BUnlisted.target)).length = 0 ∧
    routeForRedirect cap594BUnlisted.chapter cap594BUnlisted.target
      cap594BUnlisted.language cap594BUnlisted.code none =
      .manualHistoricCheck cap594BUnlisted.chapter cap594BUnlisted.target ∧
    routeForRedirect cap594BUnlisted.chapter cap594BUnlisted.target
      cap594BUnlisted.language cap594BUnlisted.code
      (some ⟨Links.toll, { Links.verifiedInputs with targetConfirmedInBoth := false },
        Links.toll.observed, Links.toll.peer⟩) =
      .manualHistoricCheck cap594BUnlisted.chapter cap594BUnlisted.target ∧
    routeForRedirect cap594BUnlisted.chapter cap594BUnlisted.target
      cap594BUnlisted.language cap594BUnlisted.code
      (some ⟨Links.toll, Links.verifiedInputs, Links.toll.observed, Links.toll.peer⟩) =
      .verifiedHrefRepair { Links.toll.observed with href := "/hk/cap594B/s4D" } := by
  decide +kernel

/-- The `52` `different_structure` rows match the exact count of adjacent
    English/Traditional Chinese `mainBody` mismatches in `Current.Snapshot.blocks`. -/
theorem snapshot_mainbody_mismatches :
    allAdjacentBilingual (Current.Snapshot.blocks.flatMap Current.Block.rows) = true ∧
    countMainBodyMismatches (Current.Snapshot.blocks.flatMap Current.Block.rows) = 52 := by
  decide +kernel

/-- No `TriageCode`-only classifier can separate the verified `Cap. 117 -> Cap. 77`
    href typo (`HKLaw.Links.stamp`) from historical `.inactiveTarget` citations such
    as `Cap. 556 -> Cap. 270A` (code `29`) and `Cap. 237 -> Cap. 237B` (code `19`),
    both anchored in `Registry.Snapshot`. -/
theorem no_triage_code_only_inactive_classifier :
    routeForRedirect cap117To77.chapter cap117To77.target cap117To77.language .inactiveTarget
      (some ⟨Links.stamp, Links.verifiedInputs, Links.stamp.observed, Links.stamp.peer⟩) =
      .verifiedHrefRepair { Links.stamp.observed with href := "/hk/cap177" } ∧
    routeForRedirect cap117To77.chapter cap117To77.target cap117To77.language .inactiveTarget
      (some ⟨Links.stamp, { Links.verifiedInputs with editionsVerified := false },
        Links.stamp.observed, Links.stamp.peer⟩) =
      .checkInactiveTarget cap117To77.chapter cap117To77.target ∧
    cap556To270A.language = .en ∧
    cap556To270A.disposition = .historicCitationReview ∧
    (lookupEdition Registry.Snapshot.part082.rows cap556To270A.chapter).map (fun e => e.route) =
      some .examineOrdinary ∧
    (lookupEdition Registry.Snapshot.part040.rows cap556To270A.target).map
      (fun e => (e.status, e.statusCode, e.route)) =
      some (.ceased, some cap556To270A.targetStatusCode, .traceRearrangement) ∧
    cap237To237B.language = .en ∧
    cap237To237B.disposition = .historicCitationReview ∧
    (lookupEdition Registry.Snapshot.part036.rows cap237To237B.chapter).map (fun e => e.route) =
      some .examineOrdinary ∧
    (lookupEdition Registry.Snapshot.part036.rows cap237To237B.target).map
      (fun e => (e.status, e.statusCode, e.route)) =
      some (.ceased, some cap237To237B.targetStatusCode, .traceReplacement) ∧
    ¬ ∃ f : TriageCode → InactiveDisposition,
      f .inactiveTarget = cap117To77.disposition ∧
      f .inactiveTarget = cap556To270A.disposition := by
  refine ⟨by decide, by decide, rfl, rfl, by decide +kernel, by decide +kernel,
    rfl, rfl, by decide +kernel, by decide +kernel, ?_⟩
  rintro ⟨f, hTypo, hHistoric⟩
  have hEq : cap117To77.disposition = cap556To270A.disposition := hTypo.symm.trans hHistoric
  contradiction

/-- Under `HKLaw.Current.Edition.route`, a suspended edition (`.inEffect` with
    status code `5`) routes to `.checkSuspension`, does not describe cessation,
    is not `latestInactive`, and has a route distinct from every `.ceased`
    edition. -/
theorem suspended_distinct_from_repeal (e r : Edition)
    (he_status : e.status = .inEffect) (he_code : e.statusCode = some 5)
    (hr_ceased : r.status = .ceased) :
    e.route = .checkSuspension ∧
    e.describesCessation = false ∧
    e.latestInactive = false ∧
    e.route ≠ r.route := by
  have he_route : e.route = .checkSuspension := suspended_route e he_status he_code
  refine ⟨he_route, ?_, ?_, ?_⟩
  · simp [Edition.describesCessation, he_status]
  · simp [Edition.latestInactive, Edition.describesCessation, he_status]
  · rw [he_route]
    cases hrc : r.statusCode with
    | none => simp [Edition.route, hr_ceased, hrc]
    | some n =>
      unfold Edition.route
      rw [hr_ceased, hrc]
      split <;> first | decide | contradiction

/-- All eight `suspended_target` pairs resolve directly against
    `Registry.Snapshot`: four are self-references inside suspended code-`5`
    instruments (`372A`, `372B`, `372D`, `372E`), four are references from
    active code-`1` instruments (`1C`, `372`, `372I`, `374G`), and the entire
    frozen catalogue contains exactly `4` `.checkSuspension` editions. -/
theorem suspended_pairs_anchored :
    (suspendedPairs.filter SuspendedPair.isSelfRef).length = 4 ∧
    (suspendedPairs.filter (fun p => !p.isSelfRef)).length = 4 ∧
    (Registry.Snapshot.catalogue.filter (fun e => e.route == .checkSuspension)).length = 4 ∧
    suspendedPairs.all (fun p =>
      match lookupSuspendedSnapshot p.sourceChapter, lookupSuspendedSnapshot p.targetChapter with
      | some src, some tgt =>
          let srcOk :=
            if p.isSelfRef then src.status == .inEffect && src.statusCode == some 5
            else src.status == .inEffect && src.statusCode == some 1
          srcOk &&
          p.targetStatusCode == 5 &&
          tgt.status == .inEffect &&
          tgt.statusCode == some 5 &&
          tgt.versionDate == p.targetVersion &&
          tgt.route == .checkSuspension &&
          !tgt.describesCessation &&
          !tgt.latestInactive
      | _, _ => false) = true := by
  decide +kernel

/-- All five `future_target` pairs (`585`, `648`, `658`, `660`, `A303` -> `585`)
    resolve directly against `Registry.Snapshot`: one is a self-reference in
    not-yet-in-effect `Cap. 585` (code `6`), and four are references from
    active code-`1` enactments. -/
theorem future_pairs_anchored :
    futurePairs.all (fun p =>
      match lookupFutureSnapshot p.sourceChapter, lookupFutureSnapshot p.targetChapter with
      | some src, some tgt =>
          let srcOk :=
            if p.sourceChapter == p.targetChapter then
              src.status == .notYet && src.statusCode == some 6
            else src.status == .inEffect && src.statusCode == some 1
          srcOk &&
          p.targetStatusCode == 6 &&
          tgt.status == .notYet &&
          tgt.statusCode == some 6 &&
          tgt.versionDate == p.targetVersion &&
          tgt.route == .checkCommencement &&
          !tgt.describesCessation
      | _, _ => false) = true := by
  decide +kernel

/-- Exact domain and precondition bounds for `concessionSuspensionScreen`
    (Cap. 372 s. 40(1)-(3), rail merger `2007-12-02`, snapshot ceiling `2026-12-07`,
    and `s. 40(3)` saving relative to `relevantSuspensionDay`). -/
theorem concession_suspension_bounds (day : Nat) (ctx : ConcessionContext) :
    (inSnapshot day = false → concessionSuspensionScreen day ctx = none) ∧
    (concessionSuspensionScreen day ctx = some .beforeMergerS40NotEngaged →
      Timeline.validDay day = true ∧ day < 20071202) ∧
    (concessionSuspensionScreen day ctx = some .concessionNotActive →
      Timeline.validDay day = true ∧ 20071202 ≤ day ∧ day ≤ 20261207 ∧
      ctx.concessionActive = false) ∧
    (concessionSuspensionScreen day ctx = some .franchiseExceptionS40_2 →
      Timeline.validDay day = true ∧ 20071202 ≤ day ∧ day ≤ 20261207 ∧
      ctx.concessionActive = true ∧ ctx.limb = .s40_1_a ∧ ctx.franchiseSuspended = true) ∧
    (concessionSuspensionScreen day ctx = some .savingS40_3 →
      Timeline.validDay day = true ∧ 20071202 ≤ day ∧ day ≤ 20261207 ∧
      ctx.concessionActive = true ∧ ¬(ctx.limb = .s40_1_a ∧ ctx.franchiseSuspended = true) ∧
      validSuspensionDates day ctx = true ∧
      ∃ accruedDay, ctx.savingAccrualDay = some accruedDay ∧ accruedDay < ctx.relevantSuspensionDay) ∧
    (concessionSuspensionScreen day ctx = some .suspendedDuringConcession →
      Timeline.validDay day = true ∧ 20071202 ≤ day ∧ day ≤ 20261207 ∧
      ctx.concessionActive = true ∧ ¬(ctx.limb = .s40_1_a ∧ ctx.franchiseSuspended = true) ∧
      validSuspensionDates day ctx = true ∧
      accruedBeforeRelevantSuspension ctx = false) := by
  have hSnap : ∀ h : inSnapshot day = true, Timeline.validDay day = true ∧ day ≤ 20261207 := by
    intro h
    unfold inSnapshot at h
    exact ⟨(Bool.and_eq_true _ _ |>.mp h).1, decide_eq_true_eq.mp (Bool.and_eq_true _ _ |>.mp h).2⟩
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro hs
    simp [concessionSuspensionScreen, hs]
  · intro h
    unfold concessionSuspensionScreen at h
    cases hs : inSnapshot day with
    | false => simp [hs] at h
    | true =>
      by_cases hlt : day < 20071202
      · exact ⟨(hSnap hs).1, hlt⟩
      · simp only [hs, Bool.not_true, Bool.false_eq_true, ↓reduceIte, hlt] at h
        split at h
        · contradiction
        · split at h
          · contradiction
          · split at h
            · contradiction
            · split at h <;> contradiction
  · intro h
    unfold concessionSuspensionScreen at h
    cases hs : inSnapshot day with
    | false => simp [hs] at h
    | true =>
      by_cases hlt : day < 20071202
      · simp [hs, hlt] at h
      · cases hact : ctx.concessionActive
        · exact ⟨(hSnap hs).1, by omega, (hSnap hs).2, rfl⟩
        · simp only [hs, hlt, hact, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at h
          split at h
          · contradiction
          · split at h
            · contradiction
            · split at h <;> contradiction
  · intro h
    unfold concessionSuspensionScreen at h
    cases hs : inSnapshot day with
    | false => simp [hs] at h
    | true =>
      by_cases hlt : day < 20071202
      · simp [hs, hlt] at h
      · cases hact : ctx.concessionActive
        · simp [hs, hlt, hact] at h
        · simp only [hs, hlt, hact, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at h
          split at h
          · rename_i hfr
            obtain ⟨hl, hf⟩ := Bool.and_eq_true _ _ |>.mp hfr
            exact ⟨(hSnap hs).1, by omega, (hSnap hs).2, rfl, beq_iff_eq.mp hl, hf⟩
          · split at h
            · contradiction
            · split at h <;> contradiction
  · intro h
    unfold concessionSuspensionScreen at h
    cases hs : inSnapshot day with
    | false => simp [hs] at h
    | true =>
      by_cases hlt : day < 20071202
      · simp [hs, hlt] at h
      · cases hact : ctx.concessionActive
        · simp [hs, hlt, hact] at h
        · simp only [hs, hlt, hact, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at h
          split at h
          · contradiction
          · rename_i hfr
            cases hv : validSuspensionDates day ctx
            · simp [hv] at h
            · cases ha : accruedBeforeRelevantSuspension ctx
              · simp [hv, ha] at h
              · have hnotfr : ¬(ctx.limb = .s40_1_a ∧ ctx.franchiseSuspended = true) := by
                  rintro ⟨hl, hf⟩
                  apply hfr
                  simp [hl, hf]
                unfold accruedBeforeRelevantSuspension at ha
                cases hacc : ctx.savingAccrualDay with
                | none => simp [hacc] at ha
                | some a =>
                  simp [hacc, decide_eq_true_eq] at ha
                  exact ⟨(hSnap hs).1, by omega, (hSnap hs).2, rfl, hnotfr, rfl, a, rfl, ha⟩
  · intro h
    unfold concessionSuspensionScreen at h
    cases hs : inSnapshot day with
    | false => simp [hs] at h
    | true =>
      by_cases hlt : day < 20071202
      · simp [hs, hlt] at h
      · cases hact : ctx.concessionActive
        · simp [hs, hlt, hact] at h
        · simp only [hs, hlt, hact, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at h
          split at h
          · contradiction
          · rename_i hfr
            cases hv : validSuspensionDates day ctx
            · simp [hv] at h
            · cases ha : accruedBeforeRelevantSuspension ctx
              · have hnotfr : ¬(ctx.limb = .s40_1_a ∧ ctx.franchiseSuspended = true) := by
                  rintro ⟨hl, hf⟩
                  apply hfr
                  simp [hl, hf]
                exact ⟨(hSnap hs).1, by omega, (hSnap hs).2, rfl, hnotfr, rfl, rfl⟩
              · simp [hv, ha] at h

/-- A `s. 40(1)(a)` right accruing while `s. 40(2)` temporarily disapplied the
    suspension (`20150715`) is preserved under `s. 40(3)` (`some .savingS40_3`)
    when the provision is later re-suspended (`20150901`) and assessed on
    `20151001`, whereas a post-re-suspension claim (`20150915`) is suspended. -/
theorem s40_1_a_resuspension_saving_witness :
    concessionSuspensionScreen 20150715 ⟨.s40_1_a, true, true, 20071202, none⟩ =
      some .franchiseExceptionS40_2 ∧
    concessionSuspensionScreen 20151001 ⟨.s40_1_a, true, false, 20150901, some 20150715⟩ =
      some .savingS40_3 ∧
    concessionSuspensionScreen 20151001 ⟨.s40_1_a, true, false, 20150901, some 20150901⟩ =
      some .suspendedDuringConcession ∧
    concessionSuspensionScreen 20151001 ⟨.s40_1_a, true, false, 20150901, some 20150915⟩ =
      some .suspendedDuringConcession ∧
    concessionSuspensionScreen 20151001 ⟨.s40_1_b, true, false, 20150901, some 20150715⟩ =
      none := by
  decide

end HKLaw.ReleaseReviewTriage
