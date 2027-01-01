import HKLaw.AppointedDaysData
import HKLaw.FineData
import HKLaw.TemporalPeriods
import HKLaw.TemporalPeriodsData
import HKLaw.Training

/-!
# Cap. 59 s. 6BA mandatory safety training lifecycle · 第 59 章第 6BA 條強制安全訓練

Models the statutory lifecycle rules in `Cap. 59 s. 6BA(5)–(6), (8)–(16) and (19)`
(28 April 2023 edition) anchored to the repository's existing ledgers:
- `HKLaw.AppointedDays.Snapshot`: `Cap. 59AH` notice date (`20010309`) vs appointed day (`20010501`)
  for `s. 6BA(5)`, `(7)` and `(8)`.
- `HKLaw.TemporalPeriods.Snapshot`: `cap59_s6BA_5_b_i`, `cap59_s6BA_5_b_ii` and `cap59_s6BA_8_b`
  (noting EN `.fromDay` vs ZH `.after` divergence on the 18-month retention period).
- `HKLaw.Fines.Snapshot`: `s6BA_12`, `s6BA_14`, `s6BA_15` and `s6BA_16` fine records in `batch058`.
- `HKLaw.Community.Training`: `s. 6BA(7)` duties are modeled separately there and not duplicated here;
  `training_statement_precludes_s6ba14` connects a valid `s. 6BA(7)(c)` statement to non-liability
  under `s. 6BA(14)`.

All dates are validated `YYYYMMDD` civil dates via `HKLaw.Charter.validDate`, and month arithmetic
delegates to `HKLaw.TemporalPeriods.calendarEnd` (leaving month-end fallback unresolved unless
`ifMissing = some true` is supplied). External findings (satisfaction, reasonable belief, reasonable
excuse, Cap. 57 compliance) remain explicit inputs; missing facts stay unknown.

Official source: `Cap. 59` (28 April 2023 edition), `Cap. 59AH` (28 January 2021 edition).
HKeL release: `a06088fd2679d2bf48262ac6`.
Credit: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK. The Government of the Hong Kong Special Administrative Region and relevant organisations retain intellectual property rights in the data.
HKeL links: https://www.elegislation.gov.hk/hk/cap59!en · https://www.elegislation.gov.hk/hk/cap59!zh-Hant-HK · https://www.elegislation.gov.hk/hk/cap59AH!en · https://www.elegislation.gov.hk/hk/cap59AH!zh-Hant-HK
-/

namespace HKLaw.Cap59SafetyTraining

open HKLaw.Charter (validDate unique?)
open HKLaw.TemporalPeriods (calendarEnd classify)

/-! ## Snapshot anchors · 既有帳冊對照 -/

/-- Appointed day fixed by `Cap. 59AH` for `Cap. 59 s. 6BA(5), (7) and (8)`. -/
def appointedDay59AH : Nat := 20010501

theorem appointed_day_matches_snapshot :
    AppointedDays.Snapshot.cap59AH_heading.date = some 20010309 ∧
    AppointedDays.Snapshot.cap59AH_s6BA_5.anchor = some appointedDay59AH ∧
    AppointedDays.Snapshot.cap59AH_s6BA_7.anchor = some appointedDay59AH ∧
    AppointedDays.Snapshot.cap59AH_s6BA_8.anchor = some appointedDay59AH ∧
    AppointedDays.Snapshot.cap59AH_s6BA_5.boundary (.published 20010309) = none := by
  decide +kernel

theorem temporal_periods_match_snapshot :
    let r5i := TemporalPeriods.Snapshot.cap59_s6BA_5_b_i
    let r5ii := TemporalPeriods.Snapshot.cap59_s6BA_5_b_ii
    let r8b := TemporalPeriods.Snapshot.cap59_s6BA_8_b
    r5i.en = ⟨1, .month, .atExpiry, .after⟩ ∧
    r5i.tc = ⟨1, .month, .atExpiry, .after⟩ ∧
    classify r5i.en r5i.tc = r5i.route ∧ r5i.route = .after ∧
    r5ii.en = ⟨1, .month, .atExpiry, .after⟩ ∧
    r5ii.tc = ⟨1, .month, .atExpiry, .after⟩ ∧
    classify r5ii.en r5ii.tc = r5ii.route ∧ r5ii.route = .after ∧
    r8b.en = ⟨18, .month, .beforeExpiry, .fromDay⟩ ∧
    r8b.tc = ⟨18, .month, .beforeExpiry, .after⟩ ∧
    classify r8b.en r8b.tc = r8b.route ∧ r8b.route = .startReview ∧
    r8b.en.origin ≠ r8b.tc.origin := by
  decide +kernel

def expectedFineRows : List Fines.Occurrence :=
  [ ⟨"59", "2023-04-28", "s6BA_12", 1, 6, 100000, .liability, "qualification"⟩
  , ⟨"59", "2023-04-28", "s6BA_14", 1, 3, 10000, .liability, "qualification"⟩
  , ⟨"59", "2023-04-28", "s6BA_15", 1, 3, 10000, .liability, "qualification"⟩
  , ⟨"59", "2023-04-28", "s6BA_16", 1, 4, 25000, .liability, "qualification"⟩ ]

def sameFineRow (a b : Fines.Occurrence) : Bool :=
  a.chapter == b.chapter && a.version == b.version && a.source == b.source &&
  a.ordinal == b.ordinal && a.level == b.level && a.hkd == b.hkd &&
  (match a.cue, b.cue with
   | .liability, .liability | .prescription, .prescription | .context, .context => true
   | _, _ => false) &&
  a.flags == b.flags

theorem fines_match_snapshot :
    let matched := Fines.Snapshot.batch058.rows.filter
      (fun r => r.chapter == "59" && r.source.startsWith "s6BA_")
    matched.length = expectedFineRows.length ∧
    List.zipWith sameFineRow matched expectedFineRows = [true, true, true, true] ∧
    Fines.amount 6 = some 100000 ∧
    Fines.amount 3 = some 10000 ∧
    Fines.amount 4 = some 25000 := by
  decide +kernel

