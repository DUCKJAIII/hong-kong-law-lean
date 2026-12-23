#!/usr/bin/env python3
"""Recompute the dated research outputs against the downloaded archives. No network access."""
from __future__ import annotations

import argparse
import os
from pathlib import Path
import subprocess
import sys
import tempfile

if __package__:
    from . import current, release
else:
    import current
    import release

ROOT = current.ROOT


def run(name, *args, output=None):
    print(f"Checking {name}", flush=True)
    cmd = [sys.executable, str(ROOT / "scripts" / name), *map(str, args)]
    if output is None:
        subprocess.run(cmd, check=True, cwd=ROOT)
    else:
        with output.open("wb") as stream:
            subprocess.run(cmd, check=True, cwd=ROOT, stdout=stream)


def equal(path, saved):
    if path.read_bytes() != (ROOT / saved).read_bytes():
        raise ValueError(f"Different output for {saved}")


def replay(directory):
    d = directory.resolve()
    folder = d / "complete"
    meta = release.read(release.SOURCES)
    release.require(current.file_hash(folder / "audit.json") == meta["audit_sha256"],
                    "Different XML audit. Do not transfer the dated decisions to another release.")
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        run("findings.py", d, "--refresh", "--legacy-act-veto", output=work / "scan.json")
        equal(d / "analysis/findings.json", "results/findings.json")
        equal(d / "analysis/findings.tsv", "results/findings.tsv")
        run("addresses.py", "--from", d, "--check")
        run("paired.py", d, output=work / "pairs.tsv")
        equal(work / "pairs.tsv", "results/paired-review.tsv")
        run("link_fixes.py", "--from-release", d, "--check")
        run("corrections.py", "--current", d / "raw", output=work / "corrections.json")
        # The insertion order of JSON fields is not evidence.
        release.require(release.read(work / "corrections.json") == release.read(ROOT / "results/current-corrections.json"),
                        "Different historical correction results")
        run("definition_scan.py", d / "raw", "-o", work / "definitions.json",
            "--pairs", work / "definitions.tsv", "--lean", work / "definitions.lean")
        equal(work / "definitions.json", "results/definition-scan.json")
        equal(work / "definitions.tsv", "results/definition-pairs.tsv")
        equal(work / "definitions.lean", "HKLaw/DefinitionChecks.lean")
        run("role_scan.py", d, "--counts", work / "counts.tsv", "--evidence", work / "roles.tsv",
            "--lean", work / "roles.lean", "-o", work / "roles.json")
        equal(work / "roles.json", "results/role-scan.json")
        equal(work / "roles.tsv", "results/role-evidence.tsv")
        equal(work / "counts.tsv", "data/role_counts.tsv")
        equal(work / "roles.lean", "HKLaw/RoleData.lean")
        run("fines.py", "--from-release", d, "--check")
        run("provisions.py", "--from", d, "--check")
        run("norms.py", "--from", d, "--check")
        run("norm_evidence.py", "--check")
        run("norm_controls.py", "--from", d, "--check")
        run("rulebook.py", "--from", d, "--check")
        run("exchange.py", "--from", d, "--check")
        run("corporate.py", "--from", d, "--check")
        run("appointments.py", "--from", d, "--check")
        run("societies.py", "--from", d, "--check")
        run("renumbering.py", "--from", d, "--check")
        run("coverage_index.py", "--check")
        run("contributor_sources.py", "--from", d, "--check")
        run("volunteer_library.py", "--from", d, "--check")
        run("authority.py", "--from", d, "--check")
        run("clause_lists.py", "--from", d, "--check")
        run("citation_scope.py", "--from", d, "--check")
        run("qualifications.py", "--from", d, "--check")
        run("local_scope.py", "--from", d, "--check")
        run("appointed_days.py", "--from", d, "--check")
        run("date_pairs.py", "--from", d, "--check")
        run("definition_scope.py", "--from", d, "--check")
        run("temporal_periods.py", "--from", d, "--check")
        for test in ("test_alignment.py", "test_review_pack.py"):
            subprocess.run([sys.executable, "-m", "unittest", "discover", "-s", "tests", "-p", test],
                           check=True, cwd=ROOT, env={**os.environ, "HKLAW_ALIGNMENT_DIR": str(d)})
        run("release.py", "--from", d, "--check")
    print(f"All replayed outputs match the recorded release {release.RELEASE}.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path, help="recorded release folder containing raw and complete")
    try:
        replay(parser.parse_args().directory)
    except (ValueError, OSError, subprocess.CalledProcessError) as exc:
        sys.exit(f"Replay incomplete. {exc}")
