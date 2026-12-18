import HKLaw.Catalogue

/-!
# Law continuity, NPCSC return, rights-restriction and CFA referral gates

The predicates below test only the stated constitutional structure in
Articles 8, 17, 39, 158 and 160 of the Basic Law. Whether a particular
rule contravenes the Basic Law or an international covenant, and how a
provision is classified on substance, are supplied explicitly by the caller.
Text and pinpoints:
* https://www.basiclaw.gov.hk/en/basiclaw/chapter1.html
* https://www.basiclaw.gov.hk/en/basiclaw/chapter2.html
* https://www.basiclaw.gov.hk/en/basiclaw/chapter3.html
* https://www.basiclaw.gov.hk/en/basiclaw/chapter8.html
* https://www.basiclaw.gov.hk/en/basiclaw/chapter9.html
-/

namespace HKLaw.ConstitutionalReview

/-! ## Articles 8 and 160 · adoption and survival of pre-1997 laws and rights -/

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

/-! ## Article 17(2)–(3) · record reporting, return without amendment and non-retroactivity -/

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
to a Standing Committee return at `returnTick`. -/
def operativeForEvent17 (f : EnactedLaw17) (eventTick returnTick : Nat) : Bool :=
  if !enteredIntoForceAt17_2 f eventTick then false
  else if !validReturn17_3 f then true
  else if returnTick ≤ eventTick then false
  else !f.hkLawMakesInvalidationRetroactive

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

/-- Without local statutory retroactivity, a valid Article 17(3) return
invalidates an already-commenced law immediately at `returnTick` while leaving
post-commencement, pre-return events unaffected (and pre-commencement events
inoperative). -/
theorem return17_3_immediate_and_non_retroactive_by_default (f : EnactedLaw17)
    (enacted : f.enactedByHKSARLegislature = true)
    {startTick preStart before after returnTick : Nat}
    (hComm : f.commencementTick = some startTick)
    (ret : validReturn17_3 f = true)
    (noRetro : f.hkLawMakesInvalidationRetroactive = false)
    (hPre : preStart < startTick)
    (hStarted : startTick ≤ before)
    (hBefore : before < returnTick) (hAfter : returnTick ≤ after) :
    operativeForEvent17 f preStart returnTick = false ∧
      operativeForEvent17 f before returnTick = true ∧
      operativeForEvent17 f after returnTick = false ∧
      operativeForEvent17 { f with hkLawMakesInvalidationRetroactive := true } before returnTick = false := by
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
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp [operativeForEvent17, hEnteredPre]
  · simp [operativeForEvent17, hEnteredBefore, ret, notAfter, noRetro]
  · simp [operativeForEvent17, hEnteredAfter, ret, hAfter]
  · simp [operativeForEvent17, hEnteredRetro, hValidRetro, notAfter]

/-! ## Article 39(2) → 39(1) · statutory prescription and covenant floor -/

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

/-! ## Article 158(2)–(4) · judicial referral gate and preservation of prior final orders -/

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

def governingRuleForCase158_3 (p : PriorOrderFacts158)
    (standingCommitteeInterpreted : Bool) : InterpretationRule :=
  if !standingCommitteeInterpreted then .ordinaryCourtAdjudication
  else if protectedPriorJudgment158_3 p then .courtPriorOrderProtected
  else .standingCommitteeReading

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
    governingRuleForCase158_3 partyBound true = .courtPriorOrderProtected ∧
    governingRuleForCase158_3 repBound true = .courtPriorOrderProtected ∧
    governingRuleForCase158_3 nonPartyStranger true = .standingCommitteeReading ∧
    governingRuleForCase158_3 reasoningOnly true = .standingCommitteeReading ∧
    governingRuleForCase158_3 stillAppealable true = .standingCommitteeReading := by
  decide

end HKLaw.ConstitutionalReview
