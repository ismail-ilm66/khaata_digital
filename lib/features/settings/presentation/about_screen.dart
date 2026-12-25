import 'package:flutter/material.dart';

import '../../../core/di/injection.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/headline_card.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/section.dart';
import '../../../core/widgets/surface_card.dart';
import '../../../core/widgets/watch.dart';
import '../../feedback/presentation/email_us.dart';
import '../data/diagnostics.dart';
import '../domain/changelog.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/routes.dart';

/// More → About (spec 3.2 #10): version, changelog, contact us with a
/// prefilled diagnostics email, and the "No ads, ever" promise.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return PageScaffold(
      title: l.about,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          sliver: SliverList.list(
            children: [
              _SevenTaps(
                onUnlocked: () => context.push(Routes.feedbackInbox),
                child: Watch<String>(
                  () => Stream.fromFuture(getIt<Diagnostics>().appVersion()),
                  builder: (context, version) => HeadlineCard(
                    key: const Key('aboutHeadline'),
                    icon: AppIcons.shield,
                    title: 'Kharcha',
                    subtitle: version == null ? null : l.version(version),
                    footer: Text(l.noAds, style: context.text.bodyMedium),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              SurfaceCard(
                children: [
                  SettingTile(
                    key: const Key('contactUs'),
                    icon: AppIcons.note,
                    title: Diagnostics.supportEmail.isEmpty
                        ? l.copyDiagnostics
                        : l.contactUs,
                    subtitle: Diagnostics.supportEmail.isEmpty
                        ? l.copyDiagnosticsHint
                        : l.contactUsHint,
                    onTap: () => emailUs(context, subject: l.supportSubject),
                  ),
                  SettingTile(
                    key: const Key('privacyTile'),
                    icon: AppIcons.lock,
                    title: l.privacyPolicy,
                    subtitle: l.privacyPolicyHint,
                    onTap: () => context.push(Routes.privacy),
                  ),
                ],
              ),
              // Bank logos are borrowed, and go if a bank asks (#199).
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xs,
                  AppSpacing.m,
                  AppSpacing.xs,
                  0,
                ),
                child: Text(
                  l.logosNotice,
                  key: const Key('logosNotice'),
                  style: context.text.bodySmall!.copyWith(
                    color: context.colors.inkMuted,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Section(
                title: l.whatsNew,
                child: SurfaceCard(
                  children: [
                    for (final release in changelog)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${release.version} · ${release.date}',
                            style: context.text.titleSmall,
                          ),
                          const SizedBox(height: AppSpacing.s),
                          for (final note in release.notes)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.xs,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('•  ', style: context.text.bodySmall),
                                  Expanded(
                                    child: Text(
                                      note,
                                      style: context.text.bodySmall,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Seven quick taps on [child] open the team's feedback inbox (DECISIONS
/// #184). Anyone can find it; only the admins in firestore.rules can read.
class _SevenTaps extends StatefulWidget {
  const _SevenTaps({required this.child, required this.onUnlocked});

  final Widget child;
  final VoidCallback onUnlocked;

  @override
  State<_SevenTaps> createState() => _SevenTapsState();
}

class _SevenTapsState extends State<_SevenTaps> {
  int _taps = 0;
  DateTime _last = DateTime(0);

  void _tap() {
    final now = DateTime.now();
    _taps = now.difference(_last) < const Duration(seconds: 1) ? _taps + 1 : 1;
    _last = now;
    if (_taps < 7) return;
    _taps = 0;
    widget.onUnlocked();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: _tap,
    child: widget.child,
  );
}
