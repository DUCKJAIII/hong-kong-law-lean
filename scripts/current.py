#!/usr/bin/env python3
"""Download, verify and translate the HKeL collection into Lean data. See docs/HKEL.md."""

from __future__ import annotations

import argparse
import csv
import hashlib
import http.client
import io
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile
import zlib
from collections import Counter
from pathlib import Path

if __package__:
    from . import hkel, text_lean
else:
    import hkel
    import text_lean

ROOT = Path(__file__).resolve().parents[1]
CACHE = ROOT / ".cache" / "hkel"
LANG = {"en": ".english", "zh-Hant": ".traditionalChinese"}
KIND = {"O": ".ordinance", "S": ".subsidiary", "I": ".instrument"}
CATEGORY = {"InEffect": ".inEffect", "NotYetInEffect": ".notYet", "NoLongerInEffect": ".ceased"}
REVIEW = ("local_missing", "local_ambiguous", "chapter_unlisted", "conflicting_link")
UNCHECKED = ("other_href", "named_fragment_unchecked", "no_link")
COLUMNS = ("local_unique", "local_missing", "local_ambiguous", "chapter_listed",
           "chapter_unlisted", "conflicting_link", *UNCHECKED)
BODY = ("section", "article", "schedule", "annex")
FIX = {
    "local_missing": "Check the ID in this XML version and the citation in the verified text. "
                     "Trace renumbering and savings before proposing a replacement.",
    "local_ambiguous": "Resolve duplicate anchors against the verified text before linking.",
    "chapter_unlisted": "Check historic chapter numbers, repeals, re-enactments and savings. "
                        "Do not silently redirect a chapter.",
    "conflicting_link": "Compare the IDREF and URI with the displayed citation. "
                        "Repair metadata only after identifying the intended target.",
    "no_main": "Inspect the document type and XML namespace before counting its provisions.",
    "duplicate_id": "Inspect both occurrences and quoted material. Use distinct verified anchors.",
    "unpaired": "Check the other catalogue and language availability, including instrument status.",
    "different_structure": "Align versions and compare main-body nodes against both verified PDFs. "
                           "Inspect tables, inserted and repealed provisions.",
    "different_version": "Align commencement dates and version times. Obtain matching texts first.",
    "different_status": "Check the status history and commencement notices in each language.",
    "different_status_code": "Check the detailed status and any partial commencement in each version.",
    "different_type": "Confirm the principal and subsidiary entries before pairing them.",
    "non_current": "Isolate this edition and refresh its listing before using it as current.",
    "undated": "Record the missing date. Check commencement and the publisher's version history.",
    "filename_without_stamp": "Use the supplied version date. The filename has a placeholder.",
    "filename_language_mismatch": "Check archive language and internal metadata against the list.",
    "filename_chapter_mismatch": "Compare the filename convention and chapter with the listing.",
    "filename_version_mismatch": "Check filename timestamp and version date before pairing.",
    "filename_not_current": "Check the archive and version marker. Keep past and current files apart.",
    "inactive_target": "Check source status, citation date and transitional provisions. "
                       "The latest record describes cessation. A historic citation may be intentional.",
    "suspended_target": "Check the suspension, its effective period and any substitute instrument. "
                        "The broad category alone does not determine operation.",
    "future_target": "Check commencement notices and any provisions contingent on future operation.",
    "partial_target": "Check which parts are in operation and which are suspended at the event date.",
}


def say(message):
    print(message, file=sys.stderr, flush=True)


def save(path: Path, content: str):
    """Atomic writes, including on Ctrl-C. All output names are program-controlled."""
    with tempfile.TemporaryDirectory(dir=path.parent) as tmp:
        name = Path(tmp) / "out"
        name.write_text(content, encoding="utf-8", newline="\n")
        name.replace(path)


def write_json(path: Path, data):
    save(path, json.dumps(data, ensure_ascii=False, sort_keys=True, indent=2) + "\n")


def file_hash(path: Path) -> str:
    with path.open("rb") as stream:
        return hkel.digest_stream(stream, 2 * 1024 * hkel.MIB)


def text_hash(text: str) -> str:
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def release_id(sources: dict) -> str:
    return text_hash("\n".join(sources[lang]["sha256"] for lang in LANG))[:24]


