import Std

/-!
# Amendment, Annex III and competence split in Basic Law Chapters II & VIII · 基本法第二章及第八章修改、附件三與職權劃分

Models selected procedural, scope, and institutional-competence gates in
Articles 18, 158, and 159 of the Basic Law (`Cap. A101`, 1 July 1997 edition):
https://www.basiclaw.gov.hk/en/basiclaw/chapter2.html
https://www.basiclaw.gov.hk/tc/basiclaw/chapter2.html
https://www.basiclaw.gov.hk/en/basiclaw/chapter8.html
https://www.basiclaw.gov.hk/tc/basiclaw/chapter8.html

All factual characterizations (whether a proposed amendment contravenes the
established basic policies of the PRC regarding Hong Kong, whether a national
law relates to defence/foreign affairs/matters outside HKSAR autonomy, whether
a judicial interpretation concerns excluded Central affairs and affects a
judgment, and whether required consultations or consents occurred) are supplied
explicitly by the caller. Integer cross-multiplication (`2 * total ≤ 3 * yes`)
is used for two-thirds thresholds.

Official source: `Cap. A101` (1 July 1997 edition).
HKeL release: `a06088fd2679d2bf48262ac6`.
Credit: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK. The Government of the Hong Kong Special Administrative Region and relevant organisations retain intellectual property rights in the data.
HKeL links: https://www.elegislation.gov.hk/hk/capA101!en and https://www.elegislation.gov.hk/hk/capA101!zh-Hant-HK
-/

namespace HKLaw.AmendmentAndAnnexes

/-! ## Constitutional organs · 憲制機關

Models the distinct organs referenced in Articles 18, 158, and 159. -/

inductive Organ where
  | npc
  | npcsc
  | stateCouncil
  | hksar
  | hksarCourts
  | basicLawCommittee
  | other
  deriving Repr, DecidableEq

/-- Exact integer two-thirds check requiring a positive denominator and
preventing impossible affirmative counts exceeding the denominator. -/
def twoThirds (denominator yes : Nat) : Bool :=
  decide (0 < denominator ∧ yes ≤ denominator ∧ 2 * denominator ≤ 3 * yes)

theorem twoThirds_iff (n yes : Nat) :
    twoThirds n yes = true ↔ 0 < n ∧ yes ≤ n ∧ (2 * n + 2) / 3 ≤ yes := by
  simp only [twoThirds, decide_eq_true_eq]
  omega

theorem twoThirds_monotone {n a b : Nat} (h : twoThirds n a = true)
    (hge : a ≤ b) (hbound : b ≤ n) : twoThirds n b = true := by
  simp only [twoThirds, decide_eq_true_eq] at h ⊢
  omega

/-! ## Article 159 · amendment power, initiative and basic-policies floor · 修改權、提案權及基本方針政策底線

Paired statutory text (`Article 159`, `Cap. A101`, `BL159`, 1 July 1997 edition):
- EN: "Article 159 The power of amendment of this Law shall be vested in the
  National People’s Congress. The power to propose bills for amendments to
  this Law shall be vested in the Standing Committee of the National People’s
  Congress, the State Council and the Hong Kong Special Administrative Region.
  Amendment bills from the Hong Kong Special Administrative Region shall be
  submitted to the National People’s Congress by the delegation of the Region
  to the National People’s Congress after obtaining the consent of two-thirds
  of the deputies of the Region to the National People’s Congress, two-thirds
  of all the members of the Legislative Council of the Region, and the Chief
  Executive of the Region. Before a bill for amendment to this Law is put on
  the agenda of the National People’s Congress, the Committee for the Basic
  Law of the Hong Kong Special Administrative Region shall study it and submit
  its views. No amendment to this Law shall contravene the established basic
  policies of the People’s Republic of China regarding Hong Kong."
- ZH: 「第一百五十九條 本法的修改權屬於全國人民代表大會。 本法的修改提案權屬於全國人民代表大會
  常務委員會、國務院和香港特別行政區。香港特別行政區的修改議案，須經香港特別行政區的全國人民
  代表大會代表三分之二多數、香港特別行政區立法會全體議員三分之二多數和香港特別行政區行政長官
  同意後，交由香港特別行政區出席全國人民代表大會的代表團向全國人民代表大會提出。 本法的修改
  議案在列入全國人民代表大會的議程前，先由香港特別行政區基本法委員會研究並提出意見。 本法的
  任何修改，均不得同中華人民共和國對香港既定的基本方針政策相抵觸。」
