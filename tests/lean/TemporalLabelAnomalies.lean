import HKLaw

/-! Smoke checks and axiom verification for `HKLaw.TemporalLabelAnomalies`. -/
open HKLaw

set_option maxRecDepth 8192
set_option maxHeartbeats 8000000

example : TemporalLabelAnomalies.classifyTemporalPair "i" "1" = .canonicalRoman 1 := by decide
example : TemporalLabelAnomalies.classifyTemporalPair "iv" "4" = .canonicalRoman 4 := by decide
example : TemporalLabelAnomalies.classifyTemporalPair "l" "50" = .canonicalRoman 50 := by decide
example : TemporalLabelAnomalies.classifyTemporalPair "iiii" "4" = .anomaly .other := by decide
example : TemporalLabelAnomalies.classifyTemporalPair "I" "1" = .anomaly .uppercaseRoman := by decide
example : TemporalLabelAnomalies.classifyTemporalPair "0" "" = .zeroVsEmpty := by decide
example : TemporalLabelAnomalies.classifyTemporalPair "01" "1" = .anomaly .other := by decide
example : TemporalLabelAnomalies.classifyTemporalPair "3a" "3A" = .anomaly .caseDifference := by decide
example : TemporalLabelAnomalies.classifyTemporalPair "b,c" "b" = .anomaly .commaJoined := by decide
example : TemporalLabelAnomalies.classifyTemporalPair "1A" "1" = .anomaly .droppedLetterSuffix := by decide
example : TemporalLabelAnomalies.classifyTemporalPair "2" "4" = .anomaly .numericShift := by decide
example : TemporalLabelAnomalies.classifyTemporalPair "" "" = .invalidInput := by decide
example : TemporalLabelAnomalies.parseCanonicalRoman? "iiii" = none := by decide
example : TemporalLabelAnomalies.isValidTemporalId "l" = true := by decide
example : TemporalLabelAnomalies.isValidTemporalId "I" = false := by decide
example : TemporalLabelAnomalies.isValidTemporalId "" = false := by decide

#print axioms HKLaw.TemporalLabelAnomalies.parse_canonical_roundtrip
#print axioms HKLaw.TemporalLabelAnomalies.zero_vs_empty_iff
#print axioms HKLaw.TemporalLabelAnomalies.invalid_input_iff
#print axioms HKLaw.TemporalLabelAnomalies.canonical_roman_iff
#print axioms HKLaw.TemporalLabelAnomalies.rows_length_and_nodup
#print axioms HKLaw.TemporalLabelAnomalies.weighted_count_and_language_split
#print axioms HKLaw.TemporalLabelAnomalies.anomaly_kind_partition
#print axioms HKLaw.TemporalLabelAnomalies.zero_vs_empty_count_eq_ten
#print axioms HKLaw.TemporalLabelAnomalies.all_rows_classify_non_canonical
#print axioms HKLaw.TemporalLabelAnomalies.both_languages_have_anomalies
#print axioms HKLaw.TemporalLabelAnomalies.positive_and_negative_contrasts
