#!/usr/bin/env python3
"""Find bilingual term repetitions in one HKLM definition list. See docs/DEFINITION-SCAN.md."""
from __future__ import annotations

import argparse
import csv
import json
import re
import unicodedata
import xml.etree.ElementTree as ET
import zipfile
from collections import Counter, defaultdict
from contextlib import ExitStack
from pathlib import Path
from typing import NamedTuple

if __package__:
    from . import definitions, hkel
else:
    import definitions
    import hkel

EN, TC = hkel.LANGUAGES
LANG = {EN: "en", TC: "zh-hant-hk"}
NS = "{http://www.xml.gov.hk/schemas/hklm/1.0}"
SCOPE = {
    "ordinance": "條例", "regulation": "規例", "regulations": "規例",
    "rules": "規則", "bylaws": "附例", "by-laws": "附例", "order": "命令",
    "notice": "公告", "part": "部", "division": "分部", "subdivision": "次分部",
    "section": "條", "subsection": "款",
}
# A deliberately small vocabulary of ambiguous general nouns and drafting words.
GENERIC = set("""
act agreement application approved article authority board body business case chapter class code
committee company conditions council court date days department director division document
form government instrument issued item land law made member month notice number office officer order
ordinance paragraph part period person place prescribed regulation regulations relevant rule
rules schedule section secretary service specified statement subsection supplied table term time type year
""".split()) | {"carried out"}
MARKER = {
    EN: re.compile(r"\b(?:means|includes)\b", re.IGNORECASE),
    TC: re.compile(r"指(?!明|定|示|令|稱|引)|包括"),
}
SKIP = {"term", "ref", "sourceNote", "editorialNote", "quotedText", "quotedStructure",
        "del", "num", "heading", "table", "marker", "footnote", "def"}
BLOCKS = {"paragraph", "subparagraph", "leadIn", "content", "continued", "p", "br"}
TITLE = re.compile(r"\b[A-Z][A-Za-z-]+(?: [A-Z][A-Za-z-]+)+\b")
DIVISIONS = {NS + t for t in ("part", "division", "subdivision")}


class Key(NamedTuple):
    unit: str
    en: str
    tc: str


class Body(NamedTuple):
    text: str
    marker_end: int


def norm(value: str, lang: str) -> str:
    text = unicodedata.normalize("NFC", value)
    return " ".join(text.casefold().split()) if lang == EN else "".join(text.split())


def body_text(node: ET.Element, lang: str) -> str:
    """Drop both headwords and notes, keeping XML tails and hard boundaries."""
    chunks = []

    def visit(el):
        chunks.append(el.text or "")
        for child in el:
            tag = hkel.local(child.tag)
            if (tag in SKIP or child.get(hkel.XML + "lang", LANG[lang]).lower() != LANG[lang]
                    or child.get("status", "operational") != "operational"):
                chunks.append("|")
            elif tag in BLOCKS:
                chunks.append("|")
                visit(child)
                chunks.append("|")
            else:
                visit(child)
            chunks.append(child.tail or "")

    visit(node)
    text = "".join(chunks)
    if lang == EN:
        # Preserve case for distinguishing a term from part of a longer name.
        return " ".join(unicodedata.normalize("NFC", text).split())
    return re.sub(r"《[^《》]{1,150}》", "|", norm(text, lang))


def units(doc: ET.Element) -> dict[str, ET.Element]:
    """Only direct main-body section and subsection lists with unique numbered parents."""
    sections = defaultdict(list)
    pending = list(doc.findall(NS + "main"))
    while pending:
        node = pending.pop()
        for child in node:
            if child.tag == NS + "section":
                sections[child.get("temporalId")].append(child)
            elif child.tag in DIVISIONS and child.get("status", "operational") == "operational":
                pending.append(child)
    result = {}
    for label, found in sections.items():
        if len(found) != 1 or not re.fullmatch(r"s[0-9]+[A-Z]*", label or ""):
            continue
        section = found[0]
        if section.get("status") != "operational" or section.get("name") != label:
            continue
        num = section.find(NS + "num")
        if num is None or num.get("value") != label[1:]:
            continue
        if section.find(NS + "def") is not None:
            result[label] = section
        sub = section.findall(NS + "subsection")
        counts = Counter(x.get("temporalId") for x in sub)
        for item in sub:
            name = item.get("name", "")
            code = f"{label}_{name}"
            num = item.find(NS + "num")
            if (re.fullmatch(r"[0-9]+[A-Z]*", name) and item.get("temporalId") == code
                    and counts[code] == 1 and num is not None and num.get("value") == name
                    and item.get("status", "operational") == "operational"
                    and item.find(NS + "def") is not None):
                result[code] = item
    return result


