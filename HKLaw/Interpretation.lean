import HKLaw.Charter

/-!
# Cap. 1 · Interpretation and General Clauses Ordinance · 釋義及通則條例

Bilingual HKeL versions dated 2026-07-31. The numeric key is the base
section number. Each slug starts with the full lower-case section label.
See docs/INTERPRETATION.md for the scope of s. 2 and required observations.
-/

namespace HKLaw.Charter

/-- A contrary intention can appear in Cap. 1 itself or the other enactment
or instrument in context. Assess it for this particular rule each time.
An express statutory exception is an independent reason for exclusion. -/
private def sectionTwo (r : Rule) : Rule :=
  { r with exception := .either (.fact "contraryIntention") r.exception }

private def formerLaw : Guard :=
  .all [.any [.fact "commonLaw", .fact "ruleOfEquity", .fact "ordinance",
              .fact "subsidiaryLegislation", .fact "customaryLaw"],
        .fact "inForceImmediatelyBeforeJuly1997", .fact "adoptedAsHKSARLaw"]

private def allegianceCriteria : Guard :=
  .all [.fact "upholdsConstitutionalOrder", .fact "upholdsSovereigntyUnityTerritoryAndSecurity",
        .fact "upholdsHongKongAsIntegralPart", .fact "upholdsPRCExerciseOfSovereignty",
        .fact "upholdsCentralGovernanceUnderBasicLaw", .fact "upholdsOneCountryTwoSystems",
        .fact "safeguardsPoliticalStructure", .fact "supportsProsperityAndStabilityUnderBasicLaw",
        .fact "loyalToHKSAR", .fact "safeguardsHKInterests",
        .fact "sincereIntention", .fact "sincereWordsAndDeeds"]

/-- Each input describes conduct already assessed under the corresponding
paragraph, including intent to engage in it. These are not factual classifiers. -/
private def allegianceContraryConduct : Guard :=
  .any [.fact "doesOrIntendsNationalSecurityEndangerment",
        .fact "doesOrIntendsRefusalOfPRCSovereigntyOrItsExercise",
        .fact "doesOrIntendsDenialOfHKConstitutionalStatus",
        .fact "doesOrIntendsAdvocacyOrSupportOfHKIndependence",
        .fact "doesOrIntendsSolicitationOfForeignInterference",
        .fact "doesOrIntendsConductUnderminingOrTendingToUndermineCEOrder",
        .fact "doesOrIntendsConductHarmingOrTendingToHarmOverallHKInterests",
        .fact "doesOrIntendsPublicWilfulFlagOrEmblemDesecration",
        .fact "doesOrIntendsDisrespectToAnthemOrOtherSovereigntySymbol"]

private def postalDispatch : Guard :=
  .all [.either (.fact "postalServiceAuthorised") (.fact "postalServiceRequired"),
        .fact "correctlyAddressed", .fact "lastKnownPostalAddress", .fact "postagePrepaid",
        .fact "dispatchedBySpecifiedPostalMethod"]

private def bilingualText : Guard :=
  .either (.fact "enactedInBothOfficialLanguages") (.fact "authenticTextPublishedUnderCap5s4B")

private def adequateCitation : Guard :=
  .any [.fact "titleShortTitleOrCitation", .fact "numberInYearOfEnactment",
        .fact "chapterAssignedUnderCap614", .fact "chapterAssignedUnderOtherEditionLaw"]

private def restoration21 : Guard :=
  .both (.fact "invalidatedUnderBasicLaw17") (.fact "priorOrdinanceRepealedOrAmendedByInvalidOne")

private def equivalentExpiry : Guard :=
  .any [.fact "ordinanceExpiredOrLapsed", .fact "article160InconsistencyDeclared",
        .both (.fact "basicLawConflictDiscovered") (.fact "ceasedUnderArticle160Procedure")]

private def contrary80A : Guard :=
  .either (.fact "contraryIntentionInDisapplyingLaw") (.fact "contraryIntentionInNationalLaw")

private def repealEvent : Guard :=
  .any [.fact "ordinanceRepealsAnotherInWholeOrPart", .fact "invalidatedUnderBasicLaw17",
        equivalentExpiry,
        .both (.fact "lawEndsNationalLawApplicationInWholeOrPart") (.neg contrary80A)]

private def savedInterest : Guard :=
  .both (.fact "interestUnderAffectedEnactment")
    (.any [.fact "rightAcquiredOrAccrued", .fact "privilegeAcquiredOrAccrued",
           .fact "obligationIncurred", .fact "liabilityIncurred"])

private def savedSanction : Guard :=
  .both (.fact "offenceAgainstAffectedEnactment")
    (.any [.fact "penaltyIncurredForThatOffence", .fact "forfeitureIncurredForThatOffence",
           .fact "punishmentIncurredForThatOffence"])

private def feeAmendment : Guard :=
  .both (.fact "feeCurrentlySetByCEInCouncilSubsidiaryLegislation")
        (.fact "financialSecretaryAmendsPrimaryInstrumentUnder29A")

private def crossSession : Guard :=
  .both (.fact "expiryAfterLastSittingBeforeSessionEndOrDissolution")
        (.fact "expiryOnOrBeforeSecondSittingNextSession")

private def scrutinyExtension : Guard :=
  .either (.both crossSession (.fact "withinAutomaticCrossSessionExtension"))
    (.all [.fact "extensionResolutionPassedInTime", .fact "extensionResolutionSpecifiesInstrument",
           .fact "withinPeriodExtendedByResolution"])

private def outsideScrutiny : Guard :=
  .either (.fact "legCoResolution") (.fact "section34DisappliedBySpecificProvision")

private def retainedInstrument : Guard :=
  .all [.fact "ordinanceRepealsAnotherInWholeOrPart",
        .either (.fact "substituteProvisionsMadeByRepealingOrdinance")
                (.fact "formerOrdinanceReenactedByRepealingOrdinance"),
        .fact "subsidiaryUnderFormerOrdinance", .fact "inForceWhenRepealingLawCommenced"]

private def permissionType : Guard :=
  .any [.fact "licence", .fact "governmentLease", .fact "permit", .fact "authority",
        .fact "approval", .fact "exemption"]

private def missingAppointmentApproval : Guard :=
  .both (.fact "otherPersonsRecommendationApprovalOrConsentRequired")
        (.neg (.fact "requiredRecommendationApprovalOrConsentObtained"))

private def specifiedOfficer : Guard :=
  .both (.fact "currentOfficeHolder")
    (.either (.fact "officeGazettedGenerallyByCEInCouncil")
             (.fact "officeGazettedForThisOrdinanceByCEInCouncil"))

private def nonDelegable43 : Guard :=
  .either (.fact "makingSubsidiaryLegislation") (.fact "hearingAnAppeal")

private def vacantOffice : Guard :=
  .both (.fact "statutoryFunctionOfPublicOffice")
    (.either (.fact "officeAbolished") (.fact "nobodyAppointedToDischargeFunctions"))

private def collectiveBody : Guard :=
  .both (.fact "powerOrDutyConferredOnGroup") (.atLeast "groupSize" 3)

private def governmentDocument : Guard :=
  .either (.fact "documentMadeByChiefExecutive")
          (.fact "documentMadeByPublicOfficerForCEGovernmentOrDepartment")

private def nonDelegable63 : Guard :=
  .any [.fact "makingSubsidiaryLegislation", .fact "issuingProclamation", .fact "determiningAppeal"]

private def technicalTime : Guard :=
  .any [.fact "astronomy", .fact "meteorology", .fact "navigation", .fact "aviation"]

private def holidayOrWarning : Guard :=
  .any [.fact "publicHoliday", .fact "galeWarningAnyPartOfDay",
        .fact "blackRainstormWarningAnyPartOfDay"]

private def courtClosure : Guard :=
  .any [holidayOrWarning, .fact "saturday", .fact "officeOtherwiseClosed"]

private def journalisticSource : Guard :=
  .both (.fact "materialReceived") (.fact "senderIntendsJournalisticUseByRecipient")

private def mediaApplication : Guard :=
  .both (.fact "actualOrPotentialPowerUnderProvisionWithin83")
        (.fact "knownOrSuspectedJournalisticMaterial")

private def mediaCourt : Guard :=
  .either (.fact "courtOfFirstInstanceJudge") (.fact "districtCourtJudge")

private def grounds84a : Guard :=
  .all [.fact "reasonableGroundsArrestableOffenceCommitted",
        .fact "reasonableGroundsSpecifiedPremisesContainSuspectedJournalisticMaterial",
        .either (.fact "reasonableGroundsLikelySubstantialInvestigativeValue")
                (.fact "reasonableGroundsLikelyRelevantEvidence")]

private def alternatives84c : Guard :=
  .either (.fact "otherMethodsTriedAndFailed")
    (.both (.fact "otherMethodsNotTried")
      (.either (.fact "otherMethodsUnlikelyToSucceed")
               (.fact "otherMethodsLikelyToSeriouslyPrejudiceInvestigation")))

private def publicInterest84di : Guard :=
  .both (.fact "reasonableGroundsOrderInPublicInterest")
        (.fact "likelyInvestigativeBenefitConsidered")

private def furtherCondition85 : Guard :=
  .any [.fact "entryPermissionContactImpracticable",
        .both (.fact "entryPermissionContactMayBePracticable")
              (.fact "materialPermissionContactImpracticable"),
        .fact "productionApplicationNoticeMaySeriouslyPrejudiceInvestigation"]

private def ordinaryWarrant : Guard :=
  .both (.fact "warrantUnder85") (.neg (.fact "judgeFindsRiskOfSeriousPrejudiceWithoutImmediateAccess"))

private def protectedSeizure : Guard :=
  .both ordinaryWarrant (.fact "journalisticMaterialSeizedUnderWarrant")

private def preservationExceptions : Guard :=
  .any [.fact "judicialLeave", .fact "applicantWrittenPermission",
        .fact "productionApplicationDismissedOrAbandoned", .fact "productionOrderCompliedWith"]

