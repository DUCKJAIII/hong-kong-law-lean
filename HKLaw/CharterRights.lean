import HKLaw.Charter

/-!
# Basic Law, Chapters I–III · 《基本法》第一至三章

Read one proposition for one subject, instrument and relevant time.
The text supplies the rule. The caller supplies the classifications and facts.
See docs/CHARTER-RIGHTS.md for the bilingual sources and the interpretation
instruments separately identified below. No rules here decide a person's case.
-/

namespace HKLaw.Charter

private def resident : Guard :=
  .either (.fact "permanentResident") (.fact "nonPermanentResident")

private def stateAsset : Guard :=
  .both (.fact "locatedInHongKong") (.either (.fact "land") (.fact "naturalResource"))

private def formerLaw : Guard :=
  .both (.fact "previouslyInForceInHongKong")
    (.any [.fact "commonLaw", .fact "equity", .fact "ordinance",
           .fact "subordinateLegislation", .fact "customaryLaw"])

private def displacedText : Guard :=
  .either (.fact "contravenesBasicLaw") (.fact "textChangedByHKLegislature")

private def article17Grounds : Guard :=
  .all [.fact "enactedByHKLegislature", .fact "basicLawCommitteeConsulted",
        .either (.fact "npcscFindsConflictOnCentralResponsibilities")
                (.fact "npcscFindsConflictOnCentralHKRelations")]

private def lawReturned : Guard :=
  .both (.fact "enactedByHKLegislature") (.fact "returnedByNPCSCUnderArticle17")

private def annexConsultations : Guard :=
  .both (.fact "basicLawCommitteeConsulted") (.fact "hkGovernmentConsulted")

private def annexSubject : Guard :=
  .any [.fact "defenceMatter", .fact "foreignAffairsMatter", .fact "otherMatterBeyondAutonomy"]

/-- Article 18(4) has alternative routes. The turmoil criteria qualify the
emergency route alone. A decision by the NPCSC is distinct from a CPG order. -/
private def orderPower : Guard :=
  .both (.fact "relevantNationalLaw")
    (.either (.fact "npcscDecidedToDeclareWar")
      (.all [.fact "npcscEmergencyDecisionForThisTurmoil", .fact "turmoilInHongKong",
             .either (.fact "endangersNationalUnity") (.fact "endangersNationalSecurity"),
             .fact "beyondHKGovernmentControl"]))

private def lawUnderOrder : Guard :=
  .both orderPower (.fact "cpgApplicationOrderInForceForLaw")

/-- Instrument 24 (2011), points 2 and 3, on the act of determination itself. -/
private def stateAct : Guard :=
  .either (.fact "actOfState") (.fact "cpgDeterminesStateImmunityPolicy")

private def regionalUnit : Guard :=
  .any [.fact "province", .fact "autonomousRegion", .fact "directlyAdministeredMunicipality"]

private def officeBody : Guard := .either (.fact "centralGovernmentDepartment") regionalUnit

private def entryFromElsewhere : Guard :=
  .both (.fact "seekingHKEntry") (.fact "fromOtherPartOfChina")

private def coveredEntry : Guard :=
  .both (.fact "seekingHKEntry")
    (.either (.fact "fromMainlandProvinceRegionOrMunicipality")
      (.all [.fact "mainlandBorn", .fact "chineseCitizen", .fact "childOfHKPermanentResident",
             .fact "fromOtherPartOfChina"]))

/-- Article 24(2). The tests are kept distinct even where classes overlap.
Years and age are in completed units. Category 3 uses Instrument 15 (1999). -/
private def classOne : Guard :=
  .both (.fact "chineseCitizen") (.fact "bornInHongKong")

private def classTwo : Guard :=
  .both (.fact "chineseCitizen") (.atLeast "ordinaryHKYears" 7)

private def classThree : Guard :=
  .all [.fact "chineseCitizen", .neg (.fact "bornInHongKong"),
        .either (.fact "parentInCategoryOneAtBirth") (.fact "parentInCategoryTwoAtBirth")]

private def classFour : Guard :=
  .all [.neg (.fact "chineseCitizen"), .fact "enteredWithValidTravelDocument",
        .atLeast "ordinaryHKYears" 7, .fact "madeHongKongPermanentHome"]

private def classFive : Guard :=
  .all [.fact "bornInHongKong", .atMost "ageYears" 20, .fact "parentInCategoryFour"]

private def firstFive : Guard := .any [classOne, classTwo, classThree, classFour, classFive]

private def priorAbode : Guard :=
  .both (.fact "hkAbodeBeforeEstablishment") (.neg (.fact "otherAbodeBeforeEstablishment"))

/-- For the union only, simplify A ∨ (B ∧ ¬A) before evaluating incomplete
facts. A known B suffices for the union without identifying the category. -/
private def permanentBasis : Guard := .either firstFive priorAbode

private def arbitraryOrUnlawful : Guard :=
  .either (.fact "arbitrary") (.fact "unlawful")

