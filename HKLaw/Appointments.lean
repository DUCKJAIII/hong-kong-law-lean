import Std

/-!
# Personal appointments under Cap. 1, ss. 2(1), 42(a) and 42(c)

The source reading is conditional. A power to appoint and a duty to appoint
can each carry further *powers* concerning the person appointed. This module
does not model the formation or dissolution of bodies in s. 42(b).
See docs/APPOINTMENTS.md for the filters, review inputs and limits.
-/
namespace HKLaw.Appointments

structure Location where
  chapter : String
  version : String
  printed : String
  enPosition : Nat
  tcPosition : Nat
  deriving Repr, DecidableEq

inductive English where
  | may | shall | must
  deriving Repr, DecidableEq

inductive Chinese where
  | ke | xu | bixu
  deriving Repr, DecidableEq

inductive Mandate where
  | authority | duty
  deriving Repr, DecidableEq

def English.reading : English → Mandate
  | .may => .authority
  | .shall | .must => .duty

def Chinese.reading : Chinese → Mandate
  | .ke => .authority
  | .xu | .bixu => .duty

/-- A lexical category. It does not settle who is eligible to hold office. -/
inductive ObjectHead where
  | person | member | publicOfficer | auditor | judge | secretary | chair
  | legalPractitioner | legalAdviser
  deriving Repr, DecidableEq

inductive Condition where
  | recommendation | approval | consent
  deriving Repr, DecidableEq

/-- Party labels are interpreted within one provision, never globally. -/
structure Requirement where
  kind : Condition
  party : String
  prior : Bool := false
  deriving Repr, DecidableEq

inductive Hint where
  | unmarked | councilRecommendation | chiefJusticeRecommendation
  | fsApproval | priorFSApproval | priorCEApproval | secretaryApproval
  deriving Repr, DecidableEq

def Hint.required : Hint → Option Requirement
  | .unmarked => none
  | .councilRecommendation => some ⟨.recommendation, "Council", false⟩
  | .chiefJusticeRecommendation => some ⟨.recommendation, "Chief Justice", false⟩
  | .fsApproval => some ⟨.approval, "Financial Secretary", false⟩
  | .priorFSApproval => some ⟨.approval, "Financial Secretary", true⟩
  | .priorCEApproval => some ⟨.approval, "Chief Executive", true⟩
  | .secretaryApproval => some ⟨.approval, "Secretary", false⟩

structure Row where
  loc : Location
  actorEN : String
  actorTC : String
  en : English
  tc : Chinese
  objectEN : ObjectHead
  objectTC : ObjectHead
  hintEN : Hint
  hintTC : Hint
  maxYearsEN : Option Nat := none
  maxYearsTC : Option Nat := none
  deriving Repr, DecidableEq

/-- The paired lexical reading. Actor alignment is checked during extraction. -/
def Row.mandate (r : Row) : Option Mandate :=
  if r.en.reading = r.tc.reading ∧ r.objectEN = r.objectTC ∧ r.hintEN = r.hintTC ∧
      r.maxYearsEN = r.maxYearsTC then
    some r.en.reading
  else none

theorem aligned (r : Row) (m : Mandate) :
    r.mandate = some m ↔ r.en.reading = m ∧ r.tc.reading = m ∧
      r.objectEN = r.objectTC ∧ r.hintEN = r.hintTC ∧ r.maxYearsEN = r.maxYearsTC := by
  unfold Row.mandate
  split <;> simp_all <;> grind

/-- Section 42(a) supplies the first six alternatives. Section 42(c)
supplies the seventh. None of them is a duty to take the action. -/
inductive Power where
  | remove | suspend | dismiss | revokeAppointment | reappoint | reinstate | specifyTerm
  deriving Repr, DecidableEq

structure Proposal where
  loc : Location
  power : Power
  /-- Identifies this case, person, proposed act and time in the reviewer's records. -/
  caseKey : String
  /-- Only a proposal to specify a term in positive whole years uses this field. -/
  years : Option Nat := none
  deriving Repr, DecidableEq

