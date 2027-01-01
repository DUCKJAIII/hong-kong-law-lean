#!/usr/bin/env bash
# No live legal data dependencies. The full check always requires a real Lean toolchain.
set -euo pipefail
cd "$(dirname "$0")/.."
export HKLAW_ROOT="$PWD"
unset BASH_ENV ENV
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
mode="${1:-full}"
jobs="${HKLAW_JOBS:-$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4)}"
if ! [[ "$jobs" =~ ^[0-9]+$ ]] || (( jobs < 1 )); then
  jobs=4
fi
if (( jobs > 8 )); then
  jobs=8
fi
run_parallel() {
  local runner="$1"
  local max_workers="$2"
  HKLAW_RUNNER="$runner" "$python_bin" -c '
import concurrent.futures, os, subprocess, sys
runner = os.environ["HKLAW_RUNNER"]
root = os.environ["HKLAW_ROOT"]
workers = max(1, min(int(sys.argv[1]), 8))
lines = [line for line in sys.stdin.read().splitlines() if line]
if not lines:
    sys.exit(0)
cmds = [[runner, "--noprofile", "--norc", "-euo", "pipefail", "-c", "cd \"$HKLAW_ROOT\" && " + line] if runner == "bash" else [runner, *line.split("\t")] for line in lines]
results = [None] * len(cmds)
failed = False
with concurrent.futures.ThreadPoolExecutor(max_workers=min(workers, len(cmds))) as pool:
    future_map = {pool.submit(subprocess.run, cmd, cwd=root, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True): i for i, cmd in enumerate(cmds)}
    for fut in concurrent.futures.as_completed(future_map):
        idx = future_map[fut]
        res = fut.result()
        results[idx] = res
        if res.returncode != 0 and not failed:
            failed = True
            for other in future_map:
                other.cancel()
for line, res in zip(lines, results):
    if res is None:
        continue
    if res.stdout:
        sys.stdout.write(res.stdout)
        if not res.stdout.endswith("\n"):
            sys.stdout.write("\n")
    if res.stderr:
        sys.stderr.write(res.stderr)
        if not res.stderr.endswith("\n"):
            sys.stderr.write("\n")
    if res.returncode != 0:
        print(f"Check failed (exit {res.returncode}): {line}", file=sys.stderr)
sys.exit(1 if failed else 0)
' "$max_workers"
}
stage1_checks=(
  "scripts/generate.py	--check"
  "scripts/catalogue.py	--check"
  "scripts/addresses.py	--check"
  "scripts/release.py	--check"
  "scripts/provisions.py	--check"
  "scripts/norms.py	--check"
  "scripts/norm_evidence.py	--check"
  "scripts/norm_controls.py	--check"
  "scripts/rulebook.py	--check"
  "scripts/exchange.py	--check"
  "scripts/corporate.py	--check"
  "scripts/appointments.py	--check"
  "scripts/societies.py	--check"
  "scripts/renumbering.py	--check"
  "scripts/coverage_index.py	--check"
  "scripts/contributor_sources.py	--check"
  "scripts/volunteer_library.py	--check"
  "scripts/community.py	--check"
  "scripts/review_inbox.py"
  "scripts/authority.py	--check"
  "scripts/clause_lists.py	--check"
  "scripts/citation_scope.py	--check"
  "scripts/qualifications.py	--check"
  "scripts/local_scope.py	--check"
  "scripts/appointed_days.py	--check"
  "scripts/date_pairs.py	--check"
  "scripts/definition_scope.py	--check"
  "scripts/temporal_periods.py	--check"
  "scripts/fines.py	--check"
  "scripts/link_fixes.py	--check"
  "scripts/report.py	--check"
)
printf '%s\n' "${stage1_checks[@]}" | run_parallel "$python_bin" "$jobs"
if [[ "$mode" != "--proofs" ]]; then
  export HKLAW_PYTHON="$python_bin"
  run_parallel bash 2 <<'INNER_EOF'
"$HKLAW_PYTHON" -m unittest discover -s tests
node --test tests/*.test.cjs
INNER_EOF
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
lean_checks=(tests/Checks.lean)
for check in tests/lean/*.lean; do
  [[ -f "$check" ]] || continue
  lean_checks+=("$check")
done
lake env "$python_bin" -c '
import concurrent.futures, subprocess, sys
workers = max(1, min(int(sys.argv[1]), 8))
files = [sys.argv[2], *sorted(sys.argv[3:])]
with concurrent.futures.ThreadPoolExecutor(max_workers=min(workers, len(files))) as pool:
    results = list(pool.map(lambda f: subprocess.run(["lean", f], stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True), files))
failed = False
chunks = []
for f, res in zip(files, results):
    if res.stdout:
        chunks.append(res.stdout)
        sys.stdout.write(res.stdout)
        if not res.stdout.endswith("\n"):
            sys.stdout.write("\n")
    if res.stderr:
        sys.stderr.write(res.stderr)
        if not res.stderr.endswith("\n"):
            sys.stderr.write("\n")
    if res.returncode != 0:
        print(f"Lean check failed (exit {res.returncode}): {f}", file=sys.stderr)
        failed = True
with open(".cache/axioms.txt", "w", encoding="utf-8", newline="\n") as out:
    out.write("".join(chunks))
sys.exit(1 if failed else 0)
' "$jobs" "${lean_checks[@]}"
if grep -Eq 'sorryAx|ofReduceBool|ofReduceNat' .cache/axioms.txt; then
  echo "Unexpected admission or native reduction in the sampled dependencies." >&2
  exit 1
fi
if [[ "$mode" == "--proofs" ]]; then
  echo "Lean library and smoke tests passed. Native export and Node checks skipped."
  exit 0
fi
export HKLAW_PYTHON="$python_bin"
run_parallel bash "$jobs" <<'INNER_EOF'
.lake/build/bin/hkexport > .cache/results.json && node scripts/compare.cjs .cache/results.json
"$HKLAW_PYTHON" scripts/provisions.py --stream | .lake/build/bin/hkprovisions
"$HKLAW_PYTHON" scripts/norms.py --stream | .lake/build/bin/hknorms > .cache/norm-lean.json && "$HKLAW_PYTHON" scripts/norms.py --lean .cache/norm-lean.json
"$HKLAW_PYTHON" tests/check_patterns.py
"$HKLAW_PYTHON" scripts/rulebook.py --verify
INNER_EOF
echo "Lean build, example checks, and cross-language results all passed."
