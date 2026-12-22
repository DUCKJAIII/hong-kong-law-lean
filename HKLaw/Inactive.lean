import HKLaw.AddressData
import HKLaw.Timeline

/-!
# Sixty references to non-operational or untagged provisions · 六十組非現行或無狀態標記條文提述

See docs/INACTIVE.md and results/inactive-review.tsv for the 7 December 2026
HKeL snapshot (`a06088fd2679d2bf48262ac6`), edition dates, commencement notices
and scope limits. Snapshot checks verify via kernel reduction that the sixty
reviewed entries cover every `.checkStatus` lookup in HKLaw.AddressData.

Contrast quotation used in `status_tag_cannot_route` (`Cap. 514 s. 9B(6)`,
24 August 2025 edition, `express_saving` vs `Cap. 132 s. 105B(1)`):
- EN: "(6) For the purpose of any validity proceedings commenced before the
  commencement date in relation to a pre-existing patent, section 94 as in force
  immediately before that date continues to apply to the invention, which is the
  subject of the patent, as if that section had not been repealed."
- ZH: 「(6) 如在生效日期前，就某項既有專利展開有效性法律程序，則就該有效性法律程序而言，在緊接
  該日期前有效的第94條，繼續適用於屬該項專利標的之發明，猶如該條並未廢除一樣。」
-/

namespace HKLaw.Inactive
open HKLaw.Addresses
open HKLaw.Addresses.Snapshot

set_option maxRecDepth 8192
set_option maxHeartbeats 12000000

inductive Decision where
  | staleCandidate
  | expressSaving
  | externalContext
  | conditionalSuspension
  | partialTarget
  | stagedSource
  | stagedLink
  | spentOmission
  | missingStatus
  deriving Repr, DecidableEq, BEq

def allDecisions : List Decision :=
  [.staleCandidate, .expressSaving, .externalContext, .conditionalSuspension,
   .partialTarget, .stagedSource, .stagedLink, .spentOmission, .missingStatus]

structure Reviewed where
  hit : Hit
  state : State
  decision : Decision
  deriving Repr, DecidableEq

