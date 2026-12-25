import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../../core/dates/date_range.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/money/money.dart';
import '../../../core/money/money_format.dart';
import '../../../core/pdf/share_report_sheet.dart';
import '../../../core/pdf/statement_document.dart';
import '../../../core/theme/context_x.dart';
import '../../transactions/domain/entry_query.dart';
import '../../transactions/domain/ledger_entry.dart';
import '../../transactions/domain/transaction_type.dart';
import '../../transactions/domain/transactions_repository.dart';
import '../domain/account.dart';
import 'account_badge.dart';

/// Share report on an account's page (DECISIONS #181): the account's
/// statement as a PDF, in the same layout as a person's.
Future<void> showAccountReportSheet(
  BuildContext context,
  AccountStatement statement, {
  DateRange? month,
}) => showShareReportSheet(
  context,
  _AccountReport(
    statement,
    subtitle:
        '${context.accountTypeName(statement.account.type)} · '
        '${statement.account.currency.code}',
    noCategory: context.l10n.noCategory,
  ),
  initial: month,
);

class _AccountReport implements ShareReport {
  _AccountReport(
    this.statement, {
    required this.subtitle,
    required this.noCategory,
  });

  final AccountStatement statement;

  /// "Cash · PKR".
  final String subtitle;
  final String noCategory;

  @override
  String get kind => 'account';

  @override
  String get name => statement.account.name;

  /// It's the user's own account; there's no one else to name.
  @override
  bool get asksName => false;

  @override
  String hint(AppLocalizations l) => l.shareAccountHint(name);

  @override
  ({int entries, String balance}) preview(
    DateRange? range,
    AppLocalizations l,
  ) {
    final o = statement.over(range);
    final closing = o.lines.isEmpty ? o.opening : o.lines.last.after;
    return (
      entries: o.lines.length,
      balance: l.reportBalance(const MoneyFormat().format(closing)),
    );
  }

  @override
  Future<Uint8List> pdf(
    DateRange? range, {
    required AppLocalizations l,
    required String me,
    required ui.FlutterView view,
  }) async {
    final page = await getIt<TransactionsRepository>()
        .watch(EntryQuery(accountIds: {statement.account.id}, limit: 1 << 30))
        .first;
    final today = DateTime.now();
    return statementPdf(
      accountDocument(
        statement,
        {for (final v in page.items) v.entry.id: v},
        range: range,
        l: l,
        subtitle: subtitle,
        noCategory: noCategory,
        today: today,
      ),
      l: l,
      view: view,
      title: '$name · ${l.pdfAccountStatement}',
      now: today,
    );
  }
}

/// [statement] over [range] in the shared statement layout: opening
/// balance, money in and out, closing balance, then every entry with
/// the balance after it. [views] describe the entries, by id.
StatementDocument accountDocument(
  AccountStatement statement,
  Map<String, EntryView> views, {
  required DateRange? range,
  required AppLocalizations l,
  required String subtitle,
  required String noCategory,
  required DateTime today,
}) {
  final o = statement.over(range);
  final zero = statement.balance - statement.balance;
  final moneyIn = o.lines
      .where((x) => x.delta.isPositive)
      .fold(zero, (sum, x) => sum + x.delta);
  final moneyOut = o.lines
      .where((x) => x.delta.isNegative)
      .fold(zero, (sum, x) => sum - x.delta);
  final closing = o.lines.isEmpty ? o.opening : o.lines.last.after;
  String day(DateTime d) => statementDay(d, l.localeName);
  DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
  final day0 = dateOnly(today);
  final first =
      range?.start ??
      (o.lines.isEmpty ? null : dateOnly(o.lines.first.at.toLocal()));
  final last = range == null || range.lastDay.isAfter(day0)
      ? day0
      : range.lastDay;
  return StatementDocument(
    heading: l.pdfAccountStatement,
    period: first == null ? l.allTime : '${day(first)} – ${day(last)}',
    firstColumn: l.moneyIn,
    secondColumn: l.moneyOut,
    greenFirst: true,
    parts: [
      StatementPart(
        name: statement.account.name,
        subtitle: subtitle,
        tiles: [
          StatementTile(l.openingBalance, o.opening),
          StatementTile(l.pdfMoneyIn, moneyIn),
          StatementTile(l.pdfMoneyOut, moneyOut),
          StatementTile(
            l.closingBalance,
            closing,
            negative: closing.isNegative,
          ),
        ],
        opening: StatementLine(
          date: first ?? day0,
          title: l.openingBalance,
          balance: o.opening,
        ),
        lines: [
          for (final x in o.lines)
            _line(x, views[x.id], l: l, noCategory: noCategory),
        ],
      ),
    ],
  );
}

/// Money in goes in the first column, money out in the second. Titled as
/// on the account's page: the person for a loan, the accounts for a
/// transfer, else the category; the note underneath.
StatementLine _line(
  ({String id, DateTime at, Money delta, Money after}) x,
  EntryView? v, {
  required AppLocalizations l,
  required String noCategory,
}) {
  final e = v?.entry;
  final note = e?.note ?? '';
  final title = switch (v) {
    null => '',
    _ when e!.type == TransactionType.transfer =>
      '${v.accountName} → ${v.toAccountName ?? '—'}',
    _ when v.isUdhaar => v.personName ?? l.person,
    _ => v.category?.name ?? noCategory,
  };
  final income = e?.type == TransactionType.income;
  final kind = switch (v) {
    EntryView(pairedWith: final other?) =>
      income ? l.paidForMe(other) : l.paidByForMe(other),
    EntryView(isUdhaar: true) => income ? l.iReceived : l.iGave,
    _ => '',
  };
  return StatementLine(
    date: x.at,
    title: title,
    detail: [if (kind.isNotEmpty) kind, if (note.isNotEmpty) note].join(' · '),
    first: x.delta.isPositive ? x.delta : null,
    second: x.delta.isNegative ? x.delta.abs() : null,
    balance: x.after,
  );
}
