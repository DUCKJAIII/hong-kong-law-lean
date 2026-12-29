import HKLaw.Catalogue

/-!
# Law continuity, NPCSC return, rights-restriction and CFA referral gates · 法律延續、備案發回、權利限制及終審法院提請解釋

The predicates below test only the stated constitutional structure in
Articles 8, 17, 39, 158 and 160 of the Basic Law. Whether a particular
rule contravenes the Basic Law or an international covenant, how a
provision is classified on substance, whether a particular event is covered
by a local-law retroactivity exception under Article 17(3), and whether a
court is applying the provision covered by a Standing Committee interpretation
under Article 158(3) are supplied explicitly by the caller.
Text and pinpoints:
* https://www.basiclaw.gov.hk/en/basiclaw/chapter1.html · https://www.basiclaw.gov.hk/tc/basiclaw/chapter1.html
* https://www.basiclaw.gov.hk/en/basiclaw/chapter2.html · https://www.basiclaw.gov.hk/tc/basiclaw/chapter2.html
* https://www.basiclaw.gov.hk/en/basiclaw/chapter3.html · https://www.basiclaw.gov.hk/tc/basiclaw/chapter3.html
* https://www.basiclaw.gov.hk/en/basiclaw/chapter8.html · https://www.basiclaw.gov.hk/tc/basiclaw/chapter8.html
* https://www.basiclaw.gov.hk/en/basiclaw/chapter9.html · https://www.basiclaw.gov.hk/tc/basiclaw/chapter9.html
-/

namespace HKLaw.ConstitutionalReview

/-! ## Articles 8 and 160 · adoption and survival of pre-1997 laws and rights · 原有法律保留、採用及原有文件權利繼續有效

Paired statutory text (`Cap. A101`, `BL8`, 1 July 1997 edition):
- EN: "The laws previously in force in Hong Kong, that is, the common law, rules
  of equity, ordinances, subordinate legislation and customary law shall be
  maintained, except for any that contravene this Law, and subject to any
  amendment by the legislature of the Hong Kong Special Administrative Region."
- ZH: 「香港原有法律，即普通法、衡平法、條例、附屬立法和習慣法，除同本法相抵觸或經香港特別行政區
  的立法機關作出修改者外，予以保留。」

Paired statutory text (`Cap. A101`, `BL160`, 1 July 1997 edition):
- EN: "Upon the establishment of the Hong Kong Special Administrative Region,
  the laws previously in force in Hong Kong shall be adopted as laws of the
  Region except for those which the Standing Committee of the National People’s
  Congress declares to be in contravention of this Law. If any laws are later
  discovered to be in contravention of this Law, they shall be amended or cease
  to have force in accordance with the procedure as prescribed by this Law.
  Documents, certificates, contracts, and rights and obligations valid under the
  laws previously in force in Hong Kong shall continue to be valid and be
  recognized and protected by the Hong Kong Special Administrative Region,
  provided that they do not contravene this Law."
- ZH: 「香港特別行政區成立時，香港原有法律除由全國人民代表大會常務委員會宣布為同本法抵觸者外，
  採用為香港特別行政區法律，如以後發現有的法律與本法抵觸，可依照本法規定的程序修改或停止生效。
  在香港原有法律下有效的文件、證件、契約和權利義務，在不抵觸本法的前提下繼續有效，受香港特別
  行政區的承認和保護。」
-/

inductive Pre1997Source8 where
  | commonLaw
  | rulesOfEquity
  | ordinance
  | subordinateLegislation
  | customaryLaw
  deriving Repr, DecidableEq, BEq

structure Pre1997LawFacts where
  kind : Pre1997Source8
  previouslyInForce : Bool
  declaredContraveningAt1997 : Bool
  contravenesBasicLaw : Bool
  laterDiscoveredContravening : Bool
  amendedOrRepealedByLegCo : Bool
  deriving Repr, DecidableEq

/-- Article 160(1), first sentence: adoption upon establishment of the Region. -/
def adoptedAtEstablishment160_1 (f : Pre1997LawFacts) : Bool :=
  f.previouslyInForce && !f.declaredContraveningAt1997

/-- Article 160(1), second sentence: an adopted former law later discovered to
be in contravention of the Basic Law must be amended or cease to have force in
accordance with Basic Law procedure. -/
def requiresProcedure160_1 (f : Pre1997LawFacts) : Bool :=
  adoptedAtEstablishment160_1 f && f.laterDiscoveredContravening

