import Std

/-!
# Three proposed XML href changes

The edition, anchor, visible label and parallel language evidence are inputs.
The review function is pure. It makes no determination of legal effect.
See docs/LINKS.md for the separate XML and digest checks.
-/

namespace HKLaw.Links

inductive Language where
  | en
  | tc
  deriving Repr, DecidableEq

structure Anchor where
  chapter : String
  date : String
  temporalId : String
  container : String
  deriving Repr, DecidableEq

structure Link where
  anchor : Anchor
  language : Language
  label : String
  href : String
  deriving Repr, DecidableEq

structure Candidate where
  observed : Link
  peer : Link
  proposed : String
  deriving Repr, DecidableEq

/-- These facts must be verified externally for the selected edition pair. -/
structure Checks where
  sourceCount : Nat
  peerCount : Nat
  editionsVerified : Bool
  targetConfirmedInBoth : Bool
  deriving Repr, DecidableEq

/-- A trial requires one occurrence in each language, the expected original
link, the parallel destination and independently checked target evidence. -/
def trial (c : Candidate) (checks : Checks) (source parallel : Link) : Option Link :=
  if checks.sourceCount = 1 ∧ checks.peerCount = 1 ∧ checks.editionsVerified = true ∧
      checks.targetConfirmedInBoth = true ∧ source = c.observed ∧ parallel = c.peer ∧
      source.anchor = parallel.anchor ∧ source.language ≠ parallel.language ∧
      source.href ≠ c.proposed ∧ parallel.href = c.proposed then
    some { source with href := c.proposed }
  else none

theorem only_destination {c : Candidate} {checks : Checks} {source parallel result : Link}
    (h : trial c checks source parallel = some result) :
    result.anchor = source.anchor ∧ result.language = source.language ∧
    result.label = source.label ∧ result.href = parallel.href ∧ result.href ≠ source.href := by
  unfold trial at h
  split at h
  · rename_i ok
    obtain ⟨_, _, _, _, _, _, _, _, different, agrees⟩ := ok
    rw [← Option.some.inj h]
    exact ⟨rfl, rfl, rfl, agrees.symm, Ne.symm different⟩
  · contradiction

theorem other_link {c : Candidate} {checks : Checks} {source parallel : Link}
    (different : source ≠ c.observed) : trial c checks source parallel = none := by
  simp [trial, different]

theorem no_repeat {c : Candidate} {checks : Checks} {source parallel result : Link}
    (h : trial c checks source parallel = some result) :
    trial c checks result parallel = none := by
  have dest := (only_destination h).2.2.2.1
  unfold trial
  split
  · rename_i ok
    obtain ⟨_, _, _, _, _, _, _, _, different, agrees⟩ := ok
    exact (different (dest.trans agrees)).elim
  · rfl

def revenue : Candidate :=
  let anchor : Anchor := ⟨"112", "2026-11-13", "s14A_4", "def"⟩
  ⟨⟨anchor, .en, "Cap. 622", "/hk/cap32"⟩, ⟨anchor, .tc, "第622章", "/hk/cap622"⟩,
   "/hk/cap622"⟩

def stamp : Candidate :=
  let anchor : Anchor := ⟨"117", "2026-11-16", "s29B_11_a", "content"⟩
  ⟨⟨anchor, .tc, "第177章", "/hk/cap77"⟩, ⟨anchor, .en, "Cap. 177", "/hk/cap177"⟩,
   "/hk/cap177"⟩

def toll : Candidate :=
  let anchor : Anchor := ⟨"594B", "2021-07-02", "sch2A", "note"⟩
  ⟨⟨anchor, .tc, "第4D條", "/hk/cap594D/s4D"⟩, ⟨anchor, .en, "s. 4D", "/hk/cap594B/s4D"⟩,
   "/hk/cap594B/s4D"⟩

def verifiedInputs : Checks := ⟨1, 1, true, true⟩

theorem three_witnesses :
    trial revenue verifiedInputs revenue.observed revenue.peer =
      some { revenue.observed with href := "/hk/cap622" } ∧
    trial stamp verifiedInputs stamp.observed stamp.peer =
      some { stamp.observed with href := "/hk/cap177" } ∧
    trial toll verifiedInputs toll.observed toll.peer =
      some { toll.observed with href := "/hk/cap594B/s4D" } := by decide

theorem negative_controls :
    trial revenue { verifiedInputs with peerCount := 2 } revenue.observed revenue.peer = none ∧
    trial stamp { verifiedInputs with editionsVerified := false } stamp.observed stamp.peer = none ∧
    trial toll { verifiedInputs with targetConfirmedInBoth := false } toll.observed toll.peer = none ∧
    trial revenue verifiedInputs { revenue.observed with label := "Cap. 32" } revenue.peer = none ∧
    trial stamp verifiedInputs stamp.observed { stamp.peer with href := "/hk/cap77" } = none := by
  decide

end HKLaw.Links
