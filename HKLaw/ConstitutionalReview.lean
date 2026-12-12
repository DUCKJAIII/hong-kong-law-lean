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
  amendedOrRepealedByLegCo : Bool
  laterDiscoveredContravening : Bool
  ceasedOrAmendedUnderProcedure : Bool
  deriving Repr, DecidableEq

/-- Article 160(1), first sentence: adoption upon establishment of the Region. -/
def adoptedAtEstablishment160_1 (f : Pre1997LawFacts) : Bool :=
  f.previouslyInForce && !f.declaredContraveningAt1997

/-- Articles 8 and 160(1) combined: continued maintenance in unaltered pre-1997 form. -/
def maintainedUnaltered8_160 (f : Pre1997LawFacts) : Bool :=
  adoptedAtEstablishment160_1 f &&
    !f.contravenesBasicLaw &&
    !f.amendedOrRepealedByLegCo &&
    !(f.laterDiscoveredContravening && f.ceasedOrAmendedUnderProcedure)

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
  enactedAndCommenced : Bool
  reportedForRecord : Bool
  basicLawCommitteeConsulted : Bool
  nonConformityOnCentralOrRelationship : Bool
  step : StandingCommitteeStep17
  localLawProvidesRetroactivity : Bool
  deriving Repr, DecidableEq

/-- Article 17(2): reporting to the Standing Committee for the record does not
affect the entry into force of laws enacted by the Region's legislature. -/
def enteredIntoForce17_2 (f : EnactedLaw17) : Bool :=
  f.enactedAndCommenced

/-- Article 17(3): the Standing Committee may return the law after consulting
the Basic Law Committee on Central/relationship non-conformity, but cannot amend it. -/
def validReturn17_3 (f : EnactedLaw17) : Bool :=
  f.basicLawCommitteeConsulted &&
    f.nonConformityOnCentralOrRelationship &&
    (f.step == .returnWholeLaw)

/-- Whether the enacted law remains operative for an event at `eventTick`
relative to a Standing Committee return at `returnTick`. -/
def operativeForEvent17 (f : EnactedLaw17) (eventTick returnTick : Nat) : Bool :=
  if !enteredIntoForce17_2 f then false
  else if !validReturn17_3 f then true
  else if returnTick ≤ eventTick then false
  else !f.localLawProvidesRetroactivity

theorem reporting_does_not_affect_entry_into_force (f : EnactedLaw17) :
    enteredIntoForce17_2 { f with reportedForRecord := false } =
      enteredIntoForce17_2 { f with reportedForRecord := true } := rfl

theorem standing_committee_cannot_amend17_3 (f : EnactedLaw17)
    (amend : f.step = .purportToAmend) :
    validReturn17_3 f = false := by
  have neStep : (StandingCommitteeStep17.purportToAmend == .returnWholeLaw) = false := rfl
  simp [validReturn17_3, amend, neStep]

/-- Without local statutory retroactivity, a valid Article 17(3) return
invalidates the law immediately at `returnTick` while leaving earlier events
unaffected. -/
theorem return17_3_immediate_and_non_retroactive_by_default (f : EnactedLaw17)
    (live : f.enactedAndCommenced = true)
    (ret : validReturn17_3 f = true)
    (noRetro : f.localLawProvidesRetroactivity = false)
    {before after returnTick : Nat}
    (hBefore : before < returnTick) (hAfter : returnTick ≤ after) :
    operativeForEvent17 f before returnTick = true ∧
      operativeForEvent17 f after returnTick = false := by
  have notAfter : ¬ returnTick ≤ before := Nat.not_le_of_gt hBefore
  simp [operativeForEvent17, enteredIntoForce17_2, live, ret, noRetro, notAfter, hAfter]

/-! ## Article 39(2) → 39(1) · statutory prescription and covenant floor -/

structure Restriction39 where
  prescribedByLaw : Bool
  consistentWithICCPRAsApplied : Bool
  consistentWithICESCRAsApplied : Bool
  consistentWithLabourConventionsAsApplied : Bool
  deriving Repr, DecidableEq

