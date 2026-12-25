import 'package:flutter/material.dart';

import '../../../core/di/injection.dart';
import '../../../core/telemetry/telemetry.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_sheet.dart';
import '../data/rating_prompt.dart';

/// After a new entry is saved: asks for a rating when [RatingPrompt] says
/// it's due. The question is neutral and "Rate it" opens the Play listing:
/// Google doesn't allow asking before its own in-app review card.
Future<void> maybeAskForRating(BuildContext context) async {
  final prompt = getIt<RatingPrompt>();
  if (!await prompt.due()) return;
  // Let the editor close and "Saved" show first.
  await Future<void>.delayed(const Duration(milliseconds: 700));
  if (!context.mounted) return;
  final rate = await showAppSheet<bool>(
    context,
    name: 'rating_prompt',
    builder: (_) => const _RatingSheet(),
  );
  getIt<Telemetry>().event('rating_prompt', {
    'choice': rate == true ? 'rate' : 'later',
  });
  if (rate == true) {
    await prompt.rated();
    await getIt<AppStore>().openListing();
  } else {
    await prompt.later();
  }
}

class _RatingSheet extends StatelessWidget {
  const _RatingSheet();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Padding(
      key: const Key('ratingSheet'),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 5; i++)
                Icon(AppIcons.starFilled, size: 30, color: c.warning),
            ],
          ),
          const SizedBox(height: AppSpacing.m),
          Text(
            l.ratingTitle,
            textAlign: TextAlign.center,
            style: context.text.titleLarge,
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            l.ratingBody,
            textAlign: TextAlign.center,
            style: context.text.bodyMedium!.copyWith(color: c.inkMuted),
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            key: const Key('ratingRate'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.ratingRate),
          ),
          const SizedBox(height: AppSpacing.s),
          TextButton(
            key: const Key('ratingLater'),
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.ratingLater),
          ),
        ],
      ),
    );
  }
}
