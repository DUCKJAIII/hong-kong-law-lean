#!/usr/bin/env python3
"""Fetch a bilingual HKeL snapshot and audit its HKLM links offline. See docs/HKEL.md."""

from __future__ import annotations

import argparse
import hashlib
import http.client
import json
import os
import re
import stat
import sys
import tempfile
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET
import zipfile
import zlib
from collections import Counter
from datetime import datetime
from pathlib import Path

BASE = "https://resource.data.one.gov.hk/doj/data/"
LANGUAGES = ("en", "zh-Hant")
GROUPS = {
    "1-300": "leg_cap_1_cap_300",
    "301-600": "leg_cap_301_cap_600",
    "601-end": "leg_cap_601_cap_end",
    "instruments": "instruments",
}
CREDIT = (
    "Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK. "
    "The Government of the Hong Kong Special Administrative Region and relevant "
    "organisations retain intellectual property rights in the data."
)
MIB = 1 << 20
MAX_LIST, MAX_ZIP, MAX_XML = 32 * MIB, 1024 * MIB, 96 * MIB
MAX_MEMBERS, MAX_INFLATED = 100_000, 4096 * MIB
XML = "{http://www.w3.org/XML/1998/namespace}"
XLINK = "{http://www.w3.org/1999/xlink}"


def listing_name(lang: str) -> str:
    return f"hkel_list_c_all_{lang}.xml"


def archive_names(lang: str, group: str) -> set[str]:
    groups = GROUPS if group == "all" else [group]
    return {f"hkel_c_{GROUPS[g]}_{lang}.zip" for g in groups}


def parse_xml(raw: bytes, name: str) -> ET.Element:
    # HKLM and the lists use UTF-8. Refuse DTDs before any entity expansion.
    if b"\0" in raw or b"<!DOCTYPE" in raw or b"<!ENTITY" in raw:
        raise ValueError(f"{name}: forbidden XML declaration or NUL byte")
    try:
        return ET.fromstring(raw.decode("utf-8-sig"))
    except (ET.ParseError, UnicodeError) as exc:
        raise ValueError(f"{name}: invalid UTF-8 XML: {exc}") from exc


def local(tag: str) -> str:
    return tag.rsplit("}", 1)[-1]


def scalar_fields(node: ET.Element, keys: set[str], name: str) -> dict[str, str]:
    """Refuse ambiguous fields instead of taking the last of two differing values."""
    fields = {}
    for child in node:
        key = local(child.tag)
        if key in keys:
            if key in fields:
                raise ValueError(f"{name}: duplicate {key}")
            fields[key] = (child.text or "").strip()
    return fields


def json_listing_name(lang: str) -> str:
    return f"hkel_list_c_all_{lang}.json"


def _field(row: dict, *keys: str) -> str | None:
    """Normalise JSON scalar types to XML text, accepting observed spelling variants."""
    present = [key for key in keys if key in row]
    if len(present) > 1:
        raise ValueError(f"Ambiguous listing fields {present}")
    if not present or row[present[0]] is None:
        return None
    value = row[present[0]]
    if isinstance(value, bool):
        return str(value).lower()
    if isinstance(value, (str, int)):
        return str(value).strip()
    raise ValueError(f"Expected a scalar for {present[0]}")