def scope(unit: ET.Element, lang: str) -> str | None:
    leads = unit.findall(NS + "leadIn")
    first = unit.find(NS + "def")
    if first is None or len(leads) != 1 or list(unit).index(leads[0]) > list(unit).index(first):
        return None
    lead = norm(leads[0].text or "", lang)
    if lang == EN:
        match = re.match(r"in (?:this|these) ([a-z-]+)\b", lead)
        return SCOPE.get(match[1]) if match else None
    return next((word for word in SCOPE.values() if lead.startswith(f"在本{word}中")), None)


def labels(node: ET.Element, lang: str) -> tuple[str, str] | None:
    """Accept one explicit headword plus its printed translation, either directly or in leadIn."""
    if (not len(node) or (node.text or "").strip() or node.find(".//" + NS + "def") is not None
            or node.get("status", "operational") != "operational"
            or node.get(hkel.XML + "lang", LANG[lang]).lower() != LANG[lang]):
        return None
    head = node[0] if node[0].tag == NS + "leadIn" else node
    terms = node.findall(".//" + NS + "term")
    if (len(terms) != 2 or list(head)[:2] != terms or any(len(t) for t in terms)
            or (head.text or "").strip() or (terms[0].tail or "").strip() not in {"(", "（"}
            or not (terms[1].tail or "").lstrip().startswith((")", "）"))):
        return None
    other = TC if lang == EN else EN
    if (terms[0].get(hkel.XML + "lang", LANG[lang]).lower() != LANG[lang]
            or terms[1].get(hkel.XML + "lang", "").lower() != LANG[other]):
        return None
    en, tc = terms if lang == EN else reversed(terms)
    return norm(en.text or "", EN), norm(tc.text or "", TC)


def eligible(en: str, tc: str) -> bool:
    return bool(en not in GENERIC and 4 <= len(en) <= 90 and re.fullmatch(r"[a-z]+(?:[ -][a-z]+)*", en)
                and re.fullmatch(r"[\u3400-\u9fff]{2,24}", tc))


def index(unit: ET.Element, lang: str, vocabulary: dict, counts: Counter) -> dict:
    """Include even rejected headings in duplicate checks and longest-match masks."""
    seen = {EN: Counter(), TC: Counter()}
    rows = []
    for node in unit.findall(NS + "def"):
        for t in node.findall(".//" + NS + "term"):
            raw = "".join(t.itertext())
            for which in (EN, TC):
                word = norm(raw, which)
                if (re.fullmatch(r"[a-z]+(?:[ -][a-z]+)*", word) if which == EN else
                        re.fullmatch(r"[\u3400-\u9fff]+", word)):
                    seen[which][word] += 1
                    vocabulary[which].add(word)
        if pair := labels(node, lang):
            rows.append((pair, node))
    result = {}
    for (en, tc), node in rows:
        if not eligible(en, tc):
            continue
        if seen[EN][en] != 1 or seen[TC][tc] != 1:
            counts[f"duplicate_head_{lang}"] += 1
            continue
        text = body_text(node, lang)
        marker = MARKER[lang].search(text, 0, 160)
        if marker:
            result[(en, tc)] = Body(text, marker.end())
    counts[f"candidate_heads_{lang}"] += len(result)
    return result


