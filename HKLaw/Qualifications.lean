import HKLaw.CivilDate

/-!
# Statutory savings and limited commencement

The review inventory is a set of questions raised by the dated sections.
A note, a classification or an XML status alone never decides legal effect.
-/
namespace HKLaw.Qualifications
open HKLaw.Charter

inductive Kind where
  | transition | externalTransition | partialAddition | partialAmendment
  | pendingPart | pendingWhole | externalPending | suspension | endedSuspension
  | proceeding | land | transfer | residential | desertion | marriage
  | accident | struckOff | exceptConnection | onlyConnection
  deriving DecidableEq, Repr, BEq

inductive Evidence where
  | bothCues | singleCue | englishNoteOnly
  deriving DecidableEq, Repr, BEq

structure Annotation where
  chapter : String
  sectionKey : String
  kind : Kind
  evidence : Evidence
  target : String
  authority : String
  deriving Repr

-- BEGIN reviewed section notes
def inventory : List Annotation := [
  ⟨"102A", "s46", .transition, .bothCues, "water-charges", "LN176/1996-s6"⟩,
  ⟨"104", "s22", .transfer, .bothCues, "22(2)", "LN130/2007-para8(d)+12"⟩,
  ⟨"104", "s28", .transfer, .bothCues, "28(7)(a)|28(7)(b)", "LN130/2007-para8(d)+12"⟩,
  ⟨"104", "s41", .transfer, .bothCues, "41(1)", "LN130/2007-para8(d)+12"⟩,
  ⟨"1053", "s12", .transition, .bothCues, "12(9)", "20/2011-s5"⟩,
  ⟨"109", "s68J", .partialAddition, .bothCues, "68J", "39/2025-LN99/2026"⟩,
  ⟨"1109", "s5", .transition, .bothCues, "officers-amendments", "23/2002-s65"⟩,
  ⟨"1141", "s12", .transition, .bothCues, "appointments", "26/2023-s4"⟩,
  ⟨"137", "s12", .transition, .bothCues, "regulations", "84/1992-s20"⟩,
  ⟨"151", "s26A", .suspension, .bothCues, "whole", "Cap151C-para2"⟩,
  ⟨"151", "s26B", .suspension, .bothCues, "whole", "Cap151C-para2"⟩,
  ⟨"151", "s26C", .suspension, .bothCues, "whole", "Cap151B-para2"⟩,
  ⟨"156", "s2", .partialAmendment, .bothCues, "2", "22/2024-LN146/2024+LN183/2024+LN54/2026"⟩,
  ⟨"156", "s4AA", .partialAddition, .bothCues, "4AA", "22/2024-LN146/2024"⟩,
  ⟨"156", "s4AAB", .partialAddition, .bothCues, "4AAB", "22/2024-LN146/2024"⟩,
  ⟨"156", "s4AAC", .partialAddition, .bothCues, "4AAC:pending-inline-4AAC(1)|4AAC(2)", "22/2024-LN146/2024"⟩,
  ⟨"156", "s4AAD", .partialAddition, .bothCues, "4AAD", "22/2024-LN146/2024"⟩,
  ⟨"156", "s5AC", .partialAddition, .bothCues, "5AC:pending-inline-5AC(2)(d)", "22/2024-LN146/2024"⟩,
  ⟨"156", "s5AD", .partialAddition, .bothCues, "5AD", "22/2024-LN146/2024"⟩,
  ⟨"156", "s5AE", .partialAddition, .bothCues, "5AE", "22/2024-LN146/2024"⟩,
  ⟨"156", "s5S", .partialAddition, .bothCues, "5S:pending-inline-5S(1)(c)", "22/2024-LN146/2024"⟩,
  ⟨"156", "s9F", .partialAddition, .bothCues, "9F", "22/2024-LN146/2024"⟩,
  ⟨"156", "s9I", .partialAddition, .bothCues, "9I", "22/2024-LN146/2024"⟩,
  ⟨"156", "s9L", .partialAddition, .bothCues, "9L", "22/2024-LN146/2024"⟩,
  ⟨"156", "s15A", .partialAmendment, .bothCues, "15A", "22/2024-LN146/2024"⟩,
  ⟨"156", "s19", .partialAmendment, .bothCues, "19:pending-inline-19(2)(b)", "22/2024-LN146/2024+LN183/2024+LN54/2026"⟩,
  ⟨"156", "s22", .partialAmendment, .bothCues, "22", "22/2024-LN146/2024+LN54/2026"⟩,
  ⟨"156", "s23", .partialAmendment, .bothCues, "23", "22/2024-LN146/2024+LN183/2024+LN54/2026"⟩,
  ⟨"156", "s27A", .partialAddition, .bothCues, "27A", "22/2024-LN146/2024+LN54/2026"⟩,
  ⟨"156", "s27D", .partialAddition, .bothCues, "27D", "22/2024-LN146/2024+LN183/2024+LN54/2026"⟩,
  ⟨"159", "s27", .transition, .bothCues, "s7-amendment", "42/2000-s17"⟩,
  ⟨"159", "s31A", .transition, .bothCues, "QC-status", "94/1997-Sch2-s2"⟩,
  ⟨"159", "s34", .transition, .bothCues, "s8(1)-amendment", "94/1997-Sch2-s3"⟩,
  ⟨"159", "s73D", .transition, .bothCues, "s4-amendment", "27/1998-s6"⟩,
  ⟨"159", "s73E", .transition, .bothCues, "s4-amendment", "27/1998-s6"⟩,
  ⟨"159", "s73F", .transition, .bothCues, "s4-amendment", "27/1998-s6"⟩,
  ⟨"159R", "s9A", .transition, .bothCues, "9A-addition", "LN264/2000-s2"⟩,
  ⟨"159S", "s5", .transition, .bothCues, "s2-amendment", "LN163/2009-s3"⟩,
  ⟨"179", "s13", .desertion, .bothCues, "former-13(3)", "29/1995-s18"⟩,
  ⟨"179", "s20", .marriage, .singleCue, "former-20", "33/1972-s26(2)"⟩,
  ⟨"201", "s14C", .transition, .bothCues, "former-14C", "48/1996-s18"⟩,
  ⟨"213", "s39", .transfer, .bothCues, "39(1)|39(1B)", "LN130/2007-para9(r)+12"⟩,
  ⟨"219", "s34A", .land, .bothCues, "34A-undivided-shares", "94/1997-Sch2-s4+LN413/1997"⟩,
  ⟨"232", "s31", .transition, .bothCues, "s6-amendment", "6/2009-s30"⟩,
  ⟨"232", "s37", .transition, .bothCues, "ss7+29-amendments", "6/2009-s30"⟩,
  ⟨"234", "s25", .transition, .bothCues, "25(1)(dc)", "6/2009-s30"⟩,
  ⟨"234A", "s254", .transition, .bothCues, "254(b)(ii)|254(b)(iii)", "6/2009-s30"⟩,
  ⟨"243A", "s3", .transition, .bothCues, "3(1)", "15/2005-ss21-22"⟩,
  ⟨"25", "s23", .endedSuspension, .singleCue, "101/1997", "Cap538-s4(1)-(2)+135/1997-s14(2)"⟩,
  ⟨"261", "s7", .transition, .bothCues, "7(2)(e)", "23/2002-s25"⟩,
  ⟨"279", "s59", .transition, .bothCues, "s5-amendments", "1/2004-s14"⟩,
  ⟨"279", "s74A", .transition, .bothCues, "former-75-77+substitution-74A", "8/2001-s16"⟩,
  ⟨"282", "s55", .accident, .bothCues, "amending-ss2-10+13-14|55(7)-amending-ss2-7", "1/1995-s18+67/1996-s8+LN548/1996-check"⟩,
  ⟨"283", "s17B", .transition, .bothCues, "17B-amendment", "24/1995-s10"⟩,
  ⟨"283", "s20", .externalTransition, .bothCues, "7A-amendment", "8/2003-s4"⟩,
  ⟨"296", "s2", .transfer, .bothCues, "2(3)", "LN130/2007-para2(d)+12"⟩,
  ⟨"32", "s265", .struckOff, .bothCues, "former-265(1)(da)|290A|290B|290E", "30/1999-s43"⟩,
  ⟨"322A", "s17", .transition, .bothCues, "s15-amendment", "6/2009-s30"⟩,
  ⟨"336", "s69", .transfer, .bothCues, "69(3A)", "LN130/2007-para11(i)+12"⟩,
  ⟨"342B", "s15", .transition, .bothCues, "15(b)", "6/2009-s30"⟩,
  ⟨"360", "s2", .transition, .bothCues, "levy-amendments", "3/2004-s40"⟩,
  ⟨"360", "s47", .transition, .bothCues, "levy-amendments", "3/2004-s40"⟩,
  ⟨"365", "s2", .transfer, .bothCues, "2(1):Secretary", "LN130/2007-para4(n)+12"⟩,
  ⟨"369AM", "s83", .transition, .singleCue, "83-amendment", "LN37/2000-s8"⟩,
  ⟨"374Z", "s5", .exceptConnection, .bothCues, "except-as-to-4", "LN216/2021"⟩,
  ⟨"374Z", "s6", .exceptConnection, .bothCues, "except-as-to-4", "LN216/2021"⟩,
  ⟨"380", "s2", .transition, .bothCues, "wages|wages-in-lieu-of-notice", "15/1993-s4"⟩,
  ⟨"380", "s16", .transition, .bothCues, "marked-limits|16(2B)", "LN145/2022-(b)-(c)+LN46/2025-(b)-(c)+77/1999-s3"⟩,
  ⟨"380", "s24", .transition, .bothCues, "severance-payments", "45/1991-s5"⟩,
  ⟨"4", "s21F", .transfer, .englishNoteOnly, "21F(3A)", "LN130/2007-para11(a)+12"⟩,
  ⟨"400", "s7", .pendingWhole, .bothCues, "7", "local-note"⟩,
  ⟨"400", "s13", .pendingPart, .bothCues, "13(1)(b)", "local-note"⟩,
  ⟨"400", "s14", .pendingPart, .bothCues, "14(3)", "local-note"⟩,
  ⟨"401", "s18", .transition, .bothCues, "pension-saving", "20/1997-s23(2)+Cap517-s33(2)+Cap518-s33(2)"⟩,
  ⟨"448G", "s12", .pendingPart, .bothCues, "12(2)(c)", "local-note"⟩,
  ⟨"463", "s3", .pendingPart, .bothCues, "3(5)", "local-note"⟩,
  ⟨"463B", "s4", .transfer, .bothCues, "4(1)", "LN130/2007-para8(ao)+12"⟩,
  ⟨"465", "s2", .transfer, .bothCues, "2:Secretary", "LN130/2007-para9(aj)+12"⟩,
  ⟨"484", "s27F", .transition, .bothCues, "appeal-amendments", "11/2002-s5"⟩,
  ⟨"485A", "s122", .transition, .bothCues, "MPF-amendments", "29/2002-s15+1/2015-Part8"⟩,
  ⟨"485A", "s123", .transition, .bothCues, "MPF-amendments", "29/2002-s15"⟩,
  ⟨"485A", "s131", .transition, .bothCues, "MPF-amendments", "1/2015-Part8"⟩,
  ⟨"485F", "s1", .transition, .bothCues, "MPF-amendments", "1/2015-Part8"⟩,
  ⟨"485G", "s4", .transition, .singleCue, "MPF-amendments", "11/2009-s24"⟩,
  ⟨"487", "s65", .transfer, .bothCues, "65(3)", "LN130/2007-para9(ak)+12"⟩,
  ⟨"487", "s86", .transfer, .bothCues, "86(1)", "LN130/2007-para9(ak)+12"⟩,
  ⟨"487", "s87", .transfer, .bothCues, "87(1)", "LN130/2007-para9(ak)+12"⟩,
  ⟨"49", "s10", .transfer, .bothCues, "10(d)", "LN130/2007-para7(a)+12"⟩,
  ⟨"499", "s16", .transition, .bothCues, "16(8)", "8/2002-s23"⟩,
  ⟨"503", "s3", .transition, .bothCues, "3(5)", "8/2002-s25"⟩,
  ⟨"511", "s36", .residential, .bothCues, "HK-wholly-or-primarily-human-habitation", "LN190/1999"⟩,
  ⟨"511", "s37", .residential, .bothCues, "HK-wholly-or-primarily-human-habitation", "LN190/1999"⟩,
  ⟨"511", "s44", .residential, .bothCues, "HK-wholly-or-primarily-human-habitation", "LN190/1999"⟩,
  ⟨"511", "s45", .residential, .bothCues, "HK-wholly-or-primarily-human-habitation", "LN190/1999"⟩,
  ⟨"511", "s46", .residential, .bothCues, "HK-wholly-or-primarily-human-habitation", "LN190/1999"⟩,
  ⟨"511", "s47", .residential, .bothCues, "HK-wholly-or-primarily-human-habitation", "LN190/1999"⟩,
  ⟨"511", "s48", .residential, .bothCues, "HK-wholly-or-primarily-human-habitation", "LN190/1999"⟩,
  ⟨"541B", "s9", .transfer, .bothCues, "9(6A)(b):replaced-14/2021-s39", "LN130/2007-para1(b)+12"⟩,
  ⟨"541I", "s81", .transfer, .bothCues, "81(4)(b)", "LN130/2007-para1(e)+12"⟩,
  ⟨"541J", "s55", .transfer, .bothCues, "55(b)(ii)", "LN130/2007-para1(f)+12"⟩,
  ⟨"542", "s3", .transfer, .bothCues, "3(2A)(a)(ii)|3(2B):repealed-14/2021-s269", "LN130/2007-para1(h)+12"⟩,
  ⟨"542", "s20U", .transfer, .bothCues, "20U(2)(b)(ii)", "LN130/2007-para1(h)+12"⟩,
  ⟨"542", "s67", .transfer, .bothCues, "67(4)|67(5)|67(6):(4)-repealed-18/2011-s9", "LN130/2007-para1(h)+12"⟩,
  ⟨"542", "s75", .transfer, .bothCues, "75(4)", "LN130/2007-para1(h)+12"⟩,
  ⟨"558", "s6", .pendingPart, .bothCues, "6(a)", "local-note"⟩,
  ⟨"558", "s7", .pendingPart, .bothCues, "7(a)", "local-note"⟩,
  ⟨"558", "s9", .pendingPart, .bothCues, "9(a)", "local-note"⟩,
  ⟨"56", "s6", .transition, .bothCues, "boiler-amendments", "15/2002-s6"⟩,
  ⟨"56", "s49", .pendingPart, .bothCues, "49(3)", "local-note"⟩,
  ⟨"56", "s50", .pendingPart, .bothCues, "50(3)", "local-note"⟩,
  ⟨"561", "s33", .pendingPart, .bothCues, "33(4)(a)", "local-note"⟩,
  ⟨"563", "s2", .transfer, .bothCues, "2:Secretary", "LN130/2007-para11(s)+12"⟩,
  ⟨"563", "s36", .transfer, .bothCues, "36(10)", "LN130/2007-para11(s)+12"⟩,
  ⟨"57", "s39", .transition, .singleCue, "former-39(5)-(9)", "137/1997-s6"⟩,
  ⟨"571", "s101A", .pendingPart, .bothCues, "101A-hash-marked-terms-and-limbs", "local-note"⟩,
  ⟨"57C", "s9", .transition, .bothCues, "young-persons-amendments", "LN229/1997-s17+7/2001-s15"⟩,
  ⟨"57C", "s15", .transition, .bothCues, "young-persons-amendments", "LN229/1997-s17+7/2001-s15"⟩,
  ⟨"57C", "s16", .transition, .bothCues, "young-persons-amendments", "LN229/1997-s17+7/2001-s15"⟩,
  ⟨"620", "s7A", .externalPending, .bothCues, "Cap609-Part10A-Divs3+5-as-to-mediation", "LN260/2018"⟩,
  ⟨"622", "s54", .pendingPart, .bothCues, "54(1)(a)(ii)", "local-note"⟩,
  ⟨"646", "s3", .pendingPart, .bothCues, "3(1)(e)|3(3)", "local-note"⟩,
  ⟨"646", "s28", .onlyConnection, .bothCues, "only-as-to-Sch-s76", "13/2023-s1"⟩,
  ⟨"8", "s3", .proceeding, .bothCues, "repeal-3(a)", "70/1995-s1(2)"⟩,
  ⟨"8", "s4", .proceeding, .bothCues, "replacement-4", "70/1995-s1(2)"⟩,
  ⟨"8", "s4A", .proceeding, .bothCues, "addition-4A", "70/1995-s1(2)"⟩,
  ⟨"89", "s19", .transition, .singleCue, "pension-saving", "20/1997-s23(2)+Cap517-s33(2)+Cap518-s33(2)"⟩,
  ⟨"99", "s17", .transition, .singleCue, "pension-saving", "20/1997-s23(2)+Cap517-s33(2)+Cap518-s33(2)"⟩
]
-- END reviewed section notes
inductive Review where
  | readSaving | readCommencement | traceOrders | traceHistory | traceMarker | testConditions
  deriving Repr, DecidableEq, BEq