def satisfiesParagraph39_1 (r : Restriction39) : Bool :=
  r.consistentWithICCPRAsApplied &&
    r.consistentWithICESCRAsApplied &&
    r.consistentWithLabourConventionsAsApplied

def restrictionPermitted39_2 (r : Restriction39) : Bool :=
  r.prescribedByLaw && satisfiesParagraph39_1 r

theorem citation_39_1_recorded_as_constraint :
    resolve (.paragraph 39 1) = .indexed ∧
    (Data.citations.find? fun c => c.source == 39 && c.target == .paragraph 39 1) =
      some ⟨39, .paragraph 39 1, 1, 1, .constraint⟩ := by decide +kernel

theorem statutory_prescription_alone_insufficient39_2 (r : Restriction39)
    (breach : satisfiesParagraph39_1 r = false) :
    restrictionPermitted39_2 { r with prescribedByLaw := true } = false := by
  rcases r with ⟨_, iccpr, icescr, ilo⟩
  simp only [satisfiesParagraph39_1] at breach
  simp [restrictionPermitted39_2, satisfiesParagraph39_1, breach]

/-! ## Article 158(2)–(4) · judicial referral gate and preservation of prior judgments -/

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
  topic : ProvisionTopic158
  stage : ProceedingStage158
  needsInterpretation : Bool
  interpretationAffectsJudgment : Bool
  deriving Repr, DecidableEq

/-- Article 158(2) and (3): mandatory referral through the Court of Final Appeal
arises only before a final unappealable judgment when an outcome-determinative
interpretation concerns Central affairs or the Central–Region relationship. -/
def mustSeekInterpretation158_3 (a : Adjudication158) : Bool :=
  (a.stage == .finalUnappealable) &&
    a.needsInterpretation &&
    a.interpretationAffectsJudgment &&
    (a.topic != .withinAutonomy)

/-- Article 158(4): the Standing Committee consults the Basic Law Committee
before giving an interpretation. -/
def standingCommitteeInterpretationValid158_4 (basicLawCommitteeConsulted : Bool) : Bool :=
  basicLawCommitteeConsulted

/-- Article 158(3), final two sentences: courts follow a Standing Committee
interpretation when applying the provision, but previously rendered judgments
are not affected. -/
inductive InterpretationRule where
  | courtPriorReading
  | standingCommitteeReading
  deriving Repr, DecidableEq, BEq

def governingRuleForCase158_3 (judgmentAlreadyRendered standingCommitteeInterpreted : Bool) :
    InterpretationRule :=
  if judgmentAlreadyRendered then .courtPriorReading
  else if standingCommitteeInterpreted then .standingCommitteeReading
  else .courtPriorReading

theorem autonomy_topic_never_requires_referral158_2 (a : Adjudication158)
    (autonomy : a.topic = .withinAutonomy) :
    mustSeekInterpretation158_3 a = false := by
  have selfFalse : (ProvisionTopic158.withinAutonomy != .withinAutonomy) = false := rfl
  simp [mustSeekInterpretation158_3, autonomy, selfFalse]

theorem appealable_or_non_determinative_needs_no_referral158_3 (a : Adjudication158)
    (h : a.stage = .appealable ∨ a.interpretationAffectsJudgment = false) :
    mustSeekInterpretation158_3 a = false := by
  have stageFalse : (ProceedingStage158.appealable == .finalUnappealable) = false := rfl
  rcases h with hs | ha
  · simp [mustSeekInterpretation158_3, hs, stageFalse]
  · simp [mustSeekInterpretation158_3, ha]

theorem prior_judgments_unaffected158_3 (interpreted : Bool) :
    governingRuleForCase158_3 true interpreted = .courtPriorReading ∧
    governingRuleForCase158_3 false true = .standingCommitteeReading := by
  cases interpreted <;> exact ⟨rfl, rfl⟩

end HKLaw.ConstitutionalReview
