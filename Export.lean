import HKLaw.Annex
import HKLaw.Basic
import HKLaw.Catalogue
import HKLaw.Companies
import HKLaw.Constitution
import HKLaw.Continuity
import HKLaw.Data
import HKLaw.Employment
import HKLaw.Incorporation
import HKLaw.References
import HKLaw.Subsections
import HKLaw.SubsectionData
import HKLaw.Timeline
import HKLaw.Wages
import Lean.Data.Json

/-!
Produce a small machine-readable view of actual Lean computations. The
offline explorer never represents its own JavaScript as proof checking.
-/

open HKLaw
open Lean (Json toJson)

private def tallies : List Annex.Tally :=
  [⟨40, 50, 20, 50⟩, ⟨40, 50, 21, 50⟩, ⟨40, 50, 20, 49⟩,
   ⟨20, 25, 10, 13⟩, ⟨20, 25, 11, 13⟩, ⟨20, 24, 20, 24⟩,
   ⟨36, 49, 14, 26⟩, ⟨37, 49, 29, 35⟩, ⟨41, 49, 20, 45⟩]

private def observables : Json :=
  Json.mkObj [
    ("votes", toJson (tallies.map fun t => [Annex.governmentPass t, Annex.memberPass t])),
    ("selection", toJson ([750, 751, 1416, 1501].map Annex.ceVote)),
    ("nomination", toJson [Annex.ceNomination ⟨128, 15, 15, 15, 15⟩,
                           Annex.ceNomination ⟨129, 15, 15, 15, 14⟩]),
    ("readings", toJson ([Role.ground, .consequence, .procedure, .review].map
      fun r => evaluateRole r true false)),
    ("vacant", toJson [((Constitution.vacancyOrder .ground .vacant).isSome),
                        ((Constitution.vacancyOrder .consequence .vacant).isSome)]),
    ("alternative", toJson ([47, 48, 49].map fun h =>
      Incorporation.alternative39_2A .ground ⟨true, 60, false, true, h⟩)),
    ("sum", toJson [Incorporation.amount8A1 .ground ⟨false, false, true⟩ 12345,
                    Incorporation.amount8A1 .consequence ⟨false, false, true⟩ 12345,
                    Incorporation.amount8A1 .consequence ⟨false, false, true⟩ 0]),
    ("hours", toJson [Employment.firstFourPass 1080 1020 1020 960,
                      Employment.firstFourPass 1080 1020 1020 959,
                      Employment.firstFourPass 960 1020 1020 1080]),
    ("leave", toJson ((List.range 13).map Employment.annualLeaveDays)),
    ("sick", toJson ((List.range 42).map Employment.sickDaysUnused)),
    ("pay", toJson ([1100000, 990000, 953330, 858000].map (Wages.topUpCents 0 14040))),
    ("splitMinute", toJson [Wages.topUpCents 0 1 71, Wages.topUpCents 60 60 8520,
                            Wages.topUpCents 60 0 4000, Wages.topUpCents 0 60 4520]),
    ("list", toJson ([19970630, 19970701, 19981104, 20051027, 20171104, 20200630,
                       20240229, 20260229, 20270101].map Timeline.listingCount)),
    ("saved", toJson ([some 20140302, some 20140303, none].map
      fun d => Continuity.notice114 d (some true) (some true) (some true) == .preserveOld)),
    ("catalogue", toJson [Catalogue.articleNumbers.length, Data.citations.length,
                          (Data.citations.map Citation.mentionsEN).sum,
                          (Data.citations.map Citation.mentionsTC).sum]),
    ("local", toJson [
      (Subsections.Archive.blocks.map Subsections.Block.count).sum,
      (Subsections.Archive.blocks.map Subsections.Block.enTotal).sum,
      (Subsections.Archive.blocks.map Subsections.Block.tcTotal).sum]),
    ("archive", toJson [Companies.en.length, (Companies.mentions Companies.en).length,
                        Companies.enWhole.length, Companies.enPartial.length])
  ]

def main : IO Unit := IO.println observables.compress
