import HKLaw

/-! Smoke checks and kernel proof verification for `HKLaw.PairedLabelsBankingCorp`. -/
open HKLaw
open HKLaw.PairedLabelsBankingCorp

set_option maxRecDepth 8192
set_option maxHeartbeats 16000000

-- Positive shared classifier checks (including `1(a)` vs `(1)(a)` `.prefixDepth` parity)
example : classify "1(a)" "(1)(a)" = .prefixDepth := by decide
example : classify "(1)(a)" "1(a)" = .prefixDepth := by decide
example : classify "5(1)" "5(l)" = .glyph1VsL := by decide
example : classify "5(l)" "5(1)" = .glyph1VsL := by decide
example : classify "33(2)" "33" = .prefixDepth := by decide
example : classify "51" "51(4B)(a)" = .prefixDepth := by decide
example : classify "33(2)" "33(20)" = .sameBaseDiffChild := by decide
example : classify "7" "8" = .offByOneInt := by decide
example : classify "6" "5" = .offByOneInt := by decide
example : classify "24(2)" "25(2)" = .offByOneBase := by decide
example : classify "12" "12A" = .insertedLetterSuffix := by decide
example : classify "27A(3)" "27(3)" = .insertedLetterSuffix := by decide

-- Malformed and overlong label checks fall cleanly to `.other` / `none`
example : parseLabel "1ABCDEF".toList = none := by decide
example : parseLabel "1(12345678901)".toList = none := by decide
example : parseLabel "1(a)(b)(c)(d)(e)(f)".toList = none := by decide
example : parseLabel "(a)(b)(c)(d)(e)(f)(g)".toList = none := by decide
example : classify "1(12345678901)" "1(12345678901)(a)" = .other := by decide
example : classify "1ABCDEF(a)" "1ABCDEF" = .other := by decide
example : classify "" "(1)" = .other := by decide
example : classify "0" "1" = .other := by decide
example : classify "07" "7A" = .other := by decide
example : classify "hello" "he11o" = .other := by decide
example : classify "33(" "33(((" = .other := by decide
example : classify "11(1" "11(10)" = .other := by decide
example : classify "11" "11" = .other := by decide

-- Boundary checks via `entries_all_high_volume`
example : chapterCount "1" = 0 := by decide
example : chapterCount "602" = 0 := by decide
example : countInSnapshot "602" = 17 := by decide
example : countInSnapshot "571" = 18 := by decide
example : "602" ∉ chapters := by
  intro h
  have hge := (entries_all_high_volume "602").mp h
  have h17 : countInSnapshot "602" = 17 := by decide
  omega
example : "571" ∈ chapters := by
  apply (entries_all_high_volume "571").mpr
  have h18 : countInSnapshot "571" = 18 := by decide
  omega

-- Shared fail-closed verification guard
example : verificationGuard ⟨none, some true, some true⟩ = .unresolved := by decide
example : verificationGuard ⟨some true, none, some true⟩ = .unresolved := by decide
example : verificationGuard ⟨some true, some true, none⟩ = .unresolved := by decide
example : verificationGuard ⟨some false, some true, some true⟩ = .unresolved := by decide
example : verificationGuard ⟨some true, some false, some true⟩ = .unresolved := by decide
example : verificationGuard ⟨some true, some true, some false⟩ = .unresolved := by decide
example : verificationGuard ⟨some true, some true, some true⟩ = .readyToReconcile := by decide

#print axioms HKLaw.PairedLabelsBankingCorp.entries_count_and_nodup
#print axioms HKLaw.PairedLabelsBankingCorp.entries_all_high_volume
#print axioms HKLaw.PairedLabelsBankingCorp.pattern_partition
#print axioms HKLaw.PairedLabelsBankingCorp.level_breakdown
#print axioms HKLaw.PairedLabelsBankingCorp.paired_review_overlap
#print axioms HKLaw.PairedLabelsBankingCorp.classify_symmetric
#print axioms HKLaw.PairedLabelsBankingCorp.no_mechanical_language_priority
#print axioms HKLaw.PairedLabelsBankingCorp.fail_closed_resolution_guard
