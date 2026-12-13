import HKLaw.Charter

/-!
# Basic Law, Chapter IV · Political structure

One World concerns a single person, instrument, motion or decision at the stage
named by the rule. An engaged power is not its exercise. Read conjunctive
requirements across articles together, especially 48–50, 73–76 and 88–90.
Rules prefixed i18- and i27- draw on the interpretations linked by the chapter.
Sources, input conventions and limitations are in docs/CHARTER-GOVERNMENT.md.
-/

namespace HKLaw.Charter

private def hkCitizenStatus : Guard :=
  .all [.fact "chineseCitizen", .fact "permanentResident", .neg (.fact "foreignRightOfAbode")]

private def seniorQualifications : Guard :=
  .all [hkCitizenStatus, .atLeast "ageYears" 40, .atLeast "ordinaryHKYears" 20]

/- Articles 48(5) and 101 enumerate the same posts. -/
private def listedPost : Guard :=
  .any [.fact "departmentSecretary", .fact "deputyDepartmentSecretary", .fact "bureauDirector",
        .fact "commissionerAgainstCorruption", .fact "directorOfAudit", .fact "commissionerOfPolice",
        .fact "directorOfImmigration", .fact "commissionerOfCustomsAndExcise"]

private def returnedBillVote : Guard :=
  .all [.fact "billReturnedForReconsideration", .fact "sameBillPutAgain",
        .share "votesForOriginalAgain" "allMembers" 2 3]

private def dissolutionConditions : Guard :=
  .all [.fact "noConsensusAfterConsultations", .fact "executiveCouncilConsulted",
        .equalTo "dissolutionsThisTerm" 0]

private def actingNeeded : Guard :=
  .either (.fact "shortInability") (.fact "officeVacant")

private def excoException : Guard :=
  .any [.fact "appointingOfficial", .fact "removingOfficial", .fact "discipliningOfficial",
        .fact "emergencyMeasure"]

private def quorum75 : Guard := .share "membersPresent" "allMembers" 1 2

private def investigationGrounds : Guard :=
  .all [.share "jointMovers" "allMembers" 1 4,
        .either (.fact "seriousBreachOfLawCharged") (.fact "derelictionOfDutyCharged"),
        .fact "ceRefusesToResign"]

private def restrictedMemberBill : Guard :=
  .any [.fact "concernsPublicExpenditure", .fact "concernsPoliticalStructure",
        .fact "concernsGovernmentOperation"]

private def seniorJudicialPost : Guard :=
  .any [.fact "cfaChiefJustice", .fact "otherCfaJudge", .fact "highCourtChiefJudge"]

private def judicialChange : Guard :=
  .both seniorJudicialPost (.either (.fact "appointingJudge") (.fact "removingJudge"))

private def judicialGrounds : Guard :=
  .either (.fact "unableToDischargeDuties") (.fact "judicialMisbehaviour")

private def chiefJusticeTribunal : Guard :=
  .all [.fact "cfaChiefJustice", judicialGrounds, .fact "ceAppointedTribunal",
        .atLeast "localJudgesOnTribunal" 5]

private def foreignPublicService : Guard :=
  .both (.fact "foreignNational")
    (.either (.fact "previousHongKongPublicService") (.fact "holdsPermanentIdentityCard"))

private def outsideSpecialist : Guard :=
  .all [.fact "outsideRecruitmentNeeded", .fact "qualifiedCandidateOutsideHongKong",
        .either (.fact "professionalPost") (.fact "technicalPost")]

private def retirementOrDeparture : Guard :=
  .either (.fact "retired") (.fact "leftServiceUnderRegulations")

private def oathOffice : Guard :=
  .any [.fact "chiefExecutive", .fact "principalOfficial", .fact "executiveCouncillor",
        .fact "legcoMember", .fact "judge", .fact "otherJudiciaryMember"]

private def oathRefusal : Guard :=
  .any [.fact "declinedOath", .fact "deliberatelyChangedOathWords",
        .fact "insincereOath", .fact "nonSolemnOath"]

private def oathBar : Guard :=
  .both oathOffice (.any [oathRefusal, .fact "failedToTakeLawfulValidOath", .fact "oathDeterminedInvalid"])

