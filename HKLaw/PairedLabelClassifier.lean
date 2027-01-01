import HKLaw.ExchangeData

/-!
# Shared paired-label structural classifier · 雙語配對標籤共用結構分類器

Shared structural classifier, fail-closed verification guard, and malformed-input
rejection rules for all `471` paired-label exchange witnesses in
`HKLaw.Exchange.Snapshot.witnesses` (7 December 2026 HKeL release
`a06088fd2679d2bf48262ac6`), partitioning chapters by witness multiplicity across
the four Tier 2 paired-label ledgers (`>= 18`: `168`, `8..17`: `83`, `2..7`: `141`,
`== 1`: `79`; `168 + 83 + 141 + 79 = 471`).

* Source portal: Department of Justice, Hong Kong e-Legislation (`https://www.elegislation.gov.hk/`)
  via DATA.GOV.HK. Source intellectual property rights remain with the HKSAR Government
  and relevant organisations.
* Cap. 1 s. 10B equal authenticity (`https://www.elegislation.gov.hk/hk/cap1/s10B!en` ·
  `https://www.elegislation.gov.hk/hk/cap1/s10B!zh-Hant-HK`): both official languages
  are equally authentic; no structural tag assigns priority to English or Traditional Chinese.
* Zero verbatim statutory quotations are reproduced in this module.
-/

namespace HKLaw.PairedLabelClassifier

open HKLaw.Exchange
open HKLaw.Exchange.Snapshot

set_option maxRecDepth 8192
set_option maxHeartbeats 16000000

/-- Symmetric structural pattern tags over `(observed, comparison)` label strings.
A tag describes surface label shape only and never asserts a legal defect. -/
inductive ExchangePattern where
  | glyph1VsL
  | sameBaseDiffChild
  | prefixDepth
  | offByOneInt
  | offByOneBase
  | insertedLetterSuffix
  | other
  deriving Repr, DecidableEq, BEq

def allPatterns : List ExchangePattern :=
  [.glyph1VsL, .sameBaseDiffChild, .prefixDepth,
   .offByOneInt, .offByOneBase, .insertedLetterSuffix, .other]

private def norm1L (c : Char) : Char :=
  if c == 'l' then '1' else c

private def isAsciiDigit (c : Char) : Bool :=
  '0' ≤ c && c ≤ '9'

private def isAsciiUpper (c : Char) : Bool :=
  'A' ≤ c && c ≤ 'Z'

private def isAsciiAlnum (c : Char) : Bool :=
  isAsciiDigit c || ('a' ≤ c && c ≤ 'z') || isAsciiUpper c

private def parseNatAux (acc : Nat) : List Char → Option Nat
  | [] => some acc
  | c :: rest =>
    if isAsciiDigit c then parseNatAux (acc * 10 + (c.toNat - '0'.toNat)) rest
    else none

private def parseNat? : List Char → Option Nat
  | [] => none
  | cs => parseNatAux 0 cs

/-- Parse up to `fuel` balanced `(token)` child suffixes where each token has
`1..10` ASCII alphanumeric characters and does not begin with `'0'`. -/
def parseBoundedChildren : Nat → List Char → Option (List (List Char))
  | _, [] => some []
  | 0, _ :: _ => none
  | fuel + 1, '(' :: rest =>
    let (tok, tail) := rest.span isAsciiAlnum
    match tok, tail with
    | c :: moreTok, ')' :: afterClose =>
      if c != '0' && (c :: moreTok).length ≤ 10 then
        match parseBoundedChildren fuel afterClose with
        | some kids => some ((c :: moreTok) :: kids)
        | none => none
      else
        none
    | _, _ => none
  | _, _ => none