set_option maxRecDepth 8192 in
def interpretation : List Rule := [
  -- Direct provisions on title, scope and binding effect
  ⟨1, "1-short-title", "Person citing Cap. 1", .power,
    "Use the short title Interpretation and General Clauses Ordinance", .yes, .no⟩,
  ⟨2, "2-application", "Interpreter", .principle,
    "Apply Cap. 1 to itself and current Ordinances regardless of their relative start dates",
    .either (.fact "cap1Itself") (.fact "otherOrdinanceInForce"), .fact "contraryIntention"⟩,
  ⟨2, "2-instruments", "Interpreter", .principle,
    "Apply Cap. 1 to instruments made or issued under those Ordinances",
    .fact "instrumentUnderCap1OrOrdinanceInForce", .fact "contraryIntention"⟩,
  ⟨2, "2-partial-repetition", "Interpreter", .principle,
    "Do not infer exclusion of other Cap. 1 provisions merely from repetition of one in substance",
    .fact "otherOrdinanceRestatesCap1Provision", .no⟩,
  ⟨2, "2-state", "State", .status,
    "Be bound by Cap. 1", .yes, .no⟩
] ++ List.map sectionTwo [
  -- Adaptation and selected definitions
  ⟨2, "2a-former-law", "Interpreter", .definition,
    "Treat the adopted body of pre-handover law as former law for this section", formerLaw, .no⟩,
  ⟨2, "2a-adaptation", "Interpreter", .duty,
    "Make necessary adjustments to accord with the Basic Law and Hong Kong's status as an SAR",
    formerLaw, .no⟩,
  ⟨2, "2a-foreign-affairs", "Interpreter", .principle,
    "Give the applied national law priority consistently with central international rights and obligations",
    .both (.fact "hkForeignAffairsProvision") (.fact "conflictsWithAppliedNationalLaw"), .no⟩,
  ⟨2, "2a-privileges", "UK or Commonwealth privilege", .status,
    "Cease to have effect", .fact "ukOrCommonwealthPrivilege", .fact "implementsReciprocityWithHK"⟩,
  ⟨2, "2a-garrison", "Interpreter", .principle,
    "Continue former rights, exemptions and obligations for the central garrison",
    .fact "formerUKForcesProvision",
    .either (.fact "conflictsWithBasicLaw") (.fact "conflictsWithGarrisonLaw")⟩,
  ⟨2, "2a-languages", "Interpreter", .principle,
    "Read both languages as official", .fact "formerEnglishLanguagePriority", .no⟩,
  ⟨2, "2a-english-law", "Interpreter", .power,
    "Continue transitional application by reference pending local legislative amendment",
    .both (.fact "appliesEnglishLaw") (.fact "pendingLocalLegislativeAmendment"),
    .either (.fact "prejudicesPRCSovereignty") (.fact "conflictsWithBasicLaw")⟩,
  ⟨2, "2a-schedule-eight", "Interpreter", .duty,
    "Use the contextual substitutions in Schedule 8", .both formerLaw (.fact "schedule8Expression"), .no⟩,
  ⟨3, "3-ordinance", "Interpreter", .definition,
    "Count LegCo enactments and Ordinances adopted under Basic Law Article 160 as Ordinances",
    .either (.fact "enactedByLegCo") (.fact "ordinanceAdoptedUnderArticle160"), .no⟩,
  ⟨3, "3-subsidiary", "Interpreter", .definition,
    "Classify the instrument as subsidiary or subordinate legislation",
    .both (.fact "instrumentMadeUnderOrdinance") (.fact "hasLegislativeEffect"), .no⟩,
  ⟨3, "3-ordinance-includes-subsidiary", "Interpreter", .definition,
    "Include subsidiary legislation under a LegCo or adopted Ordinance within Ordinance",
    .fact "subsidiaryUnderLegCoOrAdoptedOrdinance", .fact "article160InconsistencyDeclared"⟩,
  ⟨3, "3-provision", "Interpreter", .definition,
    "Include the individual provision within Ordinance", .fact "provisionOfIncludedLegislation", .no⟩,
  ⟨3, "3-person", "Interpreter", .definition,
    "Include incorporated and unincorporated bodies even for offences and fine or compensation recovery",
    .either (.fact "publicBody") (.fact "bodyOfPersons"), .no⟩,
  ⟨3, "3-act", "Interpreter", .definition,
    "Include a series of acts and one or more unlawful omissions",
    .either (.fact "offenceContext") (.fact "civilWrongContext"), .no⟩,
  ⟨3, "3-repeal", "Interpreter", .definition,
    "Include rescission, revocation, cancellation and replacement in repeal",
    .fact "referenceToRepeal", .no⟩,
  ⟨3, "3-commencement", "Interpreter", .definition,
    "Use the operative date of the relevant Ordinance, part or provision",
    .fact "referenceToCommencement", .no⟩,
  ⟨3, "3aa-upholding", "Interpreter", .definition,
    "Apply the affirmative statutory criteria for upholding the Basic Law and allegiance",
    allegianceCriteria, allegianceContraryConduct⟩,
  ⟨3, "3aa-sincerity", "Interpreter", .definition,
    "Require genuine observance, support, maintenance and acceptance in intention, words and actions",
    .fact "upholdingInSection3AA1", .no⟩,
  ⟨3, "3aa-negative", "Interpreter", .definition,
    "Treat a listed act or intention as inconsistent with upholding and allegiance",
    allegianceContraryConduct, .no⟩,
  ⟨3, "3aa-open-meaning", "Interpreter", .principle,
    "Keep the statutory account of upholding and allegiance non-exhaustive",
    .fact "ordinanceRefersToUpholdingAndAllegiance", .no⟩,
  ⟨3, "3a-former-judge", "Interpreter", .definition,
    "Include former or retired judges of courts constituted under local law before July 1997",
    .fact "generalFormerOrRetiredHKJudgeReference", .no⟩,
  ⟨3, "3a-specified-court", "Interpreter", .definition,
    "Include former or retired judges of a pre-handover court exercising similar jurisdiction",
    .both (.fact "specifiedCourtFormerOrRetiredJudgeReference")
          (.fact "similarJurisdictionInHKBeforeJuly1997"), .no⟩,
  ⟨5, "5-related-forms", "Interpreter", .principle,
    "Extend a definition to grammatical variants and cognate expressions",
    .fact "expressionDefinedInOrdinance", .no⟩,
  ⟨6, "6-government-property", "Interpreter", .principle,
    "Apply Basic Law Article 7 to language implying Government ownership, reversion or similar title",
    .both (.either (.fact "hkLand") (.fact "hkNaturalResource"))
          (.fact "governmentOwnershipReversionOrSimilarMeaning"), .no⟩,
  ⟨7, "7-gender", "Interpreter", .principle,
    "Include feminine and neuter meanings", .fact "masculineExpression", .no⟩,
  ⟨7, "7-number", "Interpreter", .principle,
    "Read either singular or plural as including the other",
    .either (.fact "singularExpression") (.fact "pluralExpression"), .no⟩,
  ⟨8, "8-service", "Document or notice", .status,
    "Count postal service as effected regardless of the verb used", postalDispatch, .no⟩,
  ⟨8, "8-time", "Document or notice", .status,
    "Presume service at ordinary postal delivery time", postalDispatch,
    .fact "contraryDeliveryTimeProved"⟩,
  ⟨9, "9-chinese", "Interpreter", .principle,
    "Use Chinese language and custom for Chinese expressions in the English text",
    .fact "chineseExpressionInEnglishText", .no⟩,
  ⟨9, "9-english", "Interpreter", .principle,
    "Use English language and custom for English expressions in the Chinese text",
    .fact "englishExpressionInChineseText", .no⟩,

  -- Part IIA · both authentic texts
  ⟨10, "10a-scope", "Interpreter", .principle,
    "Apply the bilingual rules of Part IIA", bilingualText, .no⟩,
  ⟨10, "10b-authenticity", "Interpreter", .principle,
    "Give equal authority to the Chinese and English texts", bilingualText, .no⟩,
  ⟨10, "10b-presumption", "Interpreter", .principle,
    "Start from a presumption of identical meaning in both texts", bilingualText, .no⟩,
  ⟨10, "10b-reconcile", "Interpreter", .duty,
    "Adopt the meaning best reconciling the texts in light of the Ordinance's aims",
    .all [bilingualText, .fact "comparisonShowsDifferentMeaning",
          .fact "ordinaryInterpretationLeavesDifference"], .no⟩,
  ⟨10, "10c-common-law", "Interpreter", .principle,
    "Use the common law sense of the English expression",
    .all [bilingualText, .fact "englishCommonLawExpression", .fact "analogousChineseExpression"], .no⟩,
  ⟨10, "10d-corporate-name", "Statutory corporation", .status,
    "Have a name consisting of both language forms",
    .all [bilingualText, .fact "corporationCreatedByOrdinance",
          .fact "englishTextNamesOnlyInEnglish", .fact "chineseTextNamesOnlyInChinese"], .no⟩,
  ⟨10, "10e-equivalence", "Chief Executive in Council", .power,
    "Declare specified cross-language equivalents for statutory construction by Gazette notice",
    .all [bilingualText, .fact "draftNoticeLaid", .fact "legCoApprovedDraftByResolution"], .no⟩,
  ⟨10, "10e-no-negative-vetting", "Legislative Council", .procedure,
    "Omit section 34 scrutiny for this declaration",
    .both bilingualText (.fact "declarationUnder10E"), .no⟩,

  -- Publication, statutory references and repeal
  ⟨11, "11-public", "Court", .duty,
    "Take judicial notice of each Ordinance as public", .fact "ordinance", .no⟩,
  ⟨13, "13-citation", "Person citing legislation", .power,
    "Identify an Ordinance sufficiently by an accepted name, annual number or lawful chapter number",
    adequateCitation, .no⟩,
  ⟨13, "13-copies", "Person citing legislation", .power,
    "Use the form found in a Government Printer copy or a verified copy under Cap. 614 section 5(1)",
    .both adequateCitation (.either (.fact "governmentPrinterCopy") (.fact "verifiedCopyUnderCap614s5")),
    .no⟩,
  ⟨15, "15-amendments", "Interpreter", .principle,
    "Include amendments made to the referenced Ordinance from time to time",
    .fact "ordinanceRefersToAnotherOrdinance", .no⟩,
  ⟨15, "15-reenactment", "Interpreter", .principle,
    "Redirect the reference to the re-enacted provision even if its wording changed",
    .all [.fact "anotherOrdinanceRefersToFormerProvision", .fact "formerProvisionRepealed",
          .fact "formerProvisionReenactedByRepealingOrdinance"], .no⟩,
  ⟨16, "16-endpoints", "Interpreter", .principle,
    "Include the first and last elements of the cited portion",
    .fact "portionDescribedOrCitedByEndpoints", .no⟩,
  ⟨17, "17-current", "Interpreter", .principle,
    "Read an unrestricted reference to any Ordinance or enactment as one currently in force",
    .either (.fact "referenceAnyOrdinance") (.fact "referenceAnyEnactment"), .no⟩,
  ⟨17, "17-same-ordinance", "Interpreter", .principle,
    "Resolve the numbered or lettered section or division in the same Ordinance",
    .fact "sectionOrDivisionByNumberOrLetter", .fact "otherOrdinanceTitleOrShortTitleGiven"⟩,
  ⟨17, "17-same-section", "Interpreter", .principle,
    "Resolve the identified subsection or division within the citing section",
    .fact "withinSectionSubsectionOrDivisionByNumberOrLetter", .fact "sectionNumberAlsoGiven"⟩,
  ⟨18, "18-source-note", "Legislative editor", .power,
    "Add an abbreviated reference to the overseas law or treaty",
    .both (.fact "sectionSubsectionOrParagraph") (.fact "verbatimOrSubstantiallySimilarToExternalSource"),
    .no⟩,
  ⟨18, "18-no-legislative-effect", "Interpreter", .principle,
    "Treat the note or heading as having no legislative effect or power to change interpretation",
    .any [.fact "sourceNoteUnder18", .fact "marginalNote", .fact "sectionHeading"], .no⟩,
  ⟨19, "19-purpose", "Interpreter", .principle,
    "Read legislation as remedial with a fair, generous construction serving its true purpose and spirit",
    .fact "ordinance", .no⟩,
  ⟨20, "20-gazette", "Publishing authority", .duty,
    "Publish the Ordinance in the Gazette", .fact "ordinance", .no⟩,
  ⟨20, "20-publication-day", "Ordinance", .status,
    "Commence at the start of publication day", .fact "gazetted", .fact "otherCommencementProvided"⟩,
  ⟨20, "20-other-day", "Ordinance", .status,
    "Commence at the start of the other designated day", .fact "otherCommencementProvided", .no⟩,
  ⟨20, "20-staggered-notices", "Notice maker", .power,
    "Use one or more notices fixing different dates by provision or purpose, even for the same provision",
    .either (.fact "commencementByGazetteNotice") (.fact "repealByGazetteNotice"), .no⟩,
  ⟨21, "21-notify", "Chief Executive", .duty,
    "Announce invalidation promptly by Gazette notice", .fact "returnedUnderBasicLaw17", .no⟩,
  ⟨21, "21-repeal-effects", "Interpreter", .principle,
    "Apply section 23 as for repeal", .fact "invalidatedUnderBasicLaw17", .no⟩,
  ⟨21, "21-restore", "Prior Ordinance", .status,
    "Revive and continue in its original form", restoration21, .no⟩,
  ⟨23, "23-no-revival", "Repeal", .status,
    "Leave previously defunct or non-existent matters unrevived",
    .both repealEvent (.fact "absentOrNotInForceAtRepeal"), restoration21⟩,
  ⟨23, "23-past-operation", "Repeal", .status,
    "Preserve prior operation and matters duly done or suffered under the old law",
    .both repealEvent (.fact "previousOperationOrMatterDulyDoneOrSuffered"), .no⟩,
  ⟨23, "23-accrual", "Repeal", .status,
    "Preserve the accrued right or privilege and incurred obligation or liability",
    .both repealEvent savedInterest, .no⟩,
  ⟨23, "23-sanctions", "Repeal", .status,
    "Preserve incurred sanctions and allow their imposition under the former law",
    .both repealEvent savedSanction, .no⟩,
  ⟨23, "23-proceedings", "Person or authority pursuing a preserved matter", .power,
    "Start, continue or enforce the related investigation, proceeding or remedy as under the old law",
    .both repealEvent
      (.either (.both savedInterest (.fact "investigationProceedingOrRemedyForThatInterest"))
               (.both savedSanction (.fact "investigationProceedingOrRemedyForThatSanction"))), .no⟩,
  ⟨24, "24-repealer", "Earlier law", .status,
    "Remain repealed despite repeal of the repealing law",
    .fact "repealingOrdinanceItselfRepealed", .fact "revivalProvided"⟩,
  ⟨25, "25-substitution", "Displaced law", .status,
    "Continue until the substitute provisions begin operating",
    .both (.fact "ordinanceRepealsAnotherInWholeOrPart")
          (.fact "substituteProvisionsMadeByRepealingOrdinance"),
    .fact "substitutesInOperation"⟩,
  ⟨27, "27-expiry", "Interpreter", .principle,
    "Apply section 23 as on repeal after lapse, expiry, Article 160 declaration or prescribed cessation",
    equivalentExpiry, .no⟩,

  -- Subsidiary legislation and scrutiny
  ⟨28, "28-enabling-powers", "Subsidiary instrument", .status,
    "Count every power enabling its making alongside any expressly invoked",
    .both (.fact "powerToMakeSubsidiaryLegislation") (.fact "purportsToUseSpecifiedPower"), .no⟩,
  ⟨28, "28-consistency", "Subsidiary legislation", .prohibition,
    "Conflict with an Ordinance", .fact "subsidiaryLegislation", .no⟩,
  ⟨28, "28-amend", "Original maker", .power,
    "Amend at any time in the original manner",
    .both (.fact "powerToMakeSubsidiaryLegislation") (.fact "sameMakerAndMethod"), .no⟩,
  ⟨28, "28-replacement", "Successor to the maker", .power,
    "Exercise the original amendment power in matters within the successor's jurisdiction",
    .all [.fact "makerReplacedWhollyOrInPart", .fact "withinSuccessorJurisdiction",
          .fact "sameAmendmentMethod"], .no⟩,
  ⟨28, "28-general-purpose", "Interpreter", .principle,
    "Leave general rule-making authority undiminished by listed incidental purposes",
    .both (.fact "generalRulemakingPower") (.fact "incidentalPurposesAlsoListed"), .no⟩,
  ⟨28, "28-summary-penalty", "Subsidiary legislator", .power,
    "Make breach a summary offence with the specified fine, imprisonment or both",
    .all [.fact "powerToMakeSubsidiaryLegislation", .fact "summaryOffenceForBreach",
          .atMost "proposedFineHKD" 5000, .atMost "proposedPrisonMonths" 6,
          .either (.atLeast "proposedFineHKD" 1) (.atLeast "proposedPrisonMonths" 1)], .no⟩,
  ⟨28, "28-forms", "Subsidiary legislator", .power,
    "Alter forms in the enabling Ordinance or prescribe new ones",
    .fact "powerToMakeSubsidiaryLegislation", .no⟩,
  ⟨28, "28-gazette", "Publishing authority", .duty,
    "Publish subsidiary legislation in the Gazette", .fact "subsidiaryLegislation", .no⟩,
  ⟨28, "28-publication-day", "Subsidiary legislation", .status,
    "Commence at the start of publication day",
    .both (.fact "subsidiaryLegislation") (.fact "gazetted"), .fact "otherCommencementProvided"⟩,
  ⟨28, "28-other-day", "Subsidiary legislation", .status,
    "Commence at the start of the designated day",
    .both (.fact "subsidiaryLegislation") (.fact "otherCommencementProvided"), .no⟩,
  ⟨28, "28-notice", "Subsidiary legislator", .power,
    "Leave commencement to notice by the maker or another person designated in the instrument",
    .fact "makingSubsidiaryLegislation", .no⟩,
  ⟨28, "28-staggered-notices", "Notice maker", .power,
    "Fix different dates by provision using one or more notices",
    .both (.fact "subsidiaryLegislation")
      (.either (.fact "commencementByGazetteNotice") (.fact "repealByGazetteNotice")), .no⟩,
  ⟨28, "28a-shenzhen-bay", "Subsidiary legislator", .power,
    "Exclude the Shenzhen Bay Port Hong Kong Port Area or legislate differently for it and Hong Kong",
    .all [.fact "powerToMakeSubsidiaryLegislation", .fact "parentAppliesInHK",
          .fact "parentAppliesInShenzhenBayHKPortArea"], .no⟩,
  ⟨28, "28a-huanggang", "Subsidiary legislator", .power,
    "Exclude the Huanggang Port Hong Kong Port Area or legislate differently for it and Hong Kong",
    .all [.fact "powerToMakeSubsidiaryLegislation", .fact "parentAppliesInHK",
          .fact "parentAppliesInHuanggangHKPortArea"], .no⟩,
  ⟨29, "29-fee", "Subsidiary legislator", .power,
    "Charge for a matter dealt with by the parent or subsidiary legislation",
    .both (.fact "powerToMakeSubsidiaryLegislation") (.fact "matterInParentOrInstrument"), .no⟩,
  ⟨29, "29-amounts", "Subsidiary legislator", .power,
    "Set specific charges, minima, maxima, payment terms and personal or class exemptions",
    .fact "subsidiaryLegislationProvidesForFees", .no⟩,
  ⟨29, "29-relief", "Subsidiary legislator", .power,
    "Provide full or partial reduction, waiver or refund on an event or at a designated person's discretion",
    .fact "subsidiaryLegislationProvidesForFees", .no⟩,
  ⟨29, "29-scope", "Subsidiary legislator", .power,
    "Tailor relief by transaction, document, event, person or combination, condition or discretion",
    .fact "feeReliefProvidedInInstrument", .no⟩,
  ⟨29, "29a-variation", "Financial Secretary", .power,
    "Vary the amount through similar subsidiary legislation",
    .fact "feeCurrentlySetByCEInCouncilSubsidiaryLegislation",
    .both (.fact "writtenDirectionInForceForFee") (.neg (.fact "directionCompliedWith"))⟩,
  ⟨29, "29a-directions", "Chief Executive in Council", .power,
    "Require prior approval, impose limits or specify another manner of variation by written direction",
    .fact "feeCurrentlySetByCEInCouncilSubsidiaryLegislation", .no⟩,
  ⟨29, "29a-compliance", "Financial Secretary", .duty,
    "Comply with the applicable direction while it remains effective",
    .fact "writtenDirectionInForceForFee", .no⟩,
  ⟨29, "29a-additional-power", "Chief Executive in Council", .status,
    "Retain existing fee powers alongside the Financial Secretary's power",
    .fact "feeCurrentlySetByCEInCouncilSubsidiaryLegislation", .no⟩,
  ⟨29, "29a-approval", "Amending instrument", .procedure,
    "Carry over section 35 approval where applicable",
    .both feeAmendment (.fact "primarySubjectToSection35"), .no⟩,
  ⟨29, "29a-no-tabling", "Amending instrument", .procedure,
    "Carry over the exclusion of section 34 where applicable",
    .both feeAmendment (.fact "primaryExemptFromSection34"), .no⟩,
  ⟨29, "29a-draft", "Amending instrument", .procedure,
    "Follow the enactment governing laying of the original draft",
    .both feeAmendment (.fact "draftPrimaryInstrumentRequiredToBeLaid"), .no⟩,
  ⟨31, "31-parent-meaning", "Interpreter", .principle,
    "Give expressions the meanings used in the enabling Ordinance",
    .fact "expressionInSubsidiaryLegislation", .no⟩,
  ⟨31, "31-parent-reference", "Interpreter", .principle,
    "Read the generic reference to the Ordinance as the Ordinance conferring the making power",
    .fact "subsidiaryRefersToTheOrdinance", .no⟩,
  ⟨31, "31-local-provision", "Interpreter", .principle,
    "Resolve the cited provision in the same subsidiary instrument",
    .fact "subsidiaryProvisionByNumberOrLetter",
    .either (.fact "otherSubsidiaryTitleOrShortTitleGiven") (.fact "ordinanceTitleOrShortTitleGiven")⟩,
  ⟨31, "31-local-subdivision", "Interpreter", .principle,
    "Resolve the subdivision in the provision containing the reference",
    .fact "subsidiarySubdivisionByNumberOrLetter",
    .fact "otherProvisionNumberOfThisOrAnotherSubsidiaryGiven"⟩,
  ⟨32, "32-exercise", "Statutory power holder", .power,
    "Exercise a power after gazettal even before the Ordinance commences",
    .both (.fact "commencementDayDiffersFromPublication") (.fact "afterGazettal"), .no⟩,
  ⟨32, "32-effect", "Prior exercise", .status,
    "Withhold legal effect until the relevant provision starts operating",
    .all [.fact "commencementDayDiffersFromPublication", .fact "powerExercisedAfterGazettal",
          .neg (.fact "relevantProvisionInOperation")], .fact "necessaryToCommenceOrdinance"⟩,
  ⟨34, "34-laying", "Tabling authority", .duty,
    "Lay the instrument at the next LegCo sitting after gazettal",
    .both (.fact "subsidiaryLegislation") (.fact "gazetted"), outsideScrutiny⟩,
  ⟨34, "34-amend", "Legislative Council", .power,
    "Amend by resolution within the enabling power at a sitting during the ordinary or extended period",
    .all [.fact "laidAtLegCoUnder34", .fact "legCoSitting", .fact "subsidiaryLegislationOnOrderPaper",
          .fact "amendmentWithinMakingPower", .atLeast "daysAfterLayingSitting" 1,
          .either (.atMost "daysAfterLayingSitting" 28) scrutinyExtension],
    outsideScrutiny⟩,
  ⟨34, "34-effect", "Amendment by resolution", .status,
    "Operate from gazettal of the resolution while preserving earlier acts",
    .both (.fact "amendmentResolutionUnder34Passed") (.fact "resolutionGazetted"), .no⟩,
  ⟨34, "34-cross-session", "Scrutiny period", .status,
    "Expire the day after the second qualifying sitting of the next session",
    .both (.fact "laidAtLegCoUnder34") crossSession, outsideScrutiny⟩,
  ⟨34, "34-ordinary-extension", "Legislative Council", .power,
    "Extend by resolution to the first qualifying sitting at least 21 days after ordinary expiry",
    .all [.fact "laidAtLegCoUnder34", .fact "beforeOrdinaryExpiry", .neg crossSession,
          .fact "extensionResolutionSpecifiesInstrument"],
    outsideScrutiny⟩,
  ⟨34, "34-session-extension", "Legislative Council", .power,
    "Extend by resolution to the first qualifying sitting at least 21 days after the second sitting",
    .all [.fact "laidAtLegCoUnder34", crossSession, .fact "beforeCrossSessionExpiry",
          .fact "extensionResolutionSpecifiesInstrument"], outsideScrutiny⟩,
  ⟨34, "34-resolution-publication", "Publishing authority", .duty,
    "Gazette the resolution within 14 days of passage", .fact "resolutionPassedUnder34",
    .fact "chiefExecutiveAllowsFurtherPeriod"⟩,
  ⟨34, "34-longer-publication", "Publishing authority", .duty,
    "Gazette the resolution within the longer period allowed for that case",
    .both (.fact "resolutionPassedUnder34") (.fact "chiefExecutiveAllowsFurtherPeriod"), .no⟩,
  ⟨34, "34-sitting", "Interpreter", .definition,
    "Count the start day of a sitting for time calculations", .fact "legCoSitting",
    .neg (.fact "subsidiaryLegislationOnOrderPaper")⟩,
  ⟨35, "35-submit", "Subsidiary legislator", .duty,
    "Submit the instrument to the designated approving body",
    .either (.fact "legCoApprovalRequired") (.fact "otherAuthorityApprovalRequired"), .no⟩,
  ⟨35, "35-resolution", "Legislative Council", .power,
    "Amend any or all of the submitted instrument by resolution", .fact "legCoApprovalRequired", .no⟩,
  ⟨35, "35-order", "Other approving authority", .power,
    "Amend any or all of the submitted instrument by order", .fact "otherAuthorityApprovalRequired", .no⟩,
  ⟨36, "36-continuation", "Existing subsidiary provision", .status,
    "Continue with the effect of legislation made under the replacement Ordinance",
    retainedInstrument, .fact "inconsistentWithRepealingOrdinance"⟩,
  ⟨36, "36-amendment", "Authorised maker", .power,
    "Amend the continued legislation as under the replacement Ordinance",
    retainedInstrument, .fact "inconsistentWithRepealingOrdinance"⟩,
  ⟨37, "37-form-variation", "Prescribed form", .status,
    "Avoid invalidity on account of the deviation alone", .fact "deviationFromPrescribedForm",
    .fact "deviationAffectsSubstance"⟩,
  ⟨37, "37-language", "Form user", .power,
    "Print and use either language alone or any combination of both",
    .fact "formPrescribedInBothLanguagesInOrdinance", .no⟩,
  ⟨37, "37a-further-amendment", "Person empowered to make the subsidiary legislation", .power,
    "Retain amendment power despite past or present amendment by Ordinance, whoever made the instrument",
    .both (.fact "powerToMakeSubsidiaryLegislation") (.fact "amendedByOrdinance"), .no⟩,
  ⟨38, "38-conditions", "Interpreter", .principle,
    "Presume fulfilment of statutory preconditions for exercising the power",
    .all [.fact "powerConferredByOrdinance", .fact "statutoryPreconditions",
          .fact "instrumentOrEvidenceStatesExerciseUnderEnablingOrdinance"], .no⟩,
  ⟨39, "39-repeat-power", "Power holder", .power,
    "Exercise the statutory power repeatedly as needed", .fact "occasionCallsForStatutoryPower", .no⟩,
  ⟨39, "39-repeat-duty", "Duty holder", .duty,
    "Perform the statutory duty whenever required", .fact "occasionCallsForStatutoryDuty", .no⟩,
  ⟨39, "39-incumbent-power", "Current public office holder", .power,
    "Exercise the statutory power attached to the office", .fact "powerConferredOnOfficeAsSuch", .no⟩,
  ⟨39, "39-incumbent-duty", "Current public office holder", .duty,
    "Perform the statutory duty attached to the office", .fact "dutyImposedOnOfficeAsSuch", .no⟩,

  -- Incidental powers, public office and delegation
  ⟨40, "40-necessary-powers", "Statutory power holder", .power,
    "Exercise ancillary powers reasonably needed to perform or enforce the authorised act",
    .both (.fact "statutoryPowerToDoOrEnforceAct") (.fact "ancillaryStepReasonablyNecessary"), .no⟩,
  ⟨40, "40-licensing", "Regulatory authority", .power,
    "Provide for licensing and prohibit acts that could evade the prohibition, control or regulation",
    .fact "statutoryPowerToProvideProhibitControlOrRegulate", .no⟩,
  ⟨40, "40-conditions", "Granting authority", .power,
    "Impose a reasonable condition on the grant",
    .all [permissionType, .fact "statutoryPowerToGrant", .fact "conditionReasonable"], .no⟩,
  ⟨40, "40-withdraw-approval", "Approving authority", .power,
    "Withdraw approval of the person or thing", .fact "statutoryPowerToApprovePersonOrThing", .no⟩,
  ⟨40, "40-directions", "Directing authority", .power,
    "Frame a direction as a prohibition", .fact "statutoryPowerToDirect", .no⟩,
  ⟨41, "41-discretion", "Issuing authority", .power,
    "Choose whether to grant or renew, including refusal",
    .both permissionType (.either (.fact "statutoryPowerToGrant") (.fact "statutoryPowerToRenew")), .no⟩,
  ⟨41, "41-appeal", "Applicant", .right,
    "Retain any statutory appeal against refusal despite the decision-maker's discretion",
    .all [permissionType, .fact "grantOrRenewalRefused", .fact "statutoryAppealAgainstRefusal"], .no⟩,
  ⟨42, "42-appointee", "Appointing authority", .power,
    "Remove, suspend, dismiss, revoke, reappoint or reinstate the appointee",
    .fact "personAppointedUnderStatutoryPowerOrDuty", missingAppointmentApproval⟩,
  ⟨42, "42-body", "Constituting authority", .power,
    "Revoke, dissolve, reappoint or re-establish the board or comparable body",
    .fact "bodyEstablishedUnderStatutoryPowerOrDuty", missingAppointmentApproval⟩,
  ⟨42, "42-term", "Appointing authority", .power,
    "Set the length of the appointment", .fact "personAppointedUnderStatutoryPowerOrDuty",
    missingAppointmentApproval⟩,
  ⟨43, "43-specified", "Public officer", .definition,
    "Count as the specified public officer for the relevant power or duty", specifiedOfficer, .no⟩,
  ⟨43, "43-delegate", "Specified public officer", .power,
    "Delegate the statutory function to another public officer or the current holder of a designated office",
    .all [specifiedOfficer, .fact "statutoryFunctionOfPublicOffice",
          .either (.fact "anotherPublicOfficer") (.fact "holderOfDesignatedOffice")], nonDelegable43⟩,
  ⟨43, "43-delegate-start", "Delegate", .status,
    "Take the delegated powers and duties immediately or on the specified date",
    .both (.fact "delegationUnder43Made")
      (.either (.neg (.fact "laterDateSpecified")) (.fact "specifiedDateReached")), nonDelegable43⟩,
  ⟨43, "43-presumption", "Interpreter", .principle,
    "Presume delegation when another public officer exercises the specified officer's statutory function",
    .both specifiedOfficer (.fact "anotherPublicOfficerPerformedStatutoryFunction"),
    .either nonDelegable43 (.fact "contraryToDelegationProved")⟩,
  ⟨44, "44-concurrent", "Delegator", .power,
    "Continue to exercise the delegated power or perform the delegated duty",
    .fact "delegationUnderStatute", .no⟩,
  ⟨44, "44-limits", "Delegator", .power,
    "Qualify, limit or attach conditions to delegation", .fact "statutoryDelegationPower", .no⟩,
  ⟨44, "44-approver", "Required approver", .power,
    "Qualify, limit or condition the delegation",
    .both (.fact "statutoryDelegationPower") (.fact "delegationNeedsApproval"), .no⟩,
  ⟨44, "44-designation", "Delegator", .power,
    "Delegate by name or designated office and amend the delegation",
    .fact "statutoryDelegationPower", .no⟩,
  ⟨44, "44-connected-duty", "Delegate", .status,
    "Receive the incidental or connected duty with the delegated power",
    .both (.fact "powerDelegated") (.fact "incidentalOrConnectedDuty"), .no⟩,
  ⟨44, "44-connected-power", "Delegate", .status,
    "Receive the incidental or connected power with the delegated duty",
    .both (.fact "dutyDelegated") (.fact "incidentalOrConnectedPower"), .no⟩,
  ⟨45, "45-legislation", "Chief Executive in Council", .power,
    "Take over the legislative function of an abolished or unfilled office",
    .both vacantOffice (.fact "makingSubsidiaryLegislation"), .no⟩,
  ⟨45, "45-other", "Other public office holder", .power,
    "Perform the displaced function as directed by Chief Executive order",
    .both vacantOffice (.fact "officeDirectedByCEOrder"), .fact "makingSubsidiaryLegislation"⟩,
  ⟨46, "46-change", "Holder of statutory instrument power", .power,
    "Amend, suspend or replace the instrument, register or other listed item",
    .fact "powerToMakeGrantIssueOrApproveListedItem", .no⟩,
  ⟨46, "46-withdrawal", "Approving authority", .power,
    "Withdraw approval of the item",
    .both (.fact "powerToMakeGrantIssueOrApproveListedItem") (.fact "itemApprovedUnderPower"), .no⟩,
  ⟨46, "46-duration", "Holder of statutory instrument power", .power,
    "Declare the item's commencement and operating period",
    .fact "powerToMakeGrantIssueOrApproveListedItem", .no⟩,
  ⟨47, "47-backdating", "Appointing authority", .power,
    "Declare the appointment effective from actual commencement of functions",
    .both (.fact "statutoryAppointment") (.fact "appointeeActuallyBeganFunctions"),
    .fact "actualStartBeforeEnablingOrdinance"⟩,
  ⟨47, "47a-establish", "Chief Executive", .power,
    "Establish an advisory or other body by gazetted order and appoint members",
    .fact "chiefExecutiveConsidersAppropriateInPublicInterest", .no⟩,
  ⟨47, "47a-procedure", "Chief Executive", .power,
    "Include terms of reference, appointments, departures, quorum and procedural matters in the order",
    .fact "orderEstablishesBodyUnder47A", .no⟩,
  ⟨48, "48-officers", "Appointer of board members", .power,
    "Appoint a chair, deputy chair, vice-chair and secretary",
    .fact "statutoryPowerToAppointBoardMembers", .no⟩,
  ⟨49, "49-designation", "Appointer of board members", .power,
    "Appoint a public officer to membership by official title",
    .fact "statutoryPowerToAppointBoardMembers", .no⟩,
  ⟨49, "49-incumbent", "Current office holder", .status,
    "Hold membership until the appointment ends", .fact "publicOfficeDesignatedAsBoardMember",
    .fact "appointmentRevokedOrEnded"⟩,
  ⟨50, "50-alternates", "Appointer of statutory body members", .power,
    "Appoint one or more qualified alternates",
    .both (.fact "statutoryPowerToAppointBoardMembers") (.fact "alternateQualified"), .no⟩,
  ⟨50, "50-attendance", "Appointed alternate", .power,
    "Attend a meeting in place of a member temporarily unable to attend",
    .both (.fact "alternateAppointed") (.fact "substantiveMemberTemporarilyCannotAttend"), .no⟩,
  ⟨50, "50-temporary", "Appointer of statutory body members", .power,
    "Appoint a qualified temporary replacement for a member unable to exercise functions",
    .all [.fact "statutoryPowerToAppointBoardMembers", .fact "replacementQualified",
          .fact "substantiveMemberCannotExerciseFunctions"], .no⟩,
  ⟨50, "50-membership", "Alternate or temporary appointee", .status,
    "Count as a member for every purpose while attending",
    .both (.either (.fact "alternateAppointed") (.fact "temporaryMemberAppointed"))
          (.fact "attendingMeeting"), .no⟩,
  ⟨51, "51-continuity", "Statutory body", .status,
    "Retain powers despite a vacancy, appointment or qualification defect, or minor convening irregularity",
    .both (.fact "statutoryBoardOrSimilarBody")
      (.any [.fact "membershipVacancy", .fact "apparentMemberAppointmentOrQualificationDefect",
            .fact "minorConveningIrregularity"]), .no⟩,
  ⟨52, "52-majority", "Majority of the group", .power,
    "Act in the group's name to exercise the power or perform the duty",
    .both collectiveBody (.majority "actingMembers" "groupSize"), .no⟩,
  ⟨52, "52-votes", "Chair or presiding member", .right,
    "Have a casting vote as well as an ordinary vote",
    .all [collectiveBody, .fact "groupAssembled", .fact "decisionByVote"], .no⟩,
  ⟨52, "52-signification", "Presiding or authorised person", .power,
    "Signify the group's exercise of power",
    .all [.fact "statutoryPowerVestedInGroup", .atLeast "groupSize" 3,
          .either (.fact "presidedAtExerciseOrAuthorisation") (.fact "groupAuthorisedSignification")], .no⟩,
  ⟨53, "53-seal", "Chair or member appointed by the chair", .duty,
    "Affix the common seal and authenticate it by the chair's or appointed member's signature",
    .both (.fact "statutoryBodyCorporateWithPerpetualSuccessionAndSeal")
          (.fact "documentRequiresCommonSeal"), .no⟩,
  ⟨54, "54-acting-officer", "Interpreter", .definition,
    "Include current lawful and appointed substitutes for all or part of the office's functions",
    .both (.fact "referenceToPublicOfficerOrOfficeByTitle")
      (.either (.fact "lawfullyDischargingFunctions") (.fact "appointedToActOrPerformDuties")), .no⟩,
  ⟨54, "54a-transfer", "Legislative Council", .power,
    "Transfer statutory powers or duties between public officers by resolution",
    .both (.fact "statutoryFunctionOfPublicOffice") (.fact "recipientIsAnotherPublicOfficer"), .no⟩,
  ⟨54, "54a-supplement", "Legislative Council", .power,
    "Include incidental, consequential or supplemental terms needed or expedient for the transfer",
    .fact "resolutionTransferringFunctions", .no⟩,
  ⟨54, "54a-proof", "Chief Secretary for Administration's certificate", .status,
    "Provide conclusive evidence of property transfer under the resolution",
    .both (.fact "propertyVestedImmediatelyBeforeResolutionEffective")
          (.fact "chiefSecretaryCertifiesTransferByResolution"), .no⟩,
  ⟨54, "54a-officer", "Interpreter", .definition,
    "Include a corporation formed to incorporate the current office holder as a public officer for section 54A",
    .fact "corporationIncorporatesIncumbent", .no⟩,
  ⟨55, "55-change", "Chief Secretary for Administration", .power,
    "Change a title by Gazette notice, including with retrospective effect",
    .any [.fact "publicOfficer", .fact "publicBody", .fact "personNamedInOrdinance"], .no⟩,
  ⟨55, "55-substitution", "Chief Secretary for Administration", .power,
    "Substitute the new title in related Ordinances and earlier instruments, contracts and proceedings",
    .fact "noticeChangingTitleUnder55", .no⟩,
  ⟨56, "56-appointment", "Appointing authority", .power,
    "Appoint by name or direct the current holder of a designated office",
    .fact "statutoryPowerToAppointForFunctions", .no⟩,
  ⟨56, "56-duration", "Named appointee or designated office holder", .status,
    "Have the powers and duties from appointment or a specified date until termination",
    .both (.fact "appointedByNameOrOfficeUnder56") (.fact "appointmentStartReached"),
    .fact "appointmentRevokedOrEnded"⟩,
  ⟨57, "57-substitution", "Chief Executive", .power,
    "By Gazette notice direct a named or designated public officer to act subject to stated qualifications",
    .both (.fact "statutoryFunctionOfPublicOffice")
      (.either (.fact "absenceOrInabilityPreventsFunction") (.fact "suchAbsenceOrInabilityAnticipated")), .no⟩,
  ⟨57, "57-backdating", "Chief Executive", .power,
    "Give a later direction effect from the onset of absence or incapacity",
    .both (.fact "statutoryFunctionOfPublicOffice") (.fact "absenceOrInabilityPreventsFunction"), .no⟩,
  ⟨57, "57-new-post", "Chief Executive", .power,
    "By Gazette notice assign all or part of the functions to the new post separately or jointly",
    .both (.fact "statutoryFunctionOfPublicOffice") (.fact "newGovernmentPostLaterCreated"), .no⟩,
  ⟨58, "58-successor", "Appointing authority", .power,
    "Appoint another holder to the same public office", .fact "incumbentOnLeavePendingDeparture", .no⟩,
  ⟨58, "58-overlap", "Latest appointee", .status,
    "Count as holder for statutory powers and duties",
    .both (.fact "overlapCausedByAppointmentUnder58") (.atLeast "holdersOfOffice" 2), .no⟩,
  ⟨59, "59-title", "Government contracting party", .status,
    "Be sufficiently identified by office without a personal name", governmentDocument, .no⟩,
  ⟨59, "59-party", "Chief Executive or public officer", .status,
    "Be a party as a continuing corporation sole for this purpose", governmentDocument, .no⟩,
  ⟨61, "61-omitted-title", "Government document", .status,
    "Keep section 59 available despite omission of the official title after signature",
    .both governmentDocument (.fact "officialTitleOmittedAfterSignature"), .no⟩,
  ⟨62, "62-chief-executive", "Schedule 6 public officer", .power,
    "Signify performance of a Chief Executive function by signature",
    .both (.fact "chiefExecutiveStatutoryFunction") (.fact "officerInSchedule6"),
    .fact "issuingProclamation"⟩,
  ⟨62, "62-council", "Clerk to the Executive Council", .power,
    "Signify performance of a Chief Executive in Council function by signature",
    .fact "chiefExecutiveInCouncilStatutoryFunction", .fact "issuingProclamation"⟩,
  ⟨62, "62-proclamation", "Chief Executive in Council", .procedure,
    "Make or issue proclamations only under the Chief Executive in Council's own hand",
    .fact "issuingProclamation", .no⟩,
  ⟨62, "62-schedule", "Chief Executive in Council", .power,
    "Amend Schedule 6 by gazetted order", .yes, .no⟩,
  ⟨63, "63-delegate", "Chief Executive", .power,
    "Delegate a statutory function to a named person or holder of a designated office",
    .both (.fact "chiefExecutiveStatutoryFunction")
      (.either (.fact "namedPerson") (.fact "holderOfDesignatedOffice")), nonDelegable63⟩,
  ⟨63, "63-delegate-start", "Chief Executive's delegate", .status,
    "Take powers and duties on delegation or from the specified date",
    .both (.fact "delegationUnder63Made")
      (.either (.neg (.fact "laterDateSpecified")) (.fact "specifiedDateReached")), nonDelegable63⟩,
  ⟨63, "63-presumption", "Interpreter", .principle,
    "Presume delegation to the public officer who performed the Chief Executive's statutory function",
    .both (.fact "chiefExecutiveStatutoryFunction") (.fact "publicOfficerPerformedFunction"),
    .either nonDelegable63 (.fact "contraryToDelegationProved")⟩,
  ⟨64, "64-rules", "Chief Executive in Council", .power,
    "Prescribe appeal and objection procedures", .yes, .no⟩,
  ⟨64, "64-procedure", "Appellant or objector", .procedure,
    "Use the rules made under section 64(2)",
    .fact "statutoryAppealOrObjectionToCEInCouncil", .no⟩,
  ⟨64, "64-high-court", "Applicant", .right,
    "Retain the alternative of applying for an otherwise available High Court order",
    .both (.fact "statutoryAppealOrObjectionToCEInCouncil") (.fact "highCourtApplicationOtherwiseLies"),
    .fact "proceedingsAgainstCEInCouncilConcerningThatAppealOrObjection"⟩,
  ⟨64, "64-proceedings", "Applicant", .prohibition,
    "Take order proceedings against the Chief Executive in Council concerning that appeal or related steps",
    .both (.fact "statutoryAppealOrObjectionToCEInCouncil")
          (.fact "proceedingsAgainstCEInCouncilConcerningThatAppealOrObjection"), .no⟩,
  ⟨64, "64-capacity", "Chief Executive in Council", .status,
    "Consider statutory and other appeals or objections in an executive or administrative capacity",
    .fact "consideringAnyAppealOrObjectionToCEInCouncil", .no⟩,
  ⟨64, "64-materials", "Chief Executive in Council", .power,
    "Exercise discretion over evidence, material, information and advice considered",
    .fact "consideringAnyAppealOrObjectionToCEInCouncil", .no⟩,
  ⟨64, "64-disposition", "Chief Executive in Council", .power,
    "Affirm, vary, reverse or replace the decision or make another suitable order",
    .both (.fact "consideringAnyAppealOrObjectionToCEInCouncil")
          (.fact "challengesDecisionByPersonOfficerOrPublicBody"), .no⟩,
  ⟨66, "66-state", "Ordinance", .status,
    "Leave State rights intact and the State unbound regardless of enactment date",
    .fact "ordinance", .either (.fact "stateExpresslyBound") (.fact "stateBoundByNecessaryImplication")⟩,
  ⟨66, "66-continuity", "Section 2A(2)(c)", .status,
    "Remain unaffected before, during and after the 1998 substitution of section 66", .yes, .no⟩,

  -- Time, process and national laws
  ⟨67, "67-local-time", "Interpreter", .principle,
    "Use Hong Kong Time for expressions of time in legislation",
    .fact "statutoryTimeExpression", technicalTime⟩,
  ⟨67, "67-offset", "Hong Kong Time", .definition,
    "Use eight hours ahead of Universal Standard Time",
    .fact "generalHongKongTime",
    .either (.fact "otherOffsetByLegCoUnder67") (.fact "otherOffsetByLegCoUnderCap264s16")⟩,
  ⟨67, "67-resolution", "Legislative Council", .power,
    "Set a different advance by resolution for all or part of a year", .yes, .no⟩,
  ⟨67, "67-technical-use", "Interpreter", .principle,
    "Leave use of Universal Standard Time and related document construction unaffected", technicalTime, .no⟩,
  ⟨69, "69-morning", "Interpreter", .definition,
    "Treat a.m. as midnight to the next noon", .fact "amExpression", .no⟩,
  ⟨69, "69-afternoon", "Interpreter", .definition,
    "Treat p.m. as noon to the next midnight", .fact "pmExpression", .no⟩,
  ⟨69, "69-consecutive", "Interpreter", .principle,
    "Treat joined time expressions as a continuous period",
    .either (.fact "pairedAmPmExpressionsForSpecifiedHour")
            (.fact "amPmJoinedWithSunriseOrSunset"), .no⟩,
  ⟨70, "70-delay", "Person required to act", .duty,
    "Act without unreasonable delay whenever the occasion arises",
    .fact "occasionForRequiredAct", .fact "timePrescribedOrAllowed"⟩,
  ⟨71, "71-first-day", "Time calculator", .procedure,
    "Exclude the day of the event or act that starts the period of days",
    .fact "periodOfDaysFromEventOrAct", .no⟩,
  ⟨71, "71-last-day", "Time calculator", .procedure,
    "Extend a period through the next day free of the specified holidays and warnings",
    .both (.fact "periodLastDay") holidayOrWarning, .fact "atListedCourtOffice"⟩,
  ⟨71, "71-specified-day", "Time calculator", .procedure,
    "Treat performance on the next day free of the specified holidays and warnings as timely",
    .both (.fact "actOrProceedingOnSpecifiedDay") holidayOrWarning, .fact "atListedCourtOffice"⟩,
  ⟨71, "71-short-period", "Time calculator", .procedure,
    "Skip this holiday or warning day when counting a period of at most six days",
    .all [.fact "actOrProceedingWithinPeriod", .atLeast "periodDays" 1,
          .atMost "periodDays" 6, holidayOrWarning],
    .fact "atListedCourtOffice"⟩,
  ⟨71, "71-court-last", "Time calculator", .procedure,
    "Extend the period through the next day that is not a closure day for this court office",
    .all [.fact "atListedCourtOffice", .fact "actOrProceedingWithinPeriod",
          .fact "periodLastDay", courtClosure], .no⟩,
  ⟨71, "71-court-specified", "Time calculator", .procedure,
    "Count performance on the next non-closure day at that office as timely",
    .all [.fact "atListedCourtOffice", .fact "actOrProceedingOnSpecifiedDay", courtClosure], .no⟩,
  ⟨71, "71-court-short", "Time calculator", .procedure,
    "Skip this court office closure day when counting a period of at most seven days",
    .all [.fact "atListedCourtOffice", .fact "actOrProceedingWithinPeriod",
          .atLeast "periodDays" 1, .atMost "periodDays" 7, courtClosure], .no⟩,
  ⟨72, "72-late-application", "Court or other empowered authority", .power,
    "Exercise the existing extension power despite a late application",
    .all [.fact "timePrescribedByOrdinance", .fact "statutoryExtensionPower",
          .fact "extensionApplicationAfterExpiry"], .no⟩,
  ⟨73, "73-distance", "Person measuring distance", .procedure,
    "Measure the direct horizontal distance", .fact "distanceForStatutoryPurpose", .no⟩,
  ⟨74, "74-time", "Competent authority", .power,
    "Issue, serve or execute process or carry out arrest, search or seizure at any hour including holidays",
    .either (.fact "otherwiseAuthorisedProcess") (.fact "otherwiseAuthorisedArrestSearchOrSeizure"), .no⟩,
  ⟨75, "75-notice", "Court", .duty,
    "Take judicial notice of the applicable national law", .fact "nationalLawAppliesInHK", .no⟩,
  ⟨75, "75-adapt", "Interpreter", .duty,
    "Make modifications needed for Hong Kong circumstances when reading the national law",
    .both (.fact "nationalLawAppliesInHK") (.fact "localAdaptationNecessary"), .no⟩,
  ⟨76, "76-national-law-citation", "Person citing legislation", .power,
    "Cite the full name with adopting body and date, promulgation reference or central application order",
    .all [.fact "nationalLawAppliesInHK", .fact "fullNameGiven",
          .any [.both (.fact "adoptingOrApprovingBodyGiven") (.fact "adoptionOrApprovalDateGiven"),
                .fact "promulgatingGazetteOrInstrumentCited", .fact "centralApplicationOrderCited"]], .no⟩,
  ⟨78, "78-subordinate-instrument", "Interpreter", .principle,
    "Include the implementing instrument in a reference to the national law",
    .all [.fact "referenceToNationalLawApplyingInHK", .fact "instrumentMadeUnderThatNationalLaw",
          .fact "instrumentHasLegislativeEffectInHK"], .no⟩,
  ⟨80, "80-national-copy", "National law copy", .status,
    "Presume authenticity as of publication or printing",
    .both (.fact "nationalLawAppliesInHK")
      (.any [.fact "copyInGazette", .fact "purportsGovernmentPrinterCopy",
            .fact "inApparentlyAuthorisedPrintedCollection"]), .fact "inauthenticityProved"⟩,
  ⟨80, "80a-cessation", "Interpreter", .principle,
    "Apply section 23 to cessation of local application of all or part of a national law",
    .fact "lawEndsNationalLawApplicationInWholeOrPart", contrary80A⟩,

  -- Journalistic material. Findings used by a judge are supplied for this application.
  ⟨81, "81-premises", "Interpreter", .definition,
    "Include any place, including transport, tents and movable structures, within premises in this Part",
    .fact "placeForJournalisticMaterialPart", .fact "contextRequiresDifferentPremisesMeaning"⟩,
  ⟨82, "82-material", "Interpreter", .definition,
    "Treat material in the acquirer's or creator's possession as journalistic material for this Part",
    .both (.fact "personPossessesMaterial")
      (.any [.fact "personAcquiredForJournalism", .fact "personCreatedForJournalism",
            journalisticSource]), .no⟩,
  ⟨82, "82-recipient", "Recipient", .status,
    "Count as having acquired the material for journalism", journalisticSource, .no⟩,
  ⟨83, "83-entry-limit", "Interpreter", .principle,
    "Do not derive entry for this journalistic-material purpose from a general power or warrant provision",
    .both (.fact "generalStatutoryEntrySearchOrSeizureProvision")
          (.fact "entryAimsToFindOrSeizeKnownOrSuspectedJournalisticMaterial"),
    .fact "expressProvisionToContrary"⟩,
  ⟨84, "84-apply", "Potential holder of the underlying power", .power,
    "Seek a production or access order from a Court of First Instance or District Court judge",
    mediaApplication, .no⟩,
  ⟨84, "84-inter-partes", "Production order applicant", .procedure,
    "Make the application between the parties", .fact "productionApplicationUnder84", .no⟩,
  ⟨84, "84-order", "Judge", .power,
    "Order the apparent possessor to produce the material for removal or allow access",
    .all [mediaApplication, mediaCourt, .fact "productionApplicationUnder84", .fact "interPartes",
          grounds84a, .fact "underlyingAuthorityButFor83", alternatives84c, publicInterest84di,
          .fact "holdersCircumstancesConsidered"], .no⟩,
  ⟨84, "84-ordinary-time", "Person ordered to comply", .duty,
    "Comply by the end of seven days from the order date",
    .fact "orderUnder84", .fact "longerPeriodSpecifiedInOrder"⟩,
  ⟨84, "84-longer-time", "Person ordered to comply", .duty,
    "Comply by the end of the longer period in the order",
    .both (.fact "orderUnder84") (.fact "longerPeriodSpecifiedInOrder"), .no⟩,
  ⟨84, "84-noncompliance", "Person subject to order", .status,
    "Face the statutory offence provision with level 6 fine and one year's imprisonment",
    .both (.fact "orderUnder84") (.fact "failedToComplyWithOrder"), .fact "reasonableCause"⟩,
  ⟨85, "85-application", "Potential holder of the underlying power", .power,
    "Apply to a Court of First Instance or District Court judge for a warrant",
    mediaApplication, .neg (.fact "approvedBySchedule7DirectorateDisciplinedOfficer")⟩,
  ⟨85, "85-warrant", "Judge", .power,
    "Issue a warrant within the scope of the underlying power",
    .all [mediaApplication, mediaCourt, .fact "warrantApplicationUnder85",
          .fact "approvedBySchedule7DirectorateDisciplinedOfficer",
          .either (.all [grounds84a, alternatives84c, publicInterest84di, furtherCondition85])
                  (.fact "judgeSatisfiedRelatedProductionOrderNotCompliedWith")],
    .fact "scopeExceedsUnderlyingAuthorityButFor83"⟩,
  ⟨85, "85-scope", "Warrant", .prohibition,
    "Authorise anything beyond the underlying statutory authority apart from section 83",
    .fact "warrantUnder85", .no⟩,
  ⟨85, "85-seal", "Warrant issuer", .duty,
    "Require immediate sealing on seizure and retention under seal pending section 87",
    .fact "warrantUnder85", .fact "judgeFindsRiskOfSeriousPrejudiceWithoutImmediateAccess"⟩,
  ⟨85, "85-limits", "Warrant holder", .principle,
    "Limit entry measures to necessity and seizure to material within the pre-existing legal power",
    .fact "warrantUnder85", .no⟩,
  ⟨85, "85-detention", "Warrant holder", .power,
    "Detain only for a reasonable period under the statutory conditions",
    .all [.fact "warrantUnder85", .fact "personFoundOnPremises",
          .fact "mayPossessOrControlRelevantMaterial", .fact "absenceOfDetentionMayPrejudiceSearch",
          .fact "proposedPeriodReasonable"], .no⟩,
  ⟨86, "86-contents", "Warrant issuer", .duty,
    "Name applicant and court and set out sealing terms, return rights, time and consequences of inaction",
    ordinaryWarrant, .no⟩,
  ⟨86, "86-occupier", "Person executing or attempting execution", .duty,
    "Give the occupier a copy", .both ordinaryWarrant (.fact "occupierPresent"), .no⟩,
  ⟨86, "86-other-person", "Person executing or attempting execution", .duty,
    "Give a copy to the person apparently in charge",
    .all [ordinaryWarrant, .neg (.fact "occupierPresent"), .fact "otherPersonApparentlyInCharge"], .no⟩,
  ⟨86, "86-leave-copy", "Person executing or attempting execution", .duty,
    "Leave a copy prominently at the premises",
    .all [ordinaryWarrant, .neg (.fact "occupierPresent"),
          .neg (.fact "otherPersonApparentlyInCharge")], .no⟩,
  ⟨86, "86-endorsement", "Person executing warrant", .duty,
    "Endorse details of the material on the warrant and return the warrant to the issuing court",
    .both ordinaryWarrant (.fact "materialSeizedRequiringSealedRetention"), .no⟩,
  ⟨87, "87-application", "Person affected or claiming ownership", .right,
    "Apply to the issuing court for immediate return within the three-day period",
    .all [protectedSeizure, .either (.fact "personFromWhomSeized") (.fact "claimsOwnership"),
          .atMost "countedDaysSinceSeizure" 3], .no⟩,
  ⟨87, "87-return", "Judge", .duty,
    "Order immediate return to the person from whom the material was taken",
    .both protectedSeizure (.fact "returnApplicationUnder87"),
    .either (.fact "judgeSatisfiedInvestigativeUseInPublicInterest")
            (.fact "judgeConsidersOrderAgainstPublicInterestUnder89")⟩,
  ⟨87, "87-circumstances", "Judge", .duty,
    "Consider among other matters how the material was held when seized",
    .fact "returnApplicationUnder87", .no⟩,
  ⟨87, "87-unseal", "Material custodian", .power,
    "Unseal when return was refused or no timely application was made",
    .both protectedSeizure
      (.either (.fact "returnApplicationRefused")
        (.both (.fact "returnPeriodExpired") (.neg (.fact "timelyReturnApplication")))), .no⟩,
  ⟨87, "87-examination", "Judge", .power,
    "Require production by the person who seized the material for judicial inspection",
    .fact "returnApplicationUnder87", .no⟩,
  ⟨87, "87-inter-partes", "Return applicant", .procedure,
    "Apply between the parties", .fact "returnApplicationUnder87", .no⟩,
  ⟨88, "88-production", "Person subject to production order", .duty,
    "Produce computer information in a visible, legible and removable form",
    .both (.fact "computerInformation") (.fact "productionUnder84a"), .no⟩,
  ⟨88, "88-access", "Person subject to access order", .duty,
    "Allow access to computer information in visible and legible form",
    .both (.fact "computerInformation") (.fact "accessUnder84b"), .no⟩,
  ⟨88, "88-notice", "Applicant", .power,
    "Serve by delivery, leaving at the proper address or sending a registered letter",
    .fact "noticeOfProductionApplication", .no⟩,
  ⟨88, "88-corporation", "Applicant", .power,
    "Serve a corporation through an officer within Cap. 622 section 2(1)",
    .both (.fact "noticeOfProductionApplication") (.fact "corporateRecipient"), .no⟩,
  ⟨88, "88-partnership", "Applicant", .power,
    "Serve a partnership through a partner",
    .both (.fact "noticeOfProductionApplication") (.fact "partnershipRecipient"), .no⟩,
  ⟨88, "88-officer-address", "Interpreter", .definition,
    "Use the corporation's registered or principal office for its officer",
    .fact "corporateOfficerForSection84", .no⟩,
  ⟨88, "88-partner-address", "Interpreter", .definition,
    "Use the firm's principal office for its partner", .fact "partnerForSection84", .no⟩,
  ⟨88, "88-other-address", "Interpreter", .definition,
    "Use the person's last known address for other recipients", .fact "noticeOfProductionApplication",
    .either (.fact "corporateOfficerForSection84") (.fact "partnerForSection84")⟩,
  ⟨88, "88-preservation", "Person served", .prohibition,
    "Conceal, destroy, alter or dispose of the material in the application",
    .fact "noticeOfProductionApplicationServed", preservationExceptions⟩,
  ⟨88, "88-knowing-breach", "Person served", .status,
    "Face the statutory offence provision with level 6 fine and one year's imprisonment",
    .all [.fact "noticeOfProductionApplicationServed", .fact "materialConcealedDestroyedAlteredOrDisposed",
          .fact "knowingConduct"], preservationExceptions⟩,
  ⟨89, "89-costs", "Judge", .power,
    "Decide costs of an application and acts under the order",
    .fact "applicationOrOrderInJournalisticMaterialPart", .no⟩,
  ⟨89, "89-public-interest", "Judge", .status,
    "Have no obligation under this Part to make an order considered against the public interest",
    .fact "judgeConsidersOrderAgainstPublicInterestUnder89", .no⟩,
  ⟨89, "89-open-court", "Court", .procedure,
    "Hear proceedings between parties in open court",
    .both (.fact "proceedingsInJournalisticMaterialPart") (.fact "interPartes"),
    .fact "judgeDirectsOtherwise"⟩,
  ⟨89, "89-court-rules", "Court rule maker", .power,
    "Prescribe practice and procedure for proceedings in this Part", .yes, .no⟩,
  ⟨90, "90-officers", "Chief Executive in Council", .power,
    "Change the directorate disciplined officers listed in Schedule 7 by gazetted order", .yes, .no⟩,

  -- Evidence, increases of fines and schedules
  ⟨98, "98-ordinance", "Copy of an Ordinance", .status,
    "Count as authentic at publication", .both (.fact "ordinanceCopy") (.fact "copyInGazette"), .no⟩,
  ⟨98, "98-other-instrument", "Court", .duty,
    "Admit the produced copy as prima facie evidence without more proof",
    .both (.fact "otherInstrumentCopyProduced")
      (.either (.fact "copyInGazette") (.fact "purportsGovernmentPrinterCopy")), .no⟩,
  ⟨100, "100a-increase", "Legislative Council", .power,
    "By resolution increase an Ordinance's specified fine or its specified amount for subsidiary rules",
    .either (.fact "fineSpecifiedInOrdinance") (.fact "ordinanceSpecifiesPrescribableFine"), .no⟩,
  ⟨100, "100a-form", "Legislative Council", .power,
    "Express the increase in money or by a fine level from Cap. 221 Schedule 8",
    .fact "fineIncreaseResolution", .no⟩,
  ⟨100, "100a-supplement", "Legislative Council", .power,
    "Include supporting incidental, consequential or supplemental terms",
    .both (.fact "fineIncreaseResolution") (.fact "necessaryOrExpedientForResolution"), .no⟩,
  ⟨101, "101-schedules", "Chief Executive in Council", .power,
    "Amend Cap. 1 schedules by Gazette notice", .fact "existingCap1Schedule",
    .either (.equalTo "scheduleBaseNumber" 1) (.equalTo "scheduleBaseNumber" 9)⟩,
  ⟨102, "102-amend", "Secretary for Justice", .power,
    "Amend Schedule 1 by Gazette notice", .equalTo "scheduleBaseNumber" 1, .no⟩,
  ⟨102, "102-repeal", "Secretary for Justice", .power,
    "Repeal provisions of Schedule 9 by Gazette notice", .equalTo "scheduleBaseNumber" 9, .no⟩
]

