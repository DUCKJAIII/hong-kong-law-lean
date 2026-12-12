#!/usr/bin/env python3
"""Extract a structural projection of the official English and Traditional Chinese chapters.

Fetch with permission to access the public website, or parse chapter files locally.
A snapshot stores fingerprints and explicit citation tokens, never the full text.
The two language streams are parsed independently before reconciliation.
"""
from __future__ import annotations

import argparse
import difflib
import hashlib
import json
import re
import sys
import unicodedata
import urllib.request
from collections import Counter
from datetime import date
from html.parser import HTMLParser
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SNAPSHOT = ROOT / "data/basic_law.json"
CHAPTER_ENDS = (0, 11, 23, 42, 104, 135, 149, 157, 159, 160)
LANGS = ("en", "tc")
URL = "https://www.basiclaw.gov.hk/{lang}/basiclaw/chapter{chapter}.html"
ROMAN = ("", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX")
DIGITS = "零一二三四五六七八九"
HAN = "零〇一二三四五六七八九十百"


def chinese(n: int) -> str:
    if not 0 < n < 1000:
        raise ValueError(f"unsupported Chinese number {n}")
    if n < 10:
        return DIGITS[n]
    if n < 100:
        q, r = divmod(n, 10)
        return (DIGITS[q] if q != 1 else "") + "十" + (DIGITS[r] if r else "")
    q, r = divmod(n, 100)
    link = "零" if 0 < r < 10 else "一" if 10 <= r < 20 else ""
    return DIGITS[q] + "百" + link + (chinese(r) if r else "")


ZH_NUMBERS = {chinese(n): n for n in range(1, 1000)}


def decode_number(token: str) -> int:
    token = token.replace("〇", "零")
    if token in ZH_NUMBERS:
        return ZH_NUMBERS[token]
    raise ValueError(f"unrecognised Chinese number {token!r}")


class PageText(HTMLParser):
    """Keep headings and text boundaries. Ignore scripts, menus and non-text elements."""

    skip = {"script", "style", "noscript", "nav", "footer", "header", "template", "svg"}
    blocks = {"h1", "h2", "h3", "h4", "h5", "h6", "div", "p", "li", "br", "hr",
              "tr", "td", "section", "article", "ul", "ol", "dt", "dd", "button"}

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.ignored = 0
        self.parts = []

    def handle_starttag(self, tag, attrs):
        if tag in self.skip:
            self.ignored += 1
        if not self.ignored and tag in self.blocks:
            self.parts.append("\n")

    def handle_endtag(self, tag):
        if tag in self.skip and self.ignored:
            self.ignored -= 1
        if not self.ignored and tag in self.blocks:
            self.parts.append("\n")

    def handle_data(self, data):
        if not self.ignored:
            self.parts.append(data)


def chapter_text(source: str) -> str:
    if re.search(r"<(?:html|h[1-6]|p|div)\b", source, re.I):
        parser = PageText()
        parser.feed(source)
        parser.close()
        source = "".join(parser.parts)
    return unicodedata.normalize("NFC", source.replace("\xa0", " "))


def article_blocks(source: str, lang: str, chapter: int) -> dict[int, list[str]]:
    """Fail closed on duplicate, missing, reordered or empty articles."""
    if lang not in LANGS or chapter not in range(1, 10):
        raise ValueError(f"invalid chapter or language {chapter} {lang}")
    expected = list(range(CHAPTER_ENDS[chapter - 1] + 1, CHAPTER_ENDS[chapter] + 1))
    heading = re.compile(r"Article\s+(\d+)" if lang == "en" else rf"第\s*([{HAN}]+)\s*條")
    parts: dict[int, list[str]] = {}
    current = None
    for raw in chapter_text(source).splitlines():
        line = re.sub(r"^#{1,6}\s+", "", " ".join(raw.split()))
        if not line or line == "* * *":
            continue
        if current is not None and re.match(
            r"^(?:(?:Notes?|註)\s*(?:[:：]|$)|【\d+†|Index of Basic Law\b|基本法主頁)", line, re.I
        ):
            break
        if m := heading.fullmatch(line):
            current = int(m[1]) if lang == "en" else decode_number(m[1])
            if current in parts:
                raise ValueError(f"{lang} chapter {chapter}: duplicate article {current}")
            parts[current] = []
        elif current is not None and not re.match(r"^(Section \d+ |第[一二三四五六]節)", line):
            # Rendered ordered lists acquire a display number absent from <li>.
            parts[current].append(re.sub(r"^\d+\.\s+", "", line))
    if list(parts) != expected:
        raise ValueError(f"{lang} chapter {chapter}: expected {expected}, found {list(parts)}")
    bodies = {n: " ".join(p) for n, p in parts.items()}
    if any(not fingerprint_text(body) for body in bodies.values()):
        raise ValueError(f"{lang} chapter {chapter}: empty article")
    return parts


def articles(source: str, lang: str, chapter: int) -> dict[int, str]:
    return {n: " ".join(parts) for n, parts in article_blocks(source, lang, chapter).items()}


def fingerprint_text(body: str) -> str:
    # Ignore display-only whitespace, punctuation and footnote symbols.
    return "".join(c for c in unicodedata.normalize("NFC", body) if c.isalnum())


def digest(body: str) -> str:
    return hashlib.sha256(fingerprint_text(body).encode("utf-8")).hexdigest()


EN_PATTERN = re.compile(
    r"\bArticle \d+ of the Constitution of the People's Republic of China\b"
    r"|\bcategor(?:y|ies) \(\d+\)(?: (?:and|to) \(\d+\))?"
    r"|\bArticles? \d+(?: and \d+)?\b|\b(?:Chapter|Annex) [IVX]+\b"
    r"|\b(?:first|preceding) paragraph(?: of this Article)?\b|\bthis (?:Article|Chapter)\b"
)
TC_PATTERN = re.compile(
    rf"中華人民共和國憲法第[{HAN}]+條|第[{HAN}]+條|第[{HAN}]+章|附件[{HAN}]+"
    rf"|第\([{HAN}]+\)(?:[、至]\([{HAN}]+\)兩?)?項"
    r"|本條第一款|上款|本條|本章"
)


def tokens(body: str, lang: str) -> list[str]:
    if lang not in LANGS:
        raise ValueError(f"unknown language {lang!r}")
    if lang == "en":
        return EN_PATTERN.findall(" ".join(body.replace("’", "'").split()))
    return TC_PATTERN.findall("".join(body.split()).replace("（", "(").replace("）", ")"))


def targets(token: str, lang: str, source: int) -> list[str]:
    """Decode only attested grammatical forms. 'Preceding' needs a checked location."""
    if lang not in LANGS or tokens(token, lang) != [token]:
        raise ValueError(f"unsupported {lang} token {token!r}")
    if "Constitution of" in token or token.startswith("中華人民共和國憲法"):
        n = int(token.split()[1]) if lang == "en" else decode_number(token.split("第")[1][:-1])
        return [f"constitution:{n}"]
    if token.startswith(("categor", "第(")):
        if source != 24:
            raise ValueError(f"unreviewed category reference at article {source}")
        values = [int(x) if lang == "en" else decode_number(x)
                  for x in re.findall(r"\(([^)]+)\)", token)]
        if any(n < 1 or n > 6 for n in values):
            raise ValueError(f"unknown category {token!r}")
        if " to " in token or "至" in token:
            if values[1] <= values[0]:
                raise ValueError(f"reversed or empty category range {token!r}")
            values = range(values[0], values[1] + 1)
        return [f"category:24:2:{n}" for n in values]
    if token.startswith("Article"):
        return ["article:" + s for s in re.findall(r"\d+", token)]
    if token.startswith("第") and token.endswith("條"):
        return [f"article:{decode_number(token[1:-1])}"]
    if token.startswith(("Chapter ", "Annex ")):
        kind, roman = token.split()
        return [f"{kind.lower()}:{ROMAN.index(roman)}"]
    if token.startswith("附件"):
        return [f"annex:{decode_number(token[2:])}"]
    if token.startswith("第") and token.endswith("章"):
        return [f"chapter:{decode_number(token[1:-1])}"]
    if token in ("this Chapter", "本章"):
        if not 1 <= source <= 160:
            raise ValueError(f"article outside the chapter index: {source}")
        chapter = next(i for i, last in enumerate(CHAPTER_ENDS) if last >= source)
        return [f"chapter:{chapter}"]
    if token in ("this Article", "本條"):
        return [f"article:{source}"]
    if token.startswith("preceding") or token == "上款":
        if source not in (39, 53):
            raise ValueError(f"unreviewed relative reference at article {source}")
        # Both are in paragraph 2. This is a manual location annotation.
        return [f"paragraph:{source}:1"]
    if token in ("first paragraph of this Article", "本條第一款"):
        return [f"paragraph:{source}:1"]
    raise ValueError(f"unrecognised token {token}")


# Manually reviewed layouts for the narrowly selected paragraph references.
# The index lists the paragraph where each *mention* occurs, in source order.
# Article 53 also has an explicit Article 45 citation in its second paragraph.
LAYOUT = {39: (2, [2]), 53: (2, [2, 2]), 132: (3, [2, 3])}


def paragraph_data(blocks: list[str], lang: str) -> dict:
    """A rendering change must be reviewed, even if the article's characters are identical."""
    meaningful = [block for block in blocks if fingerprint_text(block)]
    return {
        "block_sha256": [digest(block) for block in meaningful],
        "mention_blocks": [i for i, block in enumerate(meaningful, 1) for _ in tokens(block, lang)],
    }


def check_location(n: int, row: dict, lang: str) -> None:
    """Check every stored mention position in the specifically reviewed layouts."""
    if n not in LAYOUT:
        return
    size, positions = LAYOUT[n]
    hashes = row.get("block_sha256", [])
    if (len(hashes) != size or any(not re.fullmatch(r"[0-9a-f]{64}", h) for h in hashes)
            or len(row["tokens"]) != len(positions) or row.get("mention_blocks") != positions):
        raise ValueError(f"{lang} article {n}: review paragraph boundaries and citation locations")
    for token, block in zip(row["tokens"], positions):
        if token.startswith("preceding") or token == "上款":
            if targets(token, lang, n) != [f"paragraph:{n}:{block - 1}"]:
                raise ValueError(f"{lang} article {n}: relative reference moved")


def project(directory: Path, observed: str) -> dict:
    date.fromisoformat(observed)
    rows = []
    for chapter in range(1, 10):
        streams = {}
        for lang in LANGS:
            path = directory / f"{lang}-{chapter}.html"
            if not path.exists():
                path = path.with_suffix(".txt")
            streams[lang] = article_blocks(path.read_text(encoding="utf-8-sig"), lang, chapter)
        for n in streams["en"]:
            row = {"number": n, "chapter": chapter}
            for lang in LANGS:
                parts = streams[lang][n]
                body = " ".join(parts)
                row[lang] = {"sha256": digest(body), "tokens": tokens(body, lang)}
                if n in LAYOUT:
                    row[lang].update(paragraph_data(parts, lang))
            rows.append(row)
    snapshot = {"observed": observed, "chapterURL": URL, "articles": rows}
    references(snapshot)
    return snapshot


def references(snapshot: dict) -> dict[tuple[int, str], tuple[int, int]]:
    """Reconcile target sets, preserving language-specific multiplicities."""
    if snapshot["chapterURL"] != URL:
        raise ValueError("unexpected chapter origin")
    date.fromisoformat(snapshot["observed"])
    rows = snapshot["articles"]
    if [r["number"] for r in rows] != list(range(1, 161)):
        raise ValueError("expected articles 1–160, in order")
    results = {}
    for r in rows:
        n = r["number"]
        chapter = next(i for i, last in enumerate(CHAPTER_ENDS) if last >= n)
        if r["chapter"] != chapter:
            raise ValueError(f"wrong chapter for article {n}")
        counts = []
        for lang in LANGS:
            if not re.fullmatch(r"[0-9a-f]{64}", r[lang]["sha256"]):
                raise ValueError(f"invalid {lang} fingerprint for article {n}")
            check_location(n, r[lang], lang)
            counts.append(Counter(
                dest for token in r[lang]["tokens"] for dest in targets(token, lang, n)
            ))
        if set(counts[0]) != set(counts[1]):
            raise ValueError(f"different targets at article {n}: {counts}")
        for dest in sorted(counts[0]):
            kind, first, *_ = dest.split(":")
            if kind in ("article", "annex", "chapter") and not (
                1 <= int(first) <= {"article": 160, "annex": 3, "chapter": 9}[kind]
            ):
                raise ValueError(f"target outside the reviewed index at article {n}: {dest}")
            if kind == "paragraph" and n not in (39, 53, 132):
                raise ValueError(f"unreviewed paragraph at article {n}")
            results[n, dest] = counts[0][dest], counts[1][dest]
    return results


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args, **kwargs):
        return None