/-! ## Subsection (6) · certificate expiry · 證明書屆滿日期

Paired statutory text (`s. 6BA(6)`, `Cap. 59`, `s6BA_6`, 28 April 2023 edition):
- EN: "(6) A certificate shall expire on— (a) the day specified in the
  certificate, being a day not less than 1 year, and not more than 3 years,
  after the day on which the certificate was issued; (b) if no such day is
  specified, on the expiration of 3 years after the day on which the
  certificate was issued."
- ZH: 「(6) 證明書 —— (a) 的有效期在證明書指明的日期屆滿，而該日期須是證明書發出當日
  後1年至3年期間內的某日； (b) 如沒有指明屆滿日期，則其有效期在其發出當日後3年屆滿
  之時屆滿。」

Note on `s. 6BA(6)(b)`: EN says "no such day" (referring back to a valid day within the
1–3 year window in `(a)`), whereas ZH says 「沒有指明屆滿日期」 ("no expiry day specified").
Here an out-of-window specified day is returned as `.invalidSpecifiedDay` rather than
silently defaulted to 3 years.
-/

inductive ExpirySpec where
  | unspecifiedInCertificate
  | specifiedDay (yyyymmdd : Nat)
  | unknownUnchecked
  deriving Repr, DecidableEq

inductive ExpiryInvalidReason where
  | invalidCalendarDate
  | beforeIssueDay
  | beforeOneYear
  | afterThreeYears
  deriving Repr, DecidableEq

inductive ExpiryResult where
  | expiredOn (yyyymmdd : Nat)
  | needsMonthEndFallback (issueDay : Nat) (months : Nat)
  | invalidSpecifiedDay (reason : ExpiryInvalidReason)
  | invalidIssueDay
  | unknownUnchecked
  | noCertificate
  deriving Repr, DecidableEq

def resolveExpiry6BA6 (certificateIssued : Bool) (issueDay : Nat)
    (spec : ExpirySpec) (ifMissing : Option Bool := none) : ExpiryResult :=
  if !certificateIssued then .noCertificate
  else if !validDate issueDay then .invalidIssueDay
  else match spec with
    | .unknownUnchecked => .unknownUnchecked
    | .unspecifiedInCertificate =>
      match calendarEnd issueDay 36 ifMissing with
      | some d => .expiredOn d
      | none => .needsMonthEndFallback issueDay 36
    | .specifiedDay d =>
      if !validDate d then .invalidSpecifiedDay .invalidCalendarDate
      else if d < issueDay then .invalidSpecifiedDay .beforeIssueDay
      else match calendarEnd issueDay 12 ifMissing, calendarEnd issueDay 36 ifMissing with
        | none, _ => .needsMonthEndFallback issueDay 12
        | _, none => .needsMonthEndFallback issueDay 36
        | some lo, some hi =>
          if d < lo then .invalidSpecifiedDay .beforeOneYear
          else if hi < d then .invalidSpecifiedDay .afterThreeYears
          else .expiredOn d

theorem expiry_no_certificate (issueDay : Nat) (spec : ExpirySpec) (ifMissing : Option Bool) :
    resolveExpiry6BA6 false issueDay spec ifMissing = .noCertificate := by
  simp [resolveExpiry6BA6]

theorem expiry_invalid_issue_day (issueDay : Nat) (spec : ExpirySpec) (ifMissing : Option Bool)
    (h : validDate issueDay = false) :
    resolveExpiry6BA6 true issueDay spec ifMissing = .invalidIssueDay := by
  simp [resolveExpiry6BA6, h]

theorem expiry_unchecked_not_defaulted (issueDay : Nat) (ifMissing : Option Bool)
    (h : validDate issueDay = true) :
    resolveExpiry6BA6 true issueDay .unknownUnchecked ifMissing = .unknownUnchecked := by
  simp [resolveExpiry6BA6, h]

theorem expiry_default_uses_three_years (issueDay d : Nat) (ifMissing : Option Bool)
    (h : resolveExpiry6BA6 true issueDay .unspecifiedInCertificate ifMissing = .expiredOn d) :
    calendarEnd issueDay 36 ifMissing = some d ∧ validDate d = true := by
  unfold resolveExpiry6BA6 at h
  by_cases hv : validDate issueDay = true
  · simp [hv] at h
    cases hc : calendarEnd issueDay 36 ifMissing with
    | none => simp [hc] at h
    | some endDay =>
      simp [hc] at h
      subst h
      exact ⟨rfl, TemporalPeriods.calendarEndValid hc⟩
  · simp [hv] at h

theorem expiry_specified_within_bounds (issueDay d : Nat) (ifMissing : Option Bool)
    (h : resolveExpiry6BA6 true issueDay (.specifiedDay d) ifMissing = .expiredOn d) :
    ∃ lo hi, calendarEnd issueDay 12 ifMissing = some lo ∧
      calendarEnd issueDay 36 ifMissing = some hi ∧
      issueDay ≤ d ∧ lo ≤ d ∧ d ≤ hi ∧ validDate d = true := by
  unfold resolveExpiry6BA6 at h
  by_cases hv : validDate issueDay = true
  · by_cases hd : validDate d = true
    · by_cases hlt : d < issueDay
      · simp [hv, hd, hlt] at h
      · simp [hv, hd, hlt] at h
        cases hlo : calendarEnd issueDay 12 ifMissing with
        | none => simp [hlo] at h
        | some lo =>
          cases hhi : calendarEnd issueDay 36 ifMissing with
          | none => simp [hlo, hhi] at h
          | some hi =>
            simp [hlo, hhi] at h
            by_cases hb : d < lo
            · simp [hb] at h
            · by_cases ha : hi < d
              · simp [hb, ha] at h
              · exact ⟨lo, hi, rfl, rfl, by omega, by omega, by omega, hd⟩
    · simp [hv, hd] at h
  · simp [hv] at h

/-! ## Subsection (5) · hiring prohibition and 1-month grace · 僱用限制及一個月寬限期

