import Std

/-!
# Cap. 59 s. 6BA mandatory safety training lifecycle · 第 59 章第 6BA 條強制安全訓練

Composes `Cap. 59 s. 6BA(1)–(19)` (28 April 2023 edition) together with the
appointed-day notice `Cap. 59AH` (`1 May 2001`).
https://www.elegislation.gov.hk/hk/cap59/s6BA

All calendar computations use integer `YYYYMMDD` dates and leave external
reasonableness/satisfaction findings as explicit inputs.

Official source: `Cap. 59` (28 April 2023 edition), `Cap. 59AH` (28 January 2021 edition).
HKeL release: `a06088fd2679d2bf48262ac6`.
Credit: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK. The Government of the Hong Kong Special Administrative Region and relevant organisations retain intellectual property rights in the data.
HKeL links: https://www.elegislation.gov.hk/hk/cap59!en · https://www.elegislation.gov.hk/hk/cap59!zh-Hant-HK · https://www.elegislation.gov.hk/hk/cap59AH!en · https://www.elegislation.gov.hk/hk/cap59AH!zh-Hant-HK
-/

namespace HKLaw.Cap59SafetyTraining

/-! ## Definitions, appointed-day power and Cap. 59AH · 釋義、指定日期權力及第59AH章公告

Paired statutory text (`s. 6BA(1)`, `Cap. 59`, `s6BA_1`, 28 April 2023 edition):
- EN: "(1) In this section— appointed day (指定日期) means the day appointed under
  subsection (17); certificate (證明書) means a certificate referred to in
  subsection (2); equivalent document (同等文件) means a document recognized by
  the Commissioner for the purposes of section 6BA(7)(a) as being equivalent
  to a person’s relevant certificate; (Added 22 of 2014 s. 41) relevant
  certificate (有關證明書), in relation to a relevant person employed at a relevant
  industrial undertaking, means the certificate issued to the person in
  respect of his attendance at the relevant safety training course which
  relates to that undertaking; relevant industrial undertaking (有關工業經營) means
  an industrial undertaking the subject of a notice under subsection (2);
  relevant person (有關人士), in relation to a relevant industrial undertaking,
  means a person the subject of a notice under subsection (2) in the case of
  that undertaking; relevant safety training course (有關安全訓練課程), in relation to
  a relevant person, means the safety training course the subject of a notice
  under subsection (2) in the case of the class of persons to which that
  person belongs."
- ZH: 「(1) 在本條中 —— 同等文件 (equivalent document)指獲處長認可
  為就第6BA(7)(a)條而言等同於某人的有關證明書的文件； (由2014年第22號第41
  條增補) 有關人士 (relevant person)就某有關工業經營而言，指根據第(2)
  款就該工業經營而發布的公告所指的人； 有關工業經營 (relevant industrial
  undertaking)指根據第(2)款發布的公告所指的工業經營； 有關安全訓練課程 (
  relevant safety training course)就某有關人士而言，指根據
  第(2)款就該人所屬的某類人士而發布的公告所指的安全訓練課程； 有關證明書 (relevant
  certificate)就受僱於有關工業經營的有關人士而言，指就該人修讀與該工業經營有關
  的有關安全訓練課程而發給該人的證明書； 指定日期 (appointed day)指根據第(
  17)款指定的日期； 證明書 (certificate)指第(2)款提述的證明書。」

Paired statutory text (`s. 6BA(17)`, `Cap. 59`, `s6BA_17`, 28 April 2023 edition):
- EN: "*(17) The Secretary for Education and Manpower may, by notice in the
  Gazette, appoint a day for the purposes of subsections (5), (7) and (8)."
- ZH: 「*(17) 教育統籌局局長可藉憲報公告，為第(5)、(7)及(8)款的目的而指定某日期。」

Paired statutory text (`s. 6BA(18)`, `Cap. 59`, `s6BA_18`, 28 April 2023 edition):
- EN: "(18) A notice under subsection (17) is subsidiary legislation."
- ZH: 「(18) 第(17)款所指的公告是附屬法例。」

