import HKLaw.Constitution

/-!
# Judicial gates in Basic Law Chapter IV Section 4 · 基本法第四章第四節司法機關門檻

Models constitutional gates in Articles 82, 87(2), 89, 90(2), and 96 of the
Basic Law (`Cap. A101`, 1 July 1997 edition), with Articles 85, 86, and 92
retained explicitly as source context only:
- https://www.basiclaw.gov.hk/en/basiclaw/chapter4.html
- https://www.basiclaw.gov.hk/tc/basiclaw/chapter4.html
- Legislative Council of the HKSAR, *A Companion to the History, Rules and
  Practices of the Legislative Council*, ch. 6, paras. 6.50–6.51:
  https://www.legco.gov.hk/general/english/procedur/companion/chapter_6/chapter_6.html

Reuses `HKLaw.Constitution.JudicialPost`, `needsEndorsement90`, and
`tribunalSize89` so senior-judge endorsement and tribunal sizing share one
canonical type across the Basic Law modules. All factual findings (lawful
arrest, inability, misbehaviour, fair-trial compliance, and LegCo endorsement)
are supplied explicitly by the caller.

Official source: `Cap. A101` (1 July 1997 edition).
HKeL release: `a06088fd2679d2bf48262ac6`.
Credit: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK. The Government of the Hong Kong Special Administrative Region and relevant organisations retain intellectual property rights in the data.
HKeL links: https://www.elegislation.gov.hk/hk/capA101!en and https://www.elegislation.gov.hk/hk/capA101!zh-Hant-HK
-/

namespace HKLaw.JudicialGates

open HKLaw.Constitution (JudicialPost needsEndorsement90 tribunalSize89)

/-! ## Article 82 · final adjudication and invited common-law judges · 終審權及邀請其他普通法地區法官

Paired statutory text (`Article 82`, `Cap. A101`, `BL82`, 1 July 1997 edition):
- EN: "Article 82 The power of final adjudication of the Hong Kong Special
  Administrative Region shall be vested in the Court of Final Appeal of the
  Region, which may as required invite judges from other common law
  jurisdictions to sit on the Court of Final Appeal."
- ZH: 「第八十二條 香港特別行政區的終審權屬於香港特別行政區終審法院。終審法院可根據需要邀請其他
  普通法適用地區的法官參加審判。」
-/

structure CFAInviteFacts82 where
  invitedAsRequired : Bool
  invitedJudgeFromOtherCommonLawJurisdiction : Bool
  deriving Repr, DecidableEq

/-- Under Article 82, inviting an external judge to sit on the Court of Final
Appeal requires *both* a need to invite (`as required`) *and* that the invitee
is a judge from another common-law jurisdiction. -/
def cfaInvitePermitted82 (f : CFAInviteFacts82) : Bool :=
  f.invitedAsRequired && f.invitedJudgeFromOtherCommonLawJurisdiction

theorem cfa82_requires_need_and_other_common_law_judge :
    cfaInvitePermitted82 ⟨true, true⟩ = true ∧
    cfaInvitePermitted82 ⟨true, false⟩ = false ∧
    cfaInvitePermitted82 ⟨false, true⟩ = false ∧
    cfaInvitePermitted82 ⟨false, false⟩ = false := by
  decide

/-! ## Articles 85 and 86 (source context only) · 審判獨立、司法豁免與陪審制度（僅列原文背景）

Source context only — unmodelled (`Article 85`, `Cap. A101`, `BL85`, 1 July 1997 edition):
- EN: "Article 85 The courts of the Hong Kong Special Administrative Region
  shall exercise judicial power independently, free from any interference.
  Members of the judiciary shall be immune from legal action in the
  performance of their judicial functions."
- ZH: 「第八十五條 香港特別行政區法院獨立進行審判，不受任何干涉，司法人員履行審判職責的行為不受
  法律追究。」

Source context only — unmodelled (`Article 86`, `Cap. A101`, `BL86`, 1 July 1997 edition):
- EN: "Article 86 The principle of trial by jury previously practised in Hong
  Kong shall be maintained."
- ZH: 「第八十六條 原在香港實行的陪審制度的原則予以保留。」

## Article 87(2) · lawful arrest, fair trial without delay, and charge-specific presumption of innocence · 合法拘捕後的公正審判及無罪推定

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

/-- Facts for the second paragraph of Article 87, explicitly tracking lawful
arrest and tying judicial conviction to the specific charge being checked
(rather than an unrelated prior conviction). -/
structure ArrestTrialFacts87_2 where
  lawfullyArrested : Bool
  fairTrialByJudicialOrgansWithoutDelay : Bool
  presumedInnocentOnCheckedCharge : Bool
  convictedByJudicialOrgansOnCheckedCharge : Bool
  unrelatedConvictionElsewhere : Bool
  deriving Repr, DecidableEq

/-- True when Article 87(2) is engaged by a lawful arrest. -/
def guaranteesEngaged87_2 (f : ArrestTrialFacts87_2) : Bool :=
  f.lawfullyArrested

