#!/usr/bin/env python3
"""Offline, pattern-based checks of proposed repository content and exported files.

Do not print matched values. Source documents may name offices and real people.
This supplements manual review of names, case details, local paths and metadata.
"""
from __future__ import annotations

import argparse
import base64
import gzip
import hashlib
from pathlib import Path
import re
import subprocess
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]
BLOCK = re.compile(rb'<script type="application/octet-stream" id="([A-Za-z0-9-]+)">([^<]+)</script>')
FORBIDDEN = {".git", ".env", ".ssh", ".gitconfig", ".aws", "__macosx", ".ds_store",
             ".lake", ".cache", ".codex", "__pycache__", ".venv"}
PATH = re.compile(rb'(?:/(?:users|home)/[^/\s"<>]+/|[a-z]:[\\/]+users[\\/]+[^\\/\s"<>]+[\\/]|'
                  rb'/private/var/folders/[\w-]+/|file:[/]{2,3}[a-z0-9_.-])')
EMAIL = re.compile(rb'[a-z0-9_+.%:-]{1,64}@[a-z0-9-]+(?:\.[a-z0-9-]+)+\b')
LOCAL = re.compile(rb'https?://(?:localhost|127\.0\.0\.1|192\.168\.\d+\.\d+|10\.\d+\.\d+\.\d+)(?:[/:]|$)')
TOKEN = re.compile(rb'(?:gh[pousr]_|github_pat_|sk-(?:proj-)?|xox[bpar]-)[a-z0-9_-]{20,}|'
                   rb'akia[a-z0-9]{16}|-----begin (?:[a-z0-9]+ )*private key-----|'
                   rb'(?:password|token|api[_-]?key|secret)\s*[=:]\s*["\x27][a-z0-9_-]{14,}')
PROBES = (
    ("absolute path", (b"/users/", b"/home/", b"\\users\\", b"/private/var/folders/", b"file:/"), PATH),
    ("contact address", (b"@",), EMAIL),
    ("local service address", (b"localhost", b"127.", b"192.168.", b"://10."), LOCAL),
    ("possible credential", (b"ghp_", b"gho_", b"ghu_", b"ghs_", b"ghr_", b"github_pat_", b"sk-",
                            b"xox", b"akia", b"private key", b"password", b"token", b"secret", b"api"), TOKEN),
)


def check_text(raw, label="file", owner=b""):
    data = raw.lower()
    for reason, hints, pattern in PROBES:
        if any(hint in data for hint in hints) and pattern.search(data):
            raise ValueError(f"{label} contains a {reason}. Inspect locally.")
    if owner and b"github.com/" + owner.lower() + b"/" in data:
        raise ValueError(f"{label} includes the repository owner's account link")


def check_name(name):
    parts = name.lower().split("/")
    if (not name.isascii() or any(p in FORBIDDEN or p in {"", ".", ".."} or p.startswith("._")
                                  or p.startswith(".env.") for p in parts)
            or "\\" in name or ":" in name or name.lower().endswith((".key", ".pem", ".p12", ".pyc"))):
        raise ValueError("Unexpected hidden, private or non-portable member name")
    if name.lower().startswith(("contribute/work/", "contribute/outbox/")):
        raise ValueError("Private drafts and handoffs do not belong in the kit")


def scan(raw, name, owner=b""):
    """Read the actual decompressed blocks rather than scanning arbitrary binary bytes."""
    check_name(name)
    if name.endswith(".gz"):
        if len(raw) < 10 or raw[3] & 0x1C:
            raise ValueError("Unexpected gzip filename, extra field or comment")
        check_text(gzip.decompress(raw), name, owner)
        return 0
    if not name.endswith(".html") or name == "contribute/web/board.html":
        check_text(raw, name, owner)
        return 0
    end = 0
    seen = set()
    for m in BLOCK.finditer(raw):
        check_text(raw[end:m.start()], name, owner)
        key = m[1].decode()
        if key in seen:
            raise ValueError("Duplicate source block")
        seen.add(key)
        scan(base64.b64decode(m[2], validate=True), key + ".gz", owner)
        end = m.end()
    check_text(raw[end:], name, owner)
    if raw.count(b'<script type="application/octet-stream"') != len(seen):
        raise ValueError("Unrecognised embedded data block")
    return sum(s.startswith("book-") for s in seen)


