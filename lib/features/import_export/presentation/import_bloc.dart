import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/files/file_gateway.dart';
import '../../accounts/domain/account.dart';
import '../../backup/data/backup_service.dart';
import '../../settings/presentation/cubit/preference_cubits.dart';
import '../data/csv_mapper.dart';
import '../data/import_service.dart';
import '../data/spreadsheet_codec.dart';
import '../domain/exchange_record.dart';
import '../domain/import_issue.dart';
import '../domain/import_plan.dart';
import '../data/hk_sheet.dart';
import '../data/xls_reader.dart';

sealed class ImportEvent {
  const ImportEvent();
}

class ImportFileChosen extends ImportEvent {
  const ImportFileChosen(this.file, {this.noDateTag = HkColumns.noDateTag});
  final PickedFile file;

  /// The tag on rows with no date (#209), in the user's language.
  final String noDateTag;
}

class ImportMappingChanged extends ImportEvent {
  const ImportMappingChanged(this.mapping);
  final CsvMapping mapping;
}

class ImportMappingConfirmed extends ImportEvent {
  const ImportMappingConfirmed();
}

class ImportRoleChanged extends ImportEvent {
  const ImportRoleChanged(this.name, this.role);
  final String name;
  final ImportRole role;
}

class ImportConfirmed extends ImportEvent {
  const ImportConfirmed();
}

class ImportRestarted extends ImportEvent {
  const ImportRestarted();
}

/// The user agreed to send the chosen file to the team (DECISIONS #200).
class ImportFileSent extends ImportEvent {
  const ImportFileSent();
}

class _ImportReported extends ImportEvent {
  const _ImportReported();
}

enum ImportStep { pick, reading, mapping, preview, running, report }

enum ImportProblem {
  unreadable,
  empty,
  failed,
  backupFile,
  encrypted,
  kharchaBackup,
}

/// Sending the file itself, offered once a problem was reported (#200).
enum FileSend { none, offer, sending, sent, queued, tooLarge, failed }

class ImportState extends Equatable {
  const ImportState({
    this.step = ImportStep.pick,
    this.fileName = '',
    this.rows = const [],
    this.mapping,
    this.accounts = const [],
    this.draft,
    this.report,
    this.problem,
    this.send = FileSend.none,
  });

  final ImportStep step;
  final String fileName;

  /// The table being mapped (generic CSV only).
  final List<List<String>> rows;
  final CsvMapping? mapping;

  /// Existing account names, for the mapper's default account.
  final List<String> accounts;
  final ImportDraft? draft;
  final ImportReport? report;
  final ImportProblem? problem;
  final FileSend send;

  ImportState copyWith({
    ImportStep? step,
    String? fileName,
    List<List<String>>? rows,
    CsvMapping? mapping,
    List<String>? accounts,
    ImportDraft? draft,
    ImportReport? report,
    ImportProblem? Function()? problem,
    FileSend? send,
  }) => ImportState(
    step: step ?? this.step,
    fileName: fileName ?? this.fileName,
    rows: rows ?? this.rows,
    mapping: mapping ?? this.mapping,
    accounts: accounts ?? this.accounts,
    draft: draft ?? this.draft,
    report: report ?? this.report,
    problem: problem == null ? this.problem : problem(),
    send: send ?? this.send,
  );

  @override
  List<Object?> get props => [
    step,
    fileName,
    rows,
    mapping,
    accounts,
    draft,
    report,
    problem,
    send,
  ];
}

/// Import flow (spec 3.2 #10, 3.3): pick → (map columns) → preview with
/// account / person roles → automatic safety backup → import → report.
@injectable
class ImportBloc extends Bloc<ImportEvent, ImportState> {
  ImportBloc(
    this._import,
    this._backups,
    this._currency,
    this._accounts,
    this._issues,
    this._files,
  ) : super(const ImportState()) {
    on<ImportFileChosen>(_onFile);
    on<ImportMappingChanged>(
      (e, emit) => emit(state.copyWith(mapping: e.mapping)),
    );
    on<ImportMappingConfirmed>(_onMapped);
    on<ImportRoleChanged>(_onRole);
    on<ImportConfirmed>(_onConfirmed);
    on<ImportRestarted>((e, emit) => emit(const ImportState()));
    on<_ImportReported>((e, emit) {
      if (state.send == FileSend.none) {
        emit(state.copyWith(send: FileSend.offer));
      }
    });
    on<ImportFileSent>(_onSend);
  }

  final ImportService _import;
  final BackupService _backups;
  final CurrencyCubit _currency;
  final AccountsRepository _accounts;
  final ImportIssues _issues;
  final ImportFiles _files;

  /// The chosen file, kept only to send it if the user agrees (#200),
  /// or to restore it when it's a Kharcha backup.
  PickedFile? _picked;
  PickedFile? get picked => _picked;

  /// The last report's id, so the file sent points to it.
  Future<String?>? _issueId;

  /// The chosen file's shape, for [_report].
  var _file = const ImportIssue(problem: '', step: 'read');

