import HKLaw.Rulebook
import HKLaw.CivilDate
import HKLaw.CharterAnnexes
import HKLaw.CharterAnnexIII
import HKLaw.CompanyName
import HKLaw.BillRights
import HKLaw.Interpretation
import Lean.Data.Json

/-!
CLI to list and evaluate the same rule values used in the proofs. Numerical
observations are natural numbers. A missing observation is never assumed false.
-/
namespace RuleCLI
open HKLaw.Charter
open Lean (Json toJson)

def books : List (String × List Rule) :=
  [("BL", basicLaw), ("AnnexI", annexI), ("AnnexII", annexII), ("AnnexIII", annexIII), ("Cap1", interpretation),
   ("Cap383", billSections), ("BOR", billArticles), ("Cap622", HKLaw.CompanyName.rules)]

def entries : Array (String × Rule) :=
  (books.flatMap fun (b, rs) => rs.map (b, ·)).toArray

def GuardJson : Guard → Json
  | .yes => toJson ["yes"]
  | .no => toJson ["no"]
  | .fact k => toJson ["fact", k]
  | .neg a => toJson [toJson "neg", GuardJson a]
  | .both a b => toJson [toJson "both", GuardJson a, GuardJson b]
  | .either a b => toJson [toJson "either", GuardJson a, GuardJson b]
  | .atLeast k n => toJson [toJson "atLeast", toJson k, toJson n]
  | .atMost k n => toJson [toJson "atMost", toJson k, toJson n]
  | .equalTo k n => toJson [toJson "equalTo", toJson k, toJson n]
  | .share a b p q => toJson [toJson "share", toJson a, toJson b, toJson p, toJson q]
  | .atMostShare a b p q => toJson [toJson "atMostShare", toJson a, toJson b, toJson p, toJson q]
  | .majority a b => toJson ["majority", a, b]
  | .sumEq total parts => toJson [toJson "sumEq", toJson total, toJson parts]

def modeName : Mode → String
  | .status => "status" | .duty => "duty" | .power => "power"
  | .prohibition => "prohibition" | .right => "right" | .principle => "principle"
  | .procedure => "procedure" | .definition => "definition" | .objective => "objective"

def ruleJson (b : String) (r : Rule) : Json :=
  Json.mkObj [("book", toJson b), ("article", toJson r.article), ("slug", toJson r.slug),
    ("actor", toJson r.actor), ("mode", toJson (modeName r.mode)), ("action", toJson r.action),
    ("trigger", GuardJson r.trigger), ("exception", GuardJson r.exception)]

def keys : Guard → List (String × Bool)
  | .yes | .no => []
  | .fact k => [(k, false)]
  | .neg a => keys a
  | .both a b | .either a b => keys a ++ keys b
  | .atLeast k _ | .atMost k _ | .equalTo k _ => [(k, true)]
  | .share a b .. | .atMostShare a b .. | .majority a b => [(a, true), (b, true)]
  | .sumEq k parts => (k :: parts).map (·, true)

def label : Outcome → String
  | .engaged => "engaged"
  | .outside => "outside"
  | .unknown => "unknown"
  | .excluded => "excluded"

def parseWorld (book : String) (r : Rule) (args : List String) : Except String World := do
  let allowed := keys r.trigger ++ keys r.exception
  let mut w : World := {}
  let mut seen := []
  for arg in args do
    let [k, v] := arg.splitOn "=" | throw "Use key=value"
    if seen.contains k then throw s!"Duplicate fact {k}"
    seen := k :: seen
    if allowed.contains (k, true) then
      let some n := v.toNat? | throw s!"Expected a natural number for {k}"
      if validNumber book k n then
        w := { w with numbers := (k, n) :: w.numbers }
    else if allowed.contains (k, false) then
      if v != "true" && v != "false" then throw s!"Expected true or false for {k}"
      w := { w with facts := (k, v == "true") :: w.facts }
    else throw s!"Unknown input {k} for this reading"
  return w

/-- Input for the test harness. Each row contains a zero-based rule index
and a possibly empty series of observations, separated by tabs. -/
def batch (src : IO.FS.Stream) : IO Unit := do
  let rows := entries
  repeat
    let line ← src.getLine
    if line.isEmpty then break
    let key :: args := line.trimAsciiEnd.toString.splitOn "\t" | throw <| IO.userError "Empty row"
    let some index := key.toNat? | throw <| IO.userError "Bad index"
    let some (book, r) := rows[index]? | throw <| IO.userError "Index outside the rulebook"
    match parseWorld book r args with
    | .error s => throw <| IO.userError s
    | .ok w => IO.println (label (r.eval w))

def one (book sectionId : String) (args : List String) : IO Unit := do
  let choices := entries.filter fun (b, r) =>
    b == book && (if b == "Cap1" then r.slug.startsWith (sectionId.toLower ++ "-")
                  else toString r.article == sectionId)
  if choices.isEmpty then throw <| IO.userError "No readings at this address"
  match args with
  | [] =>
    for (_, r) in choices do IO.println s!"{r.slug} [{modeName r.mode}] {r.actor} — {r.action}"
  | slug :: obs =>
    let some (_, r) := choices.find? (fun p => p.2.slug == slug)
      | throw <| IO.userError "Unknown reading. Omit the slug to list available readings."
    let w ← IO.ofExcept (parseWorld book r obs)
    if w.facts.length + w.numbers.length != obs.length then
      IO.eprintln "An invalid date or time, or a date outside this review, was treated as unknown."
    IO.println (ruleJson book r).pretty
    IO.println s!"Formal result = {label (r.eval w)}"

def help : String :=
  "Hong Kong law · Readings in Lean 4\n" ++
  "  hkrules BOOK NUMBER                     list readings at an address\n" ++
  "  hkrules BOOK NUMBER SLUG [name=value]   test a reading with observations\n" ++
  "  hkrules --json                          export the complete reader inventory\n" ++
  "  hkrules --batch                         read tab-separated trials on stdin\n\n" ++
  "Books  " ++ String.intercalate "  " (books.map Prod.fst) ++ "\n" ++
  "Examples\n  hkrules BL 75 quorum allMembers=90 membersPresent=45\n" ++
  "  hkrules Cap1 10B\n  hkrules Cap622 107 deliver validNameChangeSpecialResolutionPassed=true\n\n" ++
  "Omit an unknown input. A result tests the stated reading only. See docs/RULEBOOK.md."

end RuleCLI

def runCommand (args : List String) : IO Unit := do
  match args with
  | [] | ["--help"] | ["-h"] => IO.println RuleCLI.help
  | ["--json"] => IO.println <| (Lean.Json.arr <|
      RuleCLI.entries.map fun p => RuleCLI.ruleJson p.1 p.2).compress
  | ["--batch"] => RuleCLI.batch (← IO.getStdin)
  | book :: article :: tail => RuleCLI.one book article tail
  | _ => throw <| IO.userError "Expected a book and address. See hkrules --help."

def main (args : List String) : IO UInt32 := do
  try
    runCommand args
    return 0
  catch e =>
    IO.eprintln s!"hkrules: {e}"
    return 2