def mentions(records: dict, lang: str, vocabulary: set[str], counts: Counter) -> dict:
    """Record a directed mention once. True denotes at least one hit after the marker."""
    local, global_names = {}, defaultdict(list)
    for key in records:
        name = key.en if lang == EN else key.tc
        local[key.unit, name] = key
        global_names[name].append(key)
    words = "|".join(map(re.escape, sorted(vocabulary, key=lambda x: (-len(x), x))))
    pattern = re.compile(r"(?<![\w-])(?ai:" + words + r")(?![\w-])" if lang == EN else words)
    edges = {}
    for key, bodies in records.items():
        text, start = bodies[lang]
        titles = [m.span() for m in TITLE.finditer(text)] if lang == EN else []
        for match in pattern.finditer(text):
            name = match.group().casefold()
            target = local.get((key.unit, name))
            # Out-of-list hits are diagnostic only. Require a unique retained target.
            if target is None and len(global_names[name]) == 1:
                target = global_names[name][0]
            if target is not None:
                if any(a <= match.start() and match.end() <= b and (a, b) != match.span()
                       for a, b in titles):
                    counts["embedded_name_occurrences_skipped"] += 1
                    continue
                edges[key, target] = edges.get((key, target), False) or match.start() >= start
    return edges


def analyze(en: ET.Element, tc: ET.Element, counts: Counter) -> list[dict]:
    """Return only witnessed cycles. Keep one-language and out-of-unit hits outside the graph."""
    left, right = units(en), units(tc)
    scopes, records, vocabulary = {}, {}, {EN: set(), TC: set()}
    counts["units_with_defs_en"] += len(left)
    counts["units_with_defs_zh-Hant"] += len(right)
    for unit in sorted(left.keys() & right.keys()):
        kind = scope(left[unit], EN)
        if not kind or kind != scope(right[unit], TC):
            continue
        counts["matching_scopes"] += 1
        scopes[unit] = kind
        a = index(left[unit], EN, vocabulary, counts)
        b = index(right[unit], TC, vocabulary, counts)
        for pair in sorted(a.keys() & b.keys()):
            records[Key(unit, *pair)] = {EN: a[pair], TC: b[pair]}
    if not records:
        return []
    counts["chapters_with_terms"] += 1
    counts["units_with_terms"] += len({key.unit for key in records})
    counts["paired_terms"] += len(records)
    a, b = (mentions(records, lang, vocabulary[lang], counts) for lang in (EN, TC))
    graphs = defaultdict(dict)
    strong = set()
    for key in records:
        graphs[key.unit][key.en] = set()
    for edge in a.keys() | b.keys():
        source, target = edge
        if source.unit != target.unit:
            if edge in a and edge in b:
                category = ("other_section" if source.unit.split("_")[0] != target.unit.split("_")[0]
                            else "same_section_other_unit")
                counts[category] += 1
        elif edge not in a or edge not in b:
            counts["only_en" if edge in a else "only_zh-Hant"] += 1
        else:
            graphs[source.unit][source.en].add(target.en)
            counts["self_repetitions" if source == target else "between_terms"] += 1
            if a[edge] and b[edge]:
                strong.add((source.unit, source.en, target.en))

    findings = []
    chinese = {(key.unit, key.en): key.tc for key in records}
    for unit, graph in sorted(graphs.items()):
        for group in definitions.components(graph):
            if len(group) == 1 and group[0] not in graph[group[0]]:
                continue
            arrows = [[i, j] for i, name in enumerate(group) for j, dest in enumerate(group)
                      if dest in graph[name]]
            after = [[i, j] for i, j in arrows if (unit, group[i], group[j]) in strong]
            if len(group) > 1:
                counts["multi_term_components"] += 1
                counts["terms_in_multi_term_components"] += len(group)
                counts["reciprocal_pairs"] += sum(i < j and [j, i] in arrows for i, j in arrows)
                counts["reciprocal_after_marker"] += sum(i < j and [j, i] in after for i, j in after)
            else:
                counts["isolated_self_components"] += 1
            findings.append({"unit": unit, "scope": scopes[unit],
                             "terms": [[name, chinese[unit, name]] for name in group],
                             "arrows": arrows, "after_marker": after})
    return findings