Paired statutory text (`Cap. 59AH`, `Cap. 59AH`, `doc`, 28 January 2021 edition):
- EN: "Factories and Industrial Undertakings Ordinance (Cap. 59) (Appointed
  Day under Section 6BA(17)) Notice (Cap. 59, section 6BA(17)) [9 March 2001]
  (Format changes—E.R. 7 of 2020) Under section 6BA(17) of the Factories and
  Industrial Undertakings Ordinance, I appoint 1 May 2001 for the purposes of
  section 6BA(5), (7) and (8) of the Ordinance."
- ZH: 「《〈工廠及工業經營條例〉(第59章)(第6BA(17)條所指的指定日期)公告》 (第59
  章第6BA(17)條) [2001年3月9日] (格式變更——2020年第7號編輯修訂紀
  錄) 現根據《工廠及工業經營條例》第6BA(17)條，為該條例第6BA(5)、(7)及(
  8)條的目的而指定2001年5月1日。」
-/

def appointedDay59AH : Nat := 20010501

/-! ## Subsections (2)–(4) · course recognition, earlier attendance and equivalent training · 課程承認、先前修讀及相等訓練

Paired statutory text (`s. 6BA(2)`, `Cap. 59`, `s6BA_2`, 28 April 2023 edition):
- EN: "(2) The Commissioner may, by notice in the Gazette, or by notice in
  writing published in such other manner as the Commissioner thinks fit,
  recognize a safety training course— (a) for a class of persons— (i) employed
  at an industrial undertaking specified in column 1 of Schedule 4; and (ii)
  belonging to the persons specified opposite the undertaking in column 2 of
  that Schedule; and (b) in respect of which a certificate is issued to a
  person who attends the course."
- ZH: 「(2) 處長可藉憲報公告或以其認為適當的其他方式發布的書面公告，承認符合以下說明的某項安
  全訓練課程 —— (a) 為 —— (i) 受僱於附表4第1欄指明的工業經營；並 (ii)
  屬在該附表第2欄相對於該工業經營之處指明的人， 的一類人士而設的；及 (b) 修讀該課程
  的人會就該課程獲發給證明書。」

Paired statutory text (`s. 6BA(3)`, `Cap. 59`, `s6BA_3`, 28 April 2023 edition):
- EN: "(3) A certificate issued to a person who attends a safety training
  course which is subsequently recognized under subsection (2) shall, unless
  otherwise provided in the notice under that subsection recognizing the
  course, for the purposes of this Ordinance have the same effect as a
  certificate issued to a person who attends the course on or after the day on
  which the course is so recognized."
- ZH: 「(3) 如任何人修讀某項安全訓練課程而獲發給證明書，而該課程其後根據第(2)款於某日獲承
  認，則就本條例而言，該份證明書具有與任何人在該日或其後修讀該課程而獲發給的證明書相同的效
  力；但如根據該款發布以承認該課程的公告另有訂定，則屬例外。」

Paired statutory text (`s. 6BA(4)`, `Cap. 59`, `s6BA_4`, 28 April 2023 edition):
- EN: "(4) Where the Commissioner is satisfied that a relevant person has
  undergone training— (a) equivalent to the training provided by a relevant
  safety training course; and (b) of a standard not less than the standard of
  the training provided by that course, then— (i) the Commissioner may issue
  or cause to be issued to the person a certificate in the same terms as the
  certificate that would have been issued to the person if he had attended
  that course; and (ii) the certificate so issued shall, for the purposes of
  this Ordinance, have the same effect as a certificate issued to a person who
  has attended that course."
- ZH: 「(4) 如處長信納某有關人士已通過符合以下說明的訓練 —— (a) 相等於由有關安全訓練
  課程所提供的訓練；及 (b) 所達標準並不低於該課程所提供的訓練所達標準， 則 —— (
  i) 處長可向該人發給或安排向該人發給證明書，該證明書的條款與倘若該人修讀該課程則本會發
  給的證明書相同；及 (ii) 就本條例而言，如此發給的證明書具有與發給修讀該課程的人的證
  明書相同的效力。」
-/

inductive NoticeKind where
  | gazetteNotice
  | otherPublishedWrittenNotice
  deriving Repr, DecidableEq

structure RecognitionFacts where
  notice : Option NoticeKind
  attendedBeforeRecognition : Bool
  noticeProvidesOtherwise : Bool
  deriving Repr, DecidableEq