/-- Under Article 87(2), once lawfully arrested, a person must receive a fair
trial by the judicial organs without delay and be presumed innocent on the
checked charge until convicted by the judicial organs on *that* charge. -/
def guaranteesRespected87_2 (f : ArrestTrialFacts87_2) : Bool :=
  !f.lawfullyArrested ||
    (f.fairTrialByJudicialOrgansWithoutDelay &&
      (f.convictedByJudicialOrgansOnCheckedCharge || f.presumedInnocentOnCheckedCharge))

theorem criminal87_2_lawful_arrest_and_charge_specific_conviction :
    guaranteesEngaged87_2 ⟨false, false, false, false, false⟩ = false ∧
    guaranteesEngaged87_2 ⟨true, true, true, false, false⟩ = true ∧
    guaranteesRespected87_2 ⟨true, true, false, false, true⟩ = false ∧
    guaranteesRespected87_2 ⟨true, false, true, false, false⟩ = false ∧
    guaranteesRespected87_2 ⟨true, true, true, false, false⟩ = true ∧
    guaranteesRespected87_2 ⟨true, true, false, true, false⟩ = true := by
  decide

/-! ## Articles 89 and 90(2) · tribunal appointer, size, LegCo endorsement, and NPCSC record reporting · 法官任免審議庭任命人、人數、立法會同意及報備案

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