/-- Articles 8 and 160(1) combined: continued maintenance in unaltered pre-1997
form requires initial adoption, no Basic Law contravention (including any later
discovered contravention), and no amendment or repeal by the HKSAR legislature. -/
def maintainedUnaltered8_160 (f : Pre1997LawFacts) : Bool :=
  adoptedAtEstablishment160_1 f &&
    !f.contravenesBasicLaw &&
    !f.laterDiscoveredContravening &&
    !f.amendedOrRepealedByLegCo

/-- Article 160(2): documents, certificates, contracts, and rights and obligations
valid under laws previously in force continue to be valid and protected provided
they do not contravene the Basic Law. -/
def instrumentSurvives160_2 (validUnderPreviousLaw contravenesBasicLaw : Bool) : Bool :=
  validUnderPreviousLaw && !contravenesBasicLaw

theorem citation_18_8_recorded_as_scope :
    (Data.citations.find? fun c => c.source == 18 && c.target == .article 8) =
      some ⟨18, .article 8, 1, 1, .scope⟩ := by decide +kernel

theorem declaration1997_blocks_adoption_and_maintenance (f : Pre1997LawFacts)
    (declared : f.declaredContraveningAt1997 = true) :
    adoptedAtEstablishment160_1 f = false ∧ maintainedUnaltered8_160 f = false := by
  simp [adoptedAtEstablishment160_1, maintainedUnaltered8_160, declared]

theorem discovered_conflict_triggers_160_and_bars_maintenance8 (f : Pre1997LawFacts)
    (adopted : adoptedAtEstablishment160_1 f = true)
    (discovered : f.laterDiscoveredContravening = true) :
    requiresProcedure160_1 f = true ∧ maintainedUnaltered8_160 f = false := by
  simp [requiresProcedure160_1, maintainedUnaltered8_160, adopted, discovered]

theorem instrumentSurvives160_2_iff (valid contravenes : Bool) :
    instrumentSurvives160_2 valid contravenes = true ↔
      valid = true ∧ contravenes = false := by
  cases valid <;> cases contravenes <;> decide

/-! ## Article 17(2)–(3) · record reporting, return without amendment and non-retroactivity · 法律備案、發回不作修改及無溯及力

Paired statutory text (`Cap. A101`, `BL17`, 1 July 1997 edition):
- EN: "The Hong Kong Special Administrative Region shall be vested with
  legislative power. Laws enacted by the legislature of the Hong Kong Special
  Administrative Region must be reported to the Standing Committee of the
  National People’s Congress for the record. The reporting for record shall not
  affect the entry into force of such laws. If the Standing Committee of the
  National People’s Congress, after consulting the Committee for the Basic Law
  of the Hong Kong Special Administrative Region under it, considers that any
  law enacted by the legislature of the Region is not in conformity with the
  provisions of this Law regarding affairs within the responsibility of the
  Central Authorities or regarding the relationship between the Central
  Authorities and the Region, the Standing Committee may return the law in
  question but shall not amend it. Any law returned by the Standing Committee of
  the National People’s Congress shall immediately be invalidated. This
  invalidation shall not have retroactive effect, unless otherwise provided for
  in the laws of the Region."
- ZH: 「香港特別行政區享有立法權。 香港特別行政區的立法機關制定的法律須報全國人民代表大會常務
  委員會備案。備案不影響該法律的生效。 全國人民代表大會常務委員會在徵詢其所屬的香港特別行政區
  基本法委員會後，如認為香港特別行政區立法機關制定的任何法律不符合本法關於中央管理的事務及中央
  和香港特別行政區的關係的條款，可將有關法律發回，但不作修改。經全國人民代表大會常務委員會發回
  的法律立即失效。該法律的失效，除香港特別行政區的法律另有規定外，無溯及力。」
-/

inductive StandingCommitteeStep17 where
  | noReturn
  | returnWholeLaw
  | purportToAmend
  deriving Repr, DecidableEq, BEq

structure EnactedLaw17 where
  enactedByHKSARLegislature : Bool
  commencementTick : Option Nat
  reportedForRecord : Bool
  basicLawCommitteeConsulted : Bool
  nonConformityOnCentralOrRelationship : Bool
  step : StandingCommitteeStep17
  hkLawMakesInvalidationRetroactive : Bool
  deriving Repr, DecidableEq

