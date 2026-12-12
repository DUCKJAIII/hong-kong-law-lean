"""Offline extraction, reconciliation and editorial coverage tests for the Basic Law."""

from __future__ import annotations

import csv
import io
import json
import tempfile
import unittest
from collections import Counter
from pathlib import Path
from unittest.mock import patch

from scripts import basic_law as law


DATA = Path(__file__).resolve().parents[1] / "data"
CHAPTER_ENDS = (0, 11, 23, 42, 104, 135, 149, 157, 159, 160)


def snapshot():
    return json.loads((DATA / "basic_law.json").read_text(encoding="utf-8"))


def expanded(text, lang, article):
    return [dest for token in law.tokens(text, lang) for dest in law.targets(token, lang, article)]


class TextTests(unittest.TestCase):
    def test_html_excludes_navigation_scripts_and_notes(self):
        source = """<html><header>Article 2</header><nav><h2>Article 7</h2></nav>
            <h2>Article&nbsp;<b>160</b></h2><p>See <span>Article 8</span>.</p>
            <script>Article 9</script><style>Article 10</style>
            <template><h2>Article 4</h2></template><p>More text.</p>
            <p>Notes:</p><p>Article 90 is discussed here.</p>
            <footer>Article 22</footer></html>"""
        self.assertEqual(law.articles(source, "en", 9), {160: "See Article 8. More text."})

    def test_note_variants_keep_the_last_body(self):
        for lang, heading, markers in (
            ("en", "Article 160", ("Note:", "Notes ：", "NOTES", "Index of Basic Law Prev Next",
                                  "【2†Next】")),
            ("tc", "第一百六十條", ("註：", "註 :", "註", "基本法主頁 下一頁", "【1†上一頁】")),
        ):
            for marker in markers:
                with self.subTest(marker=marker):
                    page = f"## {heading}\n\n#Body text.\n* * *\n{marker}\nSee Article 10, 第十條."
                    self.assertEqual(law.articles(page, lang, 9), {160: "#Body text."})

    def test_numbered_display_lists_match_html(self):
        rendered = "## Article 160\n1. First category (4).\n2. Second."
        markup = "<h2>Article 160</h2><ol><li>First category (4).</li><li>Second.</li></ol>"
        text = law.articles(rendered, "en", 9)
        self.assertEqual(text, law.articles(markup, "en", 9))
        self.assertIn("(4)", text[160])

    def test_chapter_and_language_are_checked_first(self):
        for lang, chapter in (("en", 0), ("en", 10), ("sc", 9)):
            with self.subTest(lang=lang, chapter=chapter), self.assertRaises(ValueError):
                law.articles("第一百六十條\n正文", lang, chapter)

    def test_invalid_article_sequences(self):
        for page in (
            "Article 158\none",                                      # missing
            "Article 159\ntwo\nArticle 158\none",                     # reversed
            "Article 158\none\nArticle 158\none\nArticle 159\ntwo",   # duplicate
            "Article 158\n* * *\nArticle 159\ntwo",                   # empty
            "Article 158\none\nArticle 159\n#*…",                     # only symbols
            "Article 158\none\nNote:\nArticle 159\ntwo",              # premature footer
            "Article 158\none\nArticle 159\ntwo\nArticle 160\nthree", # outside chapter
        ):
            with self.subTest(page=page), self.assertRaises(ValueError):
                law.articles(page, "en", 8)

    def test_chinese_numerals(self):
        for n, token in ((1, "一"), (10, "十"), (39, "三十九"), (101, "一百零一"),
                         (110, "一百一十"), (160, "一百六十")):
            self.assertEqual(law.chinese(n), token)
        for n in range(1, 161):
            self.assertEqual(law.decode_number(law.chinese(n)), n)
        self.assertEqual(law.decode_number("一百〇一"), 101)
        for bad in ("", "十十", "一百零", "一百一", "１６０"):
            with self.subTest(bad=bad), self.assertRaises(ValueError):
                law.decode_number(bad)

    def test_digest_is_of_the_normalized_body(self):
        self.assertEqual(law.digest("e\u0301* 甲， 12"), law.digest("é甲12"))
        self.assertNotEqual(law.digest("甲 12"), law.digest("甲 21"))
        self.assertNotEqual(law.digest("a"), law.digest("A"))

    def test_fetch_rejects_invalid_pages_before_saving(self):
        good = "https://www.basiclaw.gov.hk/en/basiclaw/chapter1.html"
        valid = b"".join(f"Article {n}\nBody\n".encode() for n in range(1, 12))
        for url, body in (
            (good, b"gateway error"),
            (good, valid + b"a" * 2_000_001),
            (good, b"\xff"),
            ("https://www.basiclaw.gov.hk.example.org/", valid),
        ):
            with self.subTest(url=url, size=len(body)), tempfile.TemporaryDirectory() as tmp:
                directory = Path(tmp) / "pages"
                page = io.BytesIO(body)
                page.geturl = lambda: url
                with patch("urllib.request.build_opener") as opener:
                    opener.return_value.open.return_value = page
                    with self.assertRaises(ValueError):
                        law.fetch(directory)
                    opener.return_value.open.assert_called_once()
                self.assertFalse(list(directory.glob("*.html")))


