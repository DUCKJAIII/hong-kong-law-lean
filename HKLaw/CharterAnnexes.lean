import HKLaw.Charter
import HKLaw.Annex

/-!
# 2021 Basic Law electoral annexes · 附件一及附件二

The article field is the numbered paragraph within *one* annex. Read each
entry in the context of that annex. The versions are fixed, with explicit
commencement and transition readings. Appointment, registration, review,
nomination counts and the electoral result are separate questions.

Chinese texts https://www.basiclaw.gov.hk/tc/basiclaw/annex1.html and
https://www.basiclaw.gov.hk/tc/basiclaw/annex2.html. See docs/CHARTER-ANNEXES.md
for the informational translations, ordinal keys, input conventions and limits.
-/

namespace HKLaw.Charter

private def inRangeOf (key : String) (lo hi : Nat) : Guard :=
  .both (.atLeast key lo) (.atMost key hi)

private def eachSector (lo hi : Nat) : Guard :=
  .all [inRangeOf "sectorOneNominators" lo hi, inRangeOf "sectorTwoNominators" lo hi,
        inRangeOf "sectorThreeNominators" lo hi, inRangeOf "sectorFourNominators" lo hi,
        inRangeOf "sectorFiveNominators" lo hi]

private def nominationTotal : Guard :=
  .sumEq "ecNominators" ["sectorOneNominators", "sectorTwoNominators", "sectorThreeNominators",
                         "sectorFourNominators", "sectorFiveNominators"]

private def ceNumbers : Guard :=
  .both nominationTotal (.both (eachSector 15 300) (inRangeOf "ecNominators" 188 1500))

private def legcoSectors : Guard := eachSector 2 4

private def ecCorporateBody : Guard :=
  .any [.fact "institution", .fact "organisation", .fact "association", .fact "enterprise"]

private def threeYearClass : Guard :=
  .either (.fact "association") (.fact "enterprise")

private def durationShortfall : Guard :=
  .both threeYearClass (.atMost "continuousOperatingYearsSinceQualification" 2)

private def requiredCorporateClass : Guard :=
  .all [ecCorporateBody, .fact "representativeBody", .fact "bodySpecifiedByLaw"]

private def ecCandidate : Guard :=
  .either (.fact "electionCommitteeCandidate") (.fact "chiefExecutiveCandidate")

private def adverseFinding : Guard :=
  .either (.fact "committeeFindsBasicLawRequirementUnmet")
          (.fact "committeeFindsAllegianceRequirementUnmet")

private def reviewDecision : Guard :=
  .both (.fact "cercEligibilityDecision") (.fact "decisionPursuantToSecurityCommitteeOpinion")

private def newText : Guard := .atLeast "eventDate" 20210331

private def ecGroup (sector subsector : Nat) : Guard :=
  .both (.equalTo "ecSector" sector) (.equalTo "ecSubsector" subsector)

/-- Sector I has two pairs of exceptions to its usual allocation of 17. -/
private def sectorOneSeats : Guard :=
  .both (.equalTo "ecSector" 1) (.any [
    .both (.either (inRangeOf "ecSubsector" 1 13) (.equalTo "ecSubsector" 16))
          (.equalTo "allocatedSeats" 17),
    .both (inRangeOf "ecSubsector" 14 15) (.equalTo "allocatedSeats" 16),
    .both (inRangeOf "ecSubsector" 17 18) (.equalTo "allocatedSeats" 15)])

private def sectorFourSeats : Guard :=
  .both (.equalTo "ecSector" 4) (.any [
    .both (.equalTo "ecSubsector" 1) (.equalTo "allocatedSeats" 90),
    .both (.either (.equalTo "ecSubsector" 2) (.equalTo "ecSubsector" 5))
          (.equalTo "allocatedSeats" 27),
    .both (.equalTo "ecSubsector" 3) (.equalTo "allocatedSeats" 76),
    .both (.equalTo "ecSubsector" 4) (.equalTo "allocatedSeats" 80)])

private def nationalRepresentative : Guard :=
  .either (.fact "hkNpcDeputy") (.fact "hkNationalCppccMember")

private def exOfficioOffice : Guard :=
  .any [nationalRepresentative, .fact "hkBasicLawCommitteeMember", .fact "legcoMember",
        .fact "universityPresident", .fact "universityBoardChair", .fact "universityCouncilChair"]

private def statutoryHead : Guard :=
  .any [.fact "headOfSpecifiedStatutoryBody", .fact "headOfSpecifiedAdvisoryBody",
        .fact "headOfSpecifiedAssociation"]

private def eligibleHeadGroup : Guard :=
  .any [ecGroup 2 2, ecGroup 2 3, ecGroup 2 8, ecGroup 2 10]

private def electedSeat : Guard :=
  .both (.neg (.fact "exOfficioSeat")) (.neg (.fact "nominatedSeat"))

private def individualOption : Guard :=
  .any [ecGroup 4 2, ecGroup 4 3, ecGroup 4 4, ecGroup 5 2]

private def electedCorporateSeat : Guard :=
  .both electedSeat (.neg (.both individualOption (.fact "individualVotingUsed")))