/-- Article 17(2): an enactment of the HKSAR legislature enters into force from
its commencement tick; reporting to the Standing Committee for the record does
not affect entry into force. -/
def enteredIntoForceAt17_2 (f : EnactedLaw17) (eventTick : Nat) : Bool :=
  f.enactedByHKSARLegislature &&
    match f.commencementTick with
    | none => false
    | some startTick => decide (startTick ≤ eventTick)

/-- Article 17(3): for a law enacted by the legislature of the Region, the
Standing Committee may return the law after consulting the Basic Law Committee
on Central/relationship non-conformity, but cannot amend it. -/
def validReturn17_3 (f : EnactedLaw17) : Bool :=
  f.enactedByHKSARLegislature &&
    f.basicLawCommitteeConsulted &&
    f.nonConformityOnCentralOrRelationship &&
    (f.step == .returnWholeLaw)

/-- Whether the enacted law is operative for an event at `eventTick` relative
to a Standing Committee return at `returnTick`. Under Article 17(3), a pre-return
event is retroactively invalidated only when local law provides for retroactivity
and covers that particular event (`eventCoveredByLocalLawRetroactivity`). -/
def operativeForEvent17 (f : EnactedLaw17) (eventTick returnTick : Nat)
    (eventCoveredByLocalLawRetroactivity : Bool) : Bool :=
  if !enteredIntoForceAt17_2 f eventTick then false
  else if !validReturn17_3 f then true
  else if returnTick ≤ eventTick then false
  else !(f.hkLawMakesInvalidationRetroactive && eventCoveredByLocalLawRetroactivity)

theorem reporting_does_not_affect_entry_into_force (f : EnactedLaw17) (t : Nat) :
    enteredIntoForceAt17_2 { f with reportedForRecord := false } t =
      enteredIntoForceAt17_2 { f with reportedForRecord := true } t := rfl

theorem return17_3_requires_local_enactment (f : EnactedLaw17)
    (notEnacted : f.enactedByHKSARLegislature = false) :
    validReturn17_3 f = false := by
  simp [validReturn17_3, notEnacted]

theorem standing_committee_cannot_amend17_3 (f : EnactedLaw17)
    (amend : f.step = .purportToAmend) :
    validReturn17_3 f = false := by
  have neStep : (StandingCommitteeStep17.purportToAmend == .returnWholeLaw) = false := rfl
  simp [validReturn17_3, amend, neStep]

/-- Without local statutory retroactivity covering the particular event, a valid
Article 17(3) return invalidates an already-commenced law immediately at
`returnTick` while leaving post-commencement, pre-return events unaffected (and
pre-commencement events inoperative). -/
theorem return17_3_immediate_and_non_retroactive_by_default (f : EnactedLaw17)
    (enacted : f.enactedByHKSARLegislature = true)
    {startTick preStart before after returnTick : Nat}
    (hComm : f.commencementTick = some startTick)
    (ret : validReturn17_3 f = true)
    (noRetro : f.hkLawMakesInvalidationRetroactive = false)
    (hPre : preStart < startTick)
    (hStarted : startTick ≤ before)
    (hBefore : before < returnTick) (hAfter : returnTick ≤ after) :
    operativeForEvent17 f preStart returnTick false = false ∧
      operativeForEvent17 f before returnTick false = true ∧
      operativeForEvent17 f after returnTick false = false ∧
      operativeForEvent17 { f with hkLawMakesInvalidationRetroactive := true } before returnTick false = true ∧
      operativeForEvent17 { f with hkLawMakesInvalidationRetroactive := true } before returnTick true = false := by
  have notPre : ¬ startTick ≤ preStart := Nat.not_le_of_gt hPre
  have notAfter : ¬ returnTick ≤ before := Nat.not_le_of_gt hBefore
  have hStartedAfter : startTick ≤ after := Nat.le_trans hStarted (Nat.le_of_lt (Nat.lt_of_lt_of_le hBefore hAfter))
  have hEnteredPre : enteredIntoForceAt17_2 f preStart = false := by
    simp [enteredIntoForceAt17_2, enacted, hComm, notPre]
  have hEnteredBefore : enteredIntoForceAt17_2 f before = true := by
    simp [enteredIntoForceAt17_2, enacted, hComm, hStarted]
  have hEnteredAfter : enteredIntoForceAt17_2 f after = true := by
    simp [enteredIntoForceAt17_2, enacted, hComm, hStartedAfter]
  have hEnteredRetro :
      enteredIntoForceAt17_2 { f with hkLawMakesInvalidationRetroactive := true } before = true :=
    hEnteredBefore
  have hValidRetro :
      validReturn17_3 { f with hkLawMakesInvalidationRetroactive := true } = true :=
    ret
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · simp [operativeForEvent17, hEnteredPre]
  · simp [operativeForEvent17, hEnteredBefore, ret, notAfter, noRetro]
  · simp [operativeForEvent17, hEnteredAfter, ret, hAfter]
  · simp [operativeForEvent17, hEnteredRetro, hValidRetro, notAfter]
  · simp [operativeForEvent17, hEnteredRetro, hValidRetro, notAfter]

