import HKLaw.Catalogue
import HKLaw.Timeline

/-!
# Currency reserve, land-lease, port-access and civil-aviation gates in Chapter V

The predicates below test only the stated conditions in Articles 111, 120–123,
126 and 131–134 of the Basic Law. Valuation of rateable property, evidence of
male-line descent from an 1898 villager, and assessment of currency stability
are external inputs supplied by the caller.
Text and pinpoints: https://www.basiclaw.gov.hk/en/basiclaw/chapter5.html
and https://www.basiclaw.gov.hk/tc/basiclaw/chapter5.html
-/

namespace HKLaw.EconomicGates

/-! ## Article 111(2)–(3) · 100% currency reserve backing and note-issuing banks -/

inductive Issuer111 where
  | hksarGovernment
  | bank (designatedByGov : Bool) (underStatutoryAuthority : Bool)
      (soundlyBased : Bool) (consistentWithStability : Bool)
  deriving Repr, DecidableEq, BEq

def issuerAuthorized111 : Issuer111 → Bool
  | .hksarGovernment => true
  | .bank designated statutory sound stable =>
    designated && statutory && sound && stable

/-- Article 111(2)–(3): currency issue requires a statutory issue and reserve
system, at least 100 per cent reserve-fund backing (`issued ≤ reserveFund`),
and satisfaction of the Article 111(3) conditions for any bank issuer. -/
def validCurrencyIssue111 (systemPrescribedByLaw : Bool)
    (issued reserveFund : Nat) (issuer : Issuer111) : Bool :=
  systemPrescribedByLaw &&
    decide (issued ≤ reserveFund) &&
    issuerAuthorized111 issuer

theorem underbacked_issue_barred111 (law : Bool) {issued reserve : Nat}
    (issuer : Issuer111) (shortfall : reserve < issued) :
    validCurrencyIssue111 law issued reserve issuer = false := by
  have notCovered : ¬ issued ≤ reserve := Nat.not_le_of_gt shortfall
  simp [validCurrencyIssue111, notCovered]

theorem bank_issue_requires_all_four_gates111 {law d s b st : Bool}
    {issued reserve : Nat}
    (h : validCurrencyIssue111 law issued reserve (.bank d s b st) = true) :
    d = true ∧ s = true ∧ b = true ∧ st = true ∧ issued ≤ reserve := by
  simp only [validCurrencyIssue111, issuerAuthorized111,
    Bool.and_eq_true, decide_eq_true_eq] at h
  exact ⟨h.2.1.1.1, h.2.1.1.2, h.2.1.2, h.2.2, h.1.2⟩

/-! ## Articles 120–123 · four-regime land-lease temporal, lineage and rent matrix -/

def ruralCutoff122 : Nat := 19840630
def windowStart121 : Nat := 19850527
def handoverEve120 : Nat := 19970630
def establishmentDay121 : Nat := 19970701
def expiryCeiling121 : Nat := 20470630

