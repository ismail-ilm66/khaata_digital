import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/settings/domain/setting_key.dart';
import '../../features/settings/domain/settings_repository.dart';
import '../../features/settings/presentation/cubit/preference_cubits.dart';
import '../dates/date_range.dart';
import '../dates/report_period.dart';
import '../di/injection.dart';
import '../files/file_gateway.dart';
import '../l10n/date_labels.dart';
import '../l10n/gen/app_localizations.dart';
import '../telemetry/telemetry.dart';
import '../theme/app_tokens.dart';
import '../theme/context_x.dart';
import '../widgets/app_icons.dart';
import '../widgets/app_sheet.dart';
import '../widgets/feedback.dart';
import '../widgets/pill_button.dart';
import '../widgets/section.dart';

/// What one page's Share report needs (DECISIONS #178): a person's or an
/// account's statement.
abstract interface class ShareReport {
  /// "person" / "account", for the event.
  String get kind;

  /// Who or what it's about; also names the file.
  String get name;

  /// A person's statement is read by them too, so it can carry the
  /// user's name.
  bool get asksName;

  String hint(AppLocalizations l);

  /// The entries in [range] (null = all time) and where things stand at
  /// its end, worded for the user.
  ({int entries, String balance}) preview(DateRange? range, AppLocalizations l);

  Future<Uint8List> pdf(
    DateRange? range, {
    required AppLocalizations l,
    required String me,
    required ui.FlutterView view,
  });
}

/// Share report: pick a period (and, for a person, optionally put your
/// name on it), then share or save [report] as a PDF.
/// [initial]: the period to start on (an account's page: the month it
/// shows, #193); all time without one.
Future<void> showShareReportSheet(
  BuildContext context,
  ShareReport report, {
  DateRange? initial,
}) async {
  final name = report.asksName
      ? await getIt<SettingsRepository>().read(SettingKey.reportName)
      : '';
  if (!context.mounted) return;
  await showAppSheet<void>(
    context,
    name: 'share_statement',
    title: context.l10n.shareReport,
    builder: (_) =>
        _ShareReportSheet(report: report, name: name, initial: initial),
  );
}

enum _Period { all, week, month, lastMonth, last3Months, year, custom }

class _ShareReportSheet extends StatefulWidget {
  const _ShareReportSheet({
    required this.report,
    required this.name,
    this.initial,
  });

  final ShareReport report;
  final String name;
  final DateRange? initial;

  @override
  State<_ShareReportSheet> createState() => _ShareReportSheetState();
}

class _ShareReportSheetState extends State<_ShareReportSheet> {
  late final _name = TextEditingController(text: widget.name);
  var _period = _Period.all;
  late DateTime _from = _today.subtract(const Duration(days: 30));
  late DateTime _to = _today;
  bool _busy = false;

  DateTime get _today => DateUtils.dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial == null) return;
    for (final p in [_Period.month, _Period.lastMonth]) {
      _period = p;
      if (_range() == initial) return;
    }
    _period = _Period.custom;
    _from = initial.start;
    _to = initial.lastDay;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// The window [_period] covers; null = all time. Months follow the
  /// salary-date cycle, as in Reports.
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
      if (widget.report.asksName) {
        await getIt<SettingsRepository>().write(SettingKey.reportName, me);
      }
      if (!mounted) return;
      final bytes = await widget.report.pdf(
        _range(),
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
        'of': widget.report.kind,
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
    final who = widget.report.name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '');
    final day = _today.toIso8601String().substring(0, 10);
    return 'Kharcha – $who – $day.pdf';
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final preview = widget.report.preview(_range(), l);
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
            widget.report.hint(l),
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
          if (widget.report.asksName) ...[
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
          ],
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
                    l.reportEntries(preview.entries),
                    style: context.text.bodySmall,
                  ),
                  const SizedBox(width: AppSpacing.s),
                  Expanded(
                    child: Text(
                      preview.balance,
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
}