def review : Kind → Review
  | .transition | .externalTransition => .readSaving
  | .partialAddition | .partialAmendment => .readCommencement
  | .pendingPart | .pendingWhole | .externalPending => .traceMarker
  | .suspension => .traceOrders
  | .endedSuspension => .traceHistory
  | .transfer | .proceeding | .land | .residential | .marriage | .desertion
  | .struckOff | .accident | .exceptConnection | .onlyConnection => .testConditions

def lookup (chapter sectionKey : String) : Option Annotation :=
  match inventory.filter (fun x => x.chapter == chapter && x.sectionKey == sectionKey) with
  | [x] => some x
  | _ => none

set_option maxRecDepth 4096 in
set_option maxHeartbeats 2000000 in
theorem reviewed :
    inventory.length = 127 ∧
    (inventory.filter (·.evidence == .bothCues)).length = 119 ∧
    (inventory.filter (·.evidence == .singleCue)).length = 7 ∧
    (inventory.filter (·.evidence == .englishNoteOnly)).map (·.chapter) = ["4"] ∧
    (inventory.filter (·.kind == .transfer)).length = 23 ∧
    (inventory.filter (·.kind == .pendingPart)).length = 13 ∧
    (inventory.filter (fun x => review x.kind == .testConditions)).length = 41 := by
  decide +kernel