set_option maxRecDepth 4096 in
def government : List Rule := [
  -- Section 1 · Chief Executive and supporting bodies
  ⟨43, "head", "Chief Executive", .status, "Head of the HKSAR", .yes, .no⟩,
  ⟨43, "represent", "Chief Executive", .duty, "Represent the HKSAR", .yes, .no⟩,
  ⟨43, "accountability", "Chief Executive", .duty,
    "Answer to the Central People's Government and the HKSAR under the Basic Law", .yes, .no⟩,
  ⟨44, "qualifications", "Chief Executive candidate", .status,
    "Meets the personal qualifications in Article 44", seniorQualifications, .no⟩,
  ⟨45, "local-selection", "HKSAR", .procedure,
    "Select the Chief Executive locally by election or consultation under the applicable method", .yes, .no⟩,
  ⟨45, "appointment", "Central People's Government", .procedure, "Appoint the locally selected Chief Executive",
    .either (.fact "selectedByLocalElection") (.fact "selectedByLocalConsultation"), .no⟩,
  ⟨45, "progress", "Selection method", .principle,
    "Account for local circumstances and progress in gradual, orderly steps", .yes, .no⟩,
  ⟨45, "suffrage", "Selection method", .objective,
    "Universal suffrage following democratic nomination by a broadly representative committee", .yes, .no⟩,
  ⟨45, "annex", "Selection authorities", .procedure, "Apply the specific method in Annex I", .yes, .no⟩,
  ⟨46, "ordinary-term", "Chief Executive", .status, "Ordinary term lasts five years",
    .yes, .fact "fillingMidtermVacancy"⟩,
  ⟨46, "consecutive-limit", "Chief Executive", .prohibition, "Serve a further consecutive term",
    .atLeast "precedingConsecutiveTerms" 2, .no⟩,
  ⟨47, "conduct", "Chief Executive", .duty, "Maintain integrity and dedication to office", .yes, .no⟩,
  ⟨47, "assets", "Chief Executive", .duty, "Declare assets to the Chief Justice of the Court of Final Appeal",
    .fact "assumingOffice", .no⟩,
  ⟨47, "record-assets", "Receiving authority", .duty, "Record the asset declaration",
    .fact "ceAssetDeclarationReceived", .no⟩,
  ⟨48, "lead", "Chief Executive", .power, "Lead the HKSAR Government", .yes, .no⟩,
  ⟨48, "implement", "Chief Executive", .duty, "Take responsibility for implementing the law concerned",
    .either (.fact "basicLaw") (.fact "otherLawApplicableUnderBasicLaw"), .no⟩,
  ⟨48, "bills", "Chief Executive", .power, "Sign the bill and promulgate the law, subject to Articles 49–50",
    .fact "legcoPassedBill", .no⟩,
  ⟨48, "budget", "Chief Executive", .duty, "Sign the budget", .fact "legcoPassedBudget", .no⟩,
  ⟨48, "fiscal-record", "Chief Executive", .duty,
    "Report budgets and final accounts to the Central People's Government for recording", .yes, .no⟩,
  ⟨48, "policy", "Chief Executive", .power, "Determine government policy", .yes, .no⟩,
  ⟨48, "orders", "Chief Executive", .power, "Issue executive orders", .yes, .no⟩,
  ⟨48, "nominate", "Chief Executive", .power,
    "Nominate and submit the official to the Central People's Government for appointment", listedPost, .no⟩,
  ⟨48, "recommend-removal", "Chief Executive", .power,
    "Recommend removal to the Central People's Government", listedPost, .no⟩,
  ⟨48, "judges", "Chief Executive", .power, "Appoint or remove judges at any level under Articles 88–90",
    .fact "legalProcedureFollowed", .no⟩,
  ⟨48, "public-offices", "Chief Executive", .power, "Appoint or remove public office holders",
    .fact "legalProcedureFollowed", .no⟩,
  ⟨48, "directions", "Chief Executive", .duty, "Implement the central government directive",
    .both (.fact "centralGovernmentDirective") (.fact "matterProvidedForByBasicLaw"), .no⟩,
  ⟨48, "central-authority", "Chief Executive", .power, "Handle external or other affairs for the HKSAR Government",
    .fact "centralAuthoritiesAuthorisedMatter", .no⟩,
  ⟨48, "money-motions", "Chief Executive", .power, "Approve introduction of the motion in LegCo",
    .either (.fact "revenueMotion") (.fact "expenditureMotion"), .no⟩,
  ⟨48, "evidence", "Chief Executive", .power,
    "Decide whether personnel should give evidence to LegCo or a committee, weighing security and vital public interests",
    .either (.fact "governmentOfficialWitness") (.fact "witnessInChargeOfGovernmentAffairs"), .no⟩,
  ⟨48, "pardon", "Chief Executive", .power, "Pardon the convicted person", .fact "criminalConviction", .no⟩,
  ⟨48, "commute", "Chief Executive", .power, "Commute the penalty", .fact "criminalConviction", .no⟩,
  ⟨48, "petitions", "Chief Executive", .duty, "Handle petitions and complaints", .yes, .no⟩,
  ⟨49, "return", "Chief Executive", .power, "Return the bill to LegCo for reconsideration",
    .all [.fact "legcoPassedBill", .fact "ceConsidersBillAgainstOverallHkInterests",
          .fact "withinThreeMonthsOfPassage"], .no⟩,
  ⟨49, "repass", "Chief Executive", .duty, "Sign and promulgate within one month or proceed under Article 50",
    returnedBillVote, .no⟩,
  ⟨50, "dissolve-signature", "Chief Executive", .power, "Dissolve LegCo over refusal to sign the repassed bill",
    .all [returnedBillVote, .fact "ceRefusesSignature", dissolutionConditions], .no⟩,
  ⟨50, "dissolve-budget", "Chief Executive", .power, "Dissolve LegCo over the government's budget",
    .both (.fact "legcoRefusesGovernmentBudget") dissolutionConditions, .no⟩,
  ⟨50, "dissolve-important-bill", "Chief Executive", .power, "Dissolve LegCo over another important government bill",
    .both (.fact "legcoRefusesOtherImportantGovernmentBill") dissolutionConditions, .no⟩,
  ⟨50, "consult", "Chief Executive", .duty, "Consult the Executive Council before dissolution",
    .fact "dissolutionProposed", .no⟩,
  ⟨50, "no-repeat", "Chief Executive", .prohibition, "Dissolve LegCo again in the same term",
    .atLeast "dissolutionsThisTerm" 1, .no⟩,
  ⟨51, "apply", "Chief Executive", .power, "Ask LegCo for provisional appropriations",
    .fact "legcoRefusesGovernmentBudget", .no⟩,
  ⟨51, "interim-approval", "Chief Executive", .power,
    "Approve short-term provisional appropriations based on the previous fiscal year's expenditure",
    .both (.fact "dissolutionPreventsAppropriationApproval") (.fact "beforeNewLegcoElection"), .no⟩,
  ⟨52, "incapacity", "Chief Executive", .duty,
    "Resign for loss of capacity to discharge the duties through serious illness or other reasons",
    .both (.fact "ceLostCapacityToDischargeDuties")
      (.either (.fact "seriousIllnessCause") (.fact "otherIncapacityCause")), .no⟩,
  ⟨52, "signature-deadlock", "Chief Executive", .duty, "Resign after persisting in refusal to sign",
    .all [.fact "dissolvedAfterTwoSignatureRefusals", .fact "newCouncilVotesOnOriginal",
          .share "newVotesForOriginal" "newAllMembers" 2 3, .fact "ceStillRefusesSignature"], .no⟩,
  ⟨52, "legislative-deadlock", "Chief Executive", .duty, "Resign after renewed rejection of the disputed measure",
    .both (.either (.fact "dissolvedOverBudget") (.fact "dissolvedOverOtherImportantBill"))
      (.fact "newCouncilStillRefusesOriginal"), .no⟩,
  ⟨53, "administration", "Administrative Secretary", .duty, "Act temporarily for the Chief Executive",
    .both actingNeeded (.fact "administrationAvailable"), .no⟩,
  ⟨53, "finance", "Financial Secretary", .duty, "Act temporarily as second in order",
    .all [actingNeeded, .neg (.fact "administrationAvailable"), .fact "financeAvailable"], .no⟩,
  ⟨53, "justice", "Secretary of Justice", .duty, "Act temporarily as third in order",
    .all [actingNeeded, .neg (.fact "administrationAvailable"), .neg (.fact "financeAvailable"),
          .fact "justiceAvailable"], .no⟩,
  ⟨53, "vacancy", "Selection authorities", .duty, "Select a successor within six months under Article 45",
    .fact "officeVacant", .no⟩,
  ⟨53, "i18-successor", "Selection authorities", .procedure,
    "Determine the successor's term under the applicable Article 45 selection method",
    .fact "fillingMidtermVacancy", .no⟩,
  ⟨53, "i18-pre-reform", "Successor Chief Executive", .status,
    "Serve the remainder of the predecessor's term under the pre-2007 committee arrangement",
    .all [.fact "fillingMidtermVacancy", .atMost "vacancyYear" 2006,
          .fact "originalFiveYearElectionCommitteeArrangement"], .no⟩,
  ⟨54, "advice", "Executive Council", .status, "Assist the Chief Executive with policy decisions", .yes, .no⟩,
  ⟨55, "appointment", "Chief Executive", .power, "Choose and appoint an Executive Council member",
    .both hkCitizenStatus (.any [.fact "executivePrincipalOfficial", .fact "legcoMember", .fact "publicFigure"]), .no⟩,
  ⟨55, "removal", "Chief Executive", .power, "Decide on removal of an Executive Council member", .yes, .no⟩,
  ⟨55, "term", "Executive Council member", .prohibition, "Serve on this appointment beyond the appointing CE's term",
    .fact "appointingCeTermExpired", .no⟩,
  ⟨55, "guests", "Chief Executive", .power, "Invite a person concerned to attend a Council meeting",
    .fact "ceDeemsInvitationNecessary", .no⟩,
  ⟨56, "preside", "Chief Executive", .duty, "Chair the Executive Council", .yes, .no⟩,
  ⟨56, "consult-policy", "Chief Executive", .duty, "Consult the Executive Council before deciding important policy",
    .fact "importantPolicyDecisionProposed", excoException⟩,
  ⟨56, "consult-bill", "Chief Executive", .duty, "Consult the Executive Council before introducing a bill in LegCo",
    .fact "billIntroductionProposed", excoException⟩,
  ⟨56, "consult-subordinate", "Chief Executive", .duty, "Consult the Executive Council before making subordinate legislation",
    .fact "subordinateLegislationProposed", excoException⟩,
  ⟨56, "consult-dissolution", "Chief Executive", .duty, "Consult the Executive Council before dissolving LegCo",
    .fact "dissolutionProposed", excoException⟩,
  ⟨56, "reasons", "Chief Executive", .duty, "Record specific reasons for departing from the majority opinion",
    .fact "rejectsExecutiveCouncilMajorityOpinion", .no⟩,
  ⟨57, "establish", "HKSAR", .duty, "Establish a Commission Against Corruption", .yes, .no⟩,
  ⟨57, "independence", "Commission Against Corruption", .principle, "Operate independently", .yes, .no⟩,
  ⟨57, "accountability", "Commission Against Corruption", .duty, "Answer to the Chief Executive", .yes, .no⟩,
  ⟨58, "establish", "HKSAR", .duty, "Establish a Commission of Audit", .yes, .no⟩,
  ⟨58, "independence", "Commission of Audit", .principle, "Operate independently", .yes, .no⟩,
  ⟨58, "accountability", "Commission of Audit", .duty, "Answer to the Chief Executive", .yes, .no⟩,

  -- Section 2 · Executive authorities
  ⟨59, "executive", "HKSAR Government", .status, "Constitutes the executive authorities of the Region", .yes, .no⟩,
  ⟨60, "head", "Chief Executive", .status, "Head of the HKSAR Government", .yes, .no⟩,
  ⟨60, "departments", "HKSAR Government", .duty,
    "Maintain departments for administration, finance and justice, with bureaux, divisions and commissions", .yes, .no⟩,
  ⟨61, "qualifications", "Principal official candidate", .status,
    "Meets the personal qualifications in Article 61", .both hkCitizenStatus (.atLeast "ordinaryHKYears" 15), .no⟩,
  ⟨62, "policy", "HKSAR Government", .power, "Develop and carry out policy", .yes, .no⟩,
  ⟨62, "administration", "HKSAR Government", .power, "Manage administrative affairs", .yes, .no⟩,
  ⟨62, "external", "HKSAR Government", .power, "Conduct external affairs",
    .fact "centralGovernmentAuthorisedUnderBasicLaw", .no⟩,
  ⟨62, "accounts", "HKSAR Government", .power, "Prepare and present budgets and final accounts", .yes, .no⟩,
  ⟨62, "legislation", "HKSAR Government", .power, "Prepare and introduce bills, motions and subordinate legislation",
    .yes, .no⟩,
  ⟨62, "spokespersons", "HKSAR Government", .power, "Send officials to attend LegCo and speak for the government",
    .yes, .no⟩,
  ⟨63, "prosecutor", "Department of Justice", .power, "Control criminal prosecutions", .yes, .no⟩,
  ⟨63, "independence", "Department of Justice", .principle, "Exercise prosecutorial control free of interference",
    .yes, .no⟩,
  ⟨64, "law", "HKSAR Government", .duty, "Comply with the law", .yes, .no⟩,
  ⟨64, "answerability", "HKSAR Government", .duty, "Answer to LegCo", .yes, .no⟩,
  ⟨64, "implement", "HKSAR Government", .duty, "Implement the enacted law",
    .both (.fact "legcoPassedLaw") (.fact "lawInForce"), .no⟩,
  ⟨64, "report", "HKSAR Government", .duty, "Present regular policy addresses to LegCo", .yes, .no⟩,
  ⟨64, "questions", "HKSAR Government", .duty, "Answer questions put by LegCo members",
    .fact "memberRaisedQuestion", .no⟩,
  ⟨64, "finance", "HKSAR Government", .duty, "Obtain LegCo approval",
    .either (.fact "taxationProposed") (.fact "publicExpenditureProposed"), .no⟩,
  ⟨65, "advisory-bodies", "Executive authorities", .duty,
    "Keep the previous system for establishing advisory bodies", .yes, .no⟩,

  -- Section 3 · Legislature
  ⟨66, "legislature", "Legislative Council", .status, "Legislature of the HKSAR", .yes, .no⟩,
  ⟨67, "ordinary", "LegCo candidate", .status, "Falls within the ordinary membership class",
    hkCitizenStatus, .no⟩,
  ⟨67, "exceptional", "LegCo candidate", .status, "May fall within the combined exceptional membership allowance",
    .all [.fact "permanentResident", .either (.neg (.fact "chineseCitizen")) (.fact "foreignRightOfAbode"),
          .atLeast "nonChineseOrForeignAbode" 1,
          .atMostShare "nonChineseOrForeignAbode" "allMembers" 1 5], .no⟩,
  ⟨68, "elections", "Legislative Council", .procedure, "Form the Council by election", .yes, .no⟩,
  ⟨68, "progress", "Electoral authorities", .principle, "Adapt the method to local conditions with gradual orderly progress",
    .yes, .no⟩,
  ⟨68, "suffrage", "Electoral authorities", .objective, "Elect every member by universal suffrage", .yes, .no⟩,
  ⟨68, "annex", "Legislative Council", .procedure, "Use Annex II for formation and votes on bills and motions",
    .yes, .no⟩,
  ⟨69, "ordinary-term", "Legislative Council", .status, "Term lasts four years", .yes, .fact "firstLegcoTerm"⟩,
  ⟨69, "first-term", "Legislative Council", .status, "First term lasts two years", .fact "firstLegcoTerm", .no⟩,
  ⟨70, "fresh-election", "Electoral authorities", .duty, "Reconstitute LegCo by election under Article 68 within three months",
    .fact "ceDissolvedLegcoUnderBasicLaw", .no⟩,
  ⟨71, "elect", "LegCo members", .procedure, "Elect the President from their own membership", .yes, .no⟩,
  ⟨71, "qualifications", "LegCo President candidate", .status,
    "Meets the membership and personal qualifications for the presidency",
    .both (.fact "legcoMember") seniorQualifications, .no⟩,
  ⟨72, "chair", "LegCo President", .duty, "Chair LegCo meetings", .yes, .no⟩,
  ⟨72, "agenda", "LegCo President", .power, "Set the agenda", .yes, .no⟩,
  ⟨72, "priority", "LegCo President", .duty, "Give a government bill priority for agenda inclusion",
    .fact "governmentBillForAgenda", .no⟩,
  ⟨72, "timing", "LegCo President", .power, "Set meeting times", .yes, .no⟩,
  ⟨72, "special", "LegCo President", .power, "Call a special session", .fact "legcoInRecess", .no⟩,
  ⟨72, "emergency", "LegCo President", .duty, "Call an emergency session", .fact "ceRequestsEmergencySession", .no⟩,
  ⟨72, "other-functions", "LegCo President", .power, "Exercise additional procedural functions",
    .fact "prescribedByLegcoRules", .no⟩,
  ⟨73, "laws", "Legislative Council", .power, "Enact, amend or repeal legislation",
    .both (.fact "consistentWithBasicLaw") (.fact "legalProcedureFollowed"), .no⟩,
  ⟨73, "budget", "Legislative Council", .power, "Examine and approve a budget",
    .fact "governmentIntroducedBudget", .no⟩,
  ⟨73, "tax", "Legislative Council", .power, "Approve taxation", .yes, .no⟩,
  ⟨73, "spending", "Legislative Council", .power, "Approve public spending", .yes, .no⟩,
  ⟨73, "policy", "Legislative Council", .power, "Receive and debate the Chief Executive's policy addresses", .yes, .no⟩,
  ⟨73, "questions", "Legislative Council", .power, "Question the government about its work", .yes, .no⟩,
  ⟨73, "debate", "Legislative Council", .power, "Debate the issue", .fact "issueConcernsPublicInterests", .no⟩,
  ⟨73, "endorse", "Legislative Council", .power, "Endorse the appointment or removal of the judge",
    judicialChange, .no⟩,
  ⟨73, "complaints", "Legislative Council", .power, "Receive and deal with a complaint",
    .fact "complainantHongKongResident", .no⟩,
  ⟨73, "investigation", "Legislative Council", .power,
    "Mandate the CFA Chief Justice to form and chair an independent investigation committee",
    .both investigationGrounds (.fact "investigationMotionPassed"), .no⟩,
  ⟨73, "committee", "Independent investigation committee", .duty, "Investigate the charges and report findings to LegCo",
    .fact "committeeFormedUnderMandate", .no⟩,
  ⟨73, "impeachment", "Legislative Council", .power,
    "Pass the impeachment motion and refer it to the Central People's Government for decision",
    .both (.fact "mandatedCommitteeFindsSufficientEvidence") (.share "impeachmentYes" "allMembers" 2 3), .no⟩,
  ⟨73, "summon", "Legislative Council", .power, "Summon persons concerned to testify or give evidence",
    .both (.fact "exercisingListedLegcoFunction") (.fact "summonsNeeded"), .no⟩,
  ⟨74, "member-bill", "LegCo members", .power, "Introduce the bill singly or jointly",
    .all [.fact "consistentWithBasicLaw", .fact "legalProcedureFollowed",
          .either (.neg (.fact "concernsGovernmentPolicy")) (.fact "priorWrittenCeConsent")],
    restrictedMemberBill⟩,
  ⟨74, "policy-consent", "LegCo members", .duty, "Secure written consent from the Chief Executive before introduction",
    .fact "concernsGovernmentPolicy", .no⟩,
  ⟨75, "quorum", "Legislative Council", .procedure, "Meets the constitutional minimum attendance for a Council meeting",
    quorum75, .no⟩,
  ⟨75, "rules", "Legislative Council", .power, "Make its own rules of procedure",
    .yes, .fact "rulesContraveneBasicLaw"⟩,
  ⟨76, "no-early-effect", "Passed bill", .prohibition, "Take effect before both signature and promulgation",
    .fact "legcoPassedBill", .both (.fact "ceSignedBill") (.fact "cePromulgatedLaw")⟩,
  ⟨77, "speech", "LegCo member", .right, "Immunity from legal action over a statement at a Council meeting",
    .fact "statementAtCouncilMeeting", .no⟩,
  ⟨78, "arrest", "LegCo member", .right, "Protection from arrest while attending or travelling to the meeting",
    .either (.fact "attendingCouncilMeeting") (.fact "onWayToCouncilMeeting"), .no⟩,
  ⟨79, "incapacity", "LegCo President", .duty,
    "Declare loss of qualification for inability to serve through serious illness or other circumstances",
    .both (.fact "memberUnableToDischargeDuties")
      (.either (.fact "seriousIllnessCause") (.fact "otherIncapacityCause")), .no⟩,
  ⟨79, "absence", "LegCo President", .duty, "Declare loss of membership qualification for sustained absence",
    .atLeast "consecutiveMonthsAbsentFromMeetings" 3,
    .either (.fact "presidentConsentedToAbsence") (.fact "validReasonForAbsence")⟩,
  ⟨79, "residence", "LegCo President", .duty, "Declare loss of qualification after permanent resident status ends",
    .either (.fact "lostPermanentResidence") (.fact "renouncedPermanentResidence"), .no⟩,
  ⟨79, "public-service", "LegCo President", .duty, "Declare loss of membership qualification on entering public service",
    .both (.fact "acceptedGovernmentAppointment") (.fact "becamePublicServant"), .no⟩,
  ⟨79, "debt", "LegCo President", .duty, "Declare loss of membership qualification on the specified financial ground",
    .either (.fact "bankrupt") (.fact "failedToObeyDebtRepaymentOrder"), .no⟩,
  ⟨79, "conviction", "LegCo President", .duty, "Declare loss of membership qualification after the removal motion",
    .all [.fact "criminalConvictionHereOrElsewhere", .atLeast "imprisonmentMonths" 1, quorum75,
          .share "removalMotionYes" "membersPresent" 2 3], .no⟩,
  ⟨79, "censure", "LegCo President", .duty, "Declare loss of membership qualification after censure",
    .all [.either (.fact "misbehaviour") (.fact "breachOfOath"), quorum75,
          .share "censureYes" "membersPresent" 2 3], .no⟩,

  -- Section 4 · Judiciary
  ⟨80, "courts", "HKSAR courts at all levels", .status, "Constitute the judiciary and exercise judicial power", .yes, .no⟩,
  ⟨81, "system", "HKSAR", .duty,
    "Establish the Court of Final Appeal, High Court, district courts, magistrates' courts and special courts",
    .yes, .no⟩,
  ⟨81, "high-court", "High Court", .status, "Consists of the Court of Appeal and the Court of First Instance",
    .yes, .no⟩,
  ⟨81, "continuity", "HKSAR", .duty, "Maintain the previous judicial system",
    .yes, .fact "changeConsequentOnCfaEstablishment"⟩,
  ⟨82, "final", "Court of Final Appeal", .power, "Exercise final adjudication for the HKSAR", .yes, .no⟩,
  ⟨82, "invite", "Court of Final Appeal", .power, "Invite a judge to sit",
    .both (.fact "invitationNeeded") (.fact "judgeFromOtherCommonLawJurisdiction"), .no⟩,
  ⟨83, "legal-basis", "HKSAR", .principle, "Prescribe court structure, powers and functions at each level by law",
    .yes, .no⟩,
  ⟨84, "applicable-law", "HKSAR courts", .duty, "Adjudicate under the laws applicable through Article 18", .yes, .no⟩,
  ⟨84, "precedent", "HKSAR courts", .power, "Refer to the precedent",
    .fact "precedentFromOtherCommonLawJurisdiction", .no⟩,
  ⟨85, "independence", "HKSAR courts", .principle, "Exercise judicial power independently and without interference",
    .yes, .no⟩,
  ⟨85, "immunity", "Member of the judiciary", .right, "Immunity from legal action for performance of judicial functions",
    .fact "performingJudicialFunction", .no⟩,
  ⟨86, "jury", "HKSAR", .principle, "Preserve the previous principle of jury trial", .yes, .no⟩,
  ⟨87, "continuity", "HKSAR courts", .duty, "Preserve the former principles of procedure and the parties' rights",
    .either (.fact "criminalProceedings") (.fact "civilProceedings"), .no⟩,
  ⟨87, "trial", "Arrested person", .right, "Receive a fair trial before judicial authorities without delay",
    .fact "lawfullyArrested", .no⟩,
  ⟨87, "innocence", "Arrested person", .right, "Benefit from the presumption of innocence",
    .fact "lawfullyArrested", .fact "convictedByJudicialAuthority"⟩,
  ⟨88, "appointment", "Chief Executive", .procedure, "Appoint judges on commission recommendation, also subject to Article 90",
    .all [.fact "commissionRecommendedJudge", .fact "independentCommission", .fact "includesLocalJudges",
          .fact "includesLegalProfession", .fact "includesEminentPersonsFromOtherSectors"], .no⟩,
  ⟨89, "judge-removal", "Chief Executive", .power, "Remove a judge other than the CFA Chief Justice, subject to Article 90",
    .all [.neg (.fact "cfaChiefJustice"), judicialGrounds, .fact "cfaChiefJusticeAppointedTribunal",
          .atLeast "localJudgesOnTribunal" 3, .fact "tribunalRecommendsRemoval"], .no⟩,
  ⟨89, "chief-investigation", "Tribunal appointed by the Chief Executive", .procedure,
    "Investigate the CFA Chief Justice on the specified grounds", chiefJusticeTribunal, .no⟩,
  ⟨89, "chief-removal", "Chief Executive", .power, "Remove the CFA Chief Justice under the Basic Law procedure",
    .all [chiefJusticeTribunal, .fact "tribunalRecommendsRemoval", .fact "legcoEndorsedRemoval",
          .fact "otherBasicLawProceduresFollowed"], .no⟩,
  ⟨90, "chief-status", "Candidate for either chief judicial post", .status,
    "Meets the citizenship and residence conditions for the two chief posts",
    .both (.either (.fact "cfaChiefJustice") (.fact "highCourtChiefJudge")) hkCitizenStatus, .no⟩,
  ⟨90, "endorsement", "Chief Executive", .duty, "Obtain LegCo endorsement in addition to the Article 88 or 89 process",
    judicialChange, .no⟩,
  ⟨90, "record", "Chief Executive", .duty, "Report the appointment or removal to the NPC Standing Committee for recording",
    .both seniorJudicialPost (.either (.fact "judgeAppointed") (.fact "judgeRemoved")), .no⟩,
  ⟨91, "other-judiciary", "HKSAR", .duty, "Keep the previous system of appointment and removal",
    .fact "otherJudiciaryMember", .no⟩,
  ⟨92, "merit", "Judicial selection authorities", .duty,
    "Choose judges and other judicial personnel on judicial and professional merit", .yes, .no⟩,
  ⟨92, "recruitment", "Judicial selection authorities", .power, "Recruit judges and other judicial personnel",
    .fact "candidateFromOtherCommonLawJurisdiction", .no⟩,
  ⟨93, "retain", "Member of the judiciary", .right, "Remain employed and retain seniority",
    .fact "servedInHongKongJudiciaryBeforeEstablishment", .no⟩,
  ⟨93, "conditions", "Member of the judiciary", .right, "Keep at least the prior pay, allowances, benefits and conditions",
    .both (.fact "servedInHongKongJudiciaryBeforeEstablishment") (.fact "continuesInEmployment"), .no⟩,
  ⟨93, "benefits", "HKSAR Government", .duty,
    "Pay judicial personnel or dependants all pension, gratuity, allowance and benefit entitlements on no worse terms",
    .both (.fact "judicialService") retirementOrDeparture, .no⟩,
  ⟨94, "lawyers", "HKSAR Government", .power,
    "Regulate work and practice by local and outside lawyers on the basis of the previous system", .yes, .no⟩,
  ⟨95, "relations", "HKSAR", .power, "Maintain judicial relations with judicial organs elsewhere in the country",
    .both (.fact "consultationsHeld") (.fact "inAccordanceWithLaw"), .no⟩,
  ⟨95, "assistance", "Judicial authorities", .power, "Provide mutual assistance with judicial organs elsewhere in the country",
    .both (.fact "consultationsHeld") (.fact "inAccordanceWithLaw"), .no⟩,
  ⟨96, "foreign-assistance", "HKSAR Government", .power, "Arrange appropriate reciprocal judicial assistance with foreign states",
    .either (.fact "centralGovernmentAssists") (.fact "centralGovernmentAuthorises"), .no⟩,

  -- Section 5 · District organizations
  ⟨97, "advice", "HKSAR", .power,
    "Establish a district body for government consultation on district administration or other affairs",
    .neg (.fact "organOfPoliticalPower"), .no⟩,
  ⟨97, "services", "HKSAR", .power,
    "Establish a district service body for work such as culture, recreation or environmental sanitation",
    .neg (.fact "organOfPoliticalPower"), .no⟩,
  ⟨98, "statutory-basis", "HKSAR", .principle,
    "Prescribe district organizations' formation, powers and functions by law", .yes, .no⟩,

  -- Section 6 · Public servants
  ⟨99, "permanent-residence", "Departmental public servant", .duty, "Hold Hong Kong permanent resident status",
    .yes, .any [.fact "belowRankSpecifiedByLaw", .both foreignPublicService (.neg listedPost),
                .both (.fact "foreignNational") (.either (.fact "departmentAdviser") outsideSpecialist)]⟩,
  ⟨99, "conduct", "Public servant", .duty, "Serve diligently and answer to the HKSAR Government", .yes, .no⟩,
  ⟨100, "retain", "Departmental public servant including police", .right, "Remain employed and retain seniority",
    .fact "servedInHongKongDepartmentBeforeEstablishment", .no⟩,
  ⟨100, "conditions", "Departmental public servant including police", .right,
    "Keep at least the prior pay, allowances, benefits and conditions",
    .both (.fact "servedInHongKongDepartmentBeforeEstablishment") (.fact "continuesInEmployment"), .no⟩,
  ⟨101, "foreign-service", "HKSAR Government", .power, "Employ a British or other foreign national in departmental service",
    foreignPublicService, listedPost⟩,
  ⟨101, "reserved-post", "Appointing authority", .prohibition, "Fill a listed post without the required citizenship and residence",
    .both listedPost (.neg hkCitizenStatus), .no⟩,
  ⟨101, "adviser", "HKSAR Government", .power, "Employ a British or other foreign national as a departmental adviser",
    .fact "foreignNational", .no⟩,
  ⟨101, "specialist", "HKSAR Government", .power, "Recruit a qualified professional or technician from outside Hong Kong",
    outsideSpecialist, .no⟩,
  ⟨101, "individual-capacity", "HKSAR Government", .duty, "Hire only in an individual capacity",
    .both (.fact "foreignNational") (.fact "engagedUnderArticle101"), .no⟩,
  ⟨101, "responsibility", "Foreign appointee", .duty, "Answer to the HKSAR Government",
    .both (.fact "foreignNational") (.fact "engagedUnderArticle101"), .no⟩,
  ⟨102, "benefits", "HKSAR Government", .duty,
    "Pay public servants or dependants all pension, gratuity, allowance and benefit entitlements on no worse terms",
    .both (.fact "publicService") retirementOrDeparture, .no⟩,
  ⟨103, "merit", "Public service authorities", .duty, "Use qualifications, experience and ability as selection criteria",
    .either (.fact "publicServiceAppointment") (.fact "publicServicePromotion"), .no⟩,
  ⟨103, "continuity", "HKSAR", .duty,
    "Retain prior recruitment, employment, assessment, discipline, training and management systems",
    .yes, .fact "privilegeForForeignNationals"⟩,
  ⟨103, "special-bodies", "HKSAR", .duty, "Retain special bodies for appointments, pay and service conditions",
    .yes, .fact "privilegeForForeignNationals"⟩,
  ⟨104, "uphold", "Specified office holder", .duty, "Swear according to law to uphold the Basic Law",
    .both oathOffice (.fact "assumingOffice"), .no⟩,
  ⟨104, "allegiance", "Specified office holder", .duty, "Swear according to law to bear allegiance to the HKSAR of the PRC",
    .both oathOffice (.fact "assumingOffice"), .no⟩,
  ⟨104, "i27-prerequisites", "Candidate or appointee", .duty,
    "Meet the requirements of upholding the Basic Law and allegiance to the HKSAR of the PRC",
    .both oathOffice (.either (.fact "standingForElection") (.fact "assumingOffice")), .no⟩,
  ⟨104, "i27-form", "Oath taker", .duty,
    "Read the prescribed oath accurately, completely, sincerely and solemnly before the authorised administrator",
    .both oathOffice (.fact "takingOath"), .no⟩,
  ⟨104, "i27-office", "Specified office holder", .prohibition, "Assume the corresponding office", oathBar, .no⟩,
  ⟨104, "i27-functions", "Specified office holder", .prohibition, "Exercise the office's functions or enjoy its entitlements",
    oathBar, .no⟩,
  ⟨104, "i27-refusal", "Oath taker", .status,
    "Refusal immediately disqualifies the person. A purported oath constituting deemed refusal is invalid",
    .both oathOffice oathRefusal, .no⟩,
  ⟨104, "i27-supervision", "Authorised oath administrator", .duty,
    "Ensure lawful administration and determine validity under the interpretation and Hong Kong law",
    .both oathOffice (.fact "takingOath"), .no⟩,
  ⟨104, "i27-retake", "Oath administrator", .prohibition, "Arrange a fresh oath after a determination of invalidity",
    .both oathOffice (.fact "oathDeterminedInvalid"), .no⟩,
  ⟨104, "i27-pledge", "Oath taker", .duty, "Sincerely believe in and observe the binding pledge to the PRC and its HKSAR",
    .both oathOffice (.fact "oathTaken"), .no⟩,
  ⟨104, "i27-liability", "Oath taker", .status, "Bears legal responsibility under the applicable law",
    .both oathOffice (.either (.fact "falseOath") (.fact "subsequentBreachOfOath")), .no⟩
]