def fetch(directory: Path) -> None:
    directory.mkdir(parents=True, exist_ok=True)
    opener = urllib.request.build_opener(NoRedirect)
    for lang in LANGS:
        for chapter in range(1, 10):
            url = URL.format(lang=lang, chapter=chapter)
            with opener.open(url, timeout=45) as response:
                if not response.geturl().startswith("https://www.basiclaw.gov.hk/"):
                    raise ValueError("unexpected redirect")
                page = response.read(2_000_001)
            if len(page) > 2_000_000:
                raise ValueError(f"unexpected size for {url}")
            articles(page.decode("utf-8-sig"), lang, chapter)
            (directory / f"{lang}-{chapter}.html").write_bytes(page)
            print("Fetched", url, file=sys.stderr)


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--directory", type=Path, default=ROOT / ".cache/basic-law")
    p.add_argument("--fetch", action="store_true", help="download the 18 chapter pages first")
    p.add_argument("--write", type=Path, help="write a proposed snapshot instead of comparing")
    p.add_argument("--observed", default=date.today().isoformat(), help="date of observation")
    args = p.parse_args()
    if args.fetch:
        fetch(args.directory)
    current = project(args.directory, args.observed)
    if args.write:
        args.write.parent.mkdir(parents=True, exist_ok=True)
        args.write.write_text(json.dumps(current, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print(f"Wrote {len(current['articles'])} article pairs to {args.write}")
        return 0
    saved = json.loads(SNAPSHOT.read_text(encoding="utf-8"))
    if references(current) != references(saved):
        print("Citation targets or counts changed. Inspect before updating.", file=sys.stderr)
    if current["articles"] != saved["articles"]:
        def lines(data):
            return [json.dumps(row, ensure_ascii=False) + "\n" for row in data["articles"]]
        sys.stdout.writelines(difflib.unified_diff(lines(saved), lines(current),
                                                  fromfile="snapshot", tofile="new"))
        return 1
    print("All 160 article pairs, fingerprints and citation tokens match.")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, ValueError) as exc:
        sys.exit(f"Basic Law extraction failed: {exc}")
