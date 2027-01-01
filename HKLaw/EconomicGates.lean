import HKLaw.Catalogue
import HKLaw.Timeline

/-!
# Currency reserve, land-lease, port-access and civil-aviation gates in Chapter V · 貨幣準備金、土地契約、進出港口及民用航空

The predicates below test only the stated conditions in Articles 111, 120–123,
126 and 131–134 of the Basic Law. Valuation of rateable property, evidence of
male-line descent from an 1898 villager, and assessment of currency stability
are external inputs supplied by the caller.
Text and pinpoints: https://www.basiclaw.gov.hk/en/basiclaw/chapter5.html
and https://www.basiclaw.gov.hk/tc/basiclaw/chapter5.html
-/

namespace HKLaw.EconomicGates

/-! ## Article 111(2)–(3) · 100% currency reserve backing and note-issuing banks · 港幣百分之百準備金及指定銀行發鈔授權

Paired statutory text (`Cap. A101`, `BL111`, 1 July 1997 edition):
- EN: "The Hong Kong dollar, as the legal tender in the Hong Kong Special
  Administrative Region, shall continue to circulate. The authority to issue Hong
  Kong currency shall be vested in the Government of the Hong Kong Special
  Administrative Region. The issue of Hong Kong currency must be backed by a 100
  percent reserve fund. The system regarding the issue of Hong Kong currency and
  the reserve fund system shall be prescribed by law. The Government of the Hong
  Kong Special Administrative Region may authorize designated banks to issue or
  continue to issue Hong Kong currency under statutory authority, after
  satisfying itself that any issue of currency will be soundly based and that
  the arrangements for such issue are consistent with the object of maintaining
  the stability of the currency."
- ZH: 「港元為香港特別行政區法定貨幣，繼續流通。 港幣的發行權屬於香港特別行政區政府。港幣的發行
  須有百分之百的準備金。港幣的發行制度和準備金制度，由法律規定。 香港特別行政區政府，在確知
  港幣的發行基礎健全和發行安排符合保持港幣穩定的目的的條件下，可授權指定銀行根據法定權限發行或
  繼續發行港幣。」
-/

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

/-! ## Articles 120–123 · four-regime land-lease temporal, lineage and rent matrix · 土地契約承認、百分之三地租、原定租金及滿期處理

Paired statutory text (`Cap. A101`, `BL120`, 1 July 1997 edition):
- EN: "All leases of land granted, decided upon or renewed before the
  establishment of the Hong Kong Special Administrative Region which extend
  beyond 30 June 1997, and all rights in relation to such leases, shall continue
  to be recognized and protected under the law of the Region."
- ZH: 「香港特別行政區成立以前已批出、決定、或續期的超越一九九七年六月三十日年期的所有土地契約
  和與土地契約有關的一切權利，均按香港特別行政區的法律繼續予以承認和保護。」

Paired statutory text (`Cap. A101`, `BL121`, 1 July 1997 edition):
- EN: "As regards all leases of land granted or renewed where the original
  leases contain no right of renewal, during the period from 27 May 1985 to 30
  June 1997, which extend beyond 30 June 1997 and expire not later than 30 June
  2047, the lessee is not required to pay an additional premium as from 1 July
  1997, but an annual rent equivalent to 3 per cent of the rateable value of
  the property at that date, adjusted in step with any changes in the rateable
  value thereafter, shall be charged."
- ZH: 「從一九八五年五月二十七日至一九九七年六月三十日期間批出的，或原沒有續期權利而獲得續期的，
  超出一九九七年六月三十日年期而不超過二零四七年六月三十日的一切土地契約，承租人從一九九七年
  七月一日起不補地價，但需每年繳納相當於當日該土地應課差餉租值百分之三的租金。此後，隨應課差餉
  租值的改變而調整租金。」

Paired statutory text (`Cap. A101`, `BL122`, 1 July 1997 edition):
- EN: "In the case of old schedule lots, village lots, small houses and similar
  rural holdings, where the property was on 30 June 1984 held by, or, in the
  case of small houses granted after that date, where the property is granted
  to, a lessee descended through the male line from a person who was in 1898 a
  resident of an established village in Hong Kong, the previous rent shall
  remain unchanged so long as the property is held by that lessee or by one of
  his lawful successors in the male line."
