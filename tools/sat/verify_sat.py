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
import statistics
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


def _is_number(value) -> bool:
    return isinstance(value, (int, float)) and not isinstance(value, bool)


def _is_min_max_pair(value) -> bool:
    return (
        isinstance(value, list)
        and len(value) == 2
        and all(_is_number(v) for v in value)
        and value[0] < value[1]
    )


def _eval_curve_expr(
    expr: str, x_value: float, extra_vars: dict[str, float] | None = None
) -> float:
    """Independently evaluates a figure curve's expr string at a given x
    (and, for an explorer's slider variables, their current values) using
    sympy, rejecting any symbol other than "x" and the given extra_vars so
    a figure can never reference an unexpected name."""
    if not _HAVE_SYMPY:
        raise RuntimeError("curve evaluation requires sympy")
    extra_vars = extra_vars or {}
    allowed = {"x"} | set(extra_vars)
    parsed = sympy.sympify(expr)
    free_names = {str(s) for s in parsed.free_symbols}
    if not free_names <= allowed:
        raise ValueError(f"uses unexpected symbol(s) {sorted(free_names - allowed)!r}")
    subs = {sympy.Symbol("x"): x_value}
    for name, value in extra_vars.items():
        subs[sympy.Symbol(name)] = value
    return float(parsed.subs(subs))


def _check_graph_schema(
    figure: dict, context: str, extra_vars: dict[str, float] | None = None
) -> list[str]:
    failures: list[str] = []
    for name in ("xRange", "yRange"):
        if not _is_min_max_pair(figure.get(name)):
            failures.append(f"{context}: \"{name}\" must be a [min, max] pair with min < max")

    curves = figure.get("curves", [])
    if not isinstance(curves, list):
        failures.append(f"{context}: \"curves\" must be a list")
        curves = []
    parsed_exprs: list[str | None] = []
    for i, curve in enumerate(curves):
        expr = curve.get("expr") if isinstance(curve, dict) else None
        if not isinstance(expr, str) or not expr.strip():
            failures.append(f"{context}: curve {i} is missing a non-empty \"expr\"")
            parsed_exprs.append(None)
            continue
        try:
            _eval_curve_expr(expr, 0.0, extra_vars)
        except Exception as exc:  # noqa: BLE001 - reported as a failure, not raised
            failures.append(f"{context}: curve {i} expr {expr!r} could not be evaluated: {exc}")
            parsed_exprs.append(None)
        else:
            parsed_exprs.append(expr)
        domain = curve.get("domain") if isinstance(curve, dict) else None
        if domain is not None and not _is_min_max_pair(domain):
            failures.append(f"{context}: curve {i} \"domain\" must be a [min, max] pair with min < max")

    points = figure.get("points", [])
    if isinstance(points, list):
        for i, point in enumerate(points):
            if not isinstance(point, dict) or not _is_number(point.get("x")) or not _is_number(
                point.get("y")
            ):
                failures.append(f"{context}: point {i} must have numeric \"x\" and \"y\"")
                continue
            on_curve = point.get("onCurve")
            if on_curve is None:
                continue
            if not isinstance(on_curve, int) or on_curve < 0 or on_curve >= len(curves):
                failures.append(f"{context}: point {i} \"onCurve\" index out of range")
            elif parsed_exprs[on_curve] is not None:
                try:
                    computed_y = _eval_curve_expr(
                        parsed_exprs[on_curve], float(point["x"]), extra_vars
                    )
                except Exception as exc:  # noqa: BLE001 - reported as a failure, not raised
                    failures.append(f"{context}: point {i} could not be checked against its curve: {exc}")
                else:
                    if not _matches_expected(computed_y, float(point["y"])):
                        failures.append(
                            f"{context}: point {i} claims onCurve {on_curve} but the curve "
                            f"evaluates to {computed_y} at x={point['x']}, not {point['y']}"
                        )
    else:
        failures.append(f"{context}: \"points\" must be a list")

    shade = figure.get("shade")
    if shade is not None:
        if not isinstance(shade, dict):
            failures.append(f"{context}: \"shade\" must be an object")
        else:
            if shade.get("side") not in ("above", "below"):
                failures.append(f"{context}: shade \"side\" must be \"above\" or \"below\"")
            curve_idx = shade.get("curve")
            if not isinstance(curve_idx, int) or curve_idx < 0 or curve_idx >= len(curves):
                failures.append(f"{context}: shade \"curve\" index out of range")
            for key in ("from", "to"):
                if not _is_number(shade.get(key)):
                    failures.append(f"{context}: shade \"{key}\" must be a number")
    return failures


def _check_table_schema(figure: dict, context: str) -> list[str]:
    failures: list[str] = []
    headers = figure.get("headers")
    if not (isinstance(headers, list) and headers and all(isinstance(h, str) for h in headers)):
        failures.append(f"{context}: table \"headers\" must be a non-empty list of strings")
        return failures
    rows = figure.get("rows")
    if not (isinstance(rows, list) and rows):
        failures.append(f"{context}: table \"rows\" must be a non-empty list")
        return failures
    for i, row in enumerate(rows):
        if not isinstance(row, list) or len(row) != len(headers):
            failures.append(f"{context}: row {i} must have {len(headers)} cells")
    return failures


def _check_scatter_schema(figure: dict, context: str) -> list[str]:
    failures: list[str] = []
    for name in ("xRange", "yRange"):
        if not _is_min_max_pair(figure.get(name)):
            failures.append(f"{context}: \"{name}\" must be a [min, max] pair with min < max")
    points = figure.get("points")
    if not (isinstance(points, list) and points):
        failures.append(f"{context}: scatter \"points\" must be a non-empty list")
    else:
        for i, p in enumerate(points):
            if not isinstance(p, dict) or not _is_number(p.get("x")) or not _is_number(p.get("y")):
                failures.append(f"{context}: point {i} must have numeric \"x\" and \"y\"")
    trend = figure.get("trendLine")
    if trend is not None:
        expr = trend.get("expr") if isinstance(trend, dict) else None
        if not isinstance(expr, str) or not expr.strip():
            failures.append(f"{context}: trendLine is missing a non-empty \"expr\"")
        else:
            try:
                _eval_curve_expr(expr, 0.0)
            except Exception as exc:  # noqa: BLE001 - reported as a failure, not raised
                failures.append(f"{context}: trendLine expr {expr!r} could not be evaluated: {exc}")
    return failures


def _check_bars_schema(figure: dict, context: str) -> list[str]:
    failures: list[str] = []
    labels = figure.get("labels")
    if not (isinstance(labels, list) and labels and all(isinstance(l, str) for l in labels)):
        failures.append(f"{context}: bars \"labels\" must be a non-empty list of strings")
        return failures
    values = figure.get("values")
    if not (
        isinstance(values, list)
        and len(values) == len(labels)
        and all(_is_number(v) for v in values)
    ):
        failures.append(f"{context}: bars \"values\" must be numbers matching \"labels\" in length")
    y_range = figure.get("yRange")
    if y_range is not None and not _is_min_max_pair(y_range):
        failures.append(f"{context}: \"yRange\" must be a [min, max] pair with min < max")
    return failures