theorem retroactivity_exception_requires_covered_event17 (f : EnactedLaw17)
    (enacted : f.enactedByHKSARLegislature = true)
    {startTick before returnTick : Nat}
    (hComm : f.commencementTick = some startTick)
    (ret : validReturn17_3 f = true)
    (hStarted : startTick ≤ before)
    (hBefore : before < returnTick) :
    operativeForEvent17 f before returnTick false = true := by
  have notAfter : ¬ returnTick ≤ before := Nat.not_le_of_gt hBefore
  have hEnteredBefore : enteredIntoForceAt17_2 f before = true := by
    simp [enteredIntoForceAt17_2, enacted, hComm, hStarted]
  simp [operativeForEvent17, hEnteredBefore, ret, notAfter]

/-! ## Article 39(2) → 39(1) · statutory prescription and covenant floor · 依法限制及國際公約適用底線

Paired statutory text (`Cap. A101`, `BL39`, 1 July 1997 edition):
- EN: "The provisions of the International Covenant on Civil and Political
  Rights, the International Covenant on Economic, Social and Cultural Rights, and
  international labour conventions as applied to Hong Kong shall remain in force
  and shall be implemented through the laws of the Hong Kong Special
  Administrative Region. The rights and freedoms enjoyed by Hong Kong residents
  shall not be restricted unless as prescribed by law. Such restrictions shall
  not contravene the provisions of the preceding paragraph of this Article."
- ZH: 「《公民權利和政治權利國際公約》、《經濟、社會與文化權利的國際公約》和國際勞工公約適用於
  香港的有關規定繼續有效，通過香港特別行政區的法律予以實施。 香港居民享有的權利和自由，除依法
  規定外不得限制，此種限制不得與本條第一款規定抵觸。」
-/

structure Restriction39 where
  restrictsEnjoyedRightOrFreedom : Bool
  prescribedByLaw : Bool
  consistentWithICCPRAsApplied : Bool
  consistentWithICESCRAsApplied : Bool
  consistentWithLabourConventionsAsApplied : Bool
  deriving Repr, DecidableEq

inductive Restriction39Outcome where
  | noRestrictionEngaged
  | permitted
  | lacksLegalPrescription
  | contravenesParagraph39_1
  deriving Repr, DecidableEq, BEq

def satisfiesParagraph39_1 (r : Restriction39) : Bool :=
  r.consistentWithICCPRAsApplied &&
    r.consistentWithICESCRAsApplied &&
    r.consistentWithLabourConventionsAsApplied

def screenRestriction39_2 (r : Restriction39) : Restriction39Outcome :=
  if !r.restrictsEnjoyedRightOrFreedom then .noRestrictionEngaged
  else if !r.prescribedByLaw then .lacksLegalPrescription
  else if !satisfiesParagraph39_1 r then .contravenesParagraph39_1
  else .permitted

def restrictionPermitted39_2 (r : Restriction39) : Bool :=
  r.restrictsEnjoyedRightOrFreedom && r.prescribedByLaw && satisfiesParagraph39_1 r

theorem citation_39_1_recorded_as_constraint :
    resolve (.paragraph 39 1) = .indexed ∧
    (Data.citations.find? fun c => c.source == 39 && c.target == .paragraph 39 1) =
      some ⟨39, .paragraph 39 1, 1, 1, .constraint⟩ := by decide +kernel

