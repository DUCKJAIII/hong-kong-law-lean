#!/usr/bin/env python3
"""Produce section-level research results from the saved projections. No network or compiler."""
from __future__ import annotations

import argparse
import csv
import io
import json
from collections import Counter
from pathlib import Path

if __package__:
    from . import definitions, generate
else:
    import definitions
    import generate


def model_summary(evidence, release_id):
    """Do not add overlapping samples or conflate a source file with a legal rule."""
    def recorded(name):
        report = evidence(name)
        if report.get("release") != release_id:
            raise ValueError(f"{name} uses a different release")
        return report

    def select(name, fields):
        report = recorded(name)
        return {k:report[k] for k in fields.split()}

    rules, coverage = recorded("rules"), recorded("coverage")
    dates, appointed = recorded("date-pairs"), recorded("appointed-days")
    local, authority = recorded("local-scope"), recorded("authority")
    totals, books = coverage["totals"], rules["books"]
    if (totals["reader"] != rules["total_readings"] or
            totals["paired_main"] != totals["paired_with_reader"] + totals["paired_without_reader"] or
            totals["patterns"] != recorded("norms")["matched"]["unions"] or
            books["BL"]["addresses"] != 160):
        raise ValueError("Rule and section inventories disagree")
    if any(r.get("legal_completeness") is not None for r in (coverage, rules)):
        raise ValueError("The evidence has no legal completeness measure")
    index = {name: {k: item[k] for k in ("addresses","readings","with_inputs","without_inputs")}
             for name,item in books.items()}
    return {
        "reader": {"total":rules["total_readings"], "inventories":index,
                   "basic_law_with_annexes":sum(index[b]["readings"] for b in ("BL","AnnexI","AnnexII","AnnexIII")),
                   "synthetic_trials":rules["synthetic_cases"]},
        "paired_main_sections":{f:totals[f] for f in ("paired_main","paired_with_reader",
                                                       "paired_without_reader","caution_sections")},
        "textual_patterns":select("norms","positions routes matched"),
        "local_scope":{"pairs":local["pairs"], "review_rows":local["queue"],
                       "contrast":sum(local[k]["contrast"] for k in ("ordinance","subsidiary"))},
        "enabling_provisions":select("authority","subsidiary_entries routes generic_mentions offered offered_path_checks"),
        "authority_link_trial":authority["proposed_notice_links"],
        "numbered_reference_scope":select("citation-scope","groups by_relation by_path unconditional_resolutions"),
        "movements":select("renumbering","paired_section_notes distinct_moves former_status"),
        "list_models":select("clause-lists","paired_lists paired_items frames links"),
        "definition_scope":select("definition-scope","pairs chapters candidates unconditional_membership_decisions"),
        "appointments":select("appointments","chapters paired_blocks source_mandates"),
        "time_periods":select("temporal-periods","paired_blocks chapters sections routes profiles unconditional_deadlines"),
        "corporate_breach":select("corporate","clauses sections links daily_limb withheld_keys"),
        "day_rules":{"heading_pairs":appointed["paired_heading_dates"],
                     "scopes":{k:v["rows"] for k,v in appointed["groups"].items()}},
        "date_comparison":{"sites":dates["date_sites"], "tokens":dates["tokens"],
                           "reciprocal_changes":len(dates["contextual_review"]),
                           "selected_legal_date":dates["legal_date_selected"]},
        "legal_completeness":None,
    }


