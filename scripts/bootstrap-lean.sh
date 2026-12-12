#!/usr/bin/env bash
# Use an official .tar.zst locally. No changes to the home directory or global toolchain.
set -euo pipefail
cd "$(dirname "$0")/.."
version="$(sed -n 's,^leanprover/lean4:v,,p' lean-toolchain)"
if [[ "$version" != 4.36.0 ]]; then
  echo "This bootstrapper has checksums for Lean 4.36.0 only." >&2
  exit 1
fi
case "$(uname -s)-$(uname -m)" in
  Darwin-arm64)   platform=darwin_aarch64; digest=49acada8749ad1343eff1224a3d2510ac61ed53363d37b5e738e8c587e7deabd ;;
  Darwin-x86_64)  platform=darwin; digest=476f9dcf7bee6a070e39a6b15cab7ada48b0086bd91d6e61aa1a454d3da409ce ;;
  Linux-x86_64)   platform=linux; digest=2b7ab1ed8b92d2e6abfaf41344823b510064dbc9c0260cac73eb496ab2dea6eb ;;
  Linux-aarch64)  platform=linux_aarch64; digest=35471998152191ef809418ce5bf61f8fc5f209e5e3be05b48bdc4949fdb3e726 ;;
  *) echo "Use elan on this platform. See README.md." >&2; exit 1 ;;
esac
name="lean-$version-$platform"
archive="$name.tar.zst"
url="https://github.com/leanprover/lean4/releases/download/v$version/$archive"
if [[ -x .cache/lean/bin/lake ]]; then
  .cache/lean/bin/lean --version
  exit 0
fi
mkdir -p .cache
staging="$(mktemp -d .cache/lean-stage.XXXXXXXX)"
trap 'rm -rf "$staging"' EXIT
if [[ $# -gt 1 ]]; then
  echo "Usage: scripts/bootstrap-lean.sh [path-to-$archive]" >&2
  exit 2
fi
if [[ $# == 1 ]]; then
  input="$1"
elif [[ -f "$archive" ]]; then
  input="$archive"
elif [[ -f "$HOME/Downloads/$archive" ]]; then
  input="$HOME/Downloads/$archive"
else
  input="$staging/$archive"
  curl --proto '=https' --proto-redir '=https' --fail --location --show-error \
       --connect-timeout 15 --retry 2 -o "$input" "$url"
fi
if command -v shasum >/dev/null; then
  actual="$(shasum -a 256 "$input" | cut -d ' ' -f 1)"
else
  actual="$(sha256sum "$input" | cut -d ' ' -f 1)"
fi
if [[ "$actual" != "$digest" ]]; then
  echo "SHA-256 did not match the official release. Refusing to extract." >&2
  exit 1
fi
if command -v zstd >/dev/null; then
  zstd --quiet --decompress --stdout "$input" | tar -xf - -C "$staging"
else
  tar -xf "$input" -C "$staging"
fi
test -x "$staging/$name/bin/lake"
test ! -e .cache/lean
mv "$staging/$name" .cache/lean
.cache/lean/bin/lean --version
