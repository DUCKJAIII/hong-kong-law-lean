import HKLaw.NormData
import Lean.Data.Json

/-!
Check the dated per-position projection, independently pair eligible addresses
and run the conditional operator families. Python supplies the observations.
Every code path here is executed on the native program, not a kernel proof.
-/
namespace NormCLI
open HKLaw.Norms HKLaw.Days
open Lean (Json toJson)

def parseForm : String → Option (Option Form)
  | "-" => some none
  | "duty" => some (some .duty)
  | "ban" => some (some .ban)
  | "power" => some (some .power)
  | "right" => some (some .right)
  | "fiction" => some (some .fiction)
  | "offence" => some (some .offence)
  | "means" => some (some .means)
  | "includes" => some (some .includes)
  | "excludes" => some (some .excludes)
  | _ => none

def name : Form → String
  | .duty => "duty" | .ban => "ban" | .power => "power"
  | .right => "right" | .fiction => "fiction" | .offence => "offence"
  | .means => "means" | .includes => "includes" | .excludes => "excludes"

def age? (s : String) : Option (Option Age) := do
  if s == "-" then return none
  let a ← (s.drop 2).toString.toNat?
  guard (0 < a && a < 100)
  if s.startsWith "ge" then return some (.reached a)
  if s.startsWith "lt" then return some (.below a)
  none

def operands (f d a : String) : Option Operands := do
  let n ← d.toNat?
  guard (n < 1000)
  return ⟨← parseForm f, if n == 0 then none else some n, ← age? a⟩

abbrev Counts := Std.HashMap String Nat
abbrev Index := Std.HashMap String Operands

def add (a : Counts) (s : String) : Counts := a.insert s (a.getD s 0 + 1)

def checkForm (xs : Operands) : Bool :=
  let yes := membership hypothetical xs (some true)
  let no := membership hypothetical xs (some false)
  let effect := consequence hypothetical xs
  let met := conforms hypothetical xs (some true)
  let missed := conforms hypothetical xs (some false)
  let defCase := effect.isNone && met.isNone && missed.isNone
  match xs.form with
  | some .means => defCase && yes == some true && no == some false
  | some .includes => defCase && yes == some true && no.isNone
  | some .excludes => defCase && yes == some false && no.isNone
  | some .duty => effect == some .required && met == some true && missed == some false
  | some .ban => effect == some .forbidden && met == some false && missed == some true
  | some .power => effect == some .empowered && met.isNone && missed.isNone
  | some .right => effect == some .entitled && met.isNone && missed.isNone
  | some .fiction => effect == some .deemed && met.isNone && missed.isNone
  | some .offence => effect == some .offenceElements && met.isNone && missed.isNone
  | none => defCase && yes.isNone && no.isNone

def scopeFor (v : Venue) : Scope := ⟨some true, some false, some true, some v⟩

/-- Synthetic calendars exercise three branches without assigning a real
filing deadline. A missing first day never gets skipped. -/
def testDays (xs : Operands) (n : Nat) (v : Venue) : Bool :=
  let allOpen := List.replicate n (some (default : Day))
  let first := some ({holiday := true} : Day) :: allOpen
  let finalDay := allOpen.take (n-1) ++ [some {gale := true}, some default]
  let s := scopeFor v
  lastDay hypothetical xs s allOpen == some n &&
    lastDay hypothetical xs s first == some (if n ≤ shortLimit v then n+1 else n) &&
    lastDay hypothetical xs s finalDay == some (n+1) &&
    (lastDay {} xs s allOpen).isNone &&
    (lastDay hypothetical xs {s with contraryIntention := some true} allOpen).isNone &&
    (lastDay hypothetical xs s (none :: allOpen)).isNone

def runPair (totals : Counts) (a b : Operands) (key : String) : IO Counts := do
  let x := pair a b
  let mut c := add totals "paired"
  if !x.nonempty then return c
  c := add c "unions"
  unless checkForm x && (consequence {} x).isNone && (membership {} x (some true)).isNone do
    throw <| IO.userError s!"Unexpected result for {key}"
  if let some f := x.form then
    c := add (add c (name f)) "forms"
    if key.contains '@' then c := add c "definitions"
  if let some n := x.days then
    unless testDays x n .ordinary && testDays x n .courtOffice do
      throw <| IO.userError s!"Failed day calculation at {key}"
    c := add c "periods"
    if n ≤ shortLimit .ordinary then c := add c "ordinary_short"
    if n ≤ shortLimit .courtOffice then c := add c "court_short"
  if let some age := x.age then
    let (n, under) := match age with | .below n => (n, true) | .reached n => (n, false)
    unless ageOperand hypothetical x (some (n-1)) == some under &&
        ageOperand hypothetical x (some n) == some (!under) &&
        (ageOperand hypothetical x none).isNone &&
        (ageOperand {} x (some n)).isNone do
      throw <| IO.userError s!"Failed age calculation at {key}"
    c := add (add c "ages") (if under then "lt" else "ge")
  return c

def header := "edition\tposition\taddress\troute\tform\tdays\tage\n"

def sumMaps (tot : Counts) (c : Counts) (presence : Bool) : Counts :=
  c.fold (fun acc k v => acc.insert k (acc.getD k 0 + if presence then 1 else v)) tot

def asJson (m : Counts) : Json := Json.mkObj (m.toList.map fun (k,n) => (k,toJson n))