-/

/-- Article 159(1): power to amend the Basic Law is vested exclusively in the NPC. -/
def canEnactAmendment159 (actor : Organ) : Bool :=
  actor == .npc

/-- Article 159(2): power to propose bills for amendment is vested exclusively
in the NPCSC, the State Council, and the HKSAR. -/
def canProposeAmendment159 (proposer : Organ) : Bool :=
  match proposer with
  | .npcsc | .stateCouncil | .hksar => true
  | .npc | .hksarCourts | .basicLawCommittee | .other => false

/-- Inputs for an HKSAR-initiated amendment bill under Article 159(2). -/
structure HKSARAmendmentBillFacts where
  npcDeputiesTotal : Nat
  npcDeputiesYes : Nat
  legcoMembersTotal : Nat
  legcoMembersYes : Nat
  chiefExecutiveConsent : Bool
  submittedByHKSARDelegation : Bool
  deriving Repr, DecidableEq

/-- Under Article 159(2), an amendment bill from the HKSAR requires:
two-thirds of the HKSAR deputies to the NPC, two-thirds of all LegCo members,
consent of the Chief Executive, and submission by the HKSAR delegation to the NPC. -/
def hksarBillSubmissionMet159 (h : HKSARAmendmentBillFacts) : Bool :=
  twoThirds h.npcDeputiesTotal h.npcDeputiesYes &&
  twoThirds h.legcoMembersTotal h.legcoMembersYes &&
  h.chiefExecutiveConsent &&
  h.submittedByHKSARDelegation

/-- Full procedural and substantive record for a proposed Basic Law amendment
under Article 159(1)–(4). -/
structure AmendmentBillFacts where
  enactor : Organ
  proposer : Organ
  hksarBill : Option HKSARAmendmentBillFacts
  committeeStudiedAndSubmittedViews : Bool
  contravenesBasicPolicies : Bool
  deriving Repr, DecidableEq

/-- Procedural gate under Article 159(1)–(3) prior to applying the
substantive basic-policies floor in Article 159(4). -/
def amendmentProcedureMet159 (f : AmendmentBillFacts) : Bool :=
  let initiativeOk :=
    match f.proposer with
    | .npcsc | .stateCouncil => true
    | .hksar =>
      match f.hksarBill with
      | some h => hksarBillSubmissionMet159 h
      | none => false
    | .npc | .hksarCourts | .basicLawCommittee | .other => false
  canEnactAmendment159 f.enactor &&
  initiativeOk &&
  f.committeeStudiedAndSubmittedViews

/-- Complete Article 159(1)–(4) validity gate combining enactment power,
authorized initiative, mandatory Basic Law Committee review before NPC agenda
placement, and non-contravention of established basic policies. -/
def amendmentPermissible159 (f : AmendmentBillFacts) : Bool :=
  amendmentProcedureMet159 f && !f.contravenesBasicPolicies

/-- Main theorem (Art. 159(1)–(3)): amendment power belongs solely to the NPC,
proposal power belongs solely to the NPCSC, State Council, or HKSAR, an HKSAR
bill requires two-thirds of HKSAR NPC deputies, two-thirds of all LegCo members,
Chief Executive consent, and delegation submission, and every bill must first be
studied with views submitted by the Committee for the Basic Law before entering
the NPC agenda. -/
theorem amendment_power_and_initiative159 (f : AmendmentBillFacts) :
    (amendmentProcedureMet159 f = true ↔
      f.enactor = .npc ∧
      f.committeeStudiedAndSubmittedViews = true ∧
      ((f.proposer = .npcsc ∨ f.proposer = .stateCouncil) ∨
        (f.proposer = .hksar ∧
          ∃ h : HKSARAmendmentBillFacts,
            f.hksarBill = some h ∧
            twoThirds h.npcDeputiesTotal h.npcDeputiesYes = true ∧
            twoThirds h.legcoMembersTotal h.legcoMembersYes = true ∧
            h.chiefExecutiveConsent = true ∧
            h.submittedByHKSARDelegation = true))) := by
  cases f with
  | mk enactor proposer hksarBill studied contravenes =>
    cases enactor <;> cases proposer <;> cases hksarBill <;>
      simp [amendmentProcedureMet159, canEnactAmendment159, hksarBillSubmissionMet159,
        and_assoc, and_left_comm, and_comm]
    exact fun _ =>
      ⟨fun ⟨hce, hdel, hdep, hleg⟩ => ⟨_, hce, hdel, rfl, hdep, hleg⟩,
       fun ⟨_, hce, hdel, hEq, hdep, hleg⟩ => hEq ▸ ⟨hce, hdel, hdep, hleg⟩⟩