/-- The only conclusion is about the named provision or transition. Even
    'outside' makes no assertion that an alternative text applies. -/
inductive Result (α : Type) where
  | engaged (consequence : α)
  | outside
  | unknown
  deriving DecidableEq, Repr

def test (p : Option Bool) (consequence : α) : Result α :=
  match p with
  | some true => .engaged consequence
  | some false => .outside
  | none => .unknown

/-- Dates accepted at the boundary of the frozen research example. -/
def dated (day : Nat) : Bool := validDate day && decide (day ≤ 20261207)

def before (event limit : Nat) : Option Bool :=
  if dated event && dated limit then some (decide (event < limit)) else none

def since (event start : Nat) : Option Bool := (before event start).map (!·)

/-! ## Transfer of functions under L.N. 130 of 2007, paragraph (12)

Each input names a possible link to a former officer and a single transfer.
The same right cannot be manufactured by the fact an office changed hands.
Concurrent effects can be tested independently. -/
namespace Transfer

inductive Right where
  | appealAgainst | reviewOfDecision | appealTo | reviewBy
  deriving DecidableEq, Repr

inductive Matter where
  | pastAct (day : Nat) (lawful connected necessary : Option Bool)
  | permittedWork (permittedImmediatelyBefore underwayThen connected : Option Bool)
  | requiredWork (requiredImmediatelyBefore underwayThen connected : Option Bool)
  | instrument (createsRightsOrObligations namesFormer madeForGovtByFormer
                inForceImmediatelyBefore dueToStartOnOrAfter necessary : Option Bool)
  | proceeding (formerParty subsistingImmediatelyBefore : Option Bool)
  | right (kind : Right) (subsistingImmediatelyBefore : Option Bool)
  | oldForm (specifiedOrPrescribedOn : Nat) (forTransferredFunction : Option Bool)
  deriving Repr

