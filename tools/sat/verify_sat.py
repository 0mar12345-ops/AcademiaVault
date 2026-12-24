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
import math
import re
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]
ASSETS_DIR = REPO_ROOT / "assets" / "sat"

EM_DASH = "—"
EN_DASH = "–"

try:
    import sympy
    from sympy.parsing.sympy_parser import (
        implicit_multiplication_application,
        parse_expr,
        standard_transformations,
    )

    _HAVE_SYMPY = True
    _MATH_PARSE_TRANSFORMATIONS = standard_transformations + (
        implicit_multiplication_application,
    )
except ImportError:
    _HAVE_SYMPY = False
    _MATH_PARSE_TRANSFORMATIONS = None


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


def _parse_equation_string(equation: str) -> "sympy.Eq":
    lhs_str, rhs_str = equation.split("=", 1)
    return sympy.Eq(sympy.sympify(lhs_str.strip()), sympy.sympify(rhs_str.strip()))


def classify_param_system(
    eq1: str, eq2: str, variables: list[str], param: str, param_value: float
) -> str:
    """Same idea as classify_param_equation, but for a system of two
    equations in two variables once the parameter is fixed."""
    if not _HAVE_SYMPY:
        raise RuntimeError("classify_param_system requires sympy")
    syms = sympy.symbols(variables)
    k = sympy.symbols(param)
    e1 = _parse_equation_string(eq1).subs(k, param_value)
    e2 = _parse_equation_string(eq2).subs(k, param_value)
    solution_set = sympy.linsolve([e1, e2], syms)
    if len(solution_set) == 0:
        return "none"
    solution_tuple = next(iter(solution_set))
    var_set = set(syms)
    for element in solution_tuple:
        if getattr(element, "free_symbols", set()) & var_set:
            return "infinite"
    return "unique"


def slope_through_points(p1: list[float], p2: list[float]) -> float:
    (x1, y1), (x2, y2) = p1, p2
    return (y2 - y1) / (x2 - x1)


