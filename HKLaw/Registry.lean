import HKLaw.Current

/-!
# Catalogue checks

The claim checked for each block is small and inspectable. These counters
describe the publisher's records in the saved English projection. No count
asserts that a provision applies to a person or event.
-/

namespace HKLaw.Registry

open HKLaw.Current

structure Counts where
  records : Nat
  current : Nat
  broadInEffect : Nat
  ceased : Nat
  notYet : Nat
  suspended : Nat
  rearranged : Nat
  replaced : Nat
  pencil : Nat
  deriving Repr, DecidableEq

def zero : Counts := ⟨0, 0, 0, 0, 0, 0, 0, 0, 0⟩

def plus (a b : Counts) : Counts :=
  ⟨a.records + b.records, a.current + b.current,
   a.broadInEffect + b.broadInEffect, a.ceased + b.ceased,
   a.notYet + b.notYet, a.suspended + b.suspended,
   a.rearranged + b.rearranged, a.replaced + b.replaced,
   a.pencil + b.pencil⟩

def one (e : Edition) : Counts :=
  ⟨1, if e.latest = some true then 1 else 0,
   if e.status = .inEffect then 1 else 0,
   if e.status = .ceased then 1 else 0,
   if e.status = .notYet then 1 else 0,
   if e.route = .checkSuspension then 1 else 0,
   if e.route = .traceRearrangement then 1 else 0,
   if e.route = .traceReplacement then 1 else 0,
   if e.pencilMarked = some true then 1 else 0⟩

def total (counts : List Counts) : Counts := counts.foldr plus zero

structure Part where
  rows : List Edition
  counts : Counts
  checked : total (rows.map one) = counts

/-- Counts of records really are row counts, independently of any status field. -/
theorem record_total (rows : List Edition) :
    (total (rows.map one)).records = rows.length := by
  induction rows with
  | nil => rfl
  | cons r rs ih =>
    change 1 + (total (rs.map one)).records = rs.length + 1
    rw [ih, Nat.add_comm]

theorem part_length (p : Part) : p.counts.records = p.rows.length := by
  rw [← p.checked, record_total]

end HKLaw.Registry