def _check_geometry_schema(figure: dict, context: str) -> list[str]:
    failures: list[str] = []
    raw_points = figure.get("points")
    if not (isinstance(raw_points, list) and raw_points):
        failures.append(f"{context}: geometry \"points\" must be a non-empty list")
        return failures

    labels: set[str] = set()
    for p in raw_points:
        if not isinstance(p, dict):
            failures.append(f"{context}: a geometry point must be an object")
            continue
        label = p.get("label")
        if not isinstance(label, str) or not label:
            failures.append(f"{context}: a geometry point is missing a non-empty \"label\"")
            continue
        if label in labels:
            failures.append(f"{context}: duplicate geometry point label {label!r}")
            continue
        if not _is_number(p.get("x")) or not _is_number(p.get("y")):
            failures.append(f"{context}: geometry point {label!r} must have numeric \"x\" and \"y\"")
            continue
        labels.add(label)

    def check_label(label: object, where: str) -> None:
        if label not in labels:
            failures.append(f"{context}: {where} references unknown point {label!r}")

    for poly in figure.get("polygons", []) or []:
        pts = poly.get("points") if isinstance(poly, dict) else None
        if not (isinstance(pts, list) and len(pts) >= 3 and all(isinstance(l, str) for l in pts)):
            failures.append(f"{context}: a polygon needs at least 3 point labels")
            continue
        for label in pts:
            check_label(label, "a polygon")

    for circle in figure.get("circles", []) or []:
        if not isinstance(circle, dict):
            failures.append(f"{context}: a circle must be an object")
            continue
        center = circle.get("center")
        if not isinstance(center, str):
            failures.append(f"{context}: a circle is missing \"center\"")
        else:
            check_label(center, "a circle")
        if not _is_number(circle.get("radius")):
            failures.append(f"{context}: a circle is missing a numeric \"radius\"")

    for side in figure.get("sideLabels", []) or []:
        if not isinstance(side, dict):
            failures.append(f"{context}: a sideLabel must be an object")
            continue
        for key in ("from", "to"):
            value = side.get(key)
            if not isinstance(value, str):
                failures.append(f"{context}: sideLabel is missing \"{key}\"")
            else:
                check_label(value, "a sideLabel")
        if not isinstance(side.get("text"), str) or not side.get("text"):
            failures.append(f"{context}: sideLabel is missing non-empty \"text\"")

    for angle in figure.get("angleLabels", []) or []:
        if not isinstance(angle, dict):
            failures.append(f"{context}: an angleLabel must be an object")
            continue
        at = angle.get("at")
        if not isinstance(at, str):
            failures.append(f"{context}: angleLabel is missing \"at\"")
        else:
            check_label(at, "an angleLabel")
        if not isinstance(angle.get("text"), str) or not angle.get("text"):
            failures.append(f"{context}: angleLabel is missing non-empty \"text\"")

    for mark in figure.get("rightAngleMarks", []) or []:
        if not isinstance(mark, dict):
            failures.append(f"{context}: a rightAngleMark must be an object")
            continue
        at = mark.get("at")
        if not isinstance(at, str):
            failures.append(f"{context}: rightAngleMark is missing \"at\"")
        else:
            check_label(at, "a rightAngleMark")

    return failures


def _check_figure_schema(
    figure: object, context: str, extra_vars: dict[str, float] | None = None
) -> list[str]:
    """Validates an optional figure object (on a lesson intro, a question,
    or nested inside an explorer). Returns [] when figure is None."""
    if figure is None:
        return []
    if not isinstance(figure, dict):
        return [f"{context}: figure must be an object"]

    failures: list[str] = []
    alt = figure.get("alt")
    if not isinstance(alt, str) or not alt.strip():
        failures.append(f"{context}: figure is missing non-empty \"alt\" text")

    kind = figure.get("kind")
    figure_context = f"{context} figure ({kind})"
    if kind == "graph":
        failures.extend(_check_graph_schema(figure, figure_context, extra_vars))
    elif kind == "table":
        failures.extend(_check_table_schema(figure, figure_context))
    elif kind == "scatter":
        failures.extend(_check_scatter_schema(figure, figure_context))
    elif kind == "bars":
        failures.extend(_check_bars_schema(figure, figure_context))
    elif kind == "geometry":
        failures.extend(_check_geometry_schema(figure, figure_context))
    else:
        failures.append(f"{context}: unknown figure kind {kind!r}")
    return failures


def _check_explorer_schema(explorer: object, context: str) -> list[str]:
    """Validates an optional explorer object. Returns [] when explorer is
    None. The nested figure is always a "graph", and may reference the
    slider names as extra variables in its curve expressions."""
    if explorer is None:
        return []
    if not isinstance(explorer, dict):
        return [f"{context}: explorer must be an object"]

    failures: list[str] = []
    sliders = explorer.get("sliders")
    slider_names: set[str] = set()
    if not (isinstance(sliders, list) and sliders):
        failures.append(f"{context}: explorer \"sliders\" must be a non-empty list")
    else:
        names: list[str] = []
        for i, slider in enumerate(sliders):
            if not isinstance(slider, dict):
                failures.append(f"{context}: slider {i} must be an object")
                continue
            name = slider.get("name")
            if not isinstance(name, str) or not name:
                failures.append(f"{context}: slider {i} is missing a non-empty \"name\"")
                continue
            names.append(name)
            min_v, max_v, step, start = (slider.get(k) for k in ("min", "max", "step", "start"))
            if not all(_is_number(v) for v in (min_v, max_v, step, start)):
                failures.append(f"{context}: slider {name!r} must have numeric min/max/step/start")
                continue
            if min_v >= max_v:
                failures.append(f"{context}: slider {name!r} must have min < max")
            if step <= 0:
                failures.append(f"{context}: slider {name!r} step must be positive")
            if start < min_v or start > max_v:
                failures.append(f"{context}: slider {name!r} start must be within min..max")
        if len(set(names)) != len(names):
            failures.append(f"{context}: explorer slider names are not unique")
        slider_names = set(names)

    figure = explorer.get("figure")
    if not isinstance(figure, dict):
        failures.append(f"{context}: explorer requires a \"figure\" object")
    else:
        kind = figure.get("kind", "graph")
        if kind != "graph":
            failures.append(f"{context}: explorer figure must be of kind \"graph\"")
        merged = {**figure, "kind": "graph"}
        failures.extend(
            _check_figure_schema(merged, context, extra_vars={n: 0.0 for n in slider_names})
        )
    return failures