private def coveredPremises : Guard :=
  .both resident (.either (.fact "homeOfResident") (.fact "otherPremisesOfResident"))

private def inspectionException : Guard :=
  .all [.fact "communicationInspection", .fact "relevantAuthority", .fact "lawfulProcedure",
        .either (.fact "neededForPublicSecurity") (.fact "neededForCriminalInvestigation")]

private def treatyProvision : Guard :=
  .both (.fact "provisionAppliesToHongKong")
    (.any [.fact "iccpr", .fact "icescr", .fact "internationalLabourConvention"])

private def restriction : Guard :=
  .both resident (.fact "restrictionOfEnjoyedRightOrFreedom")

/-- Article 41 extends the relevant Chapter III rights, subject to law.
The inquiry concerns one identified right. It does not confer residence. -/
private def visitorScope : Guard :=
  .all [.fact "inHongKong", .neg resident, .fact "chapterThreeResidentRightOrFreedom",
        .fact "legalConditionsForExerciseMet"]

set_option maxRecDepth 8192 in
def rights : List Rule := [
  -- Chapter I · General principles
  ⟨1, "constitutional-status", "HKSAR", .status,
    "Form an inseparable part of the People's Republic of China", .yes, .no⟩,
  ⟨2, "autonomy", "HKSAR", .power,
    "Exercise a high degree of autonomy under the NPC's Basic Law authorization", .yes, .no⟩,
  ⟨2, "executive-power", "HKSAR", .power,
    "Exercise executive authority under the Basic Law", .yes, .no⟩,
  ⟨2, "legislative-power", "HKSAR", .power,
    "Exercise legislative authority under the Basic Law", .yes, .no⟩,
  ⟨2, "judicial-power", "HKSAR", .power,
    "Exercise independent judicial authority including final adjudication", .yes, .no⟩,
  ⟨3, "executive-composition", "HKSAR", .duty,
    "Constitute executive authorities from permanent residents under the relevant Basic Law provisions",
    .fact "constitutingExecutiveAuthorities", .no⟩,
  ⟨3, "legislative-composition", "HKSAR", .duty,
    "Constitute the legislature from permanent residents under the relevant Basic Law provisions",
    .fact "constitutingLegislature", .no⟩,
  ⟨4, "safeguard-persons", "HKSAR", .duty,
    "Safeguard rights and freedoms according to law",
    .either resident (.fact "inHongKong"), .no⟩,
  ⟨5, "socialist-system", "HKSAR", .prohibition,
    "Practise the socialist system or socialist policies in Hong Kong", .yes, .no⟩,
  ⟨5, "fifty-years", "HKSAR", .duty,
    "Keep the pre-existing capitalist system and way of life unchanged for fifty years",
    .atMost "completedYearsSinceEstablishment" 49, .no⟩,
  ⟨6, "private-ownership", "HKSAR", .duty,
    "Protect private property ownership according to law", .yes, .no⟩,
  ⟨7, "state-property", "State", .status,
    "Hold title to the land or natural resource", stateAsset, .no⟩,
  ⟨7, "management", "HKSAR Government", .duty,
    "Manage, use and develop the asset", stateAsset, .no⟩,
  ⟨7, "lease-or-grant", "HKSAR Government", .duty,
    "Administer leases or grants for use or development",
    .all [stateAsset, .either (.fact "lease") (.fact "grant"),
          .any [.fact "individualRecipient", .fact "legalPersonRecipient", .fact "organisationRecipient"],
          .either (.fact "forUse") (.fact "forDevelopment")], .no⟩,
  ⟨7, "asset-revenue", "HKSAR Government", .power,
    "Have exclusive disposal of proceeds from the asset",
    .both stateAsset (.fact "proceedsFromAsset"), .no⟩,
  ⟨8, "maintain-former-law", "HKSAR", .status,
    "Retain this part of the previously applicable law in its former form",
    formerLaw, displacedText⟩,
  ⟨8, "amended-text", "HKSAR", .principle,
    "Read the affected former rule subject to the local legislative amendment",
    .both formerLaw (.fact "textChangedByHKLegislature"), .no⟩,
  ⟨9, "official-english", "Executive, legislature and judiciary", .power,
    "Use English as an official language alongside Chinese",
    .any [.fact "executiveAuthority", .fact "legislature", .fact "judiciary"], .no⟩,
  ⟨10, "regional-symbols", "HKSAR", .power,
    "Use the regional flag and emblem in addition to national symbols", .yes, .no⟩,
  ⟨10, "flag-design", "Regional flag", .definition,
    "Red field with a bauhinia whose five stamens end in stars", .yes, .no⟩,
  ⟨10, "emblem-design", "Regional emblem", .definition,
    "Central five-star bauhinia encircled by the Chinese full regional name and HONG KONG", .yes, .no⟩,
  ⟨11, "constitutional-basis", "HKSAR", .principle,
    "Base regional systems and policies on the Basic Law pursuant to Article 31 of the PRC Constitution",
    .either (.fact "regionalSystem") (.fact "regionalPolicy"), .no⟩,
  ⟨11, "legislative-consistency", "HKSAR legislature", .prohibition,
    "Enact legislation inconsistent with the Basic Law",
    .fact "contravenesBasicLaw", .no⟩,

  -- Chapter II · Central authorities and the HKSAR
  ⟨12, "regional-position", "HKSAR", .status,
    "Local administrative region enjoying high autonomy directly under the CPG", .yes, .no⟩,
  ⟨13, "foreign-affairs", "Central People's Government", .duty,
    "Handle foreign affairs concerning Hong Kong", .fact "foreignAffairsConcerningHongKong", .no⟩,
  ⟨13, "ministry-office", "Ministry of Foreign Affairs", .duty,
    "Establish a Hong Kong office for foreign affairs", .yes, .no⟩,
  ⟨13, "external-affairs", "HKSAR", .power,
    "Conduct the relevant external affairs independently within Basic Law authorization",
    .fact "externalMatterWithinRegionalMandate", .no⟩,
  -- Instrument 24, point 1. The content of the policy is not stipulated here.
  ⟨13, "immunity-policy", "Central People's Government", .power,
    "Determine the state immunity rules or policies applicable in Hong Kong",
    .fact "stateImmunityPolicyQuestion", .no⟩,
  ⟨14, "defence", "Central People's Government", .duty,
    "Take responsibility for Hong Kong's defence", .yes, .no⟩,
  ⟨14, "public-order", "HKSAR Government", .duty,
    "Maintain public order in Hong Kong", .yes, .no⟩,
  ⟨14, "non-interference", "Garrison", .prohibition,
    "Interfere in Hong Kong's local affairs", .fact "localAffair", .no⟩,
  ⟨14, "request-assistance", "HKSAR Government", .power,
    "Ask the CPG for garrison assistance",
    .both (.fact "assistanceNecessary")
      (.either (.fact "maintainingPublicOrder") (.fact "disasterRelief")), .no⟩,
  ⟨14, "garrison-personnel", "Garrison member", .duty,
    "Observe Hong Kong law as well as national law", .fact "garrisonMember", .no⟩,
  ⟨14, "garrison-costs", "Central People's Government", .duty,
    "Bear garrison expenditure", .fact "garrisonExpenditure", .no⟩,
  ⟨15, "appoint-chief-executive", "Central People's Government", .duty,
    "Appoint the Chief Executive according to Chapter IV", .fact "chiefExecutiveAppointment", .no⟩,
  ⟨15, "appoint-principal-officials", "Central People's Government", .duty,
    "Appoint principal executive officials according to Chapter IV",
    .fact "principalOfficialAppointment", .no⟩,
  ⟨16, "executive-authority", "HKSAR", .power,
    "Exercise executive power", .yes, .no⟩,
  ⟨16, "regional-administration", "HKSAR", .duty,
    "Conduct regional administrative affairs independently under the Basic Law",
    .fact "regionalAdministrativeAffair", .no⟩,
  ⟨17, "legislative-authority", "HKSAR", .power,
    "Exercise legislative power", .yes, .no⟩,
  ⟨17, "report-enactment", "HKSAR", .duty,
    "Report the enacted law to the NPCSC for the record", .fact "enactedByHKLegislature", .no⟩,
  ⟨17, "record-and-commencement", "Local enactment", .principle,
    "Reporting for the record does not affect commencement", .fact "enactedByHKLegislature", .no⟩,
  ⟨17, "return-law", "NPCSC", .power,
    "Return the enactment following consultation and a finding on the specified central matters",
    article17Grounds, .no⟩,
  ⟨17, "no-amendment", "NPCSC", .prohibition,
    "Amend a local enactment in this return procedure",
    .both (.fact "enactedByHKLegislature") (.fact "article17ReturnProcedure"), .no⟩,
  ⟨17, "immediate-invalidation", "Returned law", .status,
    "Lose effect immediately upon return by the NPCSC", lawReturned, .no⟩,
  ⟨17, "prospective-invalidation", "Returned law", .principle,
    "Invalidation operates without retrospective effect",
    lawReturned, .fact "hkLawProvidesOtherwiseOnRetroactivity"⟩,
  ⟨18, "basic-law", "Basic Law", .status,
    "Form part of the law in force in Hong Kong", .yes, .no⟩,
  ⟨18, "former-law", "Previously applicable law", .status,
    "Include this former text through Article 8", formerLaw, displacedText⟩,
  ⟨18, "regional-legislation", "Local enactment", .status,
    "Include an operative enactment of the regional legislature",
    .both (.fact "enactedByHKLegislature") (.fact "commencementReached"),
    .any [lawReturned, .fact "repealOrExpiryEffective", .fact "otherwiseDisplaced"]⟩,
  ⟨18, "national-law-limit", "Hong Kong authorities", .prohibition,
    "Apply a national law outside the listed or exceptional order routes",
    .fact "nationalLaw", .either (.fact "listedInAnnexThree") lawUnderOrder⟩,
  ⟨18, "local-implementation", "HKSAR", .duty,
    "Implement the listed national law locally by promulgation or legislation",
    .fact "listedInAnnexThree", .no⟩,
  ⟨18, "ordinary-route", "Listed national law", .procedure,
    "Use an operative local promulgation or implementing enactment for this provision",
    .both (.fact "listedInAnnexThree")
      (.either (.fact "localPromulgationEffective") (.fact "localLegislationEffective")), .no⟩,
  ⟨18, "add-to-annex", "NPCSC", .power,
    "Add the national law to Annex III after both consultations",
    .all [.fact "nationalLaw", annexSubject, annexConsultations], .no⟩,
  ⟨18, "delete-from-annex", "NPCSC", .power,
    "Remove a listed law after both consultations",
    .both (.fact "listedInAnnexThree") annexConsultations, .no⟩,
  ⟨18, "annex-subject-limit", "NPCSC", .prohibition,
    "Include a law outside the permitted Annex III subject areas",
    .fact "proposedAnnexThreeListing", annexSubject⟩,
  ⟨18, "order-power", "Central People's Government", .power,
    "Order application of the relevant national law in Hong Kong", orderPower, .no⟩,
  ⟨18, "order-route", "Relevant national law", .procedure,
    "Apply the law under the CPG order within its scope", lawUnderOrder, .no⟩,
  ⟨19, "judicial-authority", "HKSAR", .power,
    "Exercise independent jurisdiction and final adjudication", .yes, .no⟩,
  ⟨19, "local-jurisdiction", "Hong Kong courts", .power,
    "Exercise jurisdiction over a case in the Region",
    .fact "caseInHongKong", .either (.fact "preExistingJurisdictionRestriction") stateAct⟩,
  ⟨19, "former-restrictions", "Hong Kong courts", .principle,
    "Retain prior limits on jurisdiction imposed by the legal system and principles",
    .fact "preExistingJurisdictionRestriction", .no⟩,
  ⟨19, "act-of-state", "Hong Kong courts", .prohibition,
    "Exercise jurisdiction over the act of state itself", stateAct, .no⟩,
  ⟨19, "obtain-certificate", "Hong Kong courts", .duty,
    "Obtain the Chief Executive's certificate on the factual question",
    .both (.fact "adjudicatingCase") (.fact "factualQuestionConcerningStateAct"), .no⟩,
  ⟨19, "prior-document", "Chief Executive", .duty,
    "Obtain a certifying document from the CPG before issuing the certificate",
    .fact "preparingArticle19Certificate", .no⟩,
  ⟨19, "binding-certificate", "Hong Kong courts", .duty,
    "Treat the Chief Executive's certificate as binding on the certified facts",
    .fact "article19CertificateIssuedOnFacts", .no⟩,
  -- Instrument 24, points 2–4. Adjudicating an immunity issue and reviewing
  -- the CPG's determination of the governing policy are different inquiries.
  ⟨19, "apply-immunity-policy", "Hong Kong courts", .duty,
    "Give effect to the CPG's applicable state immunity rules or policies",
    .either (.fact "foreignStateJurisdictionImmunityIssue")
      (.fact "foreignStateExecutionImmunityIssue"), .no⟩,
  ⟨19, "adapt-immunity-law", "Hong Kong courts", .duty,
    "Apply adopted former immunity law with necessary adaptations to conform to CPG policy",
    .both (.fact "adoptedFormerImmunityLaw") (.fact "adaptationNeededForCPGPolicy"), .no⟩,
  ⟨20, "additional-grant", "HKSAR", .power,
    "Enjoy the further power within the scope of the grant",
    .any [.fact "powerGrantedByNPC", .fact "powerGrantedByNPCSC", .fact "powerGrantedByCPG"], .no⟩,
  ⟨21, "state-participation", "Chinese citizen resident", .right,
    "Participate in the management of state affairs according to law",
    .both resident (.fact "chineseCitizen"), .no⟩,
  ⟨21, "local-selection", "Chinese citizen residents collectively", .procedure,
    "Elect Hong Kong deputies locally under the NPC's seat allocation and selection method",
    .both resident (.fact "chineseCitizen"), .no⟩,
  ⟨22, "non-interference", "CPG departments and specified regional units", .prohibition,
    "Interfere in affairs administered independently by Hong Kong under the Basic Law",
    .both (.either (.fact "cpgDepartment") regionalUnit)
      (.fact "withinHongKongSelfAdministration"), .no⟩,
  ⟨22, "office-approvals", "Central departments and specified regional units", .duty,
    "Obtain Hong Kong government consent and CPG approval to open an office",
    .both officeBody (.fact "needOfficeInHongKong"), .no⟩,
  ⟨22, "office-without-approvals", "Central departments and specified regional units", .prohibition,
    "Set up the office without both approvals",
    .both officeBody (.fact "needOfficeInHongKong"),
    .both (.fact "hkGovernmentConsents") (.fact "cpgApproves")⟩,
  ⟨22, "office-compliance", "Office and its personnel", .duty,
    "Observe Hong Kong law",
    .both officeBody (.either (.fact "officeInHongKong") (.fact "personnelOfThatOffice")), .no⟩,
  ⟨22, "entry-approval", "Person from another part of China", .duty,
    "Apply for entry approval", entryFromElsewhere, .no⟩,
  -- Instrument 15 (1999), point 1, covers children without treating
  -- permanent-resident parentage as a substitute for entry documents.
  ⟨22, "entry-procedure", "Covered applicant from the mainland", .procedure,
    "Apply to the competent department at the place of residence under relevant national rules",
    coveredEntry, .no⟩,
  ⟨22, "entry-documents", "Covered applicant from the mainland", .prohibition,
    "Enter without due approval procedures and the required valid official certificate",
    coveredEntry, .both (.fact "dueApprovalProcedureCompleted") (.fact "validEntryCertificate")⟩,
  ⟨22, "settlement-consultation", "Competent CPG authorities", .duty,
    "Consult the Hong Kong government before setting the number of entrants for settlement",
    .both (.fact "entryFromOtherPartsOfChina") (.fact "settlementIntake"), .no⟩,
  ⟨22, "settlement-number", "Competent CPG authorities", .power,
    "Determine the number of entrants for settlement after consultation",
    .all [.fact "entryFromOtherPartsOfChina", .fact "settlementIntake", .fact "hkGovernmentConsulted"],
    .no⟩,
  ⟨22, "beijing-office", "HKSAR", .power,
    "Establish a Hong Kong office in Beijing", .yes, .no⟩,
  ⟨23, "prohibited-acts", "HKSAR", .duty,
    "Legislate locally against treason, secession, sedition, subversion of the CPG and theft of state secrets",
    .yes, .no⟩,
  ⟨23, "foreign-political-activity", "HKSAR", .duty,
    "Legislate locally against political activity in Hong Kong by foreign political organisations or bodies",
    .yes, .no⟩,
  ⟨23, "foreign-political-ties", "HKSAR", .duty,
    "Legislate locally against ties formed by local political organisations or bodies with foreign counterparts",
    .yes, .no⟩,

  -- Chapter III · Residents, rights and duties
  ⟨24, "resident-classes", "Person", .definition,
    "Count as a Hong Kong resident through either permanent or non-permanent status",
    resident, .no⟩,
  ⟨24, "category-one", "Chinese citizen", .status,
    "Meet the permanent-resident birth-in-Hong-Kong category", classOne, .no⟩,
  ⟨24, "category-two", "Chinese citizen", .status,
    "Meet the continuous seven-year ordinary residence category", classTwo, .no⟩,
  ⟨24, "category-three", "Chinese citizen born outside Hong Kong", .status,
    "Meet the parentage category through a category one or two parent at the child's birth",
    classThree, .no⟩,
  ⟨24, "category-four", "Person without Chinese nationality", .status,
    "Meet the valid entry, continuous seven-year ordinary residence and permanent-home category",
    classFour, .no⟩,
  ⟨24, "category-five", "Hong Kong-born child", .status,
    "Meet the under-21 category through a category four parent", classFive, .no⟩,
  ⟨24, "category-six", "Person with pre-establishment abode only in Hong Kong", .status,
    "Meet the residual permanent-resident category", priorAbode, firstFive⟩,
  ⟨24, "right-of-abode", "Person in an Article 24(2) category", .right,
    "Have the right of abode in Hong Kong", permanentBasis, .no⟩,
  ⟨24, "permanent-card", "Person in an Article 24(2) category", .right,
    "Qualify under Hong Kong law for a permanent identity card recording that right of abode",
    permanentBasis, .no⟩,
  ⟨24, "non-permanent", "Person eligible for a Hong Kong identity card", .definition,
    "Fall within the non-permanent resident definition",
    .fact "eligibleForHKIdentityCardUnderLaw", .fact "hasHongKongRightOfAbode"⟩,
  -- Preservation clause in Instrument 15. It protects a grant to the relevant litigant.
  ⟨24, "preserved-judgment", "Litigant covered by the 1999 interpretation", .status,
    "Keep the right of abode granted by the Court of Final Appeal on 29 January 1999",
    .fact "abodeGrantedToLitigantBySpecifiedJanuary1999Judgment", .no⟩,
  ⟨25, "equality", "Hong Kong resident", .right,
    "Enjoy equality before the law", resident, .no⟩,
  ⟨26, "vote", "Permanent resident", .right,
    "Vote in accordance with law", .fact "permanentResident", .no⟩,
  ⟨26, "stand-for-election", "Permanent resident", .right,
    "Stand for election in accordance with law", .fact "permanentResident", .no⟩,
  ⟨27, "speech", "Hong Kong resident", .right,
    "Exercise freedom of speech", resident, .no⟩,
  ⟨27, "press", "Hong Kong resident", .right,
    "Exercise freedom of the press", resident, .no⟩,
  ⟨27, "publication", "Hong Kong resident", .right,
    "Publish freely", resident, .no⟩,
  ⟨27, "association", "Hong Kong resident", .right,
    "Associate freely", resident, .no⟩,
  ⟨27, "assembly", "Hong Kong resident", .right,
    "Assemble freely", resident, .no⟩,
  ⟨27, "procession", "Hong Kong resident", .right,
    "Exercise freedom of procession", resident, .no⟩,
  ⟨27, "demonstration", "Hong Kong resident", .right,
    "Exercise freedom of demonstration", resident, .no⟩,
  ⟨27, "form-union", "Hong Kong resident", .right,
    "Form a trade union", resident, .no⟩,
  ⟨27, "join-union", "Hong Kong resident", .right,
    "Join a trade union", resident, .no⟩,
  ⟨27, "strike", "Hong Kong resident", .right,
    "Exercise the right and freedom to strike", resident, .no⟩,
  ⟨28, "personal-liberty", "Hong Kong resident", .right,
    "Enjoy inviolability of personal liberty", resident, .no⟩,
  ⟨28, "arrest", "Person exercising restraint", .prohibition,
    "Arrest a resident arbitrarily or unlawfully", .both resident arbitraryOrUnlawful, .no⟩,
  ⟨28, "detention", "Person exercising restraint", .prohibition,
    "Detain a resident arbitrarily or unlawfully", .both resident arbitraryOrUnlawful, .no⟩,
  ⟨28, "imprisonment", "Person exercising restraint", .prohibition,
    "Imprison a resident arbitrarily or unlawfully", .both resident arbitraryOrUnlawful, .no⟩,
  ⟨28, "body-search", "Person conducting a search", .prohibition,
    "Search a resident's body arbitrarily or unlawfully", .both resident arbitraryOrUnlawful, .no⟩,
  ⟨28, "deprivation-or-restriction", "Person exercising restraint", .prohibition,
    "Deprive a resident of liberty or restrict it arbitrarily or unlawfully",
    .both resident arbitraryOrUnlawful, .no⟩,
  ⟨28, "torture", "Any person", .prohibition,
    "Subject a resident to torture", resident, .no⟩,
  ⟨28, "life", "Any person", .prohibition,
    "Deprive a resident of life arbitrarily or unlawfully", .both resident arbitraryOrUnlawful, .no⟩,
  ⟨29, "premises", "Hong Kong resident", .right,
    "Enjoy inviolability of the home and other premises", coveredPremises, .no⟩,
  ⟨29, "search", "Person conducting a search", .prohibition,
    "Search the protected premises arbitrarily or unlawfully",
    .both coveredPremises arbitraryOrUnlawful, .no⟩,
  ⟨29, "intrusion", "Any person", .prohibition,
    "Intrude into the protected premises arbitrarily or unlawfully",
    .both coveredPremises arbitraryOrUnlawful, .no⟩,
  ⟨30, "communications", "Hong Kong resident", .right,
    "Enjoy legal protection of both freedom and privacy of communications", resident, .no⟩,
  ⟨30, "interference", "Department or individual", .prohibition,
    "Infringe a resident's communications freedom or privacy",
    .both resident (.either (.fact "interferesWithFreedom") (.fact "interferesWithPrivacy")),
    inspectionException⟩,
  ⟨30, "inspection", "Relevant authority", .power,
    "Inspect the communication within the specified exception",
    .both resident inspectionException, .no⟩,
  ⟨31, "internal-movement", "Hong Kong resident", .right,
    "Move freely within Hong Kong", resident, .no⟩,
  ⟨31, "emigration", "Hong Kong resident", .right,
    "Emigrate to other countries or regions", resident, .no⟩,
  ⟨31, "travel", "Hong Kong resident", .right,
    "Travel freely", resident, .no⟩,
  ⟨31, "entry", "Hong Kong resident", .right,
    "Enter Hong Kong freely", resident, .no⟩,
  ⟨31, "departure", "Hong Kong resident", .right,
    "Leave Hong Kong freely", resident, .no⟩,
  ⟨31, "no-special-exit-approval", "Holder of valid travel documents", .right,
    "Leave Hong Kong without special authorization",
    .fact "holdsValidTravelDocuments", .fact "exitRestrainedByLaw"⟩,
  ⟨32, "conscience", "Hong Kong resident", .right,
    "Exercise freedom of conscience", resident, .no⟩,
  ⟨32, "religious-belief", "Hong Kong resident", .right,
    "Exercise freedom of religious belief", resident, .no⟩,
  ⟨32, "preaching", "Hong Kong resident", .right,
    "Preach in public", resident, .no⟩,
  ⟨32, "religious-activities", "Hong Kong resident", .right,
    "Conduct or participate in public religious activities", resident, .no⟩,
  ⟨33, "occupation", "Hong Kong resident", .right,
    "Choose an occupation freely", resident, .no⟩,
  ⟨34, "academic-research", "Hong Kong resident", .right,
    "Conduct academic research freely", resident, .no⟩,
  ⟨34, "creative-work", "Hong Kong resident", .right,
    "Create literary and artistic works freely", resident, .no⟩,
  ⟨34, "cultural-activity", "Hong Kong resident", .right,
    "Pursue other cultural activities freely", resident, .no⟩,
  ⟨35, "legal-advice", "Hong Kong resident", .right,
    "Obtain confidential legal advice", resident, .no⟩,
  ⟨35, "court-access", "Hong Kong resident", .right,
    "Have access to the courts", resident, .no⟩,
  ⟨35, "lawyer-choice", "Hong Kong resident", .right,
    "Choose lawyers for timely protection of lawful interests or for court representation",
    .both resident (.either (.fact "timelyProtectionOfLawfulInterests")
      (.fact "representationInCourt")), .no⟩,
  ⟨35, "judicial-remedies", "Hong Kong resident", .right,
    "Have access to judicial remedies", resident, .no⟩,
  ⟨35, "proceedings-against-executive", "Hong Kong resident", .right,
    "Bring court proceedings against acts of executive authorities or their personnel",
    .both resident (.either (.fact "executiveAuthorityAct") (.fact "executivePersonnelAct")), .no⟩,
  ⟨36, "welfare", "Hong Kong resident", .right,
    "Enjoy social welfare according to law", resident, .no⟩,
  ⟨36, "workforce-welfare", "Labour force", .right,
    "Have welfare benefits protected by law", .fact "memberOfLabourForce", .no⟩,
  ⟨36, "retirement", "Labour force", .right,
    "Have retirement security protected by law", .fact "memberOfLabourForce", .no⟩,
  ⟨37, "marriage", "Hong Kong resident", .right,
    "Enjoy legal protection of freedom of marriage", resident, .no⟩,
  ⟨37, "family", "Hong Kong resident", .right,
    "Enjoy legal protection of freedom to raise a family voluntarily", resident, .no⟩,
  ⟨38, "other-rights", "Hong Kong resident", .right,
    "Enjoy other rights and freedoms safeguarded by Hong Kong law",
    .both resident (.fact "otherRightOrFreedomSafeguardedByHKLaw"), .no⟩,
  ⟨39, "continuing-provisions", "Applicable international provision", .status,
    "Continue in force to the extent applicable in Hong Kong", treatyProvision, .no⟩,
  ⟨39, "local-implementation", "HKSAR", .duty,
    "Implement the applicable provision through Hong Kong law", treatyProvision, .no⟩,
  ⟨39, "legal-basis", "Restricting authority", .prohibition,
    "Restrict an enjoyed right or freedom without prescription by law",
    restriction, .fact "prescribedByLaw"⟩,
  ⟨39, "incompatible-restriction", "Restricting authority", .prohibition,
    "Impose a restriction contrary to Article 39's first paragraph",
    .both restriction (.fact "conflictsWithArticle39FirstParagraph"), .no⟩,
  ⟨40, "traditional-interests", "HKSAR", .duty,
    "Protect lawful traditional rights and interests of indigenous New Territories inhabitants",
    .all [.fact "indigenousNewTerritoriesInhabitant", .fact "traditionalRightOrInterest",
          .fact "lawfulRightOrInterest"], .no⟩,
  ⟨41, "non-resident-rights", "Person in Hong Kong who is not a resident", .right,
    "Enjoy the identified Chapter III resident right or freedom according to law", visitorScope, .no⟩,
  ⟨42, "obey-law", "Residents and other persons in Hong Kong", .duty,
    "Abide by the law in force in Hong Kong",
    .both (.either resident (.fact "inHongKong")) (.fact "lawInForceInHongKong"), .no⟩
]

