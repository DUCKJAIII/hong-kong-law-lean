import HKLaw.Charter

/-!
# Basic Law, Articles 105–160 · 基本法第五至九章

One World concerns one holding, proceeding, route, etc. Keep its participants
and dates fixed across the guards under comparison. Calendar numbers are
valid civil dates encoded YYYYMMDD, not durations. See docs/CHARTER-ECONOMY.md
for the two source texts, qualifications and limits of these readings.
-/

namespace HKLaw.Charter

private def propertyHolder : Guard := .either (.fact "individual") (.fact "legalPerson")

private def taking : Guard :=
  .all [propertyHolder, .fact "ownsAffectedProperty", .fact "lawfulDeprivation"]

/-- A decision to grant counts in Art. 120. It is not itself a grant in Art. 121. -/
private def continuingLease : Guard :=
  .all [.any [.fact "landLeaseGranted", .fact "landLeaseDecided", .fact "landLeaseRenewed"],
    .atMost "leaseEventDate" 19970630, .atLeast "leaseExpiryDate" 19970701]

/-- The absence of an original renewal right qualifies the renewal limb.
The Chinese punctuation and order are important to this reading. -/
private def lease121 : Guard :=
  .all [.either (.fact "landLeaseGranted")
          (.both (.fact "landLeaseRenewed") (.neg (.fact "originalRenewalRight"))),
    .atLeast "leaseEventDate" 19850527, .atMost "leaseEventDate" 19970630,
    .atLeast "leaseExpiryDate" 19970701, .atMost "leaseExpiryDate" 20470630,
    .atLeast "assessmentDate" 19970701, .fact "leaseStillInForceAtAssessment"]

private def oldRent : Guard :=
  .all [.any [.fact "oldScheduleLot", .fact "villageLot", .fact "smallHouse",
              .fact "similarRuralHolding"],
    .either (.fact "lesseeHeldOn19840630")
      (.both (.fact "smallHouse") (.atLeast "smallHouseGrantToLesseeDate" 19840701)),
    .fact "lesseeDescendsThroughMaleLine", .fact "ancestorResidentIn1898",
    .fact "ancestorVillageEstablishedInHK", .fact "qualifyingHoldingUninterrupted",
    .either (.fact "heldBySameLessee") (.fact "heldByLawfulMaleLineSuccessor")]

private def hkAirline : Guard :=
  .both (.fact "airlineIncorporatedInHK") (.fact "airlinePrincipalBusinessInHK")

private def centralRoutes : Guard :=
  .either (.both (.fact "otherPRCToOrFromExternal") (.fact "stopsInHK"))
          (.both (.fact "hkToOrFromExternal") (.fact "stopsInOtherPRC"))

private def art133Instrument : Guard :=
  .either (.fact "art133AirAgreement") (.fact "art133ProvisionalArrangement")

private def mainlandService : Guard :=
  .any [.fact "serviceToMainland", .fact "serviceFromMainland", .fact "serviceViaMainland"]

private def communityProvider : Guard :=
  .either (.fact "communityOrganisation") (.fact "individual")

private def civicBody : Guard :=
  .either (.fact "hkNGOInRelevantField") (.fact "hkReligiousOrganisation")

private def internationalForum : Guard :=
  .either (.fact "internationalOrganisation") (.fact "internationalConference")

private def stateForum : Guard :=
  .all [internationalForum, .fact "participationLimitedToStates", .fact "appropriateField",
        .fact "affectsHK"]

private def alternativeCapacity : Guard :=
  .both (.fact "cpgPermitsCapacity") (.fact "forumPermitsCapacity")

private def passportClass : Guard :=
  .both (.fact "chineseCitizen") (.fact "holdsPermanentHKIdentityCard")

private def existingMission : Guard :=
  .either (.fact "existingForeignConsulateInHK") (.fact "existingForeignOfficialMissionInHK")

/-- These are findings about one provision and case. The timing of the request
is represented separately from the classification of the provision. -/
private def referralIssue : Guard :=
  .all [.fact "adjudicatingCase", .fact "interpretationNeeded",
        .either (.fact "cpgResponsibility") (.fact "centralHKRelations"),
        .fact "interpretationAffectsJudgment"]

/- Ng Siu Tung v Director of Immigration, FACV 1–3/2001, paras 27–30, 36–38.
Protect the order as between those bound by it, not the reasons as precedent. -/
private def protectedPriorOrder : Guard :=
  .all [.fact "judgmentPredatesInterpretation", .fact "formalOrderDeterminingRights",
        .either (.fact "orderUnappealable") (.fact "finalWithNoAppealTaken"),
        .either (.fact "partyToThatJudgment") (.fact "representedUnderCourtOrder")]

private def amendmentConsents : Guard :=
  .all [.share "hkDeputiesYes" "hkDeputies" 2 3, .share "legCoYes" "allMembers" 2 3,
        .fact "chiefExecutiveConsents"]

private def preExistingInterest : Guard :=
  .both (.fact "validUnderFormerHKLaw")
    (.any [.fact "document", .fact "certificate", .fact "contract", .fact "right",
           .fact "obligation"])