def check_question(question: dict) -> list[str]:
    """Returns a list of failure reasons; empty means the question passed."""
    failures: list[str] = []
    qid = question.get("id", "<missing id>")

    qtype = question.get("type", "mc")
    if qtype not in ("mc", "numeric"):
        return [f"unknown question type {qtype!r}"]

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

    failures.extend(_check_figure_schema(question.get("figure"), f"question {qid!r}"))
    failures.extend(_check_explorer_schema(question.get("explorer"), f"question {qid!r}"))
    failures.extend(_check_figure_alt_leakage(question))
    failures.extend(_check_figure_label_overlap(question.get("figure")))

    if qtype == "numeric":
        answer = question.get("answer")
        if not _is_number(answer):
            failures.append(f"numeric question \"answer\" {answer!r} is not a number")
            return failures
        also_accept = question.get("alsoAccept", [])
        if not isinstance(also_accept, list) or any(not _is_number(v) for v in also_accept):
            failures.append(f"\"alsoAccept\" {also_accept!r} must be a list of numbers")
            return failures
        failures.extend(
            _check_numeric_decimal_places(float(answer), [float(v) for v in also_accept])
        )
        correct_id = "_answer"
        matching = [{"id": "_answer", "text": str(float(answer))}]
        options = matching
    else:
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
            elif kind == "exponential_equation_solve":
                failures.extend(_check_exponential_equation_solve(check, matching[0]))
            elif kind == "ratio_rate_conversion":
                failures.extend(_check_ratio_rate_conversion(check, matching[0]))
            elif kind == "combined_rate_time":
                failures.extend(_check_combined_rate_time(check, matching[0]))
            elif kind == "percent_change":
                failures.extend(_check_percent_change(check, matching[0]))
            elif kind == "successive_percent":
                failures.extend(_check_successive_percent(check, matching[0]))
            elif kind == "successive_percent_find_original":
                failures.extend(_check_successive_percent_find_original(check, matching[0]))
            elif kind == "percent_of_percent":
                failures.extend(_check_percent_of_percent(check, matching[0]))
            elif kind == "statistic_value":
                failures.extend(_check_statistic_value(check, matching[0]))
            elif kind == "statistic_after_insert":
                failures.extend(_check_statistic_after_insert(check, matching[0]))
            elif kind == "spread_compare":
                failures.extend(_check_spread_compare(check, matching[0]))
            elif kind == "simple_probability":
                failures.extend(_check_simple_probability(check, matching[0]))
            elif kind == "two_way_table_probability":
                failures.extend(_check_two_way_table_probability(check, matching[0]))
            elif kind == "composite_area":
                failures.extend(_check_composite_area(check, matching[0]))
            elif kind == "solid_volume":
                failures.extend(_check_solid_volume(check, matching[0]))
            elif kind == "solid_volume_fill_time":
                failures.extend(_check_solid_volume_fill_time(check, matching[0]))
            elif kind == "similar_triangle_side":
                failures.extend(_check_similar_triangle_side(check, matching[0]))
            elif kind == "pythagorean_side":
                failures.extend(_check_pythagorean_side(check, matching[0]))
            elif kind == "special_right_triangle_side":
                failures.extend(_check_special_right_triangle_side(check, matching[0]))
            elif kind == "arc_length":
                failures.extend(_check_arc_length(check, matching[0]))
            elif kind == "sector_area":
                failures.extend(_check_sector_area(check, matching[0]))
            elif kind == "circle_equation_property":
                failures.extend(_check_circle_equation_property(check, matching[0]))
            elif kind == "right_triangle_trig":
                failures.extend(_check_right_triangle_trig(check, matching[0]))
            elif kind == "right_triangle_angle_side":
                failures.extend(_check_right_triangle_angle_side(check, matching[0]))
            elif kind == "trig_complementary":
                failures.extend(_check_trig_complementary(check, matching[0]))
            elif kind == "degrees_radians_convert":
                failures.extend(_check_degrees_radians_convert(check, matching[0]))
            elif kind == "figure_curve_value":
                failures.extend(
                    _check_figure_curve_value(check, question.get("figure"), matching[0])
                )
            elif kind == "figure_bar_value":
                failures.extend(
                    _check_figure_bar_value(check, question.get("figure"), matching[0])
                )
            elif kind == "figure_table_lookup":
                failures.extend(
                    _check_figure_table_lookup(check, question.get("figure"), matching[0])
                )
            elif kind == "figure_scatter_trend":
                failures.extend(
                    _check_figure_scatter_trend(check, question.get("figure"), matching[0])
                )
            elif kind == "figure_geometry_length":
                failures.extend(
                    _check_figure_geometry_length(check, question.get("figure"), matching[0])
                )
            elif kind == "figure_scatter_trend_interpretation":
                failures.extend(
                    _check_figure_scatter_trend_interpretation(
                        check, question.get("figure"), matching[0]
                    )
                )
            elif kind == "frequency_table_statistic":
                failures.extend(_check_frequency_table_statistic(check, matching[0]))
            elif kind == "spread_compare_reasoned":
                failures.extend(_check_spread_compare_reasoned(check, matching[0]))
            elif kind == "perpendicular_line_through_points":
                failures.extend(_check_perpendicular_line_through_points(check, matching[0]))
            elif kind == "percent_volume_transfer":
                failures.extend(_check_percent_volume_transfer(check, matching[0]))
            else:
                failures.append(f"unknown check kind {kind!r}")
        except Exception as exc:  # noqa: BLE001 - reported as a failure, not raised
            failures.append(f"could not evaluate check field: {exc}")

        failures.extend(_check_figure_consistency(question.get("figure"), check))
        failures.extend(
            _check_geometry_visibility(question.get("figure"), check, question.get("prompt", ""))
        )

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
    if property_ == "slope":
        computed = slope
    elif property_ == "intercept":
        computed = intercept
    elif property_ == "x_intercept":
        if slope == 0:
            return ["parallel_line: a horizontal line has no x-intercept"]
        computed = -intercept / slope
    else:
        return [f"parallel_line: unknown property {property_!r}"]
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_perpendicular_slope_through_points(check: dict, correct_option: dict) -> list[str]:
    slope = slope_through_points(check["p1"], check["p2"])
    computed = float(-1 / slope)
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_perpendicular_line_through_points(check: dict, correct_option: dict) -> list[str]:
    """Entirely from raw givens: p1/p2 define the original line (its slope
    is never pre-computed by hand), and the perpendicular line passes
    through "point". No hand-derived intermediate value is passed in."""
    slope = slope_through_points(check["p1"], check["p2"])
    if slope == 0:
        return ["perpendicular_line_through_points: cannot be perpendicular to a horizontal line"]
    perp_slope = -1 / slope
    px, py = check["point"]
    intercept = py - perp_slope * px
    property_ = check.get("property", "intercept")
    if property_ == "slope":
        computed = perp_slope
    elif property_ == "intercept":
        computed = intercept
    elif property_ == "x_intercept":
        if perp_slope == 0:
            return ["perpendicular_line_through_points: a horizontal line has no x-intercept"]
        computed = -intercept / perp_slope
    else:
        return [f"perpendicular_line_through_points: unknown property {property_!r}"]
    return _check_numeric_result(float(computed), float(check["expected"]), correct_option)


def _check_percent_volume_transfer(check: dict, correct_option: dict) -> list[str]:
    """Entirely from raw givens: a percent of a "from" solid's volume is
    poured into a "to" solid of a given shape, and the missing dimension
    of the "to" solid ("solve_for") is solved for. No intermediate volume
    number is ever hand-computed and passed in."""
    if not _HAVE_SYMPY:
        return ["percent_volume_transfer check kind requires sympy"]
    from_volume = _solid_volume(check["from_shape"], check["from_params"])
    from_coeff = sympy.simplify(from_volume / sympy.pi)
    target_coeff = from_coeff * sympy.Rational(check["percent"], 100)
    to_params = dict(check["to_params"])
    solve_for = check["solve_for"]
    unknown = sympy.symbols(solve_for)
    to_params[solve_for] = unknown
    to_volume = _solid_volume(check["to_shape"], to_params)
    to_coeff = sympy.simplify(to_volume / sympy.pi)
    solutions = sympy.solve(sympy.Eq(to_coeff, target_coeff), unknown)
    if not solutions:
        return [f"percent_volume_transfer: no solution found for {solve_for!r}"]
    computed = float(solutions[0])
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


def _check_exponential_equation_solve(check: dict, correct_option: dict) -> list[str]:
    if not _HAVE_SYMPY:
        return ["exponential_equation_solve check kind requires sympy"]
    x = sympy.symbols(check["variable"])
    lhs = sympy.sympify(check["lhs"])
    rhs = sympy.sympify(check["rhs"])
    log_eq = sympy.Eq(
        sympy.expand_log(sympy.log(lhs), force=True),
        sympy.expand_log(sympy.log(rhs), force=True),
    )
    solutions = sympy.solve(log_eq, x)
    if not solutions:
        return [f"no solution found for {check['lhs']} = {check['rhs']}"]
    computed = float(solutions[0])
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_ratio_rate_conversion(check: dict, correct_option: dict) -> list[str]:
    computed = float(check["rate"]) * float(check["value"]) / float(check["unit_ratio"])
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_combined_rate_time(check: dict, correct_option: dict) -> list[str]:
    computed = float(check["total"]) / (float(check["rate_a"]) + float(check["rate_b"]))
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _percent_factor(percent: float, direction: str) -> float:
    return 1 + percent / 100 if direction == "increase" else 1 - percent / 100


def _check_percent_change(check: dict, correct_option: dict) -> list[str]:
    computed = float(check["original"]) * _percent_factor(
        float(check["percent"]), check["direction"]
    )
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_successive_percent(check: dict, correct_option: dict) -> list[str]:
    original = float(check["original"])
    factor1 = _percent_factor(float(check["percent1"]), check["direction1"])
    factor2 = _percent_factor(float(check["percent2"]), check["direction2"])
    final = original * factor1 * factor2
    computed = (final - original) / original * 100
    expected = float(check["expected"])
    if not _matches_expected(computed, expected):
        return [f"check field expected {expected} but computed {computed}"]
    correct_text = correct_option.get("text", "")
    match = re.match(r"-?\d+\.?\d*", correct_text)
    if not match:
        return [f"correct option text {correct_text!r} does not start with a number"]
    option_value = float(match.group())
    if not _matches_expected(option_value, expected):
        return [
            f"correct option text {correct_text!r} does not match computed answer {expected}"
        ]
    return []


def _check_successive_percent_find_original(check: dict, correct_option: dict) -> list[str]:
    factor1 = _percent_factor(float(check["percent1"]), check["direction1"])
    factor2 = _percent_factor(float(check["percent2"]), check["direction2"])
    computed = float(check["final"]) / (factor1 * factor2)
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_percent_of_percent(check: dict, correct_option: dict) -> list[str]:
    computed = float(check["result"]) / (float(check["p1"]) / 100 * float(check["p2"]) / 100)
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _statistic_of(values: list[float], stat: str) -> float:
    if stat == "mean":
        return statistics.mean(values)
    if stat == "median":
        return statistics.median(values)
    if stat == "range":
        return max(values) - min(values)
    raise ValueError(f"unknown stat {stat!r}")


def _check_statistic_value(check: dict, correct_option: dict) -> list[str]:
    computed = _statistic_of(check["values"], check["stat"])
    return _check_numeric_result(float(computed), float(check["expected"]), correct_option)