/-- Main theorem (Art. 159(4)): no amendment may contravene the established
basic policies of the PRC regarding Hong Kong; a contravention defeats the bill
regardless of proposer, consents, delegation submission, or Basic Law Committee
review. -/
theorem amendment_basic_policies_floor159_4 (f : AmendmentBillFacts) :
    (f.contravenesBasicPolicies = true → amendmentPermissible159 f = false) ∧
    (amendmentPermissible159 f = true ↔
      amendmentProcedureMet159 f = true ∧ f.contravenesBasicPolicies = false) := by
  cases hc : f.contravenesBasicPolicies <;> simp [amendmentPermissible159, hc]

/-! ## Article 18 · Annex III scope, consultation and emergency orders · 附件三範圍、徵詢程序及緊急命令

Paired statutory text (`Article 18`, `Cap. A101`, `BL18`, 1 July 1997 edition):
- EN: "Article 18 The laws in force in the Hong Kong Special Administrative
  Region shall be this Law, the laws previously in force in Hong Kong as
  provided for in Article 8 of this Law, and the laws enacted by the
  legislature of the Region. National laws shall not be applied in the Hong
  Kong Special Administrative Region except for those listed in Annex III to
  this Law. The laws listed therein shall be applied locally by way of
  promulgation or legislation by the Region. The Standing Committee of the
  National People’s Congress may add to or delete from the list of laws in
  Annex III after consulting its Committee for the Basic Law of the Hong Kong
  Special Administrative Region and the government of the Region. Laws listed
  in Annex III to this Law shall be confined to those relating to defence and
  foreign affairs as well as other matters outside the limits of the autonomy
  of the Region as specified by this Law. In the event that the Standing
  Committee of the National People’s Congress decides to declare a state of
  war or, by reason of turmoil within the Hong Kong Special Administrative
  Region which endangers national unity or security and is beyond the control
  of the government of the Region, decides that the Region is in a state of
  emergency, the Central People’s Government may issue an order applying the
  relevant national laws in the Region."
- ZH: 「第十八條 在香港特別行政區實行的法律為本法以及本法第八條規定的香港原有法律和香港特別
  行政區立法機關制定的法律。 全國性法律除列於本法附件三者外，不在香港特別行政區實施。凡列於
  本法附件三之法律，由香港特別行政區在當地公布或立法實施。 全國人民代表大會常務委員會在徵詢
  其所屬的香港特別行政區基本法委員會和香港特別行政區政府的意見後，可對列於本法附件三的法律
  作出增減，任何列入附件三的法律，限於有關國防、外交和其他按本法規定不屬於香港特別行政區
  自治範圍的法律。 全國人民代表大會常務委員會決定宣布戰爭狀態或因香港特別行政區內發生香港特
  別行政區政府不能控制的危及國家統一或安全的動亂而決定香港特別行政區進入緊急狀態，中央人民
  政府可發布命令將有關全國性法律在香港特別行政區實施。」
-/

inductive AnnexIIIMatter where
  | defence
  | foreignAffairs
  | outsideAutonomy
  | withinAutonomy
  deriving Repr, DecidableEq

inductive AnnexIIIAction where
  | add
  | delete
  deriving Repr, DecidableEq

inductive LocalApplicationMethod where
  | promulgation
  | legislation
  deriving Repr, DecidableEq

