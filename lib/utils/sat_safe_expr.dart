import 'dart:math' as math;

/// A tiny, hand-written arithmetic expression parser for SAT figure
/// curves (see sat_figure_models.dart / sat_figure.dart). Deliberately
/// smaller than lib/utils/coach_visual_expr.dart's [package:math_expressions]
/// based evaluator: a figure curve or explorer slider expression is only
/// ever numbers, named variables (normally just "x", plus an explorer's
/// slider names), the four arithmetic operators, "**" for exponentiation,
/// and parentheses. There is no function call syntax at all, so there is
/// nothing here that could ever run arbitrary code: a [tryParse] either
/// builds a tree out of these primitives or returns null.
class SatSafeExpression {
  final _Node _root;
  const SatSafeExpression._(this._root);

  /// Parses [source], allowing only the identifiers in [allowedVariables]
  /// (case sensitive) plus numbers, `+ - * / **`, and parentheses. Returns
  /// null for an empty string, an unknown identifier, an unexpected
  /// character, or a syntax error (unbalanced parentheses, a trailing
  /// operator, and so on) — never throws.
  static SatSafeExpression? tryParse(
    String source, {
    Set<String> allowedVariables = const {'x'},
  }) {
    try {
      final tokens = _tokenize(source, allowedVariables);
      if (tokens.isEmpty) return null;
      final parser = _Parser(tokens);
      final node = parser._parseExpr();
      if (!parser._atEnd) return null;
      return SatSafeExpression._(node);
    } on _ExprSyntaxError {
      return null;
    }
  }

  /// Evaluates this expression with [vars] bound (for example `{'x': 2}`,
  /// or `{'x': 2, 'm': 1.5, 'b': -3}` for an explorer curve). Returns null
  /// for a result that is not finite (division by zero, a negative base
  /// to a non-integer power, and so on) rather than throwing, so callers
  /// can treat it as a gap in the curve.
  double? evaluate(Map<String, double> vars) {
    try {
      final v = _root.eval(vars);
      return v.isFinite ? v : null;
    } catch (_) {
      return null;
    }
  }

  /// Convenience for the common single-variable case: `evaluate({'x': x})`.
  double? evaluateAt(double x) => evaluate({'x': x});
}

class _ExprSyntaxError implements Exception {}

sealed class _Node {
  double eval(Map<String, double> vars);
}

class _Num extends _Node {
  final double value;
  _Num(this.value);
  @override
  double eval(Map<String, double> vars) => value;
}

class _Var extends _Node {
  final String name;
  _Var(this.name);
  @override
  double eval(Map<String, double> vars) {
    final v = vars[name];
    if (v == null) throw _ExprSyntaxError();
    return v;
  }
}

class _Neg extends _Node {
  final _Node operand;
  _Neg(this.operand);
  @override
  double eval(Map<String, double> vars) => -operand.eval(vars);
}

class _Bin extends _Node {
  final String op;
  final _Node left;
  final _Node right;
  _Bin(this.op, this.left, this.right);

  @override
  double eval(Map<String, double> vars) {
    final l = left.eval(vars);
    final r = right.eval(vars);
    switch (op) {
      case '+':
        return l + r;
      case '-':
        return l - r;
      case '*':
        return l * r;
      case '/':
        return l / r;
      case '**':
        return math.pow(l, r).toDouble();
    }
    throw _ExprSyntaxError();
  }
}

enum _TokKind { number, ident, plus, minus, star, slash, pow, lparen, rparen }

class _Tok {
  final _TokKind kind;
  final String text;
  const _Tok(this.kind, this.text);
}

final RegExp _numberPattern = RegExp(r'^(\d+\.?\d*|\.\d+)');
final RegExp _identPattern = RegExp(r'^[a-zA-Z]+');

