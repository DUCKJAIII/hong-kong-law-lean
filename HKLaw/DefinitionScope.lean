import HKLaw.Authority

/-!
# Where a statutory definition can travel · 法定定義的適用範圍

Cap. 1, ss. 2, 3, 5, 10A–10B and 31(1). A paired term is only the start.
The caller must independently confirm the actual use, context and complete
legal test. An open or withheld answer entails no membership conclusion.
See docs/DEFINITION-SCOPE.md for primary texts, examples and limitations.
-/

namespace HKLaw.DefinitionScope

open HKLaw.Authority (Address Instrument)

inductive Reach where
  | general | instrument | part | division | subdivision | sectionLocal
  | subsection | paragraph | schedule | ordinanceWord | unread
  deriving Repr, DecidableEq, BEq, Inhabited

inductive Qualification where
  | plain | context | subjectContext | specialContext
  deriving Repr, DecidableEq, BEq, Inhabited

inductive Operator where
  | means | includes | includesOnly | excludes | meansPlus | meansExcept | includesExcept | unread
  deriving Repr, DecidableEq, BEq, Inhabited

/-- A terminal conjunction is evidence of wording only. The legal role of
the list must be independently verified before applying a conjunction. -/
inductive Join where
  | single | every | anyOne | listed
  deriving Repr, DecidableEq, BEq, Inhabited

structure Reading where
  reach : Reach
  anchor : String
  qualifier : Qualification
  op : Operator
  shape : Join
  count : Nat
  deriving Repr, DecidableEq, Inhabited

structure Evidence where
  en : Reading
  tc : Reading
  sameLabels : Bool
  deriving Repr, DecidableEq, Inhabited

inductive Route where
  | reviewScope | differentScope | differentQualifier | reviewAnchor
  | reviewForm | differentForm | differentList | reviewList | candidate
  deriving Repr, DecidableEq, BEq, Inhabited

def Evidence.route (e : Evidence) : Route := Id.run do
  let a := e.en
  let b := e.tc
  if a.reach == .unread || b.reach == .unread then return .reviewScope
  if a.reach != b.reach then return .differentScope
  if a.qualifier != b.qualifier then return .differentQualifier
  if a.reach == .schedule || a.reach == .ordinanceWord then return .reviewScope
  if a.anchor != b.anchor || (a.reach != .general && a.reach != .instrument &&
      (a.anchor == "-" || a.anchor.isEmpty)) then return .reviewAnchor
  if a.op == .unread || b.op == .unread then return .reviewForm
  if a.op != b.op then return .differentForm
  if a.shape != b.shape || a.count != b.count || !e.sameLabels then return .differentList
  if a.shape == .listed || (if a.shape == .single then a.count != 0 else a.count < 2)
    then return .reviewList
  return .candidate

structure Entry where
  chapter : String
  path : String
  term : String
  evidence : Evidence
  deriving Repr, Inhabited

/-- Explicit evidence of the particular use. Division etc. are ancestry
identifiers from the use site, not inferred from a section number range. -/
structure UseSite where
  chapter : String
  path : String
  term : String
  part : Option String := none
  division : Option String := none
  subdivision : Option String := none
  deriving Repr, Inhabited

inductive Expression where
  | same | grammatical | cognate | unrelated
  deriving Repr, DecidableEq, BEq, Inhabited

structure Review where
  /-- Both texts apply on the date, for this instrument, within Cap. 1 s. 2. -/
  inForceAndWithinScope : Option Bool := none
  /-- The actual words in the two authentic texts and their meanings checked. -/
  bilingualUse : Option Expression := none
  /-- Further review under s. 5 when the term itself is not used verbatim. -/
  variantChecked : Option Bool := none
  contraryIntention : Option Bool := none
  /-- Other definitions, external qualifications, priority and cross-references checked. -/
  contextCleared : Option Bool := none
  /-- An express contextual, subject-matter or other framing exception applies. -/
  expressException : Option Bool := none
  /-- The complete test and operator, including the role of the stem, checked. -/
  construction : Option Operator := none
  /-- Independent confirmation of the legal function of the listed limbs. -/
  listTest : Option Join := none
  /-- Independent evidence for an exact conferring power under s. 31(1). -/
  instrument : Option Instrument := none
  confirmedPower : Option Address := none
  identifierReview : Option Bool := none
  deriving Repr, Inhabited