def _check_statistic_after_insert(check: dict, correct_option: dict) -> list[str]:
    values = list(check["values"]) + [check["new_value"]]
    computed = _statistic_of(values, check["stat"])
    return _check_numeric_result(float(computed), float(check["expected"]), correct_option)


def _check_frequency_table_statistic(check: dict, correct_option: dict) -> list[str]:
    values = check["values"]
    freqs = check["frequencies"]
    if len(values) != len(freqs):
        return ["frequency_table_statistic: \"values\" and \"frequencies\" must be the same length"]
    expanded: list[float] = []
    for v, f in zip(values, freqs):
        expanded.extend([v] * int(f))
    computed = _statistic_of(expanded, check["stat"])
    return _check_numeric_result(float(computed), float(check["expected"]), correct_option)


def _check_spread_compare_reasoned(check: dict, correct_option: dict) -> list[str]:
    """Like spread_compare, but the correct option is a full reasoned
    sentence rather than a canonical templated one: only confirm it names
    the data set that is actually less spread out."""
    std_a = statistics.pstdev(check["set_a"])
    std_b = statistics.pstdev(check["set_b"])
    if abs(std_a - std_b) <= 1e-9:
        relation = "equal"
    elif std_a < std_b:
        relation = "a_smaller"
    else:
        relation = "a_larger"
    if relation != check["expected"]:
        return [
            f"computed spread relation {relation!r} does not match expected {check['expected']!r}"
        ]
    label_a, label_b = check["label_a"], check["label_b"]
    expected_label = {"a_smaller": label_a, "a_larger": label_b, "equal": None}[relation]
    text = correct_option.get("text", "")
    if expected_label is not None and expected_label not in text:
        return [
            f"correct option text {text!r} does not name {expected_label!r}, the less spread-out data set"
        ]
    return []


_FIRST_NUMBER_RE = re.compile(r"-?\d+(\.\d+)?")


def _check_figure_scatter_trend_interpretation(
    check: dict, figure: dict | None, correct_option: dict
) -> list[str]:
    """Recomputes the figure's own trend-line slope/intercept and confirms
    the correct option's sentence actually mentions that number, rather
    than requiring the whole option text to be a bare number."""
    if not isinstance(figure, dict):
        return ["figure_scatter_trend_interpretation check kind requires a \"figure\" on the question"]
    trend = figure.get("trendLine")
    if not isinstance(trend, dict) or not isinstance(trend.get("expr"), str):
        return ["figure_scatter_trend_interpretation: figure has no \"trendLine\" with an \"expr\""]
    expr = trend["expr"]
    query = check.get("query", "slope")
    try:
        if query == "slope":
            computed = _eval_curve_expr(expr, 1.0) - _eval_curve_expr(expr, 0.0)
        elif query == "intercept":
            computed = _eval_curve_expr(expr, 0.0)
        else:
            return [f"figure_scatter_trend_interpretation: unknown query {query!r}"]
    except Exception as exc:  # noqa: BLE001 - reported as a failure, not raised
        return [f"figure_scatter_trend_interpretation: could not evaluate trendLine {expr!r}: {exc}"]
    expected = float(check["expected"])
    if not _matches_expected(computed, expected):
        return [f"check field expected {expected} but the figure's trend line computes {computed}"]
    text = correct_option.get("text", "")
    match = _FIRST_NUMBER_RE.search(text)
    if not match:
        return [f"correct option text {text!r} does not mention the expected number {expected}"]
    mentioned = float(match.group())
    if not _matches_expected(mentioned, expected):
        return [f"correct option text {text!r} mentions {mentioned}, expected {expected}"]
    return []


def _check_spread_compare(check: dict, correct_option: dict) -> list[str]:
    std_a = statistics.pstdev(check["set_a"])
    std_b = statistics.pstdev(check["set_b"])
    if abs(std_a - std_b) <= 1e-9:
        relation = "equal"
    elif std_a < std_b:
        relation = "a_smaller"
    else:
        relation = "a_larger"
    if relation != check["expected"]:
        return [
            f"computed spread relation {relation!r} does not match expected {check['expected']!r}"
        ]
    label_a, label_b = check["label_a"], check["label_b"]
    canonical = {
        "a_smaller": f"{label_a} has a smaller standard deviation than {label_b}",
        "a_larger": f"{label_a} has a larger standard deviation than {label_b}",
        "equal": f"{label_a} and {label_b} have equal standard deviation",
    }[relation]
    correct_text = correct_option.get("text", "")
    if correct_text != canonical:
        return [
            f"correct option text {correct_text!r} does not match expected label {canonical!r}"
        ]
    return []


def _parse_fraction_text(text: str):
    cleaned = text.replace("$", "").strip()
    return sympy.sympify(cleaned)


def _check_fraction_result(computed, expected_text: str, correct_option: dict) -> list[str]:
    failures: list[str] = []
    expected_value = sympy.sympify(expected_text)
    if sympy.simplify(sympy.nsimplify(computed) - expected_value) != 0:
        failures.append(f"check field expected {expected_text} but computed {computed}")
        return failures
    correct_text = correct_option.get("text", "")
    try:
        option_value = _parse_fraction_text(correct_text)
    except Exception as exc:  # noqa: BLE001 - reported as a failure, not raised
        failures.append(f"correct option text {correct_text!r} could not be parsed: {exc}")
        return failures
    if sympy.simplify(option_value - expected_value) != 0:
        failures.append(
            f"correct option text {correct_text!r} does not match computed answer {expected_text}"
        )
    return failures


def _check_simple_probability(check: dict, correct_option: dict) -> list[str]:
    if not _HAVE_SYMPY:
        return ["simple_probability check kind requires sympy"]
    computed = sympy.Rational(check["favorable"], check["total"])
    return _check_fraction_result(computed, check["expected"], correct_option)


def _check_two_way_table_probability(check: dict, correct_option: dict) -> list[str]:
    if not _HAVE_SYMPY:
        return ["two_way_table_probability check kind requires sympy"]
    total = check["total"]
    a = check["a"]
    b = check.get("b", total - a)
    a_and_c = check["a_and_c"]
    b_and_c = check["b_and_c"]
    query = check["query"]
    if query == "marginal_a":
        computed = sympy.Rational(a, total)
    elif query == "marginal_b":
        computed = sympy.Rational(b, total)
    elif query == "marginal_c":
        computed = sympy.Rational(a_and_c + b_and_c, total)
    elif query == "joint_a_and_c":
        computed = sympy.Rational(a_and_c, total)
    elif query == "conditional_c_given_a":
        computed = sympy.Rational(a_and_c, a)
    elif query == "conditional_a_given_c":
        computed = sympy.Rational(a_and_c, a_and_c + b_and_c)
    elif query == "conditional_c_given_b":
        computed = sympy.Rational(b_and_c, b)
    elif query == "conditional_b_given_c":
        computed = sympy.Rational(b_and_c, a_and_c + b_and_c)
    else:
        return [f"unknown query {query!r}"]
    return _check_fraction_result(computed, check["expected"], correct_option)


def _parse_math_constant_text(text: str):
    cleaned = text.replace("$", "").replace("\\pi", "pi").replace("\\cdot", "*")
    cleaned = re.sub(r"\\frac\{([^}]*)\}\{([^}]*)\}", r"((\1)/(\2))", cleaned)
    cleaned = re.sub(r"\\sqrt\{([^}]*)\}", r"sqrt(\1)", cleaned)
    cleaned = re.sub(r"\^\{([^}]*)\}", r"**(\1)", cleaned)
    cleaned = cleaned.replace("^", "**")
    return parse_expr(
        cleaned, local_dict={"pi": sympy.pi}, transformations=_MATH_PARSE_TRANSFORMATIONS
    )


def _check_math_constant_result(computed, expected_text: str, correct_option: dict) -> list[str]:
    failures: list[str] = []
    expected_value = _parse_math_constant_text(expected_text)
    if sympy.simplify(computed - expected_value) != 0:
        failures.append(f"check field expected {expected_text} but computed {computed}")
        return failures
    correct_text = correct_option.get("text", "")
    try:
        option_value = _parse_math_constant_text(correct_text)
    except Exception as exc:  # noqa: BLE001 - reported as a failure, not raised
        failures.append(f"correct option text {correct_text!r} could not be parsed: {exc}")
        return failures
    if sympy.simplify(option_value - expected_value) != 0:
        failures.append(
            f"correct option text {correct_text!r} does not match computed answer {expected_text}"
        )
    return failures