def identity(doc: ET.Element, chapter: str, lang: str) -> bool:
    metadata = doc.findall(NS + "meta")
    return (doc.tag in {NS + kind for kind in ("ordinance", "subLeg", "resolution")}
            and doc.get(hkel.XML + "lang", "").lower() == LANG[lang]
            and len(metadata) == 1 and len(doc.findall(NS + "main")) == 1
            and [el.text for el in metadata[0].findall(NS + "docNumber")] == [chapter]
            and [el.text for el in metadata[0].findall(NS + "docStatus")] == ["In effect"])


def scan(directory: Path) -> dict:
    counts, sources, lists, archives, findings = Counter(), {}, {}, {}, []
    for key in ("version_or_type_exclusions", "identity_exclusions", "pencil_mark_exclusions",
                "other_section", "same_section_other_unit", "self_repetitions", "between_terms",
                "reciprocal_pairs", "reciprocal_after_marker", "multi_term_components"):
        counts[key] = 0
    with ExitStack() as stack:
        for lang in hkel.LANGUAGES:
            meta, lists[lang] = hkel.read_catalogue(directory, lang, "all")
            sources[lang] = meta
            for name, digest in meta["archives"].items():
                source = stack.enter_context((directory / name).open("rb"))
                if hkel.digest_stream(source, hkel.MAX_ZIP) != digest:
                    raise ValueError(f"{name}: SHA-256 mismatch")
                source.seek(0)
                archive = stack.enter_context(zipfile.ZipFile(source))
                archives[name] = (archive, hkel.xml_members(archive))

        for chapter in sorted(lists[EN].keys() | lists[TC].keys()):
            counts["listed_chapters"] += 1
            rows = {lang: lists[lang].get(chapter) for lang in hkel.LANGUAGES}
            if not all(r and r["type"] in {"O", "S"} and r["current"] in {"true", "1"}
                       and r["status"] == "InEffect" and r["status_code"] == "1" for r in rows.values()):
                continue
            counts["active_ordinary_pairs"] += 1
            if (rows[EN]["type"] != rows[TC]["type"] or not rows[EN]["version"]
                    or not hkel.same_version(rows[EN]["version"], rows[TC]["version"])):
                counts["version_or_type_exclusions"] += 1
                continue
            docs = {}
            for lang, row in rows.items():
                arc, members = archives[row["archive"]]
                name = row["filename"]
                if (not hkel.MEMBER_NAME.fullmatch(name) or name not in members
                        or set(hkel.filename_issues(row, chapter, lang)) - {"filename_without_stamp"}):
                    raise ValueError(f"{name}: expected an exact ordinary chapter filename")
                info = members.pop(name)
                with arc.open(info) as stream:
                    raw = stream.read(hkel.MAX_XML + 1)
                if len(raw) != info.file_size:
                    raise ValueError(f"{name}: XML size mismatch")
                docs[lang] = hkel.parse_xml(raw, name)
                counts[f"def_elements_{lang}"] += sum(1 for _ in docs[lang].iter(NS + "def"))
            if not all(identity(doc, chapter, lang) for lang, doc in docs.items()):
                counts["identity_exclusions"] += 1
                continue
            if any(row["pencil_marked"] not in {"0", "false"} for row in rows.values()):
                counts["pencil_mark_exclusions"] += 1
                continue
            counts["chapters_scanned"] += 1
            groups = analyze(docs[EN], docs[TC], counts)
            if groups:
                counts["chapters_with_cycles"] += 1
                counts["chapters_with_multi_term_components"] += int(any(len(g["terms"]) > 1 for g in groups))
                findings.append({"chapter": chapter, "version": rows[EN]["version"], "components": groups})
    return {"format": 1, "credit": hkel.CREDIT, "sources": sources, "counts": dict(counts),
            "scope": "bilingual_mentions_same_definition_list", "legal_assessment": "not_performed",
            "findings": findings}


def write_pairs(report: dict, path: Path) -> None:
    with path.open("w", encoding="utf-8", newline="") as out:
        writer = csv.writer(out, delimiter="\t", lineterminator="\n")
        writer.writerow(["chapter", "version", "unit", "scope", "term_a", "詞語甲", "term_b",
                         "詞語乙", "both_after_marker"])
        for entry in report["findings"]:
            for group in entry["components"]:
                for i, j in group["arrows"]:
                    if i < j and [j, i] in group["arrows"]:
                        after = all(edge in group["after_marker"] for edge in ([i, j], [j, i]))
                        writer.writerow([entry["chapter"], entry["version"], group["unit"], group["scope"],
                                         *group["terms"][i], *group["terms"][j], int(after)])