def reviewed : List Reviewed := [
  ⟨⟨"575", "s14_1A", "s8A", 1⟩, .noStatus, .missingStatus⟩,
  ⟨⟨"571N", "s60_3", "s1", 1⟩, .omitted, .spentOmission⟩,
  ⟨⟨"374Z", "s1_2_a", "s4", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"374Z", "s1_2_b", "s4", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"374Z", "s3_6", "s4", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"374Z", "s5_1_b", "s4", 1⟩, .pending, .stagedSource⟩,
  ⟨⟨"466", "s2", "s12", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"466", "s25_6", "s12", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"466", "s27_1_c", "s12", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"549", "s146_5", "s90_7", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"549", "s158_4", "s90_7", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"549", "s158_6_a", "s90_7", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"549", "s158_6_b", "s90_7", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"549", "s2_1", "s90", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"549", "s2_1", "s90_7", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"549", "s61_1_b", "s90", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"549", "s91_1", "s90", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"549", "s91_2", "s90", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"549", "s91_2_a", "s90_3_a", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"549", "s92_1_a", "s90", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"571", "s101A", "s101K", 1⟩, .pending, .stagedSource⟩,
  ⟨⟨"571", "s101A", "s101R_2", 2⟩, .pending, .stagedSource⟩,
  ⟨⟨"571", "s101A", "s101S_1", 1⟩, .pending, .stagedSource⟩,
  ⟨⟨"622", "s28_1", "s27", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"622", "s28_2", "s27_1", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"622", "s28_3", "s27_1", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"622", "s28_5", "s27_1", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"622", "s2_1", "s27", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"622", "s345_6_a_ii", "s27_1", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"622", "s54_1_c", "s27_1", 1⟩, .pending, .partialTarget⟩,
  ⟨⟨"625", "s2_1", "s17_1_a", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"625", "s2_1", "s54", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"625", "s3_5_g", "s17_1_a", 1⟩, .pending, .stagedSource⟩,
  ⟨⟨"625", "s3_5_h", "s17_1_b", 1⟩, .pending, .stagedSource⟩,
  ⟨⟨"625", "s49_1_g", "s29", 1⟩, .pending, .stagedSource⟩,
  ⟨⟨"625", "s58_c", "s29", 1⟩, .pending, .stagedSource⟩,
  ⟨⟨"628", "s176_d", "s147_2", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"633", "s188", "s12", 1⟩, .pending, .externalContext⟩,
  ⟨⟨"646", "s2_1", "s22", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"658", "s28_1", "s8_1_a", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"658", "s28_2", "s8_1_a", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"658", "s28_3", "s8_1_a", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"658", "s29_1", "s8_1_b", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"658", "s29_2", "s8_1_b", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"658", "s29_3", "s8_1_b", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"658", "s34_1", "s8_1_a", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"658", "s34_2", "s8_1_a", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"658", "s34_3", "s8_1_a", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"658", "s34_4", "s8_1_a", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"660", "s14", "s15_1", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"660", "s14", "s17_a", 1⟩, .pending, .stagedLink⟩,
  ⟨⟨"132", "s105B_1", "s105F", 1⟩, .repealed, .staleCandidate⟩,
  ⟨⟨"133", "s23_2", "s16", 1⟩, .repealed, .expressSaving⟩,
  ⟨⟨"133", "s23_3", "s16", 1⟩, .repealed, .expressSaving⟩,
  ⟨⟨"155", "s151_3_d", "s148A", 1⟩, .repealed, .expressSaving⟩,
  ⟨⟨"155M", "s28_2_b", "s63", 1⟩, .repealed, .externalContext⟩,
  ⟨⟨"347", "s31_7", "s33", 1⟩, .repealed, .staleCandidate⟩,
  ⟨⟨"514", "s9B_6", "s94", 1⟩, .repealed, .expressSaving⟩,
  ⟨⟨"548K", "s5_1", "s3", 3⟩, .repealed, .expressSaving⟩,
  ⟨⟨"372", "s2_1", "s15", 1⟩, .suspended, .conditionalSuspension⟩]

def checkStatusBlocks : List Block :=
  [batch008, batch009, batch243, batch244, batch245]

def snapshotEntries : List (Hit × State) :=
  checkStatusBlocks.flatMap fun b => b.rows.map fun h => (h, b.en)

def blockProjection (bs : List Block) : List (State × State × List Hit) :=
  bs.map fun b => (b.en, b.tc, b.rows)

theorem checkStatus_partition :
    blockProjection (blocks.filter fun b => decide (b.result = .checkStatus)) =
      blockProjection checkStatusBlocks := by
  decide +kernel

theorem review_covers_snapshot :
    reviewed.map (fun r => (r.hit, r.state)) = snapshotEntries ∧
    (reviewed.map Reviewed.hit).Nodup := by
  decide +kernel

def tally (d : Decision) : Nat × Nat :=
  let matching := reviewed.filter fun r => r.decision == d
  (matching.length, (matching.map fun r => r.hit.occurrences).sum)

theorem decision_totals :
    reviewed.length = 60 ∧
    (reviewed.map fun r => r.hit.occurrences).sum = 63 ∧
    (reviewed.map fun r => r.hit.chapter).eraseDups.length = 21 ∧
    allDecisions.map tally =
      [(2, 2), (5, 7), (2, 2), (1, 1), (18, 18), (8, 9), (22, 22), (1, 1), (1, 1)] := by
  decide +kernel

/-- The XML target status alone cannot determine the review category:
repealed targets split across stale candidates, express savings and
references governed by an earlier external-instrument cue. -/
theorem status_tag_cannot_route :
    ¬ ∃ f : State → Decision, ∀ r ∈ reviewed, f r.state = r.decision := by
  rintro ⟨f, hf⟩
  let stadium : Reviewed := ⟨⟨"132", "s105B_1", "s105F", 1⟩, .repealed, .staleCandidate⟩
  let patents : Reviewed := ⟨⟨"514", "s9B_6", "s94", 1⟩, .repealed, .expressSaving⟩
  have h1 : f .repealed = .staleCandidate := hf stadium (by decide)
  have h2 : f .repealed = .expressSaving := hf patents (by decide)
  have clash : Decision.staleCandidate = Decision.expressSaving := h1.symm.trans h2
  exact (by decide : Decision.staleCandidate ≠ Decision.expressSaving) clash