def _catalogue(raw: bytes, lang: str, name: str, header: dict, resources, records) -> tuple[dict, dict]:
    """Apply the same source, digest, chapter and version checks to XML and JSON."""
    if (lang not in LANGUAGES or header.get("lang", header.get(XML + "lang")) != lang
            or header.get("pointOfTime") != "c" or header.get("legislationType", "ALL") != "ALL"):
        raise ValueError(f"{name}: expected a current {lang} Listing")
    archives, file_size = {}, {}
    allowed = {BASE + f: f for f in archive_names(lang, "all")}
    for item in resources:
        url, digest = _field(item, "url"), (_field(item, "sha256") or "").lower()
        if url not in allowed or allowed[url] in archives:
            raise ValueError(f"{name}: unexpected or repeated archive URL {url!r}")
        if not re.fullmatch(r"[0-9a-f]{64}", digest):
            raise ValueError(f"{name}: missing or invalid SHA-256 for {url}")
        archives[allowed[url]] = digest
        size = _field(item, "fileSize")
        if size is not None:
            if not re.fullmatch(r"[0-9]{1,18}", size):
                raise ValueError(f"{name}: invalid archive size for {url}")
            file_size[allowed[url]] = int(size)

    chapters = {}
    title_key = {"en": "ChapterTitleEnglish", "zh-Hant": "ChapterTitleTraditionalChinese"}[lang]
    for fields, data, date, value in records:
        number = _field(fields, "CapNo")
        kind = _field(fields, "LegislationType")
        if not number or number in chapters:
            raise ValueError(f"{name}: expected a unique chapter for {number!r}")
        if kind not in {"O", "S", "I"}:
            raise ValueError(f"{name}: unknown legislation type for {number}")
        url, filename = _field(data, "DataResourceURL", "DataResourceUrl"), _field(data, "FileName")
        if url not in allowed or allowed[url] not in archives or not filename:
            raise ValueError(f"{name}: missing version or invalid resource for {number}")
        location = data.get("FileLocation")
        chapters[number] = {
            "type": kind, "title": _field(fields, title_key, "ChapterTitle"),
            "principal": _field(fields, "PrincipalOrdinance"),
            "current": _field(date, "isCurrentVersion"), "version": value or "",
            "status": _field(date, "statusCategory"), "status_code": _field(date, "statusCode"),
            "pencil_marked": _field(date, "isPencilMarked"),
            "url": _field(data, "Web"), "archive": allowed[url], "filename": filename,
            "location": (_field(location, "value") if isinstance(location, dict)
                         else _field(data, "FileLocation")),
        }
    if not chapters or not archives:
        raise ValueError(f"{name}: empty catalogue")
    meta = {"url": BASE + name, "sha256": hashlib.sha256(raw).hexdigest(),
            "generated_at": _field(header, "UpdatedDateTime", "UpdateDateTime"),
            "archives": archives}
    if file_size:
        meta["file_size"] = file_size
    return meta, chapters


def parse_listing(raw: bytes, lang: str) -> tuple[dict, dict]:
    """Return immutable source identifiers plus the full XML list of chapter metadata."""
    name = listing_name(lang)
    root = parse_xml(raw, name)
    if local(root.tag) != "Listing":
        raise ValueError(f"{name}: expected a current {lang} Listing")

    def records():
        for chapter in root.findall(".//{*}Chapter"):
            fields = scalar_fields(chapter, {"CapNo", "LegislationType", "ChapterTitle",
                                             "ChapterTitleEnglish", "ChapterTitleTraditionalChinese",
                                             "PrincipalOrdinance"}, name)
            versions = chapter.findall("{*}Version")
            if len(versions) != 1:
                raise ValueError(f"{name}: expected one version for {fields.get('CapNo')!r}")
            version = versions[0]
            date = version.find("{*}VersionDate")
            data = scalar_fields(version, {"VersionDate", "DataResourceURL", "DataResourceUrl",
                                           "FileName", "FileLocation", "Web"}, name)
            if date is None:
                raise ValueError(f"{name}: missing VersionDate")
            yield fields, data, date.attrib, data["VersionDate"]

    resources = (item.attrib for item in root.findall(".//{*}DataResource"))
    return _catalogue(raw, lang, name, root.attrib, resources, records())


def _unique_object(pairs: list[tuple]) -> dict:
    obj = {}
    for key, value in pairs:
        if key in obj:
            raise ValueError(f"Duplicate JSON field {key!r}")
        obj[key] = value
    return obj


