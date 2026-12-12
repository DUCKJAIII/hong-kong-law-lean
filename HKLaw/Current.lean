import HKLaw.SourceText

/-!
# Current HKeL collection

An edition is the record selected by a list, including records that describe
a repeal. A link is put in one primary bucket. In particular, looking up a
chapter code never entails looking up a subsection or deciding applicability.
See scripts/current.py for the extraction boundary.
-/

namespace HKLaw.Current

inductive Kind where
  | ordinance
  | subsidiary
  | instrument
  deriving DecidableEq, Repr

inductive Category where
  | inEffect
  | notYet
  | ceased
  | other (raw : String)
  deriving DecidableEq, Repr

/-- Preserve the two distinct dimensions and also the finer status code. -/
structure Edition where
  chapter : String
  kind : Kind
  parent : String
  versionDate : String
  latest : Option Bool
  pencilMarked : Option Bool
  status : Category
  statusCode : Option Nat
  deriving DecidableEq, Repr

def Edition.describesCessation (e : Edition) : Bool :=
  decide (e.status = .ceased)

def Edition.latestInactive (e : Edition) : Bool :=
  e.latest == some true && e.describesCessation

/-- The two facts can be true of one and the same record. -/
theorem latest_inactive_iff (e : Edition) :
    e.latestInactive = true ↔ e.latest = some true ∧ e.status = .ceased := by
  simp [Edition.latestInactive, Edition.describesCessation]

/-- A routing label for source checks. It has no effect on a legal text. -/
inductive Route where
  | examineOrdinary
  | checkCommencement
  | checkSuspension
  | traceRearrangement
  | traceReplacement
  | checkSavings
  | investigate
  deriving DecidableEq, Repr

def Edition.route (e : Edition) : Route :=
  match e.status, e.statusCode with
  | .inEffect, some 1 => .examineOrdinary
  | .inEffect, some 5 => .checkSuspension
  | .notYet, some 6 => .checkCommencement
  | .ceased, some 29 => .traceRearrangement
  | .ceased, some 19 => .traceReplacement
  | .ceased, _ => .checkSavings
  | _, _ => .investigate

theorem suspended_route (e : Edition) (broad : e.status = .inEffect)
    (detail : e.statusCode = some 5) : e.route = .checkSuspension := by
  simp [Edition.route, broad, detail]

structure LinkCounts where
  localUnique : Nat
  localMissing : Nat
  localAmbiguous : Nat
  chapterListed : Nat
  chapterUnlisted : Nat
  conflictingLink : Nat
  otherHref : Nat
  namedFragmentUnchecked : Nat
  noLink : Nat
  deriving Repr, DecidableEq

def LinkCounts.review (c : LinkCounts) : Nat :=
  c.localMissing + c.localAmbiguous + c.chapterUnlisted + c.conflictingLink

def LinkCounts.unchecked (c : LinkCounts) : Nat :=
  c.otherHref + c.namedFragmentUnchecked + c.noLink

def LinkCounts.total (c : LinkCounts) : Nat :=
  c.localUnique + c.chapterListed + c.review + c.unchecked

theorem no_link_warnings_iff (c : LinkCounts) :
    c.review = 0 ↔ c.localMissing = 0 ∧ c.localAmbiguous = 0 ∧
      c.chapterUnlisted = 0 ∧ c.conflictingLink = 0 := by
  unfold LinkCounts.review
  omega

/-- A clean automatic review can still leave a reference completely unresolved. -/
theorem clean_with_unresolved :
    ∃ c : LinkCounts, c.review = 0 ∧ c.unchecked > 0 ∧ c.total = 1 := by
  exact ⟨⟨0, 0, 0, 0, 0, 0, 0, 0, 1⟩, by decide⟩

structure MainCounts where
  sections : Nat
  articles : Nat
  schedules : Nat
  annexes : Nat
  deriving Repr, DecidableEq

structure Document where
  edition : Edition
  language : SourceText.Language
  digest : SourceText.Fingerprint
  mainBody : MainCounts
  links : LinkCounts
  deriving Repr, DecidableEq

def Document.total (r : Document) : Nat := r.links.total
def Document.review (r : Document) : Nat := r.links.review
def Document.unchecked (r : Document) : Nat := r.links.unchecked

/-- Small, individually checked blocks keep elaboration local. -/
structure Block where
  rows : List Document
  count : Nat
  total : Nat
  review : Nat
  unchecked : Nat
  checked : rows.length = count ∧
    (rows.map Document.total).sum = total ∧
    (rows.map Document.review).sum = review ∧
    (rows.map Document.unchecked).sum = unchecked

end HKLaw.Current