Paired statutory text (`s. 6BA(5)`, `Cap. 59`, `s6BA_5`, 28 April 2023 edition):
- EN: "(5) On and after the appointed day, every proprietor of a relevant
  industrial undertaking— (a) shall not employ at the undertaking a relevant
  person who has not been issued a relevant certificate or whose relevant
  certificate has expired; (b) in the case of a relevant person employed at
  the undertaking— (i) immediately before that day who has not been issued a
  relevant certificate or whose relevant certificate has expired, shall cease
  to continue to employ the person at the undertaking on the expiration of 1
  month after that day unless, before that expiration, the person has been
  issued a relevant certificate; (ii) on or after that day whose relevant
  certificate expires during the course of his employment, shall cease to
  continue to employ the person at the undertaking on the expiration of 1
  month after the expiration of the certificate unless, before the expiration
  of that month, the person has been issued a relevant certificate."
- ZH: 「(5) 自指定日期當日開始 —— (a) 任何有關工業經營的東主均不得於該工業經營中僱用
  未獲發給有關證明書或所持的有關證明書的有效期已屆滿的有關人士； (b) (i) 如任何有
  關人士於緊接指定日期之前受僱於任何有關工業經營，而他並未獲發給有關證明書或所持的有關證明
  書的有效期已屆滿，則除非該人在該日期後1個月內獲發給有關證明書，否則該工業經營的東主須在
  該日期後1個月屆滿時停止於該工業經營繼續僱用該人； (編輯修訂——2019年第2號編輯修
  訂紀錄) (ii) 如任何有關人士在指定日期或之後受僱於任何有關工業經營，而其有關證明書
  的有效期在其受僱期間屆滿，則除非該人在該證明書的有效期屆滿後1個月內獲發給有關證明書，否
  則該工業經營的東主須在該證明書有效期屆滿後1個月屆滿時停止於該工業經營繼續僱用該人。」
-/

/-- Employment facts for `s. 6BA(5)`. In `midEmploymentExpiry`, `priorCertIssueDay`
records when the expiring certificate was issued so a certificate obtained *after*
hiring cannot produce `.allowed` on `today < priorCertIssueDay` (e.g., on `hireDay`),
and `renewedUnexpired` denotes whether a renewed certificate was issued before the
1-month post-expiry grace period ends. -/
inductive EmploymentFacts5 where
  | existingBeforeAppointedDay (hasUnexpiredCert : Option Bool)
  | newHireOnOrAfterAppointedDay (hireDay : Nat) (hasUnexpiredCert : Option Bool)
  | midEmploymentExpiry (hireDay : Nat) (priorCertIssueDay : Nat)
      (priorCertValidAtExpiry : Bool) (priorCertExpiry : Nat)
      (renewedUnexpired : Option Bool)
  deriving Repr, DecidableEq

inductive EmployReason where
  | invalidToday
  | invalidHireDay
  | invalidPriorIssueDay
  | invalidPriorExpiry
  | hireBeforeAppointedDay
  | todayBeforeHireDay
  | priorExpiryBeforeIssueDay
  | priorExpiryBeforeAppointedDay
  | priorExpiryBeforeHireDay
  | noPriorValidCertification
  | needsMonthEndFallback
  | missingCertificateStatus
  deriving Repr, DecidableEq

inductive EmployDecision5 where
  | allowed
  | prohibited
  | notYetOperative
  | unknown (reason : EmployReason)
  | invalidFacts (reason : EmployReason)
  deriving Repr, DecidableEq

/-- Strong-Kleene `(certStatus ∨ withinGrace)` helper shared by the 1-month grace clauses in
`s. 6BA(5)(b)(i)` and `(ii)`. Returns `.allowed` whenever `today ≤ graceEnd`, even when
`certStatus = none`, preserving `none ⊑ some false` monotonicity. -/
def resolveCertOrGrace (today anchor : Nat) (certStatus : Option Bool)
    (ifMissing : Option Bool) : EmployDecision5 :=
  match certStatus, calendarEnd anchor 1 ifMissing with
  | some true, _ => .allowed
  | none, some graceEnd =>
    if today ≤ graceEnd then .allowed else .unknown .missingCertificateStatus
  | some false, some graceEnd =>
    if today ≤ graceEnd then .allowed else .prohibited
  | none, none => .unknown .missingCertificateStatus
  | some false, none => .unknown .needsMonthEndFallback

def mayEmploy6BA5 (today : Nat) (facts : EmploymentFacts5)
    (ifMissing : Option Bool := none) : EmployDecision5 :=
  if !validDate today then .invalidFacts .invalidToday
  else match facts with
    | .existingBeforeAppointedDay certStatus =>
      if today < appointedDay59AH then .notYetOperative
      else resolveCertOrGrace today appointedDay59AH certStatus ifMissing
    | .newHireOnOrAfterAppointedDay hireDay certStatus =>
      if !validDate hireDay then .invalidFacts .invalidHireDay
      else if hireDay < appointedDay59AH then .invalidFacts .hireBeforeAppointedDay
      else if today < hireDay then .invalidFacts .todayBeforeHireDay
      else match certStatus with
        | some true => .allowed
        | some false => .prohibited
        | none => .unknown .missingCertificateStatus
    | .midEmploymentExpiry hireDay priorIssue priorCertValidAtExpiry priorCertExpiry renewed =>
      if !validDate hireDay then .invalidFacts .invalidHireDay
      else if !validDate priorIssue then .invalidFacts .invalidPriorIssueDay
      else if !validDate priorCertExpiry then .invalidFacts .invalidPriorExpiry
      else if priorCertExpiry < priorIssue then .invalidFacts .priorExpiryBeforeIssueDay
      else if today < appointedDay59AH then .notYetOperative
      else if today < hireDay then .invalidFacts .todayBeforeHireDay
      else if priorCertExpiry < appointedDay59AH then .invalidFacts .priorExpiryBeforeAppointedDay
      else if priorCertExpiry < hireDay then .invalidFacts .priorExpiryBeforeHireDay
      else if !priorCertValidAtExpiry then .invalidFacts .noPriorValidCertification
      else if today < priorIssue then .prohibited
      else if today ≤ priorCertExpiry then .allowed
      else resolveCertOrGrace today priorCertExpiry renewed ifMissing