def parse_json_listing(raw: bytes, lang: str) -> tuple[dict, dict]:
    """Read the HKeL current JSON catalogue, retaining instruments and repealed entries."""
    name = json_listing_name(lang)
    if len(raw) > MAX_LIST:
        raise ValueError("Listing exceeds size limit")
    try:
        root = json.loads(raw.decode("utf-8-sig"), object_pairs_hook=_unique_object)
    except (UnicodeError, json.JSONDecodeError, RecursionError) as exc:
        raise ValueError(f"{name}: invalid UTF-8 JSON: {exc}") from exc
    if not isinstance(root, dict):
        raise ValueError(f"{name}: expected a JSON catalogue")

    def objects(container: dict, key: str):
        values = container.get(key)
        if not isinstance(values, list) or not all(isinstance(item, dict) for item in values):
            raise ValueError(f"{name}: expected a list of {key} objects")
        return values

    def resources():
        for item in objects(root, "DataSet"):
            if not isinstance(item.get("DataResource"), dict):
                raise ValueError(f"{name}: missing DataResource")
            yield item["DataResource"]

    def records():
        for chapter in objects(root, "Chapter"):
            versions = objects(chapter, "Version")
            if len(versions) != 1:
                raise ValueError(f"{name}: expected one version for {chapter.get('CapNo')!r}")
            version = versions[0]
            date = version.get("VersionDate")
            if not isinstance(date, dict):
                raise ValueError(f"{name}: missing VersionDate")
            yield chapter, version, date, _field(date, "value")

    return _catalogue(raw, lang, name, root, resources(), records())


def read_catalogue(directory: Path, lang: str, group: str) -> tuple[dict, dict]:
    path = directory / listing_name(lang)
    parse = parse_listing
    # A malformed XML listing must surface as an error even when JSON is also available.
    if not path.exists() and not path.is_symlink():
        path = directory / json_listing_name(lang)
        parse = parse_json_listing
    with path.open("rb") as source:
        raw = source.read(MAX_LIST + 1)
    if len(raw) > MAX_LIST:
        raise ValueError("Listing exceeds size limit")
    meta, chapters = parse(raw, lang)
    selected = archive_names(lang, group)
    missing = selected - meta["archives"].keys()
    if missing:
        raise ValueError(f"Missing listings for {sorted(missing)}")
    meta["archives"] = {f: meta["archives"][f] for f in sorted(selected)}
    if "file_size" in meta:
        sizes = meta["file_size"]
        meta["file_size"] = {f: sizes[f] for f in sorted(selected) if f in sizes}
    return meta, chapters


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args, **kwargs):
        return None


def digest_stream(source, limit: int, output=None) -> str:
    digest = hashlib.sha256()
    while block := source.read(1024 * 1024):
        limit -= len(block)
        if limit < 0:
            raise ValueError("Input exceeds size limit")
        digest.update(block)
        if output is not None:
            output.write(block)
    return digest.hexdigest()


def download(destination: Path, limit: int, sha256: str | None = None):
    # The URL derives only from locally fixed filenames. Never follow XML-supplied URLs.
    opener = urllib.request.build_opener(NoRedirect)
    with opener.open(BASE + destination.name, timeout=120) as response, destination.open("xb") as output:
        actual = digest_stream(response, limit, output)
    if sha256 and actual != sha256:
        raise ValueError(f"{destination.name}: SHA-256 mismatch, fetch a consistent snapshot")


def fetch(directory: Path, group: str):
    if directory.exists():
        raise ValueError(f"{directory} exists, choose a fresh snapshot directory")
    directory.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=directory.parent) as temporary:
        stage = Path(temporary)
        for lang in LANGUAGES:
            download(stage / listing_name(lang), MAX_LIST)
        for lang in LANGUAGES:
            metadata, _ = read_catalogue(stage, lang, group)
            for name, digest in metadata["archives"].items():
                download(stage / name, MAX_ZIP, digest)
        stage.rename(directory)


def _stage_zip(source: Path, destination: Path, expected: str, *, link: bool) -> bool:
    """Reuse regular files only, checking the bytes staged for this specific snapshot."""
    try:
        entry = source.lstat()
    except FileNotFoundError:
        return False
    if not stat.S_ISREG(entry.st_mode):
        raise ValueError(f"Expected a regular ZIP file at {source}")
    if entry.st_size > MAX_ZIP:
        return False
    # Cache and stage normally share a filesystem. Copy previous snapshots so that
    # accidental later edits cannot alter an earlier release via a shared inode.
    if link:
        try:
            destination.hardlink_to(source)
        except OSError:
            link = False
    if link:
        with destination.open("rb") as stream:
            actual = digest_stream(stream, MAX_ZIP)
    else:
        with source.open("rb") as stream, destination.open("xb") as output:
            actual = digest_stream(stream, MAX_ZIP, output)
    if actual == expected:
        return True
    destination.unlink()  # Only the private staging file.
    return False