def project():
    """Inspect the prospective tracked source tree. Ignore the private build directories."""
    paths = subprocess.check_output(
        ["git", "ls-files", "--cached", "--others", "--exclude-standard", "-z"], cwd=ROOT)
    remote = subprocess.run(["git", "remote", "get-url", "origin"], cwd=ROOT,
                            stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
    owner = re.search(rb'github\.com[:/]([^/]+)/', remote.stdout)
    count = 0
    for name in paths.decode().split("\0"):
        if not name:
            continue
        path = ROOT / name
        check_name(name)
        if path.is_symlink() or not path.is_file() or not path.resolve().is_relative_to(ROOT):
            raise ValueError("Unexpected project file type")
        scan(path.read_bytes(), name, owner[1] if owner else b"")
        count += 1
    print(f"Checked {count:,} proposed project files, including decompressed evidence.")


def archive(path, expected, board):
    """Accept only the exact allowlist, without hidden entries or ZIP metadata."""
    with zipfile.ZipFile(path) as z:
        if z.comment or len(z.namelist()) != len(expected) or set(z.namelist()) != expected:
            raise ValueError("Unexpected kit member, duplicate, missing file or archive comment")
        for info in z.infolist():
            name = info.filename.removeprefix("HKLaw/")
            check_name(name)
            if (info.extra or info.comment or info.is_dir() or info.external_attr >> 16 != 0o100644
                    or info.date_time != (2026, 12, 7, 0, 0, 0)):
                raise ValueError("Unexpected ZIP metadata or permissions")
            src = board if name == "START.html" else ROOT / name
            if (src.is_symlink() or not src.resolve().is_relative_to(ROOT) or
                    info.file_size != src.stat().st_size or z.read(info) != src.read_bytes()):
                raise ValueError("Archive differs from checked file")
            if name != "START.html":
                scan(src.read_bytes(), name)


def sums(folder, names):
    return "".join(hashlib.sha256((folder / name).read_bytes()).hexdigest() + "  " + name + "\n"
                   for name in sorted(names)).encode()


def share(folder):
    if __package__:
        from . import community
    else:
        import community
    expected = {"HKLaw/" + name for name in community.kit_files()} | {"HKLaw/START.html"}
    files = {"HKLaw-Quickstart.html", "HKLaw-Quickstart.zip", "HKLaw-Join.html",
             "HKLaw-Contribute.zip", "Agent-Prompt.txt", "First-Task-EN.txt",
             "First-Task-ZH-Hant.txt", "README.txt"}
    if folder.is_symlink() or {p.name for p in folder.iterdir()} != files | {"SHA256SUMS.txt"}:
        raise ValueError("Unexpected or missing member of the sharing folder. Inspect its contents.")
    if any(p.is_symlink() or not p.is_file() for p in folder.iterdir()):
        raise ValueError("Expected only ordinary files in the sharing folder")
    if (folder / "SHA256SUMS.txt").read_bytes() != sums(folder, files):
        raise ValueError("Sharing manifest mismatch")
    for name in sorted(files):
        if name.endswith(".zip"):
            continue
        body = (folder / name).read_bytes()
        count = scan(body, name)
        if b"github.com/" in body.lower():
            raise ValueError("Unexpected account link in shared material")
        if name.endswith(".html"):
            full = name == "HKLaw-Join.html"
            if count != (3174 if full else len(community.SAMPLES)):
                raise ValueError("Unexpected number of reading copies")
            archive(folder / ("HKLaw-Contribute.zip" if full else "HKLaw-Quickstart.zip"),
                    expected, folder / name)
            print(f"{name} and matching ZIP · {count:,} reading copies · membership, metadata and text checked")
    print("Share checks passed. Privacy patterns cannot replace a human review.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--project", action="store_true")
    parser.add_argument("--share", action="store_true")
    args = parser.parse_args()
    if not args.project and not args.share:
        parser.error("Choose --project, --share or both.")
    try:
        if args.project:
            project()
        if args.share:
            share(ROOT / "Share")
    except (OSError, ValueError, IndexError, EOFError, zipfile.BadZipFile, subprocess.CalledProcessError) as exc:
        sys.exit("Privacy review needed. " + (str(exc) if isinstance(exc, ValueError) else type(exc).__name__))
