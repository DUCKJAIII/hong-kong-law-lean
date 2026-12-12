import HKLaw.Provisions
import HKLaw.EditionData

/-!
A streaming execution of the structural rules over the entire saved hierarchy.
Supply the TSV via scripts/provisions.py --stream. No case facts are assumed.
The executable checks the rows. The universal proofs live in HKLaw.Provisions.
-/
open HKLaw.Provisions HKLaw.Current

namespace Hierarchy

def marker : String → Option Mark
  | "-" => some .absent
  | "operational" => some .operational
  | "pending" => some .pending
  | "suspended" => some .suspended
  | "repealed" => some .repealed
  | "omitted" => some .omitted
  | "expiredSpent" => some .expiredSpent
  | "superseded" => some .superseded
  | "other" => some .other
  | _ => none

def scope : String → Option Scope
  | "operationalPath" => some .operationalPath
  | "checkEdition" => some .checkEdition
  | "checkStatus" => some .checkStatus
  | "unmarked" => some .unmarked
  | _ => none

def parse (line : String) : Option Node := do
  let [ed, pos, parent, kind, label, mark, declared] := line.splitOn "\t" | none
  guard (!kind.isEmpty)
  return ⟨← ed.toNat?, ← pos.toNat?, ← parent.toNat?, kind, label, ← marker mark, ← scope declared⟩

def count (t : MainCounts) : String → MainCounts
  | "section" => { t with sections := t.sections + 1 }
  | "article" => { t with articles := t.articles + 1 }
  | "schedule" => { t with schedules := t.schedules + 1 }
  | "annex" => { t with annexes := t.annexes + 1 }
  | _ => t

structure Tally where
  operationalPath : Nat := 0
  checkStatus : Nat := 0
  checkEdition : Nat := 0
  unmarked : Nat := 0
  deriving DecidableEq, Repr

def add (t : Tally) : Scope → Tally
  | .operationalPath => { t with operationalPath := t.operationalPath+1 }
  | .unmarked => { t with unmarked := t.unmarked+1 }
  | .checkEdition => { t with checkEdition := t.checkEdition+1 }
  | .checkStatus => { t with checkStatus := t.checkStatus+1 }

def header := "edition\tposition\tparent\tkind\ttemporalId\tstatus\tscope\n"

def verify (input : IO.FS.Stream) (docs : Array Document) : IO (Nat × Tally) := do
  unless (← input.getLine) == header do throw <| IO.userError "Unexpected table header"
  let mut ed := 0
  let mut index := 0
  let mut rows := 0
  let mut totals : Tally := {}
  let mut ancestors : List (Nat × Scope) := []
  let mut body : MainCounts := ⟨0,0,0,0⟩
  repeat
    let line ← input.getLine
    if line.isEmpty then break
    rows := rows + 1
    let some node := parse line.trimAsciiEnd.toString
      | throw <| IO.userError s!"Malformed node at row {rows}"
    if node.edition != ed then
      if ed != 0 then
        let some prior := docs[ed-1]? | throw <| IO.userError "No prior document"
        unless body == prior.mainBody do throw <| IO.userError s!"Main counts differ at edition {ed}"
      ed := ed + 1
      let some doc := docs[ed-1]? | throw <| IO.userError "Unexpected extra edition"
      unless node.edition == ed do throw <| IO.userError s!"Missing edition {ed}"
      index := 0
      body := ⟨0,0,0,0⟩
      ancestors := [(0, start doc.edition)]
    index := index + 1
    unless node.position == index && (node.kind == "main") == (index == 1)
        && (node.parent == 0) == (index == 1) do
      throw <| IO.userError s!"Non-consecutive position or bad main container at row {rows}"
    ancestors := ancestors.dropWhile (fun a => a.1 != node.parent)
    let some (_, parentScope) := ancestors.head?
      | throw <| IO.userError s!"Parent missing or closed at row {rows}"
    let actual := descend parentScope node.mark
    unless node.scope == actual do throw <| IO.userError s!"Review route differs at row {rows}"
    ancestors := (index, actual) :: ancestors
    body := count body node.kind
    totals := add totals actual
  let some last := docs[ed-1]? | throw <| IO.userError "No final document"
  unless ed == docs.size && ed > 0 && body == last.mainBody do
    throw <| IO.userError s!"Incomplete document inventory or final main counts at {ed}"
  return (rows, totals)

#guard (parse "1\t1\t0\tmain\t\t-\tunmarked").map Node.key == some (1,1)
#guard (parse "2\t3\t1\tsection\ts1\tother\tcheckStatus").map Node.key == some (2,3)

end Hierarchy

def main : IO Unit := do
  let docs := (HKLaw.Current.Snapshot.blocks.flatMap Block.rows).toArray
  let (count, totals) ← Hierarchy.verify (← IO.getStdin) docs
  unless count == 1134167 && totals == ⟨1042980, 13395, 72354, 5438⟩ do
    throw <| IO.userError s!"Snapshot totals differ at {count} rows {repr totals}"
  IO.println s!"Lean verified the hierarchy and review routes of {count} structural nodes in {docs.size} editions."
