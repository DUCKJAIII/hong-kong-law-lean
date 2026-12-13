import HKLaw.Charter

/-!
# Cap. 383 · Hong Kong Bill of Rights Ordinance

Ordinance sections and the articles set out in section 8 have distinct addresses.
Sources: https://www.elegislation.gov.hk/hk/cap383 and docs/BILL-RIGHTS.md.
A positive result on a prohibition engages a restraint on the public respondent.
The constitutional and statutory questions remain separate.
-/

namespace HKLaw.Charter

/-! ## Part I and Part III gates -/

/-- Section 7 tests the respondent, never the claimant's citizenship or status. -/
def billRespondent : Guard :=
  .any [.fact "government", .fact "publicAuthority", .fact "actingForGovernment",
        .fact "actingForPublicAuthority"]

private def s5Emergency : Guard :=
  .all [.fact "publicEmergency", .fact "officiallyProclaimed", .fact "threatensLifeOfNation",
        .fact "strictlyRequiredToThisExtent", .fact "measureAccordingToLaw"]

private def s5Exclusions : Guard :=
  .either (.fact "conflictWithApplicableInternationalDutyOtherThanICCPR")
          (.fact "discriminationSolelyOnRaceColourSexLanguageReligionOrSocialOrigin")

/-- Section 5(2)(c) protects only paragraphs (1) and (2) of Article 4.
The two numbers refer to the Bill, not to sections of the Ordinance. -/
private def protectedTarget : Guard :=
  .either (.any ([2, 3, 7, 12, 13, 15].map (Guard.equalTo "targetArticle")))
    (.both (.equalTo "targetArticle" 4)
      (.either (.equalTo "targetParagraph" 1) (.equalTo "targetParagraph" 2)))

private def knownTarget : Guard :=
  .all [.atLeast "targetArticle" 1, .atMost "targetArticle" 23,
    .either (.neg (.equalTo "targetArticle" 4))
      (.both (.atLeast "targetParagraph" 1) (.atMost "targetParagraph" 3))]

private def s6Proceedings : Guard :=
  .both (.fact "withinJurisdiction") (.either (.fact "actionForOrdinanceBreach")
    (.both (.fact "otherProceedings")
      (.either (.fact "relevantViolation") (.fact "relevantThreatenedViolation"))))

private def s9Service : Guard :=
  .all [.either (.fact "memberOfRelevantArmedForces") (.fact "servingWithRelevantArmedForces"),
        .fact "preserveServiceDiscipline"]

private def s9Custody : Guard :=
  .both (.fact "lawfullyDetainedInPenalEstablishment") (.fact "preserveCustodialDiscipline")

private def s9Restriction : Guard :=
  .all [.fact "disciplineRestriction", .fact "lawAuthorisesSpecificRestriction",
        .either s9Service s9Custody]

private def s10Accommodation : Guard :=
  .both (.fact "juvenileDetained")
    (.either (.fact "suitablePrisonFacilitiesLacking") (.fact "mixingMutuallyBeneficial"))

/-- Section 11 concerns the subject of the immigration decision. The person
raising the claim may be someone else. See Comilang, FACV 9 and 10 of 2018. -/
private def immigrationContext : Guard :=
  .all [.fact "immigrationLegislationInIssue",
        .neg (.fact "subjectHasRightToEnterAndRemain"),
        .any [.fact "entryControl", .fact "stayControl", .fact "departureControl"]]

private def s12Review : Guard :=
  .both (.fact "deportationDecision") (.neg (.fact "hasHongKongRightOfAbode"))

/-- The governing chapter includes the parent of relevant subsidiary legislation.
Dates are validated civil YYYYMMDD values supplied by the caller. -/
private def scheduleChapter : Guard :=
  .any ([115, 151, 200, 201, 204, 232].map (Guard.equalTo "governingChapter"))

private def firstYear : Guard :=
  .both (.atLeast "eventDate" 19910608) (.atMost "eventDate" 19920607)

private def secondYear : Guard :=
  .both (.atLeast "eventDate" 19920608) (.atMost "eventDate" 19930607)

private def coveredConduct : Guard :=
  .either (.fact "actUnderOrdinance")
    (.both (.fact "omissionUnderOrdinance")
      (.any [.fact "omissionAuthorised", .fact "omissionRequired", .fact "omissionDiscretionary"]))

private def originalSaving : Guard :=
  .all [scheduleChapter, .atMost "eventDate" 19920607, coveredConduct]

/-- A power to amend does not establish any actual extension. Each input
requires independent evidence of an effective amendment for this chapter. -/
private def additionalSaving : Guard :=
  .all [scheduleChapter, .atMost "eventDate" 19930607, coveredConduct,
        .fact "extensionForConductEffective"]

private def priorityPeriod : Guard :=
  .both scheduleChapter
    (.either firstYear (.both secondYear (.fact "extensionForPriorityEffective")))

private def historicalSaving : Guard :=
  .any [originalSaving, additionalSaving,
        .both priorityPeriod (.fact "scheduledProvisionTakesPriorityOnThisPoint")]

/-! ## Ordinance sections. A status entry records the surviving editorial
observation where no operative text remains. -/