def _cache_zip(verified: Path, cached: Path, digest: str) -> None:
    """Atomically replace one reserved cache name only after a successful transfer."""
    with tempfile.TemporaryDirectory(dir=cached.parent) as temporary:
        item = Path(temporary) / verified.name
        try:
            item.hardlink_to(verified)
        except OSError:
            if not _stage_zip(verified, item, digest, link=False):
                raise ValueError(f"{verified.name}: SHA-256 mismatch copying to cache")
        item.replace(cached)


def fetch_resumable(directory: Path, group: str = "all", *, reuse_from: Path | None = None):
    """Refresh both listings, reuse complete matching ZIPs, and publish a new raw snapshot.

    A failed attempt leaves completed ZIPs in <directory>.part. An incomplete ZIP
    starts from zero next time. A previous successful raw snapshot is read-only.
    """
    if group != "all" and group not in GROUPS:
        raise ValueError(f"Unknown archive group {group!r}")
    if directory.exists() or directory.is_symlink():
        raise ValueError(f"{directory} exists, choose a fresh snapshot directory")
    cache = directory.with_name(directory.name + ".part")
    if cache.is_symlink() or (cache.exists() and not cache.is_dir()):
        raise ValueError(f"Expected a real cache directory at {cache}")
    if reuse_from is not None:
        if reuse_from.resolve() == cache.resolve():
            raise ValueError("A previous snapshot must be separate from the download cache")
        if reuse_from.exists() and not reuse_from.is_dir():
            raise ValueError(f"Expected a previous snapshot directory at {reuse_from}")
    cache.mkdir(mode=0o700, parents=True, exist_ok=True)
    saved = {}
    with tempfile.TemporaryDirectory(dir=directory.parent) as temporary:
        stage = Path(temporary)
        for lang in LANGUAGES:
            name = listing_name(lang)
            print(f"Refreshing {name}", file=sys.stderr, flush=True)
            download(stage / name, MAX_LIST)
        archives = {}
        for lang in LANGUAGES:
            metadata, _ = read_catalogue(stage, lang, group)
            archives.update(metadata["archives"])

        for i, (name, digest) in enumerate(archives.items(), 1):
            target, cached = stage / name, cache / name
            label = f"[{i}/{len(archives)}] {name}"
            print(f"{label} checking cache", file=sys.stderr, flush=True)
            if _stage_zip(cached, target, digest, link=True):
                origin = "reused cache"
            else:
                if reuse_from is not None and _stage_zip(reuse_from / name, target, digest, link=False):
                    origin = "reused prior snapshot"
                else:
                    print(f"{label} downloading", file=sys.stderr, flush=True)
                    download(target, MAX_ZIP, digest)
                    origin = "downloaded"
                _cache_zip(target, cached, digest)
            saved[cached] = cached.lstat()
            print(f"{label} {origin}, verified {target.stat().st_size:,} bytes",
                  file=sys.stderr, flush=True)
        # Only the two fresh lists and selected ZIPs move into the final directory.
        if directory.exists() or directory.is_symlink():
            raise ValueError(f"{directory} appeared during download, keeping {cache}")
        stage.rename(directory)

    # Never recursively delete the shared cache. Leave unselected or unrelated
    # entries alone, including any files replaced by a concurrent download.
    for cached, info in saved.items():
        try:
            if os.path.samestat(info, cached.lstat()):
                cached.unlink()
        except OSError:
            pass  # Publishing succeeded. Cleanup is optional.
    try:
        cache.rmdir()  # Only succeeds when empty.
    except OSError:
        pass
    print(f"Published {directory}", file=sys.stderr, flush=True)