def acquire(base: Path, group: str) -> Path:
    """Use publisher list digests as the release key. Keep previous downloads available."""
    incoming = base / "incoming"
    pointer = base / "last_download.txt"
    reuse = None
    if pointer.is_file():
        key = pointer.read_text(encoding="utf-8").strip()
        if re.fullmatch("[0-9a-f]{24}", key):
            reuse = base / key / "raw"
    if incoming.is_symlink():
        raise ValueError("Refusing a symbolic link for incoming data")
    if incoming.exists():
        raise ValueError(f"An interrupted download is present at {incoming}. "
                         "Inspect it or pass that directory to --from.")
    hkel.fetch_resumable(incoming, group, reuse_from=reuse)
    sources = {lang: hkel.read_catalogue(incoming, lang, group)[0] for lang in LANG}
    key = release_id(sources)
    dest = base / key / "raw"
    dest.parent.mkdir(mode=0o700, exist_ok=True)
    if dest.is_symlink() or dest.parent.is_symlink():
        raise ValueError("Refusing a symbolic link for a release directory")
    if not dest.exists():
        incoming.rename(dest)
    else:
        # incoming was created by our process. Replace only its exact known filenames.
        # Each ZIP has already matched the new list, even when a cached copy was used.
        names = {hkel.listing_name(lang) for lang in LANG}
        for item in sources.values():
            names.update(item["archives"])
        for name in sorted(names):
            (incoming / name).replace(dest / name)
        incoming.rmdir()
    save(pointer, key + "\n")
    return dest


def scalar(value) -> str:
    """Only bounded ASCII identifiers and ISO metadata enter the generated index."""
    value = "" if value is None else str(value)
    if not re.fullmatch(r"[a-zA-Z0-9 /:._+\-]{0,128}", value):
        raise ValueError(f"Unexpected catalogue identifier or date {value!r}")
    return '"' + value + '"'


def flag(value) -> str:
    if value in ("true", "1", True):
        return "some true"
    if value in ("false", "0", False):
        return "some false"
    if value is None:
        return "none"
    raise ValueError(f"Unexpected Boolean attribute {value!r}")


def edition(number: str, row: dict) -> str:
    status, code = row.get("status"), row.get("status_code")
    if code is not None and not re.fullmatch(r"0|[1-9][0-9]{0,7}", str(code)):
        raise ValueError("Unexpected status code")
    labels = [scalar(number), KIND[row["type"]], scalar(row.get("principal")),
              scalar(row.get("version")), flag(row.get("current")),
              flag(row.get("pencil_marked")), CATEGORY.get(status, ".other " + scalar(status)),
              "none" if code is None else f"some {code}"]
    return "⟨" + ", ".join(labels) + "⟩"


def triple(links):
    if set(links) - set(COLUMNS) or any(type(n) != int or n < 0 for n in links.values()):
        raise ValueError("Unknown or invalid reference counts")
    return (sum(links.values()), sum(links.get(k, 0) for k in REVIEW),
            sum(links.get(k, 0) for k in UNCHECKED))


def documents(result):
    for number, pair in sorted(result["chapters"].items()):
        for lang, row in sorted(pair.items()):
            yield number, lang, row


def lean_index(result) -> str:
    """A typed index for every XML edition and a partition check for every 32 rows."""
    lines = ["import HKLaw.Current", "", "-- Generated from the inspected HKeL snapshot.",
             "namespace HKLaw.Current.Snapshot", "", "set_option maxRecDepth 4096",
             "set_option maxHeartbeats 4000000", ""]
    docs = list(documents(result))
    if not docs:
        raise ValueError("No editions to translate")
    counts = [0, 0, 0]
    names = []
    for start in range(0, len(docs), 32):
        name = f"block{len(names) + 1:04}"
        names.append(name)
        entries = []
        block = [0, 0, 0]
        for number, lang, row in docs[start:start + 32]:
            digest = row["sha256"]
            if not re.fullmatch(r"[a-f0-9]{64}", digest):
                raise ValueError("Invalid XML fingerprint")
            body = ", ".join(str(row["main_structure"].get(k, 0)) for k in BODY)
            links = ", ".join(str(row["links"].get(k, 0)) for k in COLUMNS)
            for i, n in enumerate(triple(row["links"])):
                block[i] += n
                counts[i] += n
            entries.append(f"    ⟨{edition(number, row)}, {LANG[lang]}, ⟨{scalar(digest)}⟩, "
                           f"⟨{body}⟩, ⟨{links}⟩⟩")
        lines += [f"def {name} : Block where", "  rows := [", ",\n".join(entries) + "]",
                  f"  count := {len(entries)}", f"  total := {block[0]}",
                  f"  review := {block[1]}", f"  unchecked := {block[2]}",
                  "  checked := by decide +kernel", ""]
    summary = result["summary"]["languages"]
    if (sum(x["documents"] for x in summary.values()) != len(docs) or
            sum(x["ref_elements"] for x in summary.values()) != counts[0]):
        raise ValueError("The document index disagrees with the audit summary")
    lines += ["def blocks : List Block := [" + ", ".join(names) + "]", "",
              "theorem totals :",
              f"    (blocks.map Block.count).sum = {len(docs)} ∧",
              f"    (blocks.map Block.total).sum = {counts[0]} ∧",
              f"    (blocks.map Block.review).sum = {counts[1]} ∧",
              f"    (blocks.map Block.unchecked).sum = {counts[2]} := by decide +kernel",
              "", "end HKLaw.Current.Snapshot", ""]
    return "\n".join(lines)


