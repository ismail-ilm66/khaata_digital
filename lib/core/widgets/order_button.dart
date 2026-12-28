import 'package:flutter/material.dart';

import '../theme/context_x.dart';
import 'app_icons.dart';
import 'app_sheet.dart';
import 'page_scaffold.dart';

/// Sort: "Most used first" or your own order (which brings back the drag
/// handles). Rarely changed, so it lives behind a header button: Accounts
/// and Categories (#211). [byUseHint] says where the order shows.
class OrderButton extends StatelessWidget {
  const OrderButton({
    super.key,
    required this.byUse,
    required this.byUseHint,
    required this.onChanged,
  });

  final bool byUse;
  final String byUseHint;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return HeaderButton(
      icon: AppIcons.sortByUse,
      tooltip: l.sortBy,
      onPressed: () async {
        final v = await pickOne<bool>(
          context,
          title: l.sortBy,
          selected: byUse,
          items: [
            PickItem(value: true, title: l.mostUsedFirst, subtitle: byUseHint),
            PickItem(
              value: false,
              title: l.yourOrder,
              subtitle: l.mostUsedFirstOff,
            ),
          ],
        );
        if (v != null && v != byUse) onChanged(v);
      },
    );
  }
}