namespace InterpretationExamples

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

/-- A positive finding of contrary intention blocks engagement for *any*
contextual default regardless of the content of its local exception. -/
theorem contextual_veto (r : Rule) (w : World)
    (h : unique? w.facts "contraryIntention" = some true) :
    (sectionTwo r).eval w ≠ .engaged := by
  intro he
  have he' := ((engaged_iff _ _).mp he).2
  simp [sectionTwo, Guard.eval, h, disj] at he'

/-- A recorded assessment for this particular provision and context. -/
def ordinary (facts : List (String × Bool)) (numbers : List (String × Nat) := []) : World :=
  { facts := ("contraryIntention", false) :: facts, numbers := numbers }

theorem context_is_not_optional :
    run interpretation 15 "15-amendments"
      { facts := [("ordinanceRefersToAnotherOrdinance", true)] } = some .unknown ∧
    run interpretation 15 "15-amendments"
      { facts := [("ordinanceRefersToAnotherOrdinance", true), ("contraryIntention", true)] } =
        some .excluded ∧
    run interpretation 15 "15-amendments"
      (ordinary [("ordinanceRefersToAnotherOrdinance", true)]) = some .engaged := by
  decide +kernel

def posted : World :=
  ordinary [("postalServiceRequired", true), ("correctlyAddressed", true),
            ("lastKnownPostalAddress", true), ("postagePrepaid", true),
            ("dispatchedBySpecifiedPostalMethod", true), ("contraryDeliveryTimeProved", true)]