set_option maxRecDepth 8192 in
def billSections : List Rule := [
  ⟨1, "short-title", "Ordinance", .definition,
    "Cite Cap. 383 as the Hong Kong Bill of Rights Ordinance", .yes, .no⟩,
  ⟨1, "spent", "Section 1(2)", .status,
    "Record the omission of the spent subsection", .yes, .no⟩,
  ⟨2, "article", "English reference", .definition,
    "Read article as an article of the Bill set out in Part II", .fact "englishArticleReference",
    .fact "contraryContext"⟩,
  ⟨2, "bill", "Ordinance", .definition,
    "Read Bill of Rights as the Hong Kong Bill in Part II", .yes, .fact "contraryContext"⟩,
  ⟨2, "commencement", "Ordinance", .definition,
    "Use the date of commencement, 8 June 1991", .yes, .fact "contraryContext"⟩,
  ⟨2, "legislation", "Enactment", .definition,
    "Count as legislation for this Ordinance", .fact "amendableByOrdinance", .fact "contraryContext"⟩,
  ⟨2, "pre-existing", "Enactment", .definition,
    "Count as pre-existing legislation",
    .both (.fact "amendableByOrdinance") (.atMost "enactmentDate" 19910607), .fact "contraryContext"⟩,
  ⟨2, "part-three", "Bill of Rights", .principle,
    "Read the Bill subject to the exceptions and savings in Part III", .yes, .no⟩,
  ⟨2, "non-adoption", "Section 2(3)", .status,
    "Record non-adoption under the 1997 decision", .yes, .no⟩,
  ⟨2, "anti-abuse", "Interpreter", .prohibition,
    "Infer an entitlement to destroy protected rights or limit them beyond the Bill",
    .either (.fact "aimToDestroyBillRights") (.fact "aimToExceedBillLimits"), .no⟩,
  ⟨2, "preserve-other-rights", "Public respondent", .prohibition,
    "Restrict or derogate from an existing fundamental right because the Bill protects it less",
    .all [billRespondent, .fact "rightRecognisedByLawConventionRegulationOrCustom",
          .either (.fact "absenceUsedAsPretext") (.fact "lesserProtectionUsedAsPretext")], .no⟩,
  ⟨2, "article-headings", "Interpreter", .principle,
    "Give headings no legislative effect or influence on the scope of the article",
    .fact "articleHeading", .no⟩,
  ⟨2, "covenant-title", "Chinese section 2(7)", .definition,
    "Identify the Chinese Covenant title with the instrument deposited in the UN archives",
    .fact "chineseCovenantReference", .no⟩,
  ⟨3, "non-adoption", "Section 3(1) and (2)", .status,
    "Record non-adoption of the former provisions on earlier legislation", .yes, .no⟩,
  ⟨3, "repeal", "Section 3(3) and (4)", .status,
    "Record repeal by Ordinance 2 of 1998, section 2", .yes, .no⟩,
  ⟨4, "non-adoption", "Section 4", .status,
    "Record non-adoption of the provision on subsequent legislation", .yes, .no⟩,
  ⟨5, "derogation-limit", "Public respondent", .power,
    "Take a lawful derogating measure only to the extent strictly required",
    .all [billRespondent, knownTarget, s5Emergency], .either s5Exclusions protectedTarget⟩,
  ⟨5, "international-obligations", "Public respondent", .prohibition,
    "Take a section 5 measure inconsistent with other international obligations applicable to Hong Kong",
    .all [billRespondent, .fact "derogatingMeasure",
      .fact "conflictWithApplicableInternationalDutyOtherThanICCPR"], .no⟩,
  ⟨5, "sole-ground", "Public respondent", .prohibition,
    "Use a derogating measure involving discrimination solely on the listed grounds",
    .all [billRespondent, .fact "derogatingMeasure",
      .fact "discriminationSolelyOnRaceColourSexLanguageReligionOrSocialOrigin"], .no⟩,
  ⟨5, "protected-provision", "Public respondent", .prohibition,
    "Derogate under section 5 from the protected article or paragraph",
    .all [billRespondent, .fact "derogatingMeasure", protectedTarget], .no⟩,
  ⟨6, "remedies", "Court or tribunal", .power,
    "Grant available relief or orders considered appropriate and just",
    .all [billRespondent, s6Proceedings, .fact "reliefWithinExistingPowers",
          .fact "appropriateAndJustInCircumstances"], .no⟩,
  ⟨6, "jurisdiction", "Court or tribunal", .prohibition,
    "Treat proceedings as outside jurisdiction on the ground that they concern the Bill",
    .fact "billConnectionAsGroundForDecliningJurisdiction", .no⟩,
  ⟨7, "bound", "Respondent", .status,
    "Fall within the direct binding scope of the Ordinance", billRespondent, .no⟩,
  ⟨7, "bodies", "Person acting for government or public authority", .definition,
    "Include a corporate or unincorporated body of persons",
    .either (.fact "corporateBody") (.fact "unincorporatedBody"), .no⟩,
  ⟨8, "enacted-bill", "Part II", .status,
    "Set out the Hong Kong Bill of Rights in Articles 1 to 23", .yes, .no⟩,
  ⟨9, "discipline", "Covered service member or detainee", .principle,
    "Remain subject to the specific legally authorised disciplinary restriction",
    .both billRespondent s9Restriction, .no⟩,
  ⟨10, "separate-accommodation", "Custodial authority", .principle,
    "Article 6(2)(b) and (3) do not demand separation from adults in this instance",
    .both billRespondent s10Accommodation, .no⟩,
  ⟨11, "immigration", "Immigration decision", .principle,
    "Preserve the governing immigration legislation and its application within the reservation",
    .both billRespondent immigrationContext, .fact "absoluteNonDerogableProtectionEngaged"⟩,
  ⟨12, "deportation-review", "Person without Hong Kong right of abode", .principle,
    "Article 9 supplies no right to review of this deportation or representation for that review",
    .both billRespondent s12Review, .no⟩,
  ⟨13, "elected-councils", "Article 21", .principle,
    "Article 21 alone does not require establishing an elected Executive or Legislative Council",
    .either (.fact "establishElectedExecutiveCouncil") (.fact "establishElectedLegislativeCouncil"), .no⟩,
  ⟨14, "scheduled-priority", "Scheduled law", .principle,
    "Give the listed law priority over the Ordinance in its first year",
    .both firstYear scheduleChapter, .no⟩,
  ⟨14, "saved-conduct", "Conduct under scheduled law", .status,
    "Leave qualifying acts or omissions before the first anniversary unaffected", originalSaving, .no⟩,
  ⟨14, "extend-priority", "Legislative Council", .power,
    "Amend section 14 by resolution to continue selected priority into year two",
    .both firstYear scheduleChapter, .no⟩,
  ⟨14, "extend-conduct", "Legislative Council", .power,
    "Amend by resolution to save selected conduct before the second anniversary",
    .both firstYear scheduleChapter, .no⟩,
  ⟨14, "repeal-power", "Legislative Council", .power,
    "Repeal the amendment power itself by resolution", firstYear, .no⟩,
  ⟨14, "subsidiary", "Section 14", .definition,
    "Include subsidiary legislation made under a scheduled Ordinance",
    .both scheduleChapter (.fact "subsidiaryLegislationUnderChapter"), .no⟩,
  ⟨14, "priority-over-three", "Section 14", .principle,
    "Operate despite section 3", .yes, .no⟩
]