/-- Parse a canonical provision label into `(optionalBase, childTokens)`, mirroring
`HKLaw.Exchange.valid` while rejecting leading `'0'`, overlong base letter suffixes
(`> 5` uppercase letters), overlong child tokens (`> 10` alphanumeric characters),
and excess nesting (`> 5` child suffixes after a base, or `> 6` bare suffixes). -/
def parseLabel (cs : List Char) :
    Option (Option (Nat × List Char × List Char) × List (List Char)) :=
  match cs with
  | [] => none
  | '(' :: _ =>
    match parseBoundedChildren 6 cs with
    | some (c :: more) => some (none, c :: more)
    | _ => none
  | _ =>
    let (base, suffix) := cs.span (· != '(')
    let (digits, letters) := base.span isAsciiDigit
    match digits with
    | [] => none
    | '0' :: _ => none
    | _ =>
      if letters.length ≤ 5 && letters.all isAsciiUpper then
        match parseNat? digits, parseBoundedChildren 5 suffix with
        | some n, some children => some (some (n, letters, base), children)
        | _, _ => none
      else
        none

private def natDiffOne (a b : Nat) : Bool :=
  a + 1 == b || b + 1 == a

private def classifyParsed (o c : List Char)
    (po pc : Option (Nat × List Char × List Char) × List (List Char)) : ExchangePattern :=
  if o.map norm1L == c.map norm1L then
    .glyph1VsL
  else
    match po, pc with
    | (some bo, co), (some bc, cc) =>
      if bo == bc then
        if co.isPrefixOf cc || cc.isPrefixOf co then .prefixDepth
        else .sameBaseDiffChild
      else
        let (no, ao, _) := bo
        let (nc, ac, _) := bc
        if co.isEmpty && cc.isEmpty && ao.isEmpty && ac.isEmpty && natDiffOne no nc then
          .offByOneInt
        else if co == cc && ao == ac && natDiffOne no nc then
          .offByOneBase
        else if co == cc && no == nc && (ao.isPrefixOf ac || ac.isPrefixOf ao) then
          .insertedLetterSuffix
        else
          .other
    | (some (_, _, rawBaseO), co), (none, cc) =>
      if (rawBaseO :: co).isPrefixOf cc || cc.isPrefixOf (rawBaseO :: co) then .prefixDepth
      else .other
    | (none, co), (some (_, _, rawBaseC), cc) =>
      if (rawBaseC :: cc).isPrefixOf co || co.isPrefixOf (rawBaseC :: cc) then .prefixDepth
      else .other
    | (none, co), (none, cc) =>
      if co.isPrefixOf cc || cc.isPrefixOf co then .prefixDepth
      else if co.head? == cc.head? then .sameBaseDiffChild
      else .other

/-- Classify two raw character sequences symmetrically without inspecting chapter metadata. -/
def classifyChars (observed comparison : List Char) : ExchangePattern :=
  if observed == comparison then .other
  else
    match parseLabel observed, parseLabel comparison with
    | some po, some pc => classifyParsed observed comparison po pc
    | _, _ => .other

/-- Classify two string labels symmetrically. -/
def classify (observed comparison : String) : ExchangePattern :=
  classifyChars observed.toList comparison.toList

/-- Classify an `HKLaw.Exchange.Witness` by its `(observed, comparison)` pair. -/
def classifyWitness (w : Witness) : ExchangePattern :=
  classify w.observed w.comparison

private theorem beq_symm_eq {α : Type} [BEq α] [LawfulBEq α] (a b : α) :
    (a == b) = (b == a) := by
  by_cases h : a = b
  · subst h; rfl
  · rw [beq_false_of_ne h, beq_false_of_ne (Ne.symm h)]

private theorem natDiffOne_symm (a b : Nat) :
    natDiffOne a b = natDiffOne b a := by
  unfold natDiffOne
  rw [Bool.or_comm]

