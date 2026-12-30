import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/region/country.dart';
import 'package:khaata_digital/features/accounts/domain/account_presets.dart';

void main() {
  group('detect', () {
    String code({String? region, int? offset, String? currency}) =>
        Countries.detect(
          deviceCountry: region,
          utcOffsetMinutes: offset,
          currencyCode: currency,
        ).code;

    test('trusts the phone region when its time zone fits', () {
      expect(code(region: 'GB', offset: 60), 'GB');
      expect(code(region: 'AE', offset: 240), 'AE');
      expect(code(region: 'PK', offset: 300), 'PK');
      expect(code(region: 'DE', offset: 120), 'EU', reason: 'euro area');
      expect(code(region: 'BD', offset: 360), 'BD');
      expect(code(region: 'ID', offset: 480), 'ID', reason: 'Bali, WITA');
      expect(code(region: 'NP', offset: 345), 'NP');
      expect(code(region: 'IQ', offset: 180), 'IQ', reason: 'not Saudi');
    });

    test('an en_US default in Pakistan time is Pakistan', () {
      expect(code(region: 'US', offset: 300), 'PK');
    });

    test('no usable region: time zone, then currency, then Pakistan', () {
      expect(code(offset: 330), 'IN');
      expect(code(offset: 360), 'BD');
      expect(code(offset: 420), 'ID');
      expect(code(offset: 345), 'NP');
      expect(code(offset: -180), 'US');
      expect(code(currency: 'SAR'), 'SA');
      expect(code(), 'PK');
    });
  });

  test('flags come from the code', () {
    expect(Countries.pakistan.flag, '🇵🇰');
    expect(Countries.byCode('gb')!.flag, '🇬🇧');
    expect(Countries.other.flag, '🌍');
  });

  group('presets per country', () {
    List<String> names(String c) =>
        AccountPresets.forCountry(c).map((p) => p.name).toList();

    test('Cash first, the country\'s own, then international', () {
      final gb = names('GB');
      expect(gb.first, 'Cash');
      expect(gb, containsAll(['Barclays', 'Monzo']));
      expect(gb, isNot(contains('HBL')));
      expect(gb.sublist(gb.length - 6), [
        'PayPal',
        'Wise',
        'Payoneer',
        'Elevate Pay',
        'Nsave',
        'ACE Money Transfer',
      ]);
      expect(names('PK'), containsAll(['HBL', 'Easypaisa']));
      expect(names('BD'), containsAll(['bKash', 'Nagad', 'BRAC Bank']));
      expect(names('ID'), containsAll(['GoPay', 'DANA', 'BCA']));
      expect(Countries.byCode('BD')!.currencyCode, 'BDT');
      expect(Countries.byCode('ID')!.currencyCode, 'IDR');
      expect(names('NP'), containsAll(['eSewa', 'Khalti', 'Nabil Bank']));
      expect(
        names('IQ'),
        containsAll(['Zain Cash', 'Qi Card', 'Rafidain Bank']),
      );
      expect(Countries.byCode('NP')!.currencyCode, 'NPR');
      expect(Countries.byCode('IQ')!.currencyCode, 'IQD');
      expect(names('ZZ'), [
        'Cash',
        'PayPal',
        'Wise',
        'Payoneer',
        'Elevate Pay',
        'Nsave',
        'ACE Money Transfer',
      ]);
    });

    test('every country with its own list has its own banks', () {
      for (final c in Countries.withBanks) {
        expect(
          AccountPresets.forCountry(c.code).length,
          greaterThan(4),
          reason: c.name,
        );
      }
    });

    test('keys are unique, and old accounts still find their badge', () {
      final keys = AccountPresets.all.map((p) => p.key).toList();
      expect(keys.toSet(), hasLength(keys.length));
      expect(AccountPresets.byKey('hbl')!.name, 'HBL');
      expect(AccountPresets.match('Al Rajhi')!.key, 'alrajhi');
    });
  });

  group('every country and currency (#221)', () {
    test('a phone in Uganda, or any other country, is found', () {
      expect(
        Countries.detect(deviceCountry: 'UG', utcOffsetMinutes: 180).code,
        'UG',
      );
      expect(
        Countries.detect(deviceCountry: 'BR', utcOffsetMinutes: -180).code,
        'BR',
      );
      expect(Countries.detect(deviceCountry: 'KE').currencyCode, 'KES');
      expect(Countries.byCode('BG')!.code, 'EU', reason: 'euro since 2026');
      expect(Countries.byCode('DE')!.code, 'EU');
    });

    test('Uganda has its banks and mobile money; others get the basics', () {
      final ug = AccountPresets.forCountry('UG').map((p) => p.name);
      expect(ug, containsAll(['MTN MoMo', 'Airtel Money', 'Stanbic Bank']));
      expect(Countries.hasBanks(Countries.uganda), isTrue);
      final gh = Countries.byCode('GH')!;
      expect(Countries.hasBanks(gh), isFalse);
      expect(AccountPresets.forCountry('GH').map((p) => p.name), [
        'Cash',
        'PayPal',
        'Wise',
        'Payoneer',
        'Elevate Pay',
        'Nsave',
        'ACE Money Transfer',
      ]);
    });

    test('ten more countries with their own banks and wallets', () {
      List<String> names(String c) =>
          AccountPresets.forCountry(c).map((p) => p.name).toList();
      expect(
        names('LK'),
        containsAll(['Bank of Ceylon', 'Hatton National Bank']),
      );
      expect(names('AF'), containsAll(['Azizi Bank', 'M-Paisa', 'HesabPay']));
      expect(names('EG'), containsAll(['National Bank of Egypt', 'InstaPay']));
      expect(names('JO'), containsAll(['Arab Bank', 'Zain Cash']));
      expect(names('PH'), containsAll(['GCash', 'Maya', 'BDO']));
      expect(names('KE'), containsAll(['M-Pesa', 'KCB', 'Equity Bank']));
      expect(names('NG'), containsAll(['OPay', 'Moniepoint', 'GTBank']));
      expect(names('TZ'), containsAll(['M-Pesa', 'CRDB Bank', 'Airtel Money']));
      expect(names('SG'), containsAll(['DBS', 'OCBC', 'GrabPay']));
      expect(names('NZ'), containsAll(['ANZ', 'ASB', 'Kiwibank']));
      for (final c in [
        'LK',
        'AF',
        'EG',
        'JO',
        'PH',
        'KE',
        'NG',
        'TZ',
        'SG',
        'NZ',
      ]) {
        expect(Countries.hasBanks(Countries.byCode(c)!), isTrue, reason: c);
      }
    });

    test('a brand in two countries is the same preset in both', () {
      for (final c in Countries.withBanks) {
        for (final p in AccountPresets.forCountry(c.code)) {
          final first = AccountPresets.byKey(p.key)!;
          expect(
            (p.name, p.color, p.monogram, p.type),
            (first.name, first.color, first.monogram, first.type),
            reason: '${p.key} in ${c.code}',
          );
        }
      }
    });

    test('new banks don\'t take over Pakistani account names', () {
      String? key(String n) => AccountPresets.match(n)?.key;
      expect(key('Habib Metro Bank'), 'habibmetro');
      expect(key('HBL Salary'), 'hbl');
      expect(key('UBL'), 'ubl');
      expect(key('Bank of China'), 'boc');
      expect(key('First Women Bank'), isNot('firstbank'));
      expect(key('Meezan Bank'), 'meezan');
    });

    test('fuel cards and freelancer wallets by name (#227)', () {
      String? key(String n) => AccountPresets.match(n)?.key;
      expect(key('Total Infinity'), 'totalinfinity');
      expect(key('PSO Card'), 'psocard');
      expect(key('Elevate Pay'), 'elevatepay');
      expect(key('Nsave USD'), 'nsave');
      expect(key('ACE Money Transfer'), 'acemoney');
      // Plain words stay plain.
      expect(key('Total savings'), isNot('totalinfinity'));
      expect(key('Petrol'), isNull);
      final pk = AccountPresets.forCountry(
        Countries.pakistan.code,
      ).map((p) => p.key);
      expect(pk, containsAll(['psocard', 'totalinfinity', 'nsave']));
    });

    test('the list: Pakistan first, A–Z, Other last, no duplicates', () {
      final all = Countries.all;
      expect(all.first, Countries.pakistan);
      expect(all.last, Countries.other);
      expect(all.length, greaterThan(190));
      expect(all.map((c) => c.code).toSet(), hasLength(all.length));
      final middle = all.sublist(1, all.length - 1).map((c) => c.name);
      expect(middle, orderedEquals([...middle]..sort()));
      expect(all.where((c) => c.code == 'DE'), isEmpty, reason: 'in EU');
    });

    test('every country\'s currency is a known currency', () {
      for (final c in Countries.all) {
        expect(
          Currency.of(c.currencyCode).name,
          isNot(c.currencyCode),
          reason: c.name,
        );
      }
    });

    test('every currency once; new ones keep 2 decimals', () {
      final codes = Currency.all.map((c) => c.code).toList();
      expect(codes.toSet(), hasLength(codes.length));
      expect(codes.length, greaterThan(150));
      expect(Currency.of('KES').name, 'Kenyan Shilling');
      expect(Currency.of('KES').symbol, 'KSh');
      expect(Currency.of('JPY').decimals, 2, reason: 'as stored before');
      expect(Currency.of('KWD').decimals, 3, reason: 'unchanged');
      expect(Currency.of('PKR').name, 'Pakistani Rupee');
    });
  });
}