set_option maxRecDepth 4096 in
def economy : List Rule := [
  -- Chapter V, section 1 · public finance and commerce
  ⟨105, "property-rights", "HKSAR", .duty,
    "Protect acquisition, use, disposal and inheritance of property under law", propertyHolder, .no⟩,
  ⟨105, "owner-compensation", "Property owner", .right,
    "Receive compensation for the taking", taking, .no⟩,
  ⟨105, "value-at-taking", "Compensation authority", .duty,
    "Match the actual value when the deprivation occurs", taking, .no⟩,
  ⟨105, "convertibility", "Compensation authority", .duty,
    "Make compensation freely convertible", taking, .no⟩,
  ⟨105, "timeliness", "Compensation authority", .duty,
    "Pay without unjustified delay", taking, .no⟩,
  ⟨105, "enterprise-title", "HKSAR", .duty,
    "Provide legal protection for enterprise ownership", .fact "enterpriseOwnership", .no⟩,
  ⟨105, "outside-investment", "HKSAR", .duty,
    "Give legal protection to investment from outside Hong Kong", .fact "externalInvestment", .no⟩,
  ⟨106, "independent-finances", "HKSAR", .status,
    "Keep separate finances", .yes, .no⟩,
  ⟨106, "local-revenue", "HKSAR", .duty,
    "Reserve regional revenue for Hong Kong's own needs", .yes, .no⟩,
  ⟨106, "no-remittance", "HKSAR", .prohibition,
    "Hand regional revenue to the Central People's Government", .yes, .no⟩,
  ⟨106, "central-tax", "Central People's Government", .prohibition,
    "Impose taxes in Hong Kong", .yes, .no⟩,
  ⟨107, "spending-limit", "HKSAR", .principle,
    "Budget expenditure within available revenue", .fact "preparingBudget", .no⟩,
  ⟨107, "balance", "HKSAR", .objective,
    "Seek fiscal balance and avoid a deficit", .fact "preparingBudget", .no⟩,
  ⟨107, "growth", "HKSAR", .objective,
    "Align the budget with GDP growth", .fact "preparingBudget", .no⟩,
  ⟨108, "local-tax-system", "HKSAR", .duty,
    "Operate an independent system of taxation", .yes, .no⟩,
  ⟨108, "tax-legislation", "HKSAR", .duty,
    "Set taxes, rates, reliefs and other tax matters by local legislation", .yes, .no⟩,
  ⟨108, "low-tax-reference", "HKSAR", .principle,
    "Take the previous low-tax policy as a point of reference", .fact "makingTaxLaw", .no⟩,
  ⟨109, "financial-centre", "HKSAR Government", .duty,
    "Provide legal and economic conditions to sustain Hong Kong's international financial role", .yes, .no⟩,
  ⟨110, "statutory-framework", "HKSAR", .duty,
    "Define the monetary and financial systems by law", .yes, .no⟩,
  ⟨110, "financial-policy", "HKSAR Government", .duty,
    "Set monetary and financial policy locally", .yes, .no⟩,
  ⟨110, "market-freedom", "HKSAR Government", .duty,
    "Protect the operating freedom of financial businesses and markets", .yes, .no⟩,
  ⟨110, "oversight", "HKSAR Government", .duty,
    "Regulate and supervise financial businesses and markets under law", .yes, .no⟩,
  ⟨111, "legal-tender", "Hong Kong dollar", .status,
    "Continue in circulation as local legal tender", .yes, .no⟩,
  ⟨111, "issuing-authority", "HKSAR Government", .power,
    "Hold authority over local currency issuance", .yes, .no⟩,
  ⟨111, "full-reserve", "Currency issuer", .duty,
    "Back the issue with a 100 percent reserve", .fact "hkCurrencyIssue", .no⟩,
  ⟨111, "issue-framework", "HKSAR", .duty,
    "Prescribe both issuance and reserve arrangements by law", .yes, .no⟩,
  ⟨111, "bank-authorisation", "HKSAR Government", .power,
    "Authorise a bank to start or continue statutory currency issuance",
    .all [.fact "designatedBank", .fact "statutoryIssueAuthority",
          .fact "governmentSatisfiedIssueSound", .fact "governmentSatisfiedStabilityAimMet"], .no⟩,
  ⟨112, "exchange-controls", "HKSAR", .prohibition,
    "Apply foreign exchange controls", .yes, .no⟩,
  ⟨112, "convertibility", "Hong Kong dollar", .status,
    "Remain freely convertible", .yes, .no⟩,
  ⟨112, "open-markets", "HKSAR", .duty,
    "Keep markets open including currency, gold, securities and futures", .yes, .no⟩,
  ⟨112, "capital-flows", "HKSAR Government", .duty,
    "Protect domestic and cross-border movement of capital in both directions", .yes, .no⟩,
  ⟨113, "exchange-fund", "HKSAR Government", .duty,
    "Manage and control the Exchange Fund", .yes, .no⟩,
  ⟨113, "primary-purpose", "HKSAR Government", .objective,
    "Give priority to regulating the Hong Kong dollar exchange rate", .fact "usingExchangeFund", .no⟩,
  ⟨114, "free-port", "HKSAR", .duty,
    "Preserve free port status", .yes, .no⟩,
  ⟨114, "tariff", "HKSAR", .prohibition,
    "Charge a tariff", .yes, .fact "lawProvidesOtherwiseForTariff"⟩,
  ⟨115, "free-trade", "HKSAR", .duty,
    "Pursue free trade", .yes, .no⟩,
  ⟨115, "free-movement", "HKSAR", .duty,
    "Protect movement of goods, intangible property and capital", .yes, .no⟩,
  ⟨116, "customs-territory", "HKSAR", .status,
    "Constitute a distinct customs territory", .yes, .no⟩,
  ⟨116, "trade-participation", "HKSAR", .power,
    "Participate as Hong Kong, China in relevant bodies or trade agreements including preferences",
    .either (.fact "relevantInternationalTradeBody") (.fact "internationalTradeAgreement"), .no⟩,
  ⟨116, "exclusive-benefits", "HKSAR", .right,
    "Enjoy the quota, preference or similar arrangement exclusively",
    .both (.any [.fact "exportQuota", .fact "tariffPreference", .fact "similarTradeArrangement"])
      (.either (.fact "securedByHKSAR")
        (.both (.fact "securedByHongKongPreviously") (.fact "stillValid"))), .no⟩,
  ⟨117, "origin-certificate", "HKSAR", .power,
    "Issue its own product origin certificate", .fact "meetsPrevailingOriginRules", .no⟩,
  ⟨118, "investment-and-innovation", "HKSAR Government", .duty,
    "Create legal and economic conditions for investment, technological advances and new industries",
    .yes, .no⟩,
  ⟨119, "sector-policy", "HKSAR Government", .duty,
    "Set policies to promote and coordinate development across industries", .yes, .no⟩,
  ⟨119, "environment", "HKSAR Government", .duty,
    "Consider environmental protection", .fact "formulatingSectorPolicy", .no⟩,

  -- Chapter V, section 2 · land
  ⟨120, "lease", "HKSAR", .duty,
    "Continue to recognise and protect the land lease under local law", continuingLease, .no⟩,
  ⟨120, "lease-rights", "HKSAR", .duty,
    "Preserve recognition and protection of every right relating to the lease under local law",
    .both continuingLease (.fact "rightRelatesToLease"), .no⟩,
  ⟨121, "no-premium", "Lessee", .right,
    "Owe no further premium from 1 July 1997", lease121, .no⟩,
  ⟨121, "annual-rent", "HKSAR", .duty,
    "Apply the Article 121 three percent baseline using the 1 July 1997 rateable value, subject to Article 122",
    lease121, .no⟩,
  ⟨121, "revaluation", "HKSAR", .duty,
    "Adjust the rent in line with subsequent rateable value changes",
    .both lease121 (.fact "rateableValueChangedSinceBaseDate"), .no⟩,
  ⟨122, "preserved-rent", "Rural lessee", .right,
    "Keep the old rent while the specified holding and succession conditions continue", oldRent, .no⟩,
  ⟨123, "expiry", "HKSAR", .procedure,
    "Handle expiry under locally determined laws and policies",
    .both (.atLeast "leaseExpiryDate" 19970701) (.neg (.fact "renewalRightAtExpiry")), .no⟩,

  -- Chapter V, sections 3 and 4 · shipping and civil aviation
  ⟨124, "shipping-system", "HKSAR", .duty,
    "Retain prior shipping management and regulation, including seafarers' conditions", .yes, .no⟩,
  ⟨124, "shipping-functions", "HKSAR Government", .duty,
    "Define its own specific shipping functions and responsibilities", .yes, .no⟩,
  ⟨125, "shipping-mandate", "Central People's Government", .duty,
    "Authorise continuation of registration and related certification by the HKSAR", .yes, .no⟩,
  ⟨125, "shipping-register", "HKSAR", .power,
    "Continue vessel registration under local legislation", .fact "cpgShippingAuthorisation", .no⟩,
  ⟨125, "shipping-certificates", "HKSAR", .power,
    "Issue related certificates as Hong Kong, China under local legislation",
    .both (.fact "cpgShippingAuthorisation") (.fact "certificateRelatesToRegistration"), .no⟩,
  ⟨126, "ordinary-port-access", "Ship", .right,
    "Access Hong Kong ports subject to regional law", .fact "localPortRequirementsMet",
    .fact "foreignWarship"⟩,
  ⟨126, "special-port-permission", "Foreign warship", .procedure,
    "Obtain special central permission before access", .fact "foreignWarship", .no⟩,
  ⟨127, "private-operations", "Private operator", .right,
    "Continue operating freely in Hong Kong",
    .all [.fact "privateOperatorInHK",
          .any [.fact "shippingBusiness", .fact "shippingRelatedBusiness",
                .fact "containerTerminal"]], .no⟩,
  ⟨128, "aviation-hub", "HKSAR Government", .duty,
    "Supply conditions and take steps to retain Hong Kong's international and regional aviation role",
    .yes, .no⟩,
  ⟨129, "civil-aviation-system", "HKSAR", .duty,
    "Retain the former civil aviation management system", .yes, .no⟩,
  ⟨129, "aircraft-register", "HKSAR", .duty,
    "Keep a local register observing central requirements on nationality and registration marks",
    .yes, .no⟩,
  ⟨129, "state-aircraft", "Foreign state aircraft", .procedure,
    "Obtain special central permission for entry", .fact "foreignStateAircraft", .no⟩,
  ⟨130, "routine-management", "HKSAR", .duty,
    "Manage civil aviation's routine operational and technical affairs locally", .yes, .no⟩,
  ⟨130, "airports", "HKSAR", .duty,
    "Manage airports", .yes, .no⟩,
  ⟨130, "traffic-services", "HKSAR", .duty,
    "Supply air traffic services", .fact "withinHKFlightInformationRegion", .no⟩,
  ⟨130, "navigation", "HKSAR", .duty,
    "Perform other regional navigation duties assigned to Hong Kong",
    .fact "allocatedByICAORegionalNavigationProcedures", .no⟩,
  ⟨131, "consult-region", "Central People's Government", .procedure,
    "Consult the HKSAR Government on arrangements for these services",
    .fact "serviceBetweenHKAndOtherPRC", .no⟩,
  ⟨131, "domestic-services", "Central People's Government", .duty,
    "Arrange services in consultation with the HKSAR Government",
    .both (.fact "serviceBetweenHKAndOtherPRC") (.either hkAirline (.fact "otherPRCAirline")), .no⟩,
  ⟨132, "central-agreement", "Central People's Government", .duty,
    "Conclude the air agreement covering the specified cross-border route with an intermediate stop",
    centralRoutes, .no⟩,
  ⟨132, "regional-interest", "Central People's Government", .duty,
    "Allow for Hong Kong's special circumstances and economic interests when concluding the agreement",
    centralRoutes, .no⟩,
  ⟨132, "consult-region", "Central People's Government", .procedure,
    "Consult the HKSAR Government when concluding the agreement", centralRoutes, .no⟩,
  ⟨132, "delegation", "HKSAR Government representatives", .power,
    "Join consultations on those services as PRC government delegates",
    .all [centralRoutes, .fact "cpgConsultingForeignGovernment",
          .fact "memberOfPRCGovernmentDelegation"], .no⟩,
  ⟨133, "renew-or-amend", "HKSAR Government", .power,
    "Renew or amend the prior instrument",
    .both (.fact "specificCPGAuthorityForRevision")
      (.either (.fact "previousAirAgreementInForce") (.fact "previousAirArrangementInForce")), .no⟩,
  ⟨133, "new-agreement", "HKSAR Government", .power,
    "Negotiate and conclude a new agreement for routes for that airline plus overflight and technical stops",
    .both (.fact "specificCPGAuthorityForNewAgreement") hkAirline, .no⟩,
  ⟨133, "provisional-arrangement", "HKSAR Government", .power,
    "Negotiate and conclude an interim arrangement with the foreign counterpart",
    .both (.fact "specificCPGAuthorityForInterimTerms") (.fact "foreignStateOrRegion"),
    .fact "airAgreementAlreadyConcluded"⟩,
  ⟨133, "scheduled-services", "Scheduled air service", .status,
    "Fall under the agreements or interim arrangements of Article 133",
    .both (.fact "scheduledService") (.fact "serviceToFromOrViaHK"), mainlandService⟩,
  ⟨134, "implementation", "Central People's Government", .duty,
    "Empower the HKSAR Government to negotiate and conclude implementing arrangements with other authorities",
    art133Instrument, .no⟩,
  ⟨134, "licensing", "Central People's Government", .duty,
    "Empower the HKSAR Government to license the airline", hkAirline, .no⟩,
  ⟨134, "designation", "Central People's Government", .duty,
    "Empower the HKSAR Government to designate the airline under the Article 133 instrument",
    .both hkAirline art133Instrument, .no⟩,
  ⟨134, "foreign-permit", "Central People's Government", .duty,
    "Empower the HKSAR Government to issue a foreign airline service permit",
    .fact "foreignAirline", mainlandService⟩,
  ⟨135, "existing-airline", "Airline", .right,
    "Continue operating in Hong Kong",
    .both (.fact "incorporatedInHKBeforeEstablishment")
          (.fact "principalBusinessInHKBeforeEstablishment"), .no⟩,
  ⟨135, "existing-business", "Civil aviation business", .right,
    "Continue its business",
    .both (.fact "civilAviationRelatedBusiness") (.fact "operatedInHKBeforeEstablishment"), .no⟩,

  -- Chapter VI · education, health, culture, religion, professions and social affairs
  ⟨136, "education-policy", "HKSAR Government", .duty,
    "Develop education policy locally from the previous system, including governance, language and funding",
    .yes, .no⟩,
  ⟨136, "academic-policy", "HKSAR Government", .duty,
    "Cover examinations, academic awards and recognition of qualifications in education policy",
    .yes, .no⟩,
  ⟨136, "education-provider", "Community body or individual", .right,
    "Run educational undertakings in Hong Kong subject to law",
    .both communityProvider (.fact "educationLawRequirementsMet"), .no⟩,
  ⟨137, "institutional-freedom", "Educational institution", .right,
    "Retain autonomy and exercise academic freedom", .fact "educationalInstitution", .no⟩,
  ⟨137, "external-resources", "Educational institution", .right,
    "Continue recruiting staff and choosing teaching materials from outside Hong Kong",
    .fact "educationalInstitution", .no⟩,
  ⟨137, "religious-education", "School", .right,
    "Continue religious instruction, including courses on religion",
    .fact "schoolRunByReligiousOrganisation", .no⟩,
  ⟨137, "student-choice", "Student", .right,
    "Choose an educational institution", .fact "student", .no⟩,
  ⟨137, "study-away", "Student", .right,
    "Choose to study outside Hong Kong", .fact "student", .no⟩,
  ⟨138, "medical-policy", "HKSAR Government", .duty,
    "Set local policy to develop Chinese and Western medicine and improve health services", .yes, .no⟩,
  ⟨138, "health-provider", "Community body or individual", .right,
    "Provide medical and health services under local law",
    .both communityProvider (.fact "healthLawRequirementsMet"), .no⟩,
  ⟨139, "science-policy", "HKSAR Government", .duty,
    "Determine science and technology policy locally", .yes, .no⟩,
  ⟨139, "innovation-protection", "HKSAR Government", .duty,
    "Give legal protection to research results, patents, inventions and discoveries", .yes, .no⟩,
  ⟨139, "standards", "HKSAR Government", .duty,
    "Decide which scientific and technical standards and specifications apply locally", .yes, .no⟩,
  ⟨140, "culture-policy", "HKSAR Government", .duty,
    "Set cultural policy locally", .yes, .no⟩,
  ⟨140, "creative-rights", "HKSAR Government", .duty,
    "Protect the author's output and lawful interests by law",
    .either (.fact "literaryCreation") (.fact "artisticCreation"), .no⟩,
  ⟨141, "belief", "HKSAR Government", .prohibition,
    "Restrict freedom of religious belief", .yes, .no⟩,
  ⟨141, "internal-affairs", "HKSAR Government", .prohibition,
    "Interfere in the internal affairs of religious bodies", .yes, .no⟩,
  ⟨141, "religious-activities", "HKSAR Government", .prohibition,
    "Restrict the religious activity", .fact "religiousActivity", .fact "activityContravenesHKLaw"⟩,
  ⟨141, "property", "Religious organisation", .right,
    "Acquire, use, dispose of and inherit property in accordance with law",
    .both (.fact "hkReligiousOrganisation") (.fact "propertyLawRequirementsMet"), .no⟩,
  ⟨141, "funding", "Religious organisation", .right,
    "Receive financial assistance under law",
    .both (.fact "hkReligiousOrganisation") (.fact "fundingLawRequirementsMet"), .no⟩,
  ⟨141, "existing-property", "Religious organisation", .right,
    "Keep protection of prior property interests",
    .both (.fact "hkReligiousOrganisation") (.fact "previousPropertyInterest"), .no⟩,
  ⟨141, "social-services", "Religious organisation", .right,
    "Continue seminaries, other schools, hospitals, welfare institutions and other social services",
    .both (.fact "hkReligiousOrganisation") (.fact "consistentWithPreviousPractice"), .no⟩,
  ⟨141, "religious-relations", "Hong Kong religious body or believer", .right,
    "Maintain and develop ties with religious bodies and believers elsewhere",
    .either (.fact "hkReligiousOrganisation") (.fact "believerInHK"), .no⟩,
  ⟨142, "practice-assessment", "HKSAR Government", .duty,
    "Set local qualification assessment rules while retaining the earlier professional systems", .yes, .no⟩,
  ⟨142, "retain-qualification", "Qualification holder", .right,
    "Retain an earlier professional or practice qualification under applicable rules and codes",
    .all [.either (.fact "professionalQualification") (.fact "practiceQualification"),
          .fact "obtainedBeforeEstablishment", .fact "relevantRegulationsMet",
          .fact "professionalCodeMet"], .no⟩,
  ⟨142, "existing-recognition", "HKSAR Government", .duty,
    "Continue recognition of the profession or professional body",
    .both (.fact "recognisedBeforeEstablishment")
          (.either (.fact "profession") (.fact "professionalBody")), .no⟩,
  ⟨142, "confer-qualifications", "Professional body", .power,
    "Assess and award professional qualifications independently",
    .both (.fact "professionalBody") (.fact "recognisedBeforeEstablishment"), .no⟩,
  ⟨142, "new-recognition", "HKSAR Government", .power,
    "Recognise a new profession or professional body",
    .all [.either (.fact "newProfession") (.fact "newProfessionalBody"),
          .fact "socialDevelopmentRequiresRecognition", .fact "partiesConsulted"], .no⟩,
  ⟨143, "sports-policy", "HKSAR Government", .duty,
    "Determine sports policy locally", .yes, .no⟩,
  ⟨143, "sports-bodies", "Non-governmental sports body", .right,
    "Continue and develop subject to law",
    .both (.fact "nonGovernmentSportsBody") (.fact "sportsLawRequirementsMet"), .no⟩,
  ⟨144, "subventions", "HKSAR Government", .duty,
    "Retain the prior NGO subsidy policy in fields including education, health, culture, recreation and welfare",
    .yes, .no⟩,
  ⟨144, "employment", "Staff member", .right,
    "Continue employment under the former system",
    .both (.fact "previousStaffOfHKSubventedBody") (.fact "formerEmploymentSystemRequirementsMet"), .no⟩,
  ⟨145, "social-welfare", "HKSAR Government", .duty,
    "Develop welfare policy locally from the earlier system, considering economic conditions and social needs",
    .yes, .no⟩,
  ⟨146, "service-design", "Voluntary organisation", .right,
    "Decide how to provide social services",
    .both (.fact "voluntaryOrganisation") (.fact "providesSocialServicesInHK"),
    .fact "serviceContravenesLaw"⟩,
  ⟨147, "labour-laws", "HKSAR", .duty,
    "Make labour laws independently", .yes, .no⟩,
  ⟨147, "labour-policy", "HKSAR", .duty,
    "Determine labour policy locally", .yes, .no⟩,
  ⟨148, "independence", "Hong Kong and mainland counterparts", .principle,
    "Keep relations free of subordination and interference",
    .both civicBody (.fact "mainlandCounterpart"), .no⟩,
  ⟨148, "respect", "Hong Kong and mainland counterparts", .principle,
    "Base relations on mutual respect", .both civicBody (.fact "mainlandCounterpart"), .no⟩,
  ⟨149, "external-ties", "Hong Kong civic or religious body", .right,
    "Maintain and develop ties with external counterparts and relevant international bodies",
    .both civicBody (.either (.fact "foreignCounterpart") (.fact "relevantInternationalOrganisation")), .no⟩,
  ⟨149, "regional-name", "Hong Kong civic or religious body", .power,
    "Use Hong Kong, China in the activity as needed",
    .all [civicBody, .fact "relevantExternalActivity", .fact "regionalNameNeeded"], .no⟩,

  -- Chapter VII · external affairs
  ⟨150, "diplomatic-negotiations", "HKSAR Government representatives", .power,
    "Join the central government's diplomatic negotiations as PRC government delegates",
    .all [.fact "cpgDiplomaticNegotiation", .fact "directlyAffectsHK",
          .fact "memberOfPRCGovernmentDelegation"], .no⟩,
  ⟨151, "external-relations", "HKSAR", .power,
    "Conduct external relations independently as Hong Kong, China",
    .both (.fact "appropriateField")
      (.either (.fact "foreignStateOrRegion") (.fact "relevantInternationalOrganisation")), .no⟩,
  ⟨151, "external-agreements", "HKSAR", .power,
    "Independently conclude and implement agreements as Hong Kong, China",
    .both (.fact "appropriateField")
      (.either (.fact "foreignStateOrRegion") (.fact "relevantInternationalOrganisation")), .no⟩,
  ⟨152, "state-delegation", "HKSAR Government representatives", .power,
    "Participate through the PRC delegation",
    .both stateForum (.fact "memberOfPRCDelegation"), .no⟩,
  ⟨152, "other-capacity", "HKSAR Government representatives", .power,
    "Attend in the alternative capacity permitted by both authorities",
    .both stateForum alternativeCapacity, .no⟩,
  ⟨152, "express-views", "HKSAR Government representatives", .power,
    "Speak as Hong Kong, China",
    .both stateForum (.either (.fact "memberOfPRCDelegation") alternativeCapacity), .no⟩,
  ⟨152, "open-participation", "HKSAR", .power,
    "Participate as Hong Kong, China in the organisation or conference",
    .both internationalForum (.neg (.fact "participationLimitedToStates")), .no⟩,
  ⟨152, "retain-status", "Central People's Government", .duty,
    "Take necessary steps to secure continued Hong Kong status in an appropriate capacity",
    .all [.fact "internationalOrganisation", .fact "hkAlreadyParticipates", .fact "prcMember"], .no⟩,
  ⟨152, "facilitate-participation", "Central People's Government", .duty,
    "Facilitate continued Hong Kong participation in an appropriate capacity",
    .all [.fact "internationalOrganisation", .fact "hkAlreadyParticipates",
          .neg (.fact "prcMember"), .fact "facilitationNecessary"], .no⟩,
  ⟨153, "seek-views", "Central People's Government", .procedure,
    "Seek the regional government's views before deciding local application",
    .fact "prcPartyToInternationalAgreement", .no⟩,
  ⟨153, "application-decision", "Central People's Government", .power,
    "Decide whether the agreement applies locally in light of Hong Kong's circumstances and needs",
    .both (.fact "prcPartyToInternationalAgreement") (.fact "hkGovernmentViewsSought"), .no⟩,
  ⟨153, "existing-agreement", "HKSAR", .power,
    "Continue local implementation of the agreement",
    .both (.neg (.fact "prcPartyToInternationalAgreement")) (.fact "alreadyImplementedInHK"), .no⟩,
  ⟨153, "other-agreements", "Central People's Government", .duty,
    "Authorise or assist the HKSAR Government to arrange local application",
    .both (.fact "otherRelevantInternationalAgreement") (.fact "arrangementsNecessary"), .no⟩,
  ⟨154, "passport", "Central People's Government", .duty,
    "Authorise the HKSAR Government to issue a regional passport in accordance with law",
    passportClass, .no⟩,
  ⟨154, "other-travel-document", "Central People's Government", .duty,
    "Authorise the HKSAR Government to issue another regional travel document under law",
    .fact "lawfullyResidingInHK", passportClass⟩,
  ⟨154, "document-validity", "HKSAR passport or travel document", .status,
    "Be valid for travel to every state and region",
    .either (.fact "hkPassport") (.fact "hkTravelDocument"), .no⟩,
  ⟨154, "return-record", "HKSAR Government", .duty,
    "Record the holder's right of return to Hong Kong on the document",
    .either (.fact "hkPassport") (.fact "hkTravelDocument"), .no⟩,
  ⟨154, "immigration", "HKSAR Government", .power,
    "Apply controls to entry, stay or departure",
    .both (.fact "personFromForeignStateOrRegion")
      (.any [.fact "entry", .fact "stay", .fact "departure"]), .no⟩,
  ⟨155, "visa-waiver", "Central People's Government", .duty,
    "Assist or authorise the HKSAR Government to agree reciprocal visa waivers",
    .fact "foreignStateOrRegion", .no⟩,
  ⟨156, "trade-mission", "HKSAR", .power,
    "Set up an official or semi-official economic and trade mission abroad",
    .both (.fact "foreignCountry") (.fact "tradeMissionNeeded"), .no⟩,
  ⟨156, "report-mission", "HKSAR", .duty,
    "Report the mission's establishment to the central government for its records",
    .fact "officialOrSemiOfficialTradeMissionEstablishedAbroad", .no⟩,
  ⟨157, "central-approval", "Foreign state", .procedure,
    "Obtain central approval before establishing a consulate or other official or semi-official mission",
    .any [.fact "newForeignConsulateInHK", .fact "newForeignOfficialMissionInHK",
          .fact "newForeignSemiOfficialMissionInHK"], .no⟩,
  ⟨157, "diplomatic-ties", "Foreign state", .power,
    "Maintain the existing consular or official mission",
    .both existingMission (.fact "formalDiplomaticRelationsWithPRC"), .no⟩,
  ⟨157, "no-diplomatic-ties", "Authorities considering the mission", .procedure,
    "Consider case-specific permission to remain or convert to semi-official status",
    .both existingMission (.neg (.fact "formalDiplomaticRelationsWithPRC")), .no⟩,
  ⟨157, "unrecognised-state", "State unrecognised by the PRC", .prohibition,
    "Establish an institution in Hong Kong other than a non-governmental one",
    .both (.neg (.fact "stateRecognisedByPRC")) (.fact "establishingInstitutionInHK"),
    .fact "nonGovernmentalInstitution"⟩,

  -- Chapters VIII and IX · interpretation, amendment and continuity
  ⟨158, "interpretation-power", "NPC Standing Committee", .power,
    "Hold the power to interpret the Basic Law", .yes, .no⟩,
  ⟨158, "authorise-courts", "NPC Standing Committee", .duty,
    "Authorise local courts to interpret provisions within Hong Kong's autonomy in deciding cases",
    .yes, .no⟩,
  ⟨158, "autonomous-provisions", "Hong Kong courts", .power,
    "Interpret provisions within regional autonomy on their own in adjudication",
    .both (.fact "adjudicatingCase") (.fact "withinHKAutonomy"), .no⟩,
  ⟨158, "other-provisions", "Hong Kong courts", .power,
    "Interpret other provisions in deciding cases, subject to the separate referral procedure",
    .both (.fact "adjudicatingCase") (.neg (.fact "withinHKAutonomy")), .no⟩,
  ⟨158, "refer-before-final", "Hong Kong courts", .procedure,
    "Seek the NPC Standing Committee's interpretation through the Court of Final Appeal before judgment",
    .all [referralIssue, .fact "finalJudgmentPending", .neg (.fact "judgmentAppealable")], .no⟩,
  ⟨158, "follow-interpretation", "Hong Kong courts", .duty,
    "Follow the NPC Standing Committee interpretation when applying the provision",
    .both (.fact "npcscHasInterpretedProvision") (.fact "courtApplyingProvision"),
    protectedPriorOrder⟩,
  ⟨158, "prior-judgments", "Earlier final order", .status,
    "Preserve the adjudicated rights of the parties bound by that order",
    .both (.fact "npcscHasInterpretedProvision") protectedPriorOrder, .no⟩,
  ⟨158, "consult-committee", "NPC Standing Committee", .procedure,
    "Seek the views of its Hong Kong Basic Law Committee before interpreting",
    .fact "npcscPreparingBasicLawInterpretation", .no⟩,
  ⟨159, "amendment-power", "National People's Congress", .power,
    "Amend the Basic Law", .yes, .no⟩,
  ⟨159, "standing-committee-bill", "NPC Standing Committee", .power,
    "Propose a Basic Law amendment bill", .yes, .no⟩,
  ⟨159, "state-council-bill", "State Council", .power,
    "Propose a Basic Law amendment bill", .yes, .no⟩,
  ⟨159, "regional-bill", "HKSAR", .power,
    "Propose a Basic Law amendment bill subject to the regional submission process", .yes, .no⟩,
  ⟨159, "regional-consents", "HKSAR", .procedure,
    "Obtain both two-thirds consents and the Chief Executive's consent before submission",
    .fact "hkAmendmentBill", .no⟩,
  ⟨159, "regional-submission", "Hong Kong delegation to the NPC", .procedure,
    "Submit the regional amendment bill to the NPC after the three required consents",
    .both (.fact "hkAmendmentBill") amendmentConsents, .no⟩,
  ⟨159, "committee-study", "Hong Kong Basic Law Committee", .procedure,
    "Study the amendment bill before it goes on the NPC agenda",
    .fact "basicLawAmendmentBillForAgenda", .no⟩,
  ⟨159, "committee-views", "Hong Kong Basic Law Committee", .procedure,
    "Submit views on the bill before its inclusion on the NPC agenda",
    .fact "basicLawAmendmentBillForAgenda", .no⟩,
  ⟨159, "basic-policies", "Basic Law amendment", .prohibition,
    "Conflict with the PRC's established basic policies concerning Hong Kong",
    .fact "basicLawAmendment", .no⟩,
  ⟨160, "adopt-former-law", "HKSAR", .status,
    "Adopt the former Hong Kong law as regional law at establishment",
    .fact "lawPreviouslyInForceInHK", .fact "npcscDeclaredInconsistentAtEstablishment"⟩,
  ⟨160, "later-inconsistency", "Regional law", .procedure,
    "Address the inconsistency by amendment or cessation under the procedures of the Basic Law",
    .both (.fact "regionalLaw") (.fact "laterDiscoveredBasicLawConflict"), .no⟩,
  ⟨160, "continuing-validity", "Former instrument or legal interest", .status,
    "Continue to be valid", preExistingInterest, .fact "contravenesBasicLaw"⟩,
  ⟨160, "recognise-and-protect", "HKSAR", .duty,
    "Recognise and protect the existing instrument, right or obligation",
    preExistingInterest, .fact "contravenesBasicLaw"⟩
]