LEAN_HEADER = """import Std

/-!
Generated by scripts/definition_scan.py. See docs/DEFINITION-SCAN.md.
Each list contains English and Chinese headwords in vertex order.
Each theorem checks the recorded arcs and two reachability witnesses in Lean.
This does not check text extraction, graph maximality or legal meaning.
-/

namespace HKLaw.DefinitionChecks

abbrev Arc := Nat × Nat

/-- Start at zero. Accept a step only from a reached vertex along a listed arc. -/
def covers (n : Nat) (arcs steps : List Arc) : Bool :=
  let seen := steps.foldl (fun known e =>
    if known.contains e.1 && arcs.contains e then e.2 :: known else known) [0]
  (List.range n).all fun i => seen.contains i

/-- Check endpoint bounds and reachability from zero in both orientations. -/
def check (n : Nat) (arcs forward backward : List Arc) : Bool :=
  n > 1 && arcs.all (fun e => e.1 < n && e.2 < n) &&
  covers n arcs forward && covers n (arcs.map Prod.swap) backward

example : check 3 [(0, 1), (1, 2)] [(0, 1), (1, 2)] [(0, 2), (2, 1)] = false := by decide
example : check 2 [(0, 1), (1, 0), (1, 2)] [(0, 1)] [(0, 1)] = false := by decide
"""


def spanning(n: int, arcs: list) -> list:
    known, steps = {0}, []
    while len(known) < n:
        step = next(((i, j) for i, j in arcs if i in known and j not in known), None)
        if step is None:
            raise ValueError("missing path from zero in component")
        known.add(step[1])
        steps.append(step)
    return steps


def lean_source(report: dict) -> str:
    lines = [LEAN_HEADER]
    index = Counter()
    for entry in report["findings"]:
        for group in entry["components"]:
            terms, arcs = group["terms"], group["arrows"]
            size = len(terms)
            if size < 2:
                continue
            key = f'cap{entry["chapter"]}_{group["unit"]}'
            if (not re.fullmatch(r"cap[0-9]+[A-Z]*_s[0-9]+[A-Z]*(?:_[0-9]+[A-Z]*)?", key)
                    or not all(eligible(en, tc) for en, tc in terms)
                    or not all(type(k) is int and 0 <= k < size for pair in arcs for k in pair)):
                raise ValueError("invalid chapter, unit, vertex or arc")
            index[key] += 1
            name = f"{key}_group{index[key]}"
            forward = spanning(size, arcs)
            backward = spanning(size, [(j, i) for i, j in arcs])
            words = ",\n   ".join(f'("{en}", "{tc}")' for en, tc in terms)
            lines.extend([f"def {name} : List (String × String) :=", f"  [{words}]",
                          f"theorem {name}_checked :", f"    check {name}.length",
                          f"      {list(map(tuple, arcs))}", f"      {forward}",
                          f"      {backward} = true := by decide", ""])
    if sum(index.values()) != report["counts"].get("multi_term_components", 0):
        raise ValueError("component count does not agree with report")
    return "\n".join([*lines, "end HKLaw.DefinitionChecks", ""])


def main(argv=None) -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path, help="raw directory with both lists and all eight ZIPs")
    parser.add_argument("-o", "--output", type=Path, help="write JSON report here")
    parser.add_argument("--pairs", type=Path, help="optional TSV of direct reciprocal mentions")
    parser.add_argument("--lean", type=Path, help="optional Lean reachability checks")
    args = parser.parse_args(argv)
    try:
        report = scan(args.directory)
        output = json.dumps(report, ensure_ascii=False, indent=2, sort_keys=True) + "\n"
        if args.output:
            args.output.write_text(output, encoding="utf-8")
        else:
            print(output, end="")
        if args.pairs:
            write_pairs(report, args.pairs)
        if args.lean:
            args.lean.write_text(lean_source(report), encoding="utf-8")
    except (OSError, ValueError, zipfile.BadZipFile) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    main()