/-- Scope rule in Article 18(3): laws listed in Annex III are confined to
defence, foreign affairs, and other matters outside the limits of HKSAR autonomy. -/
def annexIIIScopePermitted18_3 (m : AnnexIIIMatter) : Bool :=
  match m with
  | .defence | .foreignAffairs | .outsideAutonomy => true
  | .withinAutonomy => false

/-- Inputs for an Annex III addition or deletion under Article 18(3). -/
structure AnnexIIIChangeFacts where
  actor : Organ
  action : AnnexIIIAction
  matter : AnnexIIIMatter
  consultedBasicLawCommittee : Bool
  consultedHKSARGovernment : Bool
  deriving Repr, DecidableEq

/-- Article 18(3) validity gate: only the NPCSC may add to or delete from
Annex III, only after consulting both the Committee for the Basic Law and the
HKSAR Government, and additions are confined to defence, foreign affairs, and
other matters outside HKSAR autonomy. Deleting an existing entry does not
require it to be inside Annex III's permitted scope. -/
def annexIIIChangeValid18_3 (f : AnnexIIIChangeFacts) : Bool :=
  (f.actor == .npcsc) &&
  f.consultedBasicLawCommittee &&
  f.consultedHKSARGovernment &&
  match f.action with
  | .add => annexIIIScopePermitted18_3 f.matter
  | .delete => true

/-- Article 18(2): whether a national law may be applied in the HKSAR in
non-emergency circumstances, and Article 18(4) war/emergency exception. -/
structure NationalLawApplicationFacts where
  listedInAnnexIII : Bool
  appliedBy : Option LocalApplicationMethod
  npcscDeclaredWar : Bool
  npcscDeclaredEmergencyForUncontrolledTurmoil : Bool
  cpgIssuedOrder : Bool
  deriving Repr, DecidableEq

def nationalLawApplicable18 (f : NationalLawApplicationFacts) : Bool :=
  (f.listedInAnnexIII && f.appliedBy.isSome) ||
  ((f.npcscDeclaredWar || f.npcscDeclaredEmergencyForUncontrolledTurmoil) && f.cpgIssuedOrder)

/-- Main theorem (Art. 18(3)): characterizes valid Annex III modifications.
Only the NPCSC may act, both mandatory consultations (Committee for the Basic
Law and HKSAR Government) must occur, and every addition must fall within
defence, foreign affairs, or other matters outside HKSAR autonomy. -/
theorem annexIII_scope_and_consultation18_3 (f : AnnexIIIChangeFacts) :
    (annexIIIChangeValid18_3 f = true ↔
      f.actor = .npcsc ∧
      f.consultedBasicLawCommittee = true ∧
      f.consultedHKSARGovernment = true ∧
      (f.action = .add →
        f.matter = .defence ∨ f.matter = .foreignAffairs ∨ f.matter = .outsideAutonomy)) ∧
    (f.action = .add → f.matter = .withinAutonomy → annexIIIChangeValid18_3 f = false) ∧
    (f.consultedBasicLawCommittee = false → annexIIIChangeValid18_3 f = false) ∧
    (f.consultedHKSARGovernment = false → annexIIIChangeValid18_3 f = false) := by
  cases f with
  | mk actor action matter cblc chksar =>
    cases actor <;> cases action <;> cases matter <;> cases cblc <;> cases chksar <;>
      simp [annexIIIChangeValid18_3, annexIIIScopePermitted18_3]

/-! ## Article 158 & institutional competence split · 解釋權、提請釋法與職權劃分