/-! ## Subject-specific limits in the Bill -/

private def labourCarveOut : Guard :=
  .any [
    .both (.fact "normallyRequiredWork")
      (.either (.fact "detainedUnderLawfulCourtOrder") (.fact "conditionalReleaseFromCourtDetention")),
    .fact "serviceOfMilitaryCharacter",
    .all [.fact "conscientiousObjectionRecognised", .fact "conscientiousObjector",
          .fact "nationalServiceRequiredByLaw"],
    .both (.either (.fact "emergencyService") (.fact "calamityService"))
      (.fact "threatToCommunityLifeOrWellbeing"),
    .fact "normalCivilObligation"]

private def libertyRestraint : Guard := .either (.fact "arrested") (.fact "detained")
private def criminalCharge : Guard := .fact "criminalCharge"
private def chargeProceedings : Guard := .both criminalCharge (.fact "determiningCharge")

private def movementGround : Guard :=
  .any [.fact "necessaryForNationalSecurity", .fact "necessaryForPublicOrder",
        .fact "necessaryForPublicHealth", .fact "necessaryForMorals",
        .fact "necessaryForRightsOrFreedomsOfOthers"]

private def movementLimit : Guard :=
  .all [.fact "providedByLaw", movementGround, .fact "consistentWithOtherBillRights"]

private def expulsion : Guard :=
  .all [.fact "lawfullyInHongKong", .neg (.fact "hasHongKongRightOfAbode"),
        .fact "expulsionInIssue"]

private def trialMatter : Guard :=
  .either chargeProceedings (.fact "determiningRightsOrObligationsInSuitAtLaw")

private def closedHearing : Guard :=
  .any [
    .both (.fact "democraticSocietyContext")
      (.any [.fact "moralsGround", .fact "publicOrderGround", .fact "nationalSecurityGround"]),
    .fact "privacyOfPartiesRequiresClosure",
    .all [.fact "specialCircumstances", .fact "publicityWouldPrejudiceJustice",
          .fact "courtFindsClosureStrictlyNecessaryToThisExtent"]]

private def misconviction : Guard :=
  .all [.fact "finalConviction", .either (.fact "convictionReversed") (.fact "pardoned"),
        .fact "reversalOrPardonBasedOnNewOrNewlyDiscoveredFact",
        .fact "factConclusiveOfMiscarriage", .fact "punishedBecauseOfConviction"]

private def disadvantage : Guard :=
  .either (.fact "arbitraryInterference") (.fact "unlawfulInterference")

private def manifestationLimit : Guard :=
  .both (.fact "providedByLaw")
    (.any [.fact "necessaryForPublicSafety", .fact "necessaryForPublicOrder",
           .fact "necessaryForPublicHealth", .fact "necessaryForMorals",
           .fact "necessaryForFundamentalRightsOrFreedomsOfOthers"])

private def expressionLimit : Guard :=
  .both (.fact "providedByLaw")
    (.any [.fact "necessaryForRightsOrReputationsOfOthers", .fact "necessaryForNationalSecurity",
           .fact "necessaryForPublicOrder", .fact "necessaryForPublicHealth", .fact "necessaryForMorals"])

private def collectiveLimit : Guard :=
  .all [.fact "providedByLaw", .fact "necessaryInDemocraticSociety",
        .either movementGround (.fact "necessaryForPublicSafety")]

private def minority : Guard :=
  .both (.any [.fact "ethnicMinorityMember", .fact "religiousMinorityMember",
               .fact "linguisticMinorityMember"]) (.fact "inCommunityWithGroupMembers")

