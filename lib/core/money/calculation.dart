import 'package:meta/meta.dart';

import 'amount_buffer.dart';
import 'currency.dart';
import 'money.dart';

/// Keys on the amount calculator (#219).
enum CalcKey {
  d0,
  d1,
  d2,
  d3,
  d4,
  d5,
  d6,
  d7,
  d8,
  d9,
  doubleZero,
  decimal,
  plus,
  minus,
  times,
  divide,
  percent,
  backspace,
  clear,
  equals;

  static CalcKey digit(int d) => CalcKey.values[d];

  bool get isOperator =>
      this == plus || this == minus || this == times || this == divide;
}

/// A sum typed on the amount calculator ("1200 + 350 × 2"), kept as tokens
/// and worked out exactly: numbers are fractions of whole numbers, never
/// doubles, and only the answer is rounded to the currency's decimals.
/// × and ÷ come before + and −; "a + b%" adds b% of a, as phone
/// calculators do.
@immutable
class Calculation {
  const Calculation._(this.tokens);

  const Calculation.empty() : tokens = const [];

  /// Starts from an amount already typed ("2520.5"), or empty.
  factory Calculation.from(String amount) => amount.isEmpty || amount == '0'
      ? const Calculation.empty()
      : Calculation._([amount]);

  /// Numbers ("1200", "12.5", "10%") and operators ("+", "−", "×", "÷"),
  /// alternating, starting with a number.
  final List<String> tokens;

  static const _ops = {'+', '−', '×', '÷'};
  static const _maxDigits = 12;

  static bool _isOp(String t) => _ops.contains(t);

  /// The calculation after [key], for [currency] (which limits decimals).
  Calculation press(CalcKey key, Currency currency) {
    final t = [...tokens];
    final last = t.isEmpty ? null : t.last;
    final inNumber = last != null && !_isOp(last);
    switch (key) {
      case CalcKey.clear:
        return const Calculation.empty();
      case CalcKey.backspace:
        if (last == null) return this;
        t.removeLast();
        if (!_isOp(last) && last.length > 1) {
          t.add(last.substring(0, last.length - 1));
        }
        return Calculation._(t);
      case CalcKey.equals:
        final answer = result(currency);
        if (answer == null) return this;
        return Calculation.from(AmountBuffer.fromMoney(answer).text);
      case CalcKey.plus || CalcKey.minus || CalcKey.times || CalcKey.divide:
        final op = switch (key) {
          CalcKey.plus => '+',
          CalcKey.minus => '−',
          CalcKey.times => '×',
          _ => '÷',
        };
        if (last == null) return this; // amounts start with a number
        if (_isOp(last)) {
          t[t.length - 1] = op;
        } else {
          if (last.endsWith('.')) {
            t[t.length - 1] = last.substring(0, last.length - 1);
          }
          t.add(op);
        }
        return Calculation._(t);
      case CalcKey.percent:
        if (!inNumber || last.endsWith('%')) return this;
        t[t.length - 1] =
            '${last.endsWith('.') ? last.substring(0, last.length - 1) : last}%';
        return Calculation._(t);
      case CalcKey.decimal:
        if (currency.decimals == 0) return this;
        if (!inNumber) return Calculation._([...t, '0.']);
        if (last.contains('.') || last.endsWith('%')) return this;
        t[t.length - 1] = '$last.';
        return Calculation._(t);
      case CalcKey.doubleZero:
        return press(CalcKey.d0, currency).press(CalcKey.d0, currency);
      default:
        final digit = '${key.index}';
        if (!inNumber) return Calculation._([...t, digit]);
        if (last.endsWith('%')) return this;
        final dot = last.indexOf('.');
        if (dot >= 0 && last.length - dot - 1 >= currency.decimals) return this;
        if (last.replaceAll('.', '').length >= _maxDigits) return this;
        t[t.length - 1] = last == '0' ? digit : '$last$digit';
        return Calculation._(t);
    }
  }

