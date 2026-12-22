import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/dates/date_range.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/money/currency.dart';
import '../../../core/money/money_format.dart';
import '../../../core/pdf/share_report_sheet.dart';
import '../../settings/presentation/cubit/preference_cubits.dart';
import '../domain/person.dart';
import '../domain/person_statement.dart';
import 'statement_pdf.dart';

/// Share report on a person's page (DECISIONS #178).
Future<void> showStatementSheet(
  BuildContext context, {
  required Person person,
  required List<LedgerLine> lines,
}) => showShareReportSheet(
  context,
  _PersonReport(person, lines, context.read<CurrencyCubit>().state),
);

class _PersonReport implements ShareReport {
  _PersonReport(this.person, this.lines, this.home);

  final Person person;
  final List<LedgerLine> lines;

  /// The home currency's part comes first.
  final Currency home;

  PersonStatement _statement(DateRange? range) =>
      PersonStatement.of(person, lines, range: range, primary: home);

  @override
  String get kind => 'person';

  @override
  String get name => person.name;

  @override
  bool get asksName => true;

  @override
  String hint(AppLocalizations l) => l.shareReportHint(person.name);

  /// "Ahmed Bhai owes you Rs 3,000", from the user's side (this is their
  /// screen; the PDF words it for both).
  @override
  ({int entries, String balance}) preview(
    DateRange? range,
    AppLocalizations l,
  ) {
    final statement = _statement(range);
    final closing = statement.sections.firstOrNull?.closing;
    const f = MoneyFormat();
    return (
      entries: statement.rowCount,
      balance: closing == null || closing.isZero
          ? l.personSettled(person.name)
          : closing.isPositive
          ? l.personOwesYou(person.name, f.format(closing))
          : l.youOwePerson(person.name, f.format(closing.abs())),
    );
  }

  @override
  Future<Uint8List> pdf(
    DateRange? range, {
    required AppLocalizations l,
    required String me,
    required ui.FlutterView view,
  }) => personStatementPdf(_statement(range), l: l, me: me, view: view);
}