def xml_members(archive: zipfile.ZipFile) -> dict[str, zipfile.ZipInfo]:
    """Never extract ZIP members. Require an unambiguous basename for each XML file."""
    if len(archive.infolist()) > MAX_MEMBERS:
        raise ValueError("ZIP has too many entries")
    members, remaining = {}, MAX_INFLATED
    for info in archive.infolist():
        path = info.orig_filename.replace("\\", "/")
        if (path.startswith("/") or ".." in path.split("/") or ":" in path or "\0" in path
                or stat.S_ISLNK(info.external_attr >> 16) or info.flag_bits & 1):
            raise ValueError(f"Unsafe ZIP entry {path!r}")
        remaining -= info.file_size
        if remaining < 0:
            raise ValueError("ZIP exceeds expanded size limit")
        if path.lower().endswith(".xml"):
            filename = path.split("/")[-1]
            if filename in members or info.file_size > MAX_XML:
                raise ValueError(f"Duplicate or oversized XML member {filename!r}")
            members[filename] = info
    return members


CHAPTER_LINK = re.compile(
    r"(?:https?://www\.elegislation\.gov\.hk)?/hk/(?:cap(\d+[A-Z]{0,2})|(A\d+[A-Z]{0,2}))(?=[/!?#@]|$)",
    re.IGNORECASE | re.ASCII,
)
STRUCTURAL = {"section", "article", "schedule", "annex"}
EXCLUDED_FROM_MAIN = {"meta", "toc", "editorialNote", "quotedText", "quotedStructure", "del"}


def fragment_id(href: str) -> str | None:
    """Read only plain URI fragments that look like XML IDs. Leave XPointer etc. unchecked."""
    if not href.startswith("#"):
        return None
    try:
        fragment = urllib.parse.unquote(href[1:], errors="strict")
    except UnicodeDecodeError:
        return None
    return fragment if re.fullmatch(r"[^\W\d][\w.-]*", fragment) else None


def inspect_document(raw: bytes, filename: str, catalogue: dict) -> dict:
    root = parse_xml(raw, filename)
    ids, structure, links = Counter(), Counter(), Counter()
    main_structure, names = Counter(), set()
    targets, problems = Counter(), Counter()
    references, main_found, secondary_hrefs = [], False, 0
    # IDs have document scope. Compare body structure separately so a quoted
    # provision or table of contents cannot masquerade as another provision.
    stack = [(root, False, False)]
    while stack:
        node, in_main, excluded = stack.pop()
        tag = local(node.tag)
        excluded = excluded or tag in EXCLUDED_FROM_MAIN
        in_main = (in_main or tag == "main") and not excluded
        main_found |= in_main
        stack.extend((child, in_main, excluded) for child in node)
        for anchor in {node.get("id"), node.get(XML + "id")}:
            if anchor:
                ids[anchor] += 1
        for key in ("name", "temporalId"):
            if label := node.get(key):
                names.add(label)
        if tag in STRUCTURAL:
            structure[tag] += 1
            if in_main:
                main_structure[tag] += 1
        elif tag == "ref":
            references.append(node)

    if not main_found:
        problems["no_main", filename] = 1
    for anchor, count in ids.items():
        if count > 1:
            problems["duplicate_id", anchor] = count
    for node in references:
        href = node.get("href", node.get(XLINK + "href", "")).strip()
        target = node.get("idref", "").strip()
        fragment = fragment_id(href)
        named_only = fragment in names and fragment not in ids
        if target and href and (fragment is None or named_only):
            secondary_hrefs += 1  # An IDREF and an opaque URI are not directly comparable.
        if target and fragment and not named_only and fragment != target:
            status = "conflicting_link"
            problems[status, f"{target} | {href}"] += 1
        elif not target and named_only:
            # HKLM name and temporalId are labels. Neither is declared an XML ID.
            status = "named_fragment_unchecked"
        elif target or fragment:
            target = target or fragment
            status = {0: "local_missing", 1: "local_unique"}.get(ids[target], "local_ambiguous")
            if status != "local_unique":
                problems[status, target] += 1
        elif match := CHAPTER_LINK.match(href):
            number = (match.group(1) or match.group(2)).upper()
            targets[number] += 1
            status = "chapter_listed" if number in catalogue else "chapter_unlisted"
            if status == "chapter_unlisted":
                problems[status, number] += 1
        else:
            status = "other_href" if href else "no_link"
        links[status] += 1

    return {
        "sha256": hashlib.sha256(raw).hexdigest(), "structure": dict(structure),
        "main_structure": dict(main_structure), "secondary_hrefs": secondary_hrefs,
        "links": dict(links), "chapter_targets": dict(targets),
        "review": [{"code": code, "target": target, "count": n}
                   for (code, target), n in sorted(problems.items())],
    }


