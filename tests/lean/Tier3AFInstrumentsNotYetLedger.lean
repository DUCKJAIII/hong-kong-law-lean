import HKLaw

/-! Smoke checks and kernel verification for `HKLaw.Tier3AFInstrumentsNotYetLedger`. -/
open HKLaw.Tier3AFInstrumentsNotYetLedger
open HKLaw.OrdinanceTierClassification

#guard classifyChapter "A101" == .t3AInstrument
#guard classifyChapter "A501" == .t3AInstrument
#guard classifyChapter "585" == .t3FNotYet
#guard classifyChapter "657" == .t3FNotYet
#guard classifyChapter "10E" == .t3FNotYet

#print axioms HKLaw.Tier3AFInstrumentsNotYetLedger.tier3AF_summary_verified
#print axioms HKLaw.Tier3AFInstrumentsNotYetLedger.tier3A_60_instruments_and_tier3F_24_notYet_verified