Paired statutory text (`Article 158`, `Cap. A101`, `BL158`, 1 July 1997 edition):
- EN: "Article 158 The power of interpretation of this Law shall be vested in
  the Standing Committee of the National People’s Congress. The Standing
  Committee of the National People’s Congress shall authorize the courts of the
  Hong Kong Special Administrative Region to interpret on their own, in
  adjudicating cases, the provisions of this Law which are within the limits
  of the autonomy of the Region. The courts of the Hong Kong Special
  Administrative Region may also interpret other provisions of this Law in
  adjudicating cases. However, if the courts of the Region, in adjudicating
  cases, need to interpret the provisions of this Law concerning affairs which
  are the responsibility of the Central People’s Government, or concerning the
  relationship between the Central Authorities and the Region, and if such
  interpretation will affect the judgments on the cases, the courts of the
  Region shall, before making their final judgments which are not appealable,
  seek an interpretation of the relevant provisions from the Standing Committee
  of the National People’s Congress through the Court of Final Appeal of the
  Region. When the Standing Committee makes an interpretation of the
  provisions concerned, the courts of the Region, in applying those provisions,
  shall follow the interpretation of the Standing Committee. However,
  judgments previously rendered shall not be affected. The Standing Committee
  of the National People’s Congress shall consult its Committee for the Basic
  Law of the Hong Kong Special Administrative Region before giving an
  interpretation of this Law."
- ZH: 「第一百五十八條 本法的解釋權屬於全國人民代表大會常務委員會。 全國人民代表大會常務委員會
  授權香港特別行政區法院在審理案件時對本法關於香港特別行政區自治範圍內的條款自行解釋。 香港
  特別行政區法院在審理案件時對本法的其他條款也可解釋。但如香港特別行政區法院在審理案件時需
  要對本法關於中央人民政府管理的事務或中央和香港特別行政區關係的條款進行解釋，而該條款的解
  釋又影響到案件的判決，在對該案件作出不可上訴的終局判決前，應由香港特別行政區終審法院請全
  國人民代表大會常務委員會對有關條款作出解釋。如全國人民代表大會常務委員會作出解釋，香港特
  別行政區法院在引用該條款時，應以全國人民代表大會常務委員會的解釋為準。但在此以前作出的判
  決不受影響。 全國人民代表大會常務委員會在對本法進行解釋前，徵詢其所屬的香港特別行政區基
  本法委員會的意見。」
-/

/-- Subject-matter category of a Basic Law provision under Article 158(2)–(3). -/
inductive ProvisionClass where
  | withinAutonomy
  | cpgAffairs
  | centralHKSARRelationship
  | otherOutsideAutonomy
  deriving Repr, DecidableEq

/-- Inputs for evaluating whether a Hong Kong court must refer a Basic Law
provision to the NPCSC through the Court of Final Appeal under Article 158(3). -/
structure JudicialInterpretationFacts where
  adjudicatingCase : Bool
  provisionClass : ProvisionClass
  affectsJudgment : Bool
  beforeFinalNonAppealableJudgment : Bool
  referredThroughCFA : Bool
  deriving Repr, DecidableEq

/-- Whether the provision triggers the excluded-provision classification test
in Article 158(3) (CPG affairs or Central–HKSAR relationship). -/
def isExcludedClause158_3 (c : ProvisionClass) : Bool :=
  match c with
  | .cpgAffairs | .centralHKSARRelationship => true
  | .withinAutonomy | .otherOutsideAutonomy => false

/-- Mandatory referral obligation under Article 158(3): arises in adjudication
when interpreting an excluded clause whose interpretation affects the judgment,
before the final non-appealable judgment is rendered. -/
def mustReferToNPCSC158_3 (f : JudicialInterpretationFacts) : Bool :=
  f.adjudicatingCase &&
  isExcludedClause158_3 f.provisionClass &&
  f.affectsJudgment &&
  f.beforeFinalNonAppealableJudgment

/-- Whether a court may proceed to apply its own interpretation in the case
without awaiting an NPCSC referral (Article 158(2)–(3)). -/
def courtMayInterpretWithoutReferral158 (f : JudicialInterpretationFacts) : Bool :=
  f.adjudicatingCase && !mustReferToNPCSC158_3 f

/-- Whether an NPCSC interpretation procedure satisfies Article 158(1) and (4):
issued by the NPCSC after consulting the Committee for the Basic Law. -/
def npcscInterpretationValid158 (actor : Organ) (consultedBLC : Bool) : Bool :=
  (actor == .npcsc) && consultedBLC

/-- Article 158(3): judgments previously rendered before an NPCSC interpretation
are not affected by that later interpretation. -/
def judgmentAffectedByLaterInterpretation158_3 (renderedBeforeInterpretation : Bool) : Bool :=
  !renderedBeforeInterpretation

