"""Offline HKeL tests. Synthetic XML, ZIPs and chapter records, no real legal text."""

from __future__ import annotations

import contextlib
import hashlib
import io
import json
import stat
import tempfile
import unittest
import xml.etree.ElementTree as ET
import zipfile
from datetime import datetime
from pathlib import Path
from unittest.mock import patch

from scripts import hkel


def sample_files(lang: str, *, body: str = "", date: str = "2024-01-01") -> dict[str, bytes]:
    archive = f"hkel_c_leg_cap_1_cap_300_{lang}.zip"
    stamp = datetime.fromisoformat(date).strftime("%Y%m%d%H%M%S") if date else "-" * 14
    filename = f"cap_1_{stamp}_{lang}_c.xml"
    title = "Example" if lang == "en" else "示例"
    doc = f"""<ordinance xmlns="urn:fixture" xml:lang="{lang}">
      <main><section id="s1"><num>1</num><ref href="#s2"/>
        <ref idref="s2"/><ref href="/hk/cap1!en"/>{body}</section>
      <section id="s2"><num>2</num></section></main></ordinance>"""
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w") as z:
        z.writestr(zipfile.ZipInfo("cap_1/" + filename), doc.encode())
        z.writestr(zipfile.ZipInfo("cap_1/images/picture.png"), b"ignored")
    digest = hashlib.sha256(buf.getvalue()).hexdigest()
    listing = f"""<Listing xmlns="urn:listing" lang="{lang}" pointOfTime="c"
        UpdateDateTime="2024-01-03T12:03:04+08:00" legislationType="ALL">
      <DataSet><DataResource url="{hkel.BASE}{archive}" sha256="{digest}"/></DataSet>
      <Chapter>
        <CapNo>1</CapNo><ChapterTitle>{title}</ChapterTitle><LegislationType>O</LegislationType>
        <Version>
          <VersionDate isCurrentVersion="true" isPencilMarked="false"
              statusCategory="InEffect" statusCode="1">{date}</VersionDate>
          <DataResourceURL>{hkel.BASE}{archive}</DataResourceURL>
          <FileLocation>cap_1</FileLocation><FileName>{filename}</FileName>
          <Web>https://www.elegislation.gov.hk/hk/cap1!{lang}</Web>
        </Version>
      </Chapter></Listing>"""
    return {archive: buf.getvalue(), hkel.listing_name(lang): listing.encode()}


def full_sample(lang: str) -> dict[str, bytes]:
    """Exercise all four archive groups, both ordinary and exceptional chapter numbers."""
    files = sample_files(lang, body='<ref href="/hk/A101"/>')
    name = hkel.listing_name(lang)
    listing = ET.fromstring(files[name].replace(b' xmlns="urn:listing"', b""))
    for group, number, kind in (
        ("leg_cap_301_cap_600", "374A", "S"),
        ("leg_cap_601_cap_end", "615", "O"),
        ("instruments", "A101", "I"),
    ):
        archive = f"hkel_c_{group}_{lang}.zip"
        stem = "a_101" if kind == "I" else "cap_" + number
        filename = f"{stem}_20240101000000_{lang}_c.xml"
        buf = io.BytesIO()
        with zipfile.ZipFile(buf, "w", compression=zipfile.ZIP_DEFLATED) as z:
            z.writestr(stem + "/" + filename, b'<main><article/><ref href="/hk/cap1"/></main>')
        files[archive] = buf.getvalue()
        digest = hashlib.sha256(files[archive]).hexdigest().upper()
        ET.SubElement(listing.find("DataSet"), "DataResource", url=hkel.BASE + archive, sha256=digest)
        chapter = ET.SubElement(listing, "Chapter")
        ET.SubElement(chapter, "CapNo").text = number
        ET.SubElement(chapter, "LegislationType").text = kind
        ET.SubElement(chapter, "ChapterTitle").text = "Fixture"
        version = ET.SubElement(chapter, "Version")
        ET.SubElement(version, "VersionDate").text = "2024-01-01"
        ET.SubElement(version, "FileName").text = filename
        ET.SubElement(version, "DataResourceURL").text = hkel.BASE + archive
    files[name] = ET.tostring(listing, encoding="utf-8")
    return files


class HKeLTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.directory = Path(temporary.name)
        self.files = {**sample_files("en"), **sample_files("zh-Hant")}
        self.save(self.files)

    def save(self, files):
        for name, contents in files.items():
            (self.directory / name).write_bytes(contents)

    def test_published_archive_metadata(self):
        # Department of Justice via DATA.GOV.HK, rights retained by the HKSAR Government.
        # HK Data Atlas JSON preview captured 2026-12-01, linked in docs/HKEL.md.
        # Only these English resource names and digests are real. No ZIPs are downloaded.
        resources = {
            "hkel_c_leg_cap_1_cap_300_en.zip":
                "5E199F307A577FEFC1BC5B93337C73616025AD495EB6B4BA18D58D910C54FE04",
            "hkel_c_leg_cap_301_cap_600_en.zip":
                "BE5DFFAACF08E4ED4428C857126AB01BA9ACE7F4B4D2D43950283D1426902266",
            "hkel_c_leg_cap_601_cap_end_en.zip":
                "40B9E85FFA05E69C5BF1601B38E22FD43079C553281494FF460304575D64AAD3",
            "hkel_c_instruments_en.zip":
                "51A4D2F38E2D025DF4AE2E96292CAF8E6FE7B93B7EBA7514BF8B8A9D81271B26",
        }
        name = hkel.listing_name("en")
        root = ET.fromstring(full_sample("en")[name])
        dataset = root.find("DataSet")
        dataset.clear()
        for filename, digest in resources.items():
            url = "https://resource.data.one.gov.hk/doj/data/" + filename
            ET.SubElement(dataset, "DataResource", url=url, sha256=digest)
        metadata, _ = hkel.parse_listing(ET.tostring(root), "en")
        self.assertEqual(metadata["archives"], {f: h.lower() for f, h in resources.items()})

    def test_bilingual_report(self):
        report = hkel.audit(self.directory, "1-300")
        self.assertEqual(report["summary"]["paired"], 1)
        self.assertEqual(report["review"], [])
        self.assertEqual(report["chapters"]["1"]["zh-Hant"]["title"], "示例")
        totals = report["summary"]["languages"]["en"]
        self.assertEqual(totals["links"], {"local_unique": 2, "chapter_listed": 1})
        self.assertEqual(totals["structure"], {"section": 2})
        self.assertEqual(totals["ref_elements"], 3)
        self.assertIn("DATA.GOV.HK", report["credit"])
        with self.assertRaisesRegex(ValueError, "Missing listings"):
            hkel.audit(self.directory)  # no implicit downgrade to the one present group

    def test_reference_classification(self):
        doc = b'''<main><section id="s"/><section id="s"/><section xml:id="u"/>
          <ref href="#u"/><ref idref="u" href="#u"/><ref idref="s"/><ref href="#none"/>
          <ref href="https://www.elegislation.gov.hk/hk/cap2A/s9"/>
          <ref href="/hk/A101?x"/><ref href="/hk/cap2A!en"/>
          <ref href="https://elsewhere.example/hk/cap2A"/><ref/></main>'''
        result = hkel.inspect_document(doc, "test.xml", {"2A": {}})
        self.assertEqual(result["links"], {
            "local_unique": 2, "local_ambiguous": 1, "local_missing": 1,
            "chapter_listed": 2, "chapter_unlisted": 1, "other_href": 1, "no_link": 1,
        })
        self.assertEqual(result["chapter_targets"], {"2A": 2, "A101": 1})
        self.assertIn({"code": "duplicate_id", "target": "s", "count": 2}, result["review"])

    def test_fragment_identifiers_and_human_readable_names(self):
        raw = """<main xmlns:xlink="http://www.w3.org/1999/xlink">
          <section id="s2" xml:id="s2" name="sect2" temporalId="v2"/>
          <article xml:id="甲"/>
          <ref href="#s%32"/><ref xlink:href="#%E7%94%B2"/><ref href="#s%32" idref="s2"/>
          <ref href="#sect2"/><ref href="#v2"/><ref idref="v2"/>
          <ref href="#xpointer(//section)"/><ref href="#%FF"/><ref href="#"/>
          </main>""".encode()
        result = hkel.inspect_document(raw, "fragment.xml", {})
        self.assertEqual(result["links"], {
            "local_unique": 3, "named_fragment_unchecked": 2, "other_href": 3,
            "local_missing": 1,
        })
        self.assertEqual(result["review"], [{"code": "local_missing", "target": "v2", "count": 1}])

    def test_external_and_internal_links_on_same_element(self):
        dual = """<ref idref="s2" href="/hk/cap11"/>
          <ref idref="s2" href="https://example.org/other.xml#s1"/>
          <ref idref="absent" href="https://example.org/"/>
          <ref idref="s2" href="#s1"/>"""
        self.save(sample_files("en", body=dual))
        report = hkel.audit(self.directory, "1-300")
        summary = report["summary"]["languages"]["en"]
        self.assertEqual(summary["links"], {
            "local_unique": 4, "chapter_listed": 1, "local_missing": 1, "conflicting_link": 1,
        })
        self.assertEqual(summary["secondary_hrefs"], 3)
        self.assertEqual(sum(summary["links"].values()), summary["ref_elements"])
        self.assertEqual({row["code"] for row in report["review"]}, {"conflicting_link", "local_missing"})

    def test_misleading_paths_and_versioned_chapter_link(self):
        doc = b'''<main>
          <ref href="/hk/cap57!en@2022-01-01T00:00:00?pmc=1"/>
          <ref href="https://www.elegislation.gov.hk/hk/cap132AB!zh-Hant-HK"/>
          <ref href="/hk/cap57BOGUS"/><ref href="https://www.elegislation.gov.hk.example/hk/cap57"/>
          <ref href="/hk/cap57.txt"/><ref href="/hk/A101more"/></main>'''
        result = hkel.inspect_document(doc, "paths.xml", {"57": {}, "132AB": {}})
        self.assertEqual(result["links"], {"chapter_listed": 2, "other_href": 4})
        self.assertEqual(result["review"], [])

    def test_raw_and_main_structure_counts(self):
        additions = """<quotedStructure><section id="inQuote"/></quotedStructure>
          <ref idref="inQuote"/><editorialNote><article/></editorialNote>
          <meta><schedule/></meta><toc><section/></toc><del><annex/></del>"""
        self.save(sample_files("en", body=additions))
        report = hkel.audit(self.directory, "1-300")
        self.assertEqual(report["review"], [])
        row = report["chapters"]["1"]["en"]
        self.assertEqual(row["structure"], {"section": 4, "article": 1, "schedule": 1, "annex": 1})
        self.assertEqual(row["main_structure"], {"section": 2})
        self.assertEqual(row["links"]["local_unique"], 3)  # IDs retain full document scope
        self.assertEqual(row["main_structure"], report["summary"]["languages"]["en"]["main_structure"])
        hidden = b"<document><quotedStructure><main><article/></main></quotedStructure></document>"
        self.assertEqual(hkel.inspect_document(hidden, "hidden.xml", {})["review"][0]["code"], "no_main")

    def test_midnight_and_offset_version_comparison(self):
        self.save(sample_files("zh-Hant", date="2024-01-01T00:00:00+08:00"))
        self.assertEqual(hkel.audit(self.directory, "1-300")["review"], [])
        self.assertTrue(hkel.same_version("2023-12-31T16:00:00Z", "2024-01-01T00:00:00+08:00"))
        self.assertFalse(hkel.same_version("2024-01-01", "2024-01-01T00:00:01+08:00"))
        self.assertFalse(hkel.same_version("2024-01-01T00:00:00Z", "2024-01-01T00:00:00+08:00"))
        self.assertFalse(hkel.same_version("", "2024-01-01"))

    def test_filename_consistency(self):
        row = {"type": "I", "version": "2024-01-01", "filename": "a_101_20240101000000_en_c.xml"}
        self.assertEqual(hkel.filename_issues(row, "A101", "en"), [])
        row["filename"] = "cap_101_20240102000000_zh-Hant_p.xml"
        self.assertEqual(set(hkel.filename_issues(row, "A101", "en")), {
            "filename_chapter_mismatch", "filename_language_mismatch",
            "filename_not_current", "filename_version_mismatch",
        })
        name = hkel.listing_name("en")
        self.save({name: self.files[name].replace(b"2024-01-01", b"2024-01-02")})
        report = hkel.audit(self.directory, "1-300")
        self.assertEqual({row["code"] for row in report["review"]},
                         {"different_version", "filename_version_mismatch"})

    def test_all_groups_and_restricted_scope(self):
        self.save({**full_sample("en"), **full_sample("zh-Hant")})
        result = hkel.audit(self.directory)
        self.assertEqual(result["summary"]["paired"], 4)
        self.assertEqual(result["summary"]["languages"]["en"]["types"], {"O": 2, "S": 1, "I": 1})
        self.assertFalse(result["review"])
        for group, expected, targets in (("instruments", "A101", {"1": 1}),
                                         ("1-300", "1", {"1": 1, "A101": 1})):
            with self.subTest(group=group):
                subset = hkel.audit(self.directory, group)
                self.assertEqual(set(subset["chapters"]), {expected})
                # A link out of the selected group can still be checked against the full list.
                row = subset["chapters"][expected]["en"]
                self.assertEqual(row["chapter_targets"], targets)
                self.assertEqual(row["links"]["chapter_listed"], sum(targets.values()))
                self.assertEqual(row["member_match"], "exact")

    def test_instrument_member_omits_listed_prefix(self):
        # Observed in both DOJ ZIPs on 2026-12-07. The paths contain backslashes.
        for lang in hkel.LANGUAGES:
            files = full_sample(lang)
            listing = hkel.listing_name(lang)
            archive = f"hkel_c_instruments_{lang}.zip"
            name = f"A101_--------------_{lang}_c.xml"
            root = ET.fromstring(files[listing])
            root.find(".//Chapter[CapNo='A101']/Version/FileName").text = "cap_" + name
            buf = io.BytesIO()
            with zipfile.ZipFile(buf, "w") as z:
                z.writestr(f"A101_{lang}_c\\{name}", b"<lawDoc><main><annex/></main></lawDoc>")
            files[archive] = buf.getvalue()
            resource = root.find(f".//DataResource[@url='{hkel.BASE}{archive}']")
            resource.set("sha256", hashlib.sha256(files[archive]).hexdigest())
            files[listing] = ET.tostring(root)
            self.save(files)
        report = hkel.audit(self.directory, "instruments")
        self.assertEqual([issue["code"] for issue in report["review"]], ["filename_without_stamp"] * 2)
        for lang, row in report["chapters"]["A101"].items():
            self.assertEqual(row["member_match"], "instrument_without_cap_prefix")
            self.assertEqual(row["filename"], f"cap_A101_--------------_{lang}_c.xml")
            self.assertEqual(row["member"], f"A101_{lang}_c\\A101_--------------_{lang}_c.xml")
            self.assertEqual(row["main_structure"], {"annex": 1})

    def test_instrument_member_matching_is_narrow_and_unambiguous(self):
        path = self.directory / "hkel_c_instruments_en.zip"
        name = "A118A_20240101000000_en_c.xml"
        listed = "cap_" + name
        def check(entries, *, number="A118A", kind="I", filename=listed, dest=path):
            with zipfile.ZipFile(dest, "w") as z:
                for entry in entries:
                    z.writestr(entry, b"<main/>")
            row = {"filename": filename, "archive": dest.name, "type": kind}
            return hkel.audit_archive(dest, hashlib.sha256(dest.read_bytes()).hexdigest(), {number: row})

        self.assertEqual(check([name])["A118A"]["member_match"], "instrument_without_cap_prefix")
        self.assertEqual(check([listed])["A118A"]["member_match"], "exact")
        with self.assertRaisesRegex(ValueError, "ambiguous XML member"):
            check([name, listed])
        for change in ({"kind": "O"}, {"number": "A118B"}, {"filename": "cap_" + name.lower()},
                       {"filename": listed.replace("en", "zh-Hant")},
                       {"dest": self.directory / "hkel_c_leg_cap_1_cap_300_en.zip"}):
            with self.subTest(change=change), self.assertRaisesRegex(ValueError, "missing or reused"):
                check([change.get("filename", listed).removeprefix("cap_")], **change)

    def test_undated_and_conflicting_sources(self):
        self.save(sample_files("en", date="", body='<ref idref="s1" href="#s2"/>'))
        name = hkel.listing_name("zh-Hant")
        self.save({name: self.files[name].replace(b'isCurrentVersion="true"', b'isCurrentVersion="false"')})
        result = hkel.audit(self.directory, "1-300")
        self.assertEqual({row["code"] for row in result["review"]},
                         {"undated", "non_current", "different_version", "conflicting_link"})

    def test_unpaired_chapters_are_visible(self):
        name = hkel.listing_name("zh-Hant")
        self.save({name: self.files[name].replace(b"<CapNo>1</CapNo>", b"<CapNo>2</CapNo>")})
        result = hkel.audit(self.directory, "1-300")
        self.assertEqual(result["summary"]["paired"], 0)
        self.assertEqual([row["chapter"] for row in result["review"] if row["code"] == "unpaired"],
                         ["1", "2"])

    def test_strict_cli_writes_reproducible_report(self):
        self.save(sample_files("zh-Hant", body='<article/><ref href="#unknown"/>', date="2024-01-02"))
        output = self.directory / "result.json"
        args = ["audit", str(self.directory), "--group", "1-300", "-o", str(output)]
        self.assertEqual(hkel.main(args + ["--strict"]), 1)
        original = output.read_bytes()
        codes = {r["code"] for r in json.loads(original)["review"]}
        self.assertEqual(codes, {"different_version", "different_structure", "local_missing"})
        self.assertEqual(hkel.main(args), 0)
        self.assertEqual(original, output.read_bytes())

    def test_reject_corrupt_archive_before_lookup(self):
        name = "hkel_c_leg_cap_1_cap_300_en.zip"
        self.save({name: self.files[name][:-1]})
        with self.assertRaisesRegex(ValueError, "SHA-256 mismatch"):
            hkel.audit(self.directory, "1-300")

    def test_reject_missing_member(self):
        name = hkel.listing_name("en")
        self.save({name: self.files[name].replace(b"cap_1_2024", b"cap_1_2004")})
        with self.assertRaisesRegex(ValueError, "missing or reused"):
            hkel.audit(self.directory, "1-300")

    def test_reject_invalid_or_external_metadata(self):
        original = self.files[hkel.listing_name("en")]
        for change in (
            (b'sha256="', b'sha256="zzz'),
            (b'lang="en"', b'lang="zh-Hant"'),
            (b'pointOfTime="c"', b'pointOfTime="p"'),
            (b'legislationType="ALL"', b'legislationType="ORD"'),
            (b"<CapNo>", b"<CapNo>2</CapNo><CapNo>"),
            (b"<FileName>", b"<FileName>other.xml</FileName><FileName>"),
            (b"<VersionDate ", b"<VersionDate>2000-01-01</VersionDate><VersionDate "),
            (b"resource.data.one.gov.hk", b"local.example"),
            (b"leg_cap_1_cap_300", b"../../outside"),
        ):
            with self.subTest(change=change), self.assertRaises(ValueError):
                hkel.parse_listing(original.replace(*change), "en")

    def test_reject_bad_xml(self):
        for raw in (b"<!DOCTYPE foo><foo/>", b"<foo>\xff</foo>", b"<bad>", b"<\0a\0/\0>\0"):
            with self.subTest(raw=raw), self.assertRaises(ValueError):
                hkel.parse_xml(raw, "test.xml")

    def test_archive_safety(self):
        symlink = zipfile.ZipInfo("file.xml")
        symlink.external_attr = stat.S_IFLNK << 16
        for entries in (["../x"], ["dir\\..\\file"], ["/tmp/test"], ["C:/test"],
                        [symlink], ["a/foo.xml", "b/foo.xml"]):
            with self.subTest(entries=entries), zipfile.ZipFile(io.BytesIO(), "w") as z:
                for entry in entries:
                    z.writestr(entry, b"x")
                with self.assertRaises(ValueError):
                    hkel.xml_members(z)
        for cap in ("MAX_XML", "MAX_MEMBERS", "MAX_INFLATED"):
            with self.subTest(cap=cap), patch.object(hkel, cap, 1), self.assertRaises(ValueError):
                hkel.audit(self.directory, "1-300")

    def test_staged_download(self):
        destination = self.directory / "snapshot"
        with patch("urllib.request.build_opener") as build:
            def response(url, timeout):
                self.assertTrue(url.startswith(hkel.BASE))
                return io.BytesIO(self.files[url.removeprefix(hkel.BASE)])

            build.return_value.open.side_effect = response
            hkel.fetch(destination, "1-300")
            self.assertEqual(hkel.audit(destination, "1-300"), hkel.audit(self.directory, "1-300"))
            with self.assertRaisesRegex(ValueError, "exists"):
                hkel.fetch(destination, "1-300")
            self.files["hkel_c_leg_cap_1_cap_300_zh-Hant.zip"] = b"bad"
            failed = self.directory / "failed"
            with self.assertRaisesRegex(ValueError, "SHA-256 mismatch"):
                hkel.fetch(failed, "1-300")
            self.assertFalse(failed.exists())

    def test_input_error_exit_code(self):
        with contextlib.redirect_stderr(io.StringIO()), self.assertRaises(SystemExit) as stop:
            hkel.main(["audit", str(self.directory / "missing")])
        self.assertEqual(stop.exception.code, 2)


class ResumableTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        self.destination = self.root / "raw"
        self.cache = self.root / "raw.part"
        self.files = {**sample_files("en"), **sample_files("zh-Hant")}
        self.lists = [hkel.listing_name(lang) for lang in hkel.LANGUAGES]
        self.en, self.zh = [next(iter(hkel.archive_names(lang, "1-300"))) for lang in hkel.LANGUAGES]
        self.requests = []
        self.progress = io.StringIO()
        stderr = patch("sys.stderr", self.progress)
        stderr.start()
        self.addCleanup(stderr.stop)
        fake = patch("urllib.request.build_opener")
        self.opener = fake.start()
        self.addCleanup(fake.stop)
        self.opener.return_value.open.side_effect = self.response

    def response(self, url, timeout):
        self.assertTrue(url.startswith(hkel.BASE))
        self.assertGreater(timeout, 0)
        name = url.removeprefix(hkel.BASE)
        self.requests.append(name)
        return io.BytesIO(self.files[name])

    def run_fetch(self):
        hkel.fetch_resumable(self.destination, "1-300")

    def test_interrupt_then_resume_refreshes_both_lists(self):
        class Interrupted(io.BytesIO):
            def read(self, size):
                if self.tell():
                    raise OSError("interrupted transfer")
                return super().read(5)

        def interrupt(url, timeout):
            normal = self.response(url, timeout)
            return Interrupted(normal.getvalue()) if url.endswith(self.zh) else normal

        self.opener.return_value.open.side_effect = interrupt
        with self.assertRaisesRegex(OSError, "interrupted transfer"):
            self.run_fetch()
        self.assertEqual(self.requests, self.lists + [self.en, self.zh])
        self.assertFalse(self.destination.exists())
        self.assertEqual(list(self.cache.iterdir()), [self.cache / self.en])
        self.assertEqual((self.cache / self.en).read_bytes(), self.files[self.en])
        self.files[self.lists[0]] = self.files[self.lists[0]].replace(b"12:03:04", b"13:03:04")
        self.opener.return_value.open.side_effect = self.response
        self.requests.clear()
        self.run_fetch()
        self.assertEqual(self.requests, self.lists + [self.zh])
        self.assertFalse(self.cache.exists())
        self.assertIn("reused cache", self.progress.getvalue())
        self.assertIn("Published", self.progress.getvalue())
        report = hkel.audit(self.destination, "1-300")
        self.assertIn("13:03:04", report["sources"]["en"]["generated_at"])
        self.assertFalse(report["review"])
        for call in self.opener.call_args_list:
            self.assertEqual(call.args, (hkel.NoRedirect,))

    def test_new_release_invalidates_cache_and_corrupt_download_stays_private(self):
        self.cache.mkdir()
        stale = self.files[self.en]
        (self.cache / self.en).write_bytes(stale)
        self.files.update(sample_files("en", body="<section/>"))
        good = self.files[self.en]
        self.files[self.en] = good[:-1]
        with self.assertRaisesRegex(ValueError, "SHA-256 mismatch"):
            self.run_fetch()
        self.assertFalse(self.destination.exists())
        self.assertEqual((self.cache / self.en).read_bytes(), stale)
        self.files[self.en] = good
        self.requests.clear()
        self.run_fetch()
        self.assertEqual(self.requests, self.lists + [self.en, self.zh])
        self.assertEqual((self.destination / self.en).read_bytes(), good)

    def test_reuse_from_prior_is_independent_and_hash_checked(self):
        prior = self.root / "previous"
        prior.mkdir()
        for name, raw in self.files.items():
            (prior / name).write_bytes(raw)
        self.files.update(sample_files("zh-Hant", date="2024-03-01"))
        with contextlib.redirect_stdout(io.StringIO()) as out:
            self.assertEqual(hkel.main(["fetch", str(self.destination), "--group", "1-300",
                                        "--reuse-from", str(prior)]), 0)
        self.assertEqual(out.getvalue(), "")
        self.assertEqual(self.requests, self.lists + [self.zh])
        self.assertIn("reused prior snapshot", self.progress.getvalue())
        self.assertFalse((self.destination / self.en).samefile(prior / self.en))
        self.assertNotEqual((self.destination / self.zh).read_bytes(), (prior / self.zh).read_bytes())
        self.assertEqual(hkel.audit(prior, "1-300")["review"], [])
        with self.assertRaisesRegex(ValueError, "exists"):
            self.run_fetch()
        self.assertEqual(self.requests, self.lists + [self.zh])

    def test_preserves_unrelated_files_and_works_without_hard_links(self):
        self.cache.mkdir()
        (self.cache / self.en).write_bytes(self.files[self.en])
        unrelated = ["notes.txt", "other.zip", "hkel_c_instruments_en.zip", self.lists[0]]
        for name in unrelated:
            (self.cache / name).write_bytes(b"preserve")
        with patch.object(Path, "hardlink_to", side_effect=OSError("no hard links")):
            self.assertEqual(hkel.main(["fetch", str(self.destination), "--group", "1-300",
                                        "--resume"]), 0)
        self.assertEqual(self.requests, self.lists + [self.zh])
        self.assertEqual({p.name for p in self.cache.iterdir()}, set(unrelated))
        self.assertTrue(all((self.cache / name).read_bytes() == b"preserve" for name in unrelated))
        self.assertEqual({p.name for p in self.destination.iterdir()}, set(self.files))

    def test_bad_second_listing_stops_before_zip_access(self):
        self.files[self.lists[1]] = b"<wrong/>"
        with self.assertRaisesRegex(ValueError, "Listing"):
            self.run_fetch()
        self.assertEqual(self.requests, self.lists)
        self.assertFalse(self.destination.exists())

    def test_refuses_symlinks_and_shared_cache_as_prior(self):
        victim = self.root / "victim"
        victim.mkdir()
        try:
            self.cache.symlink_to(victim, target_is_directory=True)
        except OSError:
            self.skipTest("symlinks unavailable")
        with self.assertRaisesRegex(ValueError, "cache directory"):
            self.run_fetch()
        self.assertFalse(self.requests)
        self.cache.unlink()
        self.cache.mkdir()
        with self.assertRaisesRegex(ValueError, "separate"):
            hkel.fetch_resumable(self.destination, "1-300", reuse_from=self.cache)
        (victim / self.en).write_bytes(self.files[self.en])
        (self.cache / self.en).symlink_to(victim / self.en)
        with self.assertRaisesRegex(ValueError, "regular ZIP"):
            self.run_fetch()
        self.assertTrue((self.cache / self.en).is_symlink())
        self.assertEqual((victim / self.en).read_bytes(), self.files[self.en])

    def test_all_groups_and_late_destination_collision(self):
        self.files = {**full_sample("en"), **full_sample("zh-Hant")}

        def collide(url, timeout):
            if len(self.requests) == len(self.files) - 1:
                self.destination.mkdir()
                (self.destination / "mine").touch()
            return self.response(url, timeout)

        self.opener.return_value.open.side_effect = collide
        with self.assertRaisesRegex(ValueError, "appeared"):
            hkel.fetch_resumable(self.destination)
        self.assertEqual({p.name for p in self.destination.iterdir()}, {"mine"})
        self.assertEqual(len(list(self.cache.glob("*.zip"))), 8)
        self.destination.rename(self.root / "elsewhere")
        self.opener.return_value.open.side_effect = self.response
        self.requests.clear()
        hkel.fetch_resumable(self.destination)
        self.assertEqual(self.requests, self.lists)
        self.assertFalse(self.cache.exists())
        self.assertEqual(hkel.audit(self.destination)["summary"]["paired"], 4)