namespace EconomyExamples

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

theorem lawful_taking :
    run economy 105 "value-at-taking"
      { facts := [("legalPerson", true), ("ownsAffectedProperty", true),
                  ("lawfulDeprivation", true)] } = some .engaged ∧
    run economy 105 "value-at-taking"
      { facts := [("legalPerson", true), ("ownsAffectedProperty", true)] } = some .unknown := by
  decide +kernel

def grant (date expiry : Nat) : World :=
  { facts := [("landLeaseGranted", true), ("leaseStillInForceAtAssessment", true)]
    numbers := [("leaseEventDate", date), ("leaseExpiryDate", expiry), ("assessmentDate", 19970701)] }

theorem grant_boundaries :
    run economy 121 "annual-rent" (grant 19850527 20470630) = some .engaged ∧
    run economy 121 "annual-rent" (grant 19850526 20470630) = some .outside ∧
    run economy 121 "annual-rent" (grant 19970630 20470701) = some .outside ∧
    run economy 120 "lease" (grant 19970630 20470701) = some .engaged := by
  decide +kernel

def renewal (right : Bool) : World :=
  { grant 19970630 19970701 with
    facts := [("landLeaseGranted", false), ("landLeaseRenewed", true),
              ("originalRenewalRight", right), ("leaseStillInForceAtAssessment", true)] }