private def electionInterference : Guard :=
  .either (.fact "electionManipulation") (.fact "electionUndermined")

set_option maxRecDepth 4096 in
def annexI : List Rule := [
  ⟨1, "selection", "Election Committee", .procedure,
    "Elect the Chief Executive under the Basic Law", .yes, .no⟩,
  ⟨1, "representation", "Election Committee", .principle,
    "Be broadly representative, suit local conditions and represent society's overall interests", .yes, .no⟩,
  ⟨1, "appointment", "Central People's Government", .procedure,
    "Appoint the Chief Executive elected by the Election Committee",
    .fact "electedChiefExecutiveDesignate", .no⟩,

  ⟨2, "sector-structure", "Election Committee", .status,
    "The proposed allocation matches five sectors of 300 and 1500 seats overall",
    .all [.equalTo "committeeSeats" 1500, .equalTo "firstSectorSeats" 300,
          .equalTo "secondSectorSeats" 300, .equalTo "thirdSectorSeats" 300,
          .equalTo "fourthSectorSeats" 300, .equalTo "fifthSectorSeats" 300], .no⟩,
  ⟨2, "residence", "Election Committee member", .duty,
    "Hold Hong Kong permanent resident status", .fact "electionCommitteeMember", .no⟩,
  ⟨2, "term", "Election Committee", .status, "Each term lasts five years", .yes, .no⟩,

  -- One-based subsector positions within the indicated sector, in the printed order.
  ⟨3, "industry", "First sector", .status,
    "Seat allocation matches the specified industrial, commercial or financial subsector",
    sectorOneSeats, .no⟩,
  ⟨3, "professions", "Second sector", .status,
    "Seat allocation matches one of the ten professional subsectors",
    .all [.equalTo "ecSector" 2, inRangeOf "ecSubsector" 1 10, .equalTo "allocatedSeats" 30], .no⟩,
  ⟨3, "community", "Third sector", .status,
    "Seat allocation matches one of the five grassroots, labour, religious and other subsectors",
    .all [.equalTo "ecSector" 3, inRangeOf "ecSubsector" 1 5, .equalTo "allocatedSeats" 60], .no⟩,
  ⟨3, "districts", "Fourth sector", .status,
    "Seat allocation matches the specified legislative, district or other subsector",
    sectorFourSeats, .no⟩,
  ⟨3, "national", "Fifth sector", .status,
    "Seat allocation matches the specified national representation subsector",
    .either (.both (ecGroup 5 1) (.equalTo "allocatedSeats" 190))
            (.both (ecGroup 5 2) (.equalTo "allocatedSeats" 110)), .no⟩,

  -- I §4(1). A route into the corresponding subsector, subject to eligibility and registration.
  ⟨4, "office-holders", "Specified office holder", .status,
    "Falls in the ex officio class for the corresponding subsector",
    .both exOfficioOffice (.fact "permanentResident"), .no⟩,
  ⟨4, "professional-heads", "Specified body head", .status,
    "Falls in a class with 15 ex officio places in the corresponding professional subsector",
    .all [eligibleHeadGroup, statutoryHead, .fact "permanentResident"], .no⟩,
  ⟨4, "education-heads", "Specified body head", .status,
    "Falls in the specified body-head class with five education places",
    .all [ecGroup 2 6, statutoryHead, .fact "permanentResident"], .no⟩,
  ⟨4, "connected-subsector", "Hong Kong NPC deputy or national CPPCC member", .power,
    "Choose a connected subsector outside sector V subject to local registration rules",
    .all [nationalRepresentative, inRangeOf "ecSector" 1 4, .fact "substantialConnection",
          .fact "localRegistrationRequirementsMet", .fact "permanentResident"], .no⟩,
  ⟨4, "charge-seat", "Election authorities", .duty,
    "Count the representative in that subsector and reduce its paragraph 4(3) seats accordingly",
    .all [nationalRepresentative, inRangeOf "ecSector" 1 4, .fact "registeredInThatSubsector"], .no⟩,
  ⟨4, "freeze-allocation", "Election authorities", .duty,
    "Preserve the resulting numbers by return method for the rest of this Election Committee term",
    .both (.fact "nationalRepresentativeRegistrationCompleted") (.fact "sameCommitteeTerm"), .no⟩,

  -- I §4(2). Numbers here identify nomination quotas, not a finding of personal eligibility.
  ⟨4, "religious", "Religious subsector", .procedure,
    "Return all 60 seats by nomination", ecGroup 3 5, .no⟩,
  ⟨4, "innovation", "Technology and innovation subsector", .procedure,
    "Nominate 15 from Hong Kong academicians of the Chinese academies of sciences or engineering",
    ecGroup 2 1, .no⟩,
  ⟨4, "accountancy", "Accountancy subsector", .procedure,
    "Nominate 15 from Hong Kong accounting advisers appointed by the Ministry of Finance",
    ecGroup 2 4, .no⟩,
  ⟨4, "legal", "Legal subsector", .procedure,
    "Nominate nine from Hong Kong members of the Council of the China Law Society",
    ecGroup 2 5, .no⟩,
  ⟨4, "arts-and-sport", "Sports, performing arts, culture and publication subsector", .procedure,
    "Reserve 15 nominations in total for the three designated sports, arts and publishing bodies",
    ecGroup 2 7, .no⟩,
  ⟨4, "chinese-medicine", "Chinese medicine subsector", .procedure,
    "Nominate 15 from Hong Kong council members of the World Federation of Chinese Medicine Societies",
    ecGroup 2 9, .no⟩,
  ⟨4, "mainland-associations", "Associations of Hong Kong residents in the Mainland", .procedure,
    "Nominate the 27 members of this subsector", ecGroup 4 5, .no⟩,

  -- I §4(3). Distinguish the residual elected seats from both preceding routes.
  ⟨4, "corporate-electorate", "Eligible corporate voters of the subsector", .procedure,
    "Elect members for the remaining seats", electedCorporateSeat, .no⟩,
  ⟨4, "individual-option", "Specified subsector", .power,
    "Use individual voters for the elected seats", .both electedSeat individualOption, .no⟩,
  ⟨4, "corporate-class", "Prospective subsector corporate voter", .status,
    "Meets the representative-body and statutory designation tests only",
    .both electedCorporateSeat requiredCorporateClass, .no⟩,
  ⟨4, "operating-period", "Association or enterprise", .prohibition,
    "Become a subsector voter before three continuous years of operation after qualification",
    .both electedCorporateSeat durationShortfall, .fact "electoralLawDurationException"⟩,
  ⟨4, "subsector-support", "Candidate for an elected subsector seat", .status,
    "Meets the minimum number of nominators from that subsector",
    .both electedSeat (.atLeast "subsectorVoterNominators" 5), .no⟩,
  ⟨4, "voter-nomination-cap", "Subsector voter", .prohibition,
    "Nominate more candidates than the applicable number of seats to be elected in the subsector",
    .both electedSeat (.fact "subsectorVoter"), .no⟩,
  ⟨4, "subsector-ballot", "Subsector voters", .procedure,
    "Choose from the nomination list by secret ballot", electedSeat, .no⟩,
  ⟨4, "local-law", "HKSAR", .duty,
    "Prescribe bodies, corporate electorates, nominations, polling and other return details by electoral law",
    .yes, .no⟩,

  ⟨5, "conveners", "Election Committee", .duty, "Maintain a system of conveners", .yes, .no⟩,
  ⟨5, "call-meeting", "Conveners", .duty,
    "Convene the Election Committee and handle related matters", .fact "committeeMeetingNeeded", .no⟩,
  ⟨5, "chief-convener", "Prospective chief convener", .status,
    "Meets the membership and state leadership requirements",
    .both (.fact "electionCommitteeMember") (.fact "holdsStateLeadershipOffice"), .no⟩,
  ⟨5, "sector-conveners", "Chief convener", .duty,
    "Designate conveners for each sector", .yes, .no⟩,

  ⟨6, "ce-nomination", "Chief Executive candidate", .status,
    "Meets the numerical floor of 188 committee members with at least 15 in each sector", ceNumbers, .no⟩,
  ⟨6, "ce-single-nomination", "Election Committee member", .prohibition,
    "Nominate more than one Chief Executive candidate", .atLeast "ceCandidatesNominatedByMember" 2, .no⟩,
  ⟨7, "ce-ballot", "Election Committee", .procedure,
    "Elect the designate by secret ballot from the nominations with one vote per member", .yes, .no⟩,
  ⟨7, "ce-votes", "Chief Executive candidate", .status,
    "Clears the absolute threshold for Chief Executive designate", inRangeOf "supportVotes" 751 1500, .no⟩,
  ⟨7, "ce-election-law", "HKSAR", .duty, "Prescribe the specific election method by electoral law", .yes, .no⟩,

  ⟨8, "review", "Candidate Eligibility Review Committee", .duty,
    "Review and confirm candidate eligibility for the office concerned", ecCandidate, .no⟩,
  ⟨8, "findings", "Committee for Safeguarding National Security", .duty,
    "Assess the Basic Law and allegiance requirements on the police national security review",
    .both ecCandidate (.fact "policeNationalSecurityReview"), .no⟩,
  ⟨8, "opinion", "Committee for Safeguarding National Security", .duty,
    "Give the Candidate Eligibility Review Committee an opinion concerning the unmet requirement",
    .both ecCandidate adverseFinding, .no⟩,
  ⟨8, "proceedings", "Prospective litigant", .prohibition,
    "Institute proceedings over this eligibility decision made pursuant to the specified opinion",
    .both ecCandidate reviewDecision, .no⟩,
  ⟨9, "regulation", "HKSAR", .duty,
    "Take measures under law against manipulating or undermining the election", electionInterference, .no⟩,
  ⟨10, "amend", "NPC Standing Committee", .power,
    "Amend the selection method in accordance with law", .yes, .no⟩,
  ⟨10, "seek-views", "NPC Standing Committee", .duty,
    "Obtain views from different sectors of Hong Kong by appropriate means before amendment",
    .fact "amendingChiefExecutiveSelectionMethod", .no⟩,
  ⟨11, "outgoing-term", "Previous Election Committee", .status,
    "Term ends when the first committee under the revised method begins its term",
    .fact "firstRevisedCommitteeTermBegins", .no⟩,
  ⟨12, "commencement", "2021 Annex I", .status, "Reaches commencement on 31 March 2021", newText, .no⟩,
  ⟨12, "prior-text", "Previous Annex I and amendment", .status,
    "Cease to apply under paragraph 12", newText, .no⟩
]