private theorem classifyParsed_symmetric (o c : List Char)
    (po pc : Option (Nat × List Char × List Char) × List (List Char)) :
    classifyParsed o c po pc = classifyParsed c o pc po := by
  unfold classifyParsed
  have hnorm : (o.map norm1L == c.map norm1L) = (c.map norm1L == o.map norm1L) := beq_symm_eq _ _
  rw [hnorm]
  by_cases hn : c.map norm1L == o.map norm1L
  · simp [hn]
  · simp only [hn, Bool.false_eq_true, ↓reduceIte]
    rcases po with ⟨bo, co⟩
    rcases pc with ⟨bc, cc⟩
    cases bo <;> cases bc
    · dsimp only
      rw [Bool.or_comm (co.isPrefixOf cc) (cc.isPrefixOf co), beq_symm_eq co.head? cc.head?]
    · rename_i vc
      rcases vc with ⟨nc, ac, rawC⟩
      dsimp only
    · rename_i vo
      rcases vo with ⟨no, ao, rawO⟩
      dsimp only
    · rename_i vo vc
      rcases vo with ⟨no, ao, rawO⟩
      rcases vc with ⟨nc, ac, rawC⟩
      dsimp only
      rw [beq_symm_eq (no, ao, rawO) (nc, ac, rawC)]
      by_cases heq : (nc, ac, rawC) == (no, ao, rawO)
      · simp only [heq, ↓reduceIte, Bool.or_comm]
      · simp only [heq, Bool.false_eq_true, ↓reduceIte]
        have hnd : natDiffOne no nc = natDiffOne nc no := Bool.or_comm _ _
        have h1 : (co.isEmpty && cc.isEmpty && ao.isEmpty && ac.isEmpty && natDiffOne no nc) =
            (cc.isEmpty && co.isEmpty && ac.isEmpty && ao.isEmpty && natDiffOne nc no) := by
          rw [hnd]
          cases co.isEmpty <;> cases cc.isEmpty <;> cases ao.isEmpty <;> cases ac.isEmpty <;>
            cases natDiffOne nc no <;> rfl
        have hcc : (co == cc) = (cc == co) := beq_symm_eq _ _
        have haa : (ao == ac) = (ac == ao) := beq_symm_eq _ _
        have hnn : (no == nc) = (nc == no) := beq_symm_eq _ _
        have hpref : (ao.isPrefixOf ac || ac.isPrefixOf ao) =
            (ac.isPrefixOf ao || ao.isPrefixOf ac) := Bool.or_comm _ _
        rw [h1, hcc, haa, hnn, hnd, hpref]

/-- Structural classification is symmetric in `(observed, comparison)`. -/
theorem classifyChars_symmetric (o c : List Char) :
    classifyChars o c = classifyChars c o := by
  unfold classifyChars
  rw [beq_symm_eq o c]
  split
  · rfl
  · cases parseLabel o with
    | none =>
      cases parseLabel c <;> rfl
    | some po =>
      cases parseLabel c with
      | none => rfl
      | some pc => exact classifyParsed_symmetric o c po pc

theorem classify_symmetric (o c : String) :
    classify o c = classify c o :=
  classifyChars_symmetric o.toList c.toList

/-! ## Shared fail-closed verification outcome across all four paired-label ledgers -/

/-- Explicit verification triple required before resolving any paired-label contrast. -/
structure VerificationChecks where
  enVerified : Option Bool
  tcVerified : Option Bool
  cap1S10BReconciled : Option Bool
  deriving Repr, DecidableEq

/-- Unified verification outcome shared across `#47`–`#50`. -/
inductive VerificationOutcome where
  | unresolved
  | readyToReconcile
  deriving Repr, DecidableEq

/-- Fail-closed guard: any missing (`none`) or negative (`some false`) check stays `.unresolved`. -/
def verificationGuard (v : VerificationChecks) : VerificationOutcome :=
  match v.enVerified, v.tcVerified, v.cap1S10BReconciled with
  | some true, some true, some true => .readyToReconcile
  | _, _, _ => .unresolved

theorem fail_closed_verification_guard (v : VerificationChecks) :
    verificationGuard v = .readyToReconcile ↔
      v.enVerified = some true ∧
      v.tcVerified = some true ∧
      v.cap1S10BReconciled = some true := by
  rcases v with ⟨e, t, c⟩
  rcases e with _ | (_ | _) <;>
    rcases t with _ | (_ | _) <;>
    rcases c with _ | (_ | _) <;>
    simp [verificationGuard]

/-! ## Malformed, overlong, and cross-batch consistency checks -/

