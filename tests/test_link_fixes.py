"""Only the named href on an in-memory trial copy may change."""

from copy import deepcopy
from dataclasses import replace
import hashlib
import os
from pathlib import Path
import unittest
import xml.etree.ElementTree as ET

from scripts import link_fixes as links


def fixture(case):
    documents = {}
    for i, lang in enumerate(links.LANG):
        href = case.old if lang == case.language else case.new
        ref = f'<ref href="{href}">{case.labels[i]}</ref>'
        if case.chapter == "112":
            name = ("WhollyOwnedSubsidiary", "全資附屬公司")[i]
            source = (f'<section status="operational"><num>14A.</num>'
                      f'<subsection temporalId="s14A_4"><num>(4)</num>'
                      f'<def name="{name}">{ref} 357(3)</def></subsection></section>')
            target = ('<section status="operational"><num>357.</num>'
                      '<subsection temporalId="s357_3"><num>(3)</num>'
                      f'{links.TARGET_WORDS["622"][i]}</subsection></section>')
        elif case.chapter == "117":
            source = ('<section status="operational"><num>29B.</num>'
                      '<subsection><num>(11)</num><paragraph temporalId="s29B_11_a">'
                      f'<num>(a)</num><content>{links.TARGET_WORDS["177"][i]} {ref}</content>'
                      '</paragraph></subsection></section>')
            target = ('<section temporalId="s1" status="operational"><num>1.</num>'
                      f'{links.TARGET_WORDS["177"][i]}</section>')
        else:
            label = links.TARGET_WORDS["594B"][i]
            source = (f'<schedule temporalId="sch2A" status="operational"><num>{label}</num>'
                      f'<note>[{ref}]</note></schedule>'
                      f'<section temporalId="s4D" status="operational"><num>4D.</num>{label}</section>')
            target = source
        for cap, body in ((case.chapter, source), (case.target, target)):
            documents[cap, lang] = ET.fromstring(
                f'<doc><main>{body}<ref href="{case.old}">unrelated</ref></main></doc>')
    text = "".join(documents[case.chapter, case.language].itertext())
    return replace(case, text_sha256=links.current.text_hash(text)), documents


class LinkTests(unittest.TestCase):
    def test_three_in_memory_trials_preserve_all_originals(self):
        for case in links.CASES:
            with self.subTest(case=case.chapter):
                c, docs = fixture(case)
                before = {k: ET.tostring(v) for k, v in docs.items()}
                links.review_copy(c, docs)
                self.assertEqual(before, {k: ET.tostring(v) for k, v in docs.items()})

    def test_missing_or_duplicate_anchor(self):
        for action in ("remove", "double"):
            c, docs = fixture(links.CASES[2])
            main = docs[c.chapter, "en"].find("main")
            node = main.find("schedule")
            if action == "remove":
                main.remove(node)
            else:
                main.append(deepcopy(node))
            with self.assertRaises(ValueError):
                links.review_copy(c, docs)

    def test_other_label_or_parent_or_extra_destination_rejected(self):
        for action in ("label", "definition", "duplicate", "second_uri", "already_changed"):
            c, docs = fixture(links.CASES[0])
            container = docs[c.chapter, "en"].find(".//def")
            ref = container.find("ref")
            if action == "label":
                ref.text = "Cap. 32"
            elif action == "definition":
                container.set("name", "SomethingElse")
            elif action == "duplicate":
                container.append(deepcopy(ref))
            elif action == "second_uri":
                ref.set(links.hkel.XLINK + "href", c.old)
            else:
                ref.set("href", c.new)
            with self.subTest(action=action), self.assertRaises(ValueError):
                links.review_copy(c, docs)

    def test_wrong_parallel_link_or_target(self):
        for action in ("wrong_parallel", "disabled", "number", "content"):
            c, docs = fixture(links.CASES[1])
            target = docs[c.target, "zh-Hant"].find(".//section")
            if action == "wrong_parallel":
                docs[c.chapter, "en"].find(".//content/ref").set("href", c.old)
            elif action == "disabled":
                target.set("status", "repealed")
            elif action == "number":
                target.find("num").text = "2."
            else:
                target.find("num").tail = "another instrument"
            with self.subTest(action=action), self.assertRaises(ValueError):
                links.review_copy(c, docs)

    def test_extra_changes_detected_even_with_expected_href(self):
        for action in ("text", "tail", "attribute", "shape", "missing_edit"):
            c, docs = fixture(links.CASES[2])
            src = docs[c.chapter, c.language]
            trial = deepcopy(src)
            ref = links.reference(src, c, c.language)
            edit = links.reference(trial, c, c.language)
            if action != "missing_edit":
                edit.set("href", c.new)
            if action == "text":
                edit.text = "4"
            elif action == "tail":
                edit.tail = ""
            elif action == "attribute":
                trial.find("main/ref").set("href", c.new)
            elif action == "shape":
                trial.append(ET.Element("extra"))
            with self.subTest(action=action), self.assertRaises(ValueError):
                links.compare_trees(src, trial, ref, c)

    def test_dates_languages_chapters_and_bytes(self):
        raw = (b'<doc xml:lang="en"><meta><docNumber>112</docNumber>'
               b'<identifier>/hk/cap112!en</identifier><date>2026-11-13</date></meta>'
               b'<main xml:lang="en"/></doc>')
        row = dict(chapter="112", version="2026-11-13T00:00:00", language="en",
                   bytes=len(raw), sha256=hashlib.sha256(raw).hexdigest())
        links.validate_xml(raw, row)
        for key, value in (("version", "2026-11-14"), ("language", "zh-Hant"),
                           ("chapter", "117"), ("sha256", "a" * 64), ("bytes", len(raw) - 1)):
            with self.subTest(key=key), self.assertRaises(ValueError):
                links.validate_xml(raw, {**row, key: value})

    def test_frozen_record_and_optional_replay(self):
        meta, editions = links.frozen_inputs()
        self.assertEqual(links.release.dumps(links.evidence(editions)),
                         links.REPORT.read_text(encoding="utf-8"))
        if directory := os.environ.get("HKLAW_LINK_RELEASE"):
            links.replay(Path(directory), meta, editions)


if __name__ == "__main__":
    unittest.main()