theorem service_and_timing :
    run interpretation 8 "8-service" posted = some .engaged ∧
    run interpretation 8 "8-time" posted = some .excluded := by
  decide +kernel

def comparison (further : List (String × Bool)) : World :=
  ordinary ([("enactedInBothOfficialLanguages", true),
             ("comparisonShowsDifferentMeaning", true)] ++ further)

theorem reconciliation :
    run interpretation 10 "10b-authenticity" (comparison []) = some .engaged ∧
    run interpretation 10 "10b-reconcile" (comparison []) = some .unknown ∧
    run interpretation 10 "10b-reconcile"
      (comparison [("ordinaryInterpretationLeavesDifference", false)]) = some .outside ∧
    run interpretation 10 "10b-reconcile"
      (comparison [("ordinaryInterpretationLeavesDifference", true)]) = some .engaged := by
  decide +kernel

theorem repeal_and_reenactment :
    run interpretation 15 "15-reenactment"
      (ordinary [("anotherOrdinanceRefersToFormerProvision", true), ("formerProvisionRepealed", true),
                 ("formerProvisionReenactedByRepealingOrdinance", false)]) = some .outside ∧
    run interpretation 15 "15-reenactment"
      (ordinary [("anotherOrdinanceRefersToFormerProvision", true), ("formerProvisionRepealed", true),
                 ("formerProvisionReenactedByRepealingOrdinance", true)]) = some .engaged ∧
    run interpretation 23 "23-accrual"
      (ordinary [("ordinanceRepealsAnotherInWholeOrPart", true),
                 ("interestUnderAffectedEnactment", true), ("rightAcquiredOrAccrued", true)]) =
        some .engaged ∧
    run interpretation 23 "23-proceedings"
      (ordinary [("ordinanceExpiredOrLapsed", true), ("interestUnderAffectedEnactment", true),
                 ("liabilityIncurred", true), ("investigationProceedingOrRemedyForThatInterest", true)]) =
        some .engaged := by
  decide +kernel

