import HKLaw.RenumberingControls

/-! Boundary checks and axiom verification for `HKLaw.RenumberingControls`. -/
open HKLaw HKLaw.Renumbering HKLaw.RenumberingControls

-- Host counts and moves consistency
example : allHosts.length = 34 := by decide +kernel
example : hostsInChapter 1117 = 14 := by decide +kernel
example : hostsInChapter 221 = 9 := by decide +kernel
example : hostsInChapter 2 = 6 := by decide +kernel
example : hostsInChapter 290 = 2 := by decide +kernel
example : hostsInChapter 1 = 1 ∧ hostsInChapter 8 = 1 ∧ hostsInChapter 23 = 1 := by decide +kernel
example : operationalFormerCount 1 .igco = 9 := by decide +kernel
example : operationalFormerCount 290 .adoption = 1 := by decide +kernel
example : operationalFormerCount 1117 .schools = 7 := by decide +kernel

-- Citing sites are outside `history`, while their cited domestic candidates are inside `history`
example : history ⟨1117, "s2"⟩ = none ∧ (history ⟨1117, "s5"⟩).isSome = true := by decide
example : history ⟨290, "s20J_2_a"⟩ = none ∧ (history ⟨290, "s25"⟩).isSome = true := by decide
example : history ⟨599, "s17"⟩ = none := by decide

-- Treaty reference negative boundary (Hague Convention Art. 25 at 290/s20J_2_a)
example : guardedConsult adoption 20060125 {confirmedGuarded with localInstrument := false} = none := by
  decide
example : guardedConsult adoption 20060125 confirmedGuarded = some ⟨290, "s33"⟩ := by
  decide

-- Unverified child suffix and `.currentEntry` negative boundaries (subsection (1) at 1117/s5 -> 1117/s18)
example : guardedConsult school 20080418
    { confirmedGuarded with childSuffix := some "_1", destinationChildVerified := false } = none := by
  decide
example : guardedConsult school 20080418
    { confirmedGuarded with childSuffix := some "_1", destinationChildVerified := true } =
      some ⟨1117, "s18"⟩ := by
  decide
example : guardedConsult school 20080418
    { confirmedGuarded with
        referent := .currentEntry
        childSuffix := some "_1"
        destinationChildVerified := true } = none := by
  decide

-- Date and snapshot negative boundaries
example : guardedConsult adoption 20060124 confirmedGuarded = none := by decide
example : guardedConsult school 20080417 confirmedGuarded = none := by decide
example : guardedConsult igcoSample 19940324 confirmedIgcoDated = none := by decide
example : guardedConsult igcoSample 19940325 confirmedIgcoDated = some ⟨221, "s101C"⟩ := by decide
example : guardedConsult igcoSample snapshot confirmedIgcoNoStart = none := by decide
example : guardedConsult adoption 20261208 confirmedGuarded = none := by decide
example : guardedConsult school 20261208 confirmedGuarded = none := by decide
example : guardedConsult igcoSample 20261208 confirmedIgcoDated = none := by decide
example : guardedConsult igcoSample snapshot
    { confirmedIgcoNoStart with externalStart := some 20261208 } = none := by decide

#print axioms HKLaw.RenumberingControls.hosts_derived_from_moves
#print axioms HKLaw.RenumberingControls.event_and_kind_counts
#print axioms HKLaw.RenumberingControls.former_operational_additions_derived
#print axioms HKLaw.RenumberingControls.former_non_igco_is_operational
#print axioms HKLaw.RenumberingControls.controls_outside_moves
#print axioms HKLaw.RenumberingControls.repeal_control_destinations_outside_hosts
#print axioms HKLaw.RenumberingControls.control_cited_targets_in_history
#print axioms HKLaw.RenumberingControls.guardedConsult_iff
#print axioms HKLaw.RenumberingControls.guardedConsult_blocks_external_instrument
#print axioms HKLaw.RenumberingControls.guardedConsult_blocks_unverified_child
#print axioms HKLaw.RenumberingControls.guardedConsult_implies_consult
#print axioms HKLaw.RenumberingControls.guarded_date_boundaries
#print axioms HKLaw.RenumberingControls.guarded_negative_routing_boundaries
