"""End-to-end local tests with eight synthetic archives. Network and Lean are mocked."""
from __future__ import annotations

import contextlib
import csv
import hashlib
import io
import json
import subprocess
import tempfile
import unittest
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path
from unittest.mock import patch

from scripts import current, hkel

if __package__:
    from .test_hkel import full_sample, json_catalogue, sample_files
else:
    from test_hkel import full_sample, json_catalogue, sample_files


def collection(lang: str) -> dict[str, bytes]:
    """One source chapter cites three other groups, one twice, plus two invalid links."""
    data = full_sample(lang)
    body = """<note>測試 "quoted"</note>
      <ref href="/hk/cap374A"/><ref href="/hk/cap374A"/>
      <ref href="/hk/cap615"/><ref href="/hk/A101"/>
      <ref idref="=CHECK"/><ref href="/hk/cap99999"/>
      <ref href="https://example.org/"/><ref/>"""
    zip_name, = hkel.archive_names(lang, "1-300")
    data[zip_name] = sample_files(lang, body=body)[zip_name]
    listing = hkel.listing_name(lang)
    root = ET.fromstring(data[listing])
    for item in root.findall(".//DataResource"):
        if item.get("url") == hkel.BASE + zip_name:
            item.set("sha256", hashlib.sha256(data[zip_name]).hexdigest())
    statuses = {"1": ("InEffect", "1"), "374A": ("NoLongerInEffect", "17"),
                "615": ("NotYetInEffect", "6"), "A101": ("InEffect", "5")}
    for chapter in root.findall("Chapter"):
        category, code = statuses[chapter.findtext("CapNo")]
        chapter.find("Version/VersionDate").attrib.update(
            statusCategory=category, statusCode=code, isCurrentVersion="true", isPencilMarked="false")
    data[listing] = ET.tostring(root, encoding="utf-8")
    return data


def read(path: Path):
    return json.loads(path.read_text(encoding="utf-8"))


class CurrentTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        self.raw = self.root / "raw"
        self.raw.mkdir()
        self.cache = self.root / "cache"
        self.base = self.cache / "all"
        self.files = {**collection("en"), **collection("zh-Hant")}
        for key, value in self.files.items():
            (self.raw / key).write_bytes(value)
        sandbox = patch.object(current, "CACHE", self.cache)
        sandbox.start()
        self.addCleanup(sandbox.stop)
        stderr = patch("sys.stderr", io.StringIO())
        self.stderr = stderr.start()
        self.addCleanup(stderr.stop)

    def cli(self, *flags, expected=0):
        with patch.object(hkel, "fetch_resumable", side_effect=AssertionError("unexpected download")), \
                contextlib.redirect_stdout(io.StringIO()) as output:
            status = current.main(["--from", str(self.raw), *flags])
        self.assertEqual(status, expected, self.stderr.getvalue())
        if expected:
            self.assertEqual(output.getvalue(), "")
            return None
        report = Path(output.getvalue().strip())
        self.assertTrue(report.is_file())
        self.assertEqual(report.name, "report.md")
        return report.parent

    def test_manual_full_generation_and_round_trip(self):
        with patch.object(current, "prepare_lean", side_effect=AssertionError("unexpected Lean")):
            out = self.cli()
        latest = read(self.base / "latest.json")
        self.assertEqual(latest["result"], "complete")
        self.assertEqual(latest["verification"]["status"], "not requested")
        self.assertEqual(latest["verification"]["expected"], 9)
        self.assertEqual(latest["verification"]["checked"], 0)
        self.assertEqual(latest["summary"]["paired"], 4)
        self.assertEqual(latest["summary"]["chapters"], 4)
        audit = read(out / "audit.json")
        self.assertEqual(latest["release"], current.release_id(audit["sources"]))
        self.assertEqual(latest["verification"], read(out / "verification.json"))
        index = (out / "Index.lean").read_text(encoding="utf-8")
        for literal in ('"374A", .subsidiary', '"A101", .instrument', '"615", .ordinance',
                        '.traditionalChinese', '.english', 'count := 8', 'total := 28',
                        'review := 4', 'unchecked := 4', 'checked := by decide +kernel'):
            self.assertIn(literal, index)
        manifest = read(out / "manifest.json")
        self.assertEqual([row["file"] for row in manifest],
                         [f"texts/Doc{i:05d}.lean" for i in range(1, 9)])
        observed = set()
        for entry in manifest:
            key = entry["chapter"], entry["language"]
            observed.add(key)
            source = audit["chapters"][key[0]][key[1]]
            with zipfile.ZipFile(self.raw / source["archive"]) as z:
                raw = z.read(source["member"])
            path = out / entry["file"]
            lean = path.read_text(encoding="utf-8")
            # Each fixture fits in one block. Recover its XML with the standard JSON decoder.
            literals, _ = json.JSONDecoder().raw_decode(lean.split("List String :=\n  ", 1)[1])
            self.assertEqual("".join(literals).encode("utf-8"), raw)
            self.assertEqual(entry["sha256"], hashlib.sha256(raw).hexdigest())
            self.assertEqual(entry["lean_sha256"], hashlib.sha256(path.read_bytes()).hexdigest())
            self.assertIn(entry["sha256"], index)
        self.assertEqual(len(observed), 8)
        before = {p: p.read_bytes() for p in out.rglob("*") if p.is_file()}
        self.assertEqual(self.cli(), out)
        self.assertEqual({p: p.read_bytes() for p in before}, before)

    def test_json_only_and_restricted_index_uses_full_catalogue(self):
        for lang in hkel.LANGUAGES:
            data = json_catalogue(lang, self.files)
            (self.raw / hkel.json_listing_name(lang)).write_text(json.dumps(data), encoding="utf-8")
            (self.raw / hkel.listing_name(lang)).unlink()
        full = self.cli()
        self.assertEqual(len(read(full / "manifest.json")), 8)
        for archive in self.raw.glob("*.zip"):
            if "leg_cap_1_cap_300" not in archive.name:
                archive.unlink()
        out = self.cli("--index-only", "--group", "1-300")
        audit = read(out / "audit.json")
        self.assertEqual(set(audit["chapters"]), {"1"})
        self.assertEqual(read(out / "manifest.json"), [])
        self.assertFalse((out / "texts").exists())
        self.assertTrue((out / "Index.lean").is_file())
        self.assertEqual(read(out / "verification.json")["expected"], 1)
        self.assertEqual(len(read(out / "status-review.json")), 6)
        for source in audit["sources"].values():
            self.assertTrue(source["url"].endswith(".json"))
            self.assertEqual(len(source["archives"]), 1)
        self.assertEqual({row["target"] for row in audit["review"]
                          if row["code"] == "chapter_unlisted"}, {"99999"})

    def test_grouped_status_review_and_suggested_actions(self):
        out = self.cli("--index-only")
        reviews = read(out / "status-review.json")
        self.assertEqual(len(reviews), 6)
        expected = {("374A", "inactive_target", "17", 2), ("615", "future_target", "6", 1),
                    ("A101", "suspended_target", "5", 1)}
        for lang in hkel.LANGUAGES:
            actual = {(r["target"], r["code"], r["target_status_code"], r["count"])
                      for r in reviews if r["language"] == lang}
            self.assertEqual(actual, expected)
        with (out / "review.tsv").open(encoding="utf-8", newline="") as stream:
            rows = list(csv.DictReader(stream, dialect="excel-tab"))
        self.assertEqual(len(rows), 10)
        report = (out / "report.md").read_text(encoding="utf-8")
        for row in rows:
            self.assertEqual(row["chapter"], "1")
            self.assertEqual(row["source_status"], "InEffect")
            self.assertEqual(row["action"], current.FIX[row["code"]])
            self.assertTrue(row["action"].strip())
            self.assertIn(row["action"], report)
            if row["code"] == "local_missing":
                self.assertEqual(row["target"], "'=CHECK")
        self.assertIn(hkel.CREDIT, report)

    def test_partial_statuses_and_cessation_priority(self):
        raw = hkel.audit(self.raw, "all")
        catalogues = {lang: hkel.read_catalogue(self.raw, lang, "all")[1] for lang in hkel.LANGUAGES}
        for code in ("3", "4"):
            catalogues["en"]["A101"]["status_code"] = code
            rows = current.status_reviews(raw, catalogues)
            partial = [r for r in rows if r["code"] == "partial_target"]
            self.assertEqual([(r["target"], r["language"]) for r in partial], [("A101", "en")])
            self.assertIn("partial_target", current.FIX)
        catalogues["en"]["A101"]["status"] = "NoLongerInEffect"
        rows = current.status_reviews(raw, catalogues)
        self.assertEqual([r["code"] for r in rows if r["target"] == "A101" and r["language"] == "en"],
                         ["inactive_target"])

    def test_bad_input_and_cli_flags_do_not_publish_success(self):
        archive = next(self.raw.glob("*.zip"))
        archive.write_bytes(b"bad transfer")
        self.cli(expected=1)
        self.assertIn("SHA-256 mismatch", self.stderr.getvalue())
        self.assertFalse((self.base / "latest.json").exists())
        with self.assertRaises(SystemExit) as stop:
            current.main(["--recheck"])
        self.assertEqual(stop.exception.code, 2)

    def test_changed_member_detected_between_audit_and_embedding(self):
        result = hkel.audit(self.raw, "all")
        name = result["chapters"]["1"]["en"]["archive"]
        (self.raw / name).write_bytes(sample_files("en", body="<article/>")[name])
        with self.assertRaisesRegex(ValueError, "SHA-256|changed"):
            current.embed(self.raw, self.root, result)

    def test_acquisition_reuses_unchanged_archives_and_refreshes_source_lists(self):
        self.base.mkdir(parents=True)
        requests = []

        def response(url, timeout):
            filename = url.removeprefix(hkel.BASE)
            requests.append(filename)
            return io.BytesIO(self.files[filename])

        with patch("urllib.request.build_opener") as opener:
            opener.return_value.open.side_effect = response
            first = current.acquire(self.base, "all")
            self.assertEqual(set(requests), set(self.files))
            self.assertEqual(len(requests), 10)
            (first / "keep.txt").write_text("previous")
            requests.clear()
            self.assertEqual(current.acquire(self.base, "all"), first)
            listings = [hkel.listing_name(lang) for lang in hkel.LANGUAGES]
            self.assertEqual(requests, listings)
            self.assertEqual((first / "keep.txt").read_text(), "previous")
            requests.clear()
            self.files[listings[0]] = self.files[listings[0]].replace(b"12:03:04", b"13:03:04")
            second = current.acquire(self.base, "all")
            self.assertNotEqual(first, second)
            self.assertEqual(requests, listings)
            self.assertEqual((self.base / "last_download.txt").read_text().strip(), second.parent.name)
            self.assertTrue(first.is_dir())
            self.assertNotIn("keep.txt", [p.name for p in second.iterdir()])
            (self.base / "incoming").mkdir()
            with self.assertRaisesRegex(ValueError, "interrupted"):
                current.acquire(self.base, "all")

    def test_lean_check_failure_resume_and_cache_invalidation(self):
        attempted = []

        def run(args, **kwargs):
            self.assertEqual(args[:2], ["lean", "-j1"])
            attempted.append(Path(args[-1]).name)
            return subprocess.CompletedProcess(args, 1 if len(attempted) == 3 else 0, b"synthetic failure")

        with patch.object(current, "prepare_lean", return_value=({}, "test compiler", "lib1")) as prepare, \
                patch.object(current.subprocess, "run", side_effect=run) as invoke:
            self.cli("--run", expected=1)
            latest = read(self.base / "latest.json")
            out = self.base / latest["release"] / latest["result"]
            before = read(out / "verification.json")
            self.assertEqual(before["status"], "incomplete")
            self.assertEqual(before["checked"], 2)
            self.assertEqual(before["current_file"], "texts/Doc00002.lean")
            self.assertEqual((out / "lean-errors.txt").read_bytes(), b"synthetic failure")
            self.assertEqual(len((out / "passed.jsonl").read_text().splitlines()), 2)
            with (out / "passed.jsonl").open("a", encoding="utf-8") as log:
                log.write('{"passed":true,"file":')  # Simulate an interrupted append.
            out = self.cli("--run")
            state = read(out / "verification.json")
            self.assertEqual((state["status"], state["checked"], state["reused"]), ("passed", 9, 2))
            self.assertEqual(attempted[:4], ["Index.lean", "Doc00001.lean", "Doc00002.lean", "Doc00002.lean"])
            self.assertEqual(invoke.call_count, 10)
            self.cli("--run")
            self.assertEqual(read(out / "verification.json")["reused"], 9)
            self.assertEqual(invoke.call_count, 10)
            self.cli("--run", "--recheck")
            self.assertEqual(invoke.call_count, 19)
            self.assertEqual(read(out / "verification.json")["reused"], 0)
            prepare.return_value = ({}, "test compiler", "lib2")
            self.cli("--run")
            self.assertEqual(invoke.call_count, 28)
            self.assertEqual(read(out / "verification.json")["reused"], 0)

    def test_changed_lean_text_is_never_reused(self):
        out = self.cli()
        manifest = read(out / "manifest.json")
        (out / manifest[0]["file"]).write_text("different", encoding="utf-8")
        state = {"checked": 0}
        with patch.object(current, "prepare_lean", return_value=({}, "test", "library")), \
                patch.object(current.subprocess, "run", return_value=subprocess.CompletedProcess([], 0)):
            with self.assertRaisesRegex(ValueError, "changed before verification"):
                current.check_files(out, manifest, state)
        self.assertEqual(state["checked"], 1)

    def test_changed_source_during_lean_run_never_gets_a_pass_record(self):
        def change_source(args, **kwargs):
            Path(args[-1]).write_text("another source", encoding="utf-8")
            return subprocess.CompletedProcess(args, 0)

        with patch.object(current, "prepare_lean", return_value=({}, "test", "library")), \
                patch.object(current.subprocess, "run", side_effect=change_source):
            self.cli("--index-only", "--run", expected=1)
        latest = read(self.base / "latest.json")
        out = self.base / latest["release"] / latest["result"]
        self.assertEqual(latest["verification"]["checked"], 0)
        self.assertEqual(latest["verification"]["status"], "incomplete")
        self.assertFalse((out / "passed.jsonl").read_text().strip())

    def test_preparation_uses_proof_only_build_and_versions_cache_key(self):
        with patch.object(current.shutil, "which", return_value=None), \
                patch.object(current.subprocess, "run") as invoke, \
                patch.object(current.subprocess, "check_output", side_effect=[
                    "local/lean\n", "test-compiler-v1\n", "local/lean\n", "test-compiler-v2\n"]):
            env, version, first_key = current.prepare_lean()
            self.assertEqual((env["LEAN_PATH"], version), ("local/lean", "test-compiler-v1"))
            self.assertEqual([Path(c.args[0][0]).name for c in invoke.call_args_list],
                             ["bootstrap-lean.sh", "check.sh"])
            self.assertEqual(invoke.call_args.args[0][-1], "--proofs")
            self.assertTrue(all(c.kwargs["check"] for c in invoke.call_args_list))
            _, _, second_key = current.prepare_lean()
        self.assertNotEqual(first_key, second_key)

    def test_interrupted_index_run_records_no_success(self):
        with patch.object(current, "prepare_lean", return_value=({}, "test", "library")), \
                patch.object(current.subprocess, "run", side_effect=KeyboardInterrupt), \
                self.assertRaises(KeyboardInterrupt):
            self.cli("--index-only", "--run")
        latest = read(self.base / "latest.json")
        self.assertEqual(latest["verification"]["status"], "incomplete")
        self.assertEqual(latest["verification"]["checked"], 0)
        self.assertEqual(latest["verification"]["expected"], 1)

    def test_roundtrip_exact_bytes_and_cache_partition(self):
        sample = self.cli()
        manifest = read(sample / "manifest.json")
        audit = read(sample / "audit.json")
        xml = []
        for item in manifest:
            r = audit["chapters"][item["chapter"]][item["language"]]
            with zipfile.ZipFile(self.raw / r["archive"]) as z:
                xml.append(z.read(r["member"]))
        payload = b"".join(xml)
        def invoke(cmd, **kwargs):
            if "--run" in cmd:
                batch = Path(cmd[-1]).read_text(encoding="utf-8")
                self.assertEqual(batch.count("import HKLaw.SourceText"), 1)
                self.assertEqual(batch.count("IO.print "), len(manifest))
                for row in manifest:
                    self.assertIn(f"IO.print {row['namespace']}.document.xml", batch)
                return subprocess.CompletedProcess(cmd, 0, payload, b"")
            self.assertEqual(Path(cmd[-1]).name, "Index.lean")
            return subprocess.CompletedProcess(cmd, 0, b"")
        with patch.object(current, "prepare_lean", return_value=({}, "test", "lib1")) as prep, \
                patch.object(current.subprocess, "run", side_effect=invoke) as run:
            out = self.cli("--roundtrip")
            state = read(out / "verification.json")
            self.assertEqual((state["checked"], state["xml_verified"], state["xml_bytes"]), (9, 8, len(payload)))
            self.assertEqual(state["status"], "passed")
            self.assertIn(f"{len(payload):,} bytes", (out / "report.md").read_text(encoding="utf-8"))
            self.cli("--roundtrip")
            self.assertEqual(read(out / "verification.json")["reused"], 8)
            self.assertEqual(run.call_count, 3)  # index repeats
            prep.return_value = ({}, "test", "lib2")
            self.cli("--roundtrip")
            self.assertEqual(read(out / "verification.json")["reused"], 0)
            self.cli("--roundtrip", "--recheck")
            self.assertEqual(run.call_count, 7)
            self.assertEqual(read(out / "verification.json")["reused"], 0)

    def test_roundtrip_rejects_wrong_length_order_and_failed_batch(self):
        out = self.cli()
        audit = read(out / "audit.json")
        manifest = read(out / "manifest.json")
        xml = []
        for item in manifest:
            row = audit["chapters"][item["chapter"]][item["language"]]
            with zipfile.ZipFile(self.raw / row["archive"]) as source:
                xml.append(source.read(row["member"]))
        payload = b"".join(xml)
        for i, bad in enumerate((b"", payload[:-1], payload + b"!", b"".join(reversed(xml)))):
            with self.subTest(index=i), patch.object(current, "prepare_lean", return_value=({}, "test", "lib")), \
                    patch.object(current.subprocess, "run", side_effect=[
                        subprocess.CompletedProcess([], 0, b""),
                        subprocess.CompletedProcess([], 0, bad, b"")]):
                self.cli("--roundtrip", expected=1)
                state = read(out / "verification.json")
                self.assertEqual((state["status"], state["xml_verified"]), ("incomplete", 0))
                self.assertFalse((out / "roundtrip.jsonl").read_text(encoding="utf-8").strip())
        with patch.object(current.subprocess, "run", return_value=subprocess.CompletedProcess([], 1, b"", b"error")):
            with self.assertRaisesRegex(ValueError, "rejected"):
                current.check_batch(out, manifest, {})
            self.assertIn("error", (out / "lean-errors.txt").read_text())
        with self.assertRaises(SystemExit):
            current.main(["--roundtrip", "--index-only"])

    def test_roundtrip_defensive_boundaries(self):
        groups = list(current.bundle([{"bytes": 1}] * 35 + [{"bytes": 6 * hkel.MIB}, {"bytes": 1}]))
        self.assertEqual([len(g) for g in groups], [32, 3, 1, 1])
        out = self.cli()
        row = read(out / "manifest.json")[0]
        for changes in ({"namespace": "not.a.module\n#eval unsafe"},
                        {"file": "../untrusted.lean"}, {"lean_sha256": "0" * 64}):
            with self.subTest(changes=changes), patch.object(current.subprocess, "run") as run:
                with self.assertRaises(ValueError):
                    current.check_batch(out, [{**row, **changes}], {})
                run.assert_not_called()

    def test_large_index_blocks_and_invalid_counts(self):
        report = hkel.audit(self.raw, "all")
        row = report["chapters"]["1"]["en"]
        report["chapters"] = {str(i): {"en": row} for i in range(1, 66)}
        report["summary"]["languages"] = {"en": {"documents": 65, "ref_elements": 65 * 11}}
        text = current.lean_index(report)
        self.assertEqual(text.count("  count := 32\n"), 2)
        self.assertIn("  count := 1\n", text)
        self.assertIn("blocks.map Block.count).sum = 65", text)
        report["summary"]["languages"]["en"]["ref_elements"] += 1
        with self.assertRaisesRegex(ValueError, "summary"):
            current.lean_index(report)
        for links in [{"unrecognised": 1}, {"local_unique": -1}, {"no_link": True}]:
            with self.subTest(links=links), self.assertRaises(ValueError):
                current.triple(links)


if __name__ == "__main__":
    unittest.main()
