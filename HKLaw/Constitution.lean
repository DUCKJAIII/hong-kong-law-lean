import HKLaw.References

/-!
# Selected gates in the Basic Law of the Hong Kong SAR

The predicates test only the stated facts. They do not confer office,
pass a bill, or determine whether an exercise of discretion was lawful.
Text and pinpoints: https://www.basiclaw.gov.hk/en/basiclaw/chapter4.html
and https://www.basiclaw.gov.hk/en/basiclaw/chapter8.html
-/

namespace HKLaw.Constitution

/-! ## Articles 44, 55, 61 and 71 · office qualifications -/

/-- Residence is a continuous period of ordinary residence in Hong Kong,
already established in completed years. Nationality and residence are inputs. -/
structure Facts where
  chineseCitizen : Bool
  permanentResident : Bool
  foreignRightOfAbode : Bool
  age : Nat
  residence : Nat
  deriving Repr, DecidableEq

def sharedStatus (p : Facts) : Bool :=
  p.chineseCitizen && p.permanentResident && !p.foreignRightOfAbode

def chiefExecutive44 (p : Facts) : Bool :=
  sharedStatus p && decide (40 ≤ p.age ∧ 20 ≤ p.residence)

def principalOfficial61 (p : Facts) : Bool :=
  sharedStatus p && decide (15 ≤ p.residence)

/-- Membership is required in addition to the shared personal qualifications.
Election by members is a separate act, outside this predicate. -/
def president71 (p : Facts) (member : Bool) : Bool :=
  member && chiefExecutive44 p

