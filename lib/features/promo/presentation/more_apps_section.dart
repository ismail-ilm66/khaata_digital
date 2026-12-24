import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/di/injection.dart';
import '../../../core/telemetry/telemetry.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/section.dart';
import '../../../core/widgets/surface_card.dart';
import '../../../core/widgets/tinted_badge.dart';
import '../domain/promoted_app.dart';

/// "More apps from us" at the end of More (DECISIONS #191, option A): the
/// team's other apps from Firestore, each opening its store page. Nothing
/// at all while the list is empty or not yet loaded.
class MoreAppsSection extends StatefulWidget {
  const MoreAppsSection({super.key});

  @override
  State<MoreAppsSection> createState() => _MoreAppsSectionState();
}

class _MoreAppsSectionState extends State<MoreAppsSection> {
  final _apps = getIt<PromotedApps>().watch();

  @override
  Widget build(BuildContext context) {
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    final language = Localizations.localeOf(context).languageCode;
    return StreamBuilder<List<PromotedApp>>(
      stream: _apps,
      builder: (context, snap) {
        final apps = PromotedApp.shown(snap.data ?? const [], ios: ios);
        if (apps.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xl),
          child: Section(
            key: const Key('moreApps'),
            title: context.l10n.moreApps,
            child: SurfaceCard(
              children: [
                for (final app in apps)
                  SettingTile(
                    key: Key('moreApp-${app.id}'),
                    leading: _AppIcon(app, language),
                    title: app.name(language),
                    subtitle: app.tagline(language).isEmpty
                        ? null
                        : app.tagline(language),
                    external: true,
                    onTap: () {
                      getIt<Telemetry>().event('promo_open', {'app': app.id});
                      getIt<PromotedApps>().open(app.link(ios: ios));
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The app's own icon, rounded like a launcher icon; its first letter
/// until (or unless) the picture loads.
class _AppIcon extends StatelessWidget {
  const _AppIcon(this.app, this.language);

  final PromotedApp app;
  final String language;

  @override
  Widget build(BuildContext context) {
    final letter = TintedBadge(
      monogram: app.name(language).characters.first.toUpperCase(),
      size: 32,
    );
    if (app.icon.isEmpty) return letter;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        app.icon,
        width: 32,
        height: 32,
        fit: BoxFit.cover,
        cacheWidth: 96,
        semanticLabel: '',
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : letter,
        errorBuilder: (_, _, _) => letter,
      ),
    );
  }
}