theorem employ_invalid_today_rejected (today : Nat) (facts : EmploymentFacts5)
    (ifMissing : Option Bool) (h : validDate today = false) :
    mayEmploy6BA5 today facts ifMissing = .invalidFacts .invalidToday := by
  simp [mayEmploy6BA5, h]

theorem resolve_cert_or_grace_unknown_within_grace (today anchor graceEnd : Nat)
    (ifMissing : Option Bool)
    (hc : calendarEnd anchor 1 ifMissing = some graceEnd)
    (hle : today ≤ graceEnd) :
    resolveCertOrGrace today anchor none ifMissing = .allowed := by
  simp [resolveCertOrGrace, hc, hle]

theorem employ_existing_unknown_within_grace_allowed (today graceEnd : Nat)
    (ifMissing : Option Bool)
    (ht : validDate today = true)
    (ha : appointedDay59AH ≤ today)
    (hc : calendarEnd appointedDay59AH 1 ifMissing = some graceEnd)
    (hle : today ≤ graceEnd) :
    mayEmploy6BA5 today (.existingBeforeAppointedDay none) ifMissing = .allowed := by
  have hge : ¬ today < appointedDay59AH := by omega
  simp [mayEmploy6BA5, ht, hge, resolveCertOrGrace, hc, hle]

theorem employ_mid_expiry_unknown_within_grace_allowed
    (today hireDay priorIssue priorExpiry graceEnd : Nat)
    (ifMissing : Option Bool)
    (ht : validDate today = true) (hh : validDate hireDay = true)
    (hi : validDate priorIssue = true) (hp : validDate priorExpiry = true)
    (hie : priorIssue ≤ priorExpiry) (hit : priorIssue ≤ today)
    (ha1 : appointedDay59AH ≤ today) (ha2 : hireDay ≤ today)
    (ha3 : appointedDay59AH ≤ priorExpiry) (ha4 : hireDay ≤ priorExpiry)
    (hc : calendarEnd priorExpiry 1 ifMissing = some graceEnd)
    (hle : today ≤ graceEnd) :
    mayEmploy6BA5 today (.midEmploymentExpiry hireDay priorIssue true priorExpiry none) ifMissing =
      .allowed := by
  have n0 : ¬ priorExpiry < priorIssue := by omega
  have n1 : ¬ today < appointedDay59AH := by omega
  have n2 : ¬ today < hireDay := by omega
  have n3 : ¬ priorExpiry < appointedDay59AH := by omega
  have n4 : ¬ priorExpiry < hireDay := by omega
  have n5 : ¬ today < priorIssue := by omega
  by_cases hpre : today ≤ priorExpiry
  · simp [mayEmploy6BA5, ht, hh, hi, hp, n0, n1, n2, n3, n4, n5, hpre]
  · simp [mayEmploy6BA5, ht, hh, hi, hp, n0, n1, n2, n3, n4, n5, hpre, resolveCertOrGrace, hc, hle]

/-- A certificate issued *after* hiring does not cover `today < priorCertIssueDay`
    (such as `today = hireDay`), returning `.prohibited` under `s. 6BA(5)(a)`. -/
theorem employ_mid_expiry_post_hire_issue_prohibited_before_issue
    (today hireDay priorIssue priorExpiry : Nat)
    (renewed : Option Bool) (ifMissing : Option Bool)
    (ht : validDate today = true) (hh : validDate hireDay = true)
    (hi : validDate priorIssue = true) (hp : validDate priorExpiry = true)
    (hie : priorIssue ≤ priorExpiry)
    (ha1 : appointedDay59AH ≤ today) (ha2 : hireDay ≤ today)
    (ha3 : appointedDay59AH ≤ priorExpiry) (ha4 : hireDay ≤ priorExpiry)
    (hbef : today < priorIssue) :
    mayEmploy6BA5 today (.midEmploymentExpiry hireDay priorIssue true priorExpiry renewed)
      ifMissing = .prohibited := by
  have n0 : ¬ priorExpiry < priorIssue := by omega
  have n1 : ¬ today < appointedDay59AH := by omega
  have n2 : ¬ today < hireDay := by omega
  have n3 : ¬ priorExpiry < appointedDay59AH := by omega
  have n4 : ¬ priorExpiry < hireDay := by omega
  simp [mayEmploy6BA5, ht, hh, hi, hp, n0, n1, n2, n3, n4, hbef]

theorem employ_existing_grace_ends_after_june_2001 (today : Nat) (ifMissing : Option Bool)
    (hv : validDate today = true) (ha : 20010601 < today) :
    mayEmploy6BA5 today (.existingBeforeAppointedDay (some false)) ifMissing = .prohibited := by
  have hge : ¬ today < appointedDay59AH := by
    simp only [appointedDay59AH]
    omega
  have hc : calendarEnd appointedDay59AH 1 ifMissing = some 20010601 := by
    cases ifMissing with
    | none => decide +kernel
    | some b => cases b <;> decide +kernel
  have hle : ¬ today ≤ 20010601 := by omega
  simp [mayEmploy6BA5, hv, hge, resolveCertOrGrace, hc, hle]

theorem employ_new_hire_before_appointed_day_rejected (today hireDay : Nat)
    (certStatus : Option Bool) (ifMissing : Option Bool)
    (ht : validDate today = true) (hh : validDate hireDay = true)
    (hpre : hireDay < appointedDay59AH) :
    mayEmploy6BA5 today (.newHireOnOrAfterAppointedDay hireDay certStatus) ifMissing =
      .invalidFacts .hireBeforeAppointedDay := by
  simp [mayEmploy6BA5, ht, hh, hpre]

