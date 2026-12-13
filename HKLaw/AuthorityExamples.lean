import HKLaw.AuthorityData

/-! # Enabling provisions, notices and references. See docs/AUTHORITY.md. -/
namespace HKLaw.Authority.Examples
open Snapshot

/-- The scanned formulae agree with each other on both the words and the old
link. A corrected citation would link to a regulation in a different instrument.
The review of the actual XML trees is performed independently by Python. -/
def corroborated : Corroboration := ⟨true, true, true⟩

theorem two_matching_links :
    let i := cap171B.instrument
    i.chapter = "171B" ∧ i.parent = "171" ∧
    i.english.label = some ⟨"171A", "s4A"⟩ ∧ i.chinese.label = i.english.label ∧
    i.english.link = some ⟨"171", "s4A"⟩ ∧ i.chinese.link = i.english.link ∧
    i.route = .linkConflict ∧ i.offeredParent = none := by decide +kernel

theorem change_links_only :
    let i := cap171B.instrument
    let corrected := checkNotice i corroborated
    (corrected.bind (·.english.link)) = some ⟨"171A", "s4A"⟩ ∧
    (corrected.bind (·.chinese.link)) = some ⟨"171A", "s4A"⟩ ∧
    (corrected.map Instrument.route) = some .reviewAuthority ∧
    (corrected.bind (checkNotice · corroborated)) = none ∧
    checkNotice i { corroborated with authorityIndependentlyChecked := false } = none := by
  decide +kernel

/-- Distinguish a linked section from the subsection printed in the caption.
The two authorities in the Adoption Rules prevent a simple single-caption answer. -/
theorem levels :
    cap151C.instrument.english.label = some ⟨"151", "s26N_3"⟩ ∧
    cap151C.instrument.english.link = some ⟨"151", "s26N"⟩ ∧
    cap151C.instrument.offeredParent = some "151" ∧
    cap151C.instrument.basis = .byBoth ∧
    cap59AH.instrument.english.label = some ⟨"59", "s6BA_17"⟩ ∧
    cap59AH.instrument.basis = .sectionOnly ∧
    cap290A.instrument.route = .reviewCaption ∧ cap290A.instrument.offeredParent = none := by
  decide +kernel

def bylaw : Instrument := cap1007A.instrument
def appointment : Mention := (cap1007A.mentions.head?.map Prod.fst).getD default
def assumed : Review :=
  ⟨some true, some false, some ⟨"1007", "s4"⟩, some true, some ⟨"1007","s2"⟩, none⟩

theorem chater :
    appointment.source = ⟨"1007A", "s4"⟩ ∧
    bylaw.english.label = some ⟨"1007", "s4"⟩ ∧
    suggest bylaw appointment = some ⟨"1007", "s2"⟩ ∧
    resolve bylaw appointment {} = none ∧
    resolve bylaw appointment assumed = some ⟨"1007", "s2"⟩ ∧
    resolve bylaw appointment {assumed with confirmedPower := assumed.confirmedTarget} = none ∧
    resolve bylaw appointment {assumed with contraryIntention := none} = none ∧
    resolve bylaw appointment {assumed with contraryIntention := some true} = none ∧
    resolve bylaw appointment {assumed with confirmedTarget := some ⟨"1007A", "s2"⟩} = none := by
  decide +kernel

/-- The Chinese XML uses s113_1_b for two printed locations. The chapter
candidate survives. An assumed reading needs an explicit identifier review. -/
def state : Mention :=
  ((cap514C.mentions.find? (fun p => p.1.source.path == "s62_1")).map Prod.fst).getD default

def review514 : Review := {
  operativeSource := some true
  contraryIntention := some false
  genericReference := some true
  confirmedPower := cap514C.instrument.english.label
  confirmedTarget := some ⟨"514", "s113_1_b"⟩ }

theorem reusedKey :
    let i := cap514C.instrument
    state.source = ⟨"514C", "s62_1"⟩ ∧ state.target = .byPrint ∧
    suggest i state = some ⟨"514", "s113_1_b"⟩ ∧
    resolve i state review514 = none ∧
    resolve i state {review514 with identifierReview := some true} =
      some ⟨"514", "s113_1_b"⟩ := by decide +kernel

end HKLaw.Authority.Examples