inductive Effect where
  | treatActAsNewOfficers | mayContinue | mustContinue | readReferencesInclusively
  | substituteParty | exerciseAsDecisionOfNewOfficer | appealToNewOfficer
  | reviewByNewOfficer | mayUseFormReadingFormerAsNew
  deriving DecidableEq, Repr

def Right.effect : Right → Effect
  | .appealAgainst | .reviewOfDecision => .exerciseAsDecisionOfNewOfficer
  | .appealTo => .appealToNewOfficer
  | .reviewBy => .reviewByNewOfficer

def cutover := 20070701

/-- 'identified' requires the applicable former/new officer pair for a transfer under
    this particular Resolution. Later changes of office need separate tracing. -/
def evaluate (asOf : Nat) (identified : Option Bool) (matter : Matter) : Result Effect :=
  let gate := conj (since asOf cutover) identified
  match matter with
  | .pastAct day lawful connected necessary =>
    test (conj gate (conj (before day cutover) (conj lawful (conj connected necessary))))
      .treatActAsNewOfficers
  | .permittedWork mayBeDone underway connected =>
    test (conj gate (conj mayBeDone (conj underway connected))) .mayContinue
  | .requiredWork required underway connected =>
    test (conj gate (conj required (conj underway connected))) .mustContinue
  | .instrument legal names made active due necessary =>
    test (conj gate (conj legal (conj (disj names made) (conj (disj active due) necessary))))
      .readReferencesInclusively
  | .proceeding party subsisting =>
    test (conj gate (conj party subsisting)) .substituteParty
  | .right category subsisting =>
    test (conj gate subsisting) category.effect
  | .oldForm day connected =>
    test (conj gate (conj (before day cutover) connected)) .mayUseFormReadingFormerAsNew