theorem employ_new_hire_requires_cert (today hireDay : Nat) (certStatus : Option Bool)
    (ifMissing : Option Bool)
    (h : mayEmploy6BA5 today (.newHireOnOrAfterAppointedDay hireDay certStatus) ifMissing =
      .allowed) :
    certStatus = some true ∧ appointedDay59AH ≤ hireDay ∧ hireDay ≤ today ∧
      validDate today = true ∧ validDate hireDay = true := by
  unfold mayEmploy6BA5 at h
  by_cases ht : validDate today = true
  · by_cases hh : validDate hireDay = true
    · by_cases hpre : hireDay < appointedDay59AH
      · simp [ht, hh, hpre] at h
      · by_cases hbef : today < hireDay
        · simp [ht, hh, hpre, hbef] at h
        · cases certStatus with
          | none => simp [ht, hh, hpre, hbef] at h
          | some b =>
            cases b with
            | false => simp [ht, hh, hpre, hbef] at h
            | true => exact ⟨rfl, by omega, by omega, ht, hh⟩
    · simp [ht, hh] at h
  · simp [ht] at h

theorem employ_mid_expiry_requires_prior_cert
    (today hireDay priorIssue priorExpiry : Nat)
    (renewed : Option Bool) (ifMissing : Option Bool)
    (ht : validDate today = true) (hh : validDate hireDay = true)
    (hi : validDate priorIssue = true) (hp : validDate priorExpiry = true)
    (hie : priorIssue ≤ priorExpiry)
    (ha1 : appointedDay59AH ≤ today) (ha2 : hireDay ≤ today)
    (ha3 : appointedDay59AH ≤ priorExpiry) (ha4 : hireDay ≤ priorExpiry) :
    mayEmploy6BA5 today (.midEmploymentExpiry hireDay priorIssue false priorExpiry renewed)
      ifMissing = .invalidFacts .noPriorValidCertification := by
  have n0 : ¬ priorExpiry < priorIssue := by omega
  have n1 : ¬ today < appointedDay59AH := by omega
  have n2 : ¬ today < hireDay := by omega
  have n3 : ¬ priorExpiry < appointedDay59AH := by omega
  have n4 : ¬ priorExpiry < hireDay := by omega
  simp [mayEmploy6BA5, ht, hh, hi, hp, n0, n1, n2, n3, n4]

/-! ## Subsection (8)(b) · 18-month register retention · 紀錄冊十八個月保存期

`s. 6BA(7)` is modeled in `HKLaw/Training.lean`. `TemporalPeriods.Snapshot.cap59_s6BA_8_b`
flags EN `.fromDay` vs ZH `.after` as `.startReview`; on the `calendarEnd madeDay 18`
boundary day itself, `registerRetention6BA8b` returns `.originDivergenceReview` instead of
guessing which day ends the period.

Paired statutory text (`s. 6BA(8)`, `Cap. 59`, `s6BA_8`, 28 April 2023 edition):
- EN: "(8) On and after the appointed day, every proprietor of a relevant
  industrial undertaking shall— (a) establish and maintain a register or
  registers for the purposes of subsection (7)(c) in such form as is specified
  by the Commissioner; (b) not cause or permit any statement referred to in
  subsection (7)(c) made in any such register to be removed therefrom at any
  time before the expiration of 18 months from the date on which the statement
  was made in the register."
- ZH: 「(8) 自指定當日開始，有關工業經營的東主 —— (a) 須為施行第(7)(c)款按處長
  指明的形式設立及備存紀錄冊； (b) 不得安排或准許於第(7)(c)款提述的任何聲明在該
  等紀錄冊內作出之日後18個月屆滿前，將該聲明從紀錄冊中刪除。」
-/

inductive RetentionResult where
  | removalProhibited (calendarEnd18 : Nat)
  | originDivergenceReview (calendarEnd18 : Nat)
  | removalNotBarredBy8b (calendarEnd18 : Nat)
  | needsMonthEndFallback
  | beforeAppointedDay
  | removalBeforeMadeDay
  | invalidDate
  deriving Repr, DecidableEq

def registerRetention6BA8b (madeDay removalDay : Nat)
    (ifMissing : Option Bool := none) : RetentionResult :=
  if !validDate madeDay || !validDate removalDay then .invalidDate
  else if madeDay < appointedDay59AH then .beforeAppointedDay
  else if removalDay < madeDay then .removalBeforeMadeDay
  else match calendarEnd madeDay 18 ifMissing with
    | none => .needsMonthEndFallback
    | some endDay =>
      if removalDay < endDay then .removalProhibited endDay
      else if removalDay = endDay then .originDivergenceReview endDay
      else .removalNotBarredBy8b endDay

theorem retention_invalid_date_rejected (madeDay removalDay : Nat) (ifMissing : Option Bool)
    (h : validDate madeDay = false ∨ validDate removalDay = false) :
    registerRetention6BA8b madeDay removalDay ifMissing = .invalidDate := by
  cases h with
  | inl hm => simp [registerRetention6BA8b, hm]
  | inr hr => simp [registerRetention6BA8b, hr]

theorem retention_origin_divergence_on_boundary (madeDay removalDay endDay : Nat)
    (ifMissing : Option Bool)
    (h : registerRetention6BA8b madeDay removalDay ifMissing = .originDivergenceReview endDay) :
    removalDay = endDay ∧ calendarEnd madeDay 18 ifMissing = some endDay ∧
      TemporalPeriods.Snapshot.cap59_s6BA_8_b.en.origin ≠
        TemporalPeriods.Snapshot.cap59_s6BA_8_b.tc.origin := by
  unfold registerRetention6BA8b at h
  have hdiv : TemporalPeriods.Snapshot.cap59_s6BA_8_b.en.origin ≠
      TemporalPeriods.Snapshot.cap59_s6BA_8_b.tc.origin := by decide +kernel
  split at h
  · contradiction
  · split at h
    · contradiction
    · split at h
      · contradiction
      · cases hc : calendarEnd madeDay 18 ifMissing with
        | none => simp [hc] at h
        | some e =>
          simp [hc] at h
          split at h
          · contradiction
          · split at h
            · rename_i heq
              cases h
              exact ⟨heq, rfl, hdiv⟩
            · contradiction