def _shape_area(shape: dict):
    type_ = shape["type"]
    if type_ == "rectangle":
        return shape["w"] * shape["h"]
    if type_ == "triangle":
        return sympy.Rational(1, 2) * shape["base"] * shape["height"]
    if type_ == "square":
        return shape["side"] ** 2
    if type_ == "circle":
        return sympy.pi * shape["r"] ** 2
    raise ValueError(f"unknown shape type {type_!r}")


def _check_composite_area(check: dict, correct_option: dict) -> list[str]:
    if not _HAVE_SYMPY:
        return ["composite_area check kind requires sympy"]
    total = sympy.Integer(0)
    for shape in check["shapes"]:
        total += shape.get("sign", 1) * _shape_area(shape)
    return _check_math_constant_result(total, check["expected"], correct_option)


def _solid_volume(shape: str, params: dict):
    if shape == "cylinder":
        return sympy.pi * params["r"] ** 2 * params["h"]
    if shape == "cone":
        return sympy.Rational(1, 3) * sympy.pi * params["r"] ** 2 * params["h"]
    if shape == "sphere":
        return sympy.Rational(4, 3) * sympy.pi * params["r"] ** 3
    if shape == "hemisphere":
        return sympy.Rational(2, 3) * sympy.pi * params["r"] ** 3
    if shape == "cylinder_with_hemisphere":
        return _solid_volume("cylinder", params) + _solid_volume("hemisphere", params)
    if shape == "cylinder_with_cone":
        r = params["r"]
        cylinder_volume = sympy.pi * r ** 2 * params["h_cyl"]
        cone_volume = sympy.Rational(1, 3) * sympy.pi * r ** 2 * params["h_cone"]
        return cylinder_volume + cone_volume
    raise ValueError(f"unknown solid shape {shape!r}")


def _check_solid_volume(check: dict, correct_option: dict) -> list[str]:
    if not _HAVE_SYMPY:
        return ["solid_volume check kind requires sympy"]
    total = _solid_volume(check["shape"], check)
    return _check_math_constant_result(total, check["expected"], correct_option)


def _check_solid_volume_fill_time(check: dict, correct_option: dict) -> list[str]:
    if not _HAVE_SYMPY:
        return ["solid_volume_fill_time check kind requires sympy"]
    volume = _solid_volume(check["shape"], check)
    vol_coeff = sympy.simplify(volume / sympy.pi)
    computed = float(vol_coeff) / float(check["rate_coeff"])
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_similar_triangle_side(check: dict, correct_option: dict) -> list[str]:
    ratio = float(check["ratio_to"]) / float(check["ratio_from"])
    computed = float(check["given_side"]) * ratio
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_pythagorean_side(check: dict, correct_option: dict) -> list[str]:
    find = check["find"]
    if find == "hypotenuse":
        computed = math.sqrt(check["leg1"] ** 2 + check["leg2"] ** 2)
    elif find == "leg":
        computed = math.sqrt(check["hypotenuse"] ** 2 - check["leg"] ** 2)
    else:
        return [f"unknown find {find!r}"]
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _special_right_triangle_values(type_: str, given: str, value):
    if not _HAVE_SYMPY:
        raise RuntimeError("special_right_triangle_side check kind requires sympy")
    value = sympy.sympify(value)
    if type_ == "45-45-90":
        if given == "leg":
            leg, hyp = value, value * sympy.sqrt(2)
        elif given == "hypotenuse":
            hyp, leg = value, value / sympy.sqrt(2)
        else:
            raise ValueError(f"unknown given {given!r} for 45-45-90")
        return {"leg": leg, "hypotenuse": hyp}
    if type_ == "30-60-90":
        if given == "short_leg":
            short = value
        elif given == "hypotenuse":
            short = value / 2
        elif given == "long_leg":
            short = value / sympy.sqrt(3)
        else:
            raise ValueError(f"unknown given {given!r} for 30-60-90")
        return {
            "short_leg": short,
            "long_leg": short * sympy.sqrt(3),
            "hypotenuse": short * 2,
        }
    raise ValueError(f"unknown triangle type {type_!r}")


def _check_special_right_triangle_side(check: dict, correct_option: dict) -> list[str]:
    values = _special_right_triangle_values(check["type"], check["given"], check["value"])
    computed = values[check["find"]]
    return _check_math_constant_result(computed, check["expected"], correct_option)


def _check_arc_length(check: dict, correct_option: dict) -> list[str]:
    if not _HAVE_SYMPY:
        return ["arc_length check kind requires sympy"]
    r = check["r"]
    find = check.get("find", "arc_length")
    if find == "arc_length":
        angle_deg = check["angle_deg"]
        computed = sympy.Rational(angle_deg, 360) * 2 * r * sympy.pi
        return _check_math_constant_result(computed, check["expected"], correct_option)
    if find == "angle":
        arc_length_coeff = check["arc_length_coeff"]
        computed = float(arc_length_coeff) * 180 / float(r)
        return _check_numeric_result(computed, float(check["expected"]), correct_option)
    return [f"unknown find {find!r}"]


def _check_sector_area(check: dict, correct_option: dict) -> list[str]:
    if not _HAVE_SYMPY:
        return ["sector_area check kind requires sympy"]
    r = check["r"]
    angle_deg = check["angle_deg"]
    computed = sympy.Rational(angle_deg, 360) * r ** 2 * sympy.pi
    return _check_math_constant_result(computed, check["expected"], correct_option)


def _circle_h_k_r2(check: dict):
    if "coeff_x" in check:
        B, C, const = check["coeff_x"], check["coeff_y"], check["constant"]
        h = sympy.Rational(-B, 2)
        k = sympy.Rational(-C, 2)
        r2 = sympy.Rational(B, 2) ** 2 + sympy.Rational(C, 2) ** 2 - const
    else:
        h, k, r2 = check["h"], check["k"], check["r2"]
    return h, k, r2


def _check_circle_equation_property(check: dict, correct_option: dict) -> list[str]:
    if not _HAVE_SYMPY:
        return ["circle_equation_property check kind requires sympy"]
    h, k, r2 = _circle_h_k_r2(check)
    property_ = check["property"]
    if property_ == "radius":
        computed = sympy.sqrt(r2)
        return _check_math_constant_result(computed, str(check["expected"]), correct_option)
    if property_ == "center_x":
        return _check_numeric_result(float(h), float(check["expected"]), correct_option)
    if property_ == "center_y":
        return _check_numeric_result(float(k), float(check["expected"]), correct_option)
    if property_ == "center":
        computed_text = f"({h}, {k})"
        correct_text = correct_option.get("text", "").strip()
        if correct_text != computed_text:
            return [
                f"correct option text {correct_text!r} does not match computed center "
                f"{computed_text!r}"
            ]
        if computed_text != check["expected"]:
            return [
                f"check field expected {check['expected']!r} but computed {computed_text!r}"
            ]
        return []
    if property_ == "area":
        computed = sympy.pi * r2
        return _check_math_constant_result(computed, str(check["expected"]), correct_option)
    if property_ == "arc_length":
        r = sympy.sqrt(r2)
        angle_deg = check["angle_deg"]
        computed = sympy.Rational(angle_deg, 360) * 2 * r * sympy.pi
        return _check_math_constant_result(computed, str(check["expected"]), correct_option)
    return [f"unknown property {property_!r}"]


def _check_right_triangle_trig(check: dict, correct_option: dict) -> list[str]:
    if not _HAVE_SYMPY:
        return ["right_triangle_trig check kind requires sympy"]
    ratio = check["ratio"]
    if ratio == "sin":
        computed = sympy.Rational(check["opposite"], check["hypotenuse"])
    elif ratio == "cos":
        computed = sympy.Rational(check["adjacent"], check["hypotenuse"])
    elif ratio == "tan":
        computed = sympy.Rational(check["opposite"], check["adjacent"])
    else:
        return [f"unknown ratio {ratio!r}"]
    return _check_fraction_result(computed, check["expected"], correct_option)