def audit_archive(path: Path, digest: str, catalogue: dict) -> dict:
    selected = {n: row for n, row in catalogue.items() if row["archive"] == path.name}
    if not selected:
        raise ValueError(f"{path.name}: no chapters in listing")
    with path.open("rb") as source:
        if digest_stream(source, MAX_ZIP) != digest:
            raise ValueError(f"{path.name}: SHA-256 mismatch")
        source.seek(0)
        with zipfile.ZipFile(source) as archive:
            members = xml_members(archive)
            unused = set(members)
            for number, row in selected.items():
                filename = row["filename"]
                candidates = {filename: "exact"}
                # In the official instrument ZIPs, the list's cap_A101_...
                # is stored as A101_... . Keep all remaining bytes literal.
                match = MEMBER_NAME.fullmatch(filename)
                if (match and row["type"] == "I" and number.startswith("A")
                        and match[1] == "cap" and match[2] == number and match[5] == "c"
                        and match[4] in LANGUAGES and path.name == f"hkel_c_instruments_{match[4]}.zip"):
                    candidates[filename.removeprefix("cap_")] = "instrument_without_cap_prefix"
                matches = candidates.keys() & members.keys()
                if len(matches) > 1:
                    raise ValueError(f"{path.name}: ambiguous XML member {filename!r}")
                if not matches or (member := matches.pop()) not in unused:
                    raise ValueError(f"{path.name}: missing or reused XML member {filename!r}")
                unused.remove(member)
                info = members[member]
                with archive.open(info) as stream:
                    raw = stream.read(MAX_XML + 1)
                if len(raw) != info.file_size:
                    raise ValueError(f"{path.name}: unexpected XML size for {filename}")
                row["member"] = info.filename
                row["member_match"] = candidates[member]
                row.update(inspect_document(raw, filename, catalogue))
            if unused:
                raise ValueError(f"{path.name}: unlisted XML member {min(unused)!r}")
    return selected


def same_version(left: str, right: str) -> bool:
    """The listing dictionary defines a date without a time as midnight."""
    if left == right:
        return True
    try:
        a, b = (datetime.fromisoformat(value.replace("Z", "+00:00")) for value in (left, right))
    except ValueError:
        return False
    if a.tzinfo is None or b.tzinfo is None:
        # Compare the displayed clocks. A missing offset does not imply UTC.
        return a.replace(tzinfo=None) == b.replace(tzinfo=None)
    return a == b


MEMBER_NAME = re.compile(
    r"(cap|a)_(A?[0-9]+[A-Z]{0,2})_([0-9]{14}|-{14})_(en|zh-Hant|zh-Hans)_([cp])\.xml"
)


def filename_issues(row: dict, number: str, lang: str) -> list[str]:
    """Compare only recognised HKLM filenames. The actual listing controls member lookup."""
    match = MEMBER_NAME.fullmatch(row["filename"])
    if not match:
        return []
    prefix, cap, stamp, language, point = match.groups()
    instrument = row["type"] == "I"
    # The dictionary describes a_101. The live catalogue also publishes cap_A101.
    instrument_file = prefix == "a" or cap.startswith("A")
    if instrument:
        number, cap = number.removeprefix("A"), cap.removeprefix("A")
    issues = []
    if cap != number or instrument_file != instrument:
        issues.append("filename_chapter_mismatch")
    if language != lang:
        issues.append("filename_language_mismatch")
    if point != "c":
        issues.append("filename_not_current")
    if row["version"] and stamp == "-" * 14:
        # The official list can supply a VersionDate even for an unstamped member.
        issues.append("filename_without_stamp")
    elif row["version"]:
        try:
            version = datetime.fromisoformat(row["version"].replace("Z", "+00:00"))
        except ValueError:
            return issues
        if version.strftime("%Y%m%d%H%M%S") != stamp:
            issues.append("filename_version_mismatch")
    return issues