theorem original_right_matters :
    run economy 121 "no-premium" (renewal false) = some .engaged ∧
    run economy 121 "no-premium" (renewal true) = some .outside := by
  decide +kernel

def rural (date : Nat) (successor : Bool) : World :=
  { facts := [("smallHouse", true), ("lesseeHeldOn19840630", false),
              ("lesseeDescendsThroughMaleLine", true), ("ancestorResidentIn1898", true),
              ("ancestorVillageEstablishedInHK", true), ("heldBySameLessee", false),
              ("heldByLawfulMaleLineSuccessor", successor), ("qualifyingHoldingUninterrupted", true)]
    numbers := [("smallHouseGrantToLesseeDate", date)] }

theorem holding_and_assessment :
    let ended : World := {
      facts := [("landLeaseGranted",true), ("leaseStillInForceAtAssessment",false)]
      numbers := [("leaseEventDate",19850527), ("leaseExpiryDate",20470630), ("assessmentDate",20600101)]}
    let w := rural 19840701 true
    let gap := w.facts.map fun p => if p.1 == "qualifyingHoldingUninterrupted" then (p.1,false) else p
    run economy 121 "annual-rent" ended = some .outside ∧
    run economy 122 "preserved-rent" {w with facts := gap} = some .outside := by
  decide +kernel

