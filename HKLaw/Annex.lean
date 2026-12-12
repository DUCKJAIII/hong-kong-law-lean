import Std

/-!
# Electoral arithmetic in the 2021 Basic Law annexes

The numbered provisions below refer to Annex I (Chief Executive) and Annex II
(Legislative Council), both revised on 30 March 2021. See `docs/ANNEX.md` for
the text, the rules of procedure, historical examples and modelling limits.
Inputs count distinct eligible people in the proper groups. These procedures
only test numerical conditions. In particular they cannot validate identities.

* 附件一 §§2–3, 6–7 https://www.basiclaw.gov.hk/tc/basiclaw/annex1.html
* 附件二 §§1–4, 7 https://www.basiclaw.gov.hk/tc/basiclaw/annex2.html
* 第七十五條 https://www.basiclaw.gov.hk/tc/basiclaw/chapter4.html
* Rules 17, 46 and 49 https://www.legco.gov.hk/general/english/procedur/content/rop.pdf
-/

namespace HKLaw.Annex

/-! ## Annex I §§2–3, Election Committee composition -/

def committeeSize : Nat := 1500
def sectorSize : Nat := 300

/-- Seat allocations by subsector, preserving the order of the five printed lists. -/
def subsectorSeats : List (List Nat) :=
  [List.replicate 13 17 ++ [16, 16, 17, 15, 15],
   List.replicate 10 30,
   List.replicate 5 60,
   [90, 27, 76, 80, 27],
   [190, 110]]

theorem committee_composition :
    subsectorSeats.map List.length = [18, 10, 5, 5, 2] ∧
    subsectorSeats.map List.sum = List.replicate 5 sectorSize ∧
    (subsectorSeats.map List.sum).sum = committeeSize := by decide

/-- Counts in Annex I order. The type enforces exactly five sectors. -/
structure Sectors where
  first : Nat
  second : Nat
  third : Nat
  fourth : Nat
  fifth : Nat
  deriving Repr, DecidableEq

def Sectors.total (s : Sectors) : Nat :=
  s.first + s.second + s.third + s.fourth + s.fifth

def Sectors.between (s : Sectors) (lo hi : Nat) : Bool :=
  decide (lo ≤ s.first ∧ s.first ≤ hi ∧ lo ≤ s.second ∧ s.second ≤ hi ∧
    lo ≤ s.third ∧ s.third ≤ hi ∧ lo ≤ s.fourth ∧ s.fourth ≤ hi ∧
    lo ≤ s.fifth ∧ s.fifth ≤ hi)

theorem Sectors.total_bounds {s : Sectors} {lo hi : Nat} (h : s.between lo hi = true) :
    5 * lo ≤ s.total ∧ s.total ≤ 5 * hi := by
  simp only [Sectors.between, decide_eq_true_eq] at h
  unfold Sectors.total
  omega

/-! ## Annex I §§6–7, Chief Executive nominations and votes -/

/-- One candidate, counting distinct nominators. -/
def ceNomination (s : Sectors) : Bool :=
  s.between 15 sectorSize && decide (188 ≤ s.total)

/-- At least one of the five sectors must provide 38 or more nominations. -/
theorem ce_sector_support {s : Sectors} (h : ceNomination s = true) :
    38 ≤ s.first ∨ 38 ≤ s.second ∨ 38 ≤ s.third ∨ 38 ≤ s.fourth ∨ 38 ≤ s.fifth := by
  simp only [ceNomination, Bool.and_eq_true, decide_eq_true_eq] at h
  unfold Sectors.total at h
  omega

/-- Total nominations allocated in each sector across all candidates. -/
def allocated : List Sectors → Sectors
  | [] => ⟨0, 0, 0, 0, 0⟩
  | s :: ss =>
    let a := allocated ss
    ⟨s.first + a.first, s.second + a.second, s.third + a.third,
     s.fourth + a.fourth, s.fifth + a.fifth⟩

theorem allocated_cons (s : Sectors) (ss : List Sectors) :
    (allocated (s :: ss)).total = s.total + (allocated ss).total := by
  simp only [allocated, Sectors.total]
  omega

/-- A slate fits if every candidate meets the thresholds and each sector
can supply its nominations using separate nominators. -/
def ceSlate (ss : List Sectors) : Bool :=
  ss.all ceNomination && (allocated ss).between 0 sectorSize

theorem ce_nomination_budget {ss : List Sectors} (h : ss.all ceNomination = true) :
    188 * ss.length ≤ (allocated ss).total := by
  induction ss with
  | nil => decide
  | cons s ss ih =>
    simp only [List.all_cons, Bool.and_eq_true] at h
    have htail := ih h.2
    have hhead := h.1
    simp only [ceNomination, Bool.and_eq_true, decide_eq_true_eq] at hhead
    rw [allocated_cons, List.length_cons]
    omega