/-- These positions are in the 28-item list in Annex II §3, not EC subsector codes. -/
private def individualFC : Guard :=
  .any [.equalTo "functionalNumber" 2, inRangeOf "functionalNumber" 19 23,
        .equalTo "functionalNumber" 25, .equalTo "functionalNumber" 26, .equalTo "functionalNumber" 28]

private def corporateFC : Guard :=
  .both (inRangeOf "functionalNumber" 1 28) (.neg individualFC)

private def fcNumbers : Guard :=
  .both legcoSectors (inRangeOf "constituencyNominators" 10 20)

private def gcNumbers : Guard :=
  .both legcoSectors (inRangeOf "constituencyNominators" 100 200)

private def memberInitiative : Guard :=
  .any [.fact "individualMemberMotion", .fact "individualMemberBill",
        .fact "individualMemberAmendmentToGovernmentBill"]

/-- Full prescribed composition, plenary division, Art. 75. -/
private def annexQuorum : Guard := inRangeOf "membersPresent" 45 90

private def splitVote : Guard :=
  .all [.sumEq "membersPresent" ["ecPresent", "otherPresent"],
        annexQuorum, .atMost "ecPresent" 40, .atMost "otherPresent" 50,
        .majority "ecYes" "ecPresent", .majority "otherYes" "otherPresent"]