theorem rural_succession :
    run economy 122 "preserved-rent" (rural 19840701 true) = some .engaged ∧
    run economy 122 "preserved-rent" (rural 19840701 false) = some .outside ∧
    run economy 122 "preserved-rent" (rural 19840630 true) = some .outside := by
  decide +kernel

def service (via : Bool) : World :=
  { facts := [("scheduledService", true), ("serviceToFromOrViaHK", true),
              ("foreignAirline", true), ("serviceFromMainland", false),
              ("serviceToMainland", false), ("serviceViaMainland", via)] }

theorem routing_exception :
    run economy 133 "scheduled-services" (service true) = some .excluded ∧
    run economy 134 "foreign-permit" (service true) = some .excluded ∧
    run economy 134 "foreign-permit" (service false) = some .engaged := by
  decide +kernel

def forum (extra : List (String × Bool)) : World :=
  { facts := [("internationalConference", true), ("participationLimitedToStates", true),
              ("appropriateField", true), ("affectsHK", true)] ++ extra }

theorem alternative_capacity :
    run economy 152 "other-capacity" (forum [("cpgPermitsCapacity", true)]) = some .unknown ∧
    run economy 152 "other-capacity"
      (forum [("cpgPermitsCapacity", true), ("forumPermitsCapacity", false)]) = some .outside ∧
    run economy 152 "express-views" (forum [("memberOfPRCDelegation", true)]) = some .engaged := by
  decide +kernel

