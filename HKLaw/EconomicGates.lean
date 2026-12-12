import HKLaw.Catalogue
import HKLaw.Timeline

/-!
# Currency reserve, land-lease, port-access and civil-aviation gates in Chapter V

The predicates below test only the stated conditions in Articles 111, 120–123,
126 and 132–134 of the Basic Law. Valuation of rateable property, evidence of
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

structure LandLeaseFacts where
  grantOrRenewalDate : Nat
  expiryDate : Nat
  originalHadRenewalRight : Bool
  isRenewal : Bool
  ruralHolding122 : Bool
  isSmallHouse : Bool
  heldOn19840630ByVillagerLine : Bool
  lesseeDescendedMaleLine1898Villager : Bool
  stillHeldByLesseeOrLawfulMaleSuccessor : Bool
  deriving Repr, DecidableEq

def validLeaseDates (f : LandLeaseFacts) : Bool :=
  Timeline.validDay f.grantOrRenewalDate &&
    Timeline.validDay f.expiryDate &&
    decide (f.grantOrRenewalDate < f.expiryDate)

/-- Article 120: pre-establishment leases extending beyond 30 June 1997. -/
def recognizedStraddling120 (f : LandLeaseFacts) : Bool :=
  validLeaseDates f &&
    decide (f.grantOrRenewalDate ≤ handoverEve120 ∧ handoverEve120 < f.expiryDate)

/-- Article 121: leases granted, or renewed without an original renewal right,
from 27 May 1985 to 30 June 1997 extending beyond 30 June 1997 and expiring
not later than 30 June 2047 (no additional premium from 1 July 1997, 3% annual
rateable-value rent). -/
def threePercentRegime121 (f : LandLeaseFacts) : Bool :=
  validLeaseDates f &&
    (!f.isRenewal || !f.originalHadRenewalRight) &&
    decide (windowStart121 ≤ f.grantOrRenewalDate ∧
      f.grantOrRenewalDate ≤ handoverEve120 ∧
      handoverEve120 < f.expiryDate ∧
      f.expiryDate ≤ expiryCeiling121)

/-- Exact 3 per cent annual rent relationship (`100 * annualRent = 3 * rateableValue`). -/
def exactThreePercentRent121 (rateableValue annualRent : Nat) : Bool :=
  decide (100 * annualRent = 3 * rateableValue)

/-- Article 122: rural and small-house holdings with unchanged previous rent
so long as held by the qualifying 1898 male-line villager lessee or lawful
male-line successor. -/
def unchangedRuralRent122 (f : LandLeaseFacts) : Bool :=
  validLeaseDates f &&
    f.ruralHolding122 &&
    f.lesseeDescendedMaleLine1898Villager &&
    f.stillHeldByLesseeOrLawfulMaleSuccessor &&
    (f.heldOn19840630ByVillagerLine ||
      (f.isSmallHouse && decide (ruralCutoff122 < f.grantOrRenewalDate)))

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

theorem transfer_outside_male_line_ends_122 (f : LandLeaseFacts)
    (transferred : f.stillHeldByLesseeOrLawfulMaleSuccessor = false) :
    unchangedRuralRent122 f = false := by
  simp [unchangedRuralRent122, transferred]

theorem lease_window_boundaries_120_to_123 :
    let preWindow : LandLeaseFacts :=
      ⟨19850526, 20470630, false, false, false, false, false, false, false⟩
    let inWindow : LandLeaseFacts :=
      ⟨19850527, 20470630, false, false, false, false, false, false, false⟩
    let beyond2047 : LandLeaseFacts :=
      ⟨19900101, 20470701, false, false, false, false, false, false, false⟩
    let post1997SmallHouse : LandLeaseFacts :=
      ⟨19980701, 20470630, false, false, true, true, false, true, true⟩
    recognizedStraddling120 preWindow = true ∧
    threePercentRegime121 preWindow = false ∧
    threePercentRegime121 inWindow = true ∧
    recognizedStraddling120 beyond2047 = true ∧
    threePercentRegime121 beyond2047 = false ∧
    unchangedRuralRent122 post1997SmallHouse = true ∧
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

/-! ## Articles 132–134 · three-tier civil-aviation agreement and permit routing -/