private def otherBasicLawVote : Guard := .fact "differentBasicLawVotingRule"

set_option maxRecDepth 4096 in
def annexII : List Rule := [
  ⟨1, "composition", "Legislative Council", .status,
    "Allocation matches the 90 seats returned through the three specified routes",
    .all [.equalTo "councilSeats" 90, .equalTo "ecSeats" 40, .equalTo "fcSeats" 30,
          .equalTo "gcSeats" 20], .no⟩,
  ⟨1, "committee", "Election Committee", .definition,
    "Use the Election Committee constituted under Annex I", .yes, .no⟩,

  ⟨2, "eligible-voter", "LegCo elector", .power,
    "May be nominated for the Election Committee constituency subject to other qualifications",
    .fact "eligibleLegcoVoter", .no⟩,
  ⟨2, "ec-nomination", "Election Committee constituency candidate", .status,
    "Meets the 10 to 20 nomination range with two to four in each sector",
    .both nominationTotal (.both legcoSectors (inRangeOf "ecNominators" 10 20)), .no⟩,
  ⟨2, "ec-single-nomination", "Election Committee member", .prohibition,
    "Nominate more than one candidate for the Election Committee constituency",
    .atLeast "ecCandidatesNominatedByMember" 2, .no⟩,
  ⟨2, "ec-ballot", "Election Committee", .procedure,
    "Vote by secret ballot from the nomination list", .yes, .no⟩,
  ⟨2, "choice-count", "Election Committee constituency ballot", .procedure,
    "The number selected must equal the number of members to be returned", .yes, .no⟩,
  ⟨2, "full-ballot", "Election Committee constituency ballot", .status,
    "Passes the choice-count test when all 40 seats are being filled",
    .both (.equalTo "seatsToFill" 40) (.equalTo "ballotChoices" 40), .no⟩,
  ⟨2, "ec-return", "Election Committee constituency candidate", .status,
    "Within the 40 winning positions in a full election after any tie resolution",
    .all [.equalTo "seatsToFill" 40, .fact "onNominationList", .fact "orderingSettled",
          inRangeOf "rankByVotes" 1 40], .no⟩,

  ⟨3, "functional-structure", "Functional constituencies", .status,
    "28 constituencies return 30 members, including three from Labour",
    .all [.equalTo "functionalConstituencies" 28, .equalTo "fcSeats" 30,
          .equalTo "labourSeats" 3], .no⟩,
  ⟨3, "labour", "Labour constituency", .procedure,
    "Return three members", .equalTo "functionalNumber" 27, .no⟩,
  ⟨3, "other-seats", "Other functional constituency", .procedure,
    "Return one member", inRangeOf "functionalNumber" 1 28, .equalTo "functionalNumber" 27⟩,
  ⟨3, "individual-voters", "Specified functional constituency", .procedure,
    "Elect by individual voters", individualFC, .no⟩,
  ⟨3, "corporate-voters", "Other functional constituency", .procedure,
    "Elect by eligible corporate voters", corporateFC, .no⟩,
  ⟨3, "corporate-class", "Prospective functional constituency corporate voter", .status,
    "Meets the representative-body and statutory designation tests only",
    .both corporateFC requiredCorporateClass, .no⟩,
  ⟨3, "operating-period", "Association or enterprise", .prohibition,
    "Become a functional constituency voter before three continuous years of operation after qualification",
    .both corporateFC durationShortfall, .fact "electoralLawDurationException"⟩,
  ⟨3, "fc-nomination", "Functional constituency candidate", .status,
    "Has 10 to 20 constituency nominators plus two to four EC members in each sector", fcNumbers, .no⟩,
  ⟨3, "fc-single-nomination", "Election Committee member", .prohibition,
    "Nominate more than one candidate across the functional constituency elections",
    .atLeast "fcCandidatesNominatedByMember" 2, .no⟩,
  ⟨3, "fc-ballot", "Functional constituency voters", .procedure,
    "Elect from the constituency's nomination list by secret ballot",
    inRangeOf "functionalNumber" 1 28, .no⟩,
  ⟨3, "fc-election-law", "HKSAR", .duty,
    "Prescribe corporate categories, eligible corporate voters and election methods by electoral law", .yes, .no⟩,

  ⟨4, "geographical-structure", "Geographical constituencies", .status,
    "Allocation matches ten constituencies of two directly elected seats each",
    .all [.equalTo "geographicalConstituencies" 10, .equalTo "seatsPerConstituency" 2,
          .equalTo "gcSeats" 20], .no⟩,
  ⟨4, "gc-nomination", "Geographical constituency candidate", .status,
    "Has 100 to 200 constituency nominators plus two to four EC members in each sector",
    gcNumbers, .no⟩,
  ⟨4, "gc-single-nomination", "Election Committee member", .prohibition,
    "Nominate more than one candidate across the direct geographical elections",
    .atLeast "gcCandidatesNominatedByMember" 2, .no⟩,
  ⟨4, "gc-ballot", "Geographical constituency voter", .procedure,
    "Choose one candidate on the nomination list by secret ballot", .yes, .no⟩,
  ⟨4, "gc-return", "Geographical constituency candidate", .status,
    "Within the two winning positions after any tie resolution",
    .all [.equalTo "seatsToFill" 2, .fact "onNominationList", .fact "orderingSettled",
          inRangeOf "rankByVotes" 1 2], .no⟩,
  ⟨4, "gc-election-law", "HKSAR", .duty,
    "Prescribe geographical boundaries and voting methods by electoral law", .yes, .no⟩,

  ⟨5, "review", "Candidate Eligibility Review Committee", .duty,
    "Review and confirm eligibility of the LegCo candidate", .fact "legcoCandidate", .no⟩,
  ⟨5, "findings", "Committee for Safeguarding National Security", .duty,
    "Assess the Basic Law and allegiance requirements on the police national security review",
    .both (.fact "legcoCandidate") (.fact "policeNationalSecurityReview"), .no⟩,
  ⟨5, "opinion", "Committee for Safeguarding National Security", .duty,
    "Give the Candidate Eligibility Review Committee an opinion concerning the unmet requirement",
    .both (.fact "legcoCandidate") adverseFinding, .no⟩,
  ⟨5, "proceedings", "Prospective litigant", .prohibition,
    "Institute proceedings over this eligibility decision made pursuant to the specified opinion",
    .both (.fact "legcoCandidate") reviewDecision, .no⟩,

  ⟨6, "regulation", "HKSAR", .duty,
    "Take measures under law against manipulating or undermining the election", electionInterference, .no⟩,
  -- II §7. The constitutional default is conditional on no different Basic Law procedure.
  ⟨7, "government-procedure", "Legislative Council", .procedure,
    "Count a single majority of members present for a government bill",
    .fact "governmentBill", otherBasicLawVote⟩,
  ⟨7, "member-procedure", "Legislative Council", .procedure,
    "Require separate majorities of EC members present and combined FC and GC members present",
    memberInitiative, otherBasicLawVote⟩,
  ⟨7, "government-majority", "Government bill", .status,
    "Clears the ordinary plenary voting threshold under the 90-seat composition",
    .all [.fact "governmentBill", annexQuorum, .majority "votesFor" "membersPresent"],
    otherBasicLawVote⟩,
  ⟨7, "member-majorities", "Individual member's proposal", .status,
    "Clears both ordinary plenary voting thresholds under the 90-seat composition",
    .both memberInitiative splitVote, otherBasicLawVote⟩,

  ⟨8, "amend", "NPC Standing Committee", .power,
    "Amend the LegCo formation method and voting procedures under law", .yes, .no⟩,
  ⟨8, "seek-views", "NPC Standing Committee", .duty,
    "Obtain views from different sectors of Hong Kong by appropriate means before amendment",
    .either (.fact "amendingLegcoFormationMethod") (.fact "amendingLegcoVotingProcedures"), .no⟩,
  ⟨9, "commencement", "2021 Annex II", .status,
    "Formation and voting provisions reach commencement on 31 March 2021", newText, .no⟩,
  ⟨9, "prior-text", "Previous Annex II and amendment", .status,
    "Cease to apply under paragraph 9", newText, .no⟩
]

