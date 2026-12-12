"""Adversarial snippets are synthetic. No full legislation is bundled."""
import json
import unittest
from scripts import companies as co


def snapshot():
    return json.loads(co.ARCHIVE.read_text(encoding="utf-8"))


class ExtractionTests(unittest.TestCase):
    def test_numbers_not_subsections(self):
        self.assertEqual(co.mentions(
            "Sections 111(1)(a), (3) and 153A(4) of the predecessor Ordinance", "en"),
            ["111", "153A"])
        self.assertEqual(co.mentions("《前身條例》第111（1）（a）、(3)及153A(4)條", "tc"),
                         ["111", "153A"])

    def test_local_section_is_not_automatically_historical(self):
        for lang, text in [
            ("en", "section 291 and section 50 of this Ordinance or the predecessor Ordinance"),
            ("tc", "第291條及第50條或《前身條例》第III部"),
            ("en", "A section 3(1) form for the register under the predecessor Ordinance")]:
            self.assertEqual(co.mentions(text, lang), [])

    def test_fixed_is_narrower(self):
        text = ("Section 2 of the predecessor Ordinance and section 32A of the "
                "pre-amended predecessor Ordinance.")
        self.assertEqual(co.mentions(text, "en"), ["2", "32A"])
        self.assertEqual(co.mentions(text, "en", fixed_only=True), ["32A"])
        self.assertEqual(co.mentions("修訂前的《前身條例》第32A條", "tc", fixed_only=True), ["32A"])

    def test_766_shared_qualifier(self):
        text = ("Filed under section 91(6), or on which the order was made under section "
                "91A(1), of the predecessor Ordinance")
        self.assertEqual(co.mentions(text, "en"), ["91", "91A"])
        self.assertEqual(co.shared_qualifiers(text, "en"), ["91"])
        self.assertEqual(co.mentions(text, "en", fixed_only=True), [])
        self.assertEqual(co.mentions(text.replace("the order", "a request"), "en"), ["91A"])

    def test_independent_language_normalization(self):
        self.assertEqual(co.mentions(
            "section 99 of Cap 622 - Companies Ordinance 75\nthe predecessor Ordinance", "en"), ["99"])
        self.assertEqual(co.mentions("《前身條例》第 99 \n第 622 章 - 《公司條例》75\n 條", "tc"), ["99"])

    def test_markers_are_not_a_complete_in_force_status(self):
        self.assertEqual(co.remark("Remarks: Not yet in operation", "en"), "whole")
        self.assertEqual(co.remark("A subsection is not yet in operation", "en"), "partial")
        self.assertEqual(co.remark("附註：尚未實施", "tc"), "whole")
        self.assertEqual(co.remark("第(3)款尚未實施", "tc"), "partial")
        self.assertEqual(co.remark("2014", "en"), "unmarked")

    def test_combined_rendering_and_schedule_boundary(self):
        sample = "<html>" + "".join(
            f"<p>{heading} {i} test body contents</p>"
            for heading, ending in [("Section:", "Schedule:"), ("條：", "附表：")]
            for i in range(1, 922)) + "</html>"
        with self.assertRaises(ValueError):
            co.from_html(sample)
        sample = sample.replace("<p>條： 1 ", "<p>Schedule: 1 section 4 of the predecessor Ordinance</p><p>條： 1 ")
        sample = sample.replace("</html>", "<p>附表： 1 《前身條例》第4條</p></html>")
        result = co.audit(co.from_html(sample))
        self.assertEqual(result["sections"], 921)
        self.assertEqual(result["en"]["number_occurrences"], 0)
        self.assertFalse(result["review"])
        with self.assertRaises(ValueError):
            co.from_html(sample.replace("Section: 33 ", "Section: 34 "))


class ProjectionTests(unittest.TestCase):
    def test_published_counts(self):
        result = co.audit(snapshot())
        self.assertEqual(result["review"], [])
        for language in ["en", "tc"]:
            row = result[language]
            self.assertEqual(row["source_sections"], 47)
            self.assertEqual(row["number_occurrences"], 97)
            self.assertEqual(row["distinct_numbers"], 44)
            self.assertEqual(row["distinct_pairs"], 69)
            self.assertEqual(row["pre_amended"], {453: ["153"], 454: ["153A"]})
            self.assertEqual(len(row["not_yet_in_operation"]["whole"]), 15)
            self.assertEqual(len(row["not_yet_in_operation"]["partial"]), 7)
        self.assertEqual(result["en"]["shared_qualifier"], {766: ["291"]})
        self.assertEqual(result["tc"]["shared_qualifier"], {})

    def test_material_examples(self):
        sections = snapshot()["sections"]
        for lang in ["en", "tc"]:
            self.assertEqual(sections[368][lang]["predecessor"], ["111", "111", "122"])
            self.assertEqual(sections[765][lang]["predecessor"], ["291", "291A"])
            self.assertEqual(sections[913][lang]["predecessor"], ["304"])
            self.assertEqual(sections[920][lang]["predecessor"], [])

    def test_unique_pair_comparison_also_catches_multiplicity(self):
        data = snapshot()
        data["sections"][368]["en"]["predecessor"].pop(0)
        result = co.audit(data)
        self.assertEqual(len(result["review"]), 1)
        self.assertEqual(result["review"][0]["section"], 369)
        self.assertEqual(result["en"]["distinct_pairs"], result["tc"]["distinct_pairs"])

    def test_lost_data_is_rejected(self):
        for change in [
            lambda s: s.update(edition="2026"),
            lambda s: s["sections"].pop(),
            lambda s: s["sections"][0]["tc"].update(remark="in force"),
            lambda s: s["sections"][0]["tc"].update(predecessor=["123?"]),
            lambda s: s["sections"][0]["tc"].update(pre_amended=["123"]),
            lambda s: s["sections"][0]["tc"].update(sha256="missing")
        ]:
            data = snapshot()
            change(data)
            with self.assertRaises(ValueError):
                co.audit(data)