def status_reviews(result, catalogues):
    """Keep cessation, suspension and commencement distinct, even for listed targets."""
    rows = []
    for number, lang, row in documents(result):
        for cap, count in sorted(row["chapter_targets"].items()):
            target = catalogues[lang].get(cap)
            if not target:
                continue
            code = {"3": "partial_target", "4": "partial_target", "5": "suspended_target",
                    "6": "future_target"}.get(target["status_code"])
            if target["status"] == "NoLongerInEffect":
                code = "inactive_target"
            elif target["status"] == "NotYetInEffect":
                code = "future_target"
            if code:
                rows.append({"chapter": number, "language": lang, "code": code,
                             "target": cap, "count": count, "source_status": row["status"],
                             "target_status_code": target["status_code"],
                             "target_version": target["version"]})
    return rows


def tsv_cell(value):
    """Keep machine identifiers inert in desktop spreadsheet applications."""
    value = str(value if value is not None else "")
    if value.lstrip().startswith(("=", "@", "+", "-")) or value.startswith(("\t", "\r", "\n")):
        value = "'" + value
    return value


def export_reviews(result, extra) -> str:
    out = io.StringIO(newline="")
    writer = csv.writer(out, dialect="excel-tab", lineterminator="\n")
    header = ["chapter", "language", "source_version", "source_status", "code", "target",
              "count", "target_version", "target_status_code", "action", "source"]
    writer.writerow(header)
    for entry in [*result["review"], *extra]:
        pair = result["chapters"][entry["chapter"]]
        versions = [pair[entry["language"]]] if entry.get("language") else list(pair.values())
        row = dict(entry)
        for key, field in (("source_version", "version"), ("source_status", "status"),
                           ("source", "url")):
            row[key] = " | ".join(dict.fromkeys(r[field] or "" for r in versions))
        row["action"] = FIX[entry["code"]]
        writer.writerow([tsv_cell(row.get(key)) for key in header])
    return out.getvalue()


def embed(raw: Path, out: Path, result: dict) -> list[dict]:
    """Read verified archive members in ZIP order. Use only local serial numbers in paths."""
    texts = out / "texts"
    if texts.is_symlink():
        raise ValueError("Refusing a symbolic link for the generated texts")
    texts.mkdir(mode=0o700, exist_ok=True)
    serials = {}
    for n, (cap, lang, row) in enumerate(documents(result), 1):
        serials.setdefault(row["archive"], {})[row["member"]] = (n, cap, lang, row["sha256"])
    total = sum(d["documents"] for d in result["summary"]["languages"].values())
    manifest = []
    # Recheck each digest to guard against edits between the two passes.
    with tempfile.TemporaryDirectory(dir=out) as temporary:
        for filename, entries in sorted(serials.items()):
            with zipfile.ZipFile(raw / filename) as archive:
                for info in hkel.xml_members(archive).values():
                    if info.filename not in entries:
                        raise ValueError("The archive changed after audit")
                    n, number, lang, digest = entries.pop(info.filename)
                    target = f"Doc{n:05d}.lean"
                    stage = Path(temporary) / target
                    with archive.open(info) as source:
                        data = source.read(hkel.MAX_XML + 1)
                    if len(data) != info.file_size:
                        raise ValueError("Mismatched XML member size")
                    record = text_lean.write_document(stage, data, number, lang, digest)
                    del data
                    record["lean_sha256"] = file_hash(stage)
                    record["file"] = "texts/" + target
                    stage.replace(texts / target)
                    manifest.append(record)
                    if len(manifest) % 100 == 0 or len(manifest) == total:
                        say(f"[{len(manifest)}/{total}] XML editions embedded as Lean data")
                if entries:
                    raise ValueError("An audited XML member is missing")
    if len(manifest) != total:
        raise ValueError("Incomplete full-text output")
    return sorted(manifest, key=lambda r: r["file"])