class CitationTests(unittest.TestCase):
    def test_external_article_takes_priority_over_local(self):
        en = "Article 31 of the Constitution of the People’s Republic of China"
        tc = "中華人民共和國憲法第三十一條"
        self.assertEqual(expanded(en, "en", 11), ["constitution:31"])
        self.assertEqual(expanded(tc, "tc", 11), ["constitution:31"])
        self.assertEqual(expanded("Article 31", "en", 11), ["article:31"])

    def test_two_articles_in_one_phrase(self):
        pair = ["article:88", "article:89"]
        self.assertEqual(expanded("Articles 88\n and 89", "en", 90), pair)
        self.assertEqual(expanded("第八十八條和第八十九條", "tc", 90), pair)

    def test_article_24_categories_and_range(self):
        en = "categories (1) and (2), category (4), categories (1) to (5)"
        tc = "第(一)、(二)兩項，第(四)項，第(一)至(五)項"
        expected = [f"category:24:2:{n}" for n in (1, 2, 4, 1, 2, 3, 4, 5)]
        self.assertEqual(expanded(en, "en", 24), expected)
        self.assertEqual(expanded(tc, "tc", 24), expected)
        self.assertEqual(expanded("第（一） 至 （五）項", "tc", 24), expected[-5:])

    def test_category_bounds_and_scope(self):
        for token, lang, article in (("category (0)", "en", 24), ("第(七)項", "tc", 24),
                                     ("categories (5) to (1)", "en", 24),
                                     ("第(二)至(二)項", "tc", 24), ("category (2)", "en", 25)):
            with self.subTest(token=token), self.assertRaises(ValueError):
                law.targets(token, lang, article)

    def test_relative_references_and_out_of_scope_phrases(self):
        for source, en, tc, target in (
            (39, "preceding paragraph of this Article", "本條第一款", "paragraph:39:1"),
            (41, "this Chapter", "本章", "chapter:3"),
            (53, "preceding paragraph", "上款", "paragraph:53:1"),
            (132, "first paragraph of this Article", "本條第一款", "paragraph:132:1"),
            (133, "this Article", "本條", "article:133"),
        ):
            with self.subTest(source=source):
                self.assertEqual(expanded(en, "en", source), [target])
                self.assertEqual(expanded(tc, "tc", source), [target])
        self.assertEqual(law.tokens("this Law, those listed therein", "en"), [])
        self.assertEqual(law.tokens("本法及上述文件", "tc"), [])

    def test_unknown_tokens_and_unreviewed_offsets(self):
        for token, lang in (("preceding paragraph", "en"), ("上款", "tc"),
                            ("Article 8; Article 9", "en"), ("第八條", "en"), ("Annex IVX", "en")):
            with self.subTest(token=token), self.assertRaises(ValueError):
                law.targets(token, lang, 42)

    def test_snapshot_reconciles_destinations_with_separate_counts(self):
        refs = law.references(snapshot())
        self.assertEqual(len(refs), 24)
        self.assertEqual([sum(pair[i] for pair in refs.values()) for i in (0, 1)], [31, 32])
        self.assertEqual({k: v for k, v in refs.items() if v[0] != v[1]}, {(18, "annex:3"): (3, 4)})
        self.assertEqual(refs[41, "chapter:3"], (1, 1))
        self.assertEqual(refs[132, "paragraph:132:1"], (2, 2))
        self.assertEqual(refs[134, "article:133"], (2, 2))
        for i, occurrences in enumerate((2, 2, 1, 2, 1), 1):
            self.assertEqual(refs[24, f"category:24:2:{i}"], (occurrences, occurrences))

    def test_disagreement_cannot_hide_behind_equal_counts(self):
        data = snapshot()
        data["articles"][10]["tc"]["tokens"] = ["第三十一條"]
        with self.assertRaises(ValueError):
            law.references(data)

    def test_agreement_alone_is_insufficient(self):
        for en, tc in (("Article 161", "第一百六十一條"), ("Annex IV", "附件四"),
                       ("first paragraph of this Article", "本條第一款")):
            data = snapshot()
            data["articles"][0]["en"]["tokens"] = [en]
            data["articles"][0]["tc"]["tokens"] = [tc]
            with self.subTest(en=en), self.assertRaises(ValueError):
                law.references(data)

    def test_relative_reference_insertion_requires_review_in_either_language(self):
        for n in (39, 53, 132):
            for lang in ("en", "tc"):
                data = snapshot()
                part = data["articles"][n-1][lang]
                part["block_sha256"].insert(1, law.digest("Intervening provision"))
                part["mention_blocks"] = [i+1 for i in part["mention_blocks"]]
                with self.assertRaisesRegex(ValueError, "paragraph boundaries"):
                    law.references(data)

    def test_reflow_can_change_position_without_changing_article_hash(self):
        first = ["An earlier statement.", "See the preceding paragraph."]
        second = ["An earlier statement. See the preceding paragraph."]
        self.assertEqual(law.digest(" ".join(first)), law.digest(" ".join(second)))
        self.assertNotEqual(law.paragraph_data(first, "en"), law.paragraph_data(second, "en"))
        data = snapshot()
        data["articles"][52]["tc"]["mention_blocks"] = [2,1]
        with self.assertRaises(ValueError):
            law.references(data)

    def test_snapshot_malformed_metadata(self):
        for change in (
            lambda s: s.update(chapterURL="https://example.org"),
            lambda s: s.update(observed="2026-02-30"),
            lambda s: s["articles"].pop(),
            lambda s: s["articles"][1].update(number=1),
            lambda s: s["articles"][11].update(chapter=1),
            lambda s: s["articles"][24]["tc"].update(sha256="x" * 64),
            lambda s: s["articles"][0]["en"].update(tokens=["not a reference"]),
        ):
            data = snapshot()
            change(data)
            with self.assertRaises(ValueError):
                law.references(data)


