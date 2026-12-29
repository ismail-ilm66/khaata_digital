import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/feedback/haptics.dart';
import '../../../../core/telemetry/telemetry.dart';
import '../../../../core/theme/context_x.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/feedback.dart';
import '../../domain/ledger_entry.dart';
import '../../domain/transaction_type.dart';
import '../../domain/transactions_repository.dart';
import '../form/entry_editor_screen.dart';
import 'entry_tile.dart';

enum _EntryAction { again, duplicate, edit, delete }

/// A long-press on an entry in a list (#215): add it again today in one
/// tap, duplicate it to change something first, edit or delete it.
Future<void> showEntryActions(BuildContext context, EntryView view) async {
  final l = context.l10n;
  final c = context.colors;
  final e = view.entry;
  // A balance correction isn't something to repeat.
  final copyable = e.type != TransactionType.adjustment;
  Haptics.selection();
  final action = await pickOne<_EntryAction>(
    context,
    title: entryTitle(context, view),
    searchable: false,
    items: [
      if (copyable) ...[
        PickItem(
          value: _EntryAction.again,
          title: l.addAgainToday,
          subtitle: l.addAgainTodayHint,
          leading: const Icon(AppIcons.duplicate),
        ),
        PickItem(
          value: _EntryAction.duplicate,
          title: l.duplicateEllipsis,
          subtitle: l.duplicateHint,
          leading: const Icon(AppIcons.calendar),
        ),
      ],
      PickItem(
        value: _EntryAction.edit,
        title: l.edit,
        leading: const Icon(AppIcons.edit),
      ),
      PickItem(
        value: _EntryAction.delete,
        title: l.delete,
        leading: Icon(AppIcons.delete, color: c.danger),
      ),
    ],
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case _EntryAction.again:
      await _addAgainToday(context, view);
    case _EntryAction.duplicate:
      await EntryEditor.duplicate(context, e.id);
    case _EntryAction.edit:
      await EntryEditor.open(context, editId: e.id);
    case _EntryAction.delete:
      if (!await confirmDeleteEntry(context, view) || !context.mounted) return;
      final repo = getIt<TransactionsRepository>();
      final messenger = ScaffoldMessenger.of(context);
      await repo.delete(e.id);
      messenger.undo(
        message: l.deleted,
        undoLabel: l.undo,
        onUndo: () => repo.restore(e.id),
      );
  }
}

/// Saves a copy dated now, with Undo: the daily lunch in two taps.
Future<void> _addAgainToday(BuildContext context, EntryView view) async {
  final l = context.l10n;
  final repo = getIt<TransactionsRepository>();
  final messenger = ScaffoldMessenger.of(context);
  final id = await repo.duplicate(view.entry.id, DateTime.now().toUtc());
  if (id == null) return;
  unawaited(Haptics.success());
  getIt<Telemetry>().event('entry_added', {
    'type': view.isUdhaar ? 'udhaar' : view.entry.type.name,
    'via': 'add_again',
  });
  messenger.undo(
    message: l.addedAgain,
    undoLabel: l.undo,
    onUndo: () => repo.delete(id),
  );
}

/// "Delete this entry?", worded for a split or a transfer between people,
/// which go as a whole.
Future<bool> confirmDeleteEntry(BuildContext context, EntryView view) {
  final l = context.l10n;
  final split = view.isSplitPart;
  final pair = view.peoplePair;
  return confirmSheet(
    context,
    title: split ? l.deleteSplitTitle : l.deleteEntryTitle,
    message: pair != null
        ? l.deletePeopleTransferBody(pair.from, pair.to)
        : split
        ? l.deleteSplitBody(view.splitCount)
        : l.deleteEntryBody,
    confirmLabel: l.delete,
  );
}