/-- `1(a)` and `(1)(a)` classify consistently as `.prefixDepth` in both directions. -/
theorem prefixDepth_base_vs_paren_control :
    classify "1(a)" "(1)(a)" = .prefixDepth ∧
    classify "(1)(a)" "1(a)" = .prefixDepth ∧
    classify "4" "(4)" = .prefixDepth ∧
    classify "5(1)" "5(l)" = .glyph1VsL ∧
    classify "27A(3)" "27(3)" = .insertedLetterSuffix ∧
    classify "481(1)" "483(1)" = .other := by
  decide +kernel

/-- Negative tests rejecting malformed and overlong labels cleanly without panicking
or misclassifying invalid inputs as structural matches. -/
theorem malformed_and_overlong_controls :
    parseLabel "".toList = none ∧
    parseLabel "01".toList = none ∧
    parseLabel "1(0)".toList = none ∧
    parseLabel "1()".toList = none ∧
    parseLabel "1(a".toList = none ∧
    parseLabel "1(a)b".toList = none ∧
    parseLabel "1ABCDEF".toList = none ∧
    parseLabel "1(12345678901)".toList = none ∧
    parseLabel "1(a)(b)(c)(d)(e)(f)".toList = none ∧
    parseLabel "(a)(b)(c)(d)(e)(f)(g)".toList = none ∧
    (parseLabel "1ABCDE(1234567890)(b)(c)(d)(e)".toList).isSome = true ∧
    (parseLabel "(a)(b)(c)(d)(e)(f)".toList).isSome = true ∧
    classify "1(12345678901)" "1(12345678901)(a)" = .other ∧
    classify "1ABCDEF(a)" "1ABCDEF" = .other ∧
    classify "01(a)" "1(a)" = .other := by
  decide +kernel

private def bumpCount (acc : List (String × Nat)) (ch : String) : List (String × Nat) :=
  match acc with
  | (k, n) :: rest => if k == ch then (k, n + 1) :: rest else (k, n) :: bumpCount rest ch
  | [] => [(ch, 1)]

private def lookupCount (acc : List (String × Nat)) (ch : String) : Nat :=
  match acc with
  | (k, n) :: rest => if k == ch then n else lookupCount rest ch
  | [] => 0

def chapterCounts : List (String × Nat) :=
  Snapshot.witnesses.foldl (fun acc w => bumpCount acc w.chapter) []

/-- Multiplicity of a chapter in `HKLaw.Exchange.Snapshot.witnesses`. -/
def countInSnapshot (ch : String) : Nat :=
  lookupCount chapterCounts ch

def batchHighVolume : List Witness :=
  Snapshot.witnesses.filter fun w => 18 ≤ countInSnapshot w.chapter

def batchMidTier : List Witness :=
  Snapshot.witnesses.filter fun w =>
    let n := countInSnapshot w.chapter
    8 ≤ n && n ≤ 17

def batchMulti : List Witness :=
  Snapshot.witnesses.filter fun w =>
    let n := countInSnapshot w.chapter
    2 ≤ n && n ≤ 7

def batchSingle : List Witness :=
  Snapshot.witnesses.filter fun w => countInSnapshot w.chapter == 1

def patternVector (ws : List Witness) : List Nat :=
  allPatterns.map fun p => (ws.filter fun w => classifyWitness w == p).length

/-- Unified pattern counts across all `471` frozen paired-label witnesses and all
four multiplicity batches (`168 + 83 + 141 + 79 = 471`). -/
theorem unified_snapshot_pattern_totals :
    Snapshot.witnesses.length = 471 ∧
    batchHighVolume.length = 168 ∧
    batchMidTier.length = 83 ∧
    batchMulti.length = 141 ∧
    batchSingle.length = 79 ∧
    patternVector Snapshot.witnesses = [6, 3, 47, 143, 3, 9, 260] ∧
    patternVector batchHighVolume = [0, 0, 4, 53, 1, 0, 110] ∧
    patternVector batchMidTier = [0, 0, 0, 44, 0, 2, 37] ∧
    patternVector batchMulti = [5, 1, 21, 31, 1, 6, 76] ∧
    patternVector batchSingle = [1, 2, 22, 15, 1, 1, 37] := by
  decide +kernel

end HKLaw.PairedLabelClassifier