/- These clauses are internal inputs. Public evaluation uses billArticles,
which additionally incorporates the Ordinance-wide controls below. -/
set_option maxRecDepth 8192 in
private def articleInputs : List Rule := [
  ⟨1, "equal-enjoyment", "Everyone", .right,
    "Enjoy the rights recognised in the Bill without distinctions of any kind",
    .fact "rightRecognisedInBill", .no⟩,
  ⟨1, "equal-civil-political-rights", "Men and women", .right,
    "Enjoy the Bill's civil and political rights equally",
    .fact "civilOrPoliticalRightInBill", .no⟩,
  ⟨2, "life", "Every human being", .right,
    "Enjoy an inherent right to life protected by law", .yes, .no⟩,
  ⟨2, "arbitrary-deprivation", "Public respondent", .prohibition,
    "Deprive anyone of life arbitrarily", .fact "arbitraryDeprivationOfLife", .no⟩,
  -- Textual limits only. These provisions cannot confer a sentencing power.
  ⟨2, "capital-sentence-limit", "Sentencing authority", .prohibition,
    "Impose a death sentence outside the Article 2(2) limits",
    .fact "deathSentenceProposed",
    .all [.fact "mostSeriousCrime", .fact "underLawAtTimeOfCrime",
          .fact "compatibleWithBill", .fact "compatibleWithGenocideConvention"]⟩,
  ⟨2, "final-judgment", "Public respondent", .prohibition,
    "Carry out a death sentence without a final judgment from a competent court",
    .fact "carryingOutDeathSentence", .fact "pursuantToFinalJudgmentOfCompetentCourt"⟩,
  ⟨2, "genocide-convention", "Interpreter", .prohibition,
    "Rely on Article 2 to depart from Genocide Convention obligations",
    .fact "deprivationOfLifeConstitutesGenocide", .no⟩,
  ⟨2, "clemency-request", "Person sentenced to death", .right,
    "Seek pardon or commutation", .fact "deathSentence", .no⟩,
  ⟨2, "clemency-scope", "Article 2", .principle,
    "Allow consideration of amnesty, pardon or commutation in every such case",
    .fact "deathSentence", .no⟩,
  ⟨2, "under-eighteen", "Sentencing authority", .prohibition,
    "Impose a death sentence for an offence committed before age eighteen",
    .both (.fact "deathSentenceProposed") (.atMost "ageAtOffence" 17), .no⟩,
  ⟨2, "pregnancy", "Public respondent", .prohibition,
    "Carry out a death sentence on a pregnant woman", .fact "pregnant", .no⟩,
  ⟨2, "abolition", "Interpreter", .prohibition,
    "Invoke this article to delay or obstruct abolition of capital punishment", .yes, .no⟩,
  ⟨3, "torture", "Public respondent", .prohibition,
    "Subject a person to torture", .yes, .no⟩,
  ⟨3, "inhuman-treatment", "Public respondent", .prohibition,
    "Inflict cruel, inhuman or degrading treatment or punishment", .yes, .no⟩,
  ⟨3, "experimentation", "Public respondent", .prohibition,
    "Subject a person to medical or scientific experimentation without free consent",
    .either (.fact "medicalExperiment") (.fact "scientificExperiment"), .fact "freeConsent"⟩,
  -- Ubamaka, FACV 15/2011. A protection against removal, without an entitlement to settle.
  ⟨3, "removal-risk", "Public respondent", .prohibition,
    "Remove a person to a destination posing the established Article 3 treatment risk",
    .both (.fact "removalProposed") (.fact "genuineSubstantialRiskOfTortureOrIllTreatment"), .no⟩,
  ⟨4, "slavery", "Public respondent", .prohibition,
    "Hold anyone in slavery or permit slavery or slave trading in any form", .yes, .no⟩,
  ⟨4, "servitude", "Public respondent", .prohibition,
    "Hold anyone in servitude", .yes, .no⟩,
  ⟨4, "compulsory-labour", "Public respondent", .prohibition,
    "Require forced or compulsory labour outside the four exclusions",
    .fact "compulsoryWorkOrService", labourCarveOut⟩,
  ⟨5, "liberty", "Everyone", .right,
    "Enjoy personal liberty and security", .yes, .no⟩,
  ⟨5, "arbitrary-custody", "Public respondent", .prohibition,
    "Arrest or detain arbitrarily", .both libertyRestraint (.fact "arbitrary"), .no⟩,
  ⟨5, "legal-grounds-and-process", "Public respondent", .prohibition,
    "Deprive a person of liberty without both legal grounds and lawful procedure",
    .fact "deprivedOfLiberty", .both (.fact "lawfulGrounds") (.fact "lawfulProcedure")⟩,
  ⟨5, "arrest-reasons", "Arrested person", .right,
    "Receive reasons at the time of arrest", .fact "arrested", .no⟩,
  ⟨5, "charge-notice", "Arrested person", .right,
    "Be informed promptly of any charges", .both (.fact "arrested") (.fact "chargesMade"), .no⟩,
  ⟨5, "prompt-appearance", "Person arrested or detained on a criminal charge", .right,
    "Be brought promptly before a judge or legally authorised judicial officer",
    .both libertyRestraint criminalCharge, .no⟩,
  ⟨5, "trial-or-release", "Person arrested or detained on a criminal charge", .right,
    "Receive trial within a reasonable time or release", .both libertyRestraint criminalCharge, .no⟩,
  ⟨5, "pretrial-default", "Public respondent", .prohibition,
    "Make custody the general rule for those awaiting trial", .fact "awaitingTrial", .no⟩,
  ⟨5, "appearance-guarantees", "Releasing authority", .power,
    "Attach appearance guarantees for trial, other judicial stages or execution of judgment",
    .both (.fact "awaitingTrial") (.fact "releaseInIssue"), .no⟩,
  ⟨5, "lawfulness-review", "Person deprived of liberty by arrest or detention", .right,
    "Apply to a court for a decision on legality without delay",
    .both libertyRestraint (.fact "deprivedOfLiberty"), .no⟩,
  ⟨5, "release-order", "Court", .duty,
    "Order release on finding the detention unlawful",
    .both (.fact "reviewingDetention") (.fact "detentionFoundUnlawful"), .no⟩,
  ⟨5, "compensation", "Victim", .right,
    "Have an enforceable compensation claim",
    .either (.fact "unlawfulArrest") (.fact "unlawfulDetention"), .no⟩,
  ⟨6, "humanity", "Person deprived of liberty", .right,
    "Receive humane treatment respecting inherent dignity", .fact "deprivedOfLiberty", .no⟩,
  ⟨6, "unconvicted", "Accused person", .right,
    "Be separated from convicted people and treated according to unconvicted status",
    .both (.fact "accused") (.fact "detained"), .fact "exceptionalCircumstances"⟩,
  ⟨6, "juvenile-accused-separation", "Detained juvenile accused", .right,
    "Be housed separately from adults",
    .both (.fact "accused") (.fact "juvenileDetained"), s10Accommodation⟩,
  ⟨6, "juvenile-speed", "Juvenile accused", .right,
    "Be brought for adjudication as speedily as possible",
    .both (.fact "accused") (.fact "juvenile"), .no⟩,
  ⟨6, "rehabilitation", "Penitentiary system", .objective,
    "Make reform and social rehabilitation central to treatment of prisoners", .yes, .no⟩,
  ⟨6, "juvenile-offender-separation", "Detained juvenile offender", .right,
    "Be housed separately from adults",
    .both (.fact "offender") (.fact "juvenileDetained"), s10Accommodation⟩,
  ⟨6, "juvenile-treatment", "Juvenile offender", .right,
    "Receive treatment suited to age and legal status",
    .both (.fact "offender") (.fact "juvenile"), .no⟩,
  ⟨7, "contract", "Public respondent", .prohibition,
    "Imprison solely because of inability to perform a contractual obligation",
    .fact "contractualInabilitySoleGround", .no⟩,
  ⟨8, "movement", "Person lawfully in Hong Kong", .right,
    "Move freely within Hong Kong", .fact "lawfullyInHongKong", .no⟩,
  ⟨8, "residence", "Person lawfully in Hong Kong", .right,
    "Choose a residence in Hong Kong", .fact "lawfullyInHongKong", .no⟩,
  ⟨8, "exit", "Everyone", .right,
    "Leave Hong Kong freely", .yes, .no⟩,
  ⟨8, "restriction-limit", "Public respondent", .prohibition,
    "Restrict Article 8(1) or (2) freedoms outside the law, necessity and consistency conditions",
    .either (.fact "exitRestricted")
      (.both (.fact "lawfullyInHongKong") (.fact "movementOrResidenceRestricted")), movementLimit⟩,
  ⟨8, "entry", "Person with right of abode", .right,
    "Be free from arbitrary deprivation of the right to enter Hong Kong",
    .fact "hasHongKongRightOfAbode", .no⟩,
  ⟨9, "lawful-expulsion-decision", "Public respondent", .prohibition,
    "Expel without a decision reached according to law", expulsion, .fact "lawfulExpulsionDecision"⟩,
  ⟨9, "reasons-against-expulsion", "Person facing expulsion", .right,
    "Submit reasons against expulsion", expulsion, .fact "compellingNationalSecurityReasons"⟩,
  ⟨9, "review", "Person facing expulsion", .right,
    "Have the case reviewed by the competent authority or its special designee",
    expulsion, .either (.fact "compellingNationalSecurityReasons") s12Review⟩,
  ⟨9, "representation", "Person facing expulsion", .right,
    "Be represented before the authority or designee for review",
    expulsion, .either (.fact "compellingNationalSecurityReasons") s12Review⟩,
  ⟨10, "equal-standing", "Everyone", .right,
    "Enjoy equality before courts and tribunals", .yes, .no⟩,
  ⟨10, "fair-hearing", "Person whose matter is determined", .right,
    "Receive a fair hearing before a competent independent impartial tribunal established by law",
    trialMatter, .no⟩,
  ⟨10, "public-hearing", "Person whose matter is determined", .right,
    "Have the hearing open to the press and public to the extent required",
    trialMatter, closedHearing⟩,
  ⟨10, "exclude-public", "Court", .power,
    "Exclude press and public from all or part of trial on the specified grounds",
    .both trialMatter closedHearing, .no⟩,
  ⟨10, "publish-judgment", "Court", .duty,
    "Make a criminal or civil judgment public",
    .either (.fact "criminalJudgment") (.fact "judgmentInSuitAtLaw"),
    .any [.fact "juvenileInterestsRequirePrivacy", .fact "matrimonialDispute",
          .fact "childGuardianshipProceedings"]⟩,
  ⟨11, "presumption", "Person charged", .right,
    "Benefit from the presumption of innocence until guilt is lawfully proved",
    criminalCharge, .fact "guiltProvedAccordingToLaw"⟩,
  ⟨11, "minimum-guarantees", "Person charged", .right,
    "Receive the minimum trial guarantees in full equality", chargeProceedings, .no⟩,
  ⟨11, "particulars", "Person charged", .right,
    "Receive prompt detailed notice of the charge and its basis in an understood language",
    chargeProceedings, .no⟩,
  ⟨11, "defence-preparation", "Person charged", .right,
    "Have adequate preparation time and facilities and communication with chosen counsel",
    chargeProceedings, .no⟩,
  ⟨11, "delay", "Person charged", .right,
    "Be tried without undue delay", chargeProceedings, .no⟩,
  ⟨11, "presence-and-defence", "Person charged", .right,
    "Be present at trial and defend personally or through chosen legal assistance",
    chargeProceedings, .no⟩,
  ⟨11, "counsel-notice", "Person charged", .right,
    "Be informed of the defence right when unrepresented",
    chargeProceedings, .fact "hasLegalAssistance"⟩,
  ⟨11, "assigned-assistance", "Person charged", .right,
    "Have legal assistance assigned where justice requires it",
    .both chargeProceedings (.fact "interestsOfJusticeRequireAssignment"), .no⟩,
  ⟨11, "free-assistance", "Person charged", .right,
    "Receive the required assigned assistance without payment",
    .all [chargeProceedings, .fact "interestsOfJusticeRequireAssignment", .fact "insufficientMeans"], .no⟩,
  ⟨11, "witnesses", "Person charged", .right,
    "Examine adverse witnesses and secure and question defence witnesses on equal terms",
    chargeProceedings, .no⟩,
  ⟨11, "interpreter", "Person charged", .right,
    "Receive a free interpreter",
    .both chargeProceedings (.either (.fact "cannotUnderstandCourtLanguage")
      (.fact "cannotSpeakCourtLanguage")), .no⟩,
  ⟨11, "self-incrimination", "Public respondent", .prohibition,
    "Compel self-incriminating testimony or a confession", chargeProceedings, .no⟩,
  ⟨11, "juvenile-procedure", "Court", .duty,
    "Adapt procedure to the juvenile's age and the aim of rehabilitation",
    .both criminalCharge (.fact "juvenile"), .no⟩,
  ⟨11, "higher-review", "Convicted person", .right,
    "Obtain review of conviction and sentence by a higher tribunal according to law",
    .fact "criminalConviction", .no⟩,
  ⟨11, "miscarriage-compensation", "Punished person", .right,
    "Receive compensation according to law for the established miscarriage",
    misconviction, .fact "lateNonDisclosureProvedAttributableInWholeOrPart"⟩,
  ⟨11, "double-jeopardy", "Public respondent", .prohibition,
    "Try or punish again for the same offence following final disposition under Hong Kong law",
    .all [.fact "sameOffence", .either (.fact "finalConviction") (.fact "finalAcquittal"),
          .fact "dispositionAccordingToHKLawAndPenalProcedure"], .no⟩,
  ⟨12, "retrospective-offence", "Public respondent", .prohibition,
    "Convict for conduct then criminal under neither local nor international law",
    .both (.neg (.fact "criminalUnderHKLawAtTime")) (.neg (.fact "criminalUnderInternationalLawAtTime")),
    .fact "criminalUnderRecognisedGeneralPrinciplesAtTime"⟩,
  ⟨12, "heavier-penalty", "Public respondent", .prohibition,
    "Impose a penalty heavier than the one applicable at commission",
    .fact "heavierThanPenaltyAtCommission", .no⟩,
  ⟨12, "lighter-penalty", "Offender", .right,
    "Benefit from a lighter penalty later provided by law",
    .fact "lighterPenaltySubsequentlyProvidedByLaw", .no⟩,
  ⟨12, "general-principles", "Article 12", .principle,
    "Leave trial and punishment for conduct already criminal under generally recognised principles intact",
    .fact "criminalUnderRecognisedGeneralPrinciplesAtTime", .no⟩,
  ⟨13, "legal-personality", "Everyone", .right,
    "Be recognised everywhere as a person before the law", .yes, .no⟩,
  ⟨14, "privacy", "Public respondent", .prohibition,
    "Interfere arbitrarily or unlawfully with privacy, family, home or correspondence",
    .both disadvantage (.any [.fact "privacy", .fact "family", .fact "home", .fact "correspondence"]), .no⟩,
  ⟨14, "reputation", "Public respondent", .prohibition,
    "Make unlawful attacks on honour or reputation", .fact "unlawfulAttackOnHonourOrReputation", .no⟩,
  ⟨14, "legal-protection", "Everyone", .right,
    "Have the law protect against those interferences and attacks", .yes, .no⟩,
  ⟨15, "thought", "Everyone", .right,
    "Enjoy freedom of thought, conscience and religion", .yes, .no⟩,
  ⟨15, "belief", "Everyone", .right,
    "Hold or adopt a religion or belief of choice", .yes, .no⟩,
  ⟨15, "manifestation", "Everyone", .right,
    "Manifest belief alone or with others, publicly or privately, in worship, observance, practice or teaching",
    .yes, .no⟩,
  ⟨15, "coercion", "Public respondent", .prohibition,
    "Use coercion impairing freedom to hold or adopt a religion or belief",
    .fact "coercionImpairingChoiceOfBelief", .no⟩,
  ⟨15, "manifestation-limit", "Public respondent", .prohibition,
    "Restrict manifestation outside the stated legal and necessity conditions",
    .fact "manifestationRestricted", manifestationLimit⟩,
  ⟨15, "education", "Parent or applicable legal guardian", .right,
    "Have freedom respected to secure religious and moral education in accordance with convictions",
    .either (.fact "parent") (.fact "applicableLegalGuardian"), .no⟩,
  ⟨16, "opinion", "Everyone", .right,
    "Hold opinions free of interference", .yes, .no⟩,
  ⟨16, "expression", "Everyone", .right,
    "Seek, receive and impart information and ideas across borders through chosen media", .yes, .no⟩,
  ⟨16, "responsibilities", "Person exercising expression", .principle,
    "Exercise freedom of expression with special duties and responsibilities",
    .fact "exercisingExpression", .no⟩,
  ⟨16, "expression-limit", "Public respondent", .prohibition,
    "Restrict expression outside the stated legal and necessity conditions",
    .fact "expressionRestricted", expressionLimit⟩,
  ⟨17, "peaceful-assembly", "Participant", .right,
    "Have the right to assemble peacefully recognised", .fact "peacefulAssembly", .no⟩,
  ⟨17, "assembly-limit", "Public respondent", .prohibition,
    "Restrict peaceful assembly outside the law and democratic necessity conditions",
    .both (.fact "peacefulAssembly") (.fact "assemblyRestricted"), collectiveLimit⟩,
  ⟨18, "association", "Everyone", .right,
    "Associate freely with others", .yes, .no⟩,
  ⟨18, "unions", "Everyone", .right,
    "Form and join trade unions to protect one's interests", .fact "protectOwnInterests", .no⟩,
  ⟨18, "association-limit", "Public respondent", .prohibition,
    "Restrict association outside the prescribed limits",
    .fact "associationRestricted",
    .either collectiveLimit (.both (.either (.fact "armedForcesMember") (.fact "policeMember"))
      (.fact "lawfulServiceRestrictionOnAssociation"))⟩,
  ⟨18, "ilo-guarantees", "Public respondent", .prohibition,
    "Invoke Article 18 to impair the applicable 1948 ILO guarantees by legislation or its application",
    .all [.fact "iloGuaranteeAppliesToHongKong", .fact "guaranteeWouldBePrejudiced",
          .either (.fact "legislativeMeasure") (.fact "applicationOfLaw")], .no⟩,
  ⟨19, "family", "Family", .right,
    "Enjoy protection as a basic social unit by society and the State", .yes, .no⟩,
  ⟨19, "marriage", "Men and women of marriageable age", .right,
    "Marry and found a family", .fact "marriageableAge", .no⟩,
  ⟨19, "consent", "Marriage", .prohibition,
    "Enter a marriage without free and full consent from both intending spouses",
    .fact "marriageProposed", .both (.fact "firstSpouseFreeFullConsent")
      (.fact "secondSpouseFreeFullConsent")⟩,
  ⟨19, "spouses", "Spouses", .right,
    "Enjoy equal rights and responsibilities concerning marriage, during marriage and at dissolution",
    .fact "spouses", .no⟩,
  ⟨19, "children-at-dissolution", "Public respondent", .duty,
    "Provide necessary protection for children on dissolution of the marriage",
    .both (.fact "marriageDissolution") (.fact "childrenAffected"), .no⟩,
  ⟨20, "child-protection", "Child", .right,
    "Receive necessary protection as a minor from family, society and State without discrimination",
    .fact "child", .no⟩,
  ⟨20, "birth-registration", "Child", .right,
    "Be registered immediately following birth", .fact "childBorn", .no⟩,
  ⟨20, "name", "Child", .right,
    "Have a name", .fact "child", .no⟩,
  ⟨21, "public-affairs", "Permanent resident", .right,
    "Have the opportunity to participate directly or through freely chosen representatives",
    .fact "permanentResident", .no⟩,
  ⟨21, "elections", "Permanent resident", .right,
    "Vote and stand at genuine periodic elections with equal universal suffrage and free secret ballots",
    .fact "permanentResident",
    .either (.fact "establishElectedExecutiveCouncil") (.fact "establishElectedLegislativeCouncil")⟩,
  ⟨21, "public-service", "Permanent resident", .right,
    "Have access to public service in Hong Kong on generally equal terms",
    .fact "permanentResident", .no⟩,
  ⟨21, "equal-opportunity", "Public respondent", .prohibition,
    "Subject these participatory opportunities to Article 1(1) distinctions or unreasonable limits",
    .all [.fact "permanentResident", .fact "articleTwentyOneOpportunity",
          .either (.fact "articleOneDistinction") (.fact "unreasonableRestriction")], .no⟩,
  ⟨22, "equality", "Everyone", .right,
    "Enjoy equality before the law and equal legal protection without discrimination", .yes, .no⟩,
  ⟨22, "effective-protection", "Legislature", .duty,
    "Prohibit discrimination and ensure equal effective legal protection against it on any ground",
    .yes, .no⟩,
  ⟨23, "minority-culture", "Minority member", .right,
    "Enjoy the group's culture with its other members", minority, .no⟩,
  ⟨23, "minority-religion", "Minority member", .right,
    "Profess and practise the group's religion with its other members", minority, .no⟩,
  ⟨23, "minority-language", "Minority member", .right,
    "Use the group's language with its other members", minority, .no⟩
]