namespace AnnexInputs

/-- Construct consistent sector and aggregate counts from one candidate's
distinct EC nominators. The FC/GC voter count is a separate requirement. -/
def nominations (s : Annex.Sectors) (voters : Option Nat := none) : World :=
  { numbers := [("sectorOneNominators", s.first), ("sectorTwoNominators", s.second),
                ("sectorThreeNominators", s.third), ("sectorFourNominators", s.fourth),
                ("sectorFiveNominators", s.fifth), ("ecNominators", s.total)] ++
                (voters.toList.map fun n => ("constituencyNominators", n)) }

/-- Two alternative scenarios for one tally, a government bill or an
individual member's motion. The Boolean selects the second scenario. -/
def division (t : Annex.Tally) (memberMotion : Bool) (special : Bool := false) : World :=
  { facts := [("governmentBill", !memberMotion), ("individualMemberMotion", memberMotion),
              ("individualMemberBill", false), ("individualMemberAmendmentToGovernmentBill", false),
              ("differentBasicLawVotingRule", special)]
    numbers := ("membersPresent", t.present) ::
      (if memberMotion then
        [("ecPresent", t.ecPresent), ("otherPresent", t.otherPresent),
         ("ecYes", t.ecYes), ("otherYes", t.otherYes)]
       else [("votesFor", t.yes)]) }

