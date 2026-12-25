import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../di/injection.dart';
import '../telemetry/telemetry.dart';
import '../theme/app_tokens.dart';
import '../theme/context_x.dart';
import 'app_icons.dart';
import '../feedback/haptics.dart';

/// Opens a modal bottom sheet with the app's standard chrome: drag handle,
/// optional [title], safe-area padding, and keyboard avoidance.
///
/// With [name] (snake_case), Analytics counts the sheet as a screen
/// while it's open (DECISIONS #196).
///
/// Sheets always open on the root navigator so they cover the floating
/// glass nav bar, whichever tab they're opened from.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  String? title,
  required WidgetBuilder builder,
  bool expand = false,
  String? name,
}) async {
  final telemetry = name == null ? null : getIt<Telemetry>();
  telemetry?.sheet(name!);
  try {
    return await _showSheet<T>(context, title, builder, expand);
  } finally {
    telemetry?.sheetClosed();
  }
}

Future<T?> _showSheet<T>(
  BuildContext context,
  String? title,
  WidgetBuilder builder,
  bool expand,
) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      final media = MediaQuery.of(sheetContext);
      final body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                0,
                AppSpacing.xl,
                AppSpacing.m,
              ),
              child: Text(title, style: sheetContext.text.titleLarge),
            ),
          Flexible(child: builder(sheetContext)),
        ],
      );
      // Above the keyboard, or else above the phone's navigation bar,
      // which edge-to-edge Android draws over the app (#195).
      return Padding(
        padding: EdgeInsets.only(
          bottom: math.max(media.viewInsets.bottom, media.viewPadding.bottom),
        ),
        child: expand
            ? SizedBox(height: media.size.height * 0.92, child: body)
            : ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: media.size.height * 0.85,
                ),
                child: body,
              ),
      );
    },
  );
}

/// One row in a pick sheet.
@immutable
class PickItem<T> {
  const PickItem({
    required this.value,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.pinned = false,
    this.group,
  });

  final T value;
  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;

  /// Stays in the list whatever is searched (e.g. "Add person").
  final bool pinned;

  /// A heading over each run of items in the same group ("Accounts",
  /// "People"); none when null.
  final String? group;
}

/// Lists at least this long get a search field.
const int kSearchFrom = 8;

/// Whether [query] appears in any of [texts], ignoring case and spacing at
/// the ends. An empty query matches everything.
bool matchesSearch(String query, Iterable<String?> texts) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  return texts.any((t) => t != null && t.toLowerCase().contains(q));
}

/// The search box at the top of a pick sheet; filters as you type.
class SheetSearchField extends StatelessWidget {
  const SheetSearchField({super.key, required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.xl,
      0,
      AppSpacing.xl,
      AppSpacing.s,
    ),
    child: TextField(
      key: const Key('sheetSearch'),
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      // No unfocus on tapping outside: closing the keyboard as a finger
      // lands on a result resizes the sheet under it and the tap is lost.
      // Dragging the results closes it instead.
      decoration: InputDecoration(
        hintText: context.l10n.search,
        prefixIcon: const Icon(AppIcons.search),
        isDense: true,
      ),
    ),
  );
}

/// "Nothing matches", under a search with no results.
class _NoMatches extends StatelessWidget {
  const _NoMatches();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.xl),
    child: Text(
      context.l10n.noMatches,
      key: const Key('sheetNoMatches'),
      textAlign: TextAlign.center,
      style: context.text.bodyMedium!.copyWith(color: context.colors.inkMuted),
    ),
  );
}

/// A sheet listing [items]; returns the tapped value. Long lists get a
/// search field; [searchable] forces it on or off.
Future<T?> pickOne<T>(
  BuildContext context, {
  required String title,
  required List<PickItem<T>> items,
  T? selected,
  bool? searchable,
}) {
  return showAppSheet<T>(
    context,
    title: title,
    builder: (context) => _SearchableList<T>(
      items: items,
      searchable: searchable,
      bottomPadding: AppSpacing.l,
      row: (item) => _PickRow(
        item: item,
        selected: item.value == selected,
        onTap: () => Navigator.pop(context, item.value),
      ),
    ),
  );
}

/// [items] with a search field on top once there are [kSearchFrom].
class _SearchableList<T> extends StatefulWidget {
  const _SearchableList({
    required this.items,
    required this.row,
    this.searchable,
    this.bottomPadding = 0,
  });

  final List<PickItem<T>> items;
  final bool? searchable;
  final Widget Function(PickItem<T>) row;
  final double bottomPadding;

  @override
  State<_SearchableList<T>> createState() => _SearchableListState<T>();
}

class _SearchableListState<T> extends State<_SearchableList<T>> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final searchable =
        widget.searchable ??
        widget.items.where((i) => !i.pinned).length >= kSearchFrom;
    final shown = [
      for (final i in widget.items)
        if (i.pinned || matchesSearch(_query, [i.title, i.subtitle])) i,
    ];
    final nothing = shown.every((i) => i.pinned) && _query.trim().isNotEmpty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (searchable)
          SheetSearchField(onChanged: (q) => setState(() => _query = q)),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.only(bottom: widget.bottomPadding),
            children: [
              for (final (i, item) in shown.indexed) ...[
                if (item.group case final group?
                    when i == 0 || shown[i - 1].group != group)
                  _GroupHeading(group),
                widget.row(item),
              ],
              if (nothing) const _NoMatches(),
            ],
          ),
        ),
      ],
    );
  }
}

/// The small heading over a group of items in a pick sheet.
class _GroupHeading extends StatelessWidget {
  const _GroupHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.xl,
      AppSpacing.s,
      AppSpacing.xl,
      AppSpacing.xs,
    ),
    child: Text(
      text,
      style: context.text.labelMedium!.copyWith(color: context.colors.inkMuted),
    ),
  );
}