/-! ## Apply the Ordinance to each individual article limb -/

/-- Section 5(2)(c). The only Article 4(3) row concerns compulsory labour. -/
def protectedBillLimb (article : Nat) (slug : String) : Bool :=
  [2, 3, 7, 12, 13, 15].contains article ||
    (article == 4 && (slug == "slavery" || slug == "servitude"))

private def effectiveDerogation (r : Rule) : Guard :=
  if protectedBillLimb r.article r.slug then .no
  else .all [.fact "derogatingMeasure", .fact "operativeForThisLimb",
             s5Emergency, .neg s5Exclusions]

private def absoluteTreatment (r : Rule) : Bool :=
  r.article == 3 && ["torture", "inhuman-treatment", "removal-risk"].contains r.slug

/-- Ubamaka protects the absolute Article 3 interests in torture and
ill-treatment even in the immigration setting. Other claimed absolute
protections require a separate assessment. -/
private def immigrationExclusion (r : Rule) : Guard :=
  if absoluteTreatment r then .no
  else if protectedBillLimb r.article r.slug then
    .both immigrationContext (.neg (.fact "absoluteNonDerogableProtectionEngaged"))
  else immigrationContext

private def contextualiseBill (r : Rule) : Rule :=
  { r with
    trigger := .all [billRespondent, .atLeast "eventDate" 19910608, r.trigger]
    exception := .any [r.exception, effectiveDerogation r, historicalSaving,
                       (if absoluteTreatment r then .no else s9Restriction), immigrationExclusion r] }