/-! ### Conditional proofs and boundary witnesses · 條件證明及界線例子 -/

/-- The duration threshold concerns consecutive ordinary residence and says
nothing about a separate basis for status. -/
theorem ordinary_years_iff (w : World) (n : Nat)
    (citizen : unique? w.facts "chineseCitizen" = some true)
    (years : unique? w.numbers "ordinaryHKYears" = some n) :
    classTwo.eval w = some true ↔ 7 ≤ n := by
  simp [classTwo, Guard.eval, citizen, years]
  by_cases h : 7 ≤ n <;> simp [h, conj]

/-- Unknown duration alone cannot establish this branch. -/
theorem missing_ordinary_years (w : World)
    (citizen : unique? w.facts "chineseCitizen" = some true)
    (years : unique? w.numbers "ordinaryHKYears" = none) :
    classTwo.eval w = none := by
  simp [classTwo, Guard.eval, citizen, years, conj]

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

theorem article24_union_identity (a b : Bool) :
    (a || (b && !a)) = (a || b) := by cases a <;> cases b <;> rfl

theorem article24_union_without_residual_finding :
    let w : World := { facts := [("hkAbodeBeforeEstablishment", true),
                                  ("otherAbodeBeforeEstablishment", false)] }
    run rights 24 "category-six" w = some .unknown ∧
    run rights 24 "right-of-abode" w = some .engaged ∧
    run rights 24 "permanent-card" w = some .engaged := by decide +kernel