theorem restoration_overrides_default :
    let restored := ordinary [("invalidatedUnderBasicLaw17", true),
                              ("priorOrdinanceRepealedOrAmendedByInvalidOne", true),
                              ("absentOrNotInForceAtRepeal", true)]
    run interpretation 21 "21-restore" restored = some .engaged ∧
    run interpretation 23 "23-no-revival" restored = some .excluded ∧
    run interpretation 23 "23-no-revival"
      (ordinary [("invalidatedUnderBasicLaw17", false), ("absentOrNotInForceAtRepeal", true),
                 ("ordinanceRepealsAnotherInWholeOrPart", true)]) = some .engaged := by
  decide +kernel

theorem savings_require_a_link :
    run interpretation 23 "23-accrual"
      (ordinary [("ordinanceExpiredOrLapsed", true), ("interestUnderAffectedEnactment", false),
                 ("rightAcquiredOrAccrued", true)]) = some .outside ∧
    run interpretation 23 "23-proceedings"
      (ordinary [("ordinanceExpiredOrLapsed", true), ("interestUnderAffectedEnactment", true),
                 ("rightAcquiredOrAccrued", true), ("investigationProceedingOrRemedyForThatInterest", false),
                 ("offenceAgainstAffectedEnactment", false),
                 ("investigationProceedingOrRemedyForThatSanction", true)]) = some .outside ∧
    run interpretation 23 "23-proceedings"
      (ordinary [("ordinanceExpiredOrLapsed", true), ("offenceAgainstAffectedEnactment", true),
                 ("penaltyIncurredForThatOffence", true),
                 ("investigationProceedingOrRemedyForThatSanction", true)]) = some .engaged := by
  decide +kernel