/-- Evaluate one direct claim against the respondent at a supplied date.
Excluded means this unqualified route is unavailable. It does not certify
lawfulness, extinguish an independent claim or resolve the historical text. -/
def billArticles : List Rule := articleInputs.map contextualiseBill

/-! ## Invariants and synthetic examples -/

private theorem bill_conj_left {a b : Option Bool} (h : conj a b = some true) :
    a = some true := by
  rcases a with _ | (_ | _) <;> rcases b with _ | (_ | _) <;> simp_all [conj]

theorem direct_requires_public_respondent (r : Rule) (w : World)
    (mem : r ∈ billArticles) (engaged : r.eval w = .engaged) :
    billRespondent.eval w = some true := by
  obtain ⟨input, _, rfl⟩ := List.mem_map.mp mem
  have h := ((engaged_iff _ _).mp engaged).1
  change conj (billRespondent.eval w) (Guard.eval (.all [.atLeast "eventDate" 19910608, input.trigger]) w)
    = some true at h
  exact bill_conj_left h

theorem protected_derogation_blocked (r : Rule) (w : World)
    (h : protectedBillLimb r.article r.slug = true) :
    (effectiveDerogation r).eval w = some false := by
  simp [effectiveDerogation, h, Guard.eval]

private def ordinaryClaim (extra : List (String × Bool)) : World :=
  { facts := [("government", true), ("disciplineRestriction", false),
              ("immigrationLegislationInIssue", false), ("derogatingMeasure", false)] ++ extra
    numbers := [("eventDate", 20261207)] }