/-- Eight candidates would require at least 1,504 distinct nominators. -/
theorem ce_at_most_seven {ss : List Sectors} (h : ceSlate ss = true) : ss.length ≤ 7 := by
  simp only [ceSlate, Bool.and_eq_true] at h
  have hmin := ce_nomination_budget h.1
  have hmax := (Sectors.total_bounds h.2).2
  unfold sectorSize at hmax
  omega

/-- The upper bound is attained in the count model, even with five sector caps. -/
theorem ce_seven_fit : ceSlate (List.replicate 7 ⟨38, 38, 38, 37, 37⟩) = true := by
  decide

/-- Equal totals can yield opposite results if one sector has fewer than 15. -/
theorem ce_sector_floor_matters :
    ceNomination ⟨128, 15, 15, 15, 15⟩ = true ∧
    ceNomination ⟨129, 15, 15, 15, 14⟩ = false ∧
    ceNomination ⟨127, 15, 15, 15, 15⟩ = false := by decide

/-- Valid votes in support. The statutory threshold is independent of turnout. -/
def ceVote (votes : Nat) : Bool :=
  decide (750 < votes ∧ votes ≤ committeeSize)

theorem ce_vote_range (votes : Nat) :
    ceVote votes = true ↔ 751 ≤ votes ∧ votes ≤ 1500 := by
  simp only [ceVote, decide_eq_true_eq]
  unfold committeeSize
  omega

/-- With a shared budget of 1,500 votes, two candidates cannot both clear 750. -/
theorem ce_vote_exclusive {a b : Nat} (budget : a + b ≤ committeeSize)
    (ha : ceVote a = true) (hb : ceVote b = true) : False := by
  simp only [ceVote, decide_eq_true_eq] at ha hb
  unfold committeeSize at budget ha hb
  omega

/-- The Returning Officer's reported support count on 8 May 2022.
https://www.info.gov.hk/gia/general/202205/08/P2022050800325p.htm -/
theorem ce_vote_2022 : ceVote 1416 = true := by decide

/-! ## Annex II §§1–4, Legislative Council seats and nominations -/

def ecSeats : Nat := 40
def fcSeats : Nat := 30
def gcSeats : Nat := 20
def councilSize : Nat := ecSeats + fcSeats + gcSeats

/-- Labour has three seats, the other 27 functional constituencies one each.
There are two seats in each of ten geographical constituencies. -/
theorem council_composition :
    (28 - 1) + 3 = fcSeats ∧ 10 * 2 = gcSeats ∧ councilSize = 90 := by decide

/-- Annex II §2, Election Committee constituency. -/
def ecNomination (s : Sectors) : Bool :=
  s.between 2 4 && decide (10 ≤ s.total ∧ s.total ≤ 20)

/-- The five sector constraints imply the separate aggregate constraint. -/
theorem ec_nomination_iff (s : Sectors) : ecNomination s = true ↔ s.between 2 4 = true := by
  simp only [ecNomination, Bool.and_eq_true, decide_eq_true_eq]
  exact ⟨fun h => h.1, fun h => ⟨h, Sectors.total_bounds h⟩⟩

/-- A full election for all 40 seats. Only the number of selections is tested. -/
def ecBallot (choices : Nat) : Bool := decide (choices = ecSeats)

/-- Annex II §3, a functional constituency. The voter count is separate from the EC. -/
def fcNomination (s : Sectors) (voters : Nat) : Bool :=
  s.between 2 4 && decide (10 ≤ voters ∧ voters ≤ 20)

/-- Annex II §4, a geographical constituency. -/
def gcNomination (s : Sectors) (voters : Nat) : Bool :=
  s.between 2 4 && decide (100 ≤ voters ∧ voters ≤ 200)

theorem nomination_boundaries :
    ecNomination ⟨4, 4, 4, 4, 4⟩ = true ∧ ecNomination ⟨5, 3, 4, 4, 4⟩ = false ∧
    fcNomination ⟨2, 2, 2, 2, 2⟩ 10 = true ∧ fcNomination ⟨2, 2, 2, 2, 2⟩ 21 = false ∧
    gcNomination ⟨2, 2, 2, 2, 2⟩ 99 = false ∧ gcNomination ⟨2, 2, 2, 2, 2⟩ 200 = true ∧
    ecBallot 39 = false ∧ ecBallot 40 = true ∧ ecBallot 41 = false := by decide

/-! ## Article 75 and Annex II §7, ordinary votes in a 90-member Council

The second voting group combines the functional and geographical constituencies.
Count everyone present at the division, including the President and abstainers.
The tests reject inconsistent counts before checking the required majority.
-/

structure Tally where
  ecPresent : Nat
  otherPresent : Nat
  ecYes : Nat
  otherYes : Nat
  deriving Repr, DecidableEq

def Tally.present (t : Tally) : Nat := t.ecPresent + t.otherPresent
def Tally.yes (t : Tally) : Nat := t.ecYes + t.otherYes

def Tally.sane (t : Tally) : Bool :=
  decide (t.ecYes ≤ t.ecPresent ∧ t.ecPresent ≤ ecSeats ∧
    t.otherYes ≤ t.otherPresent ∧ t.otherPresent ≤ fcSeats + gcSeats)