def markdown(result: dict, extra: list, manifest: list, state: dict) -> str:
    summary = result["summary"]
    review = Counter(row["code"] for row in [*result["review"], *extra])
    statuses = Counter((row["status"] or "Unknown") for _, _, row in documents(result))
    lines = ["# Hong Kong legislation · bilingual edition review", "",
             f"Collection **{result['group']}** · release `{release_id(result['sources'])}`", "",
             f"**{summary['chapters']:,} chapter identifiers** · **{summary['paired']:,} paired** "
             f"· **{len(manifest):,} full XML files embedded in Lean**", "",
             f"Lean verification **{state['status']}**. "
             f"Files checked or reused **{state['checked']:,} of {state['expected']:,}** "
             "(one index and the selected text files).", "",
             *([f"Lean reconstructed **{state['xml_verified']:,} XML documents**. "
                f"Python verified their SHA-256 digests over **{state['xml_bytes']:,} bytes**, "
                f"including **{state['reused']:,}** previously checked documents.", ""]
               if "xml_verified" in state else []),
             "The audit checks the downloaded edition lists, ZIP hashes, XML identifiers and "
             "selected references. It cannot decide what law applies. A current edition can "
             "record a repeal. A chapter lookup says nothing about a cited subsection.", "",
             "| Language | List generated | Documents | Ref elements | Link warnings | Unchecked |",
             "| --- | --- | ---: | ---: | ---: | ---: |"]
    for lang in LANG:
        counts = summary["languages"][lang]
        total, warnings, unknown = triple(counts["links"])
        timestamp = str(result["sources"][lang]["generated_at"] or "Unspecified")
        if not re.fullmatch(r"[0-9A-Za-z:+. \-]{1,64}", timestamp):
            timestamp = "See audit.json"
        lines.append(f"| {lang} | {timestamp} | {counts['documents']:,} | {total:,} | "
                     f"{warnings:,} | {unknown:,} |")
    lines += ["", "Warnings count reference elements. The review queue groups repeated targets "
              "and includes separate version, structure and status checks. Some references "
              "carry a second, unchecked URI. See `secondary_hrefs` in [the audit](audit.json).",
              "", "## Publisher status by edition", "",
              "| Category | Documents |", "| --- | ---: |"]
    for status, count in sorted(statuses.items()):
        lines.append(f"| {scalar(status)[1:-1]} | {count:,} |")
    lines += ["", "## Checks for a reviewer", "",
              f"The [review queue](review.tsv) contains **{sum(review.values()):,} grouped items** "
              f"including **{len(extra):,} groups requiring target status checks**. "
              "Each row suggests a next check. No statutory error count is inferred.",
              "", "| Classification | Groups | Suggested action |", "| --- | ---: | --- |"]
    for key, count in review.most_common():
        lines.append(f"| `{key}` | {count:,} | {FIX[key]} |")
    if not review:
        lines.append("| None raised | 0 | Check unsupported links and unmarked prose separately. |")
    lines += ["", "## How to interpret these results", "",
              "1. Match both languages and the relevant date, then check the verified chapter "
              "and amendment history. Check commencement, repeals, savings and transitional provisions.",
              "2. Distinguish a condition imported by a reference from an amount or procedure "
              "borrowed by it. A machine-readable link does not settle the legal function.",
              "3. Classify a corrected parser, broken anchor and proposed legislative amendment "
              "separately. Refer substantive bilingual discrepancies for Hong Kong legal review.",
              "", "The [index](Index.lean) checks counts supplied by the extractor. Full-text "
              "files are data with chunk-count checks. Only selected rules in the project have "
              "substantive models. The [manifest](manifest.json) identifies each generated edition. "
              "The [verification record](verification.json) distinguishes skipped, partial and "
              "completed Lean runs.", "", hkel.CREDIT, "",
              "[Lists](https://data.gov.hk/en-data/dataset/hk-doj-hkel-list-of-legislation-current) · "
              "[Archives](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-current) · "
              "[Hong Kong e-Legislation](https://www.elegislation.gov.hk/)", ""]
    return "\n".join(lines)