def _check_right_triangle_angle_side(check: dict, correct_option: dict) -> list[str]:
    if not _HAVE_SYMPY:
        return ["right_triangle_angle_side check kind requires sympy"]
    angle = sympy.rad(check["angle_deg"])
    hyp = check["hyp"]
    find = check["find"]
    if find == "opposite":
        computed = hyp * sympy.sin(angle)
    elif find == "adjacent":
        computed = hyp * sympy.cos(angle)
    else:
        return [f"unknown find {find!r}"]
    return _check_math_constant_result(computed, check["expected"], correct_option)


def _check_trig_complementary(check: dict, correct_option: dict) -> list[str]:
    if not _HAVE_SYMPY:
        return ["trig_complementary check kind requires sympy"]
    given_value = sympy.sympify(check["given_value"])
    given_ratio = check["given_ratio"]
    if given_ratio in ("sin", "cos"):
        computed = given_value
    elif given_ratio == "tan":
        computed = 1 / given_value
    else:
        return [f"unknown given_ratio {given_ratio!r}"]
    return _check_fraction_result(computed, check["expected"], correct_option)


def _check_degrees_radians_convert(check: dict, correct_option: dict) -> list[str]:
    if not _HAVE_SYMPY:
        return ["degrees_radians_convert check kind requires sympy"]
    direction = check["direction"]
    if direction == "to_radians":
        value_deg = check["value_deg"]
        computed = sympy.Rational(value_deg, 180) * sympy.pi
        return _check_math_constant_result(computed, check["expected"], correct_option)
    if direction == "to_degrees":
        num, den = check["value_rad_num"], check["value_rad_den"]
        computed = sympy.Rational(num, den) * 180
        return _check_numeric_result(float(computed), float(check["expected"]), correct_option)
    return [f"unknown direction {direction!r}"]


def _check_figure_curve_value(check: dict, figure: dict | None, correct_option: dict) -> list[str]:
    """Recomputes a point on one of the question's own figure curves —
    never a number copied separately into the check field."""
    if not isinstance(figure, dict):
        return ["figure_curve_value check kind requires a \"figure\" on the question"]
    curves = figure.get("curves", [])
    curve_idx = check.get("curve")
    if not isinstance(curve_idx, int) or not isinstance(curves, list) or curve_idx < 0 or curve_idx >= len(curves):
        return [f"figure_curve_value: curve index {curve_idx!r} out of range"]
    expr = curves[curve_idx].get("expr") if isinstance(curves[curve_idx], dict) else None
    if not isinstance(expr, str):
        return ["figure_curve_value: referenced curve has no \"expr\""]
    try:
        computed = _eval_curve_expr(expr, float(check["x"]))
    except Exception as exc:  # noqa: BLE001 - reported as a failure, not raised
        return [f"figure_curve_value: could not evaluate curve {expr!r}: {exc}"]
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _check_figure_bar_value(check: dict, figure: dict | None, correct_option: dict) -> list[str]:
    """Recomputes a value/max/min/difference directly from the question's
    own figure bars data."""
    if not isinstance(figure, dict):
        return ["figure_bar_value check kind requires a \"figure\" on the question"]
    labels = figure.get("labels", [])
    values = figure.get("values", [])
    if not isinstance(labels, list) or not isinstance(values, list) or len(labels) != len(values):
        return ["figure_bar_value: figure \"labels\"/\"values\" are malformed"]
    by_label = dict(zip(labels, values))
    query = check.get("query", "value")
    if query == "value":
        bar = check.get("bar")
        if bar not in by_label:
            return [f"figure_bar_value: unknown bar {bar!r}"]
        computed = by_label[bar]
    elif query == "max":
        if not values:
            return ["figure_bar_value: no values to compute a max from"]
        computed = max(values)
    elif query == "min":
        if not values:
            return ["figure_bar_value: no values to compute a min from"]
        computed = min(values)
    elif query == "difference":
        bar, bar2 = check.get("bar"), check.get("bar2")
        if bar not in by_label or bar2 not in by_label:
            return [f"figure_bar_value: unknown bar(s) {bar!r}/{bar2!r}"]
        computed = abs(by_label[bar] - by_label[bar2])
    elif query == "range":
        if not values:
            return ["figure_bar_value: no values to compute a range from"]
        computed = max(values) - min(values)
    else:
        return [f"figure_bar_value: unknown query {query!r}"]
    return _check_numeric_result(float(computed), float(check["expected"]), correct_option)


def _check_figure_table_lookup(check: dict, figure: dict | None, correct_option: dict) -> list[str]:
    """Recomputes a cell value directly from the question's own figure
    table data, by (row, column) index."""
    if not isinstance(figure, dict):
        return ["figure_table_lookup check kind requires a \"figure\" on the question"]
    rows = figure.get("rows", [])
    row_idx, col_idx = check.get("row"), check.get("column")
    if (
        not isinstance(rows, list)
        or not isinstance(row_idx, int)
        or not isinstance(col_idx, int)
        or row_idx < 0
        or row_idx >= len(rows)
        or not isinstance(rows[row_idx], list)
        or col_idx < 0
        or col_idx >= len(rows[row_idx])
    ):
        return ["figure_table_lookup: \"row\"/\"column\" index out of range"]
    cell = rows[row_idx][col_idx]
    expected = check["expected"]
    try:
        cell_value = float(cell)
        expected_value = float(expected)
    except (TypeError, ValueError):
        if str(cell) != str(expected):
            return [f"figure_table_lookup: table cell is {cell!r}, check expected {expected!r}"]
    else:
        if not _matches_expected(cell_value, expected_value):
            return [f"figure_table_lookup: table cell is {cell_value}, check expected {expected_value}"]
    correct_text = correct_option.get("text", "")
    try:
        option_value = float(correct_text)
        if not _matches_expected(option_value, float(expected)):
            raise ValueError
    except (TypeError, ValueError):
        if correct_text != str(expected):
            return [
                f"correct option text {correct_text!r} does not match computed answer {expected!r}"
            ]
    return []


def _check_figure_scatter_trend(check: dict, figure: dict | None, correct_option: dict) -> list[str]:
    """Recomputes a value or slope directly from the question's own
    figure scatter trendLine."""
    if not isinstance(figure, dict):
        return ["figure_scatter_trend check kind requires a \"figure\" on the question"]
    trend = figure.get("trendLine")
    if not isinstance(trend, dict) or not isinstance(trend.get("expr"), str):
        return ["figure_scatter_trend: figure has no \"trendLine\" with an \"expr\""]
    expr = trend["expr"]
    query = check.get("query", "value_at_x")
    try:
        if query == "value_at_x":
            computed = _eval_curve_expr(expr, float(check["x"]))
        elif query == "slope":
            computed = _eval_curve_expr(expr, 1.0) - _eval_curve_expr(expr, 0.0)
        else:
            return [f"figure_scatter_trend: unknown query {query!r}"]
    except Exception as exc:  # noqa: BLE001 - reported as a failure, not raised
        return [f"figure_scatter_trend: could not evaluate trendLine {expr!r}: {exc}"]
    return _check_numeric_result(computed, float(check["expected"]), correct_option)


def _segment_length(points: dict, from_label: object, to_label: object) -> float:
    p1, p2 = points[from_label], points[to_label]
    return math.sqrt((p1["x"] - p2["x"]) ** 2 + (p1["y"] - p2["y"]) ** 2)


def _midpoint(p1: dict, p2: dict) -> tuple[float, float]:
    return (round((p1["x"] + p2["x"]) / 2, 6), round((p1["y"] + p2["y"]) / 2, 6))


def _check_figure_geometry_length(check: dict, figure: dict | None, correct_option: dict) -> list[str]:
    """Recomputes a length directly from the question's own figure
    geometry data: either the distance between two labelled points
    ("from"/"to"), or the total length of a multi-segment path/perimeter
    ("path", a list of 2+ point labels, consecutive segments summed —
    include the starting label again at the end to close a polygon)."""
    if not isinstance(figure, dict):
        return ["figure_geometry_length check kind requires a \"figure\" on the question"]
    points = {
        p.get("label"): p
        for p in figure.get("points", [])
        if isinstance(p, dict) and isinstance(p.get("label"), str)
    }
    try:
        if "path" in check:
            path = check["path"]
            if not isinstance(path, list) or len(path) < 2:
                return ["figure_geometry_length: \"path\" must be a list of at least 2 point labels"]
            unknown = [label for label in path if label not in points]
            if unknown:
                return [f"figure_geometry_length: unknown point label(s) in path {unknown!r}"]
            computed = sum(
                _segment_length(points, path[i], path[i + 1]) for i in range(len(path) - 1)
            )
        else:
            from_label, to_label = check.get("from"), check.get("to")
            if from_label not in points or to_label not in points:
                return [
                    f"figure_geometry_length: unknown point label(s) {from_label!r}/{to_label!r}"
                ]
            computed = _segment_length(points, from_label, to_label)
    except Exception as exc:  # noqa: BLE001 - reported as a failure, not raised
        return [f"figure_geometry_length: could not compute distance: {exc}"]
    return _check_numeric_result(float(computed), float(check["expected"]), correct_option)