/-- Core constitutional powers allocated across Articles 18, 158, and 159. -/
inductive ConstitutionalPower where
  | amendBasicLaw159_1
  | proposeAmendment159_2
  | modifyAnnexIII18_3
  | declareWarOrEmergency18_4
  | issueEmergencyApplicationOrder18_4
  | interpretBasicLaw158_1
  | judicialInterpretInAdjudication158_2_3
  | mandatoryBLCReviewOrConsultation
  deriving Repr, DecidableEq

/-- Allocation of powers under Articles 18, 158, and 159. -/
def holdsPower (o : Organ) (p : ConstitutionalPower) : Bool :=
  match p, o with
  | .amendBasicLaw159_1, .npc => true
  | .proposeAmendment159_2, .npcsc => true
  | .proposeAmendment159_2, .stateCouncil => true
  | .proposeAmendment159_2, .hksar => true
  | .modifyAnnexIII18_3, .npcsc => true
  | .declareWarOrEmergency18_4, .npcsc => true
  | .issueEmergencyApplicationOrder18_4, .stateCouncil => true
  | .interpretBasicLaw158_1, .npcsc => true
  | .judicialInterpretInAdjudication158_2_3, .hksarCourts => true
  | .mandatoryBLCReviewOrConsultation, .basicLawCommittee => true
  | _, _ => false

/-- Main theorem (Arts. 18, 158, 159): structural competence split among the
NPC, NPCSC, State Council (CPG), HKSAR, HKSAR courts, and Basic Law Committee,
together with the Article 158(3) referral obligation and non-retroactivity for
previously rendered judgments. -/
theorem npc_vs_npcsc_competence_split (o : Organ) (f : JudicialInterpretationFacts) :
    (holdsPower o .amendBasicLaw159_1 = true ↔ o = .npc) ∧
    (holdsPower o .modifyAnnexIII18_3 = true ↔ o = .npcsc) ∧
    (holdsPower o .declareWarOrEmergency18_4 = true ↔ o = .npcsc) ∧
    (holdsPower o .interpretBasicLaw158_1 = true ↔ o = .npcsc) ∧
    (holdsPower o .issueEmergencyApplicationOrder18_4 = true ↔ o = .stateCouncil) ∧
    (holdsPower o .judicialInterpretInAdjudication158_2_3 = true ↔ o = .hksarCourts) ∧
    (holdsPower o .mandatoryBLCReviewOrConsultation = true ↔ o = .basicLawCommittee) ∧
    (holdsPower .npc .modifyAnnexIII18_3 = false ∧
      holdsPower .npc .interpretBasicLaw158_1 = false ∧
      holdsPower .npc .declareWarOrEmergency18_4 = false ∧
      holdsPower .npcsc .amendBasicLaw159_1 = false ∧
      holdsPower .basicLawCommittee .amendBasicLaw159_1 = false ∧
      holdsPower .basicLawCommittee .interpretBasicLaw158_1 = false) ∧
    (mustReferToNPCSC158_3 f = true ↔
      f.adjudicatingCase = true ∧
      (f.provisionClass = .cpgAffairs ∨ f.provisionClass = .centralHKSARRelationship) ∧
      f.affectsJudgment = true ∧
      f.beforeFinalNonAppealableJudgment = true) ∧
    (f.provisionClass = .withinAutonomy →
      f.adjudicatingCase = true →
      courtMayInterpretWithoutReferral158 f = true) ∧
    (judgmentAffectedByLaterInterpretation158_3 true = false) := by
  cases o <;> cases f with
  | mk adj cls aff bef ref =>
    cases adj <;> cases cls <;> cases aff <;> cases bef <;> cases ref <;>
      simp [holdsPower, mustReferToNPCSC158_3, isExcludedClause158_3,
        courtMayInterpretWithoutReferral158, judgmentAffectedByLaterInterpretation158_3]

/-! ## Smoke checks (positive, boundary, and counterexample cases) · 驗證範例 -/