List<_Tok> _tokenize(String source, Set<String> allowedVariables) {
  final tokens = <_Tok>[];
  var i = 0;
  while (i < source.length) {
    final ch = source[i];
    if (ch == ' ' || ch == '\t' || ch == '\n') {
      i++;
      continue;
    }
    if (ch == '+') {
      tokens.add(const _Tok(_TokKind.plus, '+'));
      i++;
    } else if (ch == '-') {
      tokens.add(const _Tok(_TokKind.minus, '-'));
      i++;
    } else if (ch == '*') {
      if (i + 1 < source.length && source[i + 1] == '*') {
        tokens.add(const _Tok(_TokKind.pow, '**'));
        i += 2;
      } else {
        tokens.add(const _Tok(_TokKind.star, '*'));
        i++;
      }
    } else if (ch == '/') {
      tokens.add(const _Tok(_TokKind.slash, '/'));
      i++;
    } else if (ch == '(') {
      tokens.add(const _Tok(_TokKind.lparen, '('));
      i++;
    } else if (ch == ')') {
      tokens.add(const _Tok(_TokKind.rparen, ')'));
      i++;
    } else {
      final rest = source.substring(i);
      final numMatch = _numberPattern.firstMatch(rest);
      if (numMatch != null) {
        final text = numMatch.group(0)!;
        tokens.add(_Tok(_TokKind.number, text));
        i += text.length;
        continue;
      }
      final identMatch = _identPattern.firstMatch(rest);
      if (identMatch != null) {
        final text = identMatch.group(0)!;
        if (!allowedVariables.contains(text)) throw _ExprSyntaxError();
        tokens.add(_Tok(_TokKind.ident, text));
        i += text.length;
        continue;
      }
      throw _ExprSyntaxError();
    }
  }
  return tokens;
}

/// Recursive-descent parser over the precedence chain expr -> term ->
/// unary -> power -> primary, with "**" right-associative and binding
/// tighter than unary minus (so "-x**2" parses as "-(x**2)").
class _Parser {
  final List<_Tok> _tokens;
  int _pos = 0;
  _Parser(this._tokens);

  bool get _atEnd => _pos >= _tokens.length;

  _Tok? get _peek => _atEnd ? null : _tokens[_pos];

  _Tok _advance() {
    if (_atEnd) throw _ExprSyntaxError();
    return _tokens[_pos++];
  }

  _Node _parseExpr() {
    var node = _parseTerm();
    while (_peek?.kind == _TokKind.plus || _peek?.kind == _TokKind.minus) {
      final op = _advance().text;
      node = _Bin(op, node, _parseTerm());
    }
    return node;
  }

  _Node _parseTerm() {
    var node = _parseUnary();
    while (_peek?.kind == _TokKind.star || _peek?.kind == _TokKind.slash) {
      final op = _advance().text;
      node = _Bin(op, node, _parseUnary());
    }
    return node;
  }

  _Node _parseUnary() {
    if (_peek?.kind == _TokKind.minus) {
      _advance();
      return _Neg(_parseUnary());
    }
    if (_peek?.kind == _TokKind.plus) {
      _advance();
      return _parseUnary();
    }
    return _parsePower();
  }

  _Node _parsePower() {
    final base = _parsePrimary();
    if (_peek?.kind == _TokKind.pow) {
      _advance();
      // Right-associative, and the exponent may itself be negated
      // (e.g. "x**-1"), so recurse into _parseUnary rather than _parsePower.
      return _Bin('**', base, _parseUnary());
    }
    return base;
  }

  _Node _parsePrimary() {
    final tok = _peek;
    if (tok == null) throw _ExprSyntaxError();
    switch (tok.kind) {
      case _TokKind.number:
        _advance();
        final v = double.tryParse(tok.text);
        if (v == null) throw _ExprSyntaxError();
        return _Num(v);
      case _TokKind.ident:
        _advance();
        return _Var(tok.text);
      case _TokKind.lparen:
        _advance();
        final inner = _parseExpr();
        if (_peek?.kind != _TokKind.rparen) throw _ExprSyntaxError();
        _advance();
        return inner;
      case _TokKind.minus:
        _advance();
        return _Neg(_parsePrimary());
      default:
        throw _ExprSyntaxError();
    }
  }
}
