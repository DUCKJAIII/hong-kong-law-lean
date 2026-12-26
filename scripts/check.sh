#!/usr/bin/env bash
# No live legal data dependencies. The full check always requires a real Lean toolchain.
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ $# -gt 1 || ( $# == 1 && "$1" != "--offline" && "$1" != "--proofs" ) ]]; then
  echo "Usage: scripts/check.sh [--offline|--proofs]" >&2
  exit 2
fi
python_bin=""
for cmd in python3 python3.14 python3.13 python3.12 python3.11 python3.10; do
  if command -v "$cmd" >/dev/null && "$cmd" -c 'import sys, pyexpat; assert sys.version_info >= (3, 10)' >/dev/null 2>&1; then
    python_bin="$cmd"
    break
  fi
done
if [[ -z "$python_bin" ]]; then
  echo "Need Python 3.10+ with XML support." >&2
  exit 1
fi
"$python_bin" --version
"$python_bin" scripts/generate.py --check
"$python_bin" scripts/catalogue.py --check
"$python_bin" scripts/addresses.py --check
"$python_bin" scripts/release.py --check
"$python_bin" scripts/provisions.py --check
"$python_bin" scripts/norms.py --check
"$python_bin" scripts/norm_evidence.py --check
"$python_bin" scripts/norm_controls.py --check
"$python_bin" scripts/rulebook.py --check
"$python_bin" scripts/exchange.py --check
"$python_bin" scripts/corporate.py --check
"$python_bin" scripts/appointments.py --check
"$python_bin" scripts/societies.py --check
"$python_bin" scripts/renumbering.py --check
"$python_bin" scripts/coverage_index.py --check
"$python_bin" scripts/contributor_sources.py --check
"$python_bin" scripts/volunteer_library.py --check
"$python_bin" scripts/community.py --check
"$python_bin" scripts/review_inbox.py
"$python_bin" scripts/authority.py --check
"$python_bin" scripts/clause_lists.py --check
"$python_bin" scripts/citation_scope.py --check
"$python_bin" scripts/qualifications.py --check
"$python_bin" scripts/local_scope.py --check
"$python_bin" scripts/appointed_days.py --check
"$python_bin" scripts/date_pairs.py --check
"$python_bin" scripts/definition_scope.py --check
"$python_bin" scripts/temporal_periods.py --check
"$python_bin" scripts/fines.py --check
"$python_bin" scripts/link_fixes.py --check
"$python_bin" scripts/report.py --check
mode="${1:-full}"
if [[ "$mode" != "--proofs" ]]; then
  "$python_bin" -m unittest discover -s tests
  HKLAW_PYTHON="$python_bin" node --test tests/*.test.cjs
fi
if [[ "$mode" == "--offline" ]]; then
  echo "Offline data and application checks passed. Lean compilation was not requested."
  exit 0
fi
if [[ -x .cache/lean/bin/lake ]]; then
  export PATH="$PWD/.cache/lean/bin:$PATH"
elif [[ -d "$HOME/.elan/bin" ]]; then
  export PATH="$HOME/.elan/bin:$PATH"
fi
if ! command -v lake >/dev/null; then
  echo "Lake unavailable. See scripts/bootstrap-lean.sh or install elan." >&2
  exit 1
fi
actual="$(lean --version)"
echo "$actual"
case "$actual" in
  "Lean (version 4.36.0,"* | "Lean (version 4.36.0)"*) ;;
  *) echo "Expected Lean 4.36.0. Check lean-toolchain." >&2; exit 1 ;;
esac
"$python_bin" scripts/review_inbox.py --lean
if [[ "$mode" == "--proofs" ]]; then
  # Build only the elaborated library, avoiding the native executable and linker.
  lake build HKLaw:elabArts
else
  lake build
fi
mkdir -p .cache
lake env lean tests/Checks.lean | tee .cache/axioms.txt
for check in tests/lean/*.lean; do
  [[ -f "$check" ]] || continue
  lake env lean "$check" | tee -a .cache/axioms.txt
done
if grep -Eq 'sorryAx|ofReduceBool|ofReduceNat' .cache/axioms.txt; then
  echo "Unexpected admission or native reduction in the sampled dependencies." >&2
  exit 1
fi
if [[ "$mode" == "--proofs" ]]; then
  echo "Lean library and smoke tests passed. Native export and Node checks skipped."
  exit 0
fi
.lake/build/bin/hkexport > .cache/results.json
node scripts/compare.cjs .cache/results.json
"$python_bin" scripts/provisions.py --stream | .lake/build/bin/hkprovisions
"$python_bin" scripts/norms.py --stream | .lake/build/bin/hknorms > .cache/norm-lean.json
"$python_bin" scripts/norms.py --lean .cache/norm-lean.json
"$python_bin" tests/check_patterns.py
"$python_bin" scripts/rulebook.py --verify
echo "Lean build, example checks, and cross-language results all passed."