/-! ## Cap. 132 s. 105B(1) → repealed s. 105F and Cap. 552 s. 8(2)(j) · 體育場管理權與廢除條文提述

Paired statutory text (`Cap. 132`, 10 July 2026 edition; `Cap. 552`, 17 February 2022 edition):
- EN (`Cap. 132 s. 105B(1)` and `s. 105F`): "(1) Subject to section 105F, the
  management and control of any stadium and the right to provide therein
  facilities of any kind shall be vested in the Authority." /
  "105F. (Repealed 78 of 1999 s. 7)"
- ZH (`第 132 章第 105B(1) 及 105F 條`): 「(1) 除第105F條另有規定外，任何體育場均歸主管當局
  管理和管轄，而主管當局亦獲賦予在體育場提供任何種類設施的權利。」 /
  「105F. (由1999年第78號第7條廢除)」
- EN (`Cap. 552 s. 8(2)(j)`): "(j) any reference made before the commencement
  date to an enactment repealed or renamed under section 7 or to a former
  authority or person authorized by the former authority, in any document, form
  or instrument, including any process or other document issued, prepared or
  employed for the purpose of any proceeding before a court, tribunal or similar
  body, is to be construed as a reference to the corresponding enactment (if
  any) or new authority or authorized person, as the case may require;"
- ZH (`第 552 章第 8(2)(j) 條`): 「(j) 在生效日期前在任何文件、表格、格式或文書中作出的對被
  第7條廢除或重新命名的成文法則或對前主管當局或任何獲前主管當局授權的人的提述，包括在為在法院、
  審裁處或相類機關席前進行的法律程序而發出、擬備或使用的法律程序文件或其他文件中作出的對該等
  成文法則或對前主管當局或該等人士的提述，均須解釋為是對相應的成文法則(如有的話)或對新主管當局
  或獲授權的人(視情況所需而定)的提述；」

Identifying the Director of Leisure and Cultural Services as Authority under
Cap. 132 s. 3 and the Third Schedule is separate from whether Cap. 552 s. 8(2)(j)
applies to statutory wording and whether any corresponding enactment exists.
-/

inductive Authority132 where
  | dlcs
  | substitutedUnder3_2
  deriving Repr, DecidableEq

structure Reorganization105F where
  authority : Authority132
  within552_8_2 : Option Bool
  correspondingEnactmentExists : Option Bool
  contraryIntention : Option Bool
  deriving Repr, DecidableEq

inductive Qualification105F where
  | applyCorresponding
  | noCorrespondingFound
  | outsideScope552_8_2
  | unresolvedQualification
  deriving Repr, DecidableEq

def screen105F (f : Reorganization105F) : Qualification105F :=
  match f.within552_8_2, f.contraryIntention, f.correspondingEnactmentExists with
  | some false, _, _ => .outsideScope552_8_2
  | some true, some true, _ => .outsideScope552_8_2
  | some true, some false, some true => .applyCorresponding
  | some true, some false, some false => .noCorrespondingFound
  | _, _, _ => .unresolvedQualification

theorem outside_scope_105F_distinct_from_missing :
    screen105F ⟨.dlcs, some false, some true, some false⟩ = .outsideScope552_8_2 ∧
    screen105F ⟨.dlcs, some true, some false, some false⟩ = .noCorrespondingFound := by
  decide

theorem unresolved_105F_when_open (a : Authority132) (c : Option Bool) :
    screen105F ⟨a, none, c, some false⟩ = .unresolvedQualification := rfl