section Checks

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

theorem temporaryInabilityAlone :
    let w : World := {facts := [("shortInability", true), ("administrationAvailable", true)]}
    run government 53 "administration" w = some .engaged ∧
    run government 52 "incapacity" w = some .unknown ∧
    run government 79 "incapacity" w = some .unknown := by decide +kernel

private def qualificationsWorld (age years : Nat) : World :=
  { facts := [("chineseCitizen", true), ("permanentResident", true), ("foreignRightOfAbode", false)]
    numbers := [("ageYears", age), ("ordinaryHKYears", years)] }

/-- All ages and residence durations with the other three qualifications fixed. -/
theorem chiefExecutiveQualifications (age years : Nat) :
    run government 44 "qualifications" (qualificationsWorld age years) = some .engaged ↔
      40 ≤ age ∧ 20 ≤ years := by
  change some (outcome (conj (some true) (conj (some (decide (40 ≤ age))) (conj (some (decide (20 ≤ years))) (some true))))
    (some false)) = some Outcome.engaged ↔ _
  by_cases ha : 40 ≤ age <;> by_cases hy : 20 ≤ years <;> simp [ha, hy, conj, outcome]

/-- Article 49 does not supply a budget refusal condition for the second route in Article 50. -/
theorem budgetWithoutSignatureDispute :
    let w : World :=
      { facts := [("legcoRefusesGovernmentBudget", true),
          ("noConsensusAfterConsultations", true), ("executiveCouncilConsulted", true)]
        numbers := [("dissolutionsThisTerm", 0)] }
    run government 50 "dissolve-budget" w = some .engaged ∧
    run government 50 "dissolve-signature" w = some .unknown ∧
    run government 50 "dissolve-budget" { w with numbers := [("dissolutionsThisTerm", 1)] } = some .outside := by
  decide

