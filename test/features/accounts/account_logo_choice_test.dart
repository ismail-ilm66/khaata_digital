import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/core/router/routes.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/core/widgets/logo_badge.dart';
import 'package:khaata_digital/features/accounts/presentation/account_badge.dart';
import 'package:khaata_digital/features/accounts/domain/account_logos.dart';
import 'package:khaata_digital/features/accounts/domain/account_presets.dart';
import 'package:khaata_digital/features/accounts/presentation/account_form_screen.dart';

import '../../helpers/test_app.dart';
import '../../helpers/ui.dart';

/// Logos by name, loosely, and chosen by hand (DECISIONS #203).
void main() {
  group('names match as whole words', () {
    String? key(String name) => AccountPresets.match(name)?.key;

    test('a bank named inside a longer name', () {
      expect(key('Meezan Savings'), 'meezan');
      expect(key('HBL Salary'), 'hbl');
      expect(key('Meezan - Business 2'), 'meezan');
      expect(key('Bank Alfalah Current'), 'alfalah');
      expect(key('Askari 2'), 'askari');
      expect(key('Easy Paisa'), 'easypaisa', reason: 'spaced the other way');
      expect(key('JazzCash Wallet'), 'jazzcash');
      expect(key('Standard Chartered Saver'), 'scb');
      expect(key('Faysal Bank Salary'), 'faysal');
      expect(key('Faysal'), 'faysal');
      expect(key('NBP Pension'), 'nbp');
      expect(key('Zindigi'), 'zindigi');
      expect(key('Summit Bank'), 'makramah', reason: 'its old name');
    });

    test('never inside another word, nor a different bank', () {
      expect(key('doubled'), isNull, reason: 'UBL is inside it');
      expect(key('Habib Metro'), 'habibmetro', reason: 'not Habib Bank');
      expect(key('Bank Al Habib'), 'bahl', reason: 'not Habib Bank');
      expect(key('Committee'), isNull);
      expect(key('Savings'), isNull);
      expect(key('Ali Khan'), isNull);
    });

    test('the longest match wins; an exact name beats all', () {
      expect(key('MCB'), 'mcb');
      expect(key('Allied Bank Limited'), 'allied');
      expect(key('MCB Islamic Current'), 'mcbislamic', reason: 'not MCB');
      expect(key('HBL Microfinance'), 'hblmfb', reason: 'not HBL');
      expect(key('Mashreq'), 'mashreq', reason: 'the UAE bank by name');
    });
  });

  late AppDatabase db;
  setUp(() async => db = await setUpTestApp());

  Future<GoRouter> start(WidgetTester t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
    return GoRouter.of(t.element(find.byType(GlassNavBar)));
  }

  Finder logoRow() => find.byKey(const Key('accountLogo'));
  String subtitle(WidgetTester t) => t
      .widgetList<Text>(
        find.descendant(of: logoRow(), matching: find.byType(Text)),
      )
      .map((w) => w.data)
      .join(' | ');

  testWidgets('a custom account shows its bank from the name, or none', (
    t,
  ) async {
    final router = await start(t);
    unawaited(router.push(Routes.accountForm, extra: const AccountFormArgs()));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('accountName')), 'HBL Salary');
    await t.pump();
    expect(
      find.descendant(
        of: find.byKey(const Key('accountFormBadge')),
        matching: find.byType(LogoBadge),
      ),
      findsOneWidget,
    );
    await reveal(t, logoRow());
    expect(subtitle(t), contains('HBL · from the name'));

    // No logo, by hand: kept even though the name names a bank.
    await t.tap(logoRow());
    await t.pumpAndSettle();
    await t.tap(find.text('No logo').last);
    await t.pumpAndSettle();
    expect(subtitle(t), contains('No logo'));
    // The account type's picture instead (#208).
    expect(
      find.descendant(
        of: find.byKey(const Key('accountFormBadge')),
        matching: find.byType(AccountTypeArt),
      ),
      findsOneWidget,
    );
    await revealAndTap(t, find.byKey(const Key('saveAccount')));
    await t.pumpAndSettle();
    final saved = (await db.accountsDao.balances())
        .map((b) => b.account)
        .firstWhere((a) => a.name == 'HBL Salary');
    expect(saved.icon, AccountLogos.none);
  });

  testWidgets("any bank's logo can be chosen, found by search", (t) async {
    final router = await start(t);
    unawaited(router.push(Routes.accountForm, extra: const AccountFormArgs()));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('accountName')), 'Business');
    await t.pump();
    await reveal(t, logoRow());
    expect(subtitle(t), contains('No bank in the name'));
    await t.tap(logoRow());
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('sheetSearch')), 'meezan');
    await t.pumpAndSettle();
    await t.tap(find.text('Meezan Bank').last);
    await t.pumpAndSettle();
    expect(subtitle(t), contains('Meezan Bank'));
    await revealAndTap(t, find.byKey(const Key('saveAccount')));
    await t.pumpAndSettle();
    final saved = (await db.accountsDao.balances())
        .map((b) => b.account)
        .firstWhere((a) => a.name == 'Business');
    expect(saved.icon, 'meezan');
  });
}