def courseRecognized (r : RecognitionFacts) : Bool :=
  r.notice.isSome

def preRecognitionCertificateEquivalent (r : RecognitionFacts) : Bool :=
  r.notice.isSome && r.attendedBeforeRecognition && !r.noticeProvidesOtherwise

/-! ## Subsection (6) · certificate expiry distinguishing unchecked vs absent · 證明書屆滿日期

Paired statutory text (`s. 6BA(6)`, `Cap. 59`, `s6BA_6`, 28 April 2023 edition):
- EN: "(6) A certificate shall expire on— (a) the day specified in the
  certificate, being a day not less than 1 year, and not more than 3 years,
  after the day on which the certificate was issued; (b) if no such day is
  specified, on the expiration of 3 years after the day on which the
  certificate was issued."
- ZH: 「(6) 證明書 —— (a) 的有效期在證明書指明的日期屆滿，而該日期須是證明書發出當日
  後1年至3年期間內的某日； (b) 如沒有指明屆滿日期，則其有效期在其發出當日後3年屆滿
  之時屆滿。」
-/

inductive ExpiryResult where
  | specifiedDay (yyyymmdd : Nat)
  | defaultThreeYears
  | unknownUnchecked
  | noCertificate
  deriving Repr, DecidableEq

def resolveExpiry6BA6 (certificateIssued : Bool) (specifiedDay : Option (Option Nat)) : ExpiryResult :=
  if !certificateIssued then .noCertificate
  else match specifiedDay with
    | none => .unknownUnchecked
    | some none => .defaultThreeYears
    | some (some d) => .specifiedDay d

theorem unchecked_expiry_not_defaulted :
    resolveExpiry6BA6 true none = .unknownUnchecked ∧
    resolveExpiry6BA6 true (some none) = .defaultThreeYears ∧
    resolveExpiry6BA6 true (some (some 20260501)) = .specifiedDay 20260501 ∧
    resolveExpiry6BA6 false none = .noCertificate := by
  decide

/-! ## Subsections (5), (7) and (8) · hiring prohibition, grace period, carrying and register duties · 僱用限制、寬限期、攜帶出示及紀錄冊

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

Paired statutory text (`s. 6BA(7)`, `Cap. 59`, `s6BA_7`, 28 April 2023 edition):
- EN: "(7) On and after the appointed day, it shall be the duty of every
  relevant person employed at a relevant industrial undertaking who has been
  issued a relevant certificate which has not expired to— (a) carry with the
  person the certificate or an equivalent document while at work at the
  undertaking; (Amended 22 of 2014 s. 41) (b) produce the certificate upon
  demand by— (i) subject to paragraph (c), the proprietor of the undertaking
  or an agent of the proprietor authorized by the proprietor for the purpose;
  or (ii) subject to paragraph (d), an occupational safety officer; (c) if
  unable to comply with a demand under paragraph (b)(i), make a statement— (i)
  subject to subparagraph (ii), in a register kept by the proprietor of the
  undertaking under subsection (8), that he has been issued the certificate
  and the certificate has not expired and containing such other particulars as
  are required by the register; and (ii) if and only if he has not made a like
  statement in that register on the day immediately preceding the day on which
  that demand is made; (d) if unable to comply with a demand under paragraph
  (b)(ii), produce the certificate at a place and within a period— (i)
  specified by the occupational safety officer who made the demand; and (ii)
  which are reasonable in all the circumstances."
- ZH: 「(7) 每名受僱於有關工業經營並已獲發給有關證明書(而該證明書的有效期未屆滿)的有關人士，
  自指定日期開始 —— (a) 均有責任在自己於該工業經營工作時，攜帶該證明書，或攜帶同等
  文件； (由2014年第22號第41條修訂) (b) 均有責任在以下人士要求下出示該證明
  書 —— (i) 除(c)段另有規定外，該工業經營的東主或該東主為此目的而授權的東主代理
  人；或 (ii) 除(d)段另有規定外，職業安全主任； (c) 在未能遵從根據(b)(i)
  段提出的要求出示該證明書的情況下 —— (i) (除第(ii)節另有規定外)均有責任在該
  工業經營的東主根據第(8)款備存的紀錄冊內作出他已獲發給證明書而該證明書的有效期未屆滿的
  聲明，而該聲明須包含紀錄冊所規定的其他詳情；而 (ii) 在他在緊接該東主提出要求當日之
  前一天未有在該紀錄冊內作出同樣聲明的情況下(亦只有在該情況下)他方可作出該聲明； (d)
  均有責任在未能遵從根據(b)(ii)段提出的要求出示該證明書的情況下，於 —— (i) 
  提出該要求的職業安全主任指明的；及 (ii) 在所有情況下均屬合理的， 地點及限期內出示
  該證明書。」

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