theorem officeholder_does_not_resolve_105F :
    ¬ ∃ f : Authority132 → Qualification105F,
      ∀ q : Reorganization105F, f q.authority = screen105F q := by
  rintro ⟨f, hf⟩
  let withCorresponding : Reorganization105F := ⟨.dlcs, some true, some true, some false⟩
  let unestablished : Reorganization105F := ⟨.dlcs, none, none, none⟩
  have h1 : f .dlcs = .applyCorresponding := hf withCorresponding
  have h2 : f .dlcs = .unresolvedQualification := hf unestablished
  exact (by decide : Qualification105F.applyCorresponding ≠ .unresolvedQualification)
    (h1.symm.trans h2)

/-! ## Cap. 347 s. 31(7) → repealed s. 33 and s. 38A(2)–(3) · 疏忽訴訟知悉條文與過渡限制

Paired statutory text (`Cap. 347`, 9 July 2020 edition):
- EN (`s. 31(7)` and `s. 33`): "(7) For the purposes of this section or section
  33 a person’s knowledge includes knowledge which he might reasonably have been
  expected to acquire— (a) from facts observable or ascertainable by him; or
  (b) from facts ascertainable by him with the help of appropriate expert advice
  which it is reasonable for him to seek, but a person shall not be taken by
  virtue of this subsection or section 33 to have knowledge of a fact
  ascertainable only with the help of expert advice so long as he has taken all
  reasonable steps to obtain (and, where appropriate, to act on) that advice." /
  "33. (Repealed 67 of 1976 s. 5)"
- ZH (`第 347 章第 31(7) 及 33 條`): 「(7) 就本條或第33條而言，某人所知悉者包括可合理地預期
  該人從以下事實所獲知者 —— (a) 該人可觀察或確定的事實；或 (b) 該人透過其合理地應尋求的適當專家
  意見的協助而可確定的事實，但任何人如已採取一切合理步驟以取得專家意見(及如屬適當時依循該意見
  行事)，則不得憑藉本款或第33條而被視為已知悉只有在專家意見的協助下始可確定的事實。」 /
  「33. (由1976年第67號第5條廢除)」
- EN (`s. 38A(2)–(3)`): "(2) Nothing in section 22A, 31 or 32 shall— (a) enable
  any action to be brought which was barred by this Ordinance before 1 July
  1991; or (b) affect any action commenced before 1 July 1991. (3) Subject to
  subsection (2), sections 22A, 31 and 32 shall have effect in relation to
  causes of action accruing before, as well as in relation to causes of action
  accruing on or after, 1 July 1991."
- ZH (`第 347 章第 38A(2)–(3) 條`): 「(2) 第22A、31或32條的規定，並不 —— (a) 使任何在1991年
  7月1日前被本條例禁制的訴訟得以提出；或 (b) 影響任何在1991年7月1日前展開的訴訟。(3) 除第(2)款
  另有規定外，就1991年7月1日之前、當日及以後產生的訴訟因由而言，第22A、31及32條乃屬有效。」

Section 33 records repeal in 1976 (67 of 1976 s. 5), whereas s. 31 was added
in 1991 (31 of 1991 s. 13, commencing 1 July 1991). Section 38A(2)–(3) supplies
the 1 July 1991 transitional cut-off without supplying a replacement s. 33.
-/

def repeal33Year : Nat := 1976
def added31Year : Nat := 1991
def commencement38ADay : Nat := 19910701

theorem cap347_captured_and_chronology :
    ⟨"347", "s31_7", "s33", 1⟩ ∈ batch244.rows ∧ repeal33Year < added31Year := by
  decide +kernel

def section38AReach (accruedDay : Nat)
    (barredBefore19910701 actionCommencedBefore19910701 : Bool) : Option Bool :=
  if Timeline.validDay accruedDay && accruedDay ≤ 20261207 then
    some (!barredBefore19910701 && !actionCommencedBefore19910701)
  else none

theorem section38A_controls :
    section38AReach 19910630 false false = some true ∧
    section38AReach 19910701 false false = some true ∧
    section38AReach 19910630 true false = some false ∧
    section38AReach 19910630 false true = some false ∧
    section38AReach 19910229 false false = none := by
  decide