Note on reporting for the record (`報全國人民代表大會常務委員會備案`):
See LegCo *Companion*, ch. 6, paras. 6.50–6.51
(https://www.legco.gov.hk/general/english/procedur/companion/chapter_6/chapter_6.html)
and compare Article 17(2) in `HKLaw.ConstitutionalReview`: Legislative Council
endorsement under Article 90(2) is a prerequisite to the Chief Executive's
appointment or removal of CFA judges and the Chief Judge of the High Court,
whereas reporting to the NPCSC *for the record* is a post-act constitutional
reporting obligation kept separate from the legal effect of the appointment or
removal itself.
-/

/-- Authority that appointed the Article 89 investigation tribunal. -/
inductive TribunalAppointer89 where
  | chiefJusticeCFA
  | chiefExecutive
  | otherAuthority
  deriving Repr, DecidableEq, BEq

/-- Under Article 89(1)–(2), the Chief Executive appoints the tribunal
investigating the Chief Justice of the CFA, while the Chief Justice of the CFA
appoints the tribunal for any other judge. -/
def expectedTribunalAppointer89 (post : JudicialPost) : TribunalAppointer89 :=
  if post == .chiefJustice then .chiefExecutive else .chiefJusticeCFA

inductive RemovalGround where
  | inabilityToDischargeDuties
  | misbehaviour
  | otherOrNone
  deriving Repr, DecidableEq

structure RemovalFacts89_90 where
  post : JudicialPost
  ground : RemovalGround
  tribunalAppointedBy : TribunalAppointer89
  localJudgesOnTribunal : Nat
  recommendedByTribunal : Bool
  endorsedByLegCo : Bool
  chiefExecutiveActs : Bool
  reportedToNPCSCForRecord : Bool
  deriving Repr, DecidableEq

/-- Legal validity gate for judicial removal under Articles 89 and 90(2),
checking the post-specific tribunal appointing authority, tribunal size
(`tribunalSize89`), ground, tribunal recommendation, LegCo endorsement where
`needsEndorsement90 post` holds, and Chief Executive action (kept separate from
post-removal NPCSC reporting for the record). -/
def mayRemoveJudge89_90 (f : RemovalFacts89_90) : Bool :=
  let validGround := match f.ground with
    | .inabilityToDischargeDuties | .misbehaviour => true
    | .otherOrNone => false
  validGround &&
  (f.tribunalAppointedBy == expectedTribunalAppointer89 f.post) &&
  tribunalSize89 f.post f.localJudgesOnTribunal &&
  f.recommendedByTribunal &&
  (!needsEndorsement90 f.post || f.endorsedByLegCo) &&
  f.chiefExecutiveActs

/-- Tracks whether the separate Article 90(2) duty to report a senior-judge
removal to the NPCSC for the record has been discharged. -/
def removalRecordReportSatisfied90 (f : RemovalFacts89_90) : Bool :=
  !needsEndorsement90 f.post || f.reportedToNPCSCForRecord

theorem removal89_90_checks_appointer_size_and_endorsement :
    mayRemoveJudge89_90 ⟨.otherJudge, .misbehaviour, .chiefJusticeCFA, 3, true, false, true, false⟩ = true ∧
    mayRemoveJudge89_90 ⟨.otherJudge, .misbehaviour, .chiefExecutive, 3, true, true, true, true⟩ = false ∧
    mayRemoveJudge89_90 ⟨.highCourtChiefJudge, .misbehaviour, .chiefJusticeCFA, 3, true, false, true, true⟩ = false ∧
    mayRemoveJudge89_90 ⟨.highCourtChiefJudge, .misbehaviour, .chiefJusticeCFA, 3, true, true, true, false⟩ = true ∧
    mayRemoveJudge89_90 ⟨.chiefJustice, .misbehaviour, .chiefJusticeCFA, 5, true, true, true, true⟩ = false ∧
    mayRemoveJudge89_90 ⟨.chiefJustice, .misbehaviour, .chiefExecutive, 4, true, true, true, true⟩ = false ∧
    mayRemoveJudge89_90 ⟨.chiefJustice, .misbehaviour, .chiefExecutive, 5, true, false, true, true⟩ = false ∧
    mayRemoveJudge89_90 ⟨.chiefJustice, .misbehaviour, .chiefExecutive, 5, true, true, true, false⟩ = true := by
  decide

structure JudicialAppointment88_90 where
  post : JudicialPost
  recommendedByIndependentCommission : Bool
  endorsedByLegCo : Bool
  appointedByCE : Bool
  reportedToNPCSCForRecord : Bool
  deriving Repr, DecidableEq

/-- Legal appointment gate under Articles 88 and 90(2): LegCo endorsement is
required iff `needsEndorsement90 a.post` holds (`chiefJustice`, `otherCFA`,
`highCourtChiefJudge`), while NPCSC reporting for the record is tracked
separately from legal appointment effect. -/
def appointmentEffective88_90 (a : JudicialAppointment88_90) : Bool :=
  a.recommendedByIndependentCommission &&
  (!needsEndorsement90 a.post || a.endorsedByLegCo) &&
  a.appointedByCE

/-- Tracks completion of the Article 90(2) report-for-the-record step for posts
covered by `needsEndorsement90`. -/
def appointmentRecordReportSatisfied90 (a : JudicialAppointment88_90) : Bool :=
  !needsEndorsement90 a.post || a.reportedToNPCSCForRecord

theorem appointment90_endorsement_by_post_and_record_separation
    (a : JudicialAppointment88_90) :
    appointmentEffective88_90 { a with reportedToNPCSCForRecord := false } =
      appointmentEffective88_90 { a with reportedToNPCSCForRecord := true } ∧
    appointmentEffective88_90 ⟨.otherCFA, true, false, true, true⟩ = false ∧
    appointmentEffective88_90 ⟨.otherCFA, true, true, true, false⟩ = true ∧
    appointmentEffective88_90 ⟨.otherJudge, true, false, true, false⟩ = true ∧
    appointmentRecordReportSatisfied90 ⟨.otherCFA, true, true, true, false⟩ = false ∧
    appointmentRecordReportSatisfied90 ⟨.otherCFA, true, true, true, true⟩ = true := by
  refine ⟨rfl, ?_⟩
  decide

/-! ## Article 92 (source context only) and Article 96 · 法官選用（僅列原文背景）與司法互助安排

Source context only — unmodelled (`Article 92`, `Cap. A101`, `BL92`, 1 July 1997 edition):
- EN: "Article 92 Judges and other members of the judiciary of the Hong Kong
  Special Administrative Region shall be chosen on the basis of their judicial
  and professional qualities and may be recruited from other common law
  jurisdictions."
- ZH: 「第九十二條 香港特別行政區的法官和其他司法人員，應根據其本人的司法和專業才能選用，並可從
  其他普通法適用地區聘用。」

Paired statutory text (`Article 96`, `Cap. A101`, `BL96`, 1 July 1997 edition):
- EN: "Article 96 With the assistance or authorization of the Central People’s
  Government, the Government of the Hong Kong Special Administrative Region
  may make appropriate arrangements with foreign states for reciprocal
  juridical assistance."
- ZH: 「第九十六條 在中央人民政府協助或授權下，香港特別行政區政府可與外國就司法互助關係作出適當
  安排。」
-/

def juridicalAssistance96
    (assistedByCPG authorizedByCPG foreignState appropriateArrangement : Bool) : Bool :=
  (assistedByCPG || authorizedByCPG) && foreignState && appropriateArrangement

/-- Removal tribunal verification cannot be collapsed into a single uniform
appointer-and-size rule across `JudicialPost` without losing the Article 89(2)
Chief Justice rules. -/
theorem judicial_gates_non_collapsible :
    ¬ ∃ uniform : TribunalAppointer89 × Nat,
      ∀ p : JudicialPost,
        uniform.1 = expectedTribunalAppointer89 p ∧
        (uniform.2 ≤ 3 ↔ tribunalSize89 p 3 = true) := by
  rintro ⟨⟨app, sz⟩, h⟩
  have hcj := (h .chiefJustice).1
  have hoj := (h .otherJudge).1
  have clash : expectedTribunalAppointer89 .chiefJustice =
      expectedTribunalAppointer89 .otherJudge := hcj.symm.trans hoj
  exact (by decide : expectedTribunalAppointer89 .chiefJustice ≠
    expectedTribunalAppointer89 .otherJudge) clash

end HKLaw.JudicialGates