theorem former_text_and_return :
    let w : World := { facts := [("previouslyInForceInHongKong", true), ("equity", true),
      ("contravenesBasicLaw", false), ("textChangedByHKLegislature", true)] }
    let returned : World := { facts := [("enactedByHKLegislature", true),
      ("returnedByNPCSCUnderArticle17", true), ("commencementReached", true)] }
    run rights 8 "maintain-former-law" w = some .excluded ∧
    run rights 18 "former-law" w = some .excluded ∧
    run rights 8 "amended-text" w = some .engaged ∧
    run rights 17 "immediate-invalidation" returned = some .engaged ∧
    run rights 18 "regional-legislation" returned = some .excluded ∧
    run rights 17 "prospective-invalidation" returned = some .unknown := by decide +kernel

theorem article18_routes :
    let listed : World := { facts := [("listedInAnnexThree", true)] }
    let war : World := { facts := [("npcscDecidedToDeclareWar", true), ("relevantNationalLaw", true)] }
    let underControl : World := { facts := [("npcscDecidedToDeclareWar", false),
      ("relevantNationalLaw", true), ("npcscEmergencyDecisionForThisTurmoil", true),
      ("turmoilInHongKong", true), ("endangersNationalSecurity", true),
      ("beyondHKGovernmentControl", false)] }
    run rights 18 "local-implementation" listed = some .engaged ∧
    run rights 18 "ordinary-route" listed = some .unknown ∧
    run rights 18 "order-power" war = some .engaged ∧
    run rights 18 "order-route" war = some .unknown ∧
    run rights 18 "order-power" underControl = some .outside := by decide +kernel