- ZH: 「原舊批約地段、鄉村屋地、丁屋地和類似的農村土地，如該土地在一九八四年六月三十日的承租人，
  或在該日以後批出的丁屋地承租人，其父系為一八九八年在香港的原有鄉村居民，只要該土地的承租人
  仍為該人或其合法父系繼承人，原定租金維持不變。」

Paired statutory text (`Cap. A101`, `BL123`, 1 July 1997 edition):
- EN: "Where leases of land without a right of renewal expire after the
  establishment of the Hong Kong Special Administrative Region, they shall be
  dealt with in accordance with laws and policies formulated by the Region on its
  own."
- ZH: 「香港特別行政區成立以後滿期而沒有續期權利的土地契約，由香港特別行政區自行制定法律和政策
  處理。」
-/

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
  hasRenewalRightAtExpiry : Bool
  ruralHolding122 : Bool
  isSmallHouse : Bool
  smallHouseGrantDate122 : Option Nat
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

/-- Actual post-30 June 1984 small-house grant under Article 122 that has taken
place on or before `assessmentDay`, tracked independently of the Article 120/121
`event`/`eventDate` so a later renewal with uninterrupted qualifying holding
retains the Article 122 concession without suppressing rent before the grant. -/
def postCutoffSmallHouseGrantedBy122 (f : LandLeaseFacts) (assessmentDay : Nat) : Bool :=
  f.isSmallHouse &&
    match f.smallHouseGrantDate122 with
    | some grantDay =>
      Timeline.validDay grantDay &&
        decide (ruralCutoff122 < grantDay ∧ grantDay ≤ assessmentDay)
    | none => false

/-- Article 122: rural and small-house holdings with unchanged previous rent at
`assessmentDay` so long as uninterruptedly held by the qualifying male-line
lessee descended from an 1898 resident of an established village in Hong Kong,
or by a lawful male-line successor. The 30 June 1984 holding branch requires
`19840630 ≤ assessmentDay`, and the post-30 June 1984 small-house branch
requires an actual grant on or before `assessmentDay` (`19840630 < d` and
`d ≤ assessmentDay`), preventing a later small-house grant from suppressing a
prior assessment while preserving the concession across renewals. -/
def unchangedRuralRent122 (f : LandLeaseFacts) (assessmentDay : Nat) : Bool :=
  validLeaseDates f &&
    Timeline.validDay assessmentDay &&
    f.ruralHolding122 &&
    f.lesseeDescendedMaleLine &&
    f.ancestor1898EstablishedHKVillage &&
    f.qualifyingHoldingUninterrupted &&
    f.stillHeldByLesseeOrLawfulMaleSuccessor &&
    ((f.heldOn19840630ByVillagerLine && decide (ruralCutoff122 ≤ assessmentDay)) ||
      postCutoffSmallHouseGrantedBy122 f assessmentDay)

/-- Whether the 3% Article 121 rent baseline is chargeable on a specific
post-establishment `assessmentDay` (requiring the lease to remain in force on
that date and not be exempted under Article 122 as of `assessmentDay`). -/
def chargeableThreePercentAtAssessment121 (f : LandLeaseFacts)
    (assessmentDay : Nat) (leaseStillInForceAtAssessment : Bool) : Bool :=
  threePercentRegime121 f &&
    !unchangedRuralRent122 f assessmentDay &&
    Timeline.validDay assessmentDay &&
    decide (establishmentDay121 ≤ assessmentDay ∧ assessmentDay ≤ f.expiryDate) &&
    leaseStillInForceAtAssessment

/-- Article 123: leases without a right of renewal at expiry
(`!f.hasRenewalRightAtExpiry`, distinct from Article 121's
`f.originalHadRenewalRight`) expiring after establishment are dealt with under
laws and policies formulated by the Region on its own. -/
def postEstablishmentExpiry123 (f : LandLeaseFacts) : Bool :=
  validLeaseDates f &&
    !f.hasRenewalRightAtExpiry &&
    decide (establishmentDay121 ≤ f.expiryDate)