/-- Whether a scheduled service or agreement involves stops or endpoints in
Mainland China alongside Hong Kong and foreign states or regions. -/
inductive AirRouteScope where
  | mainlandAndForeignViaHKSAR
  | hksarAndForeignViaMainland
  | hksarOnlyNoMainland
  deriving Repr, DecidableEq, BEq

def AirRouteScope.touchesMainland : AirRouteScope → Bool
  | .mainlandAndForeignViaHKSAR | .hksarAndForeignViaMainland => true
  | .hksarOnlyNoMainland => false

inductive AviationAuthority where
  | cpgDirect132
  | hksarUnderSpecificCPGAuth133
  | hksarStandingAuthority134
  deriving Repr, DecidableEq, BEq

/-- Articles 133(3) and 134(3)–(4) require both incorporation in the HKSAR
and principal place of business in Hong Kong. -/
structure AirlineHome where
  incorporatedInHKSAR : Bool
  principalPlaceOfBusinessInHK : Bool
  deriving Repr, DecidableEq

def qualifiesAsLocalAirline133_134 (a : AirlineHome) : Bool :=
  a.incorporatedInHKSAR && a.principalPlaceOfBusinessInHK

/-- Agreement-conclusion authority under Articles 132(1) and 133(1)–(5). -/
def agreementAuthority132_133 (scope : AirRouteScope) : AviationAuthority :=
  if scope.touchesMainland then .cpgDirect132
  else .hksarUnderSpecificCPGAuth133

/-- Article 133(3): new air service agreements negotiated by the HKSAR under
specific CPG authorization provide routes for qualifying local airlines. -/
def hksarNewRouteAgreement133_3 (scope : AirRouteScope)
    (specificCPGAuthorization : Bool) (carrier : AirlineHome) : Bool :=
  !scope.touchesMainland && specificCPGAuthorization &&
    qualifiesAsLocalAirline133_134 carrier

/-- Article 134(3)–(4): HKSAR standing authority to license and designate
qualifying local airlines under Article 133 agreements. -/
def hksarMayLicenseAndDesignate134 (standingCPGAuthority : Bool)
    (carrier : AirlineHome) : Bool :=
  standingCPGAuthority && qualifiesAsLocalAirline133_134 carrier

/-- Article 134(5): HKSAR standing authority to issue permits to foreign
airlines extends only to services other than those to, from or through
Mainland China. -/
def hksarMayIssueForeignPermit134_5 (standingCPGAuthority : Bool)
    (scope : AirRouteScope) : Bool :=
  standingCPGAuthority && !scope.touchesMainland

theorem aviation_citations_132_to_134_recorded :
    resolve (.paragraph 132 1) = .indexed ∧
    (Data.citations.find? fun c => c.source == 132 && c.target == .paragraph 132 1) =
      some ⟨132, .paragraph 132 1, 2, 2, .scope⟩ ∧
    (Data.citations.find? fun c => c.source == 133 && c.target == .article 133) =
      some ⟨133, .article 133, 1, 1, .scope⟩ ∧
    (Data.citations.find? fun c => c.source == 134 && c.target == .article 133) =
      some ⟨134, .article 133, 2, 2, .scope⟩ := by decide +kernel

theorem mainland_route_excludes_133_and_134_5 (scope : AirRouteScope)
    (mainland : scope.touchesMainland = true)
    (specificAuth standingAuth : Bool) (carrier : AirlineHome) :
    agreementAuthority132_133 scope = .cpgDirect132 ∧
    hksarNewRouteAgreement133_3 scope specificAuth carrier = false ∧
    hksarMayIssueForeignPermit134_5 standingAuth scope = false := by
  simp [agreementAuthority132_133, hksarNewRouteAgreement133_3,
    hksarMayIssueForeignPermit134_5, mainland]

theorem local_airline_requires_both_limbs :
    qualifiesAsLocalAirline133_134 ⟨true, false⟩ = false ∧
    qualifiesAsLocalAirline133_134 ⟨false, true⟩ = false ∧
    qualifiesAsLocalAirline133_134 ⟨true, true⟩ = true := by decide

end HKLaw.EconomicGates