inductive EmploymentKind where
  | newHireOnOrAfterAppointedDay
  | existingBeforeAppointedDay
  | midEmploymentExpiry
  deriving Repr, DecidableEq

structure ComplianceFacts5 where
  today : Nat
  kind : EmploymentKind
  hasUnexpiredCertificate : Bool
  withinOneMonthGrace : Bool
  deriving Repr, DecidableEq

def mayEmploy6BA5 (f : ComplianceFacts5) : Bool :=
  if f.today < appointedDay59AH then true
  else if f.hasUnexpiredCertificate then true
  else match f.kind with
    | .newHireOnOrAfterAppointedDay => false
    | .existingBeforeAppointedDay | .midEmploymentExpiry => f.withinOneMonthGrace

theorem appointed_day_and_grace_boundaries :
    mayEmploy6BA5 ⟨20010430, .newHireOnOrAfterAppointedDay, false, false⟩ = true ∧
    mayEmploy6BA5 ⟨20010501, .newHireOnOrAfterAppointedDay, false, true⟩ = false ∧
    mayEmploy6BA5 ⟨20010501, .existingBeforeAppointedDay, false, true⟩ = true ∧
    mayEmploy6BA5 ⟨20010501, .existingBeforeAppointedDay, false, false⟩ = false ∧
    mayEmploy6BA5 ⟨20261226, .midEmploymentExpiry, false, true⟩ = true ∧
    mayEmploy6BA5 ⟨20261226, .midEmploymentExpiry, false, false⟩ = false := by
  decide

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
-/

structure ReplacementFacts where
  unexpired : Bool
  lostDefacedOrDestroyed : Bool
  ceasedEmployment : Bool
  commissionerSatisfied : Option Bool
  originalExpiry : Nat
  deriving Repr, DecidableEq

inductive ReplacementOutcome where
  | dutyToReplaceSameExpiry (expiry : Nat)
  | awaitingSatisfaction
  | notRequiredOrDenied
  deriving Repr, DecidableEq

def replacementOutcome (f : ReplacementFacts) : ReplacementOutcome :=
  if !f.unexpired || !f.lostDefacedOrDestroyed || f.ceasedEmployment then .notRequiredOrDenied
  else match f.commissionerSatisfied with
    | some true => .dutyToReplaceSameExpiry f.originalExpiry
    | some false => .notRequiredOrDenied
    | none => .awaitingSatisfaction

theorem replacement_preserves_original_expiry :
    replacementOutcome ⟨true, true, false, some true, 20280115⟩ =
      .dutyToReplaceSameExpiry 20280115 ∧
    replacementOutcome ⟨true, true, false, none, 20280115⟩ = .awaitingSatisfaction ∧
    replacementOutcome ⟨true, true, true, some true, 20280115⟩ = .notRequiredOrDenied ∧
    replacementOutcome ⟨false, true, false, some true, 20280115⟩ = .notRequiredOrDenied := by
  decide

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

def proprietorDefence13 (believed : Bool) (reasonableToBelieve : Bool) : Bool :=
  believed && reasonableToBelieve

def workerExcuseDefence15 (reasonableExcuse : Bool) : Bool :=
  reasonableExcuse

def mayTerminateContractSolelyUnder5b (employeeUnderCap57s2 : Bool) (inAccordanceWithCap57 : Bool) : Bool :=
  !employeeUnderCap57s2 || inAccordanceWithCap57

theorem termination19_guards_cap57_employees :
    mayTerminateContractSolelyUnder5b true false = false ∧
    mayTerminateContractSolelyUnder5b true true = true ∧
    mayTerminateContractSolelyUnder5b false false = true := by
  decide

end HKLaw.Cap59SafetyTraining