theorem statutory_prescription_alone_insufficient39_2 (r : Restriction39)
    (engaged : r.restrictsEnjoyedRightOrFreedom = true)
    (breach : satisfiesParagraph39_1 r = false) :
    screenRestriction39_2 { r with prescribedByLaw := true } = .contravenesParagraph39_1 ∧
      restrictionPermitted39_2 { r with prescribedByLaw := true } = false := by
  rcases r with ⟨_, _, iccpr, icescr, ilo⟩
  simp only at engaged
  simp only [satisfiesParagraph39_1] at breach
  simp [screenRestriction39_2, restrictionPermitted39_2, satisfiesParagraph39_1, engaged, breach]

/-! ## Article 158(2)–(4) · judicial referral gate and preservation of prior final orders · 終審法院提請解釋及先前判決不受影響

Paired statutory text (`Cap. A101`, `BL158`, 1 July 1997 edition):
- EN: "The power of interpretation of this Law shall be vested in the Standing
  Committee of the National People’s Congress. The Standing Committee of the
  National People’s Congress shall authorize the courts of the Hong Kong Special
  Administrative Region to interpret on their own, in adjudicating cases, the
  provisions of this Law which are within the limits of the autonomy of the
  Region. The courts of the Hong Kong Special Administrative Region may also
  interpret other provisions of this Law in adjudicating cases. However, if the
  courts of the Region, in adjudicating cases, need to interpret the provisions
  of this Law concerning affairs which are the responsibility of the Central
  People’s Government, or concerning the relationship between the Central
  Authorities and the Region, and if such interpretation will affect the
  judgments on the cases, the courts of the Region shall, before making their
  final judgments which are not appealable, seek an interpretation of the
  relevant provisions from the Standing Committee of the National People’s
  Congress through the Court of Final Appeal of the Region. When the Standing
  Committee makes an interpretation of the provisions concerned, the courts of
  the Region, in applying those provisions, shall follow the interpretation of
  the Standing Committee. However, judgments previously rendered shall not be
  affected. The Standing Committee of the National People’s Congress shall
  consult its Committee for the Basic Law of the Hong Kong Special
  Administrative Region before giving an interpretation of this Law."
- ZH: 「本法的解釋權屬於全國人民代表大會常務委員會。 全國人民代表大會常務委員會授權香港特別行政區
  法院在審理案件時對本法關於香港特別行政區自治範圍內的條款自行解釋。 香港特別行政區法院在審理
  案件時對本法的其他條款也可解釋。但如香港特別行政區法院在審理案件時需要對本法關於中央人民政府
  管理的事務或中央和香港特別行政區關係的條款進行解釋，而該條款的解釋又影響到案件的判決，在對該
  案件作出不可上訴的終局判決前，應由香港特別行政區終審法院請全國人民代表大會常務委員會對有關條款
  作出解釋。如全國人民代表大會常務委員會作出解釋，香港特別行政區法院在引用該條款時，應以全國人民
  代表大會常務委員會的解釋為準。但在此以前作出的判決不受影響。 全國人民代表大會常務委員會在對本法
  進行解釋前，徵詢其所屬的香港特別行政區基本法委員會的意見。」
-/

inductive ProvisionTopic158 where
  | withinAutonomy
  | centralResponsibility
  | centralRegionRelationship
  deriving Repr, DecidableEq, BEq

inductive ProceedingStage158 where
  | appealable
  | finalUnappealable
  deriving Repr, DecidableEq, BEq

structure Adjudication158 where
  adjudicatingCase : Bool
  topic : ProvisionTopic158
  stage : ProceedingStage158
  needsInterpretation : Bool
  interpretationAffectsJudgment : Bool
  deriving Repr, DecidableEq

/-- Article 158(2) and (3): mandatory referral through the Court of Final Appeal
arises only in adjudicating a case before a final unappealable judgment when an
outcome-determinative interpretation concerns Central affairs or the
Central–Region relationship. -/
def mustSeekInterpretation158_3 (a : Adjudication158) : Bool :=
  a.adjudicatingCase &&
    (a.stage == .finalUnappealable) &&
    a.needsInterpretation &&
    a.interpretationAffectsJudgment &&
    (a.topic != .withinAutonomy)

/-- Article 158(4): the Standing Committee consults the Basic Law Committee
before giving an interpretation. -/
def standingCommitteeInterpretationValid158_4 (basicLawCommitteeConsulted : Bool) : Bool :=
  basicLawCommitteeConsulted