def proceeding (material appealable : Bool) : World :=
  { facts := [("adjudicatingCase", true), ("interpretationNeeded", true),
              ("centralHKRelations", true), ("interpretationAffectsJudgment", material),
              ("finalJudgmentPending", true), ("judgmentAppealable", appealable)] }

theorem referral_before_final :
    run economy 158 "refer-before-final" (proceeding true false) = some .engaged ∧
    run economy 158 "refer-before-final" (proceeding false false) = some .outside ∧
    run economy 158 "refer-before-final" (proceeding true true) = some .outside := by
  decide +kernel

/-- Article 158(3), Ng Siu Tung [36]–[38]. Fix an earlier unappealable
order determining rights. Vary only who is covered by that order. -/
def earlierOrderFor (party : Bool) (represented : Option Bool) : World :=
  { facts := [("npcscHasInterpretedProvision", true), ("courtApplyingProvision", true),
              ("judgmentPredatesInterpretation", true), ("formalOrderDeterminingRights", true),
              ("orderUnappealable", true), ("partyToThatJudgment", party)] ++
             represented.toList.map (fun b => ("representedUnderCourtOrder", b)) }

def earlierJudgment : World := earlierOrderFor true none

/-- A similar fact pattern alone cannot supply missing representation evidence.
This proposition only tests the prior order's effect on the person. -/
theorem earlier_order_scope (party : Bool) (represented : Option Bool) :
    run economy 158 "prior-judgments" (earlierOrderFor party represented) =
      some (if party then .engaged else
        match represented with
        | some true => .engaged
        | some false => .outside
        | none => .unknown) := by
  cases party <;> cases represented with
  | none => decide +kernel
  | some b => cases b <;> decide +kernel

