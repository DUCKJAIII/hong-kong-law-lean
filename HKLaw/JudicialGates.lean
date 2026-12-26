import Std

/-!
# Judicial gates in Basic Law Chapter IV Section 4 · 基本法第四章第四節司法機關門檻

Models constitutional gates in Articles 82, 85, 86, 87, 89, 90(2), 92, and 96
of the Basic Law (`Cap. A101`, 1 July 1997 edition):
https://www.basiclaw.gov.hk/en/basiclaw/chapter4.html
https://www.basiclaw.gov.hk/tc/basiclaw/chapter4.html

All factual findings (inability, misbehaviour, fair-trial compliance, and
endorsement status) are supplied by the caller.

Official source: `Cap. A101` (1 July 1997 edition).
HKeL release: `a06088fd2679d2bf48262ac6`.
Credit: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK. The Government of the Hong Kong Special Administrative Region and relevant organisations retain intellectual property rights in the data.
HKeL links: https://www.elegislation.gov.hk/hk/capA101!en and https://www.elegislation.gov.hk/hk/capA101!zh-Hant-HK
-/

namespace HKLaw.JudicialGates

/-! ## Article 82 · final adjudication and invited common-law judges · 終審權及邀請其他普通法地區法官

Paired statutory text (`Article 82`, `Cap. A101`, `BL82`, 1 July 1997 edition):
- EN: "Article 82 The power of final adjudication of the Hong Kong Special
  Administrative Region shall be vested in the Court of Final Appeal of the
  Region, which may as required invite judges from other common law
  jurisdictions to sit on the Court of Final Appeal."
- ZH: 「第八十二條 香港特別行政區的終審權屬於香港特別行政區終審法院。終審法院可根據需要邀請其他
  普通法適用地區的法官參加審判。」
-/

structure CFAFacts where
  exercisingFinalAdjudication : Bool
  invitedJudgeFromOtherCommonLawJurisdiction : Bool
  invitedAsRequired : Bool
  deriving Repr, DecidableEq

def cfaInvitePermitted82 (f : CFAFacts) : Bool :=
  !f.invitedJudgeFromOtherCommonLawJurisdiction || f.invitedAsRequired

/-! ## Article 85 · judicial independence and immunity · 審判獨立與司法豁免

Paired statutory text (`Article 85`, `Cap. A101`, `BL85`, 1 July 1997 edition):
- EN: "Article 85 The courts of the Hong Kong Special Administrative Region
  shall exercise judicial power independently, free from any interference.
  Members of the judiciary shall be immune from legal action in the
  performance of their judicial functions."
- ZH: 「第八十五條 香港特別行政區法院獨立進行審判，不受任何干涉，司法人員履行審判職責的行為不受
  法律追究。」
-/

/-! ## Articles 86 and 87 · jury preservation and presumption of innocence · 陪審制度及無罪推定

Paired statutory text (`Article 86`, `Cap. A101`, `BL86`, 1 July 1997 edition):
- EN: "Article 86 The principle of trial by jury previously practised in Hong
  Kong shall be maintained."
- ZH: 「第八十六條 原在香港實行的陪審制度的原則予以保留。」

Paired statutory text (`Article 87`, `Cap. A101`, `BL87`, 1 July 1997 edition):
- EN: "Article 87 In criminal or civil proceedings in the Hong Kong Special
  Administrative Region, the principles previously applied in Hong Kong and
  the rights previously enjoyed by parties to proceedings shall be maintained.
  Anyone who is lawfully arrested shall have the right to a fair trial by the
  judicial organs without delay and shall be presumed innocent until convicted
  by the judicial organs."
- ZH: 「第八十七條 香港特別行政區的刑事訴訟和民事訴訟中保留原在香港適用的原則和當事人享有的權利。
  任何人在被合法拘捕後，享有盡早接受司法機關公正審判的權利，未經司法機關判罪之前均假定無罪。」
-/

