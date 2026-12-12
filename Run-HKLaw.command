#!/bin/bash
# macOS launcher. Downloads use only official public release hosts.
set -euo pipefail
cd "$(dirname "$0")"
umask 077
export PATH="$PWD/.cache/lean/bin:$HOME/.elan/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
mkdir -p .cache
echo "Hong Kong Law in Lean · 香港法律"
echo "Downloading and checking the current English and Traditional Chinese collection."
echo "The archives, compiler and generated Lean files need several GB of local space."
echo "All project results stay under $PWD/.cache"
echo "Press Control-C at any time to interrupt."
df -h . | tail -n 1
# Download each dependency independently. A compiler outage need not prevent the audit.
if ! command -v lake >/dev/null 2>&1; then
  scripts/bootstrap-lean.sh || echo "Compiler setup incomplete. Continuing with the legislation."
fi
if scripts/current.sh --roundtrip 2>&1 | tee .cache/current.log; then
  echo "Legislation run completed. See the report path above."
  if command -v node >/dev/null 2>&1; then
    scripts/check.sh 2>&1 | tee .cache/full.log
  else
    echo "Node.js is unavailable. The web comparison has been skipped."
  fi
else
  echo "The run is incomplete. See .cache/current.log for details."
  exit 1
fi
