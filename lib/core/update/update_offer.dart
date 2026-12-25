import 'package:flutter/material.dart';

import '../../features/settings/domain/setting_key.dart';
import '../../features/settings/domain/settings_repository.dart';
import '../di/injection.dart';
import '../telemetry/telemetry.dart';
import '../theme/app_tokens.dart';
import '../theme/context_x.dart';
import '../widgets/app_icons.dart';
import '../widgets/app_sheet.dart';
import '../widgets/tinted_badge.dart';
import 'app_update.dart';

/// How long "Not now" keeps the offer away.
const Duration updateSnooze = Duration(days: 3);

/// Home, once loaded and past the first-run tour: when Google Play has a
/// newer version, offers it in a sheet (DECISIONS #162). "Update"
/// downloads it while the app stays in use, then "Restart" installs it.
/// At most every [updateSnooze]; the forced update (#154) is separate.
Future<void> maybeOfferUpdate(BuildContext context, {DateTime? now}) async {
  final settings = getIt<SettingsRepository>();
  if (await settings.read(SettingKey.tourDone) != 'true') return;
  final at = (now ?? DateTime.now()).toUtc().millisecondsSinceEpoch;
  final next = int.tryParse(await settings.read(SettingKey.updateNextAsk)) ?? 0;
  if (at < next) return;
  final update = getIt<AppUpdate>();
  if (!await update.available() || !context.mounted) return;

  final messenger = ScaffoldMessenger.of(context);
  final l = context.l10n;
  final yes = await showAppSheet<bool>(
    context,
    name: 'update_offer',
    builder: (_) => const _UpdateSheet(),
  );
  getIt<Telemetry>().event('update_prompt', {
    'choice': yes == true ? 'update' : 'later',
  });
  // Whatever the answer, not again for a while (a declined download comes
  // back on its own after the snooze).
  await settings.write(
    SettingKey.updateNextAsk,
    '${at + updateSnooze.inMilliseconds}',
  );
  if (yes != true) return;
  if (!await update.download()) return;
  messenger.showSnackBar(
    SnackBar(
      key: const Key('updateReady'),
      content: Text(l.updateDownloaded),
      duration: const Duration(days: 1),
      action: SnackBarAction(label: l.restart, onPressed: update.install),
    ),
  );
}

class _UpdateSheet extends StatelessWidget {
  const _UpdateSheet();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      key: const Key('updateOffer'),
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
          const Center(child: TintedBadge(icon: AppIcons.download, size: 56)),
          const SizedBox(height: AppSpacing.m),
          Text(
            l.updateAvailableTitle,
            textAlign: TextAlign.center,
            style: context.text.titleLarge,
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            l.updateAvailableBody,
            textAlign: TextAlign.center,
            style: context.text.bodyMedium!.copyWith(
              color: context.colors.inkMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            key: const Key('updateOfferYes'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.updateNow),
          ),
          const SizedBox(height: AppSpacing.s),
          TextButton(
            key: const Key('updateOfferLater'),
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.ratingLater),
          ),
        ],
      ),
    );
  }
}
