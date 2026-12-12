#!/usr/bin/env python3
"""Inspect manually marked term mentions. No interpretation of eligibility or legal validity."""
from __future__ import annotations

import argparse
import json
import re
from datetime import date
from pathlib import Path

SAMPLE = Path(__file__).resolve().parents[1] / "data/definitions.json"
ROLES = {"scope", "condition", "alternative", "extension", "inclusion", "exclusion",
         "recognition", "alias"}
LANGUAGES = ("en", "tc")


def load(path: Path = SAMPLE) -> dict:
    return json.loads(Path(path).read_text(encoding="utf-8"))


def components(graph: dict[str, set[str]]) -> list[list[str]]:
    """Kosaraju's algorithm. Include isolated terms and reject unlisted endpoints."""
    reverse = {v: set() for v in graph}
    for source, targets in graph.items():
        for target in targets:
            if target not in graph:
                raise ValueError(f"unknown target {source} -> {target}")
            reverse[target].add(source)

    # Mark on entry, then record postorder on exit. No recursion depth limit.
    seen = set()
    order = []
    for start in graph:
        if start in seen:
            continue
        stack = [(start, False)]
        while stack:
            v, exiting = stack.pop()
            if exiting:
                order.append(v)
            elif v not in seen:
                seen.add(v)
                stack.append((v, True))
                stack.extend((w, False) for w in graph[v] if w not in seen)

    result = []
    while order:
        start = order.pop()
        if start not in seen:
            continue
        part, todo = [], [start]
        seen.remove(start)
        while todo:
            v = todo.pop()
            part.append(v)
            for w in reverse[v]:
                if w in seen:
                    seen.remove(w)
                    todo.append(w)
        result.append(sorted(part))
    return sorted(result)


def _summary(graph: dict[str, set[str]]) -> dict:
    parts = components(graph)
    return {
        "adjacency": {v: sorted(graph[v]) for v in sorted(graph)},
        "edge_count": sum(map(len, graph.values())),
        "components": parts,
        "cyclic_components": [p for p in parts if len(p) > 1 or p[0] in graph[p[0]]],
    }


def _bilingual(row: dict, label: str) -> None:
    if not isinstance(row, dict) or any(
        not isinstance(row.get(lang), str) or not row[lang].strip() for lang in LANGUAGES
    ):
        raise ValueError(f"{label} requires English and Traditional Chinese")


def _index(rows: list, label: str) -> dict:
    if not isinstance(rows, list) or not rows:
        raise ValueError(f"expected nonempty list of {label}")
    indexed = {}
    for row in rows:
        _bilingual(row, label)
        name = row.get("id")
        if not isinstance(name, str) or not re.fullmatch(r"[a-z][A-Za-z0-9]*", name):
            raise ValueError(f"invalid {label} identifier {name!r}")
        if name in indexed:
            raise ValueError(f"duplicate {label} identifier {name!r}")
        indexed[name] = row
    return dict(sorted(indexed.items()))


def _validate_clause(label: str, clause: dict) -> None:
    if set(clause) - {"id", "role", "en", "tc", "mentions", "references"}:
        raise ValueError(f"{label} has unexpected fields")
    role = clause.get("role")
    if not isinstance(role, str) or role not in ROLES:
        raise ValueError(f"{label} has unknown role {role!r}")
    for key, values in (("mentions", clause.get("mentions")),
                        ("references", clause.get("references", []))):
        if (not isinstance(values, list) or any(not isinstance(x, str) for x in values)
                or len(set(values)) != len(values)):
            raise ValueError(f"{label} requires a list of distinct {key}")
    for ref in clause.get("references", []):
        if not re.fullmatch(r"s\. [1-9][0-9]*[A-Z]*(?:\([a-zA-Z0-9]+\))*|Part [A-Z]+", ref):
            raise ValueError(f"{label} has invalid provision reference {ref!r}")
    if role == "alias" and (len(clause["mentions"]) != 1 or clause.get("references")):
        raise ValueError(f"{label} needs exactly one target and no provisions for an alias")


def _review(part: list[str], clauses: dict) -> str:
    # A narrow annotation check. An unmentioned fact cannot be assumed absent in law.
    if all(len(clauses[v]) == 1 and next(iter(clauses[v].values()))["role"] == "alias"
           for v in part):
        return "aliases_only"
    members = set(part)
    if all(c["role"] == "scope" for v in part for c in clauses[v].values()
           if members.intersection(c["mentions"])):
        return "scope_only"
    return "read_clauses"


def analyze(data: dict) -> dict:
    """Project distinct term pairs, retaining the roles and citations behind each pair."""
    if (not isinstance(data, dict) or not isinstance(data.get("instrument"), str)
            or not data["instrument"].strip()):
        raise ValueError("missing instrument")
    if not isinstance(data.get("as_of"), str) or not re.fullmatch(r"\d{4}-\d{2}-\d{2}", data["as_of"]):
        raise ValueError("expected version date YYYY-MM-DD")
    date.fromisoformat(data["as_of"])
    _bilingual(data.get("sources"), "sources")
    terms = _index(data.get("terms"), "term")
    clauses = {}
    graph = {v: set() for v in terms}
    without_scope = {v: set() for v in terms}
    references, mentions = [], []
    for v, term in terms.items():
        _bilingual(term.get("review"), f"{v} review")
        pages = term.get("annex_b_pages")
        for lang in LANGUAGES:
            if (not isinstance(pages, dict) or not isinstance(pages.get(lang), list)
                    or not pages[lang] or any(type(n) is not int or n < 1 for n in pages[lang])):
                raise ValueError(f"invalid {lang} page numbers for {v}")
        clauses[v] = _index(term.get("clauses"), f"{v} clause")
        for key, clause in clauses[v].items():
            _validate_clause(f"{v}.{key}", clause)
            for ref in sorted(clause.get("references", [])):
                references.append({"source": v, "clause": key, "provision": ref})
            for target in sorted(clause["mentions"]):
                mentions.append({"source": v, "clause": key, "role": clause["role"], "target": target})
                graph[v].add(target)
                if clause["role"] != "scope":
                    without_scope[v].add(target)

    lexical = _summary(graph)
    return {
        "instrument": data["instrument"],
        "as_of": data["as_of"],
        "sources": data["sources"],
        "coverage": "selected_manual_annotations",
        "legal_assessment": "not_performed",
        "term_count": len(terms),
        "clause_count": sum(len(rows) for rows in clauses.values()),
        "mention_count": len(mentions),
        "reference_count": len(references),
        "term_index": {
            v: {"en": term["en"], "tc": term["tc"], "annex_b_pages": term["annex_b_pages"],
                "clause_roles": {key: c["role"] for key, c in clauses[v].items()}}
            for v, term in terms.items()
        },
        "lexical": lexical,
        "without_scope": _summary(without_scope),
        "mentions": mentions,
        "references": references,
        "review": [
            {"members": part, "kind": _review(part, clauses),
             "questions": {v: terms[v]["review"] for v in part}}
            for part in lexical["cyclic_components"]
        ],
    }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", type=Path, default=SAMPLE, help="annotated definitions JSON")
    args = parser.parse_args()
    try:
        report = analyze(load(args.input))
    except (OSError, ValueError) as exc:
        parser.error(str(exc))
    print(json.dumps(report, ensure_ascii=False, indent=2, sort_keys=True))


if __name__ == "__main__":
    main()