def allocation (sector subsector seats : Nat) : World :=
  { numbers := [("ecSector", sector), ("ecSubsector", subsector), ("allocatedSeats", seats)] }

end AnnexInputs

namespace AnnexChecks
open AnnexInputs
set_option maxRecDepth 4096
set_option maxHeartbeats 2500000

private theorem conjSome (a b : Bool) :
    conj (some a) (some b) = some (a && b) := by cases a <;> cases b <;> rfl

private theorem engagedSome (a : Bool) :
    some (outcome (some a) (some false)) = some Outcome.engaged ↔ a = true := by
  cases a <;> decide

theorem paragraphNumbers :
    (annexI.map Rule.article).eraseDups = List.range' 1 12 ∧
    (annexII.map Rule.article).eraseDups = List.range' 1 9 := by decide +kernel

/-- Recheck every printed seat count against the separate arithmetic transcription. -/
theorem allSubsectorRows :
    ((["industry", "professions", "community", "districts", "national"].zip
        Annex.subsectorSeats).zipIdx 1).all (fun ((slug, entries), sector) =>
      (entries.zipIdx 1).all (fun (seats, n) =>
        run annexI 3 slug (allocation sector n seats) == some .engaged)) = true := by
  decide +kernel

theorem wrongRow :
    run annexI 3 "industry" (allocation 1 14 17) = some .outside ∧
    run annexI 3 "industry" (allocation 1 14 16) = some .engaged ∧
    run annexI 3 "districts" (allocation 4 4 76) = some .outside ∧
    run annexI 3 "districts" (allocation 4 4 80) = some .engaged := by decide

private theorem sectorEval (s : Annex.Sectors) (v : Option Nat) (lo hi : Nat) :
    (eachSector lo hi).eval (nominations s v) = some (s.between lo hi) := by
  cases v <;> change conj (conj (some (decide (lo ≤ s.first))) (some (decide (s.first ≤ hi))))
    (conj (conj (some (decide (lo ≤ s.second))) (some (decide (s.second ≤ hi))))
    (conj (conj (some (decide (lo ≤ s.third))) (some (decide (s.third ≤ hi))))
    (conj (conj (some (decide (lo ≤ s.fourth))) (some (decide (s.fourth ≤ hi))))
    (conj (conj (some (decide (lo ≤ s.fifth))) (some (decide (s.fifth ≤ hi)))) (some true))))) = _
  all_goals simp only [conjSome, Annex.Sectors.between, Bool.decide_and, Bool.and_true, Bool.and_assoc]

private theorem totalEval (s : Annex.Sectors) :
    nominationTotal.eval (nominations s) = some true := by
  change some (s.total == s.first + (s.second + (s.third + (s.fourth + s.fifth)))) = some true
  simp [Annex.Sectors.total, Nat.add_assoc]

/-- For every five-sector allocation the guarded reading agrees with the
independent CE nomination checker. The upper bound follows from sector caps. -/
theorem ceNumericalAgreement (s : Annex.Sectors) :
    run annexI 6 "ce-nomination" (nominations s) = some .engaged ↔
      Annex.ceNomination s = true := by
  change some (outcome (conj (nominationTotal.eval (nominations s))
    (conj ((eachSector 15 300).eval (nominations s))
    (conj (some (decide (188 ≤ s.total))) (some (decide (s.total ≤ 1500))))))
    (some false)) = some Outcome.engaged ↔ _
  rw [totalEval, sectorEval, conjSome, conjSome, conjSome, Bool.true_and, engagedSome]
  simp only [Annex.ceNomination, Annex.sectorSize, Bool.and_eq_true, decide_eq_true_eq]
  exact ⟨fun h => ⟨h.1, h.2.1⟩, fun h => ⟨h.1, h.2, (Annex.Sectors.total_bounds h.1).2⟩⟩