  /// A Hysab Kytab / Kharcha file's rows, for [_shape].
  List<List<String>> _hkRows = const [];

  /// What kind of file is being imported (Hysab Kytab, a mapped CSV…),
  /// for Analytics; empty before one is read.
  String get format => _file.format;
  final _reported = <String>{};

  /// Tells the team why this file didn't fully import (#189), once per
  /// kind of problem.
  void _report(String problem, String step, {String reason = ''}) {
    if (!_reported.add('$problem $step')) return;
    final draft = state.draft;
    final warnings = draft?.warnings ?? const <ExchangeWarning>[];
    int count(ExchangeWarningKind k) =>
        warnings.where((w) => w.kind == k).length;
    add(const _ImportReported());
    _issueId = _issues.report(
      _file.copyWith(
        problem: problem,
        step: step,
        reason: reason,
        records: draft?.records.length,
        unreadable: count(ExchangeWarningKind.unreadableRow),
        unpaired: count(ExchangeWarningKind.unpairedTransfer),
      ),
    );
  }

  Future<void> _onSend(ImportFileSent e, Emitter<ImportState> emit) async {
    final file = _picked;
    if (file == null ||
        state.send == FileSend.sending ||
        state.send == FileSend.sent ||
        state.send == FileSend.queued) {
      return;
    }
    emit(state.copyWith(send: FileSend.sending));
    try {
      final result = await _files.send(
        name: file.name,
        bytes: file.bytes,
        issueId: await _issueId ?? '',
        format: _file.format,
      );
      emit(
        state.copyWith(
          send: result == FileSendResult.sent ? FileSend.sent : FileSend.queued,
        ),
      );
    } on ImportFileTooLarge {
      emit(state.copyWith(send: FileSend.tooLarge));
    } catch (_) {
      emit(state.copyWith(send: FileSend.failed));
    }
  }

  Future<void> _onFile(ImportFileChosen e, Emitter<ImportState> emit) async {
    emit(ImportState(step: ImportStep.reading, fileName: e.file.name));
    final name = e.file.name;
    _reported.clear();
    _picked = e.file;
    _issueId = null;
    _hkRows = const [];
    _file = ImportIssue(
      problem: '',
      step: 'read',
      extension: name.contains('.')
          ? ImportIssue.clean(name.split('.').last.toLowerCase())
          : '',
    );
    try {
      final sheets = await _import.decode(e.file.bytes);
      final rows = SpreadsheetCodec.activities(sheets);
      final (headerRow, header) = ImportIssue.columns(rows);
      _file = ImportIssue(
        problem: '',
        step: 'read',
        extension: _file.extension,
        sheets: [for (final s in sheets.take(10)) ImportIssue.clean(s.name)],
        header: header,
        headerRow: headerRow,
        rows: rows.length,
      );
      if (ImportService.isHysabKytab(rows)) {
        _file = _file.copyWith(format: ImportFormat.hysabKytab.name);
        _hkRows = rows;
        final draft = await _import.draftFile(
          sheets,
          currency: _currency.state,
          noDateTag: e.noDateTag,
        );
        _preview(draft, emit);
        return;
      }
      if (rows.length < 2) throw const FormatException('empty');
      _file = _file.copyWith(format: ImportFormat.mapped.name);
      final names = [
        for (final a in (await _accounts.watchOverview().first).accounts)
          a.account.name,
      ];
      final guess =
          CsvMapper.guess(rows.first) ?? const CsvMapping(date: 0, amount: 1);
      emit(
        state.copyWith(
          step: ImportStep.mapping,
          rows: rows,
          accounts: names,
          mapping: guess.copyWith(
            defaultAccount: names.isEmpty ? 'Cash' : names.first,
          ),
        ),
      );
    } on FormatException catch (f) {
      if (f.message != SpreadsheetCodec.databaseFile &&
          f.message != SpreadsheetCodec.kharchaBackup) {
        // Our own messages: fixed text and error types, no file contents.
        _report(
          f.message == 'empty' ? 'empty' : 'unreadable',
          'read',
          reason: f.message.length <= 120
              ? f.message
              : f.message.substring(0, 120),
        );
      }
      emit(
        state.copyWith(
          step: ImportStep.pick,
          problem: () => switch (f.message) {
            'empty' => ImportProblem.empty,
            SpreadsheetCodec.databaseFile => ImportProblem.backupFile,
            SpreadsheetCodec.kharchaBackup => ImportProblem.kharchaBackup,
            XlsReader.encrypted => ImportProblem.encrypted,
            _ => ImportProblem.unreadable,
          },
        ),
      );
    } catch (error) {
      _report('unreadable', 'read', reason: ImportService.failureReason(error));
      emit(
        state.copyWith(
          step: ImportStep.pick,
          problem: () => ImportProblem.unreadable,
        ),
      );
    }
  }