def Review.validUse (r : Review) : Bool :=
  match r.bilingualUse with
  | some .same => true
  | some .cognate | some .grammatical => r.variantChecked == some true
  | _ => false

def inherited (parent child : String) (r : Review) : Bool :=
  match r.instrument, r.confirmedPower with
  | some i, some p =>
    i.chapter == child && i.offeredParent == some parent && p.chapter == parent &&
    i.english.label == some p && i.chinese.label == some p && i.basis.usable r.identifierReview
  | _, _ => false

theorem no_guessed_parent (parent child : String) (r : Review) (h : r.confirmedPower = none) :
    inherited parent child r = false := by
  unfold inherited
  rw [h]
  cases r.instrument <;> rfl

def withinPath (anchor path : String) : Bool :=
  path == anchor || path.startsWith (anchor ++ "_")

inductive Place where
  | here | outside | unknown
  deriving Repr, DecidableEq, BEq, Inhabited

def inContainer (anchor : String) : Option String → Place
  | none => .unknown
  | some key => if key = anchor then .here else .outside

def Entry.place (d : Entry) (u : UseSite) (r : Review) : Place := Id.run do
  let a := d.evidence.en
  if u.path.isEmpty || u.chapter.isEmpty || u.term.isEmpty then return .unknown
  if d.term != u.term then return .outside
  if a.reach == .general then
    return if d.chapter == "1" && d.path == "s3" then .here else .unknown
  if d.chapter != u.chapter then
    if a.reach != .instrument then return .outside
    return if inherited d.chapter u.chapter r then .here else .unknown
  return match a.reach with
    | .instrument => .here
    | .part => inContainer a.anchor u.part
    | .division => inContainer a.anchor u.division
    | .subdivision => inContainer a.anchor u.subdivision
    | .sectionLocal | .subsection | .paragraph =>
      if withinPath a.anchor u.path then .here else .outside
    | _ => .unknown

/-- Criterion membership and legal effect are separate. A negative answer
to a statutory inclusion alone leaves ordinary scope open. -/
inductive Result where
  | held (reason : Route) | outside | displaced | unknown | included | excluded | openMeaning
  deriving Repr, DecidableEq, BEq, Inhabited

structure Facts where
  /-- The full primary test, or the common stem if the simple operator has a list. -/
  core : Option Bool := none
  /-- Explicit extension or exception in a compound definition without a list. -/
  secondary : Option Bool := none
  /-- Reviewed limbs in printed order. A missing answer remains unknown. -/
  limbs : List (Option Bool) := []
  /-- Even a negative 'means' test needs separate evidence of exhaustiveness. -/
  exhaustive : Option Bool := none
  deriving Repr, Inhabited

def testList (shape : Join) (xs : List (Option Bool)) : Option Bool :=
  match shape with
  | .every =>
    if xs.contains (some false) then some false
    else if xs.contains none then none else some true
  | .anyOne =>
    if xs.contains (some true) then some true
    else if xs.contains none then none else some false
  | _ => none

def conjunct (a b : Option Bool) : Option Bool :=
  testList .every [a, b]

def positive (criterion exhaustive : Option Bool) : Result :=
  match criterion with
  | some true => .included
  | some false => if exhaustive == some true then .excluded else .openMeaning
  | none => .unknown

def applyOperator (op : Operator) (core other exhaustive : Option Bool) : Result :=
  match op with
  | .means | .includesOnly => positive core exhaustive
  | .includes => positive core none
  | .excludes =>
    match core with
    | some true => .excluded
    | some false => .openMeaning
    | none => .unknown
  | .meansPlus => positive (testList .anyOne [core, other]) exhaustive
  | .meansExcept | .includesExcept =>
    match other with
    | some true => .excluded
    | some false => positive core (if op == .meansExcept then exhaustive else none)
    | none => .unknown
  | .unread => .unknown

