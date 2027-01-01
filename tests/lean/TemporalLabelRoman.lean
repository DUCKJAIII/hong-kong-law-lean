import HKLaw

/-! Smoke checks and axiom verification for `HKLaw.TemporalLabelRoman`. -/
open HKLaw.TemporalLabelRoman

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

-- Positive codec and normalization checks
example : natToRoman? 1 = some "i" := by decide
example : natToRoman? 4 = some "iv" := by decide
example : natToRoman? 9 = some "ix" := by decide
example : natToRoman? 40 = some "xl" := by decide
example : natToRoman? 50 = some "l" := by decide
example : natToRoman? 90 = some "xc" := by decide
example : natToRoman? 3999 = some "mmmcmxcix" := by decide
example : romanToNat? "xl" = some 40 := by decide
example : romanToNat? "xc" = some 90 := by decide
example : romanToNat? "l" = some 50 := by decide
example : matchesCanonicalRoman "xl" "40" = true := by decide
example : matchesCanonicalRoman "xc" "90" = true := by decide
example : matchesCanonicalRoman "l" "50" = true := by decide

-- Negative boundary checks
example : romanToNat? "" = none := by decide
example : romanToNat? "iiii" = none := by decide
example : romanToNat? "I" = none := by decide
example : romanToNat? "vv" = none := by decide
example : romanToNat? "ic" = none := by decide
example : romanToNat? "l " = none := by decide
example : natToRoman? 0 = none := by decide
example : natToRoman? 4000 = none := by decide
example : matchesCanonicalRoman "iiii" "4" = false := by decide
example : matchesCanonicalRoman "I" "1" = false := by decide
example : matchesCanonicalRoman "0" "0" = false := by decide
example : matchesCanonicalRoman "01" "1" = false := by decide
example : matchesCanonicalRoman "l" "1" = false := by decide

-- Weighted reconciliation sanity checks
example : findingsPartition.enWeightedTotal = 1353 := by decide
example : findingsPartition.zhWeightedTotal = 1446 := by decide
example : findingsPartition.groupedRowsTotal = 2751 := by decide
example : fiftyRomanWitnesses.length = 19 := by decide

#print axioms HKLaw.TemporalLabelRoman.roman_to_nat_valid
#print axioms HKLaw.TemporalLabelRoman.nat_to_roman_to_nat
#print axioms HKLaw.TemporalLabelRoman.numeral_table_valid_and_sorted
#print axioms HKLaw.TemporalLabelRoman.canonical_totals_match_tsv
#print axioms HKLaw.TemporalLabelRoman.global_temporal_label_partition
#print axioms HKLaw.TemporalLabelRoman.fifty_roman_witnesses_verified
#print axioms HKLaw.TemporalLabelRoman.letter_l_is_fifty_not_one
#print axioms HKLaw.TemporalLabelRoman.canonical_codec_rejects_malformed