/-- The two successive routes in Cap. 104 s. 28(7). The Commissioner decides
    first. The Secretary decides the appeal in (a), so in (b) the Secretary
    is the decision-maker, while the appellate body is the CE in Council. -/
inductive FerryRoute where
  | fromCommissioner | fromSecretary
  deriving Repr

def ferry (route : FerryRoute) (asOf : Nat) (rightSubsisting : Option Bool) :=
  let historicalRight := match route with
    | .fromCommissioner => Right.appealTo
    | .fromSecretary => Right.appealAgainst
  -- The officer transfer for (7)(a) and (7)(b) is identified in paragraph (8)(d).
  evaluate asOf (some true) (.right historicalRight rightSubsisting)

/-- Cap. 49 s. 10(d) mentions the corporation sole. The location points to
    para. (12) but the specific continuity of *this* entity is in (14)(a)–(b).
    The similarly named Cap. 1085 corporation in (13) is outside this query. -/
inductive EducationQuestion where
  | identityUnder1098
  | propertyRightOrLiability (heldOrOwedImmediatelyBefore : Option Bool)
  deriving Repr

inductive EducationEffect where
  | sameCorporationSole | vestedWithoutActualTransfer
  deriving DecidableEq, Repr

def incorporated (day : Nat) : EducationQuestion → Result EducationEffect
  | .identityUnder1098 => test (since day cutover) .sameCorporationSole
  | .propertyRightOrLiability existing =>
    test (conj (since day cutover) existing) .vestedWithoutActualTransfer

theorem separatePersonalityQuestion :
    incorporated cutover .identityUnder1098 = .engaged .sameCorporationSole ∧
    incorporated cutover (.propertyRightOrLiability none) = .unknown ∧
    incorporated cutover (.propertyRightOrLiability (some true)) =
      .engaged .vestedWithoutActualTransfer := by decide +kernel

