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

sealed class ImportEvent {
  const ImportEvent();
}

class ImportFileChosen extends ImportEvent {
  const ImportFileChosen(this.file);
  final PickedFile file;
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

enum ImportStep { pick, reading, mapping, preview, running, report }

enum ImportProblem { unreadable, empty, failed, backupFile }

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

  ImportState copyWith({
    ImportStep? step,
    String? fileName,
    List<List<String>>? rows,
    CsvMapping? mapping,
    List<String>? accounts,
    ImportDraft? draft,
    ImportReport? report,
    ImportProblem? Function()? problem,
  }) => ImportState(
    step: step ?? this.step,
    fileName: fileName ?? this.fileName,
    rows: rows ?? this.rows,
    mapping: mapping ?? this.mapping,
    accounts: accounts ?? this.accounts,
    draft: draft ?? this.draft,
    report: report ?? this.report,
    problem: problem == null ? this.problem : problem(),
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
  ) : super(const ImportState()) {
    on<ImportFileChosen>(_onFile);
    on<ImportMappingChanged>(
      (e, emit) => emit(state.copyWith(mapping: e.mapping)),
    );
    on<ImportMappingConfirmed>(_onMapped);
    on<ImportRoleChanged>(_onRole);
    on<ImportConfirmed>(_onConfirmed);
    on<ImportRestarted>((e, emit) => emit(const ImportState()));
  }

  final ImportService _import;
  final BackupService _backups;
  final CurrencyCubit _currency;
  final AccountsRepository _accounts;
  final ImportIssues _issues;

  /// The chosen file's shape, for [_report].
  var _file = const ImportIssue(problem: '', step: 'read');
  final _reported = <String>{};

  /// Tells the team why this file didn't fully import (#189), once per
  /// kind of problem.
  void _report(String problem, String step, {String reason = ''}) {
    if (!_reported.add('$problem $step')) return;
    final draft = state.draft;
    final warnings = draft?.warnings ?? const <ExchangeWarning>[];
    int count(ExchangeWarningKind k) =>
        warnings.where((w) => w.kind == k).length;
    unawaited(
      _issues.report(
        _file.copyWith(
          problem: problem,
          step: step,
          reason: reason,
          records: draft?.records.length,
          unreadable: count(ExchangeWarningKind.unreadableRow),
          unpaired: count(ExchangeWarningKind.unpairedTransfer),
        ),
      ),
    );
  }

  Future<void> _onFile(ImportFileChosen e, Emitter<ImportState> emit) async {
    emit(ImportState(step: ImportStep.reading, fileName: e.file.name));
    final name = e.file.name;
    _reported.clear();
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
        final draft = await _import.draftFile(
          sheets,
          currency: _currency.state,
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
      if (f.message != SpreadsheetCodec.databaseFile) {
        _report(f.message == 'empty' ? 'empty' : 'unreadable', 'read');
      }
      emit(
        state.copyWith(
          step: ImportStep.pick,
          problem: () => switch (f.message) {
            'empty' => ImportProblem.empty,
            SpreadsheetCodec.databaseFile => ImportProblem.backupFile,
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
          w.kind == ExchangeWarningKind.unpairedTransfer,
    )) {
      _report('partial', step);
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
      _report('empty', 'map');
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
