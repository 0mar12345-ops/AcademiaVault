#!/usr/bin/env python3
"""Verifies SAT Math Center lesson content under assets/sat.

For every multiple choice question this script:
  - independently recomputes the correct numeric answer from the
    question's "check" field (using sympy if it is importable, otherwise
    a plain Python fallback), and confirms it matches the option marked
    correct;
  - checks structure: unique ids, exactly 4 options, exactly one correct
    option, non-empty hint and explanation, balanced $ signs, no em or en
    dashes, and no two identical options.

Usage: python tools/sat/verify_sat.py
Exit code is 0 if every question passes, 1 otherwise.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]
ASSETS_DIR = REPO_ROOT / "assets" / "sat"

EM_DASH = "—"
EN_DASH = "–"

try:
    import sympy

    _HAVE_SYMPY = True
except ImportError:
    _HAVE_SYMPY = False


def solve_linear_with_sympy(equation: str, variable: str) -> float:
    x = sympy.symbols(variable)
    lhs_str, rhs_str = equation.split("=", 1)
    lhs = sympy.sympify(lhs_str.strip())
    rhs = sympy.sympify(rhs_str.strip())
    solutions = sympy.solve(sympy.Eq(lhs, rhs), x)
    if not solutions:
        raise ValueError(f"no solution found for {equation!r}")
    return float(solutions[0])


def _safe_eval(expr: str, variable: str, value: float) -> float:
    # Only arithmetic on the single named variable is allowed: no builtins,
    # no names other than the variable itself.
    return eval(  # noqa: S307 - restricted globals/locals below
        expr, {"__builtins__": {}}, {variable: value}
    )


def solve_linear_plain_python(equation: str, variable: str) -> float:
    lhs_str, rhs_str = equation.split("=", 1)
    lhs_str = lhs_str.strip()
    rhs_str = rhs_str.strip()

    def f(value: float) -> float:
        return _safe_eval(lhs_str, variable, value) - _safe_eval(
            rhs_str, variable, value
        )

    # f is linear in `variable` (f(v) = slope * v + intercept), so two
    # sample points are enough to solve it exactly without any symbolic
    # math library.
    f0 = f(0.0)
    f1 = f(1.0)
    slope = f1 - f0
    if slope == 0:
        raise ValueError(f"equation {equation!r} is not a linear equation in {variable}")
    return -f0 / slope


def solve_linear(equation: str, variable: str) -> float:
    if _HAVE_SYMPY:
        return solve_linear_with_sympy(equation, variable)
    return solve_linear_plain_python(equation, variable)


def evaluate_expression_with_sympy(equation: str, variable: str, expression: str) -> float:
    x_value = solve_linear_with_sympy(equation, variable)
    x = sympy.symbols(variable)
    value = sympy.sympify(expression).subs(x, x_value)
    return float(value)


def classify_param_equation(
    lhs: str, rhs: str, variable: str, param: str, param_value: float
) -> str:
    """Returns "infinite" if the equation holds for every value of the
    variable once param is fixed, "none" if it holds for no value, or
    "unique" otherwise. Requires sympy, since this needs symbolic
    simplification rather than just solving for a number."""
    if not _HAVE_SYMPY:
        raise RuntimeError("classify_param_equation requires sympy")
    x = sympy.symbols(variable)
    k = sympy.symbols(param)
    diff = sympy.expand(
        sympy.sympify(lhs).subs(k, param_value) - sympy.sympify(rhs).subs(k, param_value)
    )
    if diff == 0:
        return "infinite"
    if not diff.has(x):
        return "none"
    return "unique"


def has_balanced_dollars(text: str) -> bool:
    return text.count("$") % 2 == 0


def has_dash(text: str) -> bool:
    return EM_DASH in text or EN_DASH in text


def student_facing_texts(question: dict) -> list[str]:
    texts = [question.get("prompt", ""), question.get("hint", ""), question.get("explanation", "")]
    for option in question.get("options", []):
        texts.append(option.get("text", ""))
    return texts


def check_question(question: dict) -> list[str]:
    """Returns a list of failure reasons; empty means the question passed."""
    failures: list[str] = []

    options = question.get("options", [])
    if len(options) != 4:
        failures.append(f"expected exactly 4 options, found {len(options)}")

    option_ids = [o.get("id") for o in options]
    if len(set(option_ids)) != len(option_ids):
        failures.append("option ids are not unique")

    option_texts = [o.get("text") for o in options]
    if len(set(option_texts)) != len(option_texts):
        failures.append("two or more options have identical text")

    correct_id = question.get("correctOptionId")
    matching = [o for o in options if o.get("id") == correct_id]
    if len(matching) != 1:
        failures.append(f"correctOptionId {correct_id!r} does not match exactly one option")

    if not question.get("hint", "").strip():
        failures.append("hint is empty")
    if not question.get("explanation", "").strip():
        failures.append("explanation is empty")

    for text in student_facing_texts(question):
        if not has_balanced_dollars(text):
            failures.append(f"unbalanced $ signs in: {text!r}")
            break
    for text in student_facing_texts(question):
        if has_dash(text):
            failures.append(f"em or en dash found in: {text!r}")
            break

    check = question.get("check")
    if check is None:
        failures.append("missing check field")
    elif matching:
        kind = check.get("kind", "solve")
        try:
            if kind == "solve":
                failures.extend(_check_solve(check, matching[0]))
            elif kind == "expression":
                failures.extend(_check_expression(check, matching[0]))
            elif kind in ("no_solution", "infinite_solutions"):
                failures.extend(_check_param_classification(check, options, correct_id, kind))
            else:
                failures.append(f"unknown check kind {kind!r}")
        except Exception as exc:  # noqa: BLE001 - reported as a failure, not raised
            failures.append(f"could not evaluate check field: {exc}")

    return failures


def _matches_expected(value: float, expected: float) -> bool:
    return abs(value - expected) <= 1e-6


def _check_solve(check: dict, correct_option: dict) -> list[str]:
    failures: list[str] = []
    computed = solve_linear(check["equation"], check["variable"])
    expected = float(check["expected"])
    if not _matches_expected(computed, expected):
        failures.append(f"check field expected {expected} but equation solves to {computed}")
        return failures
    correct_text = correct_option.get("text", "")
    try:
        option_value = float(correct_text)
    except ValueError:
        failures.append(f"correct option text {correct_text!r} is not numeric")
    else:
        if not _matches_expected(option_value, expected):
            failures.append(
                f"correct option text {correct_text!r} does not match computed answer {expected}"
            )
    return failures


def _check_expression(check: dict, correct_option: dict) -> list[str]:
    failures: list[str] = []
    if not _HAVE_SYMPY:
        failures.append("expression check kind requires sympy")
        return failures
    computed = evaluate_expression_with_sympy(
        check["equation"], check["variable"], check["expression"]
    )
    expected = float(check["expected"])
    if not _matches_expected(computed, expected):
        failures.append(
            f"check field expected {expected} but expression evaluates to {computed}"
        )
        return failures
    correct_text = correct_option.get("text", "")
    try:
        option_value = float(correct_text)
    except ValueError:
        failures.append(f"correct option text {correct_text!r} is not numeric")
    else:
        if not _matches_expected(option_value, expected):
            failures.append(
                f"correct option text {correct_text!r} does not match computed answer {expected}"
            )
    return failures


def _check_param_classification(
    check: dict, options: list[dict], correct_id: str, kind: str
) -> list[str]:
    """For "no_solution"/"infinite_solutions" questions: every option's text
    is a candidate value for the parameter. Exactly one option, the
    marked-correct one, should produce the target classification."""
    failures: list[str] = []
    if not _HAVE_SYMPY:
        failures.append(f"{kind} check kind requires sympy")
        return failures
    target = "none" if kind == "no_solution" else "infinite"
    matches: list[str] = []
    for option in options:
        option_id = option.get("id")
        text = option.get("text", "")
        try:
            param_value = float(text)
        except ValueError:
            failures.append(f"option text {text!r} is not a numeric parameter value")
            continue
        classification = classify_param_equation(
            check["lhs"], check["rhs"], check["variable"], check["param"], param_value
        )
        if classification == target:
            matches.append(option_id)
    if matches != [correct_id]:
        failures.append(
            f"expected exactly option {correct_id!r} to classify as {target!r}, "
            f"found {matches!r}"
        )
    return failures


def iter_lesson_files():
    if not ASSETS_DIR.exists():
        return
    for path in sorted(ASSETS_DIR.rglob("*.json")):
        if path.name == "roadmap.json":
            continue
        yield path


def load_roadmap() -> dict:
    roadmap_path = ASSETS_DIR / "roadmap.json"
    with roadmap_path.open("r", encoding="utf-8") as f:
        return json.load(f)


def check_roadmap_lesson_files() -> list[str]:
    """Cross-checks roadmap.json against the lesson files on disk:
    every lesson marked available (the default when the field is absent)
    must have a content file, and every content file on disk must be
    listed in the roadmap (nothing orphaned)."""
    failures: list[str] = []

    roadmap = load_roadmap()
    roadmap_lesson_ids: set[str] = set()
    available_lesson_ids: set[str] = set()
    for unit in roadmap.get("units", []):
        unit_id = unit.get("id", "<missing id>")
        for lesson in unit.get("lessons", []):
            lesson_id = lesson.get("id", "<missing id>")
            roadmap_lesson_ids.add(lesson_id)
            if lesson.get("available", True):
                available_lesson_ids.add(lesson_id)
            expected_path = ASSETS_DIR / unit_id / f"{lesson_id}.json"
            if lesson.get("available", True) and not expected_path.exists():
                failures.append(
                    f"roadmap.json: lesson {lesson_id!r} in unit {unit_id!r} is "
                    f"available but has no content file at {expected_path.relative_to(REPO_ROOT)}"
                )

    for path in iter_lesson_files():
        with path.open("r", encoding="utf-8") as f:
            lesson_file = json.load(f)
        lesson_id = lesson_file.get("id", "<missing id>")
        if lesson_id not in roadmap_lesson_ids:
            failures.append(
                f"{path.relative_to(REPO_ROOT)}: lesson {lesson_id!r} has a content "
                "file but is missing from roadmap.json"
            )

    return failures


def main() -> int:
    print(f"sympy available: {_HAVE_SYMPY}")

    all_ids: set[str] = set()
    total = 0
    passed = 0

    for path in iter_lesson_files():
        with path.open("r", encoding="utf-8") as f:
            lesson = json.load(f)

        rel_path = path.relative_to(REPO_ROOT)
        for question in lesson.get("questions", []):
            total += 1
            qid = question.get("id", "<missing id>")
            failures = check_question(question)

            if qid in all_ids:
                failures.append(f"duplicate question id {qid!r} across lesson files")
            else:
                all_ids.add(qid)

            if failures:
                print(f"FAIL {rel_path}::{qid} - {'; '.join(failures)}")
            else:
                passed += 1
                print(f"PASS {rel_path}::{qid}")

    roadmap_failures = check_roadmap_lesson_files()
    if roadmap_failures:
        print("\nRoadmap/content cross-check failures:")
        for failure in roadmap_failures:
            print(f"FAIL {failure}")
    else:
        print("\nRoadmap/content cross-check: PASS")

    print(f"\n{passed}/{total} questions passed")
    return 0 if passed == total and not roadmap_failures else 1


if __name__ == "__main__":
    sys.exit(main())