def _normalize_expr_text(expr: str) -> str:
    return re.sub(r"\s+", "", expr)


def _point_matches(point: object, coords: list[float]) -> bool:
    return (
        isinstance(point, dict)
        and len(coords) == 2
        and _is_number(point.get("x"))
        and _is_number(point.get("y"))
        and _matches_expected(point["x"], coords[0])
        and _matches_expected(point["y"], coords[1])
    )


def _table_columns(figure: dict) -> list[list[object]]:
    rows = figure.get("rows", [])
    if not isinstance(rows, list) or not rows:
        return []
    width = max((len(r) for r in rows if isinstance(r, list)), default=0)
    columns: list[list[object]] = []
    for col in range(width):
        column = []
        for row in rows:
            if isinstance(row, list) and col < len(row):
                column.append(row[col])
        columns.append(column)
    return columns


def _values_match_table_column(values: object, figure: dict) -> bool:
    if not isinstance(values, list):
        return False
    for column in _table_columns(figure):
        try:
            column_floats = [float(c) for c in column]
        except (TypeError, ValueError):
            continue
        if len(column_floats) == len(values) and all(
            _matches_expected(float(v), c) for v, c in zip(values, column_floats)
        ):
            return True
    return False


def _check_figure_consistency(figure: dict | None, check: dict) -> list[str]:
    """For every question with a figure, confirms the check field's own
    raw numbers (points, values, dimensions) agree with the figure's own
    data, so the two can never silently drift apart. Self-consistent
    figure_* check kinds (which read the figure directly) are skipped."""
    if not isinstance(figure, dict) or not isinstance(check, dict):
        return []
    kind = check.get("kind", "solve")
    failures: list[str] = []
    fig_kind = figure.get("kind")

    if fig_kind == "graph":
        curves = figure.get("curves", [])
        exprs = {
            _normalize_expr_text(c["expr"])
            for c in curves
            if isinstance(c, dict) and isinstance(c.get("expr"), str)
        }
        points = figure.get("points", [])
        if kind in ("parallel_line", "line_property") and isinstance(check.get("expression"), str):
            if _normalize_expr_text(check["expression"]) not in exprs:
                failures.append(
                    f"check expression {check['expression']!r} does not match any curve shown in the figure"
                )
        if kind in (
            "slope_through_points",
            "perpendicular_slope_through_points",
            "perpendicular_line_through_points",
            "line_through_points",
        ):
            for key in ("p1", "p2"):
                coords = check.get(key)
                if isinstance(coords, list) and not any(
                    _point_matches(p, coords) for p in points if isinstance(points, list)
                ):
                    failures.append(
                        f"check {key} {coords!r} does not match any plotted point in the figure"
                    )

    elif fig_kind == "table":
        if kind in ("statistic_value", "statistic_after_insert") and "values" in check:
            if not _values_match_table_column(check["values"], figure):
                failures.append(
                    f"check \"values\" {check['values']!r} does not match any column of the table"
                )
        elif kind == "frequency_table_statistic":
            if not _values_match_table_column(check.get("values"), figure):
                failures.append(
                    f"check \"values\" {check.get('values')!r} does not match any column of the table"
                )
            if not _values_match_table_column(check.get("frequencies"), figure):
                failures.append(
                    f"check \"frequencies\" {check.get('frequencies')!r} does not match any column of the table"
                )
        elif kind in ("spread_compare", "spread_compare_reasoned"):
            for key in ("set_a", "set_b"):
                if not _values_match_table_column(check.get(key), figure):
                    failures.append(
                        f"check {key!r} {check.get(key)!r} does not match any column of the table"
                    )

    elif fig_kind == "geometry":
        points = {
            p.get("label"): p
            for p in figure.get("points", [])
            if isinstance(p, dict) and isinstance(p.get("label"), str)
        }
        derivable: set[float] = set()
        labels = list(points)
        for i, a in enumerate(labels):
            for b in labels[i + 1 :]:
                derivable.add(round(_segment_length(points, a, b), 6))
        for circle in figure.get("circles", []) or []:
            if isinstance(circle, dict) and _is_number(circle.get("radius")):
                derivable.add(round(float(circle["radius"]), 6))

        def _check_len(value: object, where: str) -> None:
            if not _is_number(value):
                return
            if not any(abs(round(float(value), 6) - d) <= 1e-4 for d in derivable):
                failures.append(
                    f"{where} {value!r} is not a length or radius derivable from the figure's points/circles"
                )

        if kind == "composite_area":
            for shape in check.get("shapes", []) or []:
                if not isinstance(shape, dict):
                    continue
                for field in ("w", "h", "side", "base", "height", "r"):
                    if field in shape:
                        _check_len(shape[field], f"composite_area shape {shape.get('type')!r} field {field!r}")
        elif kind == "similar_triangle_side":
            for field in ("ratio_to", "ratio_from", "given_side"):
                if field in check:
                    _check_len(check[field], f"similar_triangle_side field {field!r}")

    return failures


def _prompt_contains_number(prompt: str, value: float) -> bool:
    token = str(int(value)) if value == int(value) else str(value)
    pattern = r"(?<![\d.])" + re.escape(token) + r"(?![\d])"
    return re.search(pattern, prompt) is not None


def _check_geometry_visibility(figure: dict | None, check: dict, prompt: str = "") -> list[str]:
    """Fails a geometry question whose check uses a length/radius that is
    not actually printed on the figure or stated in the prompt: a value
    only counts as visible if it is shown as a sideLabel's own text, an
    automatically-rendered circle radius label, a number stated in the
    question's prompt text, or (when the figure has showCoordinates true)
    derivable via the distance formula from two labelled points' visible
    coordinates. A length that is merely derivable from hidden point
    coordinates - the points are plotted, but no coordinates or side
    label are shown, and the value is not stated in the prompt - does NOT
    count as visible, and must fail."""
    if not isinstance(figure, dict) or figure.get("kind") != "geometry" or not isinstance(check, dict):
        return []
    kind = check.get("kind", "solve")
    if kind not in ("composite_area", "similar_triangle_side"):
        return []

    points = {
        p.get("label"): p
        for p in figure.get("points", [])
        if isinstance(p, dict) and isinstance(p.get("label"), str)
    }

    visible: set[float] = set()
    for side in figure.get("sideLabels", []) or []:
        if not isinstance(side, dict):
            continue
        try:
            visible.add(round(float(side.get("text")), 6))
        except (TypeError, ValueError):
            continue
    for circle in figure.get("circles", []) or []:
        if isinstance(circle, dict) and _is_number(circle.get("radius")):
            visible.add(round(float(circle["radius"]), 6))
    if figure.get("showCoordinates") is True:
        labels = list(points)
        for i, a in enumerate(labels):
            for b in labels[i + 1 :]:
                visible.add(round(_segment_length(points, a, b), 6))

    failures: list[str] = []

    def _check_len(value: object, where: str) -> None:
        if not _is_number(value):
            return
        rounded = round(float(value), 6)
        if any(abs(rounded - v) <= 1e-4 for v in visible):
            return
        if _prompt_contains_number(prompt, float(value)):
            return
        failures.append(
            f"{where} {value!r} is not visible in the figure (no matching sideLabel, "
            "radius label, showCoordinates reading, or prompt-stated number)"
        )

    if kind == "composite_area":
        for shape in check.get("shapes", []) or []:
            if not isinstance(shape, dict):
                continue
            for field in ("w", "h", "side", "base", "height", "r"):
                if field in shape:
                    _check_len(shape[field], f"composite_area shape {shape.get('type')!r} field {field!r}")
    elif kind == "similar_triangle_side":
        for field in ("ratio_to", "ratio_from", "given_side"):
            if field in check:
                _check_len(check[field], f"similar_triangle_side field {field!r}")

    return failures