theorem retention_prohibited_before_end (madeDay removalDay endDay : Nat) (ifMissing : Option Bool)
    (h : registerRetention6BA8b madeDay removalDay ifMissing = .removalProhibited endDay) :
    removalDay < endDay ∧ calendarEnd madeDay 18 ifMissing = some endDay := by
  unfold registerRetention6BA8b at h
  split at h
  · contradiction
  · split at h
    · contradiction
    · split at h
      · contradiction
      · cases hc : calendarEnd madeDay 18 ifMissing with
        | none => simp [hc] at h
        | some e =>
          simp [hc] at h
          split at h
          · rename_i hlt
            cases h
            exact ⟨hlt, rfl⟩
          · split at h <;> contradiction

theorem retention_not_barred_after_end (madeDay removalDay endDay : Nat) (ifMissing : Option Bool)
    (h : registerRetention6BA8b madeDay removalDay ifMissing = .removalNotBarredBy8b endDay) :
    endDay < removalDay ∧ calendarEnd madeDay 18 ifMissing = some endDay := by
  unfold registerRetention6BA8b at h
  split at h
  · contradiction
  · split at h
    · contradiction
    · split at h
      · contradiction
      · cases hc : calendarEnd madeDay 18 ifMissing with
        | none => simp [hc] at h
        | some e =>
          simp [hc] at h
          split at h
          · contradiction
          · split at h
            · contradiction
            · rename_i hlt heq
              cases h
              exact ⟨by omega, rfl⟩

/-! ## Subsections (9)–(11) · replacement preserves original expiry · 遺失、污損或銷毀的補發證明書

Paired statutory text (`s. 6BA(9)`, `Cap. 59`, `s6BA_9`, 28 April 2023 edition):
- EN: "(9) Where a relevant certificate which has not expired has been lost,
  defaced or destroyed, the relevant person to whom it was issued shall,
  unless he has ceased to be employed at a relevant industrial undertaking, as
  soon as is reasonably practicable make an application to the Commissioner to
  be issued a replacement relevant certificate in the same terms (and any such
  application may consist of, or require the accompaniment of, a statutory
  declaration made by the person as to the loss, defacement or destruction of
  the certificate)."
- ZH: 「(9) 凡有效期未屆滿的有關證明書已遺失、污損或銷毀，獲發給該證明書的有關人士除非已不再
  受僱於有關工業經營，否則須在合理切實可行範圍內，盡快向處長提出要求補發條款相同的有關證明
  書的申請，任何該等申請可包括或規定須附同該人所作的關於該證明書的遺失、污損或銷毀的法定聲
  明。」

Paired statutory text (`s. 6BA(10)`, `Cap. 59`, `s6BA_10`, 28 April 2023 edition):
- EN: "(10) The Commissioner shall issue or cause to be issued a replacement
  relevant certificate pursuant to an application under subsection (9) upon
  being satisfied that the relevant certificate which it will replace has in
  fact been lost, defaced or destroyed."
- ZH: 「(10) 如有人根據第(9)款提出申請要求補發證明書以替補某份有關證明書，而處長信納該有
  關證明書確實已遺失、污損或銷毀，則處長須應申請補發或安排補發有關證明書。」

Paired statutory text (`s. 6BA(11)`, `Cap. 59`, `s6BA_11`, 28 April 2023 edition):
- EN: "(11) A replacement relevant certificate issued pursuant to an
  application under subsection (9) shall, for the purposes of this Ordinance,
  have the same effect as the relevant certificate which it replaces."
- ZH: 「(11) 就本條例而言，應根據第(9)款提出的申請而補發的有關證明書具有與被替補的有關證
  明書相同的效力。」

Note: standalone `s. 6BA(9)` application triggering is already covered by `applyAgain` in
`HKLaw/ContributionExamples.lean`; this section models the `(9)–(11)` replacement issuance and
original-expiry preservation chain.
-/

/-- Facts for `s. 6BA(9)–(11)`, distinguishing whether the certificate holder is
currently employed (`currentlyEmployed` — gating the ongoing personal duty to
apply under `(9)`) from whether a valid `(9)` application was made while still
employed (`appliedUnder9WhileEmployed` — triggering the Commissioner's duty to
issue under `(10)` and the same-effect rule under `(11)` even if the worker
subsequently leaves employment before the replacement is issued). -/
structure ReplacementFacts where
  unexpired : Bool
  lostDefacedOrDestroyed : Bool
  currentlyEmployed : Bool
  appliedUnder9WhileEmployed : Bool
  commissionerSatisfied : Option Bool
  replacementIssued : Bool
  originalExpiry : Nat
  deriving Repr, DecidableEq

inductive ReplacementOutcome where
  | replacedSameExpiry (expiry : Nat)
  | dutyToIssuePendingIssue (expiry : Nat)
  | awaitingApplication
  | noDutyToApplyAfterCessation
  | awaitingSatisfaction
  | notRequiredOrDenied
  | invalidExpiry
  deriving Repr, DecidableEq

/-- Personal duty to apply under `s. 6BA(9)`: active only while the holder of an
unexpired lost/defaced/destroyed certificate has not ceased employment at a
relevant industrial undertaking and has not yet applied. -/
def dutyToApply6BA9 (f : ReplacementFacts) : Bool :=
  validDate f.originalExpiry &&
  f.unexpired &&
  f.lostDefacedOrDestroyed &&
  f.currentlyEmployed &&
  !f.appliedUnder9WhileEmployed

/-- Lifecycle outcome across `s. 6BA(9)–(11)`: once `appliedUnder9WhileEmployed`
holds, leaving employment (`currentlyEmployed = false`) before issuance does not
extinguish the Commissioner's `(10)` issuance duty or the `(11)` same-expiry
effect of an issued replacement. -/
def replacementOutcome (f : ReplacementFacts) : ReplacementOutcome :=
  if !validDate f.originalExpiry then .invalidExpiry
  else if !f.unexpired || !f.lostDefacedOrDestroyed then .notRequiredOrDenied
  else if !f.appliedUnder9WhileEmployed then
    if f.currentlyEmployed then .awaitingApplication else .noDutyToApplyAfterCessation
  else match f.commissionerSatisfied with
    | some false => .notRequiredOrDenied
    | none => .awaitingSatisfaction
    | some true =>
      if f.replacementIssued then .replacedSameExpiry f.originalExpiry
      else .dutyToIssuePendingIssue f.originalExpiry