private def emergencyFacts : List (String × Bool) :=
  [("government", true), ("derogatingMeasure", true), ("operativeForThisLimb", true),
   ("publicEmergency", true), ("officiallyProclaimed", true), ("threatensLifeOfNation", true),
   ("strictlyRequiredToThisExtent", true), ("measureAccordingToLaw", true),
   ("conflictWithApplicableInternationalDutyOtherThanICCPR", false),
   ("discriminationSolelyOnRaceColourSexLanguageReligionOrSocialOrigin", false)]

set_option maxRecDepth 8192
set_option maxHeartbeats 6000000

theorem scope_controls :
    let privateParty : World := { facts := [("government", false), ("publicAuthority", false),
      ("actingForGovernment", false), ("actingForPublicAuthority", false)] }
    run billArticles 22 "equality" privateParty = some .outside ∧
    run billArticles 22 "equality" {} = some .unknown ∧
    run billArticles 22 "equality" (ordinaryClaim []) = some .engaged ∧
    run billSections 7 "bound" {facts := [("actingForPublicAuthority", true)]} = some .engaged := by
  decide +kernel

theorem emergency_boundaries :
    let first : World := { facts := emergencyFacts, numbers := [("targetArticle", 4), ("targetParagraph", 1)] }
    let third := {first with numbers := [("targetArticle", 4), ("targetParagraph", 3)]}
    let measure : World := { facts := emergencyFacts ++ [("immigrationLegislationInIssue", false),
      ("disciplineRestriction", false)], numbers := [("eventDate", 20261207)] }
    run billSections 5 "derogation-limit" first = some .excluded ∧
    run billSections 5 "derogation-limit" third = some .engaged ∧
    run billArticles 4 "slavery" measure = some .engaged ∧
    run billArticles 4 "servitude" measure = some .engaged ∧
    run billArticles 5 "liberty" measure = some .excluded ∧
    run billArticles 15 "thought" measure = some .engaged := by decide +kernel

