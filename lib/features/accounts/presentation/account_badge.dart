import 'package:flutter/material.dart';

import '../../../core/theme/context_x.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/logo_badge.dart';
import '../../../core/widgets/tinted_badge.dart';
import '../domain/account.dart';
import '../domain/account_logos.dart';
import '../domain/account_presets.dart';
import '../domain/account_type.dart';

/// A preset's logo (#199), else its monogram in its brand-adjacent colour,
/// or the account type's icon for custom accounts.
class AccountBadge extends StatelessWidget {
  const AccountBadge({
    super.key,
    required this.type,
    this.iconKey,
    this.color,
    this.size = 40,
  });

  AccountBadge.of(Account a, {Key? key, double size = 40})
    : this(
        key: key,
        type: a.type,
        // A custom account named after a bank gets its logo too (#199).
        iconKey: a.iconKey ?? AccountPresets.match(a.name)?.key,
        color: a.color,
        size: size,
      );

  final AccountType type;
  final String? iconKey;
  final int? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final preset = AccountPresets.byKey(iconKey);
    final tint = color != null ? Color(color!) : context.colors.brand;
    if (preset != null && preset.key != AccountPresets.cash.key) {
      final monogram = TintedBadge(
        monogram: preset.monogram,
        color: tint,
        size: size,
      );
      // A logo when there is one and it isn't taken down (#199).
      return ValueListenableBuilder<Set<String>>(
        valueListenable: AccountLogos.hidden,
        builder: (context, _, _) {
          final logo = AccountLogos.assetFor(preset.key);
          return logo == null
              ? monogram
              : LogoBadge(asset: logo, size: size, fallback: monogram);
        },
      );
    }
    return TintedBadge(
      icon: AppIcons.accountTypes[type.name]!.filled,
      color: tint,
      size: size,
    );
  }
}

extension AccountTypeLabel on BuildContext {
  String accountTypeName(AccountType t) => switch (t) {
    AccountType.cash => l10n.accountTypeCash,
    AccountType.bank => l10n.accountTypeBank,
    AccountType.wallet => l10n.accountTypeWallet,
    AccountType.card => l10n.accountTypeCard,
    AccountType.savings => l10n.accountTypeSavings,
  };
}
