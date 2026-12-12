import HKLaw.Data
import HKLaw.References

/-!
# Structural checks against the bilingual projection

These theorems range over the generated data. The parser and the editorial
choice of a role are outside the trusted argument. The chapter partition is
independently encoded in Basic.lean. See docs/SOURCES.md.
-/

namespace HKLaw.Catalogue
open Data

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

def articleNumbers : List Nat :=
  chapterArticles.flatMap fun entry => entry.2

theorem headings_complete : articleNumbers = List.range' 1 160 := by decide +kernel

theorem chapter_sizes :
    chapterArticles.map (fun entry => entry.2.length) = [11, 12, 19, 62, 31, 14, 8, 2, 1] :=
  by decide +kernel

theorem chapters_agree :
    (chapterArticles.all fun entry =>
      entry.2.all fun n => chapterOf n == some entry.1) = true := by decide +kernel

def citationKeys : List (Nat × Target) := citations.map fun c => (c.source, c.target)

theorem no_duplicate_pairs : citationKeys.Nodup := by decide +kernel

theorem both_languages : citations.all Citation.bilingual = true := by decide +kernel

theorem expanded_mentions :
    (citations.map Citation.mentionsEN).sum = 31 ∧
    (citations.map Citation.mentionsTC).sum = 32 := by decide +kernel

theorem count_difference :
    (citations.filter fun c => c.mentionsEN != c.mentionsTC) =
      [⟨18, .annex 3, 3, 4, .mixed⟩] := by decide +kernel

theorem indexed_or_external : citations.all Citation.inScope = true := by decide +kernel

theorem resolution_partition :
    (citations.filter fun c => resolve c.target == .indexed).length = 23 ∧
    (citations.filter fun c => resolve c.target == .external) =
      [⟨11, .constitution 31, 1, 1, .authority⟩] := by decide +kernel

/-- Apply the role selected for this particular source and target, if any. -/
def readingFor (source : Nat) (target : Target) : Option Reading :=
  (citations.find? fun c => c.source == source && c.target == target).bind
    fun c => c.role.reading?

theorem distinct_references_in_article_53 :
    readingFor 53 (.article 45) = none ∧
    readingFor 53 (.paragraph 53 1) = some .consequence := by decide +kernel

theorem article_49_reading :
    readingFor 49 (.article 50) = some .ground := by decide +kernel

theorem two_illustrative_readings_only :
    (citations.filter fun c => c.role.reading?.isSome).length = 2 := by decide +kernel

/-- Negative controls. An invalid local article is not a foreign instrument. -/
theorem missing_controls :
    resolve (.article 0) = .missing ∧ resolve (.article 161) = .missing ∧
    resolve (.category 24 2 7) = .missing ∧ resolve (.annex 4) = .missing ∧
    resolve (.chapter 10) = .missing := by decide

end HKLaw.Catalogue