theorem accommodation_and_speed :
    let w := ordinaryClaim [("juvenile", true), ("juvenileDetained", true), ("deprivedOfLiberty", true),
      ("accused", true), ("mixingMutuallyBeneficial", true)]
    run billArticles 6 "juvenile-accused-separation" w = some .excluded ∧
    run billArticles 6 "juvenile-speed" w = some .engaged ∧
    run billArticles 6 "humanity" w = some .engaged := by decide +kernel

theorem immigration_and_deportation :
    let w : World := {
      facts := [("publicAuthority", true), ("immigrationLegislationInIssue", true),
        ("subjectHasRightToEnterAndRemain", false), ("departureControl", true),
        ("removalProposed", true), ("genuineSubstantialRiskOfTortureOrIllTreatment", true)]
      numbers := [("eventDate", 20261207)] }
    let d := ordinaryClaim [("lawfullyInHongKong", true), ("hasHongKongRightOfAbode", false),
      ("expulsionInIssue", true), ("deportationDecision", true), ("compellingNationalSecurityReasons", false)]
    run billArticles 3 "removal-risk" w = some .engaged ∧
    run billArticles 8 "exit" w = some .excluded ∧
    run billArticles 9 "review" d = some .excluded ∧
    run billArticles 9 "reasons-against-expulsion" d = some .engaged := by decide +kernel

theorem historical_controls :
    let first : World := {
      numbers := [("eventDate", 19920607), ("governingChapter", 232)]
      facts := [("actUnderOrdinance", true)] }
    let next := {first with numbers := [("eventDate", 19920608), ("governingChapter", 232)]}
    run billSections 14 "scheduled-priority" first = some .engaged ∧
    run billSections 14 "saved-conduct" first = some .engaged ∧
    run billSections 14 "saved-conduct" next = some .outside ∧
    run billSections 14 "extend-priority" next = some .outside := by decide +kernel

theorem hearing_and_judgment :
    let w := ordinaryClaim [("criminalCharge", true), ("determiningCharge", true),
      ("privacyOfPartiesRequiresClosure", true), ("criminalJudgment", true),
      ("juvenileInterestsRequirePrivacy", false), ("matrimonialDispute", false),
      ("childGuardianshipProceedings", false)]
    run billArticles 10 "fair-hearing" w = some .engaged ∧
    run billArticles 10 "public-hearing" w = some .excluded ∧
    run billArticles 10 "publish-judgment" w = some .engaged := by decide +kernel

theorem belief_and_manifestation :
    let w := ordinaryClaim [("manifestationRestricted", true), ("providedByLaw", true),
      ("necessaryForPublicHealth", true), ("coercionImpairingChoiceOfBelief", true)]
    run billArticles 15 "manifestation-limit" w = some .excluded ∧
    run billArticles 15 "coercion" w = some .engaged := by decide +kernel

end HKLaw.Charter
