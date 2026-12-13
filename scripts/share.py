#!/usr/bin/env python3
"""Prepare or verify the local Share directory. Never contact a remote service."""
from __future__ import annotations

import argparse
import hashlib
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

if __package__:
    from . import community, privacy_checks
else:
    import community, privacy_checks

ROOT = community.ROOT
SHARE = ROOT / "Share"
SUMS = "SHA256SUMS.txt"
require = community.require


def file_hash(path):
    with path.open("rb") as stream:
        h = hashlib.sha256()
        for part in iter(lambda: stream.read(1 << 20), b""):
            h.update(part)
        return h.hexdigest()


def prepare(folder):
    """Rebuild public handouts from the tested kits and trusted source files."""
    source = {
        "HKLaw-Join.html": community.CACHE / "HKLaw-Join.html",
        "HKLaw-Contribute.zip": community.CACHE / "HKLaw-Contribute.zip",
        "HKLaw-Quickstart.html": community.HTML,
        "HKLaw-Quickstart.zip": community.CACHE / "HKLaw-Quickstart.zip",
        "Agent-Prompt.txt": ROOT / "join.txt",
        "README.txt": community.DIR / "share-readme.txt",
    }
    for name, path in source.items():
        require(path.is_file() and not path.is_symlink(), "Build and test the full kit first")
        shutil.copyfile(path, folder / name)
    for lang, suffix in [("tc", "ZH-Hant"), ("en", "EN")]:
        text = subprocess.check_output(["node", "scripts/starter_prompt.cjs", "replace", lang], cwd=ROOT)
        (folder / f"First-Task-{suffix}.txt").write_bytes(text)
    manifest = privacy_checks.sums(folder, [p.name for p in folder.iterdir()])
    (folder / SUMS).write_bytes(manifest)
    privacy_checks.share(folder)


def sync(folder, dest, write):
    """Preserve changed files and unknown material. Write the manifest last."""
    wanted = {p.name for p in folder.iterdir()}
    require(SUMS in wanted and not folder.is_symlink() and
            all(p.is_file() and not p.is_symlink() for p in folder.iterdir()), "Invalid staged files")
    manifest = (folder / SUMS).read_bytes()
    require(manifest == privacy_checks.sums(folder, wanted - {SUMS}), "Invalid staged manifest")
    require(not dest.is_symlink(), "Expected an ordinary sharing directory")
    if dest.exists() and any(dest.iterdir()):
        require({p.name for p in dest.iterdir()} == wanted, "Unexpected files. Check Share before updating.")
        require(all(p.is_file() and not p.is_symlink() for p in dest.iterdir()), "Unexpected file type in Share")
        require((dest / SUMS).read_bytes() == privacy_checks.sums(dest, wanted - {SUMS}),
                "A shared file was edited. Preserve the edit before regenerating.")
    if write:
        dest.mkdir(exist_ok=True)
        for name in sorted(wanted, key=lambda s: (s == SUMS, s)):
            if not (dest / name).exists() or file_hash(folder / name) != file_hash(dest / name):
                (folder / name).replace(dest / name)
    require(dest.is_dir() and {p.name for p in dest.iterdir()} == wanted, "Share is missing. Use --write.")
    require((dest / SUMS).read_bytes() == manifest, "Share differs from the tested build")
    require(manifest == privacy_checks.sums(dest, wanted - {SUMS}),
            "Final checksums differ from the manifest")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--write", action="store_true")
    mode.add_argument("--check", action="store_true")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(dir=community.CACHE) as tmp:
        stage = Path(tmp)
        prepare(stage)
        sync(stage, SHARE, args.write)
    print("Local Share folder matches the audited handouts. Nothing was published.")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, subprocess.CalledProcessError) as exc:
        sys.exit(f"Share check failed. {exc}")