def prepare_lean():
    """Build the library once. The document loop avoids spawning Lake thousands of times."""
    env = os.environ.copy()
    local = ROOT / ".cache/lean/bin"
    env["PATH"] = os.pathsep.join([str(local), str(Path.home() / ".elan/bin"), env["PATH"]])
    if not shutil.which("lake", path=env["PATH"]):
        subprocess.run([str(ROOT / "scripts/bootstrap-lean.sh")], cwd=ROOT, env=env, check=True)
    subprocess.run([str(ROOT / "scripts/check.sh"), "--proofs"], cwd=ROOT, env=env, check=True)
    env["LEAN_PATH"] = subprocess.check_output(
        ["lake", "env", "printenv", "LEAN_PATH"], cwd=ROOT, text=True, env=env).strip()
    version = subprocess.check_output(["lean", "--version"], cwd=ROOT, text=True, env=env).strip()
    # Index and standalone text batches import these two modules and Std only.
    # Changes to the checker or the serializer also invalidate every cached batch.
    inputs = [ROOT / "lean-toolchain", ROOT / "lakefile.toml", ROOT / "HKLaw/Current.lean",
              ROOT / "HKLaw/SourceText.lean", Path(__file__), Path(text_lean.__file__)]
    tool_key = text_hash(version + "\n" + "\n".join(file_hash(p) for p in inputs))
    return env, version, tool_key