/-! ## Partial commencement at subsection level · Cap. 622 s. 27 and Cap. 549 s. 90 · 款級局部未實施條文

Paired statutory text (`Cap. 622`, 16 November 2026 edition; `Cap. 549`, 25 July 2025 edition):
- EN (`Cap. 622 s. 27(1)` and `#(3)`): "(1) The Registrar must keep records of—
  (a) the information contained in every document that is delivered to the
  Registrar for registration and that the Registrar decides to register under
  this Part..." / "#(3) For the purposes of subsections (1) and (2), the
  Registrar must record the specified address as the correspondence address of a
  director, reserve director or company secretary of the following company..."
- ZH (`第 622 章第 27(1) 及 #(3) 條`): 「(1) 處長須備存以下資料的紀錄 —— (a) 向處長交付登記而
  處長決定根據本部將之登記的每份文件所載的資料……」 / 「#(3) 為施行第(1)及(2)款，處長須記錄指明
  地址，作為以下公司的董事、備任董事或公司秘書的通訊地址……」
- EN (`Cap. 549 s. 90(7)` and `*(8)`): "(7) Nothing in this section shall
  operate so as to prohibit any person who was practising Chinese medicine
  immediately prior to the commencement of this provision from continuing to
  practise in accordance with this Ordinance until after the expiry of the
  period of time referred to in subsection (5)." / "*(8) Where a person who
  continues to practise Chinese medicine by virtue of subsection (7) would, but
  for this subsection, be liable to be prosecuted for an offence under section
  108(1)(c) and (2), then the person shall not be so liable until after the
  expiry of the period of time referred to in subsection (5) notwithstanding
  that on the expiry of such period of time, no application under subsection
  (1)(b) has been made to the Practitioners Board."
- ZH (`第 549 章第 90(7) 及 *(8) 條`): 「(7) 本條並不禁止在緊接本條文生效日期前正作中醫執業的
  任何人士按照本條例繼續執業直至第(5)款提述的期間屆滿後為止。」 / 「*(8) 如任何憑藉第(7)款繼續作
  中醫執業的人士，若非本款則會因第108(1)(c)及(2)條所訂的罪行而可被檢控，則即使該名人士在第(5)款
  所提述的期間屆滿時並無根據第(1)(b)款向中醫組提出申請，亦不得在該期間屆滿之前被如此檢控。」

Broad section-level `pending` markers cover eighteen `.partialTarget` groups
across Cap. 549 s. 90 (eleven groups) and Cap. 622 s. 27 (seven groups).
Under Companies Ordinance (Commencement) Notice 2013 para. (b)(i), the
uncommenced exception in Cap. 622 s. 27 is confined to subsections (3)–(6) in
relation to a director or reserve director; the Registrar's recordkeeping duty
in s. 27(1) is operational.
-/

inductive LimbState where
  | operational
  | deferred
  deriving Repr, DecidableEq

def status622_s27 (subsection : Nat) (directorOrReserveSubject : Bool) : Option LimbState :=
  if subsection = 1 ∨ subsection = 2 then
    some .operational
  else if 3 ≤ subsection ∧ subsection ≤ 6 then
    some (if directorOrReserveSubject then .deferred else .operational)
  else none

theorem cap622_s27_1_operational (directorFlag : Bool) :
    status622_s27 1 directorFlag = some .operational := by
  simp [status622_s27]

/-- A filter inspecting only the section-level `.pending` state of Cap. 622
s. 27 cannot agree with both operational s. 27(1) recordkeeping references
and deferred s. 27(3)–(6) director-address rules. -/
theorem section_pending_tag_misclassifies_s27 :
    ¬ ∃ f : State → Option LimbState,
      f batch243.en = status622_s27 1 false ∧
      f batch243.en = status622_s27 3 true := by
  rintro ⟨f, h1, h3⟩
  have clash : status622_s27 1 false = status622_s27 3 true := h1.symm.trans h3
  exact (by decide : status622_s27 1 false ≠ status622_s27 3 true) clash