/-- *Ng Siu Tung & Others v Director of Immigration* (2002) 5 HKCFAR 1,
[27]–[30], [36]–[38]: Article 158(3)'s saving that "judgments previously
rendered shall not be affected" protects a pre-interpretation final or
unappealable formal order determining rights as between a party to that
judgment or a person covered by a representative court order—not earlier
judicial reasoning invoked as precedent by non-parties. -/
structure PriorOrderFacts158 where
  judgmentPredatesInterpretation : Bool
  formalOrderDeterminingRights : Bool
  finalOrUnappealable : Bool
  partyToJudgment : Bool
  representedUnderCourtOrder : Bool
  deriving Repr, DecidableEq

def protectedPriorJudgment158_3 (p : PriorOrderFacts158) : Bool :=
  p.judgmentPredatesInterpretation &&
    p.formalOrderDeterminingRights &&
    p.finalOrUnappealable &&
    (p.partyToJudgment || p.representedUnderCourtOrder)

inductive InterpretationRule where
  | courtPriorOrderProtected
  | standingCommitteeReading
  | ordinaryCourtAdjudication
  deriving Repr, DecidableEq, BEq

/-- Under Article 158(3), the Standing Committee's interpretation binds the
courts only when they are applying the provision covered by that interpretation
(`appliesInterpretedProvision = true`), subject to the saving for previously
rendered judgments. -/
def governingRuleForCase158_3 (p : PriorOrderFacts158)
    (standingCommitteeInterpreted : Bool)
    (appliesInterpretedProvision : Bool) : InterpretationRule :=
  if !(standingCommitteeInterpreted && appliesInterpretedProvision) then
    .ordinaryCourtAdjudication
  else if protectedPriorJudgment158_3 p then
    .courtPriorOrderProtected
  else
    .standingCommitteeReading

theorem unrelated_provision_not_governed_by_interpretation158_3
    (p : PriorOrderFacts158) (interpreted : Bool) :
    governingRuleForCase158_3 p interpreted false = .ordinaryCourtAdjudication := by
  cases interpreted <;> rfl

theorem autonomy_topic_never_requires_referral158_2 (a : Adjudication158)
    (autonomy : a.topic = .withinAutonomy) :
    mustSeekInterpretation158_3 a = false := by
  have selfFalse : (ProvisionTopic158.withinAutonomy != .withinAutonomy) = false := rfl
  simp [mustSeekInterpretation158_3, autonomy, selfFalse]

theorem non_adjudication_appealable_or_non_determinative_needs_no_referral158_3 (a : Adjudication158)
    (h : a.adjudicatingCase = false ∨
      a.stage = .appealable ∨
      a.interpretationAffectsJudgment = false) :
    mustSeekInterpretation158_3 a = false := by
  have stageFalse : (ProceedingStage158.appealable == .finalUnappealable) = false := rfl
  rcases h with hAdj | hs | ha
  · simp [mustSeekInterpretation158_3, hAdj]
  · simp [mustSeekInterpretation158_3, hs, stageFalse]
  · simp [mustSeekInterpretation158_3, ha]

theorem ng_siu_tung_order_and_party_boundaries :
    let partyBound : PriorOrderFacts158 := ⟨true, true, true, true, false⟩
    let repBound : PriorOrderFacts158 := ⟨true, true, true, false, true⟩
    let nonPartyStranger : PriorOrderFacts158 := ⟨true, true, true, false, false⟩
    let reasoningOnly : PriorOrderFacts158 := ⟨true, false, true, true, false⟩
    let stillAppealable : PriorOrderFacts158 := ⟨true, true, false, true, false⟩
    governingRuleForCase158_3 partyBound true true = .courtPriorOrderProtected ∧
    governingRuleForCase158_3 repBound true true = .courtPriorOrderProtected ∧
    governingRuleForCase158_3 nonPartyStranger true true = .standingCommitteeReading ∧
    governingRuleForCase158_3 reasoningOnly true true = .standingCommitteeReading ∧
    governingRuleForCase158_3 stillAppealable true true = .standingCommitteeReading ∧
    governingRuleForCase158_3 nonPartyStranger true false = .ordinaryCourtAdjudication := by
  decide

end HKLaw.ConstitutionalReview
