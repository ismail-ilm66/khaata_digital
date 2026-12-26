import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/dates/calendar_day.dart';
import '../../../core/feedback/haptics.dart';
import '../../../core/money/currency.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/pill_button.dart';
import '../../settings/presentation/cubit/preference_cubits.dart';
import '../../transactions/domain/ledger_entry.dart';
import '../../transactions/presentation/widgets/receipts.dart';
import '../domain/warranty.dart';
import 'warranty_widgets.dart';

/// How long a warranty runs: a length in months, or an end date picked.
/// Both null is "None" (only offered on an expense).
typedef WarrantyTerm = ({int? months, CalendarDay? end});

/// The length chips (None, 6 months … 3 years, Pick end date) and the
/// line saying when it ends and that we'll remind.
class WarrantyTermPicker extends StatelessWidget {
  const WarrantyTermPicker({
    super.key,
    required this.start,
    required this.term,
    required this.onChanged,
    this.allowNone = false,
  });

  final CalendarDay start;
  final WarrantyTerm term;
  final ValueChanged<WarrantyTerm> onChanged;
  final bool allowNone;

  CalendarDay? get _end =>
      term.months != null ? start.addMonths(term.months!) : term.end;

  Future<void> _pickEnd(BuildContext context) async {
    final first = start.toLocal();
    final picked = await showDatePicker(
      context: context,
      initialDate: (_end ?? start.addMonths(12)).toLocal(),
      firstDate: first,
      lastDate: DateTime(first.year + 30),
    );
    if (picked != null) onChanged((months: null, end: CalendarDay.of(picked)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final end = _end;
    final today = CalendarDay.of(DateTime.now());
    Widget chip(String key, String label, bool on, VoidCallback onTap) =>
        ChoiceChip(
          key: Key(key),
          label: Text(label),
          selected: on,
          showCheckmark: false,
          onSelected: (_) {
            Haptics.selection();
            onTap();
          },
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.s,
          children: [
            if (allowNone)
              chip(
                'warrantyLength-none',
                l.warrantyNone,
                end == null,
                () => onChanged((months: null, end: null)),
              ),
            for (final m in warrantyLengths)
              chip(
                'warrantyLength-$m',
                context.warrantyLength(m),
                term.months == m,
                () => onChanged((months: m, end: null)),
              ),
            chip(
              'warrantyPickEnd',
              term.months == null && term.end != null
                  ? context.warrantyDate(term.end!)
                  : l.warrantyPickEnd,
              term.months == null && term.end != null,
              () => _pickEnd(context),
            ),
          ],
        ),
        if (end != null) ...[
          const SizedBox(height: AppSpacing.m),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(AppIcons.reminder.regular, size: 18, color: c.inkMuted),
              const SizedBox(width: AppSpacing.s),
              Expanded(
                child: Text(
                  end.isBefore(today)
                      ? l.warrantyEndedOn(context.warrantyDate(end))
                      : l.warrantyEndsRemind(context.warrantyDate(end)),
                  key: const Key('warrantyEndsLine'),
                  style: context.text.bodySmall,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// What the expense's Warranty tile decided: [draft] null is "None".
typedef ExpenseWarrantyChoice = ({WarrantyDraft? draft});

/// Add more → Warranty on an expense: its length and what the item is
/// ([defaultItem], the entry's note, until changed). The expense's date
/// is the start; its receipts are the photos.
Future<ExpenseWarrantyChoice?> showExpenseWarrantySheet(
  BuildContext context, {
  required CalendarDay start,
  required String defaultItem,
  WarrantyDraft? current,
}) => showAppSheet<ExpenseWarrantyChoice>(
  context,
  name: 'expense_warranty',
  title: context.l10n.warranty,
  builder: (_) => _ExpenseWarrantySheet(
    start: start,
    defaultItem: defaultItem,
    current: current,
  ),
);

class _ExpenseWarrantySheet extends StatefulWidget {
  const _ExpenseWarrantySheet({
    required this.start,
    required this.defaultItem,
    this.current,
  });

  final CalendarDay start;
  final String defaultItem;
  final WarrantyDraft? current;

  @override
  State<_ExpenseWarrantySheet> createState() => _ExpenseWarrantySheetState();
}

class _ExpenseWarrantySheetState extends State<_ExpenseWarrantySheet> {
  late final _item = TextEditingController(
    text: widget.current?.item ?? widget.defaultItem,
  );

  /// A new warranty starts at 1 year, the most common length.
  late WarrantyTerm _term = widget.current == null
      ? (months: 12, end: null)
      : (months: widget.current!.months, end: widget.current!.pickedEnd);

  @override
  void dispose() {
    _item.dispose();
    super.dispose();
  }

  bool get _none => _term.months == null && _term.end == null;

  void _done() {
    if (_none) {
      Navigator.pop(context, (draft: null));
      return;
    }
    final item = _item.text.trim();
    if (item.isEmpty) return;
    final base = widget.current;
    Navigator.pop(context, (
      draft: WarrantyDraft(
        item: item,
        start: widget.start,
        months: _term.months,
        pickedEnd: _term.months == null ? _term.end : null,
        shop: base?.shop,
        note: base?.note ?? '',
      ),
    ));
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WarrantyTermPicker(
            start: widget.start,
            term: _term,
            allowNone: true,
            onChanged: (t) => setState(() => _term = t),
          ),
          if (!_none) ...[
            const SizedBox(height: AppSpacing.l),
            TextField(
              key: const Key('warrantyItem'),
              controller: _item,
              maxLength: 80,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _done(),
              decoration: InputDecoration(
                labelText: l.warrantyItem,
                hintText: l.warrantyItemHint,
                counterText: '',
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.l),
          ListenableBuilder(
            listenable: _item,
            builder: (context, _) => FilledButton(
              key: const Key('warrantyDone'),
              onPressed: _none || _item.text.trim().isNotEmpty ? _done : null,
              child: Text(l.done),
            ),
          ),
        ],
      ),
    );
  }
}

/// Add a warranty on its own (bought before Kharcha), or edit one. A
/// warranty on an expense takes its date, price and photos from the
/// expense, so those aren't asked here.
Future<WarrantyDraft?> showWarrantySheet(
  BuildContext context, {
  Warranty? existing,
}) => showAppSheet<WarrantyDraft>(
  context,
  name: 'warranty_form',
  title: existing == null
      ? context.l10n.addWarranty
      : context.l10n.editWarranty,
  builder: (_) => _WarrantySheet(existing: existing),
);

class _WarrantySheet extends StatefulWidget {
  const _WarrantySheet({this.existing});

  final Warranty? existing;

  @override
  State<_WarrantySheet> createState() => _WarrantySheetState();
}

class _WarrantySheetState extends State<_WarrantySheet> {
  final _form = GlobalKey<FormState>();
  late final Warranty? _w = widget.existing;
  late final _item = TextEditingController(text: _w?.item);
  late final _shop = TextEditingController(text: _w?.shop);
  late final _note = TextEditingController(text: _w?.note);
  late final _price = TextEditingController(
    text: _w?.price == null ? '' : AmountField.textOf(_w!.price!),
  );
  late CalendarDay _start = _w?.start ?? CalendarDay.of(DateTime.now());
  late WarrantyTerm _term = _w == null
      ? (months: 12, end: null)
      : (months: _w.months, end: _w.months == null ? _w.end : null);
  late List<Attachment> _kept = _w == null || _w.isLinked ? [] : _w.photos;
  final List<String> _picked = [];

  bool get _linked => _w?.isLinked ?? false;

  @override
  void dispose() {
    _item.dispose();
    _shop.dispose();
    _note.dispose();
    _price.dispose();
    super.dispose();
  }

  Currency _currency(BuildContext context) =>
      _w?.price?.currency ?? context.read<CurrencyCubit>().state;

  Future<void> _pickStart() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _start.toLocal(),
      firstDate: DateTime(1990),
      lastDate: now,
    );
    if (picked == null) return;
    setState(() {
      _start = CalendarDay.of(picked);
      // A picked end before the new start no longer makes sense.
      if (_term.end case final end? when end.isBefore(_start)) {
        _term = (months: 12, end: null);
      }
    });
  }

  void _save() {
    // The amount field checks itself; empty is no price.
    if (!_form.currentState!.validate()) return;
    final price = _linked
        ? _w!.price
        : AmountField.read(_price, _currency(context));
    Navigator.pop(
      context,
      WarrantyDraft(
        item: _item.text.trim(),
        shop: _shop.text.trim(),
        start: _start,
        months: _term.months,
        pickedEnd: _term.months == null ? _term.end : null,
        price: price != null && price.isPositive ? price : null,
        note: _note.text.trim(),
        keptPhotos: _kept,
        newPhotoPaths: _picked,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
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
            TextFormField(
              key: const Key('warrantyItem'),
              controller: _item,
              autofocus: _w == null,
              maxLength: 80,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l.warrantyItem,
                hintText: l.warrantyItemHint,
                counterText: '',
              ),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? l.warrantyItemRequired : null,
            ),
            const SizedBox(height: AppSpacing.m),
            TextField(
              key: const Key('warrantyShop'),
              controller: _shop,
              maxLength: 80,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l.warrantyShop,
                hintText: l.warrantyShopHint,
                counterText: '',
              ),
            ),
            if (!_linked) ...[
              const SizedBox(height: AppSpacing.m),
              Text(l.warrantyBoughtOn, style: context.text.labelLarge),
              const SizedBox(height: AppSpacing.s),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: PillButton(
                  key: const Key('warrantyBoughtOn'),
                  icon: AppIcons.calendar,
                  label: context.warrantyDate(_start),
                  selected: true,
                  showChevron: true,
                  onTap: _pickStart,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.l),
            Text(l.warrantyLength, style: context.text.labelLarge),
            const SizedBox(height: AppSpacing.s),
            WarrantyTermPicker(
              start: _start,
              term: _term,
              onChanged: (t) => setState(() => _term = t),
            ),
            if (!_linked) ...[
              const SizedBox(height: AppSpacing.l),
              AmountField(
                key: const Key('warrantyPrice'),
                controller: _price,
                currency: _currency(context),
                label: l.warrantyPrice,
                invalidMessage: l.invalidAmount,
              ),
              const SizedBox(height: AppSpacing.l),
              Text(l.warrantyPhotos, style: context.text.labelLarge),
              Text(l.warrantyPhotosHint, style: context.text.bodySmall),
              const SizedBox(height: AppSpacing.s),
              ReceiptStrip(
                key: const Key('warrantyPhotos'),
                addLabel: l.addPhoto,
                receipts: [
                  for (final a in _kept) ReceiptRef.stored(a),
                  for (final p in _picked) ReceiptRef.picked(p),
                ],
                onAdd: (path) => setState(() => _picked.add(path)),
                onRemove: (r) => setState(() {
                  if (r.attachment case final a?) {
                    _kept = [
                      for (final k in _kept)
                        if (k != a) k,
                    ];
                  }
                  if (r.path case final p?) _picked.remove(p);
                }),
              ),
            ] else ...[
              const SizedBox(height: AppSpacing.m),
              Text(
                l.warrantyFromExpenseHint,
                style: context.text.bodySmall!.copyWith(color: c.inkMuted),
              ),
            ],
            const SizedBox(height: AppSpacing.l),
            TextField(
              key: const Key('warrantyNote'),
              controller: _note,
              maxLength: 200,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: l.notePlaceholder,
                counterText: '',
              ),
            ),
            const SizedBox(height: AppSpacing.l),
            FilledButton(
              key: const Key('warrantySave'),
              onPressed: _save,
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );
  }
}