def summarize(data):
    refs = data["citations"]
    source_count = len({r["article"] for r in refs})
    roles = Counter(r["role"] for r in refs)
    kinds = Counter(r["target"].split(":")[0] for r in refs)
    definitions_report = definitions.analyze(definitions.load())
    history = data["companies"]["report"]
    def evidence(name):
        return json.loads((generate.ROOT / "results" / (name + ".json")).read_text(encoding="utf-8"))
    release = evidence("release")
    observations = evidence("findings")
    role_scan = evidence("role-scan")
    if (observations["release"] != release["release"] or release["verification"]["release"] != release["release"]
            or role_scan["audit_sha256"] != release["audit_sha256"]):
        raise ValueError("Mixed official releases")
    return {
        "scope": "Complete listed HKeL XML, targeted structural checks and selected substantive models",
        "research_cutoff": data["timeline"]["until"],
        "basic_law": {
            "article_pairs": len(data["articles"]),
            "chapters": len({a["chapter"] for a in data["articles"]}),
            "source_articles": source_count,
            "source_target_pairs": len(refs),
            "pairs_by_target_type": dict(sorted(kinds.items())),
            "expanded_occurrences": {
                lang: sum(r["mentions"][i] for r in refs) for i, lang in enumerate(("en", "tc"))
            },
            "unequal_counts": [
                {k: r[k] for k in ("article", "target", "mentions")}
                for r in refs if r["mentions"][0] != r["mentions"][1]
            ],
            "proposed_roles": dict(sorted(roles.items())),
            "selected_timeline_events": len(data["timeline"]["events"]),
        },
        "companies_ordinance_archive": history,
        "local_subsections_2014": data["subsections"]["report"],
        "selected_continuity_cases": {
            "total": len(data["continuity"]),
            "cases": [c["id"] for c in data["continuity"]],
        },
        "cap57_selected_definitions": {
            **{k: definitions_report[k] for k in ("as_of","term_count","clause_count",
                                                  "mention_count","reference_count","coverage")},
            "term_pairs": definitions_report["lexical"]["edge_count"],
            "cyclic_components": definitions_report["lexical"]["cyclic_components"],
            "cyclic_components_omitting_scope": definitions_report["without_scope"]["cyclic_components"],
        },
        "legal_defect_count": None,
        "current_hkel_corpus": {key: release[key] for key in (
            "release", "credit", "identifiers", "editions", "archives", "archive_bytes", "ref_elements",
            "member_match", "semantic_coverage")},
        "lean_validation": release["verification"],
        "substantive_models": model_summary(evidence, release["release"]),
        "hierarchy": {k: evidence("provisions")[k] for k in ("nodes", "scope", "uncompressed_sha256")},
        "bilingual_addresses": evidence("addresses"),
        "fine_level_model": {k: evidence("fines")[k] for k in ("basis", "chapters", "paired_mentions", "distinct_locations")},
        "proposed_link_changes": [{k: case[k] for k in ("chapter", "language", "temporalId", "before", "proposed")}
                                  for case in evidence("link-fixes")["cases"]],
        "metadata_contrasts": observations["distinct_documents_with_metadata_contrasts"],
        "bilingual_role_cues": role_scan["bilingual_cues"],
        "definition_scan": evidence("definition-scan")["counts"],
        "review_by_kind": observations["grouped_review_items"],
    }


def report_tsv(data):
    result = io.StringIO(newline="")
    out = csv.writer(result, delimiter="\t", lineterminator="\n")
    out.writerow(["source", "target", "en_mentions", "tc_mentions", "proposed_role", "en_note", "tc_note",
                  "en_source", "tc_source"])
    for r in data["citations"]:
        ch = data["articles"][r["article"] - 1]["chapter"]
        out.writerow([r["article"], r["target"], *r["mentions"], r["role"], r["en"], r["tc"],
                      *(data["chapterURL"].format(lang=lang, chapter=ch) for lang in ("en","tc"))])
    return result.getvalue()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    flags = parser.add_mutually_exclusive_group()
    flags.add_argument("--write", action="store_true", help="regenerate results/*.json and the bilingual TSV")
    flags.add_argument("--check", action="store_true", help="compare stored results with recomputed results")
    args = parser.parse_args()
    data = generate.load_inputs()
    report = json.dumps(summarize(data), ensure_ascii=False, indent=2) + "\n"
    if args.check or args.write:
        folder: Path = generate.ROOT / "results"
        updated = [generate.update(folder / "summary.json", report, args.check),
                   generate.update(folder / "references.tsv", report_tsv(data), args.check)]
        return 0 if all(updated) else 1
    print(report, end="")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
