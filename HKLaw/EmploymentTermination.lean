import Std

/-!
# Employment Ordinance termination and statutory payment gates · 僱傭條例終止合約與法定款項

Models `Cap. 57` (`ss. 6, 7, 9, 31B, 31R`) termination routes and statutory
benefit thresholds, plus the explicit interface with `Cap. 59 s. 6BA(19)`.
https://www.elegislation.gov.hk/hk/cap57/s6
https://www.elegislation.gov.hk/hk/cap57/s9
https://www.elegislation.gov.hk/hk/cap59/s6BA

All factual determinations (continuous contract, probation, misconduct/cause,
and redundancy) are supplied explicitly by the caller.

Source note: `Cap. 57` (`Employment Ordinance` / 《僱傭條例》, 14 May 2026
edition per `contribute/catalogue.json.gz`) is not bundled in
`contribute/sample/`, so the `Cap. 57` entries below are paraphrased
bilingual summaries (per `STYLE.md`) with official HKeL chapter links:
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

/-! ## Sections 6–7 and 9 · notice, PILON, summary dismissal, and Cap. 59 s. 6BA(19) · 通知、代通知金、即時解僱及第59章第6BA(19)條

Paraphrased bilingual summaries (Cap. 57, `Employment Ordinance` / 《僱傭條例》,
14 May 2026 edition; `57.json.gz` not in `contribute/sample/` — verify full text at
https://www.elegislation.gov.hk/hk/cap57!en and
https://www.elegislation.gov.hk/hk/cap57!zh-Hant-HK):
- `Cap. 57 s. 6` (Termination of contract by notice / 以通知終止合約的情況): paraphrased — sets notice rules for termination by either party, including no notice in the first month of probation, agreed notice or at least 7 days thereafter, and the default 1-month notice for continuous contracts where no period is agreed. 「（撮要，非原文）規管以通知終止合約，包括試用期首月無須通知、其後按協議或不少於7日通知，及連續性合約無約定時預設1個月通知。」
- `Cap. 57 s. 7` (Termination of contract by payment in lieu of notice / 以代通知金終止合約的情況): paraphrased — permits either party to terminate without waiting out the notice period by paying wages equivalent to the notice period. 「（撮要，非原文）容許一方支付相當於通知期工資的代通知金以即時終止合約。」
- `Cap. 57 s. 9` (Termination of contract without notice by employer / 僱主不給予通知而終止合約的情況): paraphrased — permits summary dismissal without notice or payment in lieu on specified grounds such as wilful disobedience, misconduct, fraud/dishonesty, habitual neglect of duty, or other common-law grounds. 「（撮要，非原文）容許僱主在故意不服從合法合理命令、行為不當、欺詐或不忠實、慣常疏忽職責或其他普通法理由下無須通知或代通知金而終止合約。」

Paired statutory text (`Cap. 59 s. 6BA(19)`, `Cap. 59`, `s6BA_19`, 28 April 2023 edition):
- EN: "(19) For the avoidance of doubt, it is hereby declared that subsection
  (5)(b) shall not operate to entitle an employer to terminate the contract of
  employment of an employee otherwise than in accordance with the provisions
  of the Employment Ordinance (Cap. 57) in the case of an employee within the
  meaning of section 2(1) of that Ordinance."
- ZH: 「(19) 為免生疑問，現宣布：就《僱傭條例》(第57章)第2(1)條所指的僱員而言，除按
  照該條例的條文外，第(5)(b)款的施行並不令任何僱主有權終止任何僱員的僱傭合約。」
-/

inductive TerminationMode where
  | noticeOrPILON (daysGiven : Nat)
  | summaryDismissal
  | cap59Subsection5bAlone
  deriving Repr, DecidableEq

inductive SummaryGround9 where
  | wilfulDisobedience
  | misconduct
  | fraudOrDishonesty
  | habitualNeglect
  | commonLawGround
  deriving Repr, DecidableEq

structure ContractProfile where
  continuousContract : Bool
  onProbation : Bool
  completedMonths : Nat
  agreedNoticeDays : Option Nat
  summaryGround : Option SummaryGround9
  deriving Repr, DecidableEq

/-- Minimum statutory notice days under Cap. 57 s. 6 (simplified whole-day model:
1 month represented as 30 days where no agreed period is specified). -/
def minimumNoticeDays (p : ContractProfile) : Nat :=
  if p.onProbation then
    if p.completedMonths = 0 then 0
    else match p.agreedNoticeDays with
      | some d => max d 7
      | none => 7
  else if p.continuousContract then
    match p.agreedNoticeDays with
    | some d => max d 7
    | none => 30
  else
    p.agreedNoticeDays.getD 0

def lawfulTermination57 (p : ContractProfile) (m : TerminationMode) : Bool :=
  match m with
  | .noticeOrPILON days => decide (minimumNoticeDays p ≤ days)
  | .summaryDismissal => p.summaryGround.isSome
  | .cap59Subsection5bAlone => false

theorem cap59_6ba19_requires_cap57_route (p : ContractProfile) :
    lawfulTermination57 p .cap59Subsection5bAlone = false := rfl

theorem probation_and_continuous_boundaries :
    minimumNoticeDays ⟨true, true, 0, none, none⟩ = 0 ∧
    minimumNoticeDays ⟨true, true, 1, none, none⟩ = 7 ∧
    minimumNoticeDays ⟨true, true, 2, some 3, none⟩ = 7 ∧
    minimumNoticeDays ⟨true, false, 12, none, none⟩ = 30 ∧
    minimumNoticeDays ⟨true, false, 12, some 3, none⟩ = 7 ∧
    lawfulTermination57 ⟨true, false, 12, none, none⟩ (.noticeOrPILON 29) = false ∧
    lawfulTermination57 ⟨true, false, 12, none, none⟩ (.noticeOrPILON 30) = true ∧
    lawfulTermination57 ⟨true, false, 12, none, none⟩ .summaryDismissal = false ∧
    lawfulTermination57 ⟨true, false, 12, none, some .misconduct⟩ .summaryDismissal = true := by
  decide

/-! ## Sections 31B and 31R · severance vs long service payment (non-double-recovery) · 遣散費與長期服務金（不重複申領）

Paraphrased bilingual summaries (Cap. 57, `Employment Ordinance` / 《僱傭條例》,
14 May 2026 edition; `57.json.gz` not in `contribute/sample/` — verify full text at
https://www.elegislation.gov.hk/hk/cap57!en and
https://www.elegislation.gov.hk/hk/cap57!zh-Hant-HK):
- `Cap. 57 s. 31B` (General provisions as to right to severance payment / 關於領取遣散費權利的一般條文): paraphrased — sets entitlement to severance payment after not less than 24 months of continuous employment on dismissal by reason of redundancy or lay-off (excluding s. 9 summary dismissal). 「（撮要，非原文）訂明受僱於連續性合約不少於24個月的僱員因裁員遭解僱或被停工時的遣散費權利（第9條即時解僱除外）。」
- `Cap. 57 s. 31R` (General provisions as to employee's right to long service payment / 僱員領取長期服務金權利的一般條文): paraphrased — sets entitlement to long service payment after not less than 5 years (60 months) of continuous employment on qualifying events where severance payment does not apply and summary dismissal under s. 9 is not involved. 「（撮要，非原文）訂明受僱於連續性合約不少於5年（60個月）的僱員在合資格情況下（不屬遣散費及非第9條即時解僱）領取長期服務金的權利。」
-/

structure BenefitFacts where
  continuousMonths : Nat
  dismissedByReasonOfRedundancy : Bool
  qualifyingLSPEvent : Bool
  summaryDismissedUnderS9 : Bool
  deriving Repr, DecidableEq

inductive StatutoryPayment where
  | severance31B
  | longService31R
  | none
  deriving Repr, DecidableEq

/-- Simplified entitlement gate ensuring severance payment (≥ 24 months) and
long service payment (≥ 60 months) are mutually exclusive and excluded on s. 9
summary dismissal. -/
def statutoryPayment (f : BenefitFacts) : StatutoryPayment :=
  if f.summaryDismissedUnderS9 then .none
  else if f.dismissedByReasonOfRedundancy && decide (24 ≤ f.continuousMonths) then .severance31B
  else if f.qualifyingLSPEvent && decide (60 ≤ f.continuousMonths) then .longService31R
  else .none

theorem no_double_recovery_and_s9_bar (f : BenefitFacts) :
    (f.summaryDismissedUnderS9 = true → statutoryPayment f = .none) ∧
    (statutoryPayment f = .severance31B → statutoryPayment f ≠ .longService31R) := by
  constructor
  · intro h; simp [statutoryPayment, h]
  · intro h; rw [h]; decide

theorem severance_lsp_thresholds :
    statutoryPayment ⟨23, true, false, false⟩ = .none ∧
    statutoryPayment ⟨24, true, false, false⟩ = .severance31B ∧
    statutoryPayment ⟨59, false, true, false⟩ = .none ∧
    statutoryPayment ⟨60, false, true, false⟩ = .longService31R ∧
    statutoryPayment ⟨60, true, true, false⟩ = .severance31B ∧
    statutoryPayment ⟨60, true, true, true⟩ = .none := by
  decide

end HKLaw.EmploymentTermination