structure CriminalTrialFacts87 where
  fairTrialWithoutDelay : Bool
  presumedInnocent : Bool
  alreadyConvicted : Bool
  deriving Repr, DecidableEq

/-- Under Article 87(2), an accused person is presumed innocent until convicted
by the judicial organs. -/
def presumptionRespected87 (f : CriminalTrialFacts87) : Bool :=
  f.alreadyConvicted || f.presumedInnocent

theorem criminal87_presumption_until_convicted :
    presumptionRespected87 ⟨true, false, false⟩ = false ∧
    presumptionRespected87 ⟨true, true, false⟩ = true ∧
    presumptionRespected87 ⟨true, false, true⟩ = true := by
  decide

/-! ## Article 89 · removal of judges and the Chief Justice · 法官及終審法院首席法官免職

Paired statutory text (`Article 89`, `Cap. A101`, `BL89`, 1 July 1997 edition):
- EN: "Article 89 A judge of a court of the Hong Kong Special Administrative
  Region may only be removed for inability to discharge his or her duties, or
  for misbehaviour, by the Chief Executive on the recommendation of a tribunal
  appointed by the Chief Justice of the Court of Final Appeal and consisting
  of not fewer than three local judges. The Chief Justice of the Court of
  Final Appeal of the Hong Kong Special Administrative Region may be
  investigated only for inability to discharge his or her duties, or for
  misbehaviour, by a tribunal appointed by the Chief Executive and consisting
  of not fewer than five local judges and may be removed by the Chief
  Executive on the recommendation of the tribunal and in accordance with the
  procedures prescribed in this Law."
- ZH: 「第八十九條 香港特別行政區法院的法官只有在無力履行職責或行為不檢的情況下，行政長官才可根
  據終審法院首席法官任命的不少於三名當地法官組成的審議庭的建議，予以免職。 香港特別行政區
  終審法院的首席法官只有在無力履行職責或行為不檢的情況下，行政長官才可任命不少於五名當地法
  官組成的審議庭進行審議，並可根據其建議，依照本法規定的程序，予以免職。」
-/

inductive JudgeRole where
  | judge
  | chiefJustice
  deriving Repr, DecidableEq

inductive RemovalGround where
  | inabilityToDischargeDuties
  | misbehaviour
  | otherOrNone
  deriving Repr, DecidableEq

structure RemovalFacts89 where
  role : JudgeRole
  ground : RemovalGround
  localJudgesOnTribunal : Nat
  recommendedByTribunal : Bool
  chiefExecutiveActs : Bool
  deriving Repr, DecidableEq

def requiredLocalJudges89 : JudgeRole → Nat
  | .judge => 3
  | .chiefJustice => 5

def mayRemoveJudge89 (f : RemovalFacts89) : Bool :=
  let validGround := match f.ground with
    | .inabilityToDischargeDuties | .misbehaviour => true
    | .otherOrNone => false
  validGround &&
  decide (requiredLocalJudges89 f.role ≤ f.localJudgesOnTribunal) &&
  f.recommendedByTribunal &&
  f.chiefExecutiveActs

/-- A 3-local-judge tribunal satisfies the threshold for a judge but cannot
remove the Chief Justice, who requires at least 5 local judges under Art. 89(2). -/
theorem removal89_tribunal_size_distinction :
    mayRemoveJudge89 ⟨.judge, .misbehaviour, 3, true, true⟩ = true ∧
    mayRemoveJudge89 ⟨.chiefJustice, .misbehaviour, 3, true, true⟩ = false ∧
    mayRemoveJudge89 ⟨.chiefJustice, .misbehaviour, 4, true, true⟩ = false ∧
    mayRemoveJudge89 ⟨.chiefJustice, .misbehaviour, 5, true, true⟩ = true ∧
    mayRemoveJudge89 ⟨.judge, .otherOrNone, 5, true, true⟩ = false := by
  decide

/-! ## Article 90(2) · LegCo endorsement and NPCSC report for senior judges · 高級法官任免徵得立法會同意及報備案