theorem numbered_reference :
    run interpretation 31 "31-local-provision"
      (ordinary [("subsidiaryProvisionByNumberOrLetter", true),
                 ("otherSubsidiaryTitleOrShortTitleGiven", false),
                 ("ordinanceTitleOrShortTitleGiven", false)]) = some .engaged ∧
    run interpretation 31 "31-local-provision"
      (ordinary [("subsidiaryProvisionByNumberOrLetter", true),
                 ("ordinanceTitleOrShortTitleGiven", true)]) = some .excluded ∧
    run interpretation 31 "31-parent-reference"
      (ordinary [("subsidiaryRefersToTheOrdinance", true)]) = some .engaged := by
  decide +kernel

def penalty (fine months : Nat) : World :=
  ordinary [("powerToMakeSubsidiaryLegislation", true), ("summaryOffenceForBreach", true)]
           [("proposedFineHKD", fine), ("proposedPrisonMonths", months)]

theorem enabling_limits :
    run interpretation 28 "28-summary-penalty" (penalty 5000 6) = some .engaged ∧
    run interpretation 28 "28-summary-penalty" (penalty 5001 0) = some .outside ∧
    run interpretation 28 "28-summary-penalty" (penalty 0 7) = some .outside := by
  decide +kernel

def scrutiny (days : Nat) (extended : Bool) (sitting specified : Bool := true) : World :=
  ordinary [("laidAtLegCoUnder34", true), ("legCoSitting", sitting),
            ("subsidiaryLegislationOnOrderPaper", true),
            ("amendmentWithinMakingPower", true), ("legCoResolution", false),
            ("section34DisappliedBySpecificProvision", false),
            ("withinAutomaticCrossSessionExtension", false), ("extensionResolutionPassedInTime", extended),
            ("extensionResolutionSpecifiesInstrument", specified),
            ("withinPeriodExtendedByResolution", extended)] [("daysAfterLayingSitting", days)]

