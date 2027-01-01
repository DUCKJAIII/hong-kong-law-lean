import HKLaw

/-! Smoke checks and axiom verification for `HKLaw.EditionMetadataAnomalies`. -/
open HKLaw
open HKLaw.EditionMetadataAnomalies

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

private def cap537CKVersion : String := "2026-10-09T00:00:00"
private def cap537CKZhDigest : SourceText.Fingerprint :=
  ⟨"226b9298de39389664aa9f967631d96853b069f951fa123b6bd92f2c12f5310b"⟩
private def cap372CVersion : String := "1997-06-30T00:00:00"
private def cap372CZhDigest : SourceText.Fingerprint :=
  ⟨"d81519bfa0acf3a5f57b40813c9faffb6a81400ad7a19cf398a244e52c42407c"⟩

-- 78th row (`Cap. 372C`, `zh-Hant`, `main_language`) and exact counts.
example : rows.length = 78 := by decide +kernel
example : (⟨"372C", "zh-Hant", .mainLanguage, "en", "zh-Hant"⟩ : MetadataRow) ∈ rows := by
  decide +kernel
example : rowsOf .mainLanguage =
    [⟨"372C", "zh-Hant", .mainLanguage, "en", "zh-Hant"⟩] := by decide +kernel
example : docsOf .docNumber = docsOf .identifier := by decide +kernel

-- Boundary and counterexample checks on `editionJoinGate`.
-- Cap. 61H with its own exact edition still blocks until the Cap. 61I docNumber collision is reviewed.
example : editionJoinGate "61H" .english cap61HVersion cap61HEnDigest "61H" true true false = none := by
  decide +kernel
example : editionJoinGate "61H" .traditionalChinese cap61HVersion cap61HZhDigest "61H" true true false = none := by
  decide +kernel
-- Even after collision review, Cap. 61I's version or digest cannot join onto Cap. 61H.
example : editionJoinGate "61H" .english cap61IVersion cap61IEnDigest "61H" true true true = none := by
  decide +kernel
example : editionJoinGate "61H" .english cap61HVersion cap61IEnDigest "61H" true true true = none := by
  decide +kernel
-- Cap. 61I cannot join onto Cap. 61I with embedded "61H" even when resolved.
example : editionJoinGate "61I" .english cap61IVersion cap61IEnDigest "61H" true true true = none := by
  decide +kernel
-- Exact Cap. 61H edition passes once catalogue, language, docNumber, and collision review all pass.
example : editionJoinGate "61H" .english cap61HVersion cap61HEnDigest "61H" true true true =
    some ⟨"61H", .english, cap61HVersion, cap61HEnDigest⟩ := by
  decide +kernel
-- Unlisted "A604" (embedded in Cap. 642) is blocked even when all flags are true.
example : editionJoinGate "A604" .english cap1Version cap1EnDigest "A604" true false true = none := by
  decide +kernel
example : editionJoinGate "A604" .english cap1Version cap1EnDigest "A604" true true false = none := by
  decide +kernel
example : editionJoinGate "A604" .english cap1Version cap1EnDigest "A604" true true true = none := by
  decide +kernel
-- Chapter-wide collision check: listed "537CK" (only observed in Cap. 537CJ en) blocks zh-Hant until resolved.
example : editionJoinGate "537CK" .traditionalChinese cap537CKVersion cap537CKZhDigest "537CK" true true false = none := by
  decide +kernel
example : editionJoinGate "537CK" .traditionalChinese cap537CKVersion cap537CKZhDigest "537CK" true true true =
    some ⟨"537CK", .traditionalChinese, cap537CKVersion, cap537CKZhDigest⟩ := by
  decide +kernel
-- Cap. 372C (zh-Hant) fails on bad embedded language and on unreviewed contrast.
example : editionJoinGate "372C" .traditionalChinese cap372CVersion cap372CZhDigest "372C" false true true = none := by
  decide +kernel
example : editionJoinGate "372C" .traditionalChinese cap372CVersion cap372CZhDigest "372C" true true false = none := by
  decide +kernel
-- Clean listed edition (Cap. 1 en) passes with exact version and digest, and fails on version or digest mismatch.
example : editionJoinGate "1" .english cap1Version cap1EnDigest "1" true true false =
    some ⟨"1", .english, cap1Version, cap1EnDigest⟩ := by
  decide +kernel
example : editionJoinGate "1" .english "2025-01-01T00:00:00" cap1EnDigest "1" true true false = none := by
  decide +kernel
example : editionJoinGate "1" .english cap1Version cap1ZhDigest "1" true true false = none := by
  decide +kernel

-- Axiom checks on every main theorem.
#print axioms HKLaw.EditionMetadataAnomalies.metadata_totals
#print axioms HKLaw.EditionMetadataAnomalies.per_language_check_counts
#print axioms HKLaw.EditionMetadataAnomalies.cap61I_carries_61H_internally
#print axioms HKLaw.EditionMetadataAnomalies.cap112CX_carries_112DA
#print axioms HKLaw.EditionMetadataAnomalies.cap372C_zh_quad_contrast
#print axioms HKLaw.EditionMetadataAnomalies.doc_number_observed_ne_comparison
#print axioms HKLaw.EditionMetadataAnomalies.mem_snapshot_block_listed
#print axioms HKLaw.EditionMetadataAnomalies.cap61H_and_cap61I_catalogue_collision
#print axioms HKLaw.EditionMetadataAnomalies.observed_doc_number_partition
#print axioms HKLaw.EditionMetadataAnomalies.embedded_doc_number_cannot_identify_chapter
#print axioms HKLaw.EditionMetadataAnomalies.exact_edition_implies_listed
#print axioms HKLaw.EditionMetadataAnomalies.edition_join_gate_unconfirmed
#print axioms HKLaw.EditionMetadataAnomalies.edition_join_gate_version_or_digest_mismatch
#print axioms HKLaw.EditionMetadataAnomalies.edition_join_gate_unlisted
#print axioms HKLaw.EditionMetadataAnomalies.edition_join_gate_bad_language
#print axioms HKLaw.EditionMetadataAnomalies.edition_join_gate_doc_number_mismatch
#print axioms HKLaw.EditionMetadataAnomalies.edition_join_gate_unreviewed_contrast
#print axioms HKLaw.EditionMetadataAnomalies.edition_join_gate_unreviewed_collision
#print axioms HKLaw.EditionMetadataAnomalies.cap61I_embedded_61H_blocked
#print axioms HKLaw.EditionMetadataAnomalies.unlisted_capA604_blocked
#print axioms HKLaw.EditionMetadataAnomalies.edition_join_gate_iff
