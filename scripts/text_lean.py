"""Lossless, local-only HKLM XML embedding for HKLaw.SourceText.

The caller chooses the destination. No XML field or archive member name is
consulted for a path, a namespace, a command, or a declaration name.
"""

from __future__ import annotations

import hashlib
from itertools import islice
import os
from pathlib import Path
import re
from typing import Iterator, TextIO

if __package__:
    from .hkel import MAX_XML
else:
    from hkel import MAX_XML

CHUNK_BYTES = 4096
BLOCK_CHUNKS = 20
PAGE_BLOCKS = 20
_LANGUAGES = {"en": "english", "zh-Hant": "traditionalChinese"}
# Instruments can carry suffixes too, including A118A and A305C.
_CHAPTER = re.compile(r"A?[0-9]+[A-Z]{0,2}")
_DIGEST = re.compile(r"[0-9a-f]{64}")

# Lean accepts four-digit Unicode escapes, not the complete JSON set of
# short control escapes. Keep the usual CR, LF and tab spellings readable.
_SPECIAL = re.compile(r"[\x00-\x1f\x7f-\x9f\u061c\u200b-\u200f\u2028-\u202e\u2060-\u206f\ufeff]")
_SHORT = {"\n": r"\n", "\r": r"\r", "\t": r"\t"}


def _lean_string(text: str) -> str:
    """One ordinary Lean string literal, also readable by a JSON decoder."""
    text = text.replace("\\", "\\\\").replace('"', '\\"')

    def escape(match: re.Match) -> str:
        ch = match[0]
        return _SHORT[ch] if ch in _SHORT else f"\\u{ord(ch):04x}"

    return '"' + _SPECIAL.sub(escape, text) + '"'


def _validate_xml(raw: bytes) -> None:
    """Check well-formed UTF-8 XML without retaining another document tree."""
    from xml.parsers import expat

    def reject_doctype(*args):
        raise ValueError("A DTD is not accepted in HKLM input")

    def declaration(version, encoding, standalone):
        if encoding and encoding.lower() not in {"utf-8", "utf8"}:
            raise ValueError("The XML declaration must specify UTF-8")

    if not raw or b"\0" in raw:
        raise ValueError("Empty input or NUL in XML")
    parser = expat.ParserCreate(encoding="UTF-8", namespace_separator="}")
    parser.StartDoctypeDeclHandler = reject_doctype
    parser.XmlDeclHandler = declaration
    try:
        for offset in range(0, len(raw), 65536):
            parser.Parse(raw[offset:offset + 65536], False)
        parser.Parse(b"", True)
    except expat.ExpatError as exc:
        raise ValueError(f"Invalid UTF-8 XML: {exc}") from exc


def _chunks(raw: bytes) -> Iterator[str]:
    """Take the original bytes, including any BOM, up to a UTF-8 boundary."""
    start = 0
    while start < len(raw):
        end = min(start + CHUNK_BYTES, len(raw))
        while end < len(raw) and end > start and raw[end] & 0xC0 == 0x80:
            end -= 1
        if end == start:
            raise ValueError("Invalid UTF-8 boundary")
        yield raw[start:end].decode("utf-8")
        start = end


def _emit(stream: TextIO, raw: bytes, chapter: str, language: str, digest: str) -> dict:
    lang = _LANGUAGES[language]
    kind = "instrument" if chapter.startswith("A") else "cap"
    namespace = f"HKLaw.SourceText.Embedded.C{chapter}_{lang}_{digest}"
    stream.write(
        "-- Local research copy. Department of Justice, Hong Kong e-Legislation via DATA.GOV.HK.\n"
        "-- The HKSAR Government and relevant organisations retain rights in the source data.\n"
        "import HKLaw.SourceText\n\n"
        f"namespace {namespace}\n\n"
    )
    values = _chunks(raw)
    blocks = chunks = characters = 0
    while pieces := list(islice(values, BLOCK_CHUNKS)):
        blocks += 1
        chunks += len(pieces)
        characters += sum(map(len, pieces))
        tag = f"{blocks:06d}"
        stream.write(f"def chunks_{tag} : List String :=\n  [\n    ")
        stream.write(",\n    ".join(map(_lean_string, pieces)))
        stream.write(
            "\n  ]\n\n"
            f"def block_{tag} : Block :=\n"
            f"  ⟨chunks_{tag}, {len(pieces)}, by decide +kernel⟩\n\n"
        )

    # Page definitions bound the depth of list notation, even at MAX_XML.
    pages = []
    for first in range(1, blocks + 1, PAGE_BLOCKS):
        page = f"page_{len(pages) + 1:06d}"
        pages.append(page)
        indices = range(first, min(first + PAGE_BLOCKS, blocks + 1))
        names = ", ".join(f"block_{n:06d}" for n in indices)
        stream.write(f"def {page} : List Block :=\n  [{names}]\n\n")

    stream.write(
        "def document : Document where\n"
        f'  chapter := .{kind} "{chapter}"\n'
        f"  language := .{lang}\n"
        f'  fingerprint := ⟨"{digest}"⟩\n'
        f"  bytes := {len(raw)}\n"
        f"  characters := {characters}\n"
        f"  blocks := List.flatten [{', '.join(pages)}]\n\n"
        f"end {namespace}\n"
    )
    return {
        "chapter": chapter, "language": language, "sha256": digest, "namespace": namespace,
        "bytes": len(raw), "characters": characters, "chunks": chunks, "blocks": blocks,
    }


def write_document(output: Path, raw: bytes, chapter: str, language: str, digest: str) -> dict:
    """Create a new standalone .lean file with exact XML bytes recoverable as UTF-8.

    The caller verifies the catalogue and archive. This layer rechecks the
    document digest, syntax and metadata format. It never overwrites a file.
    """
    output = Path(output)
    if output.suffix != ".lean":
        raise ValueError("Expected a .lean output path")
    if not isinstance(chapter, str) or not _CHAPTER.fullmatch(chapter):
        raise ValueError("Invalid HKLM chapter code")
    if not isinstance(language, str) or language not in _LANGUAGES:
        raise ValueError("Expected en or zh-Hant")
    if not isinstance(raw, bytes) or len(raw) > MAX_XML:
        raise ValueError("Expected a single XML member within the HKLM size limit")
    if (not isinstance(digest, str) or not _DIGEST.fullmatch(digest)
            or hashlib.sha256(raw).hexdigest() != digest):
        raise ValueError("Expected the lowercase SHA-256 digest of the exact XML bytes")
    _validate_xml(raw)
    output.parent.mkdir(parents=True, exist_ok=True)
    stream = open(output, "x", encoding="utf-8", newline="\n",
                  opener=lambda name, flags: os.open(name, flags, 0o600))
    try:
        with stream:
            return _emit(stream, raw, chapter, language, digest)
    except BaseException:
        output.unlink(missing_ok=True)
        raise