theorem noNewRight (kind : Right) (day : Nat) (id : Option Bool) :
    evaluate day id (.right kind (some false)) = .outside := by
  unfold evaluate
  cases conj (since day cutover) id with
  | none => rfl
  | some b => cases b <;> rfl

theorem successiveAppeals :
    ferry .fromCommissioner 20070701 (some true) = .engaged .appealToNewOfficer ∧
    ferry .fromSecretary 20070701 (some true) = .engaged .exerciseAsDecisionOfNewOfficer ∧
    ferry .fromSecretary 20070701 none = .unknown ∧
    ferry .fromSecretary 20070630 (some true) = .outside ∧
    ferry .fromCommissioner 20070631 (some true) = .unknown := by decide +kernel

theorem distinctions :
    evaluate cutover (some true) (.pastAct 20070630 (some true) (some true) none) = .unknown ∧
    evaluate cutover (some true) (.pastAct 20070701 (some true) (some true) (some true)) = .outside ∧
    evaluate cutover (some true) (.permittedWork (some true) (some true) (some true)) =
      .engaged .mayContinue ∧
    evaluate cutover (some true) (.requiredWork (some true) (some true) (some true)) =
      .engaged .mustContinue ∧
    evaluate cutover (some true) (.requiredWork (some true) (some false) (some true)) = .outside ∧
    evaluate cutover (some true) (.instrument (some true) (some false) (some true)
      (some false) (some true) (some true)) = .engaged .readReferencesInclusively ∧
    evaluate cutover (some true) (.proceeding (some true) (some true)) = .engaged .substituteParty ∧
    evaluate cutover (some true) (.oldForm 20070630 (some true)) =
      .engaged .mayUseFormReadingFormerAsNew ∧
    evaluate cutover none (.right .reviewBy (some true)) = .unknown := by decide +kernel

end Transfer
/-! ## Saving clauses tied to the date or identity of a specific event -/
namespace Saving

inductive Proceeding where
  | trial | committalWithinCap227s71A | other
  deriving Repr

inductive EvidenceChange where
  | repeal3a | replacement4 | insertion4A
  deriving DecidableEq, Repr

inductive AccidentAmendment where
  | ord1of1995 | ord67of1996
  deriving DecidableEq, Repr

inductive Interest where
  | compensationClaim | right | obligation | liability
  deriving Repr

inductive Effect where
  | excludeEvidenceChange (which : EvidenceChange)
  | disapply34A | preserveFormer20 | preserveFormer13_3 | preserveFormerCompanyProvisions
  | excludeChangesAndKeepPriorLaw (which : AccidentAmendment)
  deriving DecidableEq, Repr

/-- Ord. 70 of 1995 s. 1(2). The relevant event is the beginning of the
    trial or particular committal proceedings, not the alleged conduct. -/
def evidence (change : EvidenceChange) (kind : Option Proceeding) (began : Nat) : Result Effect :=
  let eligible := kind.map fun k => match k with
    | .trial | .committalWithinCap227s71A => true
    | .other => false
  test (conj eligible (before began 19950728)) (.excludeEvidenceChange change)

/-- The target in Cap. 219 is an agreement for sale and purchase of
    undivided shares in land. Entering it is the date-bearing event. -/
def land (salePurchaseUndividedShares : Option Bool) (entered : Nat) : Result Effect :=
  test (conj salePurchaseUndividedShares (before entered 19970808)) .disapply34A

def marriage (celebrated : Nat) : Result Effect :=
  test (before celebrated 19720701) .preserveFormer20

/-- The same period must have attracted the old provision immediately before
    24 June 1996. A period that merely began before that date does not suffice. -/
def desertion (former13_3AppliedImmediatelyBefore19960624 : Option Bool) : Result Effect :=
  test former13_3AppliedImmediatelyBefore19960624 .preserveFormer13_3

def struckOff (underFormer290A : Option Bool) : Result Effect :=
  test underFormer290A .preserveFormerCompanyProvisions

/-- A section number belongs to the amending Ordinance, never Cap. 282 itself. -/
def covered (which : AccidentAmendment) (amendingSection : Nat) : Bool :=
  match which with
  | .ord1of1995 => decide (2 ≤ amendingSection ∧ amendingSection ≤ 10) ||
                     amendingSection == 13 || amendingSection == 14
  | .ord67of1996 => decide (2 ≤ amendingSection ∧ amendingSection ≤ 7)

structure Accident where
  amendment : AccidentAmendment
  amendingSection : Nat
  interest : Option Interest
  arisesFromAccident : Option Bool
  occurred : Nat
  deriving Repr

/-- The caller supplies the appointed day for that amendment, independently
    of any editorial dates. An unknown commencement does not select a side. -/
def accident (a : Accident) (appointed : Option Nat) : Result Effect :=
  let qualifies := conj (some (covered a.amendment a.amendingSection))
    (conj (a.interest.map (fun _ => true)) a.arisesFromAccident)
  test (conj qualifies (appointed.bind (before a.occurred)))
    (.excludeChangesAndKeepPriorLaw a.amendment)