class IntegrationTests(unittest.TestCase):
    def test_editorial_rows_have_exactly_one_entry_per_key(self):
        refs = law.references(snapshot())
        with (DATA / "topics.tsv").open(encoding="utf-8", newline="") as stream:
            topics = list(csv.DictReader(stream, delimiter="\t"))
        with (DATA / "readings.tsv").open(encoding="utf-8", newline="") as stream:
            readings = list(csv.DictReader(stream, delimiter="\t"))
        self.assertEqual([int(t["article"]) for t in topics], list(range(1, 161)))
        keys = Counter((int(r["article"]), r["target"]) for r in readings)
        self.assertEqual(keys, Counter(refs.keys()))
        for row in topics + readings:
            self.assertNotIn(None, row)
            self.assertTrue(row["en"].strip())
            self.assertTrue(row["tc"].strip())

    def test_synthetic_chapters_round_trip_all_recorded_tokens(self):
        # No original chapter bodies are required. Only the saved token sequences are replayed.
        saved = snapshot()
        with tempfile.TemporaryDirectory() as tmp:
            directory = Path(tmp)
            for i in range(1, 10):
                rows = saved["articles"][CHAPTER_ENDS[i-1]:CHAPTER_ENDS[i]]
                for lang in ("en", "tc"):
                    pages = []
                    for row in rows:
                        n = row["number"]
                        title = f"Article {n}" if lang == "en" else f"第{law.chinese(n)}條"
                        body = "Fixture / " + " / ".join(row[lang]["tokens"])
                        if n in (39, 53):
                            body = "Target paragraph.\n" + body
                        if n == 132:
                            body = "Target paragraph.\n" + "\n".join(row[lang]["tokens"])
                        if lang == "en":
                            pages.append(f"<h2>{title}</h2><p>{body}</p>")
                        else:
                            pages.append(f"## {title}\n{body}\n* * *")
                    ext = "html" if lang == "en" else "txt"
                    path = directory / f"{lang}-{i}.{ext}"
                    path.write_text("\n".join(pages), encoding="utf-8-sig")
            projected = law.project(directory, saved["observed"])
            self.assertEqual(law.references(projected), law.references(saved))
            self.assertNotIn("Fixture", json.dumps(projected))
            self.assertNotEqual(projected["articles"][0]["en"]["sha256"],
                                saved["articles"][0]["en"]["sha256"])
            (directory / "tc-9.txt").unlink()
            with self.assertRaises(FileNotFoundError):
                law.project(directory, saved["observed"])
