import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/dates/date_range.dart';
import '../../../core/dates/report_period.dart';
import '../../../core/di/injection.dart';
import '../../../core/files/file_gateway.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/date_labels.dart';
import '../../../core/money/money_format.dart';
import '../../../core/telemetry/telemetry.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/pill_button.dart';
import '../../../core/widgets/section.dart';
import '../../settings/domain/setting_key.dart';
import '../../settings/domain/settings_repository.dart';
import '../../settings/presentation/cubit/preference_cubits.dart';
import '../domain/person.dart';
import '../domain/person_statement.dart';
import 'statement_pdf.dart';

/// Share report (DECISIONS #178): pick a period, optionally put your name
/// on it, then share or save the person's statement as a PDF.
Future<void> showStatementSheet(
  BuildContext context, {
  required Person person,
  required List<LedgerLine> lines,
}) async {
  final name = await getIt<SettingsRepository>().read(SettingKey.reportName);
  if (!context.mounted) return;
  await showAppSheet<void>(
    context,
    title: context.l10n.shareReport,
    builder: (_) => _StatementSheet(person: person, lines: lines, name: name),
  );
}

enum _Period { all, week, month, lastMonth, last3Months, year, custom }

class _StatementSheet extends StatefulWidget {
  const _StatementSheet({
    required this.person,
    required this.lines,
    required this.name,
  });

  final Person person;
  final List<LedgerLine> lines;
  final String name;

  @override
  State<_StatementSheet> createState() => _StatementSheetState();
}

class _StatementSheetState extends State<_StatementSheet> {
  late final _name = TextEditingController(text: widget.name);
  var _period = _Period.all;
  late DateTime _from = _today.subtract(const Duration(days: 30));
  late DateTime _to = _today;
  bool _busy = false;

  DateTime get _today => DateUtils.dateOnly(DateTime.now());

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// The window [_period] covers; null = all time.
  DateRange? _range() {
    final cycle = context.read<BudgetCycleCubit>().state;
    final month = ReportPeriod.month(_today);
    return switch (_period) {
      _Period.all => null,
      _Period.week => ReportPeriod.week(_today).range(cycle),
      _Period.month => month.range(cycle),
      _Period.lastMonth => month.shift(-1, cycle).range(cycle),
      _Period.last3Months => DateRange(
        month.shift(-2, cycle).range(cycle)!.start,
        month.range(cycle)!.end,
      ),
      _Period.year => ReportPeriod.year(_today).range(cycle),
      _Period.custom => ReportPeriod.custom(_from, _to).range(cycle),
    };
  }

  PersonStatement _statement() => PersonStatement.of(
    widget.person,
    widget.lines,
    range: _range(),
    primary: context.read<CurrencyCubit>().state,
  );

