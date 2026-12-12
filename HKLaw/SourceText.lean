import Std

/-!
# Complete source texts retained for local research

The serializer in scripts/text_lean.py checks UTF-8, XML well-formedness and
the SHA-256 value against the supplied bytes. It gives each edition its own
namespace. The kernel checks the number of chunks in each block. Chapter
identity, byte and character totals, and the digest are supplied metadata.
These types make no claim about authenticity, commencement or legal effect.
-/

namespace HKLaw.SourceText

/-- Retain the exact catalogue code, including suffixes or an instrument's A. -/
inductive Chapter where
  | cap (code : String)
  | instrument (code : String)
  deriving Repr, DecidableEq

inductive Language where
  | english
  | traditionalChinese
  deriving Repr, DecidableEq

structure Fingerprint where
  sha256 : String
  deriving Repr, DecidableEq

/-- A certificate only traverses the outer list of up to twenty pieces. -/
structure Block where
  chunks : List String
  count : Nat
  checked : chunks.length = count ∧ 1 ≤ count ∧ count ≤ 20

structure Document where
  chapter : Chapter
  language : Language
  fingerprint : Fingerprint
  bytes : Nat
  characters : Nat
  blocks : List Block

def Document.chunks (d : Document) : List String :=
  d.blocks.flatMap Block.chunks

def Document.chunkCount (d : Document) : Nat :=
  (d.blocks.map Block.count).sum

/-- Concatenate in source order at runtime. No separator or newline is added. -/
def Document.xml (d : Document) : String :=
  d.chunks.foldl (fun acc part => acc ++ part) ""

theorem length_flattened (blocks : List Block) :
    (blocks.flatMap Block.chunks).length = (blocks.map Block.count).sum := by
  induction blocks with
  | nil => rfl
  | cons b bs ih =>
    rw [List.flatMap_cons, List.length_append, List.map_cons, List.sum_cons, b.checked.1, ih]

theorem Document.chunks_length (d : Document) :
    d.chunks.length = d.chunkCount :=
  length_flattened d.blocks

end HKLaw.SourceText