theorem article44_implies_article61 {p : Facts} (h : chiefExecutive44 p = true) :
    principalOfficial61 p = true := by
  simp only [chiefExecutive44, principalOfficial61, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  exact ⟨h.1, by omega⟩

theorem president_qualification_iff (p : Facts) (member : Bool) :
    president71 p member = true ↔ member = true ∧ chiefExecutive44 p = true := by
  simp [president71]

theorem qualification_separation :
    principalOfficial61 ⟨true, true, false, 40, 19⟩ = true ∧
    chiefExecutive44 ⟨true, true, false, 40, 19⟩ = false ∧
    chiefExecutive44 ⟨true, true, false, 40, 20⟩ = true ∧
    chiefExecutive44 ⟨true, true, true, 40, 20⟩ = false := by decide

/-! ## Articles 49, 67, 73(9), 79(6)–(7), 159 · distinct denominators -/

/-- Include a positive denominator and reject impossible affirmative counts. -/
def twoThirds (denominator yes : Nat) : Bool :=
  decide (0 < denominator ∧ yes ≤ denominator ∧ 2 * denominator ≤ 3 * yes)

theorem twoThirds_iff (n yes : Nat) :
    twoThirds n yes = true ↔ 0 < n ∧ yes ≤ n ∧ (2 * n + 2) / 3 ≤ yes := by
  simp only [twoThirds, decide_eq_true_eq]
  omega

theorem twoThirds_monotone {n a b : Nat} (h : twoThirds n a = true)
    (more : a ≤ b) (valid : b ≤ n) : twoThirds n b = true := by
  simp only [twoThirds, decide_eq_true_eq] at h ⊢
  omega

/-- Article 67. Count the union once, even if both characteristics apply. -/
def minorityCeiling67 (total nonChineseOrForeignAbode : Nat) : Bool :=
  decide (0 < total ∧ 5 * nonChineseOrForeignAbode ≤ total)

theorem ceiling_full_council (n : Nat) : minorityCeiling67 90 n = true ↔ n ≤ 18 := by
  simp only [minorityCeiling67, decide_eq_true_eq]
  omega

/-- Article 73(9), initiation threshold only. The evidential, procedural
and referral steps are not discharged by these counts. -/
def initiation73 (total signers : Nat) : Bool :=
  decide (0 < total ∧ signers ≤ total ∧ total ≤ 4 * signers)

theorem initiation_full_council (n : Nat) :
    initiation73 90 n = true ↔ 23 ≤ n ∧ n ≤ 90 := by
  simp only [initiation73, decide_eq_true_eq]
  omega

/-- Article 79(6)–(7) counts members present, subject here to a plenary
quorum under Article 75. Only the numerical part of the motion is tested. -/
def vote79 (total present yes : Nat) : Bool :=
  decide (present ≤ total ∧ total ≤ 2 * present) && twoThirds present yes

theorem full_threshold_suffices_for_present {total present yes : Nat}
    (attendance : present ≤ total) (votes : yes ≤ present)
    (h : twoThirds total yes = true) : vote79 total present yes = true := by
  simp only [vote79, twoThirds, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  omega

theorem denominators_matter :
    vote79 90 45 30 = true ∧ twoThirds 90 30 = false ∧
    vote79 90 44 44 = false ∧ twoThirds 90 59 = false ∧
    twoThirds 90 60 = true := by decide

/-- Article 159, only the three consents for submission by the HKSAR
delegation. Not a vote to enact an amendment of the Basic Law. -/
def localProposal159 (deputies deputiesYes members membersYes : Nat) (ce : Bool) : Bool :=
  twoThirds deputies deputiesYes && twoThirds members membersYes && ce

theorem proposal_requires_ce (d dy m my : Nat) :
    localProposal159 d dy m my false = false := by
  simp [localProposal159]

theorem proposal_local_thresholds (dy my : Nat) (ce : Bool) :
    localProposal159 36 dy 90 my ce = true ↔
      24 ≤ dy ∧ dy ≤ 36 ∧ 60 ≤ my ∧ my ≤ 90 ∧ ce = true := by
  simp only [localProposal159, twoThirds, Bool.and_eq_true, decide_eq_true_eq]
  constructor
  · intro h
    exact ⟨by omega, by omega, by omega, by omega, h.2⟩
  · intro h
    exact ⟨by omega, h.2.2.2.2⟩

/-! ## Article 49 → 50 · incorporation of conditions and consequence

Limit the comparison to a returned original bill passed again, followed
by refusal to sign. The budget/other important bill branch in Article 50
does not pass through Article 49. The result is a permission, not an order.
-/

structure BillFacts where
  originalReturned : Bool
  allMembers : Nat
  votedForAgain : Nat
  refusedSignature : Bool
  noConsensusAfterConsultations : Bool
  executiveCouncilConsulted : Bool
  alreadyDissolvedThisTerm : Bool
  deriving Repr, DecidableEq

def billTrigger (f : BillFacts) : Bool :=
  f.originalReturned && twoThirds f.allMembers f.votedForAgain && f.refusedSignature

def dissolutionConditions (f : BillFacts) : Bool :=
  f.noConsensusAfterConsultations && f.executiveCouncilConsulted && !f.alreadyDissolvedThisTerm

def dissolutionRoute (reading : Reading) (f : BillFacts) : Bool :=
  reading.permits (billTrigger f) (dissolutionConditions f)

theorem no_repeat_dissolution (f : BillFacts) (used : f.alreadyDissolvedThisTerm = true) :
    dissolutionRoute .ground f = false := by
  simp [dissolutionRoute, Reading.permits, dissolutionConditions, used]

theorem ground_needs_both_consultations {f : BillFacts}
    (h : dissolutionRoute .ground f = true) :
    f.noConsensusAfterConsultations = true ∧ f.executiveCouncilConsulted = true := by
  simp only [dissolutionRoute, Reading.permits, dissolutionConditions, Bool.and_eq_true] at h
  exact h.2.1

theorem dissolution_counterfactual :
    let f : BillFacts := ⟨true, 90, 60, true, true, true, true⟩
    dissolutionRoute .ground f = false ∧ dissolutionRoute .consequence f = true := by decide

/-! ## Article 53(2) → 53(1) · importing only the acting order

The enumerated state avoids assuming that a vacant office has a temporarily
incapacitated incumbent. No claim is made about the appointment of a successor.
-/

inductive Situation where
  | inOffice
  | shortInability
  | vacant
  deriving Repr, DecidableEq, BEq

inductive Office where
  | administration
  | finance
  | justice
  deriving Repr, DecidableEq, BEq

def order53 : List Office := [.administration, .finance, .justice]

def vacancyOrder (reading : Reading) (s : Situation) : Option (List Office) :=
  reading.applyTo (s == .vacant) (s == .shortInability) order53

def actingOrder (s : Situation) : Option (List Office) :=
  if s == .shortInability then some order53 else vacancyOrder .consequence s

theorem condition_import_blocks_every_vacancy (s : Situation) :
    vacancyOrder .ground s = none := by
  cases s <;> decide

theorem vacancy_preserves_order :
    vacancyOrder .consequence .vacant = some [.administration, .finance, .justice] ∧
    actingOrder .vacant = actingOrder .shortInability := by decide

theorem acting_order_iff (s : Situation) :
    actingOrder s = some order53 ↔ s = .shortInability ∨ s = .vacant := by
  cases s <;> decide

/-- First available substantive office in the model. Availability is supplied,
not derived from leave, vacancy or the status of any acting appointee. -/
def actingOffice (s : Situation) (admin finance justice : Bool) : Option Office :=
  match actingOrder s with
  | none => none
  | some order => order.find? fun office =>
    match office with
    | .administration => admin
    | .finance => finance
    | .justice => justice

/-- Announcements of 12 March and 25 May 2005. See docs/REFERENCES.md.
No assumption about the availability of later officers is necessary. -/
theorem vacancy_practice_2005 (fin just : Bool) :
    actingOffice .vacant true fin just = some .administration ∧
    actingOffice .vacant false true just = some .finance := by
  cases fin <;> cases just <;> decide

theorem listed_order_exhausted (s : Situation) :
    actingOffice s false false false = none := by
  cases s <;> decide

/-! ## Articles 88–90 · distinct judicial procedures -/

inductive JudicialPost where
  | chiefJustice
  | otherCFA
  | highCourtChiefJudge
  | otherJudge
  deriving Repr, DecidableEq, BEq

def needsEndorsement90 (post : JudicialPost) : Bool := post != .otherJudge

/-- Composition only, excluding the identity of the appointing authority
and all other predicates for investigation, recommendation and removal. -/
def tribunalSize89 (post : JudicialPost) (localJudges : Nat) : Bool :=
  if post == .chiefJustice then decide (5 ≤ localJudges) else decide (3 ≤ localJudges)

theorem tribunal_floor (post : JudicialPost) (n : Nat)
    (h : tribunalSize89 post n = true) : 3 ≤ n := by
  unfold tribunalSize89 at h
  split at h <;> simp only [decide_eq_true_eq] at h <;> omega

theorem chief_judges_distinguished :
    needsEndorsement90 .chiefJustice = true ∧
    needsEndorsement90 .highCourtChiefJudge = true ∧
    tribunalSize89 .chiefJustice 4 = false ∧
    tribunalSize89 .chiefJustice 5 = true ∧
    tribunalSize89 .highCourtChiefJudge 3 = true := by decide

end HKLaw.Constitution