/-- Sensitivity analysis for the †† notes beside Cap. 282 s. 55(7) only.
    These two *alternative* dates are not assigned to Ord. 1 of 1995. -/
def readings (a : Accident) : Option (Result Effect × Result Effect) :=
  match a.amendment with
  | .ord1of1995 => none
  | .ord67of1996 => some (accident a (some 19970101), accident a (some 19970701))

def exampleAccident (day : Nat) : Accident :=
  ⟨.ord67of1996, 2, some .compensationClaim, some true, day⟩

theorem dateCandidatesDiffer (day : Nat) (h : dated day = true) :
    before day 19970101 ≠ before day 19970701 ↔ 19970101 ≤ day ∧ day < 19970701 := by
  have jan : dated 19970101 = true := by decide +kernel
  have jul : dated 19970701 = true := by decide +kernel
  simp [before, h, jan, jul]
  omega

theorem noDefaultDate :
    accident (exampleAccident 19970321) none = .unknown ∧
    readings (exampleAccident 19970101) =
      some (.outside, .engaged (.excludeChangesAndKeepPriorLaw .ord67of1996)) ∧
    readings (exampleAccident 19970701) = some (.outside, .outside) ∧
    readings (exampleAccident 19970229) = some (.unknown, .unknown) ∧
    readings { exampleAccident 19970522 with amendingSection := 8 } = some (.outside, .outside) ∧
    readings { exampleAccident 19970522 with amendment := .ord1of1995 } = none ∧
    covered .ord1of1995 11 = false ∧ covered .ord1of1995 14 = true := by decide +kernel

theorem boundaries :
    evidence .insertion4A (some .trial) 19950727 = .engaged (.excludeEvidenceChange .insertion4A) ∧
    evidence .replacement4 (some .committalWithinCap227s71A) 19950728 = .outside ∧
    evidence .repeal3a (some .other) 19950727 = .outside ∧
    evidence .replacement4 none 19950727 = .unknown ∧
    land (some true) 19970807 = .engaged .disapply34A ∧ land (some true) 19970808 = .outside ∧
    land none 19970731 = .unknown ∧ marriage 19720630 = .engaged .preserveFormer20 ∧
    marriage 19720701 = .outside ∧ desertion none = .unknown ∧
    struckOff (some true) = .engaged .preserveFormerCompanyProvisions := by decide +kernel

end Saving

/-! ## Three distinct partial commencement patterns -/
namespace Application

inductive Slice where
  | cap374Z_5_6 (relatesTo4 : Option Bool)
  | cap646_28 (relatesToSchedule76 : Option Bool)
  | cap511 (hongKong whollyOrPrimarilyHumanHabitation : Option Bool)
  deriving Repr

/-- Test the particular commencement described in the note. A later instrument,
    a change of use or a different operative date needs separate evidence. -/
def within (day : Nat) : Slice → Option Bool
  | .cap374Z_5_6 link => conj (since day 20211101) (link.map (!·))
  | .cap646_28 link => conj (since day 20230630) link
  | .cap511 hk residential => conj (since day 19991101) (conj hk residential)

theorem oppositeConnections :
    within 20230630 (.cap374Z_5_6 (some true)) = some false ∧
    within 20230630 (.cap646_28 (some true)) = some true ∧
    within 20230630 (.cap646_28 none) = none ∧
    within 20230629 (.cap646_28 (some true)) = some false := by decide +kernel
end Application
/-! ## Estate Agents Ordinance, ss. 45, 47 and 48 -/
namespace Estate

/-- One property and occasion within the scope under study. If the connection
    or use changed, a separate assessment is required for each event. -/
structure Context where
  day : Nat
  hongKong : Option Bool
  whollyOrPrimarilyHumanHabitation : Option Bool
  deriving Repr

def covered (c : Context) : Option Bool :=
  Application.within c.day (.cap511 c.hongKong c.whollyOrPrimarilyHumanHabitation)

/-- Each route presupposes a licensed estate agent and an estate agency
    agreement for signature by or for that agent's client. The first two
    distinguish execution from non-execution on the personal presentation. -/
inductive Route where
  | personalExecutedThen
  | personalNotExecutedThen
  | sentExecutedWhenSigned
  | sentNotExecutedWhenSigned
  | otherExecution
  deriving Repr

inductive Copies where
  | giveUnexecutedThenToRecipient
  | sendUnexecutedSimultaneouslyToSignatory
  | giveExecutedThenToRecipient
  | giveExecutedWithinSevenDaysToClient
  deriving DecidableEq, Repr

/-- The document copy includes every document referred to. For ss. 47(1)–(2)
    the relevant day is the presentation or sending. -/