def Reading.test (a : Reading) (r : Review) (f : Facts) : Result := Id.run do
  if r.construction != some a.op || f.limbs.length != a.count then return .unknown
  let compound := a.op == .meansPlus || a.op == .meansExcept || a.op == .includesExcept
  if a.shape == .single then
    if !compound && f.secondary.isSome then return .unknown
    return applyOperator a.op f.core f.secondary f.exhaustive
  if r.listTest != some a.shape || f.secondary.isSome then return .unknown
  let clauses := testList a.shape f.limbs
  if compound then return applyOperator a.op f.core clauses f.exhaustive
  return applyOperator a.op (conjunct f.core clauses) none f.exhaustive

def Entry.evaluate (d : Entry) (u : UseSite) (r : Review) (f : Facts) : Result :=
  let a := d.evidence.en
  if d.evidence.route ≠ .candidate then .held d.evidence.route
  else if r.inForceAndWithinScope != some true || !r.validUse then .unknown
  else match d.place u r with
  | .outside => .outside
  | .unknown => .unknown
  | .here =>
    if r.contraryIntention = some true ∨
        (a.qualifier ≠ .plain ∧ r.expressException = some true) then .displaced
    else if r.contraryIntention ≠ some false ∨ r.contextCleared ≠ some true ∨
        (a.qualifier ≠ .plain ∧ r.expressException ≠ some false) then .unknown
    else a.test r f

theorem hold_preserved {d : Entry} (h : d.evidence.route ≠ .candidate)
    (u : UseSite) (r : Review) (f : Facts) :
    d.evaluate u r f = .held d.evidence.route := by
  simp [Entry.evaluate, h]

theorem no_default {d : Entry} (h : d.evidence.route = .candidate) (u : UseSite) (f : Facts) :
    d.evaluate u {} f = .unknown := by
  simp [Entry.evaluate, h]

/-- No operator, including an express exclusion, bypasses a scope or
contrary-intention check. This applies to every entry and set of facts. -/
theorem membership_requires_review {d : Entry} {u : UseSite} {r : Review} {f : Facts}
    (h : d.evaluate u r f = .included ∨ d.evaluate u r f = .excluded) :
    d.evidence.route = .candidate ∧ r.inForceAndWithinScope = some true ∧
    r.validUse = true ∧ d.place u r = .here ∧ r.contraryIntention = some false ∧
    r.contextCleared = some true ∧
    (d.evidence.en.qualifier ≠ .plain → r.expressException = some false) := by
  by_cases h₁ : d.evidence.route = .candidate
  · simp only [Entry.evaluate, h₁, ne_eq, not_true_eq_false, ↓reduceIte] at h
    cases h₂ : d.place u r <;> simp [h₂] at h <;> grind
  · simp [hold_preserved h₁] at h

theorem no_inverse (x e : Option Bool) :
    applyOperator .includes (some false) x e = .openMeaning ∧
    applyOperator .excludes (some false) x e = .openMeaning := by exact ⟨rfl, rfl⟩

theorem express_exclusion (x e : Option Bool) :
    applyOperator .meansExcept x (some true) e = .excluded ∧
    applyOperator .includesExcept x (some true) e = .excluded := by exact ⟨rfl, rfl⟩

theorem boundary :
    withinPath "s34" "s34_6" = true ∧ withinPath "s34" "s34A" = false ∧
    withinPath "s34_1" "s34_10" = false := by decide +kernel

theorem list_uncertainty :
    testList .every [some true, none] = none ∧
    testList .anyOne [some false, none] = none ∧
    testList .every [some false, none] = some false ∧
    testList .anyOne [some true, none] = some true := by decide

namespace Examples

/-- Synthetic review inputs for the worked examples only. The confirmed
operator and list semantics must be supplied separately from extraction. -/
def assumeReview (op : Operator) (shape : Join := .single) : Review :=
  { inForceAndWithinScope := some true, bilingualUse := some .same,
    contextCleared := some true, contraryIntention := some false,
    expressException := some false, construction := some op, listTest := some shape }