private def sampleHKSARBill (depYes legYes : Nat) (ce delegated : Bool) :
    HKSARAmendmentBillFacts :=
  { npcDeputiesTotal := 36
    npcDeputiesYes := depYes
    legcoMembersTotal := 90
    legcoMembersYes := legYes
    chiefExecutiveConsent := ce
    submittedByHKSARDelegation := delegated }

-- Boundary: exact 2/3 (24/36 deputies, 60/90 LegCo) passes; one short fails.
example :
    hksarBillSubmissionMet159 (sampleHKSARBill 24 60 true true) = true ∧
    hksarBillSubmissionMet159 (sampleHKSARBill 23 60 true true) = false ∧
    hksarBillSubmissionMet159 (sampleHKSARBill 24 59 true true) = false ∧
    hksarBillSubmissionMet159 (sampleHKSARBill 24 60 false true) = false ∧
    hksarBillSubmissionMet159 (sampleHKSARBill 24 60 true false) = false := by
  decide

-- Art. 159(1)–(4): procedurally valid HKSAR bill vs missing BLC review vs policy breach.
example :
    amendmentPermissible159
      ⟨.npc, .hksar, some (sampleHKSARBill 24 60 true true), true, false⟩ = true ∧
    amendmentPermissible159
      ⟨.npc, .hksar, some (sampleHKSARBill 24 60 true true), false, false⟩ = false ∧
    amendmentPermissible159
      ⟨.npcsc, .npcsc, none, true, false⟩ = false ∧
    amendmentPermissible159
      ⟨.npc, .stateCouncil, none, true, true⟩ = false := by
  decide

-- Art. 18(3): additions require NPCSC + both consultations + non-autonomous scope;
-- deletion of a within-autonomy entry is still permitted with NPCSC + both consultations.
example :
    annexIIIChangeValid18_3 ⟨.npcsc, .add, .defence, true, true⟩ = true ∧
    annexIIIChangeValid18_3 ⟨.npcsc, .add, .foreignAffairs, true, true⟩ = true ∧
    annexIIIChangeValid18_3 ⟨.npcsc, .add, .outsideAutonomy, true, true⟩ = true ∧
    annexIIIChangeValid18_3 ⟨.npcsc, .add, .withinAutonomy, true, true⟩ = false ∧
    annexIIIChangeValid18_3 ⟨.npcsc, .add, .defence, false, true⟩ = false ∧
    annexIIIChangeValid18_3 ⟨.npcsc, .add, .defence, true, false⟩ = false ∧
    annexIIIChangeValid18_3 ⟨.npc, .add, .defence, true, true⟩ = false ∧
    annexIIIChangeValid18_3 ⟨.npcsc, .delete, .withinAutonomy, true, true⟩ = true := by
  decide

-- Art. 18(2) & (4): national law application requires Annex III + local method,
-- or war/uncontrolled-turmoil emergency decision + CPG order.
example :
    nationalLawApplicable18 ⟨false, none, false, false, false⟩ = false ∧
    nationalLawApplicable18 ⟨true, none, false, false, false⟩ = false ∧
    nationalLawApplicable18 ⟨true, some .promulgation, false, false, false⟩ = true ∧
    nationalLawApplicable18 ⟨false, none, false, true, false⟩ = false ∧
    nationalLawApplicable18 ⟨false, none, false, true, true⟩ = true := by
  decide

-- Art. 158(3): referral triggers only on excluded clauses affecting judgment before finality.
example :
    mustReferToNPCSC158_3 ⟨true, .cpgAffairs, true, true, false⟩ = true ∧
    mustReferToNPCSC158_3 ⟨true, .centralHKSARRelationship, true, true, true⟩ = true ∧
    mustReferToNPCSC158_3 ⟨true, .withinAutonomy, true, true, false⟩ = false ∧
    mustReferToNPCSC158_3 ⟨true, .cpgAffairs, false, true, false⟩ = false ∧
    mustReferToNPCSC158_3 ⟨true, .cpgAffairs, true, false, false⟩ = false ∧
    npcscInterpretationValid158 .npcsc true = true ∧
    npcscInterpretationValid158 .npcsc false = false ∧
    npcscInterpretationValid158 .npc true = false := by
  decide

end HKLaw.AmendmentAndAnnexes