  Future<void> _pick({required bool from}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: from ? _from : _to,
      firstDate: DateTime(2000),
      lastDate: _today,
    );
    if (picked == null) return;
    setState(() {
      if (from) {
        _from = picked;
        if (_to.isBefore(_from)) _to = _from;
      } else {
        _to = picked;
        if (_from.isAfter(_to)) _from = _to;
      }
    });
  }

  Future<void> _run({required bool share}) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    final me = _name.text.trim();
    setState(() => _busy = true);
    try {
      await getIt<SettingsRepository>().write(SettingKey.reportName, me);
      if (!mounted) return;
      final bytes = await statementPdf(
        _statement(),
        l: l,
        me: me,
        view: View.of(context),
      );
      final name = _fileName();
      final files = getIt<FileGateway>();
      if (share) {
        await files.share(name: name, bytes: bytes, mime: 'application/pdf');
      } else {
        final saved = await files.save(
          name: name,
          bytes: bytes,
          mime: 'application/pdf',
        );
        if (!saved) return; // cancelled
        messenger.toast(l.savedFile(name));
      }
      getIt<Telemetry>().event('statement_shared', {
        'period': _period.name,
        'via': share ? 'share' : 'save',
      });
      if (mounted) Navigator.pop(context);
    } catch (_) {
      messenger.toast(l.exportFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// "Kharcha – Ahmed Bhai – 2026-12-20.pdf", without characters file
  /// systems reject.
  String _fileName() {
    final who = widget.person.name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '');
    final day = _today.toIso8601String().substring(0, 10);
    return 'Kharcha – $who – $day.pdf';
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final statement = _statement();
    final section = statement.sections.firstOrNull;
    final balance = section == null
        ? l.settled
        : _standing(section, l, const MoneyFormat());
    Widget pill(_Period p, String label) => PillButton(
      key: Key('statement-${p.name}'),
      label: label,
      selected: _period == p,
      onTap: () => setState(() => _period = p),
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.shareReportHint(widget.person.name),
            style: context.text.bodyMedium!.copyWith(color: c.inkMuted),
          ),
          const SizedBox(height: AppSpacing.l),
          Section(
            title: l.reportPeriod,
            child: Wrap(
              spacing: AppSpacing.s,
              runSpacing: AppSpacing.s,
              children: [
                pill(_Period.all, l.allTime),
                pill(_Period.week, l.reportThisWeek),
                pill(_Period.month, l.reportThisMonth),
                pill(_Period.lastMonth, l.reportLastMonth),
                pill(_Period.last3Months, l.reportLast3Months),
                pill(_Period.year, l.reportThisYear),
                pill(_Period.custom, l.periodCustom),
              ],
            ),
          ),
          if (_period == _Period.custom) ...[
            const SizedBox(height: AppSpacing.s),
            Wrap(
              spacing: AppSpacing.s,
              runSpacing: AppSpacing.s,
              children: [
                PillButton(
                  key: const Key('statementFrom'),
                  icon: AppIcons.calendar,
                  label: '${l.reportFrom} ${context.shortDate(_from)}',
                  onTap: () => _pick(from: true),
                ),
                PillButton(
                  key: const Key('statementTo'),
                  icon: AppIcons.calendar,
                  label: '${l.reportTo} ${context.shortDate(_to)}',
                  onTap: () => _pick(from: false),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.l),
          TextField(
            key: const Key('statementName'),
            controller: _name,
            maxLength: 60,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l.reportYourName,
              counterText: '',
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.surfaceMuted,
              borderRadius: BorderRadius.circular(AppRadii.s),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.m,
                vertical: AppSpacing.s + 2,
              ),
              child: Row(
                children: [
                  Text(
                    l.reportEntries(statement.rowCount),
                    style: context.text.bodySmall,
                  ),
                  const SizedBox(width: AppSpacing.s),
                  Expanded(
                    child: Text(
                      balance,
                      key: const Key('statementBalance'),
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelLarge!.copyWith(color: c.brand),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.l),
          FilledButton.icon(
            key: const Key('statementShare'),
            onPressed: _busy ? null : () => _run(share: true),
            icon: _busy
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(AppIcons.share, size: 18),
            label: Text(l.sharePdf),
          ),
          const SizedBox(height: AppSpacing.s),
          OutlinedButton.icon(
            key: const Key('statementSave'),
            onPressed: _busy ? null : () => _run(share: false),
            icon: const Icon(AppIcons.download, size: 18),
            label: Text(l.saveToDevice),
          ),
        ],
      ),
    );
  }

  /// "Ahmed Bhai owes you Rs 3,000", from the user's side (this is their
  /// screen; the PDF words it for both).
  String _standing(StatementSection s, AppLocalizations l, MoneyFormat f) {
    final closing = s.closing;
    final name = widget.person.name;
    if (closing.isZero) return l.personSettled(name);
    return closing.isPositive
        ? l.personOwesYou(name, f.format(closing))
        : l.youOwePerson(name, f.format(closing.abs()));
  }
}