def replacementExpiry (f : ReplacementFacts) : Option Nat :=
  match replacementOutcome f with
  | .replacedSameExpiry d => some d
  | _ => none

theorem replacement_requires_application_and_issue (f : ReplacementFacts) (d : Nat)
    (h : replacementExpiry f = some d) :
    d = f.originalExpiry ∧ validDate d = true ∧ f.unexpired = true ∧
      f.lostDefacedOrDestroyed = true ∧ f.appliedUnder9WhileEmployed = true ∧
      f.commissionerSatisfied = some true ∧ f.replacementIssued = true := by
  unfold replacementExpiry replacementOutcome at h
  by_cases hv : validDate f.originalExpiry = true
  · cases hu : f.unexpired
    · simp [hv, hu] at h
    · cases hl : f.lostDefacedOrDestroyed
      · simp [hv, hu, hl] at h
      · cases ha : f.appliedUnder9WhileEmployed
        · cases hc : f.currentlyEmployed <;> simp [hv, hu, hl, ha, hc] at h
        · cases hs : f.commissionerSatisfied with
          | none => simp [hv, hu, hl, ha, hs] at h
          | some b =>
            cases b
            · simp [hv, hu, hl, ha, hs] at h
            · cases hi : f.replacementIssued
              · simp [hv, hu, hl, ha, hs, hi] at h
              · simp [hv, hu, hl, ha, hs, hi] at h
                subst h
                exact ⟨rfl, hv, rfl, rfl, rfl, rfl, rfl⟩
  · simp [hv] at h

theorem replacement_expiry_preserves_original :
    ∀ f d, replacementExpiry f = some d → d = f.originalExpiry := by
  intro f d h
  exact (replacement_requires_application_and_issue f d h).1

/-- Applying while employed (`appliedUnder9WhileEmployed = true`) and leaving
    before issue (`currentlyEmployed = false`) excuses any further `(9)` duty to
    apply while preserving `(10)` issuance duty and `(11)` same-expiry effect. -/
theorem replacement_survives_departure_after_application :
    let pendingLeft : ReplacementFacts := ⟨true, true, false, true, some true, false, 20280115⟩
    let issuedLeft : ReplacementFacts := ⟨true, true, false, true, some true, true, 20280115⟩
    let leftBeforeApply : ReplacementFacts := ⟨true, true, false, false, none, false, 20280115⟩
    dutyToApply6BA9 pendingLeft = false ∧
    replacementOutcome pendingLeft = .dutyToIssuePendingIssue 20280115 ∧
    replacementOutcome issuedLeft = .replacedSameExpiry 20280115 ∧
    replacementExpiry issuedLeft = some 20280115 ∧
    dutyToApply6BA9 leftBeforeApply = false ∧
    replacementOutcome leftBeforeApply = .noDutyToApplyAfterCessation := by
  decide +kernel

/-! ## Subsections (12)–(16) and (19) · offences, defences and Cap. 57 guard · 罪行、免責辯護及第57章保障

Paired statutory text (`s. 6BA(12)`, `Cap. 59`, `s6BA_12`, 28 April 2023 edition):
- EN: "(12) Subject to subsection (13), a proprietor who contravenes
  subsection (5) commits an offence and is liable on conviction to a fine at
  level 6. (Amended 5 of 2023 s. 5)"
- ZH: 「(12) 除第(13)款另有規定外，任何東主違反第(5)款，即屬犯罪，一經定罪，可處第6
  級罰款。 (由2023年第5號第5條修訂)」

Paired statutory text (`s. 6BA(13)`, `Cap. 59`, `s6BA_13`, 28 April 2023 edition):
- EN: "(13) It shall be a defence to a prosecution for an offence under
  subsection (12) for the proprietor to show that he believed, and that it was
  reasonable for him to believe, that the relevant person to whom the offence
  relates had been issued with a relevant certificate and that the certificate
  had not expired."
- ZH: 「(13) 在檢控第(12)款所訂的罪行時，如有關東主證明他相信(而他如此相信是合理的)該
  罪行關乎的有關人士已獲發給有關證明書並且該證明書的有效期未屆滿，即可以此作為免責辯護。」

Paired statutory text (`s. 6BA(14)`, `Cap. 59`, `s6BA_14`, 28 April 2023 edition):
- EN: "(14) A relevant person employed at a relevant industrial undertaking
  who— (a) makes a statement referred to in subsection (7)(c); and (b) is not
  a person who has been issued a relevant certificate which has not expired at
  the time of making that statement, commits an offence and is liable to a
  fine at level 3."
- ZH: 「(14) 任何受僱於有關工業經營的有關人士 —— (a) 作出第(7)(c)款所提述的聲
  明；而 (b) 在作出該聲明時並非已獲發給有效期未屆滿的有關證明書， 即屬犯罪，可處第3
  級罰款。」

Paired statutory text (`s. 6BA(15)`, `Cap. 59`, `s6BA_15`, 28 April 2023 edition):
- EN: "(15) A relevant person who, without reasonable excuse, contravenes
  subsection (7)(d) commits an offence and is liable to a fine at level 3."
- ZH: 「(15) 任何有關人士無合理辯解而違反第(7)(d)款，即屬犯罪，可處第3級罰款。」

Paired statutory text (`s. 6BA(16)`, `Cap. 59`, `s6BA_16`, 28 April 2023 edition):
- EN: "(16) A proprietor who contravenes subsection (8) commits an offence and
  is liable on conviction to a fine at level 4. (Amended 5 of 2023 s. 5)"
- ZH: 「(16) 任何東主違反第(8)款，即屬犯罪，一經定罪，可處第4級罰款。 (由2023年第
  5號第5條修訂)」

Paired statutory text (`s. 6BA(19)`, `Cap. 59`, `s6BA_19`, 28 April 2023 edition):
- EN: "(19) For the avoidance of doubt, it is hereby declared that subsection
  (5)(b) shall not operate to entitle an employer to terminate the contract of
  employment of an employee otherwise than in accordance with the provisions
  of the Employment Ordinance (Cap. 57) in the case of an employee within the
  meaning of section 2(1) of that Ordinance."