theorem scrutiny_period :
    run interpretation 34 "34-amend" (scrutiny 0 false) = some .outside ∧
    run interpretation 34 "34-amend" (scrutiny 1 false) = some .engaged ∧
    run interpretation 34 "34-amend" (scrutiny 1 false false) = some .outside ∧
    run interpretation 34 "34-amend" (scrutiny 28 false) = some .engaged ∧
    run interpretation 34 "34-amend" (scrutiny 29 false) = some .outside ∧
    run interpretation 34 "34-amend" (scrutiny 29 true true false) = some .outside ∧
    run interpretation 34 "34-amend" (scrutiny 29 true) = some .engaged := by
  decide +kernel

def replaced (conflict : Bool) : World :=
  ordinary [("ordinanceRepealsAnotherInWholeOrPart", true),
            ("formerOrdinanceReenactedByRepealingOrdinance", true),
            ("subsidiaryUnderFormerOrdinance", true), ("inForceWhenRepealingLawCommenced", true),
            ("inconsistentWithRepealingOrdinance", conflict)]

theorem continuity_depends_on_consistency :
    run interpretation 36 "36-continuation" (replaced false) = some .engaged ∧
    run interpretation 36 "36-continuation"
      (ordinary [("ordinanceRepealsAnotherInWholeOrPart", true),
                 ("formerOrdinanceReenactedByRepealingOrdinance", false),
                 ("substituteProvisionsMadeByRepealingOrdinance", false),
                 ("subsidiaryUnderFormerOrdinance", true), ("inForceWhenRepealingLawCommenced", true),
                 ("inconsistentWithRepealingOrdinance", false)]) = some .outside ∧
    run interpretation 36 "36-amendment" (replaced true) = some .excluded := by
  decide +kernel