/// A sheet with checkable [items]; returns the chosen set, or null if
/// dismissed. An empty result means "no filter". A pinned item is an
/// action (e.g. "Add person"), not a choice: tapping it closes the sheet
/// with the choice so far plus its value, for the caller to act on.
Future<Set<T>?> pickMany<T>(
  BuildContext context, {
  required String title,
  required List<PickItem<T>> items,
  required Set<T> selected,
  required String doneLabel,
  required String clearLabel,
}) {
  return showAppSheet<Set<T>>(
    context,
    title: title,
    builder: (context) {
      var chosen = {...selected};
      return StatefulBuilder(
        builder: (context, setState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: _SearchableList<T>(
                items: items,
                row: (item) => _PickRow(
                  item: item,
                  selected: chosen.contains(item.value),
                  onTap: () => item.pinned
                      ? Navigator.pop(context, {...chosen, item.value})
                      : setState(() {
                          chosen = chosen.contains(item.value)
                              ? ({...chosen}..remove(item.value))
                              : {...chosen, item.value};
                        }),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.l),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, <T>{}),
                    child: Text(clearLabel),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context, chosen),
                      child: Text(doneLabel),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _PickRow<T> extends StatelessWidget {
  const _PickRow({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final PickItem<T> item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ListTile(
      onTap: () {
        Haptics.selection();
        onTap();
      },
      selected: selected,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      leading: item.leading,
      title: Text(item.title, style: context.text.titleSmall),
      subtitle: item.subtitle == null ? null : Text(item.subtitle!),
      trailing:
          item.trailing ??
          AnimatedOpacity(
            opacity: selected ? 1 : 0,
            duration: AppMotion.fast,
            child: Icon(AppIcons.check, color: c.brand, size: 20),
          ),
    );
  }
}

/// A sheet with one text field and a Done button; returns the trimmed text,
/// or null if dismissed. For short inputs (a note, tags) that would
/// otherwise crowd a screen.
Future<String?> editTextSheet(
  BuildContext context, {
  required String title,
  required String initial,
  required String doneLabel,
  String? hint,
  IconData? icon,
  int maxLines = 1,
  bool secret = false,
  int minLength = 0,
}) {
  return showAppSheet<String>(
    context,
    title: title,
    builder: (_) => _TextSheet(
      initial: initial,
      doneLabel: doneLabel,
      hint: hint,
      icon: icon,
      maxLines: secret ? 1 : maxLines,
      secret: secret,
      minLength: minLength,
    ),
  );
}

class _TextSheet extends StatefulWidget {
  const _TextSheet({
    required this.initial,
    required this.doneLabel,
    required this.maxLines,
    required this.secret,
    required this.minLength,
    this.hint,
    this.icon,
  });

  final String initial;
  final String doneLabel;
  final String? hint;
  final IconData? icon;
  final int maxLines;

  /// Passphrases: hidden, never trimmed or auto-corrected.
  final bool secret;

  /// Done stays disabled until the text is at least this long.
  final int minLength;

  @override
  State<_TextSheet> createState() => _TextSheetState();
}

class _TextSheetState extends State<_TextSheet> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _value =>
      widget.secret ? _controller.text : _controller.text.trim();

  bool get _valid => _value.length >= widget.minLength;

  void _done() {
    if (_valid) Navigator.pop(context, _value);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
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
          TextField(
            key: const Key('sheetTextField'),
            controller: _controller,
            autofocus: true,
            minLines: 1,
            maxLines: widget.maxLines,
            obscureText: widget.secret,
            autocorrect: !widget.secret,
            enableSuggestions: !widget.secret,
            textCapitalization: widget.secret
                ? TextCapitalization.none
                : TextCapitalization.sentences,
            textInputAction: widget.maxLines == 1
                ? TextInputAction.done
                : TextInputAction.newline,
            decoration: InputDecoration(
              hintText: widget.hint,
              prefixIcon: widget.icon == null ? null : Icon(widget.icon),
            ),
            onSubmitted: (_) => _done(),
          ),
          const SizedBox(height: AppSpacing.l),
          ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => FilledButton(
              key: const Key('sheetDone'),
              onPressed: _valid ? _done : null,
              child: Text(widget.doneLabel),
            ),
          ),
        ],
      ),
    );
  }
}

/// Asks before something hard to see coming (a delete). True only when the
/// user taps [confirmLabel]; dismissing or Cancel is false.
Future<bool> confirmSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = true,
}) async {
  final cancel = MaterialLocalizations.of(context).cancelButtonLabel;
  final yes = await showAppSheet<bool>(
    context,
    title: title,
    builder: (sheet) => Padding(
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
          Text(message, style: sheet.text.bodyMedium),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            key: const Key('confirmAction'),
            style: destructive
                ? FilledButton.styleFrom(backgroundColor: sheet.colors.danger)
                : null,
            onPressed: () => Navigator.pop(sheet, true),
            child: Text(confirmLabel),
          ),
          const SizedBox(height: AppSpacing.s),
          TextButton(
            key: const Key('cancelAction'),
            onPressed: () => Navigator.pop(sheet, false),
            child: Text(cancel),
          ),
        ],
      ),
    ),
  );
  return yes ?? false;
}

/// A short explanation with one "Got it" button (behind an ⓘ).
Future<void> infoSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String doneLabel,
}) => showAppSheet<void>(
  context,
  title: title,
  builder: (sheet) => Padding(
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
        Text(message, style: sheet.text.bodyMedium),
        const SizedBox(height: AppSpacing.xl),
        FilledButton(
          key: const Key('infoDone'),
          onPressed: () => Navigator.pop(sheet),
          child: Text(doneLabel),
        ),
      ],
    ),
  ),
);
