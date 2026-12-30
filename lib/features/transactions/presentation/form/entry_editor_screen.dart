import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/telemetry/telemetry.dart';
import '../../../../core/dates/calendar_day.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/app_failure.dart';
import '../../../../core/l10n/date_labels.dart';
import '../../../../core/money/amount_buffer.dart';
import '../../../../core/money/fixed_point.dart';
import '../../../../core/money/money.dart';
import '../../../../core/money/money_format.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/context_x.dart';
import '../../../../core/widgets/ambient_background.dart';
import '../../../../core/widgets/amount_field.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/hero_amount_field.dart';
import '../../../../core/widgets/calculator_sheet.dart';
import '../../../../core/widgets/pill_button.dart';
import '../../../../core/widgets/pressable.dart';
import '../../../../core/widgets/segmented_picker.dart';
import '../../../../core/widgets/tinted_badge.dart';
import '../../../../core/widgets/page_scaffold.dart';
import '../../../accounts/domain/account.dart';
import '../../../accounts/domain/account_type.dart';
import '../../../accounts/presentation/account_badge.dart';
import '../../../categories/presentation/category_grid.dart';
import '../../../people/domain/person.dart';
import '../../../settings/presentation/cubit/preference_cubits.dart';
import '../../../people/presentation/person_badge.dart';
import '../../../people/presentation/person_sheets.dart';
import '../../../rating/presentation/rating_sheet.dart';
import '../../../reminders/data/daily_reminders.dart';
import '../../../recurring/domain/recurrence.dart';
import '../../../recurring/domain/recurring_rule.dart';
import '../../../recurring/presentation/recurring_screen.dart';
import '../../../to_pay/domain/planned_payment.dart';
import '../../../warranties/presentation/warranty_sheet.dart';
import '../../../warranties/presentation/warranty_widgets.dart';
import '../../domain/bill_split.dart';
import '../../domain/transaction_type.dart';
import '../widgets/receipts.dart';
import '../../domain/category_split.dart';
import '../../../categories/presentation/category_badge.dart';
import 'transaction_form_bloc.dart';
import '../../../../core/feedback/haptics.dart';
import '../../../../core/telemetry/usage_profile.dart';

/// Opens the add / edit screen.
abstract final class EntryEditor {
  static Future<void> open(BuildContext context, {String? editId}) =>
      context.push(editId == null ? Routes.addEntry : Routes.editEntry(editId));

  /// A new entry filled in from [id], dated now (Duplicate, #215).
  static Future<void> duplicate(BuildContext context, String id) =>
      context.push(Routes.addEntry, extra: EntryEditorArgs(copyOf: id));

  /// A new entry of [type] (Home's quick actions); a transfer can go
  /// straight into the first account of [toAccountType].
  static Future<void> start(
    BuildContext context, {
    TransactionType type = TransactionType.expense,
    UdhaarDirection? udhaar,
    AccountType? toAccountType,
  }) => context.push(
    Routes.addEntry,
    extra: EntryEditorArgs(
      type: type,
      udhaar: udhaar,
      toAccountType: toAccountType,
    ),
  );

  /// A new entry in [accountId] (an account's own page, #227).
  static Future<void> inAccount(BuildContext context, String accountId) =>
      context.push(
        Routes.addEntry,
        extra: EntryEditorArgs(accountId: accountId),
      );

  /// Opens a new udhaar entry with [personId] (People screen actions).
  static Future<void> udhaar(
    BuildContext context, {
    required String personId,
    required UdhaarDirection direction,
    Money? amount,
  }) => context.push(
    Routes.addEntry,
    extra: EntryEditorArgs(
      udhaar: direction,
      personId: personId,
      amount: amount,
    ),
  );

  /// Pays an item on the To-pay list: an expense pre-filled with its
  /// amount, category and title; saving marks the item paid.
  static Future<void> pay(BuildContext context, PlannedPayment item) =>
      context.push(Routes.addEntry, extra: EntryEditorArgs(toPay: item));
}

/// Pre-fill for a new entry.
@immutable
class EntryEditorArgs {
  const EntryEditorArgs({
    this.type = TransactionType.expense,
    this.udhaar,
    this.personId,
    this.amount,
    this.toPay,
    this.toAccountType,
    this.accountId,
    this.fromReminder = false,
    this.copyOf,
  });

  final TransactionType type;

  /// Duplicate: the entry to start from.
  final String? copyOf;

  /// Opened by tapping a reminder to add spending: the saved entry says
  /// so (`entry_added via: reminder`), to measure the reminders.
  final bool fromReminder;

  /// A transfer into the first account of this type (Home's Invest).
  final AccountType? toAccountType;

  /// Starts with this account picked.
  final String? accountId;

  final UdhaarDirection? udhaar;
  final String? personId;
  final Money? amount;

  /// The To-pay item being paid.
  final PlannedPayment? toPay;
}

/// Add / edit a transaction on its own screen (spec 3.2 #3).
///
/// One job per area, top to bottom: what kind → how much → from which
/// account → for what → note → when → extras, with Save at the bottom
/// (under the keyboard while typing; a tap anywhere puts the keyboard
/// away). Amounts and the note use the phone's own keyboard.
class EntryEditorScreen extends StatelessWidget {
  const EntryEditorScreen({super.key, this.editId, this.args});

  final String? editId;
  final EntryEditorArgs? args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<TransactionFormBloc>()
        ..add(
          FormStarted(
            editId: editId,
            copyOf: args?.copyOf,
            type: args?.type ?? TransactionType.expense,
            toAccountType: args?.toAccountType,
            accountId: args?.accountId,
            udhaar: args?.udhaar,
            personId: args?.personId,
            amount: args?.amount ?? args?.toPay?.amount,
            categoryId: args?.toPay?.categoryId,
            note: args?.toPay?.title,
            plannedPaymentId: args?.toPay?.id,
          ),
        ),
      child: _Editor(fromReminder: args?.fromReminder ?? false),
    );
  }
}

class _Editor extends StatefulWidget {
  const _Editor({required this.fromReminder});

  final bool fromReminder;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  /// When the editor opened: how long an entry takes goes to Analytics.
  final _opened = DateTime.now();