Paired statutory text (`Article 90`, `Cap. A101`, `BL90`, 1 July 1997 edition):
- EN: "Article 90 The Chief Justice of the Court of Final Appeal and the Chief
  Judge of the High Court of the Hong Kong Special Administrative Region shall
  be Chinese citizens who are permanent residents of the Region with no right
  of abode in any foreign country. In the case of the appointment or removal
  of judges of the Court of Final Appeal and the Chief Judge of the High Court
  of the Hong Kong Special Administrative Region, the Chief Executive shall,
  in addition to following the procedures prescribed in Articles 88 and 89 of
  this Law, obtain the endorsement of the Legislative Council and report such
  appointment or removal to the Standing Committee of the National People’s
  Congress for the record."
- ZH: 「第九十條 香港特別行政區終審法院和高等法院的首席法官，應由在外國無居留權的香港特別行政區
  永久性居民中的中國公民擔任。 除本法第八十八條和第八十九條規定的程序外，香港特別行政區終
  審法院的法官和高等法院首席法官的任命或免職，還須由行政長官徵得立法會同意，並報全國人民代
  表大會常務委員會備案。」
-/

structure SeniorJudgeAppointment90 where
  recommendedByIndependentCommission : Bool
  appointedByCE : Bool
  endorsedByLegCo : Bool
  reportedToNPCSC : Bool
  deriving Repr, DecidableEq

def seniorAppointmentComplete90 (a : SeniorJudgeAppointment90) : Bool :=
  a.recommendedByIndependentCommission && a.appointedByCE &&
  a.endorsedByLegCo && a.reportedToNPCSC

theorem appointment90_requires_endorsement_and_report :
    seniorAppointmentComplete90 ⟨true, true, false, true⟩ = false ∧
    seniorAppointmentComplete90 ⟨true, true, true, false⟩ = false ∧
    seniorAppointmentComplete90 ⟨true, true, true, true⟩ = true := by
  decide

/-! ## Article 92 · judicial selection and recruitment · 法官選用與聘用

Paired statutory text (`Article 92`, `Cap. A101`, `BL92`, 1 July 1997 edition):
- EN: "Article 92 Judges and other members of the judiciary of the Hong Kong
  Special Administrative Region shall be chosen on the basis of their judicial
  and professional qualities and may be recruited from other common law
  jurisdictions."
- ZH: 「第九十二條 香港特別行政區的法官和其他司法人員，應根據其本人的司法和專業才能選用，並可從
  其他普通法適用地區聘用。」
-/

/-! ## Article 96 · reciprocal juridical assistance · 司法互助安排

Paired statutory text (`Article 96`, `Cap. A101`, `BL96`, 1 July 1997 edition):
- EN: "Article 96 With the assistance or authorization of the Central People’s
  Government, the Government of the Hong Kong Special Administrative Region
  may make appropriate arrangements with foreign states for reciprocal
  juridical assistance."
- ZH: 「第九十六條 在中央人民政府協助或授權下，香港特別行政區政府可與外國就司法互助關係作出適當
  安排。」
-/

def juridicalAssistance96 (cpgAssistanceOrAuthorization : Bool) (appropriateArrangement : Bool) : Bool :=
  cpgAssistanceOrAuthorization && appropriateArrangement

/-- Removal tribunal sizing cannot be collapsed into a single uniform judge
count without losing the Article 89(2) Chief Justice threshold. -/
theorem judicial_gates_non_collapsible :
    ¬ ∃ threshold : Nat,
      ∀ r : JudgeRole, threshold ≤ 3 ↔ requiredLocalJudges89 r ≤ 3 := by
  rintro ⟨t, h⟩
  have h1 : t ≤ 3 := (h .judge).mpr (by decide)
  have h2 : requiredLocalJudges89 .chiefJustice ≤ 3 := (h .chiefJustice).mp h1
  exact (by decide : ¬ (requiredLocalJudges89 .chiefJustice ≤ 3)) h2

end HKLaw.JudicialGates