structure Response where
  /-- An original appointment alone has no proposal under s. 42. -/
  proposal : Option Proposal
  requirement : Requirement
  /-- Includes the correct party, timing, form and scope for this proposal. -/
  met : Bool
  deriving Repr, DecidableEq

structure Review where
  proposal : Option Proposal := none
  applicableVersionAndScope : Option Bool := none
  grantAsRead : Option Bool := none
  holderActingUnderThisGrant : Option Bool := none
  personAppointedUnderThisGrant : Option Bool := none
  contraryIntentionForThisPower : Option Bool := none
  otherConditionsMet : Option Bool := none
  /-- Complete *conjunctive* list after review. Missing and empty are distinct. -/
  requirements : Option (List Requirement) := none
  responses : List Response := []
  deriving Repr

inductive Outcome where
  | unknown | outside | conditionFailed | power (action : Power)
  deriving Repr, DecidableEq

/-- Accept only one matching response, even if two answers appear consistent. -/
def answer (p : Proposal) (q : Requirement) (xs : List Response) : Option Bool :=
  match xs.filter (fun x => decide (x.proposal = some p ∧ x.requirement = q)) with
  | [x] => some x.met
  | _ => none

theorem original_not_carried (p : Proposal) (q : Requirement) (xs : List Response)
    (req : Requirement) (b : Bool) :
    answer p q (⟨none, req, b⟩ :: xs) = answer p q xs := by
  simp [answer]