  @override
  void initState() {
    super.initState();
    // A new task starts clean: a lingering "Saved" toast would otherwise
    // sit over this screen's Save button.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    // Read above the Scaffold, which hides the keyboard from its body.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    // Back with the keyboard up puts the keyboard away first, so the user
    // can reach the other fields. Android 16's back handling (target SDK
    // 36) closed the whole screen instead (feedback, 1.1.1+22; #212).
    return PopScope(
      canPop: !typing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) FocusManager.instance.primaryFocus?.unfocus();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: systemBarsFor(dark: dark),
        child: Scaffold(
          // A tap on any empty part of the screen puts the keyboard away;
          // fields do the same for taps on buttons and chips (onTapOutside).
          body: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: AmbientBackground(
              child: SafeArea(
                child: BlocConsumer<TransactionFormBloc, TransactionFormState>(
                  listenWhen: (a, b) =>
                      a.status != b.status ||
                      (b.problem != null && a.problem != b.problem),
                  listener: (context, s) {
                    if (s.problem != null && s.status == FormStatus.ready) {
                      Haptics.warning();
                    } else if (s.status == FormStatus.saved) {
                      unawaited(Haptics.success());
                      getIt<Telemetry>().event(
                        s.editingId == null ? 'entry_added' : 'entry_edited',
                        {
                          'type': s.isUdhaar ? 'udhaar' : s.type.name,
                          if (s.isCategorySplit) 'split': 'categories',
                          if (s.isPeopleTransfer) 'between': 'people',
                          if (s.transferLoan != null)
                            'between': 'person_account',
                          if (widget.fromReminder && s.editingId == null)
                            'via': 'reminder'
                          else if (s.copiedFrom != null)
                            'via': 'duplicate',
                          // How it was filled in, never what (#196).
                          'seconds': DateTime.now()
                              .difference(_opened)
                              .inSeconds
                              .clamp(0, 3600),
                          'has_note': s.note.trim().isEmpty ? 'no' : 'yes',
                          'has_receipt':
                              s.newReceiptPaths.isEmpty &&
                                  s.keptAttachments.isEmpty
                              ? 'no'
                              : 'yes',
                          'has_tags': s.tags.isEmpty ? 'no' : 'yes',
                          'backdated':
                              DateUtils.isSameDay(
                                s.occurredAt.toLocal(),
                                DateTime.now(),
                              )
                              ? 'no'
                              : 'yes',
                          if (s.repeat case final r?) 'repeat': r.name,
                        },
                      );
                      if (s.editingId == null) {
                        unawaited(getIt<UsageProfile>().checkMilestones());
                      }
                      // A new warranty reminds before it ends: that needs
                      // the phone's permission.
                      if (s.canWarranty &&
                          s.warranty != null &&
                          s.warrantyOn == null) {
                        getIt<Telemetry>().event('warranty_added', {
                          'source': 'expense',
                        });
                        unawaited(
                          getIt<ReminderScheduler>().requestPermission(),
                        );
                      }
                      final messenger = ScaffoldMessenger.of(context);
                      // The app underneath, which outlives this screen.
                      final root = Navigator.of(
                        context,
                        rootNavigator: true,
                      ).context;
                      Navigator.pop(context);
                      messenger.toast(context.l10n.saved);
                      if (s.editingId == null) {
                        unawaited(askNotificationsOnce('entry'));
                        unawaited(maybeAskForRating(root));
                      }
                    } else if (s.status == FormStatus.failed) {
                      Haptics.warning();
                      showToast(context, context.l10n.receiptFailed);
                    }
                  },
                  builder: (context, s) {
                    if (s.status == FormStatus.loading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Header(state: s),
                        Expanded(
                          child: SingleChildScrollView(
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.l,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _AmountHero(state: s, typing: typing),
                                if (s.copiedFrom case final from?)
                                  _CopyNote(from),
                                if (s.isTransfer)
                                  _TransferEnds(state: s)
                                else
                                  _AccountStrip(
                                    key: const Key('accountStrip'),
                                    label: s.type == TransactionType.income
                                        ? context.l10n.receivedIn
                                        : context.l10n.paidFrom,
                                    accounts: s.accountsByUse,
                                    selectedId: s.accountId,
                                    onSelected: (id) => context
                                        .read<TransactionFormBloc>()
                                        .add(AccountChanged(id)),
                                  ),
                                const SizedBox(height: AppSpacing.l),
                                if (s.isUdhaar)
                                  _UdhaarSection(state: s)
                                else if (!s.isTransfer) ...[
                                  _FieldLabel(
                                    s.isCategorySplit
                                        ? context.l10n.categories
                                        : context.l10n.category,
                                    trailing:
                                        s.canSplitCategories &&
                                            !s.isCategorySplit
                                        ? TextButton(
                                            key: const Key('splitCategories'),
                                            onPressed: () => context
                                                .read<TransactionFormBloc>()
                                                .add(
                                                  const CategorySplitStarted(),
                                                ),
                                            child: Text(
                                              context.l10n.splitCategories,
                                            ),
                                          )
                                        : null,
                                  ),
                                  if (s.isCategorySplit)
                                    _CategoryLines(state: s)
                                  else
                                    _QuickCategories(state: s),
                                ],
                                const SizedBox(height: AppSpacing.l),
                                _NoteField(state: s),
                                const SizedBox(height: AppSpacing.l),
                                _WhenSection(state: s),
                                const SizedBox(height: AppSpacing.l),
                                _AddMore(state: s),
                              ],
                            ),
                          ),
                        ),
                        // Under the keyboard, not riding on top of it: back
                        // at the bottom once the keyboard is put away.
                        if (!typing) _SaveButton(state: s),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What the editor is recording; udhaar is a mode over expense/income.
enum _Mode {
  expense(TransactionType.expense),
  income(TransactionType.income),
  transfer(TransactionType.transfer),
  udhaar(null);

  const _Mode(this.type);
  final TransactionType? type;

  static _Mode of(TransactionFormState s) => s.isUdhaar
      ? udhaar
      : switch (s.type) {
          TransactionType.income => income,
          TransactionType.transfer => transfer,
          _ => expense,
        };
}

class _Header extends StatelessWidget {
  const _Header({required this.state});

  final TransactionFormState state;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s,
        AppSpacing.s,
        AppSpacing.l,
        0,
      ),
      child: Row(
        children: [
          IconButton(
            key: const Key('closeEditor'),
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(AppIcons.close),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: SegmentedPicker<_Mode>(
              key: const Key('typePicker'),
              value: _Mode.of(state),
              onChanged: (m) => context.read<TransactionFormBloc>().add(
                m == _Mode.udhaar ? const UdhaarChosen() : TypeChanged(m.type!),
              ),
              options: [
                PickerOption(_Mode.expense, l.typeExpense),
                PickerOption(_Mode.income, l.typeIncome),
                PickerOption(_Mode.transfer, l.typeTransfer),
                PickerOption(_Mode.udhaar, l.typeUdhaar),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The amount, front and centre, typed with the phone's number pad. A new
/// entry opens with the pad up; editing waits for a tap.
class _AmountHero extends StatelessWidget {
  const _AmountHero({required this.state, required this.typing});

  final TransactionFormState state;

  /// The keyboard is up: tighter, so accounts and categories still show.
  final bool typing;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TransactionFormBloc>();
    return AnimatedPadding(
      duration: AppMotion.base,
      curve: AppMotion.out,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.l,
        typing ? AppSpacing.s : AppSpacing.xl,
        AppSpacing.l,
        typing ? AppSpacing.l : AppSpacing.xl,
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Balances the calculator button, so the amount stays centred.
              const SizedBox(width: _CalculatorButton.size),
              Expanded(
                child: HeroAmountField(
                  fieldKey: const Key('amountField'),
                  value: state.amount.text,
                  currency: state.currency,
                  fontSize: typing ? 46 : 56,
                  autofocus: !state.isEditing && state.amount.isEmpty,
                  onChanged: (text) => bloc.add(AmountTyped(text)),
                ),
              ),
              const _CalculatorButton(),
            ],
          ),
          if (state.crossCurrency) _ReceivesField(state: state),
          _ProblemText(state.problem),
        ],
      ),
    );
  }
}

/// Opens the calculator on the amount; its answer becomes the amount
/// (#219).
class _CalculatorButton extends StatelessWidget {
  const _CalculatorButton();

  static const double size = 44;

  Future<void> _open(BuildContext context) async {
    final bloc = context.read<TransactionFormBloc>();
    FocusScope.of(context).unfocus();
    // The latest typed amount, even before this button rebuilt.
    final now = bloc.state;
    final answer = await showCalculator(
      context,
      currency: now.currency,
      amount: now.amount.text,
    );
    if (answer != null) bloc.add(AmountTyped(answer));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox.square(
      dimension: size,
      child: IconButton(
        key: const Key('calculatorButton'),
        tooltip: context.l10n.calculator,
        onPressed: () => _open(context),
        style: IconButton.styleFrom(
          backgroundColor: c.surface,
          foregroundColor: c.brand,
        ),
        icon: const Icon(AppIcons.calculator, size: 22),
      ),
    );
  }
}

/// Cross-currency transfers: what the other account receives.
class _ReceivesField extends StatelessWidget {
  const _ReceivesField({required this.state});

  final TransactionFormState state;

  @override
  Widget build(BuildContext context) {
    final rate = state.rateMicros;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.m),
      child: Column(
        children: [
          Text(context.l10n.receives, style: context.text.bodySmall),
          HeroAmountField(
            fieldKey: const Key('toAmountField'),
            value: state.toAmount.text,
            currency: state.toCurrency,
            fontSize: 30,
            onChanged: (text) => context.read<TransactionFormBloc>().add(
              AmountTyped(text, target: AmountTarget.toAmount),
            ),
          ),
          if (rate != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                context.l10n.rateLabel(
                  state.currency.code,
                  FixedPoint.format(
                    rate,
                    Money.rateScale,
                  ).replaceFirst(RegExp(r'\.?0+$'), ''),
                  state.toCurrency.code,
                ),
                style: context.text.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}

class _ProblemText extends StatelessWidget {
  const _ProblemText(this.problem);

  final EntryProblem? problem;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = switch (problem) {
      null => null,
      EntryProblem.amountRequired => l.problemAmount,
      EntryProblem.accountRequired => l.problemAccount,
      EntryProblem.destinationRequired => l.problemDestination,
      EntryProblem.sameAccount => l.problemSameAccount,
      EntryProblem.conversionRequired => l.problemConversion,
      EntryProblem.personRequired => l.problemPerson,
      EntryProblem.categoryRequired => l.problemCategory,
      EntryProblem.splitMismatch => l.problemSplit,
      EntryProblem.samePerson => l.problemSamePerson,
    };
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: context.text.bodySmall!.copyWith(color: context.colors.danger),
      ),
    );
  }
}

/// Most-used categories in one tappable row, plus "All" for the full grid.
class _QuickCategories extends StatelessWidget {
  const _QuickCategories({required this.state});

  final TransactionFormState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TransactionFormBloc>();
    final quick = state.quickCategories;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final c in quick)
            Expanded(
              child: CategoryTile(
                category: c,
                badgeSize: 42,
                selected: c.id == state.categoryId,
                onTap: () => bloc.add(CategoryTapped(c.id)),
              ),
            ),
          Expanded(
            child: InkResponse(
              key: const Key('allCategories'),
              radius: 42,
              onTap: () async {
                final picked = await pickCategory(
                  context,
                  categories: state.categoriesByUse,
                  selectedId: state.categoryId,
                );
                if (picked != null && picked.id != state.categoryId) {
                  bloc.add(CategoryTapped(picked.id));
                }
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    // Matches CategoryTile's ring (3px padding + 2px border).
                    padding: const EdgeInsets.all(5),
                    child: TintedBadge(
                      icon: AppIcons.more.regular,
                      color: context.colors.inkMuted,
                      size: 42,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    context.l10n.allCategories,
                    style: context.text.labelSmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// An entry split across categories (DECISIONS #159): a line per category
/// with its amount, "Add a category", and whether the lines add up to the
/// total. Removing all but one line makes it a plain entry again.
class _CategoryLines extends StatelessWidget {
  const _CategoryLines({required this.state});

  final TransactionFormState state;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final bloc = context.read<TransactionFormBloc>();
    final money = const MoneyFormat();
    final left = state.leftMinor;
    Money of(int minor) => Money(minor.abs(), state.currency);
    final complete = state.lines.every((x) => x.isComplete);
    final (status, color) = left > 0
        ? (l.leftToAssign(money.format(of(left))), c.inkMuted)
        : left < 0
        ? (l.overTotal(money.format(of(left))), c.danger)
        // The amounts add up; a line may still lack its category.
        : complete
        ? (l.splitAddsUp(money.format(state.money)), c.income)
        : (l.splitIncomplete, c.inkMuted);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, line) in state.lines.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s),
              child: _CategoryLineRow(
                key: Key('categoryLine-$i'),
                index: i,
                line: line,
                state: state,
              ),
            ),
          // Side by side when they fit; the status drops below when not.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton.icon(
                key: const Key('addCategoryLine'),
                onPressed: () => bloc.add(const CategoryLineAdded()),
                icon: const Icon(AppIcons.plus, size: 16),
                label: Text(l.addCategoryLine),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Text(
                  status,
                  key: const Key('splitStatus'),
                  style: context.text.bodySmall!.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One line: the category (tap to choose), its amount, and ✕.
class _CategoryLineRow extends StatefulWidget {
  const _CategoryLineRow({
    super.key,
    required this.index,
    required this.line,
    required this.state,
  });

  final int index;
  final CategoryLine line;
  final TransactionFormState state;

  @override
  State<_CategoryLineRow> createState() => _CategoryLineRowState();
}

class _CategoryLineRowState extends State<_CategoryLineRow> {
  late final _amount = TextEditingController(text: _text(widget.line.minor));
  final _focus = FocusNode();

  String _text(int minor) =>
      minor == 0 ? '' : AmountField.textOf(Money(minor, widget.state.currency));

  @override
  void didUpdateWidget(_CategoryLineRow old) {
    super.didUpdateWidget(old);
    // The first line follows the others while it isn't being typed into.
    if (!_focus.hasFocus && widget.line.minor != old.line.minor) {
      _amount.text = _text(widget.line.minor);
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bloc = context.read<TransactionFormBloc>();
    final state = widget.state;
    final category = state.visibleCategories
        .where((x) => x.id == widget.line.categoryId)
        .firstOrNull;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadii.m),
        border: Border.all(color: c.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              key: Key('categoryLinePick-${widget.index}'),
              borderRadius: BorderRadius.circular(AppRadii.m),
              onTap: () async {
                final picked = await pickCategory(
                  context,
                  categories: state.categoriesByUse,
                  selectedId: widget.line.categoryId,
                );
                if (picked != null) {
                  bloc.add(
                    CategoryLineChanged(widget.index, categoryId: picked.id),
                  );
                }
              },
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.s),
                child: Row(
                  children: [
                    CategoryBadge(category, size: 32),
                    const SizedBox(width: AppSpacing.s),
                    Expanded(
                      child: Text(
                        category?.name ?? context.l10n.chooseCategory,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall!.copyWith(
                          color: category == null ? c.inkMuted : c.ink,
                        ),
                      ),
                    ),
                    Icon(AppIcons.chevronDown, size: 14, color: c.inkMuted),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            width: 104,
            child: TextField(
              key: Key('categoryLineAmount-${widget.index}'),
              controller: _amount,
              focusNode: _focus,
              textAlign: TextAlign.end,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: context.text.titleSmall,
              decoration: const InputDecoration(
                isDense: true,
                hintText: '0',
                contentPadding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.s,
                  vertical: AppSpacing.s,
                ),
              ),
              onChanged: (_) {
                final m = AmountField.read(_amount, state.currency);
                if (m != null) {
                  bloc.add(CategoryLineChanged(widget.index, minor: m.minor));
                }
              },
            ),
          ),
          IconButton(
            key: Key('categoryLineRemove-${widget.index}'),
            tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
            visualDensity: VisualDensity.compact,
            onPressed: () => bloc.add(CategoryLineRemoved(widget.index)),
            icon: Icon(AppIcons.close, size: 16, color: c.inkMuted),
          ),
        ],
      ),
    );
  }
}

/// Every account as a one-tap chip in a sideways-scrolling row, the chosen
/// one scrolled into view, under an optional [label].
class _AccountStrip extends StatelessWidget {
  const _AccountStrip({
    super.key,
    required this.accounts,
    required this.selectedId,
    required this.onSelected,
    this.label,
  });

  final List<Account> accounts;
  final String? selectedId;
  final ValueChanged<String> onSelected;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null) _FieldLabel(label!),
        _ChipStrip(
          selected: selectedId,
          chips: [
            for (final a in accounts)
              (
                id: a.id,
                chip: PillButton(
                  key: Key('account-${a.name}'),
                  label: a.name,
                  leading: AccountBadge.of(a, size: 20),
                  selected: a.id == selectedId,
                  onTap: () {
                    if (a.id == selectedId) return;
                    Haptics.selection();
                    onSelected(a.id);
                  },
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// A row of chips that scrolls sideways and keeps the [selected] one in
/// view. A chip with a null id is a divider. [leading] stays put at the
/// start while the chips scroll beside it (Transfer's list button, #210).
class _ChipStrip extends StatefulWidget {
  const _ChipStrip({required this.chips, this.selected, this.leading});

  final List<({Object? id, Widget chip})> chips;
  final Object? selected;
  final Widget? leading;

  @override
  State<_ChipStrip> createState() => _ChipStripState();
}

class _ChipStripState extends State<_ChipStrip> {
  final _selected = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  @override
  void didUpdateWidget(_ChipStrip old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    }
  }

  void _reveal() {
    final chip = _selected.currentContext;
    if (chip == null || !mounted) return;
    // Only along the row: the page itself stays where it is.
    final box = chip.findRenderObject();
    if (box == null) return;
    Scrollable.of(chip).position.ensureVisible(
      box,
      alignment: 0.5,
      duration: AppMotion.base,
      curve: AppMotion.out,
    );
  }

  @override
  Widget build(BuildContext context) {
    final leading = widget.leading;
    final row = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsetsDirectional.only(
        start: leading == null ? AppSpacing.page : 0,
        end: AppSpacing.page,
      ),
      child: Row(
        children: [
          for (final (i, c) in widget.chips.indexed)
            if (c.id == null)
              Container(
                width: 1,
                height: 24,
                margin: const EdgeInsetsDirectional.only(end: AppSpacing.s),
                color: context.colors.line,
              )
            else
              Padding(
                key: c.id == widget.selected ? _selected : ValueKey(i),
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.s),
                child: c.chip,
              ),
        ],
      ),
    );
    if (leading == null) return row;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: AppSpacing.page),
      child: Row(
        children: [
          leading,
          // Outside the scrolling: chips leave a gap, never touch it.
          const SizedBox(width: AppSpacing.s),
          Expanded(child: row),
        ],
      ),
    );
  }
}

/// Transfers (DECISIONS #180): From and To, each an account or a person,
/// with Swap. An account and a person make a loan; two people go through
/// an account (#167). What saving does is spelt out under them.
class _TransferEnds extends StatelessWidget {
  const _TransferEnds({required this.state});

  final TransactionFormState state;

  /// One picker for either end: accounts with their balances, then people
  /// with where the user stands, then Add person.
  Future<void> _choose(BuildContext context, {required bool to}) async {
    final bloc = context.read<TransactionFormBloc>();
    final l = context.l10n;
    final masked = context.read<HideBalanceCubit>().state.masked;
    const addNew = (id: '_add', isPerson: true);
    final current = to ? state.toEnd : state.fromEnd;
    final other = to ? state.fromEnd : state.toEnd;
    // An edit keeps what it is: accounts stay accounts, people people.
    final accounts = !state.isEditing || current?.isPerson == false;
    final people = !state.isEditing || current?.isPerson == true;
    final picked = await pickOne<TransferEnd>(
      context,
      title: to ? l.toAccount : l.fromAccount,
      selected: current,
      items: [
        if (accounts)
          for (final a in state.accountsByUse)
            if (other != (id: a.id, isPerson: false))
              PickItem(
                value: (id: a.id, isPerson: false),
                title: a.name,
                subtitle: _amountText(state.accountBalance(a), masked),
                leading: AccountBadge.of(a, size: 36),
                group: l.accounts,
              ),
        if (people) ...[
          for (final p in state.people)
            if (other != (id: p.id, isPerson: true))
              PickItem(
                value: (id: p.id, isPerson: true),
                title: p.name,
                subtitle: _standing(context, state.standingWith(p.id), masked),
                leading: PersonBadge(p.name, size: 36),
                group: l.people,
              ),
          _addPersonItem(addNew, l.addPerson, group: l.people),
        ],
      ],
    );
    if (picked == null || !context.mounted) return;
    Person? added;
    if (picked == addNew) {
      added = await addPerson(context);
      if (added == null) return;
    }
    bloc.add(
      TransferEndChanged(
        added == null ? picked : (id: added.id, isPerson: true),
        to: to,
        added: added,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final bloc = context.read<TransactionFormBloc>();
    final from = state.fromEnd;
    final to = state.toEnd;

    /// Accounts by use, then people, to tap without opening anything;
    /// the list button keeps balances, standings and Add person (#210).
    Widget strip(Key key, {required bool isTo}) {
      final current = isTo ? to : from;
      final other = isTo ? from : to;
      // An edit keeps what it is: accounts stay accounts, people people.
      final accounts = !state.isEditing || current?.isPerson == false;
      final people = !state.isEditing || current?.isPerson == true;
      ({Object? id, Widget chip}) chip(
        TransferEnd end,
        String name,
        Widget badge,
      ) {
        final taken = end == other;
        final chip = PillButton(
          key: Key(
            '${isTo ? 'to' : 'from'}-${end.isPerson ? 'person' : 'account'}-$name',
          ),
          label: name,
          leading: badge,
          selected: end == current,
          onTap: taken
              ? null
              : () {
                  if (end == current) return;
                  Haptics.selection();
                  bloc.add(TransferEndChanged(end, to: isTo));
                },
        );
        return (
          id: end,
          chip: taken ? Opacity(opacity: 0.4, child: chip) : chip,
        );
      }

      final accountChips = [
        if (accounts)
          for (final a in state.accountsByUse)
            chip(
              (id: a.id, isPerson: false),
              a.name,
              AccountBadge.of(a, size: 20),
            ),
      ];
      final personChips = [
        if (people)
          for (final p in state.people)
            chip(
              (id: p.id, isPerson: true),
              p.name,
              PersonBadge(p.name, size: 20),
            ),
      ];
      return _ChipStrip(
        selected: current,
        leading: Tooltip(
          message: isTo ? l.toAccount : l.fromAccount,
          child: Pressable(
            child: Material(
              key: key,
              color: context.colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.m),
                side: BorderSide(color: context.colors.line),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadii.m),
                onTap: () => _choose(context, to: isTo),
                child: SizedBox.square(
                  // As tall as the chips beside it, large text too.
                  dimension: 18 + MediaQuery.textScalerOf(context).scale(18),
                  child: Icon(
                    AppIcons.seeAll,
                    size: 18,
                    color: context.colors.ink,
                    semanticLabel: l.transferChoose,
                  ),
                ),
              ),
            ),
          ),
        ),
        chips: [
          ...accountChips,
          if (accountChips.isNotEmpty && personChips.isNotEmpty)
            (id: null, chip: const SizedBox.shrink()),
          ...personChips,
        ],
      );
    }

    final explained =
        from != null &&
        to != null &&
        from != to &&
        (state.isPeopleTransfer ||
            (state.transferLoan != null && state.money.isPositive));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(l.fromAccount),
        strip(const Key('transferFrom'), isTo: false),
        const SizedBox(height: AppSpacing.m),
        _FieldLabel(
          l.toAccount,
          trailing: TextButton.icon(
            key: const Key('swapEnds'),
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: from == null && to == null
                ? null
                : () {
                    Haptics.selection();
                    bloc.add(const TransferSwapped());
                  },
            icon: const Icon(AppIcons.transfer, size: 16),
            label: Text(l.swap),
          ),
        ),
        strip(const Key('transferTo'), isTo: true),
        if (state.isPeopleTransfer) ...[
          const SizedBox(height: AppSpacing.m),
          _AccountStrip(
            key: const Key('throughAccount'),
            label: l.recordedThrough,
            accounts: state.accountsByUse,
            selectedId: state.accountId,
            onSelected: (id) => bloc.add(AccountChanged(id)),
          ),
        ],
        if (explained) _TransferEffect(state: state),
      ],
    );
  }
}

/// [m] formatted, or dots while balances are hidden.
String _amountText(Money m, bool masked) =>
    masked ? '•••' : const MoneyFormat().format(m);

/// Where the user stands with someone: "Owes you Rs 3,000", "You owe
/// Rs 1,200", "Settled".
String _standing(BuildContext context, Money m, bool masked) {
  final l = context.l10n;
  final amount = _amountText(m.abs(), masked);
  return m.isZero
      ? l.settled
      : m.isPositive
      ? l.transferOwesYou(amount)
      : l.transferYouOwe(amount);
}

/// What saving a transfer with a person does, before → after (new ones
/// only; an edit's "before" already holds it). With an account it's a
/// loan: "Saved as a loan: Ahmed paid you Rs 2,000 into Cash", the
/// person's balance and the account's. Between two people: "Ali paid
/// Bilal Rs 5,000 for you", both balances, and that the account doesn't
/// move.
class _TransferEffect extends StatelessWidget {
  const _TransferEffect({required this.state});

  final TransactionFormState state;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    const format = MoneyFormat();
    final money = state.money;
    final masked = context.watch<HideBalanceCubit>().state.masked;
    String describe(Money m) => masked
        ? '•••'
        : m.isZero
        ? l.settled
        : m.isPositive
        ? l.owesYouAmount(format.format(m))
        : l.youOweAmount(format.format(m.abs()));
    Widget line(String name, String before, String after) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Text('$name: $before → $after', style: context.text.bodySmall),
    );
    Widget person(Person p, Money change) {
      final before = state.balanceOf(p.id, money.currency);
      return line(p.name, describe(before), describe(before + change));
    }

    final account = state.account;
    final loan = state.transferLoan;
    final String title;
    final List<Widget> lines;
    if (loan == null) {
      final from = state.person!;
      final to = state.toPerson!;
      title = money.isPositive
          ? l.paidForYouAmount(from.name, to.name, format.format(money))
          : l.paidForYou(from.name, to.name);
      lines = [
        if (!state.isEditing && money.isPositive) ...[
          // Received from the payer: their balance goes down; given to
          // the payee: theirs goes up.
          person(from, -money),
          person(to, money),
        ],
        if (account != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              l.throughUnchanged(account.name),
              style: context.text.bodySmall?.copyWith(color: c.inkMuted),
            ),
          ),
      ];
    } else {
      final p = (state.person ?? state.toPerson)!;
      final a = account!;
      // Given: they owe the user more and the account has less; received:
      // the other way round.
      final change = loan == UdhaarDirection.gave ? money : -money;
      final before = state.accountBalance(a);
      final amount = format.format(money);
      title = loan == UdhaarDirection.gave
          ? l.transferLoanGiven(p.name, amount, a.name)
          : l.transferLoanReceived(p.name, amount, a.name);
      lines = [
        person(p, change),
        line(
          a.name,
          _amountText(before, masked),
          _amountText(before - change, masked),
        ),
      ];
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        AppSpacing.m,
        AppSpacing.l,
        0,
      ),
      child: DecoratedBox(
        key: const Key('transferEffect'),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(AppRadii.m),
          border: Border.all(color: c.line.withValues(alpha: 0.6)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.text.titleSmall),
              ...lines,
            ],
          ),
        ),
      ),
    );
  }
}