def json_catalogue(lang: str, files: dict[str, bytes]) -> dict:
    """Use the December 2026 DataSet, Version and field spelling with synthetic records."""
    root = ET.fromstring(files[hkel.listing_name(lang)])
    result = {"UpdatedDateTime": root.get("UpdateDateTime"), "lang": lang, "pointOfTime": "c",
              "legislationType": "ALL", "DataSet": [], "Chapter": []}
    for item in root.findall(".//{*}DataResource"):
        size = len(files[item.get("url").removeprefix(hkel.BASE)])
        result["DataSet"].append({"DataResource": {**item.attrib, "fileSize": size}})
    title_key = "ChapterTitleEnglish" if lang == "en" else "ChapterTitleTraditionalChinese"
    for chapter in root.findall("{*}Chapter"):
        version = chapter.find("{*}Version")
        date = version.find("{*}VersionDate")
        attrs = dict(date.attrib)
        for field in ("isCurrentVersion", "isPencilMarked"):
            if field in attrs:
                attrs[field] = attrs[field] == "true"
        result["Chapter"].append({
            "CapNo": chapter.findtext("{*}CapNo"), title_key: chapter.findtext("{*}ChapterTitle"),
            "LegislationType": chapter.findtext("{*}LegislationType"),
            "PrincipalOrdinance": chapter.findtext("{*}PrincipalOrdinance"),
            "Version": [{
                "VersionDate": {**attrs, "value": date.text},
                "DataResourceUrl": version.findtext("{*}DataResourceURL"),
                "FileLocation": version.findtext("{*}FileLocation"),
                "FileName": version.findtext("{*}FileName"), "Web": version.findtext("{*}Web"),
            }],
        })
    return result


class JSONListingTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)

    def save_json(self, lang, data):
        obj = json_catalogue(lang, data)
        raw = json.dumps(obj, ensure_ascii=False).encode()
        (self.root / hkel.json_listing_name(lang)).write_bytes(raw)
        for name, contents in data.items():
            if name.endswith(".zip"):
                (self.root / name).write_bytes(contents)
        return raw

    def test_json_bilingual_audit_all_groups_and_subset(self):
        for lang in hkel.LANGUAGES:
            data = full_sample(lang)
            raw = self.save_json(lang, data)
            meta, chapters = hkel.read_catalogue(self.root, lang, "all")
            xml_meta, xml_chapters = hkel.parse_listing(data[hkel.listing_name(lang)], lang)
            self.assertEqual(chapters, xml_chapters)
            self.assertEqual(meta["archives"], xml_meta["archives"])
            self.assertEqual(meta["generated_at"], xml_meta["generated_at"])
            self.assertEqual(meta["file_size"], {k: len(data[k]) for k in meta["archives"]})
            self.assertEqual(meta["url"], hkel.BASE + hkel.json_listing_name(lang))
            self.assertEqual(meta["sha256"], hashlib.sha256(raw).hexdigest())
        result = hkel.audit(self.root)
        self.assertEqual(result["summary"]["paired"], 4)
        self.assertEqual(result["review"], [])
        self.assertEqual(result["chapters"]["1"]["zh-Hant"]["title"], "示例")
        subset = hkel.audit(self.root, "instruments")
        for lang, source in subset["sources"].items():
            self.assertEqual(set(source["file_size"]), hkel.archive_names(lang, "instruments"))
            self.assertEqual(subset["chapters"]["A101"][lang]["links"], {"chapter_listed": 1})

    def test_repealed_and_undated_entries_remain_visible(self):
        for lang in hkel.LANGUAGES:
            sample = sample_files(lang, date="")
            js = json_catalogue(lang, sample)
            row = js["Chapter"][0]
            row["CapNo"] = 1
            row["PrincipalOrdinance"] = 1
            version = row["Version"][0]
            version["FileLocation"] = {"hasImage": False, "value": "cap_1"}
            version["VersionDate"].update(statusCode=17, statusCategory="NoLongerInEffect")
            for name, contents in sample.items():
                if name.endswith(".zip"):
                    (self.root / name).write_bytes(contents)
            (self.root / hkel.json_listing_name(lang)).write_bytes(
                json.dumps(js).encode("utf-8-sig"))
        report = hkel.audit(self.root, "1-300")
        for record in report["chapters"]["1"].values():
            self.assertEqual(record["current"], "true")
            self.assertEqual(record["status"], "NoLongerInEffect")
            self.assertEqual(record["status_code"], "17")
            self.assertEqual(record["pencil_marked"], "false")
            self.assertEqual(record["version"], "")
            self.assertEqual(record["location"], "cap_1")
            self.assertEqual(record["principal"], "1")
        self.assertEqual([issue["code"] for issue in report["review"]], ["undated", "undated"])

    def test_official_instrument_paths_and_file_conventions(self):
        # Observed identifiers from the Department of Justice 7 Dec 2026 English listing.
        numbers = ["A118A", "A118B", "A217A", "A305A", "A305B", "A305C", "A602"]
        root = json_catalogue("en", full_sample("en"))
        root["Chapter"] = []
        for number in numbers:
            stamp = "-" * 14 if number.startswith("A118") else "20231124000000"
            root["Chapter"].append({
                "CapNo": number, "LegislationType": "I", "ChapterTitleEnglish": "Example",
                "PrincipalOrdinance": number.rstrip("ABC"),
                "Version": [{
                    "VersionDate": {"isCurrentVersion": True, "isPencilMarked": False,
                                    "statusCategory": "InEffect", "statusCode": "1",
                                    "value": "2023-11-24T00:00:00"},
                    "DataResourceUrl": hkel.BASE + "hkel_c_instruments_en.zip",
                    "FileLocation": f"cap_{number}_en_c",
                    "FileName": f"cap_{number}_{stamp}_en_c.xml",
                    "Web": f"https://www.elegislation.gov.hk/hk/{number}!en",
                }],
            })
        _, chapters = hkel.parse_json_listing(json.dumps(root).encode(), "en")
        self.assertEqual(list(chapters), numbers)
        refs = "".join(f'<ref href="{v["url"]}"/>' for v in chapters.values())
        result = hkel.inspect_document(f"<main>{refs}</main>".encode(), "sample.xml", chapters)
        self.assertEqual(result["links"], {"chapter_listed": len(numbers)})
        self.assertEqual(result["chapter_targets"], {n: 1 for n in numbers})
        for number, row in chapters.items():
            expected = ["filename_without_stamp"] if number.startswith("A118") else []
            self.assertEqual(hkel.filename_issues(row, number, "en"), expected)

    def test_filename_placeholder_does_not_erase_a_real_version_date(self):
        for lang in hkel.LANGUAGES:
            raw = self.save_json(lang, sample_files(lang, date=""))
            root = json.loads(raw)
            root["Chapter"][0]["Version"][0]["VersionDate"]["value"] = "2021-03-31T00:00:00"
            (self.root / hkel.json_listing_name(lang)).write_text(json.dumps(root), encoding="utf-8")
        report = hkel.audit(self.root, "1-300")
        self.assertEqual([issue["code"] for issue in report["review"]], ["filename_without_stamp"] * 2)
        self.assertEqual(report["chapters"]["1"]["en"]["version"], "2021-03-31T00:00:00")

    def test_xml_is_preferred_and_a_broken_listing_is_not_bypassed(self):
        sample = sample_files("en")
        self.save_json("en", sample)
        xml = self.root / hkel.listing_name("en")
        xml.write_bytes(sample[xml.name])
        metadata, _ = hkel.read_catalogue(self.root, "en", "1-300")
        self.assertEqual(metadata["url"], hkel.BASE + xml.name)
        xml.write_bytes(b"<broken>")
        with self.assertRaisesRegex(ValueError, "invalid UTF-8 XML"):
            hkel.read_catalogue(self.root, "en", "1-300")

    def test_duplicate_fields_and_invalid_data_rejected(self):
        sample = json_catalogue("en", sample_files("en"))
        for raw in (b"{", b"[]", b'{"lang":"en","lang":"tc"}', b"\xff"):
            with self.subTest(raw=raw), self.assertRaises(ValueError):
                hkel.parse_json_listing(raw, "en")
        for change in [
            lambda d: d.update(lang="zh-Hant"),
            lambda d: d.update(pointOfTime="p"),
            lambda d: d.update(legislationType="ORD"),
            lambda d: d.update(DataSet=[{}]),
            lambda d: d["DataSet"][0]["DataResource"].update(sha256="bad"),
            lambda d: d["DataSet"][0]["DataResource"].update(fileSize=-1),
            lambda d: d["DataSet"][0]["DataResource"].update(url="https://example.org/evil.zip"),
            lambda d: d["Chapter"].append(d["Chapter"][0]),
            lambda d: d["Chapter"][0].update(LegislationType="unknown"),
            lambda d: d["Chapter"][0].update(Version=[]),
            lambda d: d["Chapter"][0]["Version"][0].update(DataResourceUrl="https://example.org/"),
            lambda d: d["Chapter"][0]["Version"][0].update(VersionDate=None),
            lambda d: d["Chapter"][0]["Version"][0].update(DataResourceURL="duplicate"),
        ]:
            data = json.loads(json.dumps(sample))
            change(data)
            with self.subTest(data=data), self.assertRaises(ValueError):
                hkel.parse_json_listing(json.dumps(data).encode(), "en")
        with patch.object(hkel, "MAX_LIST", 10), self.assertRaisesRegex(ValueError, "size limit"):
            hkel.parse_json_listing(json.dumps(sample).encode(), "en")