theorem other_proposal_not_carried (p p' : Proposal) (q : Requirement) (xs : List Response)
    (req : Requirement) (b : Bool) (h : p' ≠ p) :
    answer p q (⟨some p', req, b⟩ :: xs) = answer p q xs := by
  simp [answer, h]

/-- The absence of a cue leaves the legal question open. A visible cue must be retained. -/
def includesHint (hint : Hint) (qs : List Requirement) : Prop :=
  match hint.required with
  | none => True
  | some q => q ∈ qs

instance (hint : Hint) (qs : List Requirement) : Decidable (includesHint hint qs) := by
  unfold includesHint
  cases hint.required <;> infer_instance

def proviso (p : Proposal) (hint : Hint) (review : Review) : Outcome :=
  match review.requirements with
  | none => .unknown
  | some qs =>
      if includesHint hint qs ∧ qs.Nodup ∧ qs.all (fun q => !q.party.isEmpty) = true then
        let answers := qs.map fun q => answer p q review.responses
        if none ∈ answers then .unknown
        else if some false ∈ answers then .conditionFailed
        else .power p.power
      else .unknown

theorem missing_requirement_blocks (p : Proposal) (hint : Hint) (r : Review)
    (qs : List Requirement) (h : r.requirements = some qs) (q : Requirement)
    (visible : hint.required = some q) (missing : q ∉ qs) :
    proviso p hint r = .unknown := by
  simp [proviso, h, includesHint, visible, missing]

/-- An affirmative conclusion needs positive evidence for *every* listed
recommendation, approval and consent for this very proposal. -/
theorem every_condition_met (p : Proposal) (hint : Hint) (r : Review)
    (qs : List Requirement) (h : r.requirements = some qs)
    (ok : proviso p hint r = .power p.power) :
    ∀ q ∈ qs, answer p q r.responses = some true := by
  simp only [proviso, h] at ok
  split at ok
  · split at ok
    · contradiction
    · rename_i noMissing
      split at ok
      · contradiction
      · rename_i noFailure
        intro q hq
        cases e : answer p q r.responses with
        | none => exact False.elim (noMissing (List.mem_map.mpr ⟨q, hq, e⟩))
        | some b =>
          cases b with
          | false => exact False.elim (noFailure (List.mem_map.mpr ⟨q, hq, e⟩))
          | true => rfl
  · contradiction

/-- This extra check concerns a proposal to specify the length of the
appointment, not the exercise of other powers. No match is not a legal finding
that no cap exists. Any other constraints still need a separate review. -/
def termCheck (p : Proposal) (maxYears : Option Nat) : Option Bool :=
  match p.power, p.years with
  | .specifyTerm, some (n + 1) => some (maxYears.all fun m => decide (n + 1 ≤ m))
  | .specifyTerm, _ => none
  | _, none => some true
  | _, some _ => none

theorem overlong (loc : Location) (key : String) (n m : Nat) (h : m < n) :
    termCheck ⟨loc, .specifyTerm, key, some n⟩ (some m) = some false := by
  cases n with
  | zero => omega
  | succ n => simp [termCheck, Nat.not_le_of_gt h]

/-- Outside means that this narrow inference is inapplicable. It does not say
that a different statutory source cannot empower the same action. -/
def evaluate (row : Row) (p : Proposal) (r : Review) : Outcome :=
  if row.mandate.isNone || p.loc != row.loc || p.caseKey.isEmpty || r.proposal != some p then
    .unknown
  else
    match r.applicableVersionAndScope, r.grantAsRead, r.holderActingUnderThisGrant,
          r.personAppointedUnderThisGrant, r.contraryIntentionForThisPower, r.otherConditionsMet with
    | some true, some true, some true, some true, some false, some true =>
      match termCheck p row.maxYearsEN with
      | none => .unknown
      | some false => .conditionFailed
      | some true => proviso p row.hintEN r
    | some _, some _, some _, some _, some _, some _ => .outside
    | _, _, _, _, _, _ => .unknown

theorem no_default (row : Row) (p : Proposal) : evaluate row p {} = .unknown := by
  simp [evaluate]

theorem power_requires_review (row : Row) (p : Proposal) (r : Review) (action : Power)
    (ok : evaluate row p r = .power action) :
    r.applicableVersionAndScope = some true ∧ r.grantAsRead = some true ∧
    r.holderActingUnderThisGrant = some true ∧ r.personAppointedUnderThisGrant = some true ∧
    r.contraryIntentionForThisPower = some false ∧ r.otherConditionsMet = some true ∧
    termCheck p row.maxYearsEN = some true ∧ proviso p row.hintEN r = .power action := by
  unfold evaluate at ok
  split at ok
  · contradiction
  · split at ok
    · split at ok <;> simp_all
    · contradiction
    · contradiction

/-- Every affirmative result belongs to the reviewed source and proposal. -/
theorem source_bound (row : Row) (p : Proposal) (r : Review) (action : Power)
    (ok : evaluate row p r = .power action) :
    row.mandate ≠ none ∧ p.loc = row.loc ∧ p.caseKey ≠ "" ∧
      r.proposal = some p := by
  unfold evaluate at ok
  split at ok
  · contradiction
  · rename_i h
    simp [or_assoc] at h
    exact h

/-- Even for a duty to appoint, a positive result is the requested power
only, and every condition on the reviewed list has a matching response. -/
theorem authorized_action (row : Row) (p : Proposal) (r : Review) (action : Power)
    (ok : evaluate row p r = .power action) :
    action = p.power ∧ ∃ qs, r.requirements = some qs ∧ includesHint row.hintEN qs ∧
      ∀ q ∈ qs, answer p q r.responses = some true := by
  obtain ⟨_, _, _, _, _, _, _, hp⟩ := power_requires_review row p r action ok
  have h := hp
  cases hr : r.requirements with
  | none => simp [proviso, hr] at h
  | some qs =>
    simp only [proviso, hr] at h
    split at h
    · rename_i required
      split at h
      · contradiction
      · split at h
        · contradiction
        · cases h
          exact ⟨rfl, qs, rfl, required.1, every_condition_met p row.hintEN r qs hr hp⟩
    · contradiction

end HKLaw.Appointments
