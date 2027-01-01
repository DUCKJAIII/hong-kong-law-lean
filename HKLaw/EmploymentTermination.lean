import HKLaw.TemporalPeriods

/-!
# Employment Ordinance termination and statutory payment gates · 僱傭條例終止合約與法定款項

Models `Cap. 57` (`ss. 5(1)–(2), 6, 7, 9, 31B, 31C(1), 31D(1)(b), 31R, 31RA, 31S(1), 31T(1)(b)`)
termination routes and statutory benefit thresholds, reuses
`TemporalPeriods.employmentMonth` and `AppointedDays.nextDate` for `s. 6(4)`
one-month end dates and inclusive day-span counts (up to `32` days, e.g.
`20260430` through `20260531`), and encodes the explicit interface with
`Cap. 59 s. 6BA(19)`:
- https://www.elegislation.gov.hk/hk/cap57/s5
- https://www.elegislation.gov.hk/hk/cap57/s6
- https://www.elegislation.gov.hk/hk/cap57/s9
- https://www.elegislation.gov.hk/hk/cap57/s31C
- https://www.elegislation.gov.hk/hk/cap57/s31S
- https://www.elegislation.gov.hk/hk/cap59/s6BA

All factual and legal-threshold determinations (contract classification under
`s. 5(1)` and `s. 5(2)`, probation stage, agreed notice, notice anchor date or
span, whether an alleged `s. 9` ground reaches the legally qualifying summary
dismissal threshold, separation event, whether the employer was entitled to
dismiss under `s. 9`, and whether the employer actually terminated without
notice or PILON in accordance with `s. 9`) are supplied explicitly by the
caller.

Source note: `Cap. 57` (`Employment Ordinance` / 《僱傭條例》, 14 May 2026
edition per `contribute/catalogue.json.gz`) is not bundled in
`contribute/sample/`, so the `Cap. 57` summaries below are labelled
paraphrases (per `STYLE.md`) with official HKeL chapter links:
- EN: https://www.elegislation.gov.hk/hk/cap57!en
- ZH: https://www.elegislation.gov.hk/hk/cap57!zh-Hant-HK
`Cap. 59 s. 6BA(19)` is quoted verbatim from `contribute/sample/59.json.gz`:
Official source: `Cap. 59` (28 April 2023 edition).
HKeL release: `a06088fd2679d2bf48262ac6`.
Credit: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK. The Government of the Hong Kong Special Administrative Region and relevant organisations retain intellectual property rights in the data.
- EN: https://www.elegislation.gov.hk/hk/cap59!en
- ZH: https://www.elegislation.gov.hk/hk/cap59!zh-Hant-HK
-/

namespace HKLaw.EmploymentTermination

/-! ## Sections 5, 6–7, and 9 · notice, PILON, summary dismissal, and Cap. 59 s. 6BA(19) · 通知、代通知金、即時解僱及第59章第6BA(19)條