def cap549_s90CommencementDay : Nat := 20000816
def cap549_s90WindowEndDay : Nat := 20001230

/-- Cap. 549 s. 90(5): application window for listing ran from commencement of
s. 90 on 16 August 2000 through 30 December 2000 inclusive. -/
def applicationWindow549_s90_5 (applicationDay : Nat) : Option Bool :=
  if Timeline.validDay applicationDay && applicationDay ≤ 20261207 then
    some (decide (cap549_s90CommencementDay ≤ applicationDay ∧
      applicationDay ≤ cap549_s90WindowEndDay))
  else none

/-- Cap. 549 s. 90(7): prior-practice continuity protects a person practising
immediately before commencement of s. 90 (16 August 2000) during the period up
to the expiry of the s. 90(5) window on 30 December 2000. -/
def priorPractice549_s90_7 (practisingImmediatelyBefore20000816 : Bool)
    (practiceDay : Nat) : Option Bool :=
  if Timeline.validDay practiceDay && practiceDay ≤ 20261207 then
    some (practisingImmediatelyBefore20000816 &&
      decide (cap549_s90CommencementDay ≤ practiceDay ∧
        practiceDay ≤ cap549_s90WindowEndDay))
  else none

inductive Cap549Route where
  | operationalList
  | beforeApplicationWindow90_5
  | openApplicationWindow90_5
  | closedApplicationWindow90_5
  | protectedPriorPractice90_7
  | unprotectedOrExpired90_7
  | deferredSubsection8
  deriving Repr, DecidableEq

/-- Cap. 549 s. 90 separates the s. 90(5) application window (16 Aug 2000 to
30 Dec 2000) from s. 90(7) prior-practice protection and uncommenced s. 90(8).
For subsections (5) and (7), `day := none` gives the 7 December 2026
snapshot result. For historical queries, supply an explicit date and, for
subsection (7), whether the person was practising immediately before
16 August 2000. Leave queries with missing historical facts unresolved. -/
def status549_s90 (subsection : Nat)
    (practisingImmediatelyBefore20000816 : Bool := false)
    (day : Option Nat := none) : Option Cap549Route :=
  if (1 ≤ subsection ∧ subsection ≤ 4) ∨ subsection = 6 then
    some .operationalList
  else if subsection = 5 then
    match day with
    | none => some .closedApplicationWindow90_5
    | some d =>
      if Timeline.validDay d && d ≤ 20261207 then
        if d < cap549_s90CommencementDay then some .beforeApplicationWindow90_5
        else if d ≤ cap549_s90WindowEndDay then some .openApplicationWindow90_5
        else some .closedApplicationWindow90_5
      else none
  else if subsection = 7 then
    match day with
    | none => some .unprotectedOrExpired90_7
    | some d =>
      match priorPractice549_s90_7 practisingImmediatelyBefore20000816 d with
      | some true => some .protectedPriorPractice90_7
      | some false => some .unprotectedOrExpired90_7
      | none => none
  else if subsection = 8 then
    some .deferredSubsection8
  else none

theorem cap549_s90_contrasts :
    status549_s90 1 = some .operationalList ∧
    applicationWindow549_s90_5 20000815 = some false ∧
    status549_s90 5 false (some 20000815) = some .beforeApplicationWindow90_5 ∧
    status549_s90 5 false (some 20000816) = some .openApplicationWindow90_5 ∧
    status549_s90 5 false (some 20001230) = some .openApplicationWindow90_5 ∧
    status549_s90 5 false (some 20001231) = some .closedApplicationWindow90_5 ∧
    status549_s90 7 true (some 20000816) = some .protectedPriorPractice90_7 ∧
    status549_s90 7 false (some 20000816) = some .unprotectedOrExpired90_7 ∧
    status549_s90 7 true (some 20001231) = some .unprotectedOrExpired90_7 ∧
    status549_s90 8 = some .deferredSubsection8 := by
  decide

end HKLaw.Inactive