- ZH: 「(19) 為免生疑問，現宣布：就《僱傭條例》(第57章)第2(1)條所指的僱員而言，除按
  照該條例的條文外，第(5)(b)款的施行並不令任何僱主有權終止任何僱員的僱傭合約。」
-/

inductive OffenceFacts where
  | employ12 (contravened5 : Option Bool) (believed13 : Option Bool) (reasonable13 : Option Bool)
  | falseStatement14 (madeStatement7c : Option Bool) (heldUnexpiredCert : Option Bool)
  | officerProduction15 (contravened7d : Option Bool) (reasonableExcuse : Option Bool)
  | register16 (contravened8 : Option Bool)
  deriving Repr, DecidableEq

inductive LiabilityResult where
  | liable (level : Nat) (hkd : Nat)
  | defenceEstablished
  | noContravention
  | unknown
  deriving Repr, DecidableEq

/-- Statutory defence contrast: `(12)` carries `(13)` reasonable belief, `(15)` carries
`reasonable excuse`, while `(14)` is strict on lacking an unexpired certificate and `(16)`
states no `(13)`-style defence. Fine amounts match `HKLaw.Fines.Snapshot.batch058`. -/
def assessOffence : OffenceFacts → LiabilityResult
  | .employ12 (some false) _ _ => .noContravention
  | .employ12 none _ _ => .unknown
  | .employ12 (some true) believed reasonable =>
    match believed, reasonable with
    | some true, some true => .defenceEstablished
    | some false, _ | _, some false => .liable 6 100000
    | _, _ => .unknown
  | .falseStatement14 (some false) _ => .noContravention
  | .falseStatement14 _ (some true) => .noContravention
  | .falseStatement14 (some true) (some false) => .liable 3 10000
  | .falseStatement14 _ _ => .unknown
  | .officerProduction15 (some false) _ => .noContravention
  | .officerProduction15 none _ => .unknown
  | .officerProduction15 (some true) (some true) => .defenceEstablished
  | .officerProduction15 (some true) (some false) => .liable 3 10000
  | .officerProduction15 (some true) none => .unknown
  | .register16 (some false) => .noContravention
  | .register16 (some true) => .liable 4 25000
  | .register16 none => .unknown

theorem offence12_reasonable_belief_defence (believed reasonable : Option Bool) :
    assessOffence (.employ12 (some true) believed reasonable) = .defenceEstablished ↔
      believed = some true ∧ reasonable = some true := by
  cases believed with
  | none =>
    cases reasonable with
    | none => simp [assessOffence]
    | some r => cases r <;> simp [assessOffence]
  | some b =>
    cases reasonable with
    | none => cases b <;> simp [assessOffence]
    | some r => cases b <;> cases r <;> simp [assessOffence]

theorem offence14_strict_on_unexpired_status (held : Option Bool) :
    assessOffence (.falseStatement14 (some true) held) = .liable 3 10000 ↔
      held = some false := by
  cases held with
  | none => simp [assessOffence]
  | some b => cases b <;> simp [assessOffence]

theorem offence15_reasonable_excuse_defence (excuse : Option Bool) :
    assessOffence (.officerProduction15 (some true) excuse) = .defenceEstablished ↔
      excuse = some true := by
  cases excuse with
  | none => simp [assessOffence]
  | some b => cases b <;> simp [assessOffence]

theorem offence16_no_defence_when_contravened :
    assessOffence (.register16 (some true)) = .liable 4 25000 := by
  rfl

theorem training_statement_precludes_s6ba14 (w : Charter.World)
    (h : Community.Examples.statement.eval w = .engaged) :
    assessOffence (.falseStatement14 (some true) (unique? w.facts "unexpired")) =
      .noContravention := by
  have hunexp : unique? w.facts "unexpired" = some true :=
    ((Community.Training.statement_iff w).mp h).1.2.2.2.2
  simp [assessOffence, hunexp]

inductive Termination19Status where
  | outsideSection19
  | barredFromSolely5bTermination
  | cap57RouteRequiredAndMet
  | unknown
  deriving Repr, DecidableEq

/-- `s. 6BA(19)` declares non-entitlement to terminate solely under `(5)(b)` for Cap. 57
s. 2(1) employees. Non-Cap. 57 workers are outside `(19)` (not affirmatively permitted to
terminate), and complying with Cap. 57 is a Cap. 57 route rather than termination solely
under `(5)(b)`. -/
def classifyTermination19 (employeeUnderCap57s2 inAccordanceWithCap57 : Option Bool) :
    Termination19Status :=
  match employeeUnderCap57s2 with
  | some false => .outsideSection19
  | none => .unknown
  | some true =>
    match inAccordanceWithCap57 with
    | some false => .barredFromSolely5bTermination
    | some true => .cap57RouteRequiredAndMet
    | none => .unknown

theorem termination19_outside_when_not_cap57_employee (cap57 : Option Bool) :
    classifyTermination19 (some false) cap57 = .outsideSection19 := by
  rfl

theorem termination19_barred_iff (emp cap57 : Option Bool) :
    classifyTermination19 emp cap57 = .barredFromSolely5bTermination ↔
      emp = some true ∧ cap57 = some false := by
  cases emp with
  | none => simp [classifyTermination19]
  | some e =>
    cases cap57 with
    | none => cases e <;> simp [classifyTermination19]
    | some c => cases e <;> cases c <;> simp [classifyTermination19]

theorem termination19_cap57_route_iff (emp cap57 : Option Bool) :
    classifyTermination19 emp cap57 = .cap57RouteRequiredAndMet ↔
      emp = some true ∧ cap57 = some true := by
  cases emp with
  | none => simp [classifyTermination19]
  | some e =>
    cases cap57 with
    | none => cases e <;> simp [classifyTermination19]
    | some c => cases e <;> cases c <;> simp [classifyTermination19]

end HKLaw.Cap59SafetyTraining