theorem earlier_reasoning_is_not_the_order :
    let w : World := {facts := [("npcscHasInterpretedProvision", true),
      ("courtApplyingProvision", true), ("judgmentPredatesInterpretation", true),
      ("formalOrderDeterminingRights", false)]}
    run economy 158 "prior-judgments" w = some .outside ∧
    run economy 158 "follow-interpretation" w = some .engaged := by decide +kernel

theorem earlier_judgment_protected :
    run economy 158 "prior-judgments" earlierJudgment = some .engaged ∧
    run economy 158 "follow-interpretation" earlierJudgment = some .excluded := by
  decide +kernel

/-- Hypothetical denominators, not evidence of a vote. -/
def votes (deputies members : Nat) (ce : Bool) : World :=
  { facts := [("hkAmendmentBill", true), ("chiefExecutiveConsents", ce)]
    numbers := [("hkDeputies", 36), ("hkDeputiesYes", deputies),
                ("allMembers", 90), ("legCoYes", members)] }

theorem three_consents :
    run economy 159 "regional-submission" (votes 24 60 true) = some .engaged ∧
    run economy 159 "regional-submission" (votes 23 90 true) = some .outside ∧
    run economy 159 "regional-submission" (votes 36 59 true) = some .outside ∧
    run economy 159 "regional-submission" (votes 24 60 false) = some .outside ∧
    run economy 159 "regional-submission" (votes 37 90 true) = some .unknown := by
  decide +kernel

theorem different_continuity_tests :
    run economy 160 "adopt-former-law"
      { facts := [("lawPreviouslyInForceInHK", true),
                  ("npcscDeclaredInconsistentAtEstablishment", false)] } = some .engaged ∧
    run economy 160 "continuing-validity"
      { facts := [("contract", true), ("validUnderFormerHKLaw", true)] } = some .unknown ∧
    run economy 160 "continuing-validity"
      { facts := [("contract", true), ("validUnderFormerHKLaw", true),
                  ("contravenesBasicLaw", true)] } = some .excluded := by
  decide +kernel

end EconomyExamples
end HKLaw.Charter