theorem regime121_implies_recognition120 {f : LandLeaseFacts}
    (h : threePercentRegime121 f = true) :
    recognizedStraddling120 f = true := by
  simp only [threePercentRegime121, recognizedStraddling120,
    Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  exact ⟨h.1.1, h.2.2.1, h.2.2.2.1⟩

theorem decision_to_grant_counts_for_120_not_121 :
    let decided : LandLeaseFacts :=
      ⟨.decidedUpon, 19900601, 20470630, false, false, false, false, none, false, false, false, false, false⟩
    recognizedStraddling120 decided = true ∧
    threePercentRegime121 decided = false ∧
    threePercentRegime121 { decided with event := .granted } = true := by
  decide

theorem small_house_after_1984_requires_actual_grant122 :
    let grantedSmallHouse : LandLeaseFacts :=
      ⟨.granted, 19980701, 20470630, false, false, true, true, some 19980701, false, true, true, true, true⟩
    unchangedRuralRent122 grantedSmallHouse 19980701 = true ∧
    unchangedRuralRent122 { grantedSmallHouse with event := .decidedUpon, smallHouseGrantDate122 := none } 19980701 = false ∧
    unchangedRuralRent122 { grantedSmallHouse with smallHouseGrantDate122 := some 19840630 } 19980701 = false := by
  decide

theorem future_small_house_grant_does_not_exempt122 {f : LandLeaseFacts}
    {assessmentDay grantDay : Nat}
    (hNo1984 : f.heldOn19840630ByVillagerLine = false)
    (hGrant : f.smallHouseGrantDate122 = some grantDay)
    (hBefore : assessmentDay < grantDay) :
    unchangedRuralRent122 f assessmentDay = false := by
  have hNotLe : ¬ grantDay ≤ assessmentDay := Nat.not_le_of_gt hBefore
  simp [unchangedRuralRent122, postCutoffSmallHouseGrantedBy122, hNo1984, hGrant, hNotLe]

theorem small_house_grant_assessment_day_boundary122 :
    let grantIn2001 : LandLeaseFacts :=
      ⟨.renewed, 19950601, 20470630, false, false, true, true, some 20010701, false, true, true, true, true⟩
    threePercentRegime121 grantIn2001 = true ∧
    unchangedRuralRent122 grantIn2001 20000101 = false ∧
    chargeableThreePercentAtAssessment121 grantIn2001 20000101 true = true ∧
    unchangedRuralRent122 grantIn2001 20010630 = false ∧
    chargeableThreePercentAtAssessment121 grantIn2001 20010630 true = true ∧
    unchangedRuralRent122 grantIn2001 20010701 = true ∧
    chargeableThreePercentAtAssessment121 grantIn2001 20010701 true = false := by
  decide

theorem renewed_small_house_keeps_122_concession :
    let renewedSmallHouse : LandLeaseFacts :=
      ⟨.renewed, 19950601, 20470630, false, false, true, true, some 19860701, false, true, true, true, true⟩
    threePercentRegime121 renewedSmallHouse = true ∧
    unchangedRuralRent122 renewedSmallHouse 20000101 = true ∧
    chargeableThreePercentAtAssessment121 renewedSmallHouse 20000101 true = false ∧
    unchangedRuralRent122 { renewedSmallHouse with qualifyingHoldingUninterrupted := false } 20000101 = false ∧
    chargeableThreePercentAtAssessment121
      { renewedSmallHouse with qualifyingHoldingUninterrupted := false } 20000101 true = true := by
  decide

theorem renewal_right_at_expiry_separates_123_from_121 :
    let gainedRenewalRight : LandLeaseFacts :=
      ⟨.renewed, 19900601, 20470630, false, true, false, false, none, false, false, false, false, false⟩
    let lostRenewalRight : LandLeaseFacts :=
      ⟨.renewed, 19900601, 20470630, true, false, false, false, none, false, false, false, false, false⟩
    threePercentRegime121 gainedRenewalRight = true ∧
    postEstablishmentExpiry123 gainedRenewalRight = false ∧
    threePercentRegime121 lostRenewalRight = false ∧
    postEstablishmentExpiry123 lostRenewalRight = true := by
  decide

theorem interrupted_or_transferred_holding_ends_122 (f : LandLeaseFacts)
    (assessmentDay : Nat)
    (h : f.qualifyingHoldingUninterrupted = false ∨
      f.stillHeldByLesseeOrLawfulMaleSuccessor = false ∨
      f.ancestor1898EstablishedHKVillage = false) :
    unchangedRuralRent122 f assessmentDay = false := by
  rcases h with hGap | hTrans | hVil
  · simp [unchangedRuralRent122, hGap]
  · simp [unchangedRuralRent122, hTrans]
  · simp [unchangedRuralRent122, hVil]

theorem lease_window_boundaries_120_to_123 :
    let preWindow : LandLeaseFacts :=
      ⟨.granted, 19850526, 20470630, false, false, false, false, none, false, false, false, false, false⟩
    let inWindow : LandLeaseFacts :=
      ⟨.granted, 19850527, 20470630, false, false, false, false, none, false, false, false, false, false⟩
    let beyond2047 : LandLeaseFacts :=
      ⟨.granted, 19900101, 20470701, false, false, false, false, none, false, false, false, false, false⟩
    let post1997SmallHouse : LandLeaseFacts :=
      ⟨.granted, 19980701, 20470630, false, false, true, true, some 19980701, false, true, true, true, true⟩
    let exemptedWindowRural : LandLeaseFacts :=
      ⟨.granted, 19900101, 20470630, false, false, true, true, some 19900101, false, true, true, true, true⟩
    recognizedStraddling120 preWindow = true ∧
    threePercentRegime121 preWindow = false ∧
    threePercentRegime121 inWindow = true ∧
    recognizedStraddling120 beyond2047 = true ∧
    threePercentRegime121 beyond2047 = false ∧
    unchangedRuralRent122 post1997SmallHouse 19980701 = true ∧
    unchangedRuralRent122 { post1997SmallHouse with event := .decidedUpon, smallHouseGrantDate122 := none } 19980701 = false ∧
    unchangedRuralRent122 { post1997SmallHouse with qualifyingHoldingUninterrupted := false } 19980701 = false ∧
    chargeableThreePercentAtAssessment121 inWindow 19970701 true = true ∧
    chargeableThreePercentAtAssessment121 inWindow 19970701 false = false ∧
    chargeableThreePercentAtAssessment121 inWindow 20470701 true = false ∧
    threePercentRegime121 exemptedWindowRural = true ∧
    unchangedRuralRent122 exemptedWindowRural 19970701 = true ∧
    chargeableThreePercentAtAssessment121 exemptedWindowRural 19970701 true = false ∧
    postEstablishmentExpiry123 inWindow = true ∧
    postEstablishmentExpiry123 { inWindow with hasRenewalRightAtExpiry := true } = false ∧
    exactThreePercentRent121 400000 12000 = true := by decide

/-! ## Article 126 · port access and foreign-warship CPG permission carve-out · 進出港口及外國軍用船隻特別許可

Paired statutory text (`Cap. A101`, `BL126`, 1 July 1997 edition):
- EN: "With the exception of foreign warships, access for which requires the
  special permission of the Central People’s Government, ships shall enjoy
  access to the ports of the Hong Kong Special Administrative Region in
  accordance with the laws of the Region."
- ZH: 「除外國軍用船隻進入香港特別行政區須經中央人民政府特別許可外，其他船舶可根據香港特別行政區
  法律進出其港口。」
-/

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

/-! ## Articles 131–134 · four-tier civil-aviation agreement, licence, designation and permit routing · 民用航空運輸協定、執照、指定及外國航空公司許可證

Paired statutory text (`Cap. A101`, `BL131`, 1 July 1997 edition):
- EN: "The Central People’s Government shall, in consultation with the Government
  of the Hong Kong Special Administrative Region, make arrangements providing
  air services between the Region and other parts of the People’s Republic of
  China for airlines incorporated in the Hong Kong Special Administrative Region
  and having their principal place of business in Hong Kong and other airlines
  of the People’s Republic of China."
- ZH: 「中央人民政府經同香港特別行政區政府磋商作出安排，為在香港特別行政區註冊並以香港為主要
  營業地的航空公司和中華人民共和國的其他航空公司，提供香港特別行政區和中華人民共和國其他地區之間
  的往返航班。」

Paired statutory text (`Cap. A101`, `BL132`, 1 July 1997 edition):
- EN: "All air service agreements providing air services between other parts of
  the People’s Republic of China and other states and regions with stops at the
  Hong Kong Special Administrative Region and air services between the Hong Kong
  Special Administrative Region and other states and regions with stops at other
  parts of the People’s Republic of China shall be concluded by the Central
  People’s Government. In concluding the air service agreements referred to in
  the first paragraph of this Article, the Central People’s Government shall
  take account of the special conditions and economic interests of the Hong Kong
  Special Administrative Region and consult the government of the Region.
  Representatives of the Government of the Hong Kong Special Administrative
  Region may, as members of the delegations of the Government of the People’s
  Republic of China, participate in air service consultations conducted by the
  Central People’s Government with foreign governments concerning arrangements
  for such services referred to in the first paragraph of this Article."
- ZH: 「凡涉及中華人民共和國其他地區同其他國家和地區的往返並經停香港特別行政區的航班，和涉及
  香港特別行政區同其他國家和地區的往返並經停中華人民共和國其他地區航班的民用航空運輸協定，由
  中央人民政府簽訂。 中央人民政府在簽訂本條第一款所指民用航空運輸協定時，應考慮香港特別行政區
  的特殊情況和經濟利益，並同香港特別行政區政府磋商。 中央人民政府在同外國政府商談有關本條第一款
  所指航班的安排時，香港特別行政區政府的代表可作為中華人民共和國政府代表團的成員參加。」

Paired statutory text (`Cap. A101`, `BL133`, 1 July 1997 edition):
- EN: "Acting under specific authorizations from the Central People’s
  Government, the Government of the Hong Kong Special Administrative Region may:
  (1) renew or amend air service agreements and arrangements previously in
  force; (2) negotiate and conclude new air service agreements providing routes
  for airlines incorporated in the Hong Kong Special Administrative Region and
  having their principal place of business in Hong Kong and providing rights for
  over-flights and technical stops; and (3) negotiate and conclude provisional
  arrangements with foreign states or regions with which no air service
  agreements have been concluded. All scheduled air services to, from or through
  Hong Kong, which do not operate to, from or through the mainland of China
  shall be regulated by the air service agreements or provisional arrangements
  referred to in this Article."
- ZH: 「香港特別行政區政府經中央人民政府具體授權可： (一) 續簽或修改原有的民用航空運輸協定和
  協議； (二) 談判簽訂新的民用航空運輸協定，為在香港特別行政區註冊並以香港為主要營業地的航空
  公司提供航線，以及過境和技術停降權利； (三) 同沒有簽訂民用航空運輸協定的外國或地區談判簽訂
  臨時協議。 不涉及往返、經停中國內地而只往返、經停香港的定期航班，均由本條所指的民用航空運輸
  協定或臨時協議予以規定。」

Paired statutory text (`Cap. A101`, `BL134`, 1 July 1997 edition):
- EN: "The Central People’s Government shall give the Government of the Hong
  Kong Special Administrative Region the authority to: (1) negotiate and
  conclude with other authorities all arrangements concerning the implementation
  of the air service agreements and provisional arrangements referred to in
  Article 133 of this Law; (2) issue licences to airlines incorporated in the
  Hong Kong Special Administrative Region and having their principal place of
  business in Hong Kong; (3) designate such airlines under the air service
  agreements and provisional arrangements referred to in Article 133 of this
  Law; and (4) issue permits to foreign airlines for services other than those
  to, from or through the mainland of China."
- ZH: 「中央人民政府授權香港特別行政區政府： (一) 同其他當局商談並簽訂有關執行本法第一百三十三條
  所指民用航空運輸協定和臨時協議的各項安排； (二) 對在香港特別行政區註冊並以香港為主要營業地的
  航空公司簽發執照； (三) 依照本法第一百三十三條所指民用航空運輸協定和臨時協議指定航空公司；
  (四) 對外國航空公司除往返、經停中國內地的航班以外的其他航班簽發許可證。」
-/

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