def unexecuted (c : Context) (route : Option Route) : Result Copies :=
  match route with
  | some .personalNotExecutedThen => test (covered c) .giveUnexecutedThenToRecipient
  | some .sentExecutedWhenSigned | some .sentNotExecutedWhenSigned =>
    test (covered c) .sendUnexecutedSimultaneouslyToSignatory
  | some _ => .outside
  | none => test (conj (covered c) none) .giveUnexecutedThenToRecipient

/-- For s. 48 use the execution day. A later execution after the original
    presentation or sending is a fresh event. The two immediate-execution
    routes carry execution as part of the premise. -/
def executed (c : Context) (route : Option Route) (laterExecution : Option Bool) : Result Copies :=
  match route with
  | some .personalExecutedThen => test (covered c) .giveExecutedThenToRecipient
  | some .sentExecutedWhenSigned => .outside
  | some .otherExecution => test (covered c) .giveExecutedWithinSevenDaysToClient
  | some .personalNotExecutedThen | some .sentNotExecutedWhenSigned =>
    test (conj (covered c) laterExecution) .giveExecutedWithinSevenDaysToClient
  | none => test (conj (covered c) none) .giveExecutedWithinSevenDaysToClient

inductive Reading where
  | section48 | ordinance
  deriving Repr

/-- Failures are supplied for this agreement. For the wider hypothesis an
    independent, applicable requirement elsewhere in the Ordinance must be
    identified. A failure on an unrelated transaction is insufficient. -/
structure Failures where
  under47 : Option Bool
  under48 : Option Bool
  elsewhere : Option Bool
  deriving Repr

inductive Effect where
  | notProperlyExecutedFor45
  deriving Repr, DecidableEq

/-- The common s. 47(3) limb remains independently available under each
    reading of s. 48(3). Absence of these failures cannot establish validity. -/
def for45 (c : Context) (f : Failures) (reading : Reading) : Result Effect :=
  let common := disj f.under47 f.under48
  let defect := match reading with
    | .section48 => common
    | .ordinance => disj common f.elsewhere
  test (conj (covered c) defect) .notProperlyExecutedFor45

/-- Reporting the common conclusion does not choose a statutory construction.
    A split or incomplete record cannot establish this consequence by agreement. -/
def commonResult (c : Context) (f : Failures) : Result Effect :=
  let a := for45 c f .section48
  let b := for45 c f .ordinance
  if a = b then a else .unknown

def exampleHome : Context := ⟨19991101, some true, some true⟩
def onlyElsewhere : Failures := ⟨some false, some false, some true⟩

theorem noEngagementOutsideSlice (c : Context) (f : Failures) (r : Reading)
    (h : covered c = some false) : for45 c f r = .outside := by
  simp [for45, h, conj, test]

theorem narrowFailureAlsoWider (c : Context) (f : Failures)
    (h : for45 c f .section48 = .engaged .notProperlyExecutedFor45) :
    for45 c f .ordinance = .engaged .notProperlyExecutedFor45 := by
  change test (conj (covered c) (disj f.under47 f.under48))
    Effect.notProperlyExecutedFor45 = .engaged .notProperlyExecutedFor45 at h
  change test (conj (covered c) (disj (disj f.under47 f.under48) f.elsewhere))
    Effect.notProperlyExecutedFor45 = .engaged .notProperlyExecutedFor45
  generalize covered c = p at *
  generalize disj f.under47 f.under48 = q at *
  cases p <;> cases q <;> repeat' (rename_i b; cases b)
  all_goals first | contradiction | rfl

theorem differentReadings :
    for45 exampleHome onlyElsewhere .section48 = .outside ∧
    for45 exampleHome onlyElsewhere .ordinance = .engaged .notProperlyExecutedFor45 ∧
    commonResult exampleHome onlyElsewhere = .unknown ∧
    commonResult exampleHome ⟨some true, none, none⟩ = .engaged .notProperlyExecutedFor45 ∧
    commonResult exampleHome ⟨none, some true, none⟩ = .engaged .notProperlyExecutedFor45 ∧
    commonResult { exampleHome with day := 19991031 } ⟨some true, none, none⟩ = .outside ∧
    commonResult { exampleHome with hongKong := none } ⟨some true, none, none⟩ = .unknown := by
  decide +kernel

theorem deliveryAlternatives :
    unexecuted exampleHome (some .sentExecutedWhenSigned) =
      .engaged .sendUnexecutedSimultaneouslyToSignatory ∧
    executed exampleHome (some .sentExecutedWhenSigned) none = .outside ∧
    executed exampleHome (some .personalExecutedThen) none = .engaged .giveExecutedThenToRecipient ∧
    executed exampleHome (some .sentNotExecutedWhenSigned) (some true) =
      .engaged .giveExecutedWithinSevenDaysToClient ∧
    executed exampleHome (some .personalNotExecutedThen) none = .unknown ∧
    executed exampleHome none (some true) = .unknown := by decide +kernel

end Estate
end HKLaw.Qualifications