/-- Even and odd edition serials are position-checked against the dated
hierarchy by the paired Python reader. Align by unique address, never by row. -/
def verify (src : IO.FS.Stream) : IO Json := do
  unless (← src.getLine) == header do throw <| IO.userError "Unexpected norm header"
  let mut ed := 0
  let mut i := 0
  let mut rows := 0
  let mut left : Index := {}
  let mut right : Std.HashSet String := {}
  let mut routes : Counts := {}
  let mut group : Counts := {}
  let mut totals : Counts := {}
  let mut chapters : Counts := {}
  let mut controls := 0
  repeat
    let line ← src.getLine
    if line.isEmpty then break
    rows := rows + 1
    let [e, p, k, route, f, d, a] := line.trimAsciiEnd.toString.splitOn "\t"
      | throw <| IO.userError s!"Malformed projection at row {rows}"
    let some serial := e.toNat? | throw <| IO.userError "Invalid serial"
    if serial != ed then
      unless serial == ed+1 do throw <| IO.userError s!"Nonconsecutive edition {serial}"
      ed := serial
      i := 0
      if ed % 2 == 1 then
        left := {}
        right := {}
        totals := sumMaps totals group false
        chapters := sumMaps chapters group true
        group := {}
    i := i+1
    unless ed > 0 && p.toNat? == some i && (i != 1 || k == "-") do
      throw <| IO.userError s!"Missing position at row {rows}"
    routes := add routes route
    if route != "ready" then
      unless ["held", "context", "caution", "container", "fragment", "duplicate"].contains route &&
          f == "-" && d == "0" && a == "-" do
        throw <| IO.userError s!"Unexpected operands at {ed}/{i}"
      continue
    let some x := operands f d a | throw <| IO.userError s!"Bad operands at {ed}/{i}"
    let definition := ["means", "includes", "excludes"].contains f
    if !k.startsWith "s" || ((k.contains '@') && d != "0") ||
        (f != "-" && (k.contains '@') != definition) then
      throw <| IO.userError s!"Invalid address family at {ed}/{i}"
    if ed % 2 == 1 then
      if left.contains k then throw <| IO.userError "Ambiguous English operand"
      left := left.insert k x
    else
      if right.contains k then throw <| IO.userError "Ambiguous Chinese operand"
      right := right.insert k
      if let some en := left[k]? then
        group ← runPair group en x k
        -- Connect three specific post-projection controls to the tested models.
        if ed == 2 && k == "s3@38ad796f852a38068f1d4bfb" then
          unless pair en x = ⟨some .means, none, some (.reached 18)⟩ do
            throw <| IO.userError "Adult definition changed"
          controls := controls + 1
        if ed == 2 && k == "s3@f1760c285f9ac4a2c5b9e757" then
          unless pair en x = ⟨some .means, none, some (.below 18)⟩ do
            throw <| IO.userError "Minor definition changed"
          controls := controls + 1
        if ed == 5834 && k == "s107_2" then
          unless pair en x = ⟨some .duty, some 15, none⟩ do
            throw <| IO.userError "Delivery provision changed"
          controls := controls + 1
  unless ed == 6348 && rows == 1134167 && controls == 3 do
    throw <| IO.userError s!"Incomplete dated ledger ({ed}, {rows}, {controls})"
  totals := sumMaps totals group false
  chapters := sumMaps chapters group true
  return Json.mkObj [("editions", toJson ed), ("positions", toJson rows), ("routes", asJson routes),
    ("matched", asJson totals), ("chapters_with_match", asJson chapters)]

/-- Return a signal, never a liability determination. All positive premises
in the optional examples are hypothetical, even for a real address. -/
def inspectPair (cap key : String) (examples : Bool) : IO Json := do
  let some item := Snapshot.lookup cap key
    | throw <| IO.userError "No unique paired pattern. Inspect the complete text and exclusions."
  let x := item.reading
  let p := item.location
  let age := match x.age with
    | some (.reached n) => Json.mkObj [("at_least", toJson n)]
    | some (.below n) => Json.mkObj [("below", toJson n)]
    | none => Json.null
  let demo := if !examples then Json.null else Json.mkObj [
    ("assumptions", toJson "Synthetic only. Assume authority, reading, all preconditions and no exception."),
    ("consequence", toJson ((consequence hypothetical x).map fun c => reprStr c)),
    ("conforms_if_performed", toJson (conforms hypothetical x (some true))),
    ("conforms_if_omitted", toJson (conforms hypothetical x (some false))),
    ("member_if_condition_true", toJson (membership hypothetical x (some true))),
    ("member_if_condition_false", toJson (membership hypothetical x (some false))),
    ("age_test_at_18", toJson (ageOperand hypothetical x (some 18)))]
  return Json.mkObj [
    ("chapter", toJson p.chapter), ("printed", toJson p.path),
    ("positions_en_tc", toJson [p.englishPosition, p.chinesePosition]),
    ("form", toJson (x.form.map name)), ("days_after", toJson x.days), ("age", age),
    ("without_review", toJson ((consequence {} x).map fun c => reprStr c)),
    ("hypothetical", demo)]

def paths (cap parent : String) : IO Json := do
  let keys := Snapshot.groups.flatMap fun g => g.positions.filterMap fun p =>
    if p.chapter == cap && (p.path == parent || p.path.startsWith (parent ++ "_") ||
        p.path.startsWith (parent ++ "@")) then some p.path else none
  if keys.isEmpty then
    throw <| IO.userError "No paired patterns at this address. Other studies may still apply."
  return toJson keys

end NormCLI

def main (args : List String) : IO Unit := do
  let result ← match args with
    | [] => NormCLI.verify (← IO.getStdin)
    | ["--paths", cap, key] => NormCLI.paths cap key
    | ["--inspect", cap, key] => NormCLI.inspectPair cap key false
    | ["--hypothetical", cap, key] => NormCLI.inspectPair cap key true
    | _ => throw <| IO.userError "hknorms [--paths|--inspect|--hypothetical CHAPTER PRINTED_PATH]"
  IO.println result.compress