theorem ceVoteAgreement (votes : Nat) :
    run annexI 7 "ce-votes" { numbers := [("supportVotes", votes)] } = some .engaged ↔
      Annex.ceVote votes = true := by
  change some (outcome (conj (some (decide (751 ≤ votes))) (some (decide (votes ≤ 1500))))
    (some false)) = some Outcome.engaged ↔ _
  rw [conjSome, engagedSome, Annex.ce_vote_range]
  simp

theorem committeeAgreement (s : Annex.Sectors) :
    run annexII 2 "ec-nomination" (nominations s) = some .engaged ↔
      Annex.ecNomination s = true := by
  change some (outcome (conj (nominationTotal.eval (nominations s))
    (conj ((eachSector 2 4).eval (nominations s))
    (conj (some (decide (10 ≤ s.total))) (some (decide (s.total ≤ 20))))))
    (some false)) = some Outcome.engaged ↔ _
  rw [totalEval, sectorEval, conjSome, conjSome, conjSome, Bool.true_and, engagedSome]
  simp only [Annex.ecNomination, Bool.decide_and]

theorem functionalAgreement (s : Annex.Sectors) (v : Nat) :
    run annexII 3 "fc-nomination" (nominations s v) = some .engaged ↔
      Annex.fcNomination s v = true := by
  change some (outcome (conj ((eachSector 2 4).eval (nominations s v))
    (conj (some (decide (10 ≤ v))) (some (decide (v ≤ 20)))))
    (some false)) = some Outcome.engaged ↔ _
  rw [sectorEval, conjSome, conjSome, engagedSome]
  simp only [Annex.fcNomination, Bool.decide_and]

theorem geographicalAgreement (s : Annex.Sectors) (v : Nat) :
    run annexII 4 "gc-nomination" (nominations s v) = some .engaged ↔
      Annex.gcNomination s v = true := by
  change some (outcome (conj ((eachSector 2 4).eval (nominations s v))
    (conj (some (decide (100 ≤ v))) (some (decide (v ≤ 200)))))
    (some false)) = some Outcome.engaged ↔ _
  rw [sectorEval, conjSome, conjSome, engagedSome]
  simp only [Annex.gcNomination, Bool.decide_and]

private def strictMajority (n d : Nat) :=
  ratio (some n) (some d) 1 2 (fun x y => decide (x > y))

private theorem majorityEval {n d : Nat} (valid : n ≤ d) (positive : 0 < d) :
    strictMajority n d = some (decide (d < 2 * n)) := by
  simp [strictMajority, ratio, positive, valid, Nat.mul_comm]

theorem governmentAgreement (t : Annex.Tally) (valid : t.sane = true) (positive : 0 < t.present) :
    run annexII 7 "government-majority" (division t false) = some .engaged ↔
      Annex.governmentPass t = true := by
  have bounded : t.yes ≤ t.present := by
    simp only [Annex.Tally.sane, decide_eq_true_eq] at valid
    unfold Annex.Tally.yes Annex.Tally.present
    omega
  change some (outcome (conj (some true)
    (conj (conj (some (decide (45 ≤ t.present))) (some (decide (t.present ≤ 90))))
          (conj (strictMajority t.yes t.present) (some true))))
    (some false)) = some Outcome.engaged ↔ _
  rw [majorityEval bounded positive]
  simp only [conjSome, engagedSome, Annex.governmentPass, valid, Bool.and_eq_true,
    Annex.quorum_iff, decide_eq_true_eq, true_and, and_true]

theorem splitAgreement (t : Annex.Tally) (valid : t.sane = true)
    (ec : 0 < t.ecPresent) (others : 0 < t.otherPresent) :
    run annexII 7 "member-majorities" (division t true) = some .engaged ↔
      Annex.memberPass t = true := by
  have h := valid
  simp only [Annex.Tally.sane, decide_eq_true_eq] at h
  change t.ecYes ≤ t.ecPresent ∧ t.ecPresent ≤ 40 ∧ t.otherYes ≤ t.otherPresent ∧ t.otherPresent ≤ 50 at h
  change some (outcome (conj (some true) (conj (some (t.present == t.present))
    (conj (conj (some (decide (45 ≤ t.present))) (some (decide (t.present ≤ 90))))
    (conj (some (decide (t.ecPresent ≤ 40))) (conj (some (decide (t.otherPresent ≤ 50)))
    (conj (strictMajority t.ecYes t.ecPresent)
          (conj (strictMajority t.otherYes t.otherPresent) (some true))))))))
    (some false)) = some Outcome.engaged ↔ _
  rw [majorityEval h.1 ec, majorityEval h.2.2.1 others]
  simp only [conjSome, engagedSome, Annex.memberPass, valid, Bool.and_eq_true,
    Annex.quorum_iff, decide_eq_true_eq, h.2.1, h.2.2.2, beq_self_eq_true, true_and, and_true]

/-- All 28 FC ordinals are accounted for. The individual and corporate classes are disjoint. -/
theorem functionalOrdinals :
    let ordinals := List.range' 1 28
    let which := fun (slug : String) =>
      ordinals.filter fun n =>
        run annexII 3 slug { numbers := [("functionalNumber", n)] } == some .engaged
    which "individual-voters" = [2, 19, 20, 21, 22, 23, 25, 26, 28] ∧
    which "corporate-voters" = [1, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 24, 27] ∧
    which "labour" = [27] ∧ (which "other-seats").length = 27 := by
  decide +kernel

