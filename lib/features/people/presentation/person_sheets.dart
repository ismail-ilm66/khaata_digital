import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/telemetry/telemetry.dart';
import '../../../core/di/injection.dart';
import '../../../core/error/app_failure.dart';
import '../../../core/money/currency.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/segmented_picker.dart';
import '../../settings/presentation/cubit/preference_cubits.dart';
import '../domain/person.dart';
import '../../../core/telemetry/usage_profile.dart';

/// Asks for a new person's name and, if money was already owed either way,
/// their starting balance; then adds them. Null if cancelled, or if the
/// name is taken (a toast says so). Used by People and the entry editor.
Future<Person?> addPerson(BuildContext context) async {
  final l = context.l10n;
  final result = await showAppSheet<_NewPerson>(
    context,
    title: l.addPerson,
    builder: (_) =>
        _AddPersonSheet(currency: context.read<CurrencyCubit>().state),
  );
  if (result == null || !context.mounted) return null;
  try {
    final id = await getIt<PeopleRepository>().create(
      result.name,
      opening: result.opening,
    );
    getIt<Telemetry>().event('person_added', {
      'starting_balance': result.opening == null ? 'no' : 'yes',
    });
    getIt<UsageProfile>().checkSoon();
    return Person(id: id, name: result.name, opening: result.opening);
  } on DuplicateNameFailure {
    if (context.mounted) showToast(context, l.duplicatePersonName(result.name));
    return null;
  }
}

/// Sets, changes or deletes [person]'s starting balance (Undo brings a
/// deleted one back).
Future<void> editOpening(BuildContext context, Person person) async {
  final l = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final repo = getIt<PeopleRepository>();
  final before = person.opening;
  final result = await showAppSheet<_OpeningResult>(
    context,
    title: l.startingBalance,
    builder: (_) => _OpeningSheet(
      existing: before,
      currency: before?.currency ?? context.read<CurrencyCubit>().state,
    ),
  );
  switch (result) {
    case null:
      return;
    case _OpeningSaved(:final amount):
      await repo.setOpening(person.id, amount);
    case _OpeningDeleted():
      await repo.setOpening(person.id, null);
      messenger.undo(
        message: l.startingBalanceDeleted,
        undoLabel: l.undo,
        onUndo: () => repo.setOpening(person.id, before),
      );
  }
}

typedef _NewPerson = ({String name, Money? opening});

sealed class _OpeningResult {
  const _OpeningResult();
}

/// Signed: + they owe me.
final class _OpeningSaved extends _OpeningResult {
  const _OpeningSaved(this.amount);
  final Money amount;
}

final class _OpeningDeleted extends _OpeningResult {
  const _OpeningDeleted();
}

/// The amount and which way it's owed; shared by both sheets.
class _OpeningFields extends StatelessWidget {
  const _OpeningFields({
    required this.amount,
    required this.currency,
    required this.label,
    required this.theyOwe,
    required this.onDirection,
  });

  final TextEditingController amount;
  final Currency currency;
  final String label;
  final bool theyOwe;
  final ValueChanged<bool> onDirection;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AmountField(
          key: const Key('openingAmount'),
          controller: amount,
          currency: currency,
          label: label,
          invalidMessage: l.invalidAmount,
        ),
        const SizedBox(height: AppSpacing.m),
        SegmentedPicker<bool>(
          key: const Key('openingDirection'),
          value: theyOwe,
          onChanged: onDirection,
          options: [
            PickerOption(true, l.theyOweMe),
            PickerOption(false, l.iOweThem),
          ],
        ),
        const SizedBox(height: AppSpacing.m),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(AppIcons.lock, size: 16, color: context.colors.inkMuted),
            const SizedBox(width: AppSpacing.s),
            Expanded(
              child: Text(l.startingBalanceHint, style: context.text.bodySmall),
            ),
          ],
        ),
      ],
    );
  }
}

class _AddPersonSheet extends StatefulWidget {
  const _AddPersonSheet({required this.currency});

  final Currency currency;

  @override
  State<_AddPersonSheet> createState() => _AddPersonSheetState();
}

class _AddPersonSheetState extends State<_AddPersonSheet> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _amount = TextEditingController();
  bool _theyOwe = true;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final amount = AmountField.read(_amount, widget.currency);
    if (name.isEmpty || !_form.currentState!.validate() || amount == null) {
      return;
    }
    final Money? opening = amount.isZero
        ? null
        : (_theyOwe ? amount.abs() : -amount.abs());
    Navigator.pop<_NewPerson>(context, (name: name, opening: opening));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('personNameField'),
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(hintText: l.personName),
            ),
            const SizedBox(height: AppSpacing.l),
            _OpeningFields(
              amount: _amount,
              currency: widget.currency,
              label: l.startingBalanceOptional,
              theyOwe: _theyOwe,
              onDirection: (v) => setState(() => _theyOwe = v),
            ),
            const SizedBox(height: AppSpacing.l),
            ValueListenableBuilder(
              valueListenable: _name,
              builder: (context, name, _) => FilledButton(
                key: const Key('personSave'),
                onPressed: name.text.trim().isEmpty ? null : _save,
                child: Text(l.save),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OpeningSheet extends StatefulWidget {
  const _OpeningSheet({required this.existing, required this.currency});

  final Money? existing;
  final Currency currency;

  @override
  State<_OpeningSheet> createState() => _OpeningSheetState();
}

class _OpeningSheetState extends State<_OpeningSheet> {
  final _form = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: widget.existing == null
        ? ''
        : AmountField.textOf(widget.existing!.abs()),
  );
  late bool _theyOwe = !(widget.existing?.isNegative ?? false);

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    final amount = AmountField.read(_amount, widget.currency);
    if (!_form.currentState!.validate() || amount == null) return;
    // Saving zero is the same as deleting it.
    Navigator.pop<_OpeningResult>(
      context,
      amount.isZero
          ? const _OpeningDeleted()
          : _OpeningSaved(_theyOwe ? amount.abs() : -amount.abs()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _OpeningFields(
              amount: _amount,
              currency: widget.currency,
              label: l.amountLabel,
              theyOwe: _theyOwe,
              onDirection: (v) => setState(() => _theyOwe = v),
            ),
            const SizedBox(height: AppSpacing.l),
            FilledButton(
              key: const Key('openingSave'),
              onPressed: _save,
              child: Text(l.save),
            ),
            if (widget.existing != null) ...[
              const SizedBox(height: AppSpacing.s),
              TextButton(
                key: const Key('openingDelete'),
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.danger,
                ),
                onPressed: () => Navigator.pop<_OpeningResult>(
                  context,
                  const _OpeningDeleted(),
                ),
                child: Text(l.delete),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