  /// The shape of the first row that didn't read: its date and amount
  /// cells (with the column for a mapped file), masked (#198, #217).
  String _shape(ImportDraft draft) {
    String masked(String s) => '"${ImportIssue.mask(s)}"';
    final bad = draft.warnings
        .where((w) => w.kind == ExchangeWarningKind.unreadableRow)
        .firstOrNull;
    if (bad == null) return _unpairedShape(draft, masked);
    if (draft.format == ImportFormat.hysabKytab) {
      final k = HkSheet.keyCells(_hkRows, bad.row);
      if (k == null) return '';
      // Kharcha and Hysab Kytab's type words aren't personal; others are
      // masked like the rest.
      final known = const ['expense', 'income', 'transfer'];
      final type = known.contains(k.type.toLowerCase())
          ? k.type
          : ImportIssue.mask(k.type);
      return 'date ${masked(k.date)} amount ${masked(k.amount)} type "$type"';
    }
    final m = state.mapping;
    if (m == null || bad.row < 1 || bad.row > state.rows.length) return '';
    final r = state.rows[bad.row - 1];
    String cell(int? i) => i != null && i < r.length ? masked(r[i]) : '-';
    return 'date ${cell(m.date)} amount ${cell(m.amount)} '
        'order ${m.dateOrder.name}';
  }

  /// Why transfers found no other half (#223), e.g. "unpaired alone 3
  /// twin 60 size 2 taken 0 cat 0 desc 2 named 0, e.g. date "99/99/9999"
  /// amount "-9999"": counts (and what else those rows carry, #227) and
  /// one masked example, nothing personal.
  String _unpairedShape(ImportDraft draft, String Function(String) masked) {
    if (draft.format != ImportFormat.hysabKytab) return '';
    final lines = [
      for (final w in draft.warnings)
        if (w.kind == ExchangeWarningKind.unpairedTransfer) w.row,
    ];
    if (lines.isEmpty) return '';
    final r = HkSheet.unpairedReasons(_hkRows, lines);
    final c = HkSheet.unpairedCells(_hkRows, lines);
    final k = HkSheet.keyCells(_hkRows, lines.first);
    return 'unpaired alone ${r.alone} twin ${r.twin} size ${r.size} '
        'taken ${r.taken} cat ${c.category} desc ${c.description} '
        'named ${c.named}'
        '${k == null ? '' : ', e.g. date ${masked(k.date)} amount ${masked(k.amount)}'}';
  }

  void _preview(ImportDraft draft, Emitter<ImportState> emit) {
    final step = draft.format == ImportFormat.mapped ? 'map' : 'read';
    if (draft.records.isEmpty) {
      emit(state.copyWith(draft: draft));
      _report('empty', step);
      emit(
        state.copyWith(
          step: ImportStep.pick,
          problem: () => ImportProblem.empty,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        step: ImportStep.preview,
        draft: draft,
        problem: () => null,
      ),
    );
    if (draft.warnings.any(
      (w) =>
          w.kind == ExchangeWarningKind.unreadableRow ||
          w.kind == ExchangeWarningKind.unpairedTransfer ||
          w.kind == ExchangeWarningKind.noDate,
    )) {
      final undated = draft.warnings
          .where((w) => w.kind == ExchangeWarningKind.noDate)
          .length;
      // Kept rows, so not "unreadable"; the count goes in the reason.
      _report(
        'partial',
        step,
        reason: undated > 0 ? 'no date $undated' : _shape(draft),
      );
    }
  }

  Future<void> _onMapped(
    ImportMappingConfirmed e,
    Emitter<ImportState> emit,
  ) async {
    emit(state.copyWith(step: ImportStep.reading));
    final draft = await _import.draftMapped(
      state.rows,
      state.mapping!,
      currency: _currency.state,
    );
    if (draft.records.isEmpty) {
      emit(state.copyWith(draft: draft));
      _report('empty', 'map', reason: _shape(draft));
      emit(
        state.copyWith(
          step: ImportStep.mapping,
          problem: () => ImportProblem.empty,
        ),
      );
      return;
    }
    _preview(draft, emit);
  }

  void _onRole(ImportRoleChanged e, Emitter<ImportState> emit) {
    emit(state.copyWith(draft: state.draft!.withRoles({e.name: e.role})));
  }

  Future<void> _onConfirmed(
    ImportConfirmed e,
    Emitter<ImportState> emit,
  ) async {
    if (state.step != ImportStep.preview) return;
    emit(state.copyWith(step: ImportStep.running));
    var step = 'backup';
    try {
      // Automatic pre-import backup (spec 3.3).
      await _backups.saveOnDevice(await _backups.create());
      step = 'import';
      final report = await _import.run(state.draft!);
      await _import.recordFailure(null);
      emit(state.copyWith(step: ImportStep.report, report: report));
    } catch (e) {
      await _import.recordFailure(e, step: step);
      _report('failed', step, reason: ImportService.failureReason(e));
      emit(
        state.copyWith(
          step: ImportStep.preview,
          problem: () => ImportProblem.failed,
        ),
      );
    }
  }
}