theorem excoEmergencyException :
    run government 56 "consult-policy"
      { facts := [("importantPolicyDecisionProposed", true), ("emergencyMeasure", true)] } = some .excluded := by
  decide

/-- With 45 present, 30 suffices for the censure threshold, but not for impeachment. -/
theorem councilDenominators :
    let w : World :=
      { facts := [("misbehaviour", true), ("mandatedCommitteeFindsSufficientEvidence", true)]
        numbers := [("allMembers", 90), ("membersPresent", 45), ("censureYes", 30), ("impeachmentYes", 30)] }
    run government 75 "quorum" w = some .engaged ∧
    run government 79 "censure" w = some .engaged ∧
    run government 73 "impeachment" w = some .outside := by
  decide

/-- A proven exception to the attendance rule and a missing explanation differ. -/
theorem absenceContext :
    let w : World :=
      { facts := [("presidentConsentedToAbsence", false)]
        numbers := [("consecutiveMonthsAbsentFromMeetings", 3)] }
    run government 79 "absence" w = some .unknown ∧
    run government 79 "absence" { w with facts := [("validReasonForAbsence", true)] } = some .excluded ∧
    run government 79 "absence" { w with facts := ("validReasonForAbsence", false) :: w.facts } = some .engaged := by
  decide

/-- Other CFA judges engage the endorsement requirement but are outside the two-chief status rule. -/
theorem courtOfFinalAppealDistinction :
    let w : World := { facts := [("cfaChiefJustice", false), ("highCourtChiefJudge", false),
      ("otherCfaJudge", true), ("appointingJudge", true)] }
    run government 90 "chief-status" w = some .outside ∧
    run government 90 "endorsement" w = some .engaged := by
  decide

theorem exceptional_candidate_is_counted :
    let w : World := { facts := [("permanentResident",true), ("chineseCitizen",false)] }
    run government 67 "exceptional"
      {w with numbers := [("nonChineseOrForeignAbode",0), ("allMembers",90)]} = some .outside ∧
    run government 67 "exceptional"
      {w with numbers := [("nonChineseOrForeignAbode",18), ("allMembers",90)]} = some .engaged ∧
    run government 67 "exceptional"
      {w with numbers := [("nonChineseOrForeignAbode",19), ("allMembers",90)]} = some .outside := by
  decide +kernel

theorem oathOffices :
    let w : World := { facts := [("otherJudiciaryMember", true), ("assumingOffice", true),
      ("deliberatelyChangedOathWords", true)] }
    run government 104 "uphold" w = some .engaged ∧
    run government 104 "i27-refusal" w = some .engaged ∧
    run government 104 "i27-retake" w = some .unknown := by
  decide

end Checks

end HKLaw.Charter
