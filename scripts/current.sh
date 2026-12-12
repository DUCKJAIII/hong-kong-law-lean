#!/usr/bin/env bash
# Accept --from relative to the caller's directory, even when invoked by absolute path.
set -euo pipefail
umask 077
script="$(cd "$(dirname "$0")" && pwd)/current.py"
for cmd in python3 python3.14 python3.13 python3.12 python3.11 python3.10; do
  if command -v "$cmd" >/dev/null && "$cmd" -c \
    'import sys, pyexpat; assert sys.version_info >= (3, 10)' >/dev/null 2>&1; then
    exec "$cmd" "$script" "$@"
  fi
done
echo "Need Python 3.10+ with XML support." >&2
exit 1