/-- Council meetings, with all 90 seats filled. Rule 17(1) includes the President. -/
def quorum (present : Nat) : Bool :=
  decide (councilSize ≤ 2 * present ∧ present ≤ councilSize)

theorem quorum_iff (p : Nat) : quorum p = true ↔ 45 ≤ p ∧ p ≤ 90 := by
  simp only [quorum, decide_eq_true_eq]
  unfold councilSize ecSeats fcSeats gcSeats
  omega

/-- Annex II §7, ordinary government bill. -/
def governmentPass (t : Tally) : Bool :=
  t.sane && (quorum t.present && decide (t.present < 2 * t.yes))

/-- Annex II §7, ordinary member's motion, bill or amendment to a government bill. -/
def memberPass (t : Tally) : Bool :=
  t.sane && (quorum t.present &&
    decide (t.ecPresent < 2 * t.ecYes ∧ t.otherPresent < 2 * t.otherYes))

theorem split_implies_overall {t : Tally} (h : memberPass t = true) :
    governmentPass t = true := by
  simp only [memberPass, governmentPass, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  simp only [Tally.present, Tally.yes] at h ⊢
  obtain ⟨hs, hq, he, ho⟩ := h
  exact ⟨hs, hq, by omega⟩

theorem government_minimum {t : Tally} (h : governmentPass t = true) : 23 ≤ t.yes := by
  simp only [governmentPass, Bool.and_eq_true, decide_eq_true_eq, quorum_iff] at h
  omega

theorem member_minimum {t : Tally} (h : memberPass t = true) : 24 ≤ t.yes := by
  simp only [memberPass, Bool.and_eq_true, decide_eq_true_eq, quorum_iff, Tally.present] at h
  unfold Tally.yes
  omega

theorem minima_attained :
    governmentPass ⟨20, 25, 10, 13⟩ = true ∧ memberPass ⟨20, 25, 10, 13⟩ = false ∧
    memberPass ⟨20, 25, 11, 13⟩ = true := by decide

/-- With every seat occupied and everyone present a single majority needs 46,
while the two groups need at least 21 and 26 respectively. -/
theorem full_attendance {t : Tally} (valid : t.sane = true) (full : t.present = 90) :
    (governmentPass t = true ↔ 46 ≤ t.yes) ∧
    (memberPass t = true ↔ 21 ≤ t.ecYes ∧ 26 ≤ t.otherYes) := by
  simp only [governmentPass, memberPass, Bool.and_eq_true, decide_eq_true_eq,
    quorum_iff, Tally.sane] at valid ⊢
  simp only [ecSeats, fcSeats, gcSeats, Tally.present] at valid full ⊢
  omega

/-- At 71 yes votes no group can tie or lose within the specified attendance caps. -/
theorem seventy_one_guarantees_split {t : Tally} (valid : t.sane = true) (votes : 71 ≤ t.yes) :
    memberPass t = true := by
  simp only [memberPass, Bool.and_eq_true, decide_eq_true_eq, quorum_iff,
    Tally.sane] at valid ⊢
  simp only [ecSeats, fcSeats, gcSeats, Tally.present, Tally.yes] at valid votes ⊢
  omega

/-- At 70 a tie in the EC group remains possible in the count model.
An abstaining President would have to be in the EC group for this example. -/
theorem seventy_can_fail :
    governmentPass ⟨40, 50, 20, 50⟩ = true ∧ memberPass ⟨40, 50, 20, 50⟩ = false := by decide

/-- With even one person present in the other group who does not vote yes
(e.g. a President in that group abstaining), the sufficient bound falls to 70. -/
theorem seventy_with_other_non_yes {t : Tally} (valid : t.sane = true)
    (nonYes : t.otherYes < t.otherPresent) (votes : 70 ≤ t.yes) :
    memberPass t = true := by
  simp only [memberPass, Bool.and_eq_true, decide_eq_true_eq, quorum_iff,
    Tally.sane] at valid ⊢
  simp only [ecSeats, fcSeats, gcSeats, Tally.present, Tally.yes] at valid votes ⊢
  omega

theorem sixty_nine_can_fail :
    governmentPass ⟨40, 50, 20, 49⟩ = true ∧ memberPass ⟨40, 50, 20, 49⟩ = false := by decide

theorem invalid_tallies_rejected :
    governmentPass ⟨20, 24, 20, 24⟩ = false ∧ memberPass ⟨20, 24, 20, 24⟩ = false ∧
    governmentPass ⟨41, 48, 33, 33⟩ = false ∧ memberPass ⟨40, 50, 41, 45⟩ = false := by decide

/-- Hansard, 19 June 2024, pp. 214 and 224, an amendment and the final amended motion.
https://www.legco.gov.hk/yr2024/english/counmtg/hansard/cm20240619-translate-e.pdf -/
theorem flexible_working_divisions :
    memberPass ⟨36, 49, 14, 26⟩ = false ∧ memberPass ⟨37, 49, 29, 35⟩ = true := by decide

end HKLaw.Annex
