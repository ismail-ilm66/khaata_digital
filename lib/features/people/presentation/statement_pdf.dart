import 'dart:typed_data';
import 'dart:ui' as ui;

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/money/money.dart';
import '../../../core/money/money_format.dart';
import '../../../core/pdf/statement_document.dart';
import '../domain/person.dart';
import '../domain/person_statement.dart';

/// The person's statement as an A4 PDF (DECISIONS #178). [me] is the
/// user's name for the other person to read; empty = "you".
Future<Uint8List> personStatementPdf(
  PersonStatement statement, {
  required AppLocalizations l,
  required String me,
  required ui.FlutterView view,
  DateTime? now,
}) {
  final today = now ?? DateTime.now();
  return statementPdf(
    personDocument(statement, l: l, me: me.trim(), today: today),
    l: l,
    view: view,
    title: '${statement.person.name} · ${l.pdfStatement}',
    now: today,
  );
}

/// [statement] in the shared statement layout: one part per currency,
/// worded so the other person reads it right too ("Given to Ahmed").
StatementDocument personDocument(
  PersonStatement statement, {
  required AppLocalizations l,
  required String me,
  required DateTime today,
}) {
  final person = statement.person;
  final name = person.name;
  final span = statement.span(today);
  String day(DateTime d) => statementDay(d, l.localeName);
  String money(Money m) => const MoneyFormat().format(m);
  return StatementDocument(
    heading: l.pdfStatement,
    period: span == null ? l.allTime : '${day(span.$1)} – ${day(span.$2)}',
    firstColumn: l.pdfGiven,
    secondColumn: l.pdfReceived,
    parts: [
      for (final s in statement.sections)
        StatementPart(
          name: name,
          subtitle: me.isEmpty ? null : l.pdfBetween(me, name),
          tiles: [
            if (!s.broughtForward.isZero)
              StatementTile(l.pdfBroughtForward, s.broughtForward),
            StatementTile(l.pdfGivenTo(name), s.given),
            StatementTile(l.pdfReceivedFrom(name), s.received),
            StatementTile(
              _standing(l, name, me, s.closing),
              s.closing.abs(),
              negative: s.closing.isNegative,
            ),
          ],
          notes: [
            if (!s.writtenOff.isZero) '${l.writtenOff} ${money(s.writtenOff)}',
            if (!s.forgiven.isZero) '${l.forgiven} ${money(s.forgiven)}',
          ],
          opening: s.broughtForward.isZero
              ? null
              : StatementLine(
                  date: span?.$1 ?? today,
                  title: l.pdfBroughtForward,
                  balance: s.broughtForward,
                ),
          lines: [for (final line in s.rows) _line(line, l)],
        ),
    ],
  );
}

/// Who owes whom, without the amount.
String _standing(AppLocalizations l, String name, String me, Money balance) {
  if (balance.isZero) return l.settled;
  if (balance.isPositive) {
    return me.isEmpty ? l.pdfOwesYou(name) : l.pdfOwesMe(name, me);
  }
  return me.isEmpty ? l.pdfYouOwe(name) : l.pdfMeOwes(me, name);
}

/// Given (they owe me more) in the first column, received in the second;
/// a write-off goes where its effect does, in grey.
StatementLine _line(LedgerLine line, AppLocalizations l) {
  final d = line.delta;
  final gave = d.isPositive;
  final w = line.writeOff;
  final note = w?.note ?? line.view?.entry.note ?? '';
  // A transfer between people (DECISIONS #167).
  final other = line.view?.pairedWith;
  return StatementLine(
    date: line.occurredAt,
    title: w != null
        ? (w.isForgiven ? l.forgiven : l.writtenOff)
        : other != null
        ? (gave ? l.paidByForMe(other) : l.paidForMe(other))
        : gave
        ? l.pdfGiven
        : l.pdfReceived,
    detail: [if (note.isNotEmpty) note, ?line.view?.accountName].join(' · '),
    first: gave ? d : null,
    second: gave ? null : d.abs(),
    balance: line.runningBalance,
    muted: w != null,
  );
}