  /// True while it's more than one plain number (so there's a sum to show).
  bool get isSum =>
      tokens.length > 1 || (tokens.isNotEmpty && tokens.first.endsWith('%'));

  /// The answer in [currency], rounded half away from zero; null when it's
  /// empty, divides by zero, or isn't a positive amount Kharcha can store.
  /// A trailing operator is ignored ("1200 +" is 1200).
  Money? result(Currency currency) {
    final t = [...tokens];
    if (t.isNotEmpty && _isOp(t.last)) t.removeLast();
    if (t.isEmpty) return null;
    final value = _evaluate(t);
    if (value == null || value.sign <= 0) return null;
    final money = Money(value.round(currency.decimals), currency);
    // Within what the amount field accepts.
    return AmountBuffer.typed(AmountBuffer.fromMoney(money).text, currency) ==
            null
        ? null
        : money;
  }

  static _Fraction? _evaluate(List<String> t) {
    // Sum of terms; each term is a product of numbers.
    var sum = _Fraction.zero;
    _Fraction? term;
    var sign = 1;
    String? pending; // × or ÷ waiting for its right-hand number
    for (var i = 0; i < t.length; i++) {
      final tok = t[i];
      if (tok == '+' || tok == '−') {
        sum = sum + term!.times(_Fraction.whole(sign));
        term = null;
        sign = tok == '+' ? 1 : -1;
        continue;
      }
      if (tok == '×' || tok == '÷') {
        pending = tok;
        continue;
      }
      var n = _Fraction.parse(tok.replaceAll('%', ''));
      if (tok.endsWith('%')) {
        final hundredth = n.over(_Fraction.whole(100))!;
        // "a + b%" and "a − b%": b% of what came before.
        n = term == null && i > 0 ? sum.times(hundredth) : hundredth;
      }
      if (term == null) {
        term = n;
      } else if (pending == '÷') {
        final q = term.over(n);
        if (q == null) return null;
        term = q;
      } else {
        term = term.times(n);
      }
    }
    return sum + term!.times(_Fraction.whole(sign));
  }

  @override
  bool operator ==(Object other) =>
      other is Calculation && other.tokens.join(' ') == tokens.join(' ');

  @override
  int get hashCode => tokens.join(' ').hashCode;

  @override
  String toString() => tokens.join(' ');
}

/// An exact fraction.
@immutable
class _Fraction {
  _Fraction(BigInt num, BigInt den)
    : num = den.isNegative ? -num : num,
      den = den.abs();

  _Fraction.whole(int n) : this(BigInt.from(n), BigInt.one);

  static final zero = _Fraction.whole(0);

  /// "12.5" → 125/10.
  factory _Fraction.parse(String s) {
    final dot = s.indexOf('.');
    if (dot < 0) {
      return _Fraction(BigInt.parse(s.isEmpty ? '0' : s), BigInt.one);
    }
    final frac = s.substring(dot + 1);
    return _Fraction(
      BigInt.parse('${s.substring(0, dot)}$frac'.padLeft(1, '0')),
      BigInt.from(10).pow(frac.length),
    );
  }

  final BigInt num, den;

  int get sign => num.sign;

  _Fraction operator +(_Fraction o) =>
      _Fraction(num * o.den + o.num * den, den * o.den);

  _Fraction times(_Fraction o) => _Fraction(num * o.num, den * o.den);

  /// Null when dividing by zero.
  _Fraction? over(_Fraction o) =>
      o.num == BigInt.zero ? null : _Fraction(num * o.den, den * o.num);

  /// In minor units with [decimals], half away from zero.
  int round(int decimals) {
    final scaled = num.abs() * BigInt.from(10).pow(decimals);
    final q = scaled ~/ den;
    final r = scaled - q * den;
    final rounded = r * BigInt.two >= den ? q + BigInt.one : q;
    return (num.isNegative ? -rounded : rounded).toInt();
  }
}