theorem delegations :
    run interpretation 43 "43-delegate"
      (ordinary [("currentOfficeHolder", true), ("officeGazettedGenerallyByCEInCouncil", true),
                 ("statutoryFunctionOfPublicOffice", true), ("anotherPublicOfficer", true),
                 ("hearingAnAppeal", true)]) = some .excluded ∧
    run interpretation 63 "63-delegate"
      (ordinary [("chiefExecutiveStatutoryFunction", true), ("namedPerson", true),
                 ("issuingProclamation", true)]) = some .excluded := by
  decide +kernel

def collective (size count : Nat) : World :=
  ordinary [("powerOrDutyConferredOnGroup", true)] [("groupSize", size), ("actingMembers", count)]

theorem majority_of_group :
    run interpretation 52 "52-majority" (collective 2 2) = some .outside ∧
    run interpretation 52 "52-majority" (collective 3 2) = some .engaged ∧
    run interpretation 52 "52-majority" (collective 4 2) = some .outside ∧
    run interpretation 52 "52-majority" (collective 3 4) = some .unknown ∧
    run interpretation 52 "52-signification"
      (ordinary [("powerOrDutyConferredOnGroup", true), ("statutoryPowerVestedInGroup", false),
                 ("groupAuthorisedSignification", true)] [("groupSize", 3)]) = some .outside := by
  decide +kernel

def holiday (court : Bool) (days : Nat) : World :=
  ordinary [("publicHoliday", true), ("atListedCourtOffice", court),
            ("actOrProceedingWithinPeriod", true)] [("periodDays", days)]

theorem different_short_periods :
    run interpretation 71 "71-short-period" (holiday false 0) = some .outside ∧
    run interpretation 71 "71-court-short" (holiday true 0) = some .outside ∧
    run interpretation 71 "71-short-period" (holiday false 6) = some .engaged ∧
    run interpretation 71 "71-short-period" (holiday false 7) = some .outside ∧
    run interpretation 71 "71-short-period" (holiday true 6) = some .excluded ∧
    run interpretation 71 "71-court-short" (holiday true 7) = some .engaged ∧
    run interpretation 71 "71-court-short" (holiday true 8) = some .outside ∧
    run interpretation 71 "71-court-last"
      (ordinary [("atListedCourtOffice", true), ("publicHoliday", true), ("periodLastDay", true),
                 ("actOrProceedingWithinPeriod", false)]) = some .outside := by
  decide +kernel

theorem possession_matters :
    run interpretation 82 "82-material"
      (ordinary [("materialReceived", true), ("senderIntendsJournalisticUseByRecipient", true),
                 ("personPossessesMaterial", true)]) = some .engaged ∧
    run interpretation 82 "82-material"
      (ordinary [("personCreatedForJournalism", true), ("personPossessesMaterial", false)]) =
        some .outside := by
  decide +kernel

def mediaFacts (extra : List (String × Bool)) : World :=
  ordinary ([("actualOrPotentialPowerUnderProvisionWithin83", true),
             ("knownOrSuspectedJournalisticMaterial", true), ("districtCourtJudge", true),
             ("warrantApplicationUnder85", true),
             ("approvedBySchedule7DirectorateDisciplinedOfficer", true),
             ("scopeExceedsUnderlyingAuthorityButFor83", false)] ++ extra)

def independentGrounds : List (String × Bool) :=
  [("reasonableGroundsArrestableOffenceCommitted", true),
   ("reasonableGroundsSpecifiedPremisesContainSuspectedJournalisticMaterial", true),
   ("reasonableGroundsLikelyRelevantEvidence", true), ("otherMethodsTriedAndFailed", true),
   ("reasonableGroundsOrderInPublicInterest", true), ("likelyInvestigativeBenefitConsidered", true)]

/-- The cross-reference in 85(3)(a) selects specified limbs of 84(3).
Noncompliance is the distinct 85(3)(b) alternative. -/
theorem warrant_alternatives :
    run interpretation 85 "85-warrant" (mediaFacts independentGrounds) = some .unknown ∧
    run interpretation 85 "85-warrant"
      (mediaFacts (("entryPermissionContactImpracticable", true) :: independentGrounds)) =
        some .engaged ∧
    run interpretation 85 "85-warrant"
      (mediaFacts [("judgeSatisfiedRelatedProductionOrderNotCompliedWith", true)]) =
        some .engaged := by
  decide +kernel

def seized (days : Nat) (immediate : Bool) : World :=
  ordinary [("warrantUnder85", true), ("journalisticMaterialSeizedUnderWarrant", true),
            ("judgeFindsRiskOfSeriousPrejudiceWithoutImmediateAccess", immediate),
            ("claimsOwnership", true)] [("countedDaysSinceSeizure", days)]

theorem sealed_material :
    run interpretation 87 "87-application" (seized 3 false) = some .engaged ∧
    run interpretation 87 "87-application" (seized 4 false) = some .outside ∧
    run interpretation 85 "85-seal" (seized 1 true) = some .excluded ∧
    run interpretation 87 "87-application" (seized 1 true) = some .outside := by
  decide +kernel

theorem no_compulsory_return_against_public_interest :
    run interpretation 87 "87-return"
      (ordinary [("warrantUnder85", true), ("journalisticMaterialSeizedUnderWarrant", true),
                 ("judgeFindsRiskOfSeriousPrejudiceWithoutImmediateAccess", false),
                 ("returnApplicationUnder87", true),
                 ("judgeSatisfiedInvestigativeUseInPublicInterest", false),
                 ("judgeConsidersOrderAgainstPublicInterestUnder89", true)]) = some .excluded := by
  decide +kernel

theorem exceptional_schedules :
    run interpretation 101 "101-schedules"
      (ordinary [("existingCap1Schedule", true)] [("scheduleBaseNumber", 9)]) = some .excluded ∧
    run interpretation 102 "102-repeal" (ordinary [] [("scheduleBaseNumber", 9)]) = some .engaged ∧
    run interpretation 102 "102-amend" (ordinary [] [("scheduleBaseNumber", 9)]) = some .outside := by
  decide +kernel

end InterpretationExamples
end HKLaw.Charter