def _solve_inequality_bound(inequality: str, variable: str) -> tuple[float, str]:
    """Parses a one-sided linear inequality (e.g. "2*x + 3 > 11" or the
    simplified form "x > 4") and returns (boundary, op) such that the
    inequality is equivalent to "variable op boundary". Flips op when the
    coefficient of the variable is negative, exactly like solving by
    hand."""
    if not _HAVE_SYMPY:
        raise RuntimeError("_solve_inequality_bound requires sympy")
    x = sympy.symbols(variable)
    relop = None
    for candidate in ("<=", ">=", "<", ">"):
        if candidate in inequality:
            relop = candidate
            lhs_str, rhs_str = inequality.split(candidate, 1)
            break
    if relop is None:
        raise ValueError(f"no relational operator found in {inequality!r}")
    lhs = sympy.sympify(lhs_str.strip())
    rhs = sympy.sympify(rhs_str.strip())
    diff = sympy.expand(lhs - rhs)
    coeff = diff.coeff(x, 1)
    if coeff == 0:
        raise ValueError(f"inequality {inequality!r} has no {variable} term")
    const = diff.subs(x, 0)
    boundary = float(-const / coeff)
    flip_map = {"<": ">", ">": "<", "<=": ">=", ">=": "<="}
    op = flip_map[relop] if coeff < 0 else relop
    return boundary, op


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
            elif kind == "slope_through_points":
                failures.extend(_check_slope_through_points(check, matching[0]))
            elif kind == "line_property":
                failures.extend(_check_line_property(check, matching[0]))
            elif kind == "line_through_points":
                failures.extend(_check_line_through_points(check, matching[0]))
            elif kind == "parallel_line":
                failures.extend(_check_parallel_line(check, matching[0]))
            elif kind == "perpendicular_slope_through_points":
                failures.extend(
                    _check_perpendicular_slope_through_points(check, matching[0])
                )
            elif kind == "system_solve":
                failures.extend(_check_system_solve(check, matching[0]))
            elif kind == "inequality_solve":
                failures.extend(_check_inequality_solve(check, options, correct_id))
            elif kind == "inequality_satisfies":
                failures.extend(_check_inequality_satisfies(check, options, correct_id))
            elif kind == "greatest_integer_inequality":
                failures.extend(_check_greatest_integer_inequality(check, matching[0]))
            elif kind == "polynomial_select_root":
                failures.extend(_check_polynomial_select_root(check, matching[0]))
            elif kind == "quadratic_sum":
                failures.extend(_check_quadratic_sum(check, matching[0]))
            elif kind == "quadratic_product":
                failures.extend(_check_quadratic_product(check, matching[0]))
            elif kind == "quadratic_vertex":
                failures.extend(_check_quadratic_vertex(check, matching[0]))
            elif kind == "quadratic_discriminant_classify":
                failures.extend(
                    _check_quadratic_discriminant_classify(check, options, correct_id)
                )
            elif kind == "quadratic_count":
                failures.extend(_check_quadratic_count(check, matching[0]))
            elif kind == "equivalent_expression":
                failures.extend(_check_equivalent_expression(check, options, correct_id))
            elif kind == "numeric_expression":
                failures.extend(_check_numeric_expression(check, matching[0]))
            elif kind == "expression_at_value":
                failures.extend(_check_expression_at_value(check, matching[0]))
            elif kind == "function_composition":
                failures.extend(_check_function_composition(check, matching[0]))
            elif kind == "factor_theorem_param":
                failures.extend(_check_factor_theorem_param(check, matching[0]))
            elif kind == "exponential_value":
                failures.extend(_check_exponential_value(check, matching[0]))
            elif kind == "exponential_compare_first_exceed":
                failures.extend(_check_exponential_compare_first_exceed(check, matching[0]))
            elif kind == "exponential_solve_t":
                failures.extend(_check_exponential_solve_t(check, matching[0]))
            elif kind == "exponential_ratio_first_exceed":
                failures.extend(_check_exponential_ratio_first_exceed(check, matching[0]))
            elif kind == "exponential_first_below":
                failures.extend(_check_exponential_first_below(check, matching[0]))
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
    marked-correct one, should produce the target classification. Works
    for a single equation (lhs/rhs/variable) or a system (eq1/eq2/
    variables), chosen by which keys the check field has."""
    failures: list[str] = []
    if not _HAVE_SYMPY:
        failures.append(f"{kind} check kind requires sympy")
        return failures
    target = "none" if kind == "no_solution" else "infinite"
    is_system = "eq1" in check
    matches: list[str] = []
    for option in options:
        option_id = option.get("id")
        text = option.get("text", "")
        try:
            param_value = float(text)
        except ValueError:
            failures.append(f"option text {text!r} is not a numeric parameter value")
            continue
        if is_system:
            classification = classify_param_system(
                check["eq1"], check["eq2"], check["variables"], check["param"], param_value
            )
        else:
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


def _check_numeric_result(
    computed: float, expected: float, correct_option: dict
) -> list[str]:
    """Shared tail used by every numeric check kind: confirm the
    independently computed value matches "expected", and that the
    option marked correct is that same number."""
    failures: list[str] = []
    if not _matches_expected(computed, expected):
        failures.append(f"check field expected {expected} but computed {computed}")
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


def _check_slope_through_points(check: dict, correct_option: dict) -> list[str]:
    computed = float(slope_through_points(check["p1"], check["p2"]))
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_line_property(check: dict, correct_option: dict) -> list[str]:
    if not _HAVE_SYMPY:
        return ["line_property check kind requires sympy"]
    x = sympy.symbols(check["variable"])
    expr = sympy.sympify(check["expression"])
    slope = float(sympy.diff(expr, x))
    intercept = float(expr.subs(x, 0))
    computed = slope if check["property"] == "slope" else intercept
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_line_through_points(check: dict, correct_option: dict) -> list[str]:
    p1, p2 = check["p1"], check["p2"]
    slope = slope_through_points(p1, p2)
    x1, y1 = p1
    intercept = y1 - slope * x1
    computed = float(slope if check["property"] == "slope" else intercept)
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_parallel_line(check: dict, correct_option: dict) -> list[str]:
    if not _HAVE_SYMPY:
        return ["parallel_line check kind requires sympy"]
    x = sympy.symbols(check["variable"])
    expr = sympy.sympify(check["expression"])
    slope = float(sympy.diff(expr, x))
    px, py = check["point"]
    intercept = py - slope * px
    property_ = check.get("property", "intercept")
    computed = slope if property_ == "slope" else intercept
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_perpendicular_slope_through_points(check: dict, correct_option: dict) -> list[str]:
    slope = slope_through_points(check["p1"], check["p2"])
    computed = float(-1 / slope)
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_system_solve(check: dict, correct_option: dict) -> list[str]:
    if not _HAVE_SYMPY:
        return ["system_solve check kind requires sympy"]
    syms = sympy.symbols(check["variables"])
    e1 = _parse_equation_string(check["eq1"])
    e2 = _parse_equation_string(check["eq2"])
    solutions = sympy.solve([e1, e2], syms, dict=True)
    if not solutions:
        return [f"system {check['eq1']!r}, {check['eq2']!r} has no solution"]
    solution = solutions[0]
    target_expr = sympy.sympify(check["target"])
    computed = float(target_expr.subs(solution))
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_inequality_solve(check: dict, options: list[dict], correct_id: str) -> list[str]:
    failures: list[str] = []
    if not _HAVE_SYMPY:
        failures.append("inequality_solve check kind requires sympy")
        return failures
    variable = check["variable"]
    boundary, op = _solve_inequality_bound(check["inequality"], variable)
    matches: list[str] = []
    for option in options:
        text = option.get("text", "")
        cleaned = (
            text.replace("$", "")
            .replace("\\leq", "<=")
            .replace("\\geq", ">=")
            .strip()
        )
        try:
            option_boundary, option_op = _solve_inequality_bound(cleaned, variable)
        except Exception as exc:  # noqa: BLE001 - reported as a failure, not raised
            failures.append(f"option text {text!r} could not be parsed as an inequality: {exc}")
            continue
        if option_op == op and abs(option_boundary - boundary) <= 1e-6:
            matches.append(option.get("id"))
    if matches != [correct_id]:
        failures.append(
            f"expected exactly option {correct_id!r} to match the solved inequality "
            f"({variable} {op} {boundary}), found {matches!r}"
        )
    return failures


def _check_inequality_satisfies(check: dict, options: list[dict], correct_id: str) -> list[str]:
    failures: list[str] = []
    variable = check["variable"]
    matches: list[str] = []
    for option in options:
        text = option.get("text", "")
        try:
            value = float(text)
        except ValueError:
            failures.append(f"option text {text!r} is not numeric")
            continue
        truth = bool(
            eval(  # noqa: S307 - restricted globals/locals below
                check["inequality"], {"__builtins__": {}}, {variable: value}
            )
        )
        if truth:
            matches.append(option.get("id"))
    if matches != [correct_id]:
        failures.append(
            f"expected exactly option {correct_id!r} to satisfy the inequality, "
            f"found {matches!r}"
        )
    return failures


def _check_greatest_integer_inequality(check: dict, correct_option: dict) -> list[str]:
    if not _HAVE_SYMPY:
        return ["greatest_integer_inequality check kind requires sympy"]
    boundary, op = _solve_inequality_bound(check["inequality"], check["variable"])
    direction = check["direction"]
    is_integer_boundary = abs(boundary - round(boundary)) <= 1e-9
    if direction == "greatest":
        if op == "<":
            computed = round(boundary) - 1 if is_integer_boundary else math.floor(boundary)
        elif op == "<=":
            computed = math.floor(boundary)
        else:
            return [f"direction 'greatest' expects an upper bound, got op {op!r}"]
    elif direction == "least":
        if op == ">":
            computed = round(boundary) + 1 if is_integer_boundary else math.ceil(boundary)
        elif op == ">=":
            computed = math.ceil(boundary)
        else:
            return [f"direction 'least' expects a lower bound, got op {op!r}"]
    else:
        return [f"unknown direction {direction!r}"]
    return _check_numeric_result(float(computed), float(check["expected"]), correct_option)


def _option_text_to_sympy(text: str, variable: str):
    """Parses a rendered math option like "$x^{-3}$" into a sympy
    expression, for checks that need to compare algebraic forms rather
    than plain numbers. Assumes the variable is positive, which is what
    lets sympy simplify radical/exponent identities cleanly."""
    cleaned = text.replace("$", "").replace("\\cdot", "*").replace(" ", "")
    cleaned = re.sub(r"\^\{([^}]*)\}", r"**(\1)", cleaned)
    cleaned = cleaned.replace("^", "**")
    cleaned = cleaned.replace("{", "(").replace("}", ")")
    x = sympy.symbols(variable, positive=True)
    return parse_expr(
        cleaned, local_dict={variable: x}, transformations=_MATH_PARSE_TRANSFORMATIONS
    )


def _check_polynomial_select_root(check: dict, correct_option: dict) -> list[str]:
    if not _HAVE_SYMPY:
        return ["polynomial_select_root check kind requires sympy"]
    x = sympy.symbols(check["variable"])
    expr = sympy.sympify(check["expression"])
    roots = sorted(
        float(r) for r in sympy.solve(sympy.Eq(expr, 0), x) if r.is_real
    )
    select = check["select"]
    if select == "greater":
        computed = roots[-1]
    elif select == "smaller":
        computed = roots[0]
    elif select == "positive":
        positives = [r for r in roots if r > 0]
        if len(positives) != 1:
            return [f"expected exactly one positive root, found {positives!r}"]
        computed = positives[0]
    elif select == "negative":
        negatives = [r for r in roots if r < 0]
        if len(negatives) != 1:
            return [f"expected exactly one negative root, found {negatives!r}"]
        computed = negatives[0]
    else:
        return [f"unknown select {select!r}"]
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_quadratic_sum(check: dict, correct_option: dict) -> list[str]:
    computed = -float(check["b"]) / float(check["a"])
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_quadratic_product(check: dict, correct_option: dict) -> list[str]:
    computed = float(check["c"]) / float(check["a"])
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_quadratic_vertex(check: dict, correct_option: dict) -> list[str]:
    a, b, c = float(check["a"]), float(check["b"]), float(check["c"])
    vx = -b / (2 * a)
    vy = a * vx**2 + b * vx + c
    computed = vx if check["property"] == "x" else vy
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_quadratic_discriminant_classify(
    check: dict, options: list[dict], correct_id: str
) -> list[str]:
    failures: list[str] = []
    if not _HAVE_SYMPY:
        failures.append("quadratic_discriminant_classify check kind requires sympy")
        return failures
    a = float(check["a"])
    b = float(check["b"])
    param = sympy.symbols(check["param"])
    c_expr = sympy.sympify(check["c_expr"])
    target = check["target"]
    matches: list[str] = []
    for option in options:
        text = option.get("text", "")
        try:
            value = float(text)
        except ValueError:
            failures.append(f"option text {text!r} is not a numeric parameter value")
            continue
        c = float(c_expr.subs(param, value))
        discriminant = b**2 - 4 * a * c
        if abs(discriminant) <= 1e-9:
            classification = "one"
        elif discriminant > 0:
            classification = "two"
        else:
            classification = "none"
        if classification == target:
            matches.append(option.get("id"))
    if matches != [correct_id]:
        failures.append(
            f"expected exactly option {correct_id!r} to classify as {target!r}, "
            f"found {matches!r}"
        )
    return failures


_QUADRATIC_COUNT_LABELS = {
    "none": "Zero real solutions",
    "one": "One real solution",
    "two": "Two real solutions",
}


def _check_quadratic_count(check: dict, correct_option: dict) -> list[str]:
    a, b, c = float(check["a"]), float(check["b"]), float(check["c"])
    discriminant = b**2 - 4 * a * c
    if abs(discriminant) <= 1e-9:
        classification = "one"
    elif discriminant > 0:
        classification = "two"
    else:
        classification = "none"
    expected_label = _QUADRATIC_COUNT_LABELS[check["expected"]]
    correct_text = correct_option.get("text", "")
    if classification != check["expected"]:
        return [
            f"computed discriminant classification {classification!r} does not match "
            f"expected {check['expected']!r}"
        ]
    if correct_text != expected_label:
        return [
            f"correct option text {correct_text!r} does not match expected label "
            f"{expected_label!r}"
        ]
    return []


def _check_equivalent_expression(
    check: dict, options: list[dict], correct_id: str
) -> list[str]:
    failures: list[str] = []
    if not _HAVE_SYMPY:
        failures.append("equivalent_expression check kind requires sympy")
        return failures
    variable = check["variable"]
    x = sympy.symbols(variable, positive=True)
    target = parse_expr(
        check["expression"].replace("^", "**"),
        local_dict={variable: x},
        transformations=_MATH_PARSE_TRANSFORMATIONS,
    )
    matches: list[str] = []
    for option in options:
        text = option.get("text", "")
        try:
            option_expr = _option_text_to_sympy(text, variable)
        except Exception as exc:  # noqa: BLE001 - reported as a failure, not raised
            failures.append(f"option text {text!r} could not be parsed as an expression: {exc}")
            continue
        if sympy.simplify(target - option_expr) == 0:
            matches.append(option.get("id"))
    if matches != [correct_id]:
        failures.append(
            f"expected exactly option {correct_id!r} to be equivalent to the target "
            f"expression, found {matches!r}"
        )
    return failures


def _check_numeric_expression(check: dict, correct_option: dict) -> list[str]:
    if not _HAVE_SYMPY:
        return ["numeric_expression check kind requires sympy"]
    computed = float(sympy.sympify(check["expression"]))
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_expression_at_value(check: dict, correct_option: dict) -> list[str]:
    if not _HAVE_SYMPY:
        return ["expression_at_value check kind requires sympy"]
    x = sympy.symbols(check["variable"])
    expr = sympy.sympify(check["expression"])
    computed = float(expr.subs(x, check["value"]))
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_function_composition(check: dict, correct_option: dict) -> list[str]:
    if not _HAVE_SYMPY:
        return ["function_composition check kind requires sympy"]
    x = sympy.symbols(check["variable"])
    inner = sympy.sympify(check["inner_expression"])
    outer = sympy.sympify(check["outer_expression"])
    inner_value = inner.subs(x, check["value"])
    computed = float(outer.subs(x, inner_value))
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_factor_theorem_param(check: dict, correct_option: dict) -> list[str]:
    if not _HAVE_SYMPY:
        return ["factor_theorem_param check kind requires sympy"]
    x = sympy.symbols(check["variable"])
    k = sympy.symbols(check["param"])
    expr = sympy.sympify(check["expression"])
    eq = expr.subs(x, check["root_value"])
    solutions = sympy.solve(sympy.Eq(eq, 0), k)
    if not solutions:
        return [f"no solution for {check['param']} found"]
    computed = float(solutions[0])
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_exponential_value(check: dict, correct_option: dict) -> list[str]:
    computed = float(check["initial"]) * float(check["factor"]) ** float(check["periods"])
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_exponential_compare_first_exceed(check: dict, correct_option: dict) -> list[str]:
    initial_a, factor_a = float(check["initial_a"]), float(check["factor_a"])
    initial_b, factor_b = float(check["initial_b"]), float(check["factor_b"])
    computed = None
    for t in range(0, 200):
        if initial_a * factor_a**t > initial_b * factor_b**t:
            computed = t
            break
    if computed is None:
        return ["A never exceeds B within 200 periods"]
    return _check_numeric_result(float(computed), float(check["expected"]), correct_option)


def _check_exponential_solve_t(check: dict, correct_option: dict) -> list[str]:
    initial = float(check["initial"])
    factor = float(check["factor"])
    target = float(check["target"])
    computed = math.log(target / initial) / math.log(factor)
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_exponential_ratio_first_exceed(check: dict, correct_option: dict) -> list[str]:
    initial_a, factor_a = float(check["initial_a"]), float(check["factor_a"])
    initial_b, factor_b = float(check["initial_b"]), float(check["factor_b"])
    ratio = float(check["ratio"])
    computed = None
    for t in range(0, 200):
        if initial_b * factor_b**t >= ratio * initial_a * factor_a**t:
            computed = t
            break
    if computed is None:
        return ["ratio condition never satisfied within 200 periods"]
    return _check_numeric_result(float(computed), float(check["expected"]), correct_option)


def _check_exponential_first_below(check: dict, correct_option: dict) -> list[str]:
    initial = float(check["initial"])
    factor = float(check["factor"])
    threshold = float(check["threshold"])
    computed = None
    for t in range(0, 200):
        if initial * factor**t < threshold:
            computed = t
            break
    if computed is None:
        return ["value never drops below threshold within 200 periods"]
    return _check_numeric_result(float(computed), float(check["expected"]), correct_option)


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
                continue
            if lesson.get("available", True) and expected_path.exists():
                with expected_path.open("r", encoding="utf-8") as f:
                    content_title = json.load(f).get("title")
                roadmap_title = lesson.get("title")
                if content_title != roadmap_title:
                    failures.append(
                        f"roadmap.json: lesson {lesson_id!r} title {roadmap_title!r} "
                        f"does not match its lesson file's title {content_title!r}"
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