def _check_figure_label_overlap(figure: dict | None) -> list[str]:
    """Fails a geometry figure that has two sideLabels on the same
    segment (duplicate/contradictory labelling), or whose labels render
    at overlapping positions - a side label's position is approximated
    as its segment's midpoint, a point's position as its own coordinate.
    Two labels landing on the same spot would overlap on the page even
    if their text differs."""
    if not isinstance(figure, dict) or figure.get("kind") != "geometry":
        return []

    points = {
        p.get("label"): p
        for p in figure.get("points", [])
        if isinstance(p, dict) and isinstance(p.get("label"), str)
    }
    side_labels = [s for s in figure.get("sideLabels", []) or [] if isinstance(s, dict)]

    failures: list[str] = []

    seen_segments: dict[frozenset, dict] = {}
    for side in side_labels:
        from_label, to_label = side.get("from"), side.get("to")
        if from_label not in points or to_label not in points:
            continue
        segment = frozenset((from_label, to_label))
        if segment in seen_segments:
            failures.append(
                f"segment {from_label!r}-{to_label!r} has two side labels "
                f"({seen_segments[segment].get('text')!r} and {side.get('text')!r})"
            )
        else:
            seen_segments[segment] = side

    label_positions: list[tuple[str, tuple[float, float]]] = []
    for label, point in points.items():
        if _is_number(point.get("x")) and _is_number(point.get("y")):
            label_positions.append((f"point {label!r}", (round(float(point["x"]), 6), round(float(point["y"]), 6))))
    for side in side_labels:
        from_label, to_label = side.get("from"), side.get("to")
        if from_label not in points or to_label not in points:
            continue
        mid = _midpoint(points[from_label], points[to_label])
        label_positions.append(
            (f"side label {from_label!r}-{to_label!r} ({side.get('text')!r})", mid)
        )

    for i, (name_a, pos_a) in enumerate(label_positions):
        for name_b, pos_b in label_positions[i + 1 :]:
            if abs(pos_a[0] - pos_b[0]) <= 1e-4 and abs(pos_a[1] - pos_b[1]) <= 1e-4:
                failures.append(f"{name_a} and {name_b} overlap at the same position")

    return failures


def _alt_contains_number(alt: str, value: float) -> bool:
    token = str(int(value)) if value == int(value) else str(value)
    pattern = r"(?<![\d.])" + re.escape(token) + r"(?![\d])"
    return re.search(pattern, alt) is not None


def _alt_contains_expr(alt: str, expr: str) -> bool:
    """Catches both a literal copy of a curve's expr (e.g. "3*x-2") and
    the equation spelled out in words (e.g. "y = 3x - 2" or "y = 3x minus
    2") inside a figure's alt text."""
    normalized_alt = alt.lower().replace(" ", "")
    normalized_expr = expr.lower().replace(" ", "").replace("*", "")
    if normalized_expr and normalized_expr in normalized_alt:
        return True
    alt_lower = alt.lower()
    if "x" not in alt_lower or "y" not in alt_lower:
        return False
    coefficients = re.findall(r"-?\d+\.?\d*", expr)
    if not coefficients:
        return False
    # A spelled-out equation ("y = 3x minus 2") carries the sign in the
    # word "minus"/"plus" rather than a literal "-", so match magnitudes.
    return all(_alt_contains_number(alt_lower, abs(float(c))) for c in coefficients)


def _check_figure_alt_leakage(question: dict) -> list[str]:
    """Fails a question whose figure's alt text gives away the expected
    answer, or states a graphed curve's/trend line's equation in digits
    or in words, before the student has solved anything."""
    figure = question.get("figure")
    if not isinstance(figure, dict):
        return []
    alt = figure.get("alt")
    if not isinstance(alt, str):
        return []
    failures: list[str] = []

    if question.get("type") == "numeric":
        answer = question.get("answer")
        if _is_number(answer) and _alt_contains_number(alt, float(answer)):
            failures.append(f"figure alt text contains the expected numeric answer {answer!r}")
    else:
        correct_id = question.get("correctOptionId")
        matching = [o for o in question.get("options", []) if o.get("id") == correct_id]
        if matching:
            try:
                value = float(matching[0].get("text", ""))
            except (TypeError, ValueError):
                value = None
            if value is not None and _alt_contains_number(alt, value):
                failures.append(f"figure alt text contains the correct option's value {value!r}")

    if figure.get("kind") == "graph":
        for curve in figure.get("curves", []) or []:
            expr = curve.get("expr") if isinstance(curve, dict) else None
            if isinstance(expr, str) and _alt_contains_expr(alt, expr):
                failures.append(f"figure alt text appears to state the curve's equation {expr!r}")
    elif figure.get("kind") == "scatter":
        trend = figure.get("trendLine")
        expr = trend.get("expr") if isinstance(trend, dict) else None
        if isinstance(expr, str) and _alt_contains_expr(alt, expr):
            failures.append(
                f"figure alt text appears to state the trend line's equation {expr!r}"
            )

    return failures


def _decimal_places_exceeds(value: float, max_places: int = 4) -> bool:
    """True if `value` cannot be represented exactly with at most
    `max_places` decimal digits (e.g. 1/3, which repeats forever)."""
    rounded = round(value, max_places)
    return abs(rounded - value) > 1e-9


def _check_numeric_decimal_places(answer: float, also_accept: list[float]) -> list[str]:
    """A numeric answer that needs more than 4 decimal places to state
    exactly (like 1/3) must list the 3- and 4-decimal rounded and
    truncated forms of itself in alsoAccept, so a student who types a
    sensibly rounded answer is not marked wrong."""
    if not _decimal_places_exceeds(answer):
        return []
    sign = -1 if answer < 0 else 1
    magnitude = abs(answer)
    required = {
        round(answer, 3),
        sign * math.trunc(magnitude * 1000) / 1000,
        round(answer, 4),
        sign * math.trunc(magnitude * 10000) / 10000,
    }
    accepted = set(also_accept) | {answer}
    missing = sorted(v for v in required if not any(_matches_expected(v, a) for a in accepted))
    if missing:
        return [
            f"numeric answer {answer!r} needs more than 4 decimal places to state exactly; "
            f"alsoAccept must include its 3- and 4-decimal rounded and truncated forms "
            f"(missing {missing!r})"
        ]
    return []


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


def check_lesson_level_figures() -> list[str]:
    """Validates the optional lesson-intro-level "figure"/"explorer" field
    on every lesson file, the same way question-level ones are validated
    inside check_question()."""
    failures: list[str] = []
    for path in iter_lesson_files():
        with path.open("r", encoding="utf-8") as f:
            lesson = json.load(f)
        context = f"{path.relative_to(REPO_ROOT)} lesson {lesson.get('id')!r}"
        failures.extend(_check_figure_schema(lesson.get("figure"), context))
        failures.extend(_check_explorer_schema(lesson.get("explorer"), context))
    return failures


def check_letter_pattern_duplicates() -> list[str]:
    """Fails if any two lesson files have the identical sequence of
    correct-answer letters across their questions, in order."""
    failures: list[str] = []
    patterns: dict[str, Path] = {}
    for path in iter_lesson_files():
        with path.open("r", encoding="utf-8") as f:
            lesson = json.load(f)
        pattern = "".join(
            q.get("correctOptionId", "?") for q in lesson.get("questions", [])
        )
        if pattern in patterns:
            failures.append(
                f"{path.relative_to(REPO_ROOT)} has the same correct-letter pattern "
                f"({pattern}) as {patterns[pattern].relative_to(REPO_ROOT)}"
            )
        else:
            patterns[pattern] = path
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

    pattern_failures = check_letter_pattern_duplicates()
    if pattern_failures:
        print("\nLetter-pattern cross-check failures:")
        for failure in pattern_failures:
            print(f"FAIL {failure}")
    else:
        print("\nLetter-pattern cross-check: PASS")

    figure_failures = check_lesson_level_figures()
    if figure_failures:
        print("\nLesson-level figure/explorer cross-check failures:")
        for failure in figure_failures:
            print(f"FAIL {failure}")
    else:
        print("\nLesson-level figure/explorer cross-check: PASS")

    print(f"\n{passed}/{total} questions passed")
    return (
        0
        if passed == total
        and not roadmap_failures
        and not pattern_failures
        and not figure_failures
        else 1
    )


if __name__ == "__main__":
    sys.exit(main())
