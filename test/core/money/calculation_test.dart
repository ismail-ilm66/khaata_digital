import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/core/money/calculation.dart';
import 'package:khaata_digital/core/money/currency.dart';

/// The amount calculator (#219).
void main() {
  const pkr = Currency.pkr;
  const kwd = Currency('KWD', 'KWD', 3);
  final jpy = Currency.of('JPY');
  const zeroDecimals = Currency('XAF', 'XAF', 0);

  Calculation type(String keys, [Currency currency = pkr, String from = '']) {
    var c = Calculation.from(from);
    for (final ch in keys.split('')) {
      final key = switch (ch) {
        '+' => CalcKey.plus,
        '-' => CalcKey.minus,
        '*' => CalcKey.times,
        '/' => CalcKey.divide,
        '%' => CalcKey.percent,
        '.' => CalcKey.decimal,
        '<' => CalcKey.backspace,
        'C' => CalcKey.clear,
        '=' => CalcKey.equals,
        'Z' => CalcKey.doubleZero,
        _ => CalcKey.digit(int.parse(ch)),
      };
      c = c.press(key, currency);
    }
    return c;
  }

  int? minor(String keys, [Currency currency = pkr]) =>
      type(keys, currency).result(currency)?.minor;

  test('adds, subtracts, multiplies and divides, × ÷ first', () {
    expect(type('1200+350').tokens, ['1200', '+', '350']);
    expect(minor('1200+350'), 155000);
    expect(minor('1000-250'), 75000);
    expect(minor('350*3'), 105000);
    expect(minor('1200+350*2'), 190000);
    expect(minor('100/4+5'), 3000);
  });

  test('exact: no floating-point noise, rounded once at the end', () {
    expect(minor('0.1+0.2'), 30);
    expect(minor('100/3'), 3333);
    expect(minor('100/3*3'), 10000, reason: 'not 99.99');
    expect(minor('2/3'), 67, reason: 'half away from zero');
    expect(minor('1/8', kwd), 125);
  });

  test('percent: a + b% adds b% of a; a × b% takes b%', () {
    expect(minor('2000+10%'), 220000);
    expect(minor('2000-15%'), 170000);
    expect(minor('2000*10%'), 20000);
    expect(minor('50%'), 50);
  });

  test('a trailing operator is ignored; = folds the answer in', () {
    expect(minor('1200+'), 120000);
    expect(type('1200+350=').tokens, ['1550']);
    expect(type('10/4=').tokens, ['2.5']);
    expect(type('1200+350=+50').result(pkr)!.minor, 160000);
  });

  test('no answer for nothing, ÷ 0, zero or below', () {
    expect(minor(''), isNull);
    expect(minor('5/0'), isNull);
    expect(minor('5-5'), isNull);
    expect(minor('5-9'), isNull);
    expect(type('5/0=').tokens, ['5', '÷', '0'], reason: '= does nothing');
  });

  test('typing rules: one point, the currency\'s decimals, no leading 0', () {
    expect(type('12.5.6').tokens, ['12.56']);
    expect(type('1.234').tokens, ['1.23']);
    expect(type('1.234', kwd).tokens, ['1.234']);
    expect(type('1.5', zeroDecimals).tokens, ['15']);
    expect(type('0005').tokens, ['5']);
    expect(type('.5').tokens, ['0.5']);
    expect(type('+5').tokens, ['5'], reason: 'starts with a number');
    expect(type('5+-*3').tokens, ['5', '×', '3'], reason: 'last operator wins');
    expect(type('5.+3').tokens, ['5', '+', '3']);
    expect(type('1Z').tokens, ['100']);
    expect(type('9' * 20).tokens.single, hasLength(12));
    expect(jpy.decimals, 2, reason: 'unknown codes fall back to 2');
  });

  test('backspace and clear', () {
    expect(type('1200+35<').tokens, ['1200', '+', '3']);
    expect(type('1200+<').tokens, ['1200']);
    expect(type('1<').tokens, isEmpty);
    expect(type('<').tokens, isEmpty);
    expect(type('1200+350C').tokens, isEmpty);
  });

  test('starts from the amount already typed', () {
    expect(type('+350', pkr, '1200').result(pkr)!.minor, 155000);
    expect(Calculation.from('0').tokens, isEmpty);
    expect(Calculation.from('').isSum, isFalse);
    expect(type('+3', pkr, '1200').isSum, isTrue);
    expect(type('', pkr, '1200').isSum, isFalse);
  });

  test('too large for an amount: no answer', () {
    expect(minor('999999999999*999999999999'), isNull);
  });
}