/// The note, typed right here (no sheet).
class _NoteField extends StatefulWidget {
  const _NoteField({required this.state});

  final TransactionFormState state;

  @override
  State<_NoteField> createState() => _NoteFieldState();
}

class _NoteFieldState extends State<_NoteField> {
  late final _controller = TextEditingController(text: widget.state.note);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: TextField(
        key: const Key('noteField'),
        controller: _controller,
        minLines: 1,
        maxLines: 4,
        maxLength: 500,
        textCapitalization: TextCapitalization.sentences,
        style: context.text.bodyLarge,
        decoration: InputDecoration(
          hintText: context.l10n.notePlaceholder,
          counterText: '',
          prefixIcon: Icon(AppIcons.note, size: 18, color: c.inkMuted),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadii.l),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadii.l),
            borderSide: BorderSide(color: c.brand.withValues(alpha: 0.5)),
          ),
        ),
        onChanged: (v) =>
            context.read<TransactionFormBloc>().add(NoteChanged(v)),
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
      ),
    );
  }
}

/// A labelled, tappable card that opens a picker (accounts, person).
class _PickCard extends StatelessWidget {
  const _PickCard({
    super.key,
    required this.label,
    required this.title,
    required this.onTap,
    this.leading,
  });

  final String label;
  final String title;
  final Widget? leading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(AppRadii.m),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.m),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: context.text.bodySmall),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(width: AppSpacing.s),
                  ],
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                  ),
                  DirectionalIcon(
                    AppIcons.chevronRight,
                    size: 14,
                    color: c.inkMuted,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A section's small label ("Paid from", "When"), with an optional action
/// at the end (Transfer's swap).
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text, {this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(
      AppSpacing.page,
      0,
      AppSpacing.s,
      AppSpacing.xs,
    ),
    // The action ("Split", "Swap") moves under the label rather than off
    // the screen when both don't fit (narrow phones, large text).
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          text,
          style: context.text.labelMedium!.copyWith(
            color: context.colors.inkMuted,
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// A choice in a row of equal tiles: a top line (a word or an icon) over a
/// small caption, outlined when chosen. The day buttons and the extras.
class _OptionTile extends StatelessWidget {
  const _OptionTile({
    super.key,
    required this.top,
    required this.caption,
    required this.onTap,
    this.selected = false,
  });

  final Widget top;
  final String caption;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = selected ? c.brand : c.ink;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.m),
      side: BorderSide(
        color: selected ? c.brand.withValues(alpha: 0.35) : Colors.transparent,
        width: 1.5,
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      child: Pressable(
        child: Material(
          color: selected ? c.brand.withValues(alpha: 0.12) : c.surface,
          shape: shape,
          child: InkWell(
            customBorder: shape,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.s,
              ),
              child: Column(
                children: [
                  // Words shrink rather than being cut off (Urdu, large
                  // text, a narrow phone).
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: IconTheme.merge(
                      data: IconThemeData(color: fg, size: 20),
                      child: DefaultTextStyle.merge(
                        style: context.text.titleSmall!.copyWith(color: fg),
                        maxLines: 1,
                        child: top,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      caption,
                      maxLines: 1,
                      style: context.text.labelSmall!.copyWith(
                        color: selected ? c.brand : c.inkMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Equal tiles in rows of [columns]; [columns] keeps their width the same
/// when some are missing (no Split on an income, no Repeat when editing).
/// More tiles than [columns] wrap onto the next row.
class _TileRow extends StatelessWidget {
  const _TileRow({required this.children, this.columns});

  final List<Widget> children;
  final int? columns;

  @override
  Widget build(BuildContext context) {
    final n = columns ?? children.length;
    final rows = (children.length / n).ceil().clamp(1, children.length + 1);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: Column(
        children: [
          for (var r = 0; r < rows; r++) ...[
            if (r > 0) const SizedBox(height: AppSpacing.s),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < n; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.s),
                  Expanded(
                    child: r * n + i < children.length
                        ? children[r * n + i]
                        : const SizedBox(),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// When: Today / Yesterday in one tap, any other day from the calendar,
/// and the time on its own. Changing the day keeps the time and back.
class _WhenSection extends StatelessWidget {
  const _WhenSection({required this.state});

  final TransactionFormState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TransactionFormBloc>();
    final l = context.l10n;
    final at = state.occurredAt;
    final today = DateUtils.dateOnly(DateTime.now());
    final yesterday = DateUtils.addDaysToDate(today, -1);
    final day = DateUtils.dateOnly(at);
    final other = day != today && day != yesterday;

    void moveTo(DateTime d) {
      if (d == day) return;
      Haptics.selection();
      bloc.add(
        DateChanged(DateTime(d.year, d.month, d.day, at.hour, at.minute)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(l.whenLabel),
        _TileRow(
          children: [
            _OptionTile(
              key: const Key('dayToday'),
              top: Text(l.today),
              caption: context.shortDate(today),
              selected: day == today,
              onTap: () => moveTo(today),
            ),
            _OptionTile(
              key: const Key('dayYesterday'),
              top: Text(l.yesterday),
              caption: context.shortDate(yesterday),
              selected: day == yesterday,
              onTap: () => moveTo(yesterday),
            ),
            _OptionTile(
              key: const Key('dateChip'),
              top: Text(l.otherDay),
              caption: other ? context.shortDate(day) : l.pickDay,
              selected: other,
              onTap: () => _chooseDay(context, state),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: PillButton(
              key: const Key('timeChip'),
              icon: AppIcons.clock,
              label: context.timeLabel(at),
              showChevron: true,
              onTap: () => _chooseTime(context, state),
            ),
          ),
        ),
      ],
    );
  }
}

/// Receipt, tags, split, repeat and warranty as labelled tiles; each
/// caption says what's set ("1 receipt", "Split · 2", "Monthly", "1 year").
/// Five fit in a row on most phones; at large text or on a narrow phone
/// they wrap into rows of three.
class _AddMore extends StatelessWidget {
  const _AddMore({required this.state});

  final TransactionFormState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TransactionFormBloc>();
    final l = context.l10n;
    final receipts = state.receiptCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(l.addMore),
        LayoutBuilder(
          builder: (context, box) {
            final tile =
                (box.maxWidth - 2 * AppSpacing.page - 4 * AppSpacing.s) / 5;
            final fits = tile >= MediaQuery.textScalerOf(context).scale(56);
            return _TileRow(
              columns: fits ? 5 : 3,
              children: [
                _OptionTile(
                  key: const Key('receiptChip'),
                  top: const Icon(AppIcons.camera),
                  caption: receipts == 0 ? l.receipt : l.receiptCount(receipts),
                  selected: receipts > 0,
                  onTap: () async {
                    if (receipts == 0) {
                      final path = await pickReceiptImage(context);
                      if (path != null) bloc.add(ReceiptAdded(path));
                      return;
                    }
                    await showAppSheet<void>(
                      context,
                      title: l.receipts,
                      builder: (_) => BlocProvider.value(
                        value: bloc,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.xl,
                            0,
                            AppSpacing.xl,
                            AppSpacing.xl,
                          ),
                          child:
                              BlocBuilder<
                                TransactionFormBloc,
                                TransactionFormState
                              >(
                                builder: (context, s) => ReceiptStrip(
                                  receipts: [
                                    for (final a in s.keptAttachments)
                                      ReceiptRef.stored(a),
                                    for (final p in s.newReceiptPaths)
                                      ReceiptRef.picked(p),
                                  ],
                                  onAdd: (path) => bloc.add(ReceiptAdded(path)),
                                  onRemove: (r) => bloc.add(
                                    ReceiptRemoved(
                                      attachment: r.attachment,
                                      path: r.path,
                                    ),
                                  ),
                                ),
                              ),
                        ),
                      ),
                    );
                  },
                ),
                _OptionTile(
                  key: const Key('tagsChip'),
                  top: const Icon(AppIcons.tag),
                  caption: state.tags.isEmpty
                      ? l.tags
                      : l.tagCount(state.tags.length),
                  selected: state.tags.isNotEmpty,
                  onTap: () async {
                    final text = await editTextSheet(
                      context,
                      title: l.tags,
                      initial: state.tags.join(', '),
                      hint: l.tagsHint,
                      doneLabel: l.done,
                    );
                    if (text != null) bloc.add(TagsChanged(text));
                  },
                ),
                if (state.canSplit)
                  _OptionTile(
                    key: const Key('splitChip'),
                    top: Icon(AppIcons.people.regular),
                    caption: state.isSplit
                        ? '${l.split} · ${state.splitWith.length}'
                        : l.split,
                    selected: state.isSplit,
                    onTap: () => _chooseSplitPeople(context, state),
                  ),
                if (!state.isEditing &&
                    !state.isSplit &&
                    !state.isCategorySplit &&
                    !state.isPeopleTransfer)
                  _OptionTile(
                    key: const Key('repeatChip'),
                    top: Icon(AppIcons.recurring.regular),
                    caption: state.repeat == null
                        ? l.repeat
                        : frequencyLabel(context, state.repeat!),
                    selected: state.repeat != null,
                    onTap: () => _chooseRepeat(context, state),
                  ),
                if (state.canWarranty)
                  _OptionTile(
                    key: const Key('warrantyChip'),
                    top: Icon(AppIcons.warranty.regular),
                    caption: switch (state.warranty) {
                      null => l.warranty,
                      final w when w.months != null => context.warrantyLength(
                        w.months!,
                      ),
                      final w => context.shortDate(w.end.toLocal()),
                    },
                    selected: state.warranty != null,
                    onTap: () => _chooseWarranty(context, state),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Warranty: how long, and what the item is (the note until changed).
Future<void> _chooseWarranty(
  BuildContext context,
  TransactionFormState state,
) async {
  final bloc = context.read<TransactionFormBloc>();
  final choice = await showExpenseWarrantySheet(
    context,
    start: CalendarDay.of(state.occurredAt),
    defaultItem: state.note.trim(),
    current: state.warranty,
  );
  if (choice != null) bloc.add(WarrantyChanged(choice.draft));
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.state});

  final TransactionFormState state;

  /// A split bill first asks how it's shared; anything missing is
  /// reported before that.
  Future<void> _save(BuildContext context) async {
    final bloc = context.read<TransactionFormBloc>();
    if (!state.isSplit || state.missing != null) {
      bloc.add(const FormSubmitted());
      return;
    }
    FocusScope.of(context).unfocus();
    final shares = await _confirmSplit(context, state);
    if (shares != null) bloc.add(FormSubmitted(shares: shares));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final label = state.isUdhaar
        ? l.saveUdhaar
        : state.isSplit
        ? l.saveSplit
        : switch (state.type) {
            TransactionType.income => l.saveIncome,
            TransactionType.transfer => l.saveTransfer,
            _ => l.saveExpense,
          };
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        AppSpacing.xs,
        AppSpacing.l,
        AppSpacing.m,
      ),
      child: FilledButton(
        key: const Key('saveEntry'),
        onPressed: state.canSave ? () => _save(context) : null,
        child: Text(label),
      ),
    );
  }
}

/// A new day, keeping the time.
Future<void> _chooseDay(
  BuildContext context,
  TransactionFormState state,
) async {
  final bloc = context.read<TransactionFormBloc>();
  final current = state.occurredAt;
  final day = await showDatePicker(
    context: context,
    initialDate: current,
    firstDate: DateTime(2000),
    lastDate: DateTime.now().add(const Duration(days: 366)),
  );
  if (day == null) return;
  bloc.add(
    DateChanged(
      DateTime(day.year, day.month, day.day, current.hour, current.minute),
    ),
  );
}

/// A new time, keeping the day.
Future<void> _chooseTime(
  BuildContext context,
  TransactionFormState state,
) async {
  final bloc = context.read<TransactionFormBloc>();
  final current = state.occurredAt;
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(current),
  );
  if (time == null) return;
  bloc.add(
    DateChanged(
      DateTime(
        current.year,
        current.month,
        current.day,
        time.hour,
        time.minute,
      ),
    ),
  );
}

/// Udhaar: who, and which way the money went.
class _UdhaarSection extends StatelessWidget {
  const _UdhaarSection({required this.state});

  final TransactionFormState state;

  Future<void> _choosePerson(BuildContext context) async {
    final bloc = context.read<TransactionFormBloc>();
    final l = context.l10n;
    const addNew = '_add';
    final picked = await pickOne<String>(
      context,
      title: l.choosePerson,
      selected: state.personId,
      searchable: state.people.isNotEmpty,
      items: [
        _addPersonItem(addNew, l.addPerson),
        for (final p in state.people) _personItem(p),
      ],
    );
    if (picked == null || !context.mounted) return;
    if (picked != addNew) {
      bloc.add(PersonChanged(picked));
      return;
    }
    final person = await addPerson(context);
    if (person != null) bloc.add(PersonAdded(person));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final person = state.person;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
      child: Column(
        children: [
          SegmentedPicker<UdhaarDirection>(
            key: const Key('udhaarDirection'),
            value: state.udhaarDirection,
            onChanged: (d) => context.read<TransactionFormBloc>().add(
              UdhaarDirectionChanged(d),
            ),
            options: [
              PickerOption(UdhaarDirection.gave, l.iGave),
              PickerOption(UdhaarDirection.received, l.iReceived),
            ],
          ),
          const SizedBox(height: AppSpacing.s),
          _PickCard(
            key: const Key('personCard'),
            label: l.person,
            title: person?.name ?? l.choosePerson,
            leading: person == null ? null : PersonBadge(person.name, size: 26),
            onTap: () => _choosePerson(context),
          ),
        ],
      ),
    );
  }
}

PickItem<String> _personItem(Person p) => PickItem(
  value: p.id,
  title: p.name,
  leading: PersonBadge(p.name, size: 36),
);

/// "Add person", kept in view whatever is searched in a picker.
PickItem<T> _addPersonItem<T>(T value, String title, {String? group}) =>
    PickItem(
      value: value,
      title: title,
      leading: const TintedBadge(icon: AppIcons.plus, size: 36),
      trailing: const SizedBox.shrink(),
      pinned: true,
      group: group,
    );

/// Who a bill is split with. "Add person" creates one, ticks them and
/// reopens the list, so several can be added in one go.
Future<void> _chooseSplitPeople(
  BuildContext context,
  TransactionFormState state,
) async {
  final bloc = context.read<TransactionFormBloc>();
  final l = context.l10n;
  const addNew = '_add';
  final added = <Person>[];
  var chosen = {...state.splitWith};
  while (true) {
    final picked = await pickMany<String>(
      context,
      title: l.splitWith,
      selected: chosen,
      doneLabel: l.done,
      clearLabel: l.clear,
      items: [
        _addPersonItem(addNew, l.addPerson),
        for (final p in [...state.people, ...added]) _personItem(p),
      ],
    );
    if (!context.mounted) return;
    if (picked == null) {
      if (added.isEmpty) return;
      break; // Keep the people just added, ticked.
    }
    chosen = picked;
    if (!chosen.remove(addNew)) break;
    final person = await addPerson(context);
    if (!context.mounted) return;
    if (person != null) {
      added.add(person);
      chosen.add(person.id);
    }
  }
  bloc.add(
    SplitPeopleChanged([
      for (final p in [...state.people, ...added])
        if (chosen.contains(p.id)) p.id,
    ], added: added),
  );
}

/// How a split bill is shared: an amount for the user and for each
/// person, equal to start with. Null if dismissed.
Future<List<SplitShare>?> _confirmSplit(
  BuildContext context,
  TransactionFormState state,
) => showAppSheet<List<SplitShare>>(
  context,
  name: 'split_bill',
  title: context.l10n.splitTitle(const MoneyFormat().format(state.money)),
  builder: (_) => _SplitSheet(state: state),
);

class _SplitSheet extends StatefulWidget {
  const _SplitSheet({required this.state});

  final TransactionFormState state;

  @override
  State<_SplitSheet> createState() => _SplitSheetState();
}

class _SplitSheetState extends State<_SplitSheet> {
  late final List<SplitShare> _even = widget.state.evenShares;
  late final List<TextEditingController> _fields = [
    for (final s in _even) TextEditingController(text: _text(s.amount)),
  ];

  static String _text(Money m) => AmountBuffer.fromMoney(m).text;

  Money get _total => widget.state.money;

  /// What's typed, or null while any amount is invalid.
  List<SplitShare>? get _shares {
    final shares = <SplitShare>[];
    for (final (i, s) in _even.indexed) {
      final amount = AmountField.read(_fields[i], _total.currency);
      if (amount == null) return null;
      shares.add(SplitShare(s.personId, amount));
    }
    return shares;
  }

  void _splitEqually() {
    for (final (i, s) in _even.indexed) {
      _fields[i].text = _text(s.amount);
    }
  }

  @override
  void dispose() {
    for (final f in _fields) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final names = {for (final p in widget.state.splitPeople) p.id: p.name};
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.l,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.splitHint,
            style: context.text.bodySmall!.copyWith(color: c.inkMuted),
          ),
          const SizedBox(height: AppSpacing.m),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final (i, s) in _even.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s),
                    child: Row(
                      children: [
                        PersonBadge(
                          s.isMine ? l.splitYou : names[s.personId]!,
                          size: 36,
                        ),
                        const SizedBox(width: AppSpacing.m),
                        Expanded(
                          child: AmountField(
                            key: Key('share-$i'),
                            controller: _fields[i],
                            currency: _total.currency,
                            label: s.isMine ? l.splitYou : names[s.personId]!,
                            invalidMessage: l.invalidAmount,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          ListenableBuilder(
            listenable: Listenable.merge(_fields),
            builder: (context, _) {
              final shares = _shares;
              final ok = shares != null && sharesAddUp(_total, shares);
              final left = shares == null
                  ? null
                  : _total -
                        Money.sum(shares.map((s) => s.amount), _total.currency);
              final format = const MoneyFormat().format;
              final status = ok
                  ? l.splitAddsUp(format(_total))
                  : left == null
                  ? l.invalidAmount
                  : left.isNegative
                  ? l.splitOver(format(-left))
                  : l.splitLeft(format(left));
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          status,
                          key: const Key('splitStatus'),
                          style: context.text.bodySmall!.copyWith(
                            color: ok ? c.inkMuted : c.danger,
                          ),
                        ),
                      ),
                      TextButton(
                        key: const Key('splitEqually'),
                        onPressed: _splitEqually,
                        child: Text(l.splitEqually),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s),
                  FilledButton(
                    key: const Key('confirmSplit'),
                    onPressed: ok ? () => Navigator.pop(context, shares) : null,
                    child: Text(l.saveSplit),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Repeat: never / daily / weekly / monthly / yearly, and a reminder.
Future<void> _chooseRepeat(
  BuildContext context,
  TransactionFormState state,
) async {
  final bloc = context.read<TransactionFormBloc>();
  final l = context.l10n;
  final result = await showAppSheet<(RecurrenceFrequency?, bool)>(
    context,
    name: 'repeat',
    title: l.repeat,
    builder: (sheet) {
      var frequency = state.repeat;
      var remind = state.remind;
      return StatefulBuilder(
        builder: (sheet, setState) {
          Widget option(RecurrenceFrequency? f, String label) => ListTile(
            key: Key('repeat-${f?.name ?? 'never'}'),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
            ),
            title: Text(label, style: sheet.text.titleSmall),
            trailing: frequency == f
                ? Icon(AppIcons.check, color: sheet.colors.brand, size: 20)
                : null,
            onTap: () => setState(() {
              frequency = f;
              if (f == null) remind = false;
            }),
          );
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              option(null, l.repeatNever),
              for (final f in RecurrenceFrequency.values)
                option(f, frequencyLabel(sheet, f)),
              SwitchListTile(
                key: const Key('remindSwitch'),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                ),
                title: Text(l.remindMe, style: sheet.text.titleSmall),
                subtitle: Text(l.remindMeHint),
                value: remind,
                onChanged: frequency == null
                    ? null
                    : (v) async {
                        Haptics.selection();
                        if (v) {
                          await getIt<ReminderScheduler>().requestPermission();
                        }
                        setState(() => remind = v);
                      },
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: FilledButton(
                  key: const Key('repeatDone'),
                  onPressed: () => Navigator.pop(sheet, (frequency, remind)),
                  child: Text(l.done),
                ),
              ),
            ],
          );
        },
      );
    },
  );
  if (result != null) bloc.add(RepeatChanged(result.$1, remind: result.$2));
}

/// Under the amount on a Duplicate: where it came from, so a copy is never
/// mistaken for the original being edited.
class _CopyNote extends StatelessWidget {
  const _CopyNote(this.from);

  final DateTime from;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: Row(
        key: const Key('copyNote'),
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(AppIcons.duplicate, size: 16, color: c.inkMuted),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              context.l10n.duplicateNote(context.dayLabel(from)),
              textAlign: TextAlign.center,
              style: context.text.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