def check_files(out: Path, manifest: list, state: dict, *, recheck=False):
    env, state["toolchain"], key = prepare_lean()
    files = [("Index.lean", file_hash(out / "Index.lean"))]
    files.extend((row["file"], row["lean_sha256"]) for row in manifest)
    log = out / "passed.jsonl"
    prior = set()
    if log.is_symlink():
        raise ValueError("Refusing a symbolic link for Lean verification records")
    if not recheck and log.exists():
        with log.open(encoding="utf-8") as previous:
            for entry in previous:
                try:
                    obj = json.loads(entry)
                except json.JSONDecodeError:
                    continue  # An interrupted final write is never a positive check.
                if (isinstance(obj, dict) and obj.get("library") == key and obj.get("passed") is True
                        and isinstance(obj.get("file"), str) and isinstance(obj.get("sha256"), str)):
                    prior.add((obj.get("file"), obj.get("sha256")))
    state["library"] = key
    state["reused"] = 0
    state["status"] = "in progress"
    write_json(out / "verification.json", state)
    if log.is_symlink():
        raise ValueError("Refusing a symbolic link for Lean verification records")
    with log.open("a", encoding="utf-8") as stream:
        if log.stat().st_size:
            stream.write("\n")
        for number, (relative, digest) in enumerate(files, 1):
            source = out / relative
            if source.is_symlink() or file_hash(source) != digest:
                raise ValueError("Generated source changed before verification")
            if (relative, digest) in prior:
                state["reused"] += 1
            else:
                state["current_file"] = relative
                # Run one Lean process, with one worker, per source file. No native linking.
                result = subprocess.run(["lean", "-j1", str(source)], env=env, cwd=ROOT,
                                        stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
                if result.returncode != 0:
                    save(out / "lean-errors.txt", result.stdout.decode("utf-8", "replace"))
                    raise ValueError(f"Lean rejected {source}. See {out / 'lean-errors.txt'}")
                if file_hash(source) != digest:
                    raise ValueError("Generated source changed during verification")
                stream.write(json.dumps({"passed": True, "library": key, "file": relative,
                                         "sha256": digest}, sort_keys=True) + "\n")
                stream.flush()
                state.pop("current_file")
            state["checked"] = number
            if number == len(files) or number == 1 or number % 50 == 0:
                write_json(out / "verification.json", state)
                say(f"[{number}/{len(files)}] Lean files checked, {state['reused']} reused")
    state["status"] = "passed"


def bundle(rows):
    """Group independent namespaces into bounded elaboration units to share import costs."""
    group, size = [], 0
    for row in rows:
        if group and (len(group) >= 32 or size + row["bytes"] > 5 * hkel.MIB):
            yield group
            group, size = [], 0
        group.append(row)
        size += row["bytes"]
    if group:
        yield group


def check_batch(out, group, env):
    """Compile generated declarations, concatenate via Lean, then check every XML byte digest."""
    preamble = "import HKLaw.SourceText\n"
    code = [preamble]
    names = []
    for row in group:
        path = out / row["file"]
        if path.is_symlink() or not re.fullmatch(r"texts/Doc[0-9]+\.lean", row["file"]):
            raise ValueError("Invalid full-text source path")
        raw = path.read_bytes()
        if hashlib.sha256(raw).hexdigest() != row["lean_sha256"]:
            raise ValueError("Generated source changed before verification")
        _, found, body = raw.decode("utf-8").partition(preamble)
        name = row["namespace"]
        if (not found or not re.fullmatch(r"HKLaw\.SourceText\.Embedded\.CA?[0-9]+[A-Z]{0,2}"
                                         r"_(?:english|traditionalChinese)_[a-f0-9]{64}", name)
                or not body.strip().startswith("namespace " + name + "\n")
                or not body.strip().endswith("end " + name)):
            raise ValueError(f"Unexpected namespace or format in {path}")
        names.append(name)
        code.append(body)
    code += ["\n\ndef main : IO Unit := do\n",
             *[f"  IO.print {name}.document.xml\n" for name in names]]
    with tempfile.TemporaryDirectory(dir=out) as temporary:
        program = Path(temporary) / "Batch.lean"
        program.write_text("\n".join(code), encoding="utf-8", newline="\n")
        result = subprocess.run(["lean", "-j1", "--run", str(program)], cwd=ROOT, env=env,
                                stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    if result.returncode:
        save(out / "lean-errors.txt", (result.stderr + result.stdout)[:64000].decode("utf-8", "replace"))
        raise ValueError(f"Lean rejected a full-text batch. See {out / 'lean-errors.txt'}")
    payload = memoryview(result.stdout)
    offset = 0
    for row in group:
        end = offset + row["bytes"]
        if (end > len(payload) or hashlib.sha256(payload[offset:end]).hexdigest() != row["sha256"]):
            raise ValueError(f"Lean XML digest mismatch for {row['file']}")
        if file_hash(out / row["file"]) != row["lean_sha256"]:
            raise ValueError("Generated source changed during verification")
        offset = end
    if offset != len(payload):
        raise ValueError("Unexpected bytes after the last reconstructed XML file")


def check_roundtrip(out, manifest, state, *, recheck=False):
    """The index is checked separately. A batch must pass in its entirety before caching."""
    env, state["toolchain"], key = prepare_lean()
    # A clean index is required on every run. Cached batches never stand in for the index.
    index = out / "Index.lean"
    state.update(status="checking index", current_file=index.name, library=key, reused=0,
                 xml_verified=0, xml_bytes=0, method="Lean XML round-trip")
    write_json(out / "verification.json", state)
    digest = file_hash(index)
    result = subprocess.run(["lean", "-j1", str(index)], cwd=ROOT, env=env,
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    if result.returncode or file_hash(index) != digest:
        save(out / "lean-errors.txt", result.stdout.decode("utf-8", "replace"))
        raise ValueError(f"Index failed verification. See {out / 'lean-errors.txt'}")
    state.update(checked=1, status="checking text", index_sha256=digest)
    state.pop("current_file")
    cache = out / "roundtrip.jsonl"
    if cache.is_symlink():
        raise ValueError("Refusing a symbolic link for the round-trip log")
    previous = set()
    if not recheck and cache.exists():
        with cache.open(encoding="utf-8") as old:
            for line in old:
                try:
                    item = json.loads(line)
                except json.JSONDecodeError:
                    continue
                if (isinstance(item, dict) and item.get("library") == key and item.get("passed") is True
                        and all(isinstance(item.get(k), str) for k in ("file", "lean_sha256", "sha256"))):
                    previous.add((item["file"], item["lean_sha256"], item["sha256"]))
    with cache.open("a", encoding="utf-8") as log:
        if cache.stat().st_size:
            log.write("\n")
        for group in bundle(manifest):
            state["current_file"] = group[0]["file"]
            pending = []
            for row in group:
                if (row["file"], row["lean_sha256"], row["sha256"]) in previous:
                    path = out / row["file"]
                    if path.is_symlink() or file_hash(path) != row["lean_sha256"]:
                        raise ValueError("Generated source changed before verification")
                    state["reused"] += 1
                else:
                    pending.append(row)
            if pending:
                check_batch(out, pending, env)
            for row in pending:
                log.write(json.dumps({"file": row["file"], "sha256": row["sha256"],
                                      "lean_sha256": row["lean_sha256"],
                                      "library": key, "passed": True}, sort_keys=True) + "\n")
            log.flush()
            state.pop("current_file")
            state["checked"] += len(group)
            state["xml_bytes"] += sum(r["bytes"] for r in group)
            state["xml_verified"] += len(group)
            write_json(out / "verification.json", state)
            say(f"[{state['xml_verified']}/{len(manifest)}] XML files verified by SHA-256 after Lean "
                f"reconstruction, {state['reused']} reused")
    state["status"] = "passed"


def generate(raw: Path, base: Path, group: str, *, index_only=False, run=False,
             recheck=False, roundtrip=False) -> Path:
    say("Checking ZIP checksums, membership, XML structure and references")
    result = hkel.audit(raw, group)
    catalogues = {}
    for lang in LANG:
        meta, catalogues[lang] = hkel.read_catalogue(raw, lang, group)
        if meta != result["sources"][lang]:
            raise ValueError("Catalogue changed during audit")
    extra = status_reviews(result, catalogues)
    key = release_id(result["sources"])
    folder = base / key
    out = folder / ("index" if index_only else "complete")
    if folder.is_symlink() or out.is_symlink():
        raise ValueError("Refusing a symbolic link for the output directory")
    out.mkdir(mode=0o700, parents=True, exist_ok=True)
    write_json(out / "audit.json", result)
    write_json(out / "status-review.json", extra)
    save(out / "review.tsv", export_reviews(result, extra))
    save(out / "Index.lean", lean_index(result))
    manifest = [] if index_only else embed(raw, out, result)
    write_json(out / "manifest.json", manifest)
    state = {"status": "waiting for Lean" if run else "not requested", "checked": 0,
             "expected": len(manifest) + 1, "release": key, "index_only": index_only}
    def publish():
        write_json(out / "verification.json", state)
        report = markdown(result, extra, manifest, state)
        save(out / "report.md", report)
        write_json(base / "latest.json", {"release": key, "result": out.name,
                                           "group": group, "summary": result["summary"],
                                           "status_groups": len(extra), "verification": state})
    publish()
    say(f"Report available at {out / 'report.md'}")
    if run:
        try:
            runner = check_roundtrip if roundtrip else check_files
            runner(out, manifest, state, recheck=recheck)
            if state["checked"] != state["expected"]:
                raise ValueError("Incomplete Lean verification")
            (out / "lean-errors.txt").unlink(missing_ok=True)
        except BaseException:
            state["status"] = "incomplete"
            publish()
            raise
        publish()
    return out


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--from", dest="directory", type=Path, metavar="DIRECTORY",
                        help="use downloaded lists and ZIPs without fetching legislation")
    parser.add_argument("--group", choices=["all", *hkel.GROUPS], default="all")
    parser.add_argument("--index-only", action="store_true", help="skip embedding full XML copies")
    parser.add_argument("--run", action="store_true",
                        help="build the library and run Lean on the index and all generated texts")
    parser.add_argument("--recheck", action="store_true", help="ignore successful cached Lean runs")
    parser.add_argument("--roundtrip", action="store_true",
                        help="run Lean in small batches and verify each reconstructed XML digest")
    args = parser.parse_args(argv)
    if args.roundtrip and args.index_only:
        parser.error("--roundtrip is incompatible with --index-only")
    if args.roundtrip:
        args.run = True
    if args.recheck and not args.run:
        parser.error("--recheck requires --run")
    try:
        base = CACHE / args.group
        if CACHE.is_symlink() or base.is_symlink():
            raise ValueError("Refusing a symbolic link for this cache directory")
        base.mkdir(mode=0o700, parents=True, exist_ok=True)
        raw = args.directory if args.directory is not None else acquire(base, args.group)
        out = generate(raw, base, args.group, index_only=args.index_only, run=args.run,
                       recheck=args.recheck, roundtrip=args.roundtrip)
        print(out / "report.md")
        return 0
    except (OSError, ValueError, zipfile.BadZipFile, zlib.error, http.client.HTTPException,
            NotImplementedError, subprocess.CalledProcessError) as exc:
        print(f"Unable to finish this collection. {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