def audit(directory: Path, group: str = "all") -> dict:
    sources, chapters, totals = {}, {}, {}
    for lang in LANGUAGES:
        meta, catalogue = read_catalogue(directory, lang, group)
        sources[lang] = meta
        links, structure, kinds = Counter(), Counter(), Counter()
        main_structure, secondary_hrefs = Counter(), 0
        for name, digest in meta["archives"].items():
            for number, row in audit_archive(directory / name, digest, catalogue).items():
                chapters.setdefault(number, {})[lang] = row
                links.update(row["links"])
                structure.update(row["structure"])
                main_structure.update(row["main_structure"])
                secondary_hrefs += row["secondary_hrefs"]
                kinds[row["type"]] += 1
        totals[lang] = {
            "documents": sum(kinds.values()), "types": dict(kinds),
            "structure": dict(structure), "ref_elements": sum(links.values()), "links": dict(links),
            "main_structure": dict(main_structure), "secondary_hrefs": secondary_hrefs,
        }

    paired = 0
    review = []
    for number, pair in sorted(chapters.items()):
        if len(pair) == 1:
            review.append({"chapter": number, "code": "unpaired"})
        else:
            paired += 1
            en, zh = (pair[lang] for lang in LANGUAGES)
            for field in ("type", "status", "status_code"):
                if en[field] != zh[field]:
                    review.append({"chapter": number, "code": f"different_{field}"})
            if not same_version(en["version"], zh["version"]):
                review.append({"chapter": number, "code": "different_version"})
            if en["main_structure"] != zh["main_structure"]:
                review.append({"chapter": number, "code": "different_structure"})
        for lang, row in pair.items():
            for code in filename_issues(row, number, lang):
                review.append({"chapter": number, "language": lang, "code": code})
            if row["current"] in {"false", "0"}:
                review.append({"chapter": number, "language": lang, "code": "non_current"})
            if not row["version"]:
                review.append({"chapter": number, "language": lang, "code": "undated"})
            for issue in row.pop("review"):
                review.append({"chapter": number, "language": lang, **issue})

    return {
        "format": 1, "credit": CREDIT, "group": group, "sources": sources,
        "summary": {"chapters": len(chapters), "paired": paired, "languages": totals,
                    "review_items": len(review)},
        "chapters": chapters, "review": review,
    }


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    for command in ("fetch", "audit"):
        cmd = sub.add_parser(command)
        cmd.add_argument("directory", type=Path)
        cmd.add_argument("--group", choices=["all", *GROUPS], default="all")
        if command == "fetch":
            cmd.add_argument("--resume", action="store_true", help="cache verified ZIPs across retries")
            cmd.add_argument("--reuse-from", type=Path, metavar="RAW_DIR",
                             help="check ZIPs from a previous snapshot, implies --resume")
        else:
            cmd.add_argument("-o", "--output", type=Path, help="write JSON to a file instead of stdout")
            cmd.add_argument("--strict", action="store_true", help="exit 1 if any item needs review")
    args = parser.parse_args(argv)
    try:
        ET.fromstring("<check/>")
        if args.command == "fetch":
            if args.resume or args.reuse_from is not None:
                fetch_resumable(args.directory, args.group, reuse_from=args.reuse_from)
            else:
                fetch(args.directory, args.group)
            return 0
        result = audit(args.directory, args.group)
        text = json.dumps(result, ensure_ascii=False, sort_keys=True, indent=2)
        if args.output:
            args.output.write_text(text + "\n", encoding="utf-8", newline="\n")
        else:
            print(text)
        return int(args.strict and bool(result["review"]))
    except ImportError:
        parser.error("Python XML support is broken. Use Python 3.10+ with working pyexpat.")
    except (OSError, ValueError, zipfile.BadZipFile, zlib.error,
            http.client.HTTPException, NotImplementedError) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    sys.exit(main())