theorem electoralLawException :
    let w : World :=
      { facts := [("association", true)]
        numbers := [("functionalNumber", 27), ("continuousOperatingYearsSinceQualification", 2)] }
    run annexII 3 "operating-period" w = some .unknown ∧
    run annexII 3 "operating-period" { w with
      facts := ("electoralLawDurationException", false) :: w.facts } = some .engaged ∧
    run annexII 3 "operating-period" { w with
      facts := ("electoralLawDurationException", true) :: w.facts } = some .excluded ∧
    run annexII 3 "operating-period" { w with
      numbers := [("functionalNumber", 27), ("continuousOperatingYearsSinceQualification", 3)] }
      = some .outside := by decide

theorem nominationsAreDistinct :
    run annexI 6 "ce-nomination" (nominations ⟨128, 15, 15, 15, 15⟩) = some .engaged ∧
    run annexI 6 "ce-nomination" (nominations ⟨129, 15, 15, 15, 14⟩) = some .outside ∧
    run annexII 3 "fc-nomination" (nominations ⟨2, 2, 2, 2, 2⟩) = some .unknown ∧
    run annexII 3 "fc-nomination" (nominations ⟨2, 2, 2, 2, 2⟩ (some 0)) = some .outside ∧
    run annexII 3 "fc-nomination" (nominations ⟨2, 2, 2, 2, 2⟩ (some 20)) = some .engaged ∧
    run annexII 4 "gc-nomination" (nominations ⟨2, 2, 2, 2, 2⟩ (some 20)) = some .outside ∧
    run annexII 4 "gc-nomination" (nominations ⟨2, 2, 2, 2, 2⟩ (some 100)) = some .engaged := by
  decide +kernel

theorem inconsistentNominations :
    let claimed := fun (n : Nat) (xs : List (String × Nat)) =>
      ({ numbers := ("ecNominators", n) :: xs } : World)
    let five := fun (n : Nat) =>
      [("sectorOneNominators", n), ("sectorTwoNominators", n), ("sectorThreeNominators", n),
       ("sectorFourNominators", n), ("sectorFiveNominators", n)]
    run annexI 6 "ce-nomination" (claimed 188 (five 15)) = some .outside ∧
    run annexII 2 "ec-nomination" (claimed 20 (five 2)) = some .outside ∧
    run annexII 2 "ec-nomination" (claimed 10 ((five 2).drop 1)) = some .unknown := by
  decide +kernel

theorem splitVersusOverall :
    let t : Annex.Tally := ⟨40, 50, 20, 50⟩
    run annexII 7 "government-majority" (division t false) = some .engaged ∧
    run annexII 7 "member-majorities" (division t true) = some .outside ∧
    run annexII 7 "member-majorities" (division ⟨40, 50, 21, 50⟩ true) = some .engaged ∧
    run annexII 7 "member-majorities" (division ⟨40, 50, 21, 50⟩ true true) = some .excluded := by
  decide +kernel

theorem inconsistentAttendance :
    let w : World :=
      { facts := [("individualMemberMotion", true), ("differentBasicLawVotingRule", false)]
        numbers := [("membersPresent", 90), ("ecPresent", 30), ("otherPresent", 50),
                    ("ecYes", 21), ("otherYes", 40)] }
    run annexII 7 "member-majorities" w = some .outside ∧
    run annexII 7 "member-majorities" { w with numbers := w.numbers.drop 1 } = some .unknown ∧
    run annexII 7 "member-majorities" (division ⟨30, 50, 21, 40⟩ true) = some .engaged := by
  decide +kernel

theorem proceedingsRequireSpecifiedOpinion :
    let w : World := { facts := [("electionCommitteeCandidate", true), ("cercEligibilityDecision", true)] }
    run annexI 8 "review" w = some .engaged ∧
    run annexI 8 "proceedings" w = some .unknown ∧
    run annexI 8 "proceedings" { w with
      facts := ("decisionPursuantToSecurityCommitteeOpinion", false) :: w.facts } = some .outside ∧
    run annexII 5 "proceedings" { facts := [("legcoCandidate", true), ("cercEligibilityDecision", true),
      ("decisionPursuantToSecurityCommitteeOpinion", true)] } = some .engaged := by
  decide +kernel

theorem dateAndTermAreSeparate :
    let w : World := { numbers := [("eventDate", 20210331)] }
    run annexI 12 "commencement" { numbers := [("eventDate", 20210330)] } = some .outside ∧
    run annexI 12 "commencement" w = some .engaged ∧
    run annexII 9 "prior-text" w = some .engaged ∧
    run annexI 11 "outgoing-term" w = some .unknown ∧
    run annexI 11 "outgoing-term" { facts := [("firstRevisedCommitteeTermBegins", true)] }
      = some .engaged := by decide +kernel

end AnnexChecks
end HKLaw.Charter
