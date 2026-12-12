#!/usr/bin/env python3
"""Review a Hong Kong historical citation without silently rewriting its literal target."""

from __future__ import annotations

import argparse
import json
from datetime import date
from pathlib import Path
from urllib.parse import urlsplit

DATA = Path(__file__).resolve().parents[1] / "data"
FACTS_BY_KIND = {
    "textualAmendment": set(),
    "saving": {"event"},
    "noticeSaving": {"event", "reenacted", "context", "temporal_fit"},
    "multiple": {"meeting"},
    "pending": {"pending", "event"},
}
MEETINGS = ("accounts78", "subsequent")
AGM_SUCCESSOR = "Cap. 622 s.610"


def civil_date(value: str) -> date:
    """Accept the same calendar format on every supported Python version."""
    if isinstance(value, str):
        try:
            parsed = date.fromisoformat(value)
            if parsed.isoformat() == value:
                return parsed
        except ValueError:
            pass
    raise ValueError(f"expected a valid YYYY-MM-DD date, got {value!r}")


def index_cases(rows):
    """Check the evidence and the assumptions used to select a single target."""
    if not isinstance(rows, list) or not rows:
        raise ValueError("expected a non-empty case list")
    indexed = {}
    for i, row in enumerate(rows, 1):
        if not isinstance(row, dict):
            raise ValueError(f"case {i} must be an object")
        for key in ("id", "source", "old", "date", "kind", "authority", "url", "en", "tc"):
            if not isinstance(row.get(key), str) or not row[key].strip():
                raise ValueError(f"case {i} needs a non-empty {key}")
        name, kind = row["id"], row["kind"]
        if name in indexed:
            raise ValueError(f"non-unique case identifier {name!r}")
        if kind not in FACTS_BY_KIND:
            raise ValueError(f"{name} has unknown kind {kind!r}")
        civil_date(row["date"])
        url = urlsplit(row["url"])
        if url.scheme != "https" or not url.hostname or any(c.isspace() for c in row["url"]):
            raise ValueError(f"{name} needs an HTTPS evidence URL")
        targets = row.get("candidates")
        if (not isinstance(targets, list) or not targets
                or not all(isinstance(t, str) and t.strip() for t in targets)
                or len(set(targets)) != len(targets)):
            raise ValueError(f"{name} needs distinct, non-empty candidates")
        if kind == "multiple":
            if len(targets) < 2 or AGM_SUCCESSOR not in targets:
                raise ValueError(f"{name} needs multiple candidates including {AGM_SUCCESSOR}")
        elif len(targets) != 1:
            raise ValueError(f"{name} requires exactly one candidate")
        indexed[name] = row
    return indexed


def cases():
    return index_cases(json.loads((DATA / "continuity.json").read_text(encoding="utf-8")))


def review(case_id, *, as_of: date, event: date | None = None, pending: bool | None = None,
           meeting: str | None = None, reenacted: bool | None = None,
           context: bool | None = None, temporal_fit: bool | None = None):
    """All claims are conditional on being in the exact source context in the case file."""
    row = cases().get(case_id)
    if row is None:
        raise ValueError(f"unknown case {case_id!r}")
    cutoff = civil_date(json.loads((DATA / "timeline.json").read_text(encoding="utf-8"))["until"])
    switch = civil_date(row["date"])
    kind = row["kind"]
    targets = row["candidates"]
    flags = {"pending": pending, "reenacted": reenacted, "context": context, "temporal_fit": temporal_fit}
    facts = {"event": event, "meeting": meeting, **flags}
    for key, value in facts.items():
        if value is not None and key not in FACTS_BY_KIND[kind]:
            raise ValueError(f"{key} does not apply to {case_id}")
    if type(as_of) is not date or (event is not None and type(event) is not date):
        raise ValueError("as_of and any event must be calendar dates")
    if any(v is not None and type(v) is not bool for v in flags.values()):
        raise ValueError("evidence flags must be True, False or None")
    if meeting is not None and meeting not in MEETINGS:
        raise ValueError(f"unknown meeting class {meeting!r}")
    if event is not None:
        if event > as_of:
            raise ValueError("triggering event is after the assessment date")
        if pending is True and event >= switch:
            raise ValueError("an application pending immediately before commencement must predate it")
        facts["event"] = event.isoformat()

    def result(status, use=None):
        return {"case": case_id, "as_of": as_of.isoformat(), "literal": row["old"],
                "source": row["source"], "authority": row["authority"], "url": row["url"],
                "status": status, "suggested_text": use, "candidates": targets,
                "facts": facts}

    if as_of > cutoff:
        return result("outside_snapshot")
    if as_of < switch:
        return result("consult_historical_text")
    if kind == "textualAmendment":
        return result("amendment_recorded", targets[0])
    if kind == "pending" and pending is True:
        return result("express_redirect", targets[0])
    if kind in ("saving", "noticeSaving") and event is not None and event < switch:
        return result("specific_saving", row["old"])
    if kind == "noticeSaving" and event is not None and all(
        value is True for value in (reenacted, context, temporal_fit)
    ):
        return result("corresponding_provision", targets[0])
    if kind == "multiple":
        if meeting == "accounts78":
            return result("specific_saving_with_modification", "Cap. 32 s.111(1),(5),(6) as modified")
        if meeting == "subsequent":
            return result("specified_successor", AGM_SUCCESSOR)
        return result("multiple_candidates")
    return result("review_required")


def main():
    parser = argparse.ArgumentParser(description=__doc__, allow_abbrev=False)
    try:
        names = list(cases())
    except (OSError, ValueError) as exc:
        parser.error(str(exc))
    parser.add_argument("case", choices=names)
    parser.add_argument("--as-of", required=True, type=civil_date,
                        help="Date at which the recorded change is being examined (YYYY-MM-DD)")
    parser.add_argument("--event", type=civil_date, help="Date of application or giving notice (YYYY-MM-DD)")
    parser.add_argument("--meeting", choices=MEETINGS,
                        help="AGM only. Sch. 11 s.78(1) accounts meeting or a subsequent AGM in that sequence")
    for flag, description in (
        ("pending", "Old s.333(1) application was pending immediately before commencement"),
        ("reenacted", "Notice case only. Repeal and re-enactment verified"),
        ("context", "Notice case only. Context permits the corresponding reference"),
        ("temporal-fit", "Notice case only. Time, circumstances and purpose fit"),
    ):
        group = parser.add_mutually_exclusive_group()
        group.add_argument("--" + flag, action="store_true", default=None, help=description)
        group.add_argument("--no-" + flag, action="store_false", dest=flag.replace("-", "_"),
                           default=None, help=argparse.SUPPRESS)
    parser.epilog = ("Omit an unknown fact. Use --no-pending, --no-reenacted, --no-context "
                     "or --no-temporal-fit for a known negative.")
    args = vars(parser.parse_args())
    try:
        answer = review(args.pop("case"), **args)
    except (OSError, ValueError) as exc:
        parser.error(str(exc))
    print(json.dumps(answer, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    main()
