import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/di/injection.dart';
import '../../transactions/data/receipt_store.dart';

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
    if (AccountLogos.photoOf(iconKey) case final file?) {
      return _PhotoBadge(
        file: file,
        size: size,
        fallback: AccountTypeArt(type, size: size),
      );
    }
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
    return AccountTypeArt(type, size: size);
  }
}

/// A small colour drawing of the account's type (cash, bank, wallet, card,
/// savings) for accounts with no logo of their own, Cash included, so they
/// sit as well beside the bank logos (DECISIONS #208). Sources in
/// tool/brand/account_types/.
class AccountTypeArt extends StatelessWidget {
  const AccountTypeArt(this.type, {super.key, this.size = 40});

  final AccountType type;
  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * 0.32),
    child: Image.asset(
      'assets/account_types/${type.name}.webp',
      width: size,
      height: size,
      cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => TintedBadge(
        icon: AppIcons.accountTypes[type.name]!.filled,
        size: size,
      ),
    ),
  );
}

/// The user's own picture for an account (#203), filling the tile.
class _PhotoBadge extends StatefulWidget {
  const _PhotoBadge({
    required this.file,
    required this.size,
    required this.fallback,
  });

  final String file;
  final double size;
  final Widget fallback;

  /// Resolved paths, so a list of badges doesn't flicker.
  static final _paths = <String, String>{};

  @override
  State<_PhotoBadge> createState() => _PhotoBadgeState();
}

class _PhotoBadgeState extends State<_PhotoBadge> {
  String? _path;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(_PhotoBadge old) {
    super.didUpdateWidget(old);
    if (old.file != widget.file) _resolve();
  }

  void _resolve() {
    _path = _PhotoBadge._paths[widget.file];
    if (_path != null) return;
    final file = widget.file;
    getIt<ReceiptStore>().pathOf(file).then((path) {
      _PhotoBadge._paths[file] = path;
      if (mounted && widget.file == file) setState(() => _path = path);
    });
  }

  @override
  Widget build(BuildContext context) {
    final path = _path;
    if (path == null) return widget.fallback;
    final size = widget.size;
    final px = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.32),
        border: Border.all(color: context.colors.line),
      ),
      child: Image.file(
        File(path),
        width: size,
        height: size,
        cacheWidth: px,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => widget.fallback,
      ),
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