/-- Article 120 covers leases "granted, decided upon or renewed" before
establishment, whereas Article 121 covers only leases "granted or renewed"
(where a renewed lease's original lease contained no right of renewal). -/
inductive LeaseEvent120 where
  | granted
  | decidedUpon
  | renewed
  deriving Repr, DecidableEq, BEq

structure LandLeaseFacts where
  event : LeaseEvent120
  eventDate : Nat
  expiryDate : Nat
  originalHadRenewalRight : Bool
  ruralHolding122 : Bool
  isSmallHouse : Bool
  heldOn19840630ByVillagerLine : Bool
  lesseeDescendedMaleLine : Bool
  ancestor1898EstablishedHKVillage : Bool
  qualifyingHoldingUninterrupted : Bool
  stillHeldByLesseeOrLawfulMaleSuccessor : Bool
  deriving Repr, DecidableEq

def validLeaseDates (f : LandLeaseFacts) : Bool :=
  Timeline.validDay f.eventDate &&
    Timeline.validDay f.expiryDate &&
    decide (f.eventDate < f.expiryDate)

/-- Article 120: leases granted, decided upon, or renewed before establishment
extending beyond 30 June 1997. -/
def recognizedStraddling120 (f : LandLeaseFacts) : Bool :=
  validLeaseDates f &&
    decide (f.eventDate ≤ handoverEve120 ∧ handoverEve120 < f.expiryDate)

def qualifiesAsGrantOrNonRightRenewal121 (f : LandLeaseFacts) : Bool :=
  (f.event == .granted) || ((f.event == .renewed) && !f.originalHadRenewalRight)

/-- Article 121: leases granted, or renewed without an original renewal right,
from 27 May 1985 to 30 June 1997 extending beyond 30 June 1997 and expiring
not later than 30 June 2047 (no additional premium from 1 July 1997, 3% annual
rateable-value rent baseline subject to Article 122). -/
def threePercentRegime121 (f : LandLeaseFacts) : Bool :=
  validLeaseDates f &&
    qualifiesAsGrantOrNonRightRenewal121 f &&
    decide (windowStart121 ≤ f.eventDate ∧
      f.eventDate ≤ handoverEve120 ∧
      handoverEve120 < f.expiryDate ∧
      f.expiryDate ≤ expiryCeiling121)

/-- Exact 3 per cent annual rent relationship (`100 * annualRent = 3 * rateableValue`). -/
def exactThreePercentRent121 (rateableValue annualRent : Nat) : Bool :=
  decide (100 * annualRent = 3 * rateableValue)

/-- Article 122: rural and small-house holdings with unchanged previous rent
so long as uninterruptedly held by the qualifying male-line lessee descended
from an 1898 resident of an established village in Hong Kong, or by a lawful
male-line successor. -/
def unchangedRuralRent122 (f : LandLeaseFacts) : Bool :=
  validLeaseDates f &&
    f.ruralHolding122 &&
    f.lesseeDescendedMaleLine &&
    f.ancestor1898EstablishedHKVillage &&
    f.qualifyingHoldingUninterrupted &&
    f.stillHeldByLesseeOrLawfulMaleSuccessor &&
    (f.heldOn19840630ByVillagerLine ||
      (f.isSmallHouse && decide (ruralCutoff122 < f.eventDate)))

/-- Whether the 3% Article 121 rent baseline is chargeable on a specific
post-establishment `assessmentDay` (requiring the lease to remain in force on
that date and not be exempted under Article 122). -/
def chargeableThreePercentAtAssessment121 (f : LandLeaseFacts)
    (assessmentDay : Nat) (leaseStillInForceAtAssessment : Bool) : Bool :=
  threePercentRegime121 f &&
    !unchangedRuralRent122 f &&
    Timeline.validDay assessmentDay &&
    decide (establishmentDay121 ≤ assessmentDay) &&
    leaseStillInForceAtAssessment

/-- Article 123: leases without a right of renewal expiring after establishment
are dealt with under laws and policies formulated by the Region on its own. -/
def postEstablishmentExpiry123 (f : LandLeaseFacts) : Bool :=
  validLeaseDates f &&
    !f.originalHadRenewalRight &&
    decide (establishmentDay121 ≤ f.expiryDate)

theorem regime121_implies_recognition120 {f : LandLeaseFacts}
    (h : threePercentRegime121 f = true) :
    recognizedStraddling120 f = true := by
  simp only [threePercentRegime121, recognizedStraddling120,
    Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  exact ⟨h.1.1, h.2.2.1, h.2.2.2.1⟩

theorem decision_to_grant_counts_for_120_not_121 :
    let decided : LandLeaseFacts :=
      ⟨.decidedUpon, 19900601, 20470630, false, false, false, false, false, false, false, false⟩
    recognizedStraddling120 decided = true ∧
    threePercentRegime121 decided = false ∧
    threePercentRegime121 { decided with event := .granted } = true := by
  decide

theorem interrupted_or_transferred_holding_ends_122 (f : LandLeaseFacts)
    (h : f.qualifyingHoldingUninterrupted = false ∨
      f.stillHeldByLesseeOrLawfulMaleSuccessor = false ∨
      f.ancestor1898EstablishedHKVillage = false) :
    unchangedRuralRent122 f = false := by
  rcases h with hGap | hTrans | hVil
  · simp [unchangedRuralRent122, hGap]
  · simp [unchangedRuralRent122, hTrans]
  · simp [unchangedRuralRent122, hVil]

theorem lease_window_boundaries_120_to_123 :
    let preWindow : LandLeaseFacts :=
      ⟨.granted, 19850526, 20470630, false, false, false, false, false, false, false, false⟩
    let inWindow : LandLeaseFacts :=
      ⟨.granted, 19850527, 20470630, false, false, false, false, false, false, false, false⟩
    let beyond2047 : LandLeaseFacts :=
      ⟨.granted, 19900101, 20470701, false, false, false, false, false, false, false, false⟩
    let post1997SmallHouse : LandLeaseFacts :=
      ⟨.granted, 19980701, 20470630, false, true, true, false, true, true, true, true⟩
    recognizedStraddling120 preWindow = true ∧
    threePercentRegime121 preWindow = false ∧
    threePercentRegime121 inWindow = true ∧
    recognizedStraddling120 beyond2047 = true ∧
    threePercentRegime121 beyond2047 = false ∧
    unchangedRuralRent122 post1997SmallHouse = true ∧
    unchangedRuralRent122 { post1997SmallHouse with qualifyingHoldingUninterrupted := false } = false ∧
    chargeableThreePercentAtAssessment121 inWindow 19970701 true = true ∧
    chargeableThreePercentAtAssessment121 inWindow 19970701 false = false ∧
    postEstablishmentExpiry123 inWindow = true ∧
    exactThreePercentRent121 400000 12000 = true := by decide

/-! ## Article 126 · port access and foreign-warship CPG permission carve-out -/

def portAccessPermitted126 (isForeignWarship specialCPGPermission
    compliesWithHKSARLaw : Bool) : Bool :=
  if isForeignWarship then specialCPGPermission && compliesWithHKSARLaw
  else compliesWithHKSARLaw

theorem foreign_warship_requires_cpg_permission126 (lawOk : Bool) :
    portAccessPermitted126 true false lawOk = false := rfl

theorem commercial_vessel_needs_no_warship_permission126 :
    portAccessPermitted126 false false true = true ∧
    portAccessPermitted126 true false true = false ∧
    portAccessPermitted126 true true true = true := by decide

/-! ## Articles 131–134 · four-tier civil-aviation agreement, licence, designation and permit routing -/

/-- Route classification across Articles 131 (pure domestic HK–Mainland
services), 132(1) (foreign air service agreements with intermediate stops in
HK or Mainland China), and 133 (foreign/regional services to, from or through
HK not operating to, from or through Mainland China). -/
inductive AirRouteScope where
  | domesticHKAndMainlandOnly131
  | mainlandAndForeignViaHKSAR132
  | hksarAndForeignViaMainland132
  | hksarForeignNoMainland133
  deriving Repr, DecidableEq, BEq

def AirRouteScope.touchesMainland : AirRouteScope → Bool
  | .domesticHKAndMainlandOnly131
  | .mainlandAndForeignViaHKSAR132
  | .hksarAndForeignViaMainland132 => true
  | .hksarForeignNoMainland133 => false

inductive AviationAuthority where
  | cpgDomesticArrangementsAfterConsultingHKSAR131
  | cpgForeignAgreementDirect132
  | hksarUnderSpecificCPGAuth133
  deriving Repr, DecidableEq, BEq

/-- Articles 133(2) and 134(2)–(3) require both incorporation in the HKSAR
and principal place of business in Hong Kong. -/
structure AirlineHome where
  incorporatedInHKSAR : Bool
  principalPlaceOfBusinessInHK : Bool
  deriving Repr, DecidableEq

def qualifiesAsLocalAirline133_134 (a : AirlineHome) : Bool :=
  a.incorporatedInHKSAR && a.principalPlaceOfBusinessInHK

/-- Arrangement and agreement-conclusion authority across Articles 131, 132(1)
and 133. -/
def routeArrangementAuthority131_133 : AirRouteScope → AviationAuthority
  | .domesticHKAndMainlandOnly131 => .cpgDomesticArrangementsAfterConsultingHKSAR131
  | .mainlandAndForeignViaHKSAR132 | .hksarAndForeignViaMainland132 => .cpgForeignAgreementDirect132
  | .hksarForeignNoMainland133 => .hksarUnderSpecificCPGAuth133

/-- Article 133(2): new air service agreements negotiated by the HKSAR under
specific CPG authorization provide routes for qualifying local airlines on
non-Mainland foreign/regional services. -/
def hksarNewRouteAgreement133_2 (scope : AirRouteScope)
    (specificCPGAuthorization : Bool) (carrier : AirlineHome) : Bool :=
  (scope == .hksarForeignNoMainland133) &&
    specificCPGAuthorization &&
    qualifiesAsLocalAirline133_134 carrier

/-- Article 134(2): HKSAR authority to issue licences to qualifying local
airlines (independent of designation under a particular bilateral agreement). -/
def hksarMayLicense134_2 (standingCPGAuthority : Bool)
    (carrier : AirlineHome) : Bool :=
  standingCPGAuthority && qualifiesAsLocalAirline133_134 carrier

/-- Article 134(3): HKSAR authority to designate qualifying local airlines
under an air service agreement or provisional arrangement referred to in
Article 133. -/
def hksarMayDesignate134_3 (standingCPGAuthority underArt133Instrument : Bool)
    (carrier : AirlineHome) : Bool :=
  standingCPGAuthority && underArt133Instrument && qualifiesAsLocalAirline133_134 carrier

/-- Article 134(4): HKSAR authority to issue permits to foreign airlines for
services other than those to, from or through Mainland China. -/
def hksarMayIssueForeignPermit134_4 (standingCPGAuthority isForeignAirline : Bool)
    (scope : AirRouteScope) : Bool :=
  standingCPGAuthority && isForeignAirline && !scope.touchesMainland

theorem aviation_citations_132_to_134_recorded :
    resolve (.paragraph 132 1) = .indexed ∧
    (Data.citations.find? fun c => c.source == 132 && c.target == .paragraph 132 1) =
      some ⟨132, .paragraph 132 1, 2, 2, .scope⟩ ∧
    (Data.citations.find? fun c => c.source == 133 && c.target == .article 133) =
      some ⟨133, .article 133, 1, 1, .scope⟩ ∧
    (Data.citations.find? fun c => c.source == 134 && c.target == .article 133) =
      some ⟨134, .article 133, 2, 2, .scope⟩ := by decide +kernel

theorem mainland_route_excludes_133_and_134_4 (scope : AirRouteScope)
    (mainland : scope.touchesMainland = true)
    (specificAuth standingAuth foreignCarrier : Bool) (carrier : AirlineHome) :
    hksarNewRouteAgreement133_2 scope specificAuth carrier = false ∧
    hksarMayIssueForeignPermit134_4 standingAuth foreignCarrier scope = false := by
  cases scope <;> simp [AirRouteScope.touchesMainland] at mainland <;>
    exact ⟨rfl, by simp [hksarMayIssueForeignPermit134_4, AirRouteScope.touchesMainland]⟩

theorem license_vs_designation_and_foreign_permit_boundaries :
    let hkCarrier : AirlineHome := ⟨true, true⟩
    hksarMayLicense134_2 true hkCarrier = true ∧
    hksarMayDesignate134_3 true false hkCarrier = false ∧
    hksarMayDesignate134_3 true true hkCarrier = true ∧
    hksarMayIssueForeignPermit134_4 true false .hksarForeignNoMainland133 = false ∧
    hksarMayIssueForeignPermit134_4 true true .hksarForeignNoMainland133 = true ∧
    routeArrangementAuthority131_133 .domesticHKAndMainlandOnly131 =
      .cpgDomesticArrangementsAfterConsultingHKSAR131 ∧
    routeArrangementAuthority131_133 .mainlandAndForeignViaHKSAR132 =
      .cpgForeignAgreementDirect132 := by decide

theorem local_airline_requires_both_limbs :
    qualifiesAsLocalAirline133_134 ⟨true, false⟩ = false ∧
    qualifiesAsLocalAirline133_134 ⟨false, true⟩ = false ∧
    qualifiesAsLocalAirline133_134 ⟨true, true⟩ = true := by decide

end HKLaw.EconomicGates