theorem certificate_and_office :
    let w : World := { facts := [("adjudicatingCase", true),
      ("factualQuestionConcerningStateAct", true)] }
    let office : World := { facts := [("province", true), ("needOfficeInHongKong", true),
      ("hkGovernmentConsents", true), ("cpgApproves", false)] }
    run rights 19 "obtain-certificate" w = some .engaged ∧
    run rights 19 "binding-certificate" w = some .unknown ∧
    run rights 22 "office-without-approvals" office = some .engaged := by decide +kernel

theorem article24_branches :
    let birth : World := { facts := [("chineseCitizen", true), ("bornInHongKong", false),
      ("parentInCategoryTwoAtBirth", true)] }
    let child : World := { facts := [("bornInHongKong", true), ("parentInCategoryFour", true)] }
    let previous : World := { facts := [("hkAbodeBeforeEstablishment", true),
      ("otherAbodeBeforeEstablishment", false), ("chineseCitizen", true), ("bornInHongKong", true)] }
    run rights 24 "category-three" birth = some .engaged ∧
    run rights 24 "right-of-abode" birth = some .engaged ∧
    run rights 22 "entry-documents" birth = some .unknown ∧
    run rights 24 "category-five" {child with numbers := [("ageYears", 20)]} = some .engaged ∧
    run rights 24 "category-five" {child with numbers := [("ageYears", 21)]} = some .outside ∧
    run rights 24 "category-six" previous = some .excluded := by decide +kernel