def adult (years : Nat) : Facts :=
  { core := some (decide (18 ≤ years)), exhaustive := some true }

/-- Cap. 57 s. 2(1). Evidence about recognition by the employer is an
independent fact. It is not the result of evaluating 'wages'. -/
def tips (receivedInCourseAndConnection paidOrDerivedFromOthers recognizedByEmployer :
    Option Bool) : Facts :=
  { core := receivedInCourseAndConnection, limbs := [paidOrDerivedFromOthers, recognizedByEmployer],
    exhaustive := some true }

/-- Eleven statutory exclusion predicates in printed order. Each includes
its own qualifications. The stem and ss. 2(2) and (3) are checked separately. -/
structure Exclusions where
  accommodationEtc : Option Bool := none
  employerRetirementContribution : Option Bool := none
  gratuitousOrDiscretionaryCommission : Option Bool := none
  gratuitousOrDiscretionaryAttendance : Option Bool := none
  nonRecurrentTravel : Option Bool := none
  actualTravelExpenses : Option Bool := none
  travelConcession : Option Bool := none
  specialExpenses : Option Bool := none
  partIIAEndOfYearPayment : Option Bool := none
  completionOrTerminationGratuity : Option Bool := none
  gratuitousOrDiscretionaryAnnualBonus : Option Bool := none
  deriving Repr, Inhabited

def wages (monetaryRemunerationForContractWork : Option Bool) (e : Exclusions) : Facts :=
  { core := monetaryRemunerationForContractWork, exhaustive := some true,
    limbs := [e.accommodationEtc, e.employerRetirementContribution,
      e.gratuitousOrDiscretionaryCommission, e.gratuitousOrDiscretionaryAttendance,
      e.nonRecurrentTravel, e.actualTravelExpenses, e.travelConcession, e.specialExpenses,
      e.partIIAEndOfYearPayment, e.completionOrTerminationGratuity,
      e.gratuitousOrDiscretionaryAnnualBonus] }

/-- Cap. 57 s. 2(2). Only the exception to the specified calculations'
overtime disregard. Use exact monthly averages on a common positive scale.
The caller checks the purpose and applicable dates and period under (2)–(2B). -/
def overtimeException (listedPurpose periodChecked constantPay : Option Bool)
    (overtimeAverage wageAverage : Nat) : Option Bool :=
  if listedPurpose != some true then none
  else if constantPay == some true then some true
  else if periodChecked != some true || wageAverage == 0 then none
  else testList .anyOne [constantPay, some (decide (wageAverage ≤ overtimeAverage * 5))]

theorem overtime_threshold (o w : Nat) (positiveWages : 0 < w) :
    overtimeException (some true) (some true) (some false) o w = some true ↔ w ≤ o * 5 := by
  by_cases h : w ≤ o * 5
  · simp [overtimeException, Nat.ne_of_gt positiveWages, h]
    rfl
  · simp [overtimeException, Nat.ne_of_gt positiveWages, h]
    decide

theorem overtime_boundaries :
    overtimeException (some true) (some true) (some false) 199 1000 = some false ∧
    overtimeException (some true) (some true) (some false) 200 1000 = some true ∧
    overtimeException (some true) none (some true) 0 0 = some true ∧
    overtimeException (some true) (some true) none 199 1000 = none ∧
    overtimeException (some true) (some true) (some false) 0 0 = none := by decide

end Examples

structure Checked where
  rows : List Entry
  size : Nat
  candidates : Nat
  listed : Nat
  checked : rows.length = size ∧
    (rows.filter (fun d => d.evidence.route == .candidate)).length = candidates ∧
    (rows.filter (fun d => d.evidence.route == .candidate && d.evidence.en.count > 0)).length = listed

def Checked.lookup (b : Checked) (chapter path term : String) : Option Entry :=
  b.rows.find? fun d => d.chapter == chapter && d.path == path && d.term == term

theorem Checked.every_entry (b : Checked) (u : UseSite) (r : Review) (f : Facts) :
    (b.rows.map (fun d => d.evaluate u r f)).length = b.size := by
  rw [List.length_map]
  exact b.checked.1

end HKLaw.DefinitionScope