Paraphrased bilingual summaries (`Cap. 57`, `Employment Ordinance` / 《僱傭條例》,
14 May 2026 edition; `57.json.gz` not in `contribute/sample/` — verify full text at
https://www.elegislation.gov.hk/hk/cap57!en and
https://www.elegislation.gov.hk/hk/cap57!zh-Hant-HK):
- `Cap. 57 s. 5(1)–(2)` (Duration of contract / 合約期): paraphrased —
  - `s. 5(1)`: deems every continuous contract, in the absence of express
    agreement to the contrary, to be a contract for 1 month renewable from
    month to month.
  - `s. 5(2)`: where a contract of employment (whether continuous or
    **non-continuous**) is for a period exceeding 1 month or renewable from
    month to month, unless evidenced in writing signed by each of the parties,
    it is likewise deemed to be a contract for 1 month renewable from month to
    month notwithstanding proof that it was for a period exceeding 1 month.
  「（撮要，非原文）第5(1)條將無相反明示協議的連續性合約視為按月續期的1個月合約；第5(2)條訂明凡僱傭合約（不論是否連續性合約）為期超過1個月或按月續期，除非有由立約各方簽署的書面證明，否則即使證明為期超過1個月，仍須視為按月續期的1個月合約。」
- `Cap. 57 s. 6(1)–(4)` (Termination of contract by notice / 以通知終止合約的情況): paraphrased — governs termination on notice by either party:
  - `s. 6(2)(a)`: *any* contract deemed by virtue of `s. 5` (including a
    continuous contract under `s. 5(1)` or a non-continuous contract under
    `s. 5(2)`) to be a 1-month renewable contract with no agreed notice period
    requires not less than 1 month computed under `s. 6(4)` (`28` to `32`
    inclusive calendar days; e.g. notice given on `30 April 2026` runs through
    `31 May 2026`, spanning `32` inclusive days).
  - `s. 6(2)(b)`: *any* contract deemed monthly by virtue of `s. 5` (`s. 5(1)`
    or `s. 5(2)`) with an agreed notice period requires the agreed period, not
    less than 7 days.
  - `s. 6(2)(c)`: in every other case, requires the agreed period, subject to a
    7-day floor *in the case of a continuous contract* (`.continuousOther`), and
    without that 7-day floor for `.nonContinuousOther`.
  - `s. 6(3)(a)` / `s. 6(3A)(a)`: first month of expressly agreed probation requires no notice (even if an agreed period is stated).
  - `s. 6(3)(b)` / `s. 6(3A)(b)`: after the first month of probation, requires at least 7 days if silent (`s. 6(3)(b)`) or the agreed period subject to a 7-day floor (`s. 6(3A)(b)`).
  - `s. 6(2A)–(2B)` (scoped out of `minimumNoticeDays`): statutory annual leave and maternity leave cannot be counted within the required notice period.
  - `s. 6(4)`: defines the one-month calendar span from the notice or commencement date.
  「（撮要，非原文）規管以通知終止合約：凡憑藉第5條（包括第5(1)或5(2)條）視為按月續期的合約，無約定通知期則不少於按第6(4)條計算的1個月（第6(2)(a)條，跨度可達28至32日，例如2026年4月30日發出通知至5月31日共32日），有約定則按約定但不少於7日（第6(2)(b)條）；其他情況按約定通知期，如屬連續性合約則不少於7日（第6(2)(c)條）；試用期首月無須通知（第6(3)(a)、6(3A)(a)條），首月後不少於7日（第6(3)(b)、6(3A)(b)條）；第6(2A)–(2B)條年假及產假豁除不涵蓋於本模型。」
- `Cap. 57 s. 7` (Termination of contract by payment in lieu of notice / 以代通知金終止合約的情況): paraphrased — allows either party to end the contract without serving out notice by paying wages equivalent to the notice period. 「（撮要，非原文）容許一方支付相當於通知期工資的代通知金以即時終止合約。」
- `Cap. 57 s. 9(1)–(2)` (Termination of contract without notice by employer / 僱主不給予通知而終止合約的情況): paraphrased — employer-only summary dismissal without notice or payment in lieu on *legally qualifying* grounds (`s. 9(1)(a)(i)` wilful disobedience of a lawful and reasonable order; `s. 9(1)(a)(ii)` misconduct inconsistent with the due and faithful discharge of duties; `s. 9(1)(a)(iii)` fraud or dishonesty; `s. 9(1)(a)(iv)` habitual neglect of duties; or `s. 9(1)(b)` any other common-law summary-dismissal ground, i.e. conduct amounting to repudiation of the essential terms of the contract — see Court of Appeal, *Laws v London Chronicle (Indicator Newspapers) Ltd* [1959] 1 WLR 698 at 700–701, and Hong Kong Court of Appeal, *Ng v Open University of Hong Kong* [2006] 2 HKLRD 228; `s. 9(2)` bars treating participation in a strike as a `s. 9(1)` ground; contrast employee termination without notice under `s. 10`). 「（撮要，非原文）僅供僱主在符合法定門檻的理由（第9(1)(a)(i)–(iv)條或第9(1)(b)條構成根本違約的普通法理由；第9(2)條排除參與罷工）下無須通知或代通知金終止合約；僱員無須通知終止合約見第10條。」
- Statutory dismissal bars scoped out of `employerCap57Gate`: `Cap. 57 s. 15` (maternity protection) and `s. 33(4B)` (paid sickness day) restrict dismissal even where notice or `s. 9` rules are otherwise modeled. 「（撮要，非原文）`employerCap57Gate` 不涵蓋第15條（生育保障）及第33(4B)條（有薪病假）等法定解僱禁令。」

Paired statutory text (`Cap. 59 s. 6BA(19)`, `Cap. 59`, `s6BA_19`, 28 April 2023 edition):
- EN: "(19) For the avoidance of doubt, it is hereby declared that subsection
  (5)(b) shall not operate to entitle an employer to terminate the contract of
  employment of an employee otherwise than in accordance with the provisions
  of the Employment Ordinance (Cap. 57) in the case of an employee within the
  meaning of section 2(1) of that Ordinance."
- ZH: 「(19) 為免生疑問，現宣布：就《僱傭條例》(第57章)第2(1)條所指的僱員而言，除按照該條例的條文外，第(5)(b)款的施行並不令任何僱主有權終止任何僱員的僱傭合約。」
-/

/-- Mutually exclusive contract classes for `Cap. 57 ss. 5(1)–(2), 6(2)`:
- `continuousDeemedMonthlyS5_1`: continuous contract without express agreement
  to the contrary (`s. 5(1)`).
- `nonContinuousDeemedMonthlyS5_2`: non-continuous contract for a period
  exceeding 1 month (or renewable month-to-month) lacking written evidence
  signed by each of the parties, deemed a 1-month renewable contract under
  `s. 5(2)` and therefore governed by `s. 6(2)(a)–(b)`.
- `continuousOther`: continuous contract with express written duration outside
  `s. 5` monthly deeming (`s. 6(2)(c)` with 7-day floor).
- `nonContinuousOther`: non-continuous contract not deemed monthly under
  `s. 5(2)` (`s. 6(2)(c)` without the continuous-contract 7-day floor). -/
inductive ContractKind where
  | continuousDeemedMonthlyS5_1
  | nonContinuousDeemedMonthlyS5_2
  | continuousOther
  | nonContinuousOther
  deriving Repr, DecidableEq

/-- True iff the contract is deemed by virtue of `Cap. 57 s. 5` (`s. 5(1)` or
`s. 5(2)`) to be a contract for 1 month renewable from month to month. -/
def ContractKind.isDeemedMonthlyS5 : ContractKind → Bool
  | .continuousDeemedMonthlyS5_1 => true
  | .nonContinuousDeemedMonthlyS5_2 => true
  | .continuousOther => false
  | .nonContinuousOther => false

/-- Derives `ContractKind` from observable `Cap. 57 s. 5(1)–(2)` contract facts:
- `isContinuous`: whether the employee has been employed under a continuous
  contract (`Cap. 57 s. 3` and First Schedule).
- `expressContraryToMonthly`: whether an express agreement displaces `s. 5(1)`
  monthly renewability.
- `exceedsOneMonthOrMonthly`: whether the contract is proved to be for a period
  exceeding 1 month or renewable from month to month.
- `evidencedInWritingSignedByAllParties`: whether evidenced in writing signed by
  each of the parties (`s. 5(2)`). -/
def classifyContractS5
    (isContinuous expressContraryToMonthly exceedsOneMonthOrMonthly
     evidencedInWritingSignedByAllParties : Bool) : ContractKind :=
  if isContinuous then
    if !expressContraryToMonthly ||
       (exceedsOneMonthOrMonthly && !evidencedInWritingSignedByAllParties) then
      .continuousDeemedMonthlyS5_1
    else
      .continuousOther
  else
    if exceedsOneMonthOrMonthly && !evidencedInWritingSignedByAllParties then
      .nonContinuousDeemedMonthlyS5_2
    else
      .nonContinuousOther

/-- Probation stage for `Cap. 57 ss. 6(3), 6(3A)`. -/
inductive ProbationStage where
  | none
  | firstMonth
  | afterFirstMonth
  deriving Repr, DecidableEq

/-- Employer termination modes modeled under `Cap. 57 ss. 6, 7, 9`. -/
inductive TerminationMode where
  | noticeOrPILON (daysGiven : Nat)
  | summaryDismissalS9
  deriving Repr, DecidableEq

/-- Employer-only *legally qualifying* summary-dismissal grounds under
`Cap. 57 s. 9(1)` (contrast `s. 10` for employees). Each constructor represents
conduct proven to meet the statutory or common-law repudiatory threshold (not a
mere allegation, minor breach, or strike participation excluded by `s. 9(2)`). -/
inductive SummaryGround9 where
  | wilfulDisobedienceOfLawfulReasonableOrder
  | misconductInconsistentWithDueFaithfulDischarge
  | fraudOrDishonesty
  | habitualNeglectOfDuties
  | commonLawRepudiatoryGround
  deriving Repr, DecidableEq

/-- Caller-supplied contract parameters for `Cap. 57 s. 6` notice and `s. 9`
summary dismissal. `legallyQualifyingS9Ground` is `some g` only when the
employee's conduct legally qualifies for summary dismissal under `s. 9(1)`
(and is not excluded by `s. 9(2)`). -/
structure ContractProfile where
  kind : ContractKind
  probation : ProbationStage
  agreedNoticeDays : Option Nat
  legallyQualifyingS9Ground : Option SummaryGround9
  deriving Repr, DecidableEq

/-- Inclusive end date (`YYYYMMDD`) of a one-month period starting on `anchor`
under `Cap. 57 s. 6(4)`, delegated directly to `TemporalPeriods.employmentMonth`. -/
def oneMonthNoticeEnd (anchor : Nat) : Option Nat :=
  TemporalPeriods.employmentMonth anchor

theorem one_month_notice_end_eq (anchor : Nat) :
    oneMonthNoticeEnd anchor = TemporalPeriods.employmentMonth anchor := rfl

/-- Inclusive civil-day count from `start` through `finish` (`YYYYMMDD`),
advancing one checked calendar day at a time via `AppointedDays.nextDate`. -/
def inclusiveDaysBetween (start finish : Nat) (fuel : Nat := 400) : Option Nat :=
  if !Charter.validDate start || !Charter.validDate finish || decide (finish < start) then
    none
  else
    let rec loop (cur acc : Nat) : Nat → Option Nat
      | 0 => if cur == finish then some acc else none
      | n + 1 =>
        if cur == finish then some acc
        else
          match AppointedDays.nextDate cur with
          | some nxt => loop nxt (acc + 1) n
          | none => none
    loop start 1 fuel

/-- Exact inclusive day count of a 1-month notice period starting on `anchor`
(`YYYYMMDD`) under `Cap. 57 s. 6(4)`. Depending on `anchor`, a statutory 1-month
notice spans `28` to `32` inclusive days (for example, notice given on
`20260430` runs through `20260531`, spanning `32` inclusive days). -/
def oneMonthNoticeSpanDays (anchor : Nat) : Option Nat :=
  (oneMonthNoticeEnd anchor).bind (inclusiveDaysBetween anchor)

/-- Minimum statutory notice days under `Cap. 57 s. 6`, parameterized by the
`s. 6(4)` one-month inclusive day span `oneMonthSpanDays` (derive from a concrete
notice date via `oneMonthNoticeSpanDays anchor`; spans `28` to `32` inclusive
days depending on the calendar anchor):
- Probation `.firstMonth`: `some 0` (`ss. 6(3)(a), 6(3A)(a)` override agreed notice).
- Probation `.afterFirstMonth`: `some 7` if silent (`s. 6(3)(b)`), else
  `some (max d 7)` (`s. 6(3A)(b)`).
- Outside probation:
  - `.continuousDeemedMonthlyS5_1` or `.nonContinuousDeemedMonthlyS5_2`, `none`:
    `some oneMonthSpanDays` (`s. 6(2)(a)`).
  - `.continuousDeemedMonthlyS5_1` or `.nonContinuousDeemedMonthlyS5_2`, `some d`:
    `some (max d 7)` (`s. 6(2)(b)`).
  - `.continuousOther`, `some d`: `some (max d 7)` (`s. 6(2)(c)` continuous floor).
  - `.continuousOther`, `none`: `none` (no statutory default outside `s. 5`).
  - `.nonContinuousOther`: `none` when unagreed or `some 0`; otherwise `some d`
    (`s. 6(2)(c)` without the continuous-contract 7-day floor).
Scopes out `ss. 6(2A)–(2B)` exclusions of statutory annual and maternity leave from notice. -/
def minimumNoticeDays (p : ContractProfile) (oneMonthSpanDays : Nat) : Option Nat :=
  match p.probation with
  | .firstMonth => some 0
  | .afterFirstMonth =>
    match p.agreedNoticeDays with
    | none => some 7
    | some d => some (max d 7)
  | .none =>
    match p.kind, p.agreedNoticeDays with
    | .continuousDeemedMonthlyS5_1, none => some oneMonthSpanDays
    | .nonContinuousDeemedMonthlyS5_2, none => some oneMonthSpanDays
    | .continuousDeemedMonthlyS5_1, some d => some (max d 7)
    | .nonContinuousDeemedMonthlyS5_2, some d => some (max d 7)
    | .continuousOther, none => none
    | .continuousOther, some d => some (max d 7)
    | .nonContinuousOther, none => none
    | .nonContinuousOther, some d => if d = 0 then none else some d

/-- Minimum statutory notice days computed directly from a concrete civil notice
date `anchor` (`YYYYMMDD`) via `oneMonthNoticeSpanDays`. -/
def minimumNoticeDaysAtAnchor (p : ContractProfile) (anchor : Nat) : Option Nat :=
  (oneMonthNoticeSpanDays anchor).bind (minimumNoticeDays p)

/-- Employer termination gate under `Cap. 57` (`ss. 5, 6, 7, 9`).
Assumes the worker is an employee covered by `ss. 2(1), 4`.
Scopes out independent statutory dismissal bars including `ss. 15, 33(4B)` and
leave-in-notice exclusions under `ss. 6(2A)–(2B)`.
`s. 9` summary dismissal is employer-only (contrast `s. 10` for employees) and
requires `p.legallyQualifyingS9Ground.isSome`.
Per `Cap. 59 s. 6BA(19)`, `cap59Cease5b` (`s. 6BA(5)(b)` cessation) does not
confer an independent termination right or alter the `Cap. 57` gate result.
Returns `false` on `noticeOrPILON` when `minimumNoticeDays` is `none`. -/
def employerCap57Gate
    (p : ContractProfile) (oneMonthSpanDays : Nat) (m : TerminationMode)
    (_cap59Cease5b : Bool) : Bool :=
  match m with
  | .noticeOrPILON days =>
    match minimumNoticeDays p oneMonthSpanDays with
    | some required => decide (required ≤ days)
    | none => false
  | .summaryDismissalS9 => p.legallyQualifyingS9Ground.isSome

/-- Anchor-dated employer termination gate computing the `s. 6(4)` one-month
span directly from `anchor` (`YYYYMMDD`). -/
def employerCap57GateAtAnchor
    (p : ContractProfile) (anchor : Nat) (m : TerminationMode)
    (cap59Cease5b : Bool) : Option Bool :=
  (oneMonthNoticeSpanDays anchor).map fun span =>
    employerCap57Gate p span m cap59Cease5b

theorem cap59_6ba19_neutral
    (p : ContractProfile) (span : Nat) (m : TerminationMode) (cap59Cease5b : Bool) :
    employerCap57Gate p span m cap59Cease5b = employerCap57Gate p span m false := rfl

/-- Under `Cap. 57 s. 5(2)` and `s. 6(4)`, a non-continuous contract proved to
last more than a month without written evidence signed by all parties is deemed
monthly (`classifyContractS5 false false true false = .nonContinuousDeemedMonthlyS5_2`),
and notice given on `30 April 2026` (`20260430`) runs through `31 May 2026`
(`20260531`), requiring `32` inclusive days (or at least `7` days if a shorter
period was agreed under `s. 6(2)(b)`). -/
theorem non_continuous_s5_2_april_30_2026_32_days :
    classifyContractS5 false false true false = .nonContinuousDeemedMonthlyS5_2 ∧
    oneMonthNoticeEnd 20260430 = some 20260531 ∧
    oneMonthNoticeSpanDays 20260430 = some 32 ∧
    minimumNoticeDaysAtAnchor ⟨.nonContinuousDeemedMonthlyS5_2, .none, none, none⟩ 20260430 =
      some 32 ∧
    minimumNoticeDaysAtAnchor ⟨.nonContinuousDeemedMonthlyS5_2, .none, some 3, none⟩ 20260430 =
      some 7 ∧
    employerCap57GateAtAnchor ⟨.nonContinuousDeemedMonthlyS5_2, .none, none, none⟩
      20260430 (.noticeOrPILON 31) false = some false ∧
    employerCap57GateAtAnchor ⟨.nonContinuousDeemedMonthlyS5_2, .none, none, none⟩
      20260430 (.noticeOrPILON 32) false = some true := by
  decide +kernel

theorem first_month_probation_overrides_agreed
    (k : ContractKind) (d : Nat) (ground : Option SummaryGround9) (span : Nat) :
    minimumNoticeDays ⟨k, .firstMonth, some d, ground⟩ span = some 0 := rfl

theorem after_first_month_seven_day_floor
    (k : ContractKind) (agreed : Option Nat) (ground : Option SummaryGround9) (span : Nat) :
    ∃ n, minimumNoticeDays ⟨k, .afterFirstMonth, agreed, ground⟩ span = some n ∧ 7 ≤ n := by
  cases agreed with
  | none => exact ⟨7, rfl, Nat.le_refl 7⟩
  | some d => exact ⟨max d 7, rfl, Nat.le_max_right d 7⟩

theorem s5_deemed_or_continuous_agreed_seven_day_floor
    (k : ContractKind)
    (hk : k = .continuousDeemedMonthlyS5_1 ∨
          k = .nonContinuousDeemedMonthlyS5_2 ∨
          k = .continuousOther)
    (d : Nat) (ground : Option SummaryGround9) (span : Nat) :
    ∃ n, minimumNoticeDays ⟨k, .none, some d, ground⟩ span = some n ∧ 7 ≤ n := by
  rcases hk with rfl | rfl | rfl <;> exact ⟨max d 7, rfl, Nat.le_max_right d 7⟩

theorem non_continuous_other_no_zero_leak
    (agreed : Option Nat) (ground : Option SummaryGround9) (span : Nat) :
    minimumNoticeDays ⟨.nonContinuousOther, .none, agreed, ground⟩ span ≠ some 0 := by
  cases agreed with
  | none => simp [minimumNoticeDays]
  | some d =>
    by_cases hd : d = 0 <;> simp [minimumNoticeDays, hd]

theorem unagreed_non_s5_no_statutory_default
    (k : ContractKind) (hk : k = .continuousOther ∨ k = .nonContinuousOther)
    (ground : Option SummaryGround9) (span : Nat) :
    minimumNoticeDays ⟨k, .none, none, ground⟩ span = none := by
  rcases hk with rfl | rfl <;> rfl

theorem unagreed_non_s5_notice_gate_false
    (k : ContractKind) (hk : k = .continuousOther ∨ k = .nonContinuousOther)
    (ground : Option SummaryGround9) (span days : Nat) (cap59Cease5b : Bool) :
    employerCap57Gate ⟨k, .none, none, ground⟩ span (.noticeOrPILON days) cap59Cease5b = false := by
  rcases hk with rfl | rfl <;> rfl

/-! ## Sections 31B, 31C(1), 31D(1)(b), 31R, 31RA, 31S(1), and 31T(1)(b) · severance vs long service payment · 遣散費與長期服務金（不重複申領）

Paraphrased bilingual summaries and bilingual construction note (`Cap. 57`,
`Employment Ordinance` / 《僱傭條例》, 14 May 2026 edition; `57.json.gz` not in
`contribute/sample/` — verify full text at
https://www.elegislation.gov.hk/hk/cap57!en and
https://www.elegislation.gov.hk/hk/cap57!zh-Hant-HK):
- `Cap. 57 s. 31B` (General provisions as to right to severance payment / 關於領取遣散費權利的一般條文): paraphrased — confers severance payment entitlement after not less than 24 months of continuous employment on dismissal by reason of redundancy or lay-off. 「（撮要，非原文）訂明受僱於連續性合約不少於24個月的僱員因裁員遭解僱或被停工時的遣散費權利。」
- `Cap. 57 ss. 31C(1), 31S(1)` (General exclusions from right to severance payment / long service payment by reason of dismissal / 因遭解僱而喪失領取遣散費／長期服務金權利的一般情況, as amended by the *Employment (Amendment) (No. 2) Ordinance 2000*, `Ord. No. 51 of 2000`, `ss. 3, 5`, effective `7 July 2000`; https://www.elegislation.gov.hk/hk/cap57/s31C and https://www.elegislation.gov.hk/hk/cap57/s31S):
  - Authority and pre-2000 contrast: prior to `Ord. No. 51 of 2000`, `ss. 31C(1)`
    and `31S(1)` excluded entitlement whenever the employer *was entitled* to
    terminate without notice under `s. 9`, even if the employer dismissed with
    notice or payment in lieu. `Ord. No. 51 of 2000 ss. 3, 5` replaced that rule
    in the English text so forfeiture requires **both** (1) that the employer is
    legally *so entitled* by reason of the employee's conduct under `s. 9`
    (`employerEntitledUnderS9`), **and** (2) that the employer actually
    *terminates* the contract without notice or payment in lieu in accordance
    with `s. 9` (`employerUsedS9WithoutNoticeOrPILON`). Neither a purported
    summary dismissal lacking a legally qualifying `s. 9` ground (`false, true`)
    nor a dismissal on notice or PILON despite an unexercised `s. 9` entitlement
    (`true, false`) satisfies both limbs of the English text.
  - **Remaining bilingual question (`Cap. 1 s. 10B`, https://www.elegislation.gov.hk/hk/cap1/s10B):**
    In the Chinese authentic text of `ss. 31C(1)` and `31S(1)`, `有權` (*is
    entitled to*) precedes the entire verb phrase modifying summary termination
    (`不給予通知或代通知金而終止其僱傭合約`). Read with the `51 of 2000 ss. 3, 5`
    amendment purpose and the English finite verb (*"being so entitled ...
    terminates ... without notice or payment in lieu"*), `而終止其僱傭合約`
    requires actual summary termination under `s. 9`; however, read in Chinese
    isolation, the syntactic scope of `有權` leaves a visible textual question
    whether `有權[不給予通知或代通知金而終止其僱傭合約]` on a dismissal could be
    argued to cover an unexercised `s. 9` entitlement. `screenS31Forfeiture`
    therefore keeps `.entitledButDismissedWithNoticeOrPILONBilingualQuestion`
    explicitly distinct rather than erasing the `(true, false)` state.
  「（撮要及雙語註記，非原文）經《2000年僱傭(修訂)(第2號)條例》（2000年第51號第3及5條）修訂後，英文文本明確要求僱主既按第9條享有即時解僱權限（`employerEntitledUnderS9`），且實際不給予通知或代通知金而按第9條終止合約（`employerUsedS9WithoutNoticeOrPILON`）；惟中文文本中『有權』置於『不給予通知或代通知金而終止其僱傭合約』之前，按《釋義及通則條例》（第1章）第10B條對照兩文時，『有權』的語法轄域仍留有可見的雙語文本問題，故本模型以 `screenS31Forfeiture` 顯式保留 `(true, false)` 狀態。」
- `Cap. 57 s. 31D(1)(b)` (Dismissal by employer / 僱主解僱): paraphrased — treats expiry of a fixed-term contract without renewal (for redundancy) as a deemed dismissal for severance payment purposes. 「（撮要，非原文）訂明定期合約屆滿不獲續約（因裁員）就遣散費而言視為遭僱主解僱。」
- `Cap. 57 s. 31R` (General provisions as to employee's right to long service payment / 僱員領取長期服務金權利的一般條文): paraphrased — confers long service payment entitlement after not less than 5 years (60 months) of continuous employment on qualifying dismissal (where not entitled to severance payment), fixed-term expiry without renewal, resignation on certified ill health, or resignation at age 65 or over. 「（撮要，非原文）訂明受僱於連續性合約不少於5年（60個月）的僱員在合資格解僱（且無權領取遣散費）、定期合約屆滿不獲續約、經證明永久不適合工作而辭職或年滿65歲辭職時的長期服務金權利。」
- `Cap. 57 s. 31RA` (Death of employee / 僱員死亡): paraphrased — provides long service payment on the death of an employee after not less than 5 years (60 months) of continuous employment. 「（撮要，非原文）訂明連續受僱不少於5年（60個月）的僱員死亡時須支付長期服務金。」
- `Cap. 57 s. 31T(1)(b)` (Dismissal by employer / 僱主解僱): paraphrased — treats expiry of a fixed-term contract without renewal (non-redundancy) as a deemed dismissal for long service payment purposes. 「（撮要，非原文）訂明定期合約屆滿不獲續約（非因裁員）就長期服務金而言視為遭僱主解僱。」
- Scoped out of Parts VA/VB predicates: renewal/re-engagement offers and related exclusions (`ss. 31C(2)–(5), 31S(2)–(6)`) and lay-off/notice-of-claim mechanics (`ss. 31E–31G`). 「（撮要，非原文）本模型不涵蓋續約／重新聘用要約及相關豁免條文（第31C(2)–(5)、31S(2)–(6)條）以及停工定義與申索通知程序（第31E–31G條）。」
-/

/-- Mutually exclusive separation events for `Cap. 57` Parts VA and VB. -/
inductive SeparationEvent where
  | redundancy31B
  | layOff31B
  | fixedTermExpiryRedundancy
  | dismissalOther
  | death31RA
  | resignationAge65Plus
  | resignationIllHealth
  | fixedTermExpiryNonRedundancy
  deriving Repr, DecidableEq

/-- Caller-supplied facts for severance payment and long service payment checks,
separating the employer's legal entitlement under `Cap. 57 s. 9` from whether
the employer actually exercised `s. 9` summary dismissal without notice or PILON. -/
structure BenefitFacts where
  continuousMonths : Nat
  event : SeparationEvent
  /-- Whether the employee's conduct gave the employer a *legally qualifying*
  entitlement to terminate without notice under `Cap. 57 s. 9(1)` (not barred
  by `s. 9(2)`). -/
  employerEntitledUnderS9 : Bool
  /-- Whether the employer actually terminated the contract *without notice or
  payment in lieu* in accordance with `Cap. 57 s. 9` (false when the employer
  instead terminated on notice under `s. 6` or with payment in lieu under `s. 7`). -/
  employerUsedS9WithoutNoticeOrPILON : Bool
  deriving Repr, DecidableEq

/-- Four-way diagnostic status for `Cap. 57 ss. 31C(1), 31S(1)` keeping the
`(employerEntitledUnderS9 = true, employerUsedS9WithoutNoticeOrPILON = false)`
bilingual question explicitly visible. -/
inductive S31ForfeitureScreen where
  | eventOutsideDismissalForfeiture
  | noQualifyingS9Entitlement
  | entitledAndExercisedS9Forfeited
  | entitledButDismissedWithNoticeOrPILONBilingualQuestion
  deriving Repr, DecidableEq

/-- Screens `Cap. 57 s. 31C(1)` (`redundancy31B`) or `s. 31S(1)` (`dismissalOther`),
distinguishing absent `s. 9` entitlement, exercised `s. 9` forfeiture, and
unexercised `s. 9` entitlement on a notice/PILON dismissal. -/
def screenS31Forfeiture (f : BenefitFacts) : S31ForfeitureScreen :=
  match f.event with
  | .redundancy31B | .dismissalOther =>
    if !f.employerEntitledUnderS9 then .noQualifyingS9Entitlement
    else if f.employerUsedS9WithoutNoticeOrPILON then .entitledAndExercisedS9Forfeited
    else .entitledButDismissedWithNoticeOrPILONBilingualQuestion
  | _ => .eventOutsideDismissalForfeiture

/-- Qualifying severance payment event under `Cap. 57 ss. 31B(1), 31D(1)(b)`. -/
def isSeveranceEvent (e : SeparationEvent) : Bool :=
  match e with
  | .redundancy31B | .layOff31B | .fixedTermExpiryRedundancy => true
  | _ => false

/-- Qualifying long service payment event under `Cap. 57 ss. 31R(1), 31RA, 31T(1)(b)`. -/
def isLongServiceEvent (e : SeparationEvent) : Bool :=
  match e with
  | .dismissalOther | .death31RA | .resignationAge65Plus
  | .resignationIllHealth | .fixedTermExpiryNonRedundancy => true
  | _ => false

/-- `Cap. 57 s. 31C(1)` dismissal forfeiture under the post-`51 of 2000 s. 3`
reconciled reading: requires *both* `employerEntitledUnderS9` and
`employerUsedS9WithoutNoticeOrPILON` on `redundancy31B`. (Use
`screenS31Forfeiture` to inspect the Chinese `有權`-scope question when
`employerEntitledUnderS9 = true` and `employerUsedS9WithoutNoticeOrPILON = false`.) -/
def forfeitedByS31C1 (f : BenefitFacts) : Bool :=
  match f.event with
  | .redundancy31B => f.employerEntitledUnderS9 && f.employerUsedS9WithoutNoticeOrPILON
  | _ => false

/-- `Cap. 57 s. 31S(1)` dismissal forfeiture under the post-`51 of 2000 s. 5`
reconciled reading: requires *both* `employerEntitledUnderS9` and
`employerUsedS9WithoutNoticeOrPILON` on `dismissalOther`. Does not apply to
`death31RA`, `resignationAge65Plus`, `resignationIllHealth`, `layOff31B`, or
effluxion-of-time expiries (`s. 31D(1)(b)` / `s. 31T(1)(b)`). -/
def forfeitedByS31S1 (f : BenefitFacts) : Bool :=
  match f.event with
  | .dismissalOther => f.employerEntitledUnderS9 && f.employerUsedS9WithoutNoticeOrPILON
  | _ => false

/-- Entitlement to severance payment under `Cap. 57 ss. 31B, 31C(1), 31D(1)(b)`.
Scopes out `ss. 31C(2)–(5), 31E–31G`. -/
def entitledSeverance31B (f : BenefitFacts) : Prop :=
  24 ≤ f.continuousMonths ∧
  isSeveranceEvent f.event = true ∧
  forfeitedByS31C1 f = false

/-- Entitlement to long service payment under `Cap. 57 ss. 31R, 31RA, 31S(1), 31T(1)(b)`,
with explicit mutual exclusion against `entitledSeverance31B`.
Scopes out `ss. 31S(2)–(6)`. -/
def entitledLongService31R (f : BenefitFacts) : Prop :=
  60 ≤ f.continuousMonths ∧
  isLongServiceEvent f.event = true ∧
  ¬ entitledSeverance31B f ∧
  forfeitedByS31S1 f = false

instance instDecidableEntitledSeverance31B (f : BenefitFacts) :
    Decidable (entitledSeverance31B f) := by
  unfold entitledSeverance31B
  infer_instance

instance instDecidableEntitledLongService31R (f : BenefitFacts) :
    Decidable (entitledLongService31R f) := by
  unfold entitledLongService31R
  infer_instance

inductive StatutoryPayment where
  | severance31B
  | longService31R
  | none
  deriving Repr, DecidableEq

/-- Combined statutory payment selector derived directly from
`entitledSeverance31B` and `entitledLongService31R`. -/
def statutoryPayment (f : BenefitFacts) : StatutoryPayment :=
  if entitledSeverance31B f then .severance31B
  else if entitledLongService31R f then .longService31R
  else .none

theorem severance_lsp_mutually_exclusive (f : BenefitFacts) :
    ¬ (entitledSeverance31B f ∧ entitledLongService31R f) := by
  rintro ⟨hs, hl⟩
  exact hl.2.2.1 hs

theorem severance_24_month_iff (f : BenefitFacts)
    (he : isSeveranceEvent f.event = true) (hns : forfeitedByS31C1 f = false) :
    entitledSeverance31B f ↔ 24 ≤ f.continuousMonths := by
  constructor
  · intro h; exact h.1
  · intro hm; exact ⟨hm, he, hns⟩

theorem lsp_60_month_iff (f : BenefitFacts)
    (he : isLongServiceEvent f.event = true) (hns : forfeitedByS31S1 f = false) :
    entitledLongService31R f ↔ 60 ≤ f.continuousMonths := by
  constructor
  · intro h; exact h.1
  · intro hm
    refine ⟨hm, he, ?_, hns⟩
    intro hs
    have hsev := hs.2.1
    cases he_ev : f.event <;>
      simp [isLongServiceEvent, he_ev] at he <;>
      simp [isSeveranceEvent, he_ev] at hsev

theorem s31c1_forfeiture_bars_severance (f : BenefitFacts)
    (hf : forfeitedByS31C1 f = true) :
    ¬ entitledSeverance31B f := by
  intro hs
  have hnot := hs.2.2
  rw [hf] at hnot
  exact Bool.noConfusion hnot

theorem s31s1_forfeiture_bars_lsp (f : BenefitFacts)
    (hf : forfeitedByS31S1 f = true) :
    ¬ entitledLongService31R f := by
  intro hl
  have hnot := hl.2.2.2
  rw [hf] at hnot
  exact Bool.noConfusion hnot

/-- Distinguishes (1) wrongful summary dismissal lacking a legally qualifying
`s. 9` ground (`false, true` -> not forfeited), (2) `s. 9` entitlement not used
because dismissal occurred on notice or PILON (`true, false` -> not forfeited
under the `51 of 2000` English text while flagged as
`.entitledButDismissedWithNoticeOrPILONBilingualQuestion`), and (3) `s. 9`
entitlement actually exercised without notice or PILON (`true, true` -> forfeited). -/
theorem s9_entitlement_distinguished_from_actual_use :
    forfeitedByS31C1 ⟨24, .redundancy31B, false, true⟩ = false ∧
    screenS31Forfeiture ⟨24, .redundancy31B, false, true⟩ = .noQualifyingS9Entitlement ∧
    forfeitedByS31C1 ⟨24, .redundancy31B, true, false⟩ = false ∧
    screenS31Forfeiture ⟨24, .redundancy31B, true, false⟩ =
      .entitledButDismissedWithNoticeOrPILONBilingualQuestion ∧
    forfeitedByS31C1 ⟨24, .redundancy31B, true, true⟩ = true ∧
    screenS31Forfeiture ⟨24, .redundancy31B, true, true⟩ = .entitledAndExercisedS9Forfeited ∧
    forfeitedByS31S1 ⟨60, .dismissalOther, false, true⟩ = false ∧
    forfeitedByS31S1 ⟨60, .dismissalOther, true, false⟩ = false ∧
    screenS31Forfeiture ⟨60, .dismissalOther, true, false⟩ =
      .entitledButDismissedWithNoticeOrPILONBilingualQuestion ∧
    forfeitedByS31S1 ⟨60, .dismissalOther, true, true⟩ = true := by
  decide

theorem s9_entitled_and_exercised_bars_both (months : Nat) :
    ¬ entitledSeverance31B ⟨months, .redundancy31B, true, true⟩ ∧
    ¬ entitledLongService31R ⟨months, .dismissalOther, true, true⟩ :=
  ⟨s31c1_forfeiture_bars_severance ⟨months, .redundancy31B, true, true⟩ rfl,
   s31s1_forfeiture_bars_lsp ⟨months, .dismissalOther, true, true⟩ rfl⟩

theorem non_dismissal_events_not_forfeited_by_s9 (months : Nat) (e : SeparationEvent)
    (ent used : Bool)
    (he : e = .death31RA ∨ e = .resignationAge65Plus ∨ e = .resignationIllHealth ∨
          e = .layOff31B ∨ e = .fixedTermExpiryRedundancy ∨ e = .fixedTermExpiryNonRedundancy) :
    forfeitedByS31C1 ⟨months, e, ent, used⟩ = false ∧
    forfeitedByS31S1 ⟨months, e, ent, used⟩ = false := by
  rcases he with rfl | rfl | rfl | rfl | rfl | rfl <;> exact ⟨rfl, rfl⟩

theorem s31s1_does_not_apply_to_death_or_age65 (months : Nat) (ent used : Bool) :
    forfeitedByS31S1 ⟨months, .death31RA, ent, used⟩ = false ∧
    forfeitedByS31S1 ⟨months, .resignationAge65Plus, ent, used⟩ = false :=
  ⟨rfl, rfl⟩

theorem death_and_age65_not_forfeited_by_s9 (months : Nat) (ent used : Bool)
    (hm : 60 ≤ months) :
    entitledLongService31R ⟨months, .death31RA, ent, used⟩ ∧
    entitledLongService31R ⟨months, .resignationAge65Plus, ent, used⟩ :=
  ⟨⟨hm, rfl, fun h => Bool.noConfusion h.2.1, rfl⟩,
   ⟨hm, rfl, fun h => Bool.noConfusion h.2.1, rfl⟩⟩

theorem statutory_payment_eq_severance_iff (f : BenefitFacts) :
    statutoryPayment f = .severance31B ↔ entitledSeverance31B f := by
  unfold statutoryPayment
  by_cases hs : entitledSeverance31B f
  · simp [hs]
  · by_cases hl : entitledLongService31R f <;> simp [hs, hl]

theorem statutory_payment_eq_lsp_iff (f : BenefitFacts) :
    statutoryPayment f = .longService31R ↔ entitledLongService31R f := by
  unfold statutoryPayment
  by_cases hs : entitledSeverance31B f
  · simp [hs]
    intro hl
    exact hl.2.2.1 hs
  · by_cases hl : entitledLongService31R f <;> simp [hs, hl]

end HKLaw.EmploymentTermination