theorem restricted_communications :
    let w : World := { facts := [("nonPermanentResident", true), ("interferesWithPrivacy", true),
      ("communicationInspection", true), ("relevantAuthority", true), ("lawfulProcedure", false),
      ("neededForPublicSecurity", true)] }
    run rights 30 "interference" w = some .engaged ∧
    run rights 30 "inspection" w = some .outside ∧
    run rights 28 "torture" w = some .engaged ∧
    run rights 28 "detention" w = some .unknown := by decide +kernel

theorem chapter_three_scope :
    let w : World := { facts := [("permanentResident", true), ("restrictionOfEnjoyedRightOrFreedom", true),
      ("prescribedByLaw", true), ("conflictsWithArticle39FirstParagraph", true)] }
    let visitor : World := { facts := [("inHongKong", true), ("permanentResident", false),
      ("nonPermanentResident", false), ("chapterThreeResidentRightOrFreedom", true),
      ("legalConditionsForExerciseMet", true), ("lawInForceInHongKong", true)] }
    run rights 39 "legal-basis" w = some .excluded ∧
    run rights 39 "incompatible-restriction" w = some .engaged ∧
    run rights 41 "non-resident-rights" visitor = some .engaged ∧
    run rights 26 "vote" visitor = some .outside ∧
    run rights 42 "obey-law" visitor = some .engaged := by decide +kernel

end HKLaw.Charter
