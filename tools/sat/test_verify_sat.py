#!/usr/bin/env python3
"""Tests tools/sat/verify_sat.py's question-level checks against the
fixtures in tools/sat/fixtures/ (not under assets/sat, so neither the
app nor the content verifier's own asset scan ever sees them): one good
question per new kind (numeric, graph, table, scatter, bars, geometry,
explorer) must pass check_question(), and six deliberately bad variants
must each fail it. Also exercises the numeric decimal-places rule
directly, without a fixture file.

Usage: python tools/sat/test_verify_sat.py
Exit code is 0 if every fixture and inline case behaves as expected,
1 otherwise.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from verify_sat import check_question  # noqa: E402

FIXTURES_DIR = Path(__file__).resolve().parent / "fixtures"

GOOD_FIXTURES = [
    "numeric_good.json",
    "graph_good.json",
    "table_good.json",
    "scatter_good.json",
    "bars_good.json",
    "geometry_good.json",
    "explorer_good.json",
    "graph_consistency_good.json",
    "table_consistency_good.json",
    "geometry_consistency_good.json",
    "spread_compare_reasoned_good.json",
    "geometry_visibility_good_prompt_stated.json",
]

BAD_FIXTURES = [
    "numeric_bad_wrong_answer.json",
    "graph_bad_point_off_curve.json",
    "geometry_bad_unknown_label.json",
    "figure_bad_missing_alt.json",
    "explorer_bad_unknown_variable.json",
    "shade_bad_missing_curve.json",
    "graph_consistency_bad_mismatch.json",
    "table_consistency_bad_mismatch.json",
    "geometry_consistency_bad_mismatch.json",
    "spread_compare_reasoned_bad_wrong_machine.json",
    "graph_bad_alt_reveals_equation.json",
    "numeric_bad_alt_reveals_answer.json",
    "geometry_visibility_bad_hidden_square_side.json",
    "geometry_bad_duplicate_side_label.json",
]


def _load(name: str) -> dict:
    with (FIXTURES_DIR / name).open("r", encoding="utf-8") as f:
        return json.load(f)


def main() -> int:
    ok = True

    for name in GOOD_FIXTURES:
        failures = check_question(_load(name))
        if failures:
            ok = False
            print(f"FAIL (expected to pass) {name}: {'; '.join(failures)}")
        else:
            print(f"PASS {name} correctly passes")

    for name in BAD_FIXTURES:
        failures = check_question(_load(name))
        if not failures:
            ok = False
            print(f"FAIL (expected to fail, but passed) {name}")
        else:
            print(f"PASS {name} correctly fails: {'; '.join(failures)}")

    # Numeric decimal-places rule, exercised directly rather than via a
    # fixture file: a repeating decimal like 1/3 must be rejected unless
    # alsoAccept carries its 3- and 4-decimal rounded/truncated forms.
    third_base = {
        "id": "fx-decimal-places",
        "type": "numeric",
        "prompt": "What is $1/3$ written as a decimal?",
        "answer": 1 / 3,
        "hint": "Divide 1 by 3.",
        "explanation": "1 divided by 3 is 0.333 repeating.",
        "difficulty": "easy",
        "skill": "fixture",
        "check": {"kind": "solve", "equation": "3*x = 1", "variable": "x", "expected": 1 / 3},
    }

    without_also_accept = dict(third_base)
    failures = check_question(without_also_accept)
    if not failures:
        ok = False
        print("FAIL (expected to fail, but passed) decimal-places without alsoAccept")
    else:
        print(f"PASS decimal-places without alsoAccept correctly fails: {'; '.join(failures)}")

    with_also_accept = dict(third_base)
    with_also_accept["alsoAccept"] = [0.333, 0.334, 0.3333, 0.3334]
    failures = check_question(with_also_accept)
    if failures:
        ok = False
        print(f"FAIL (expected to pass) decimal-places with alsoAccept: {'; '.join(failures)}")
    else:
        print("PASS decimal-places with alsoAccept correctly passes")

    print()
    print("All fixtures behaved as expected." if ok else "Some fixtures did not behave as expected.")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
