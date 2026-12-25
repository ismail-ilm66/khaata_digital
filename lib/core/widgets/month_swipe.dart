import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../feedback/haptics.dart';
import '../theme/app_tokens.dart';
import '../theme/context_x.dart';
import 'fit_end.dart';
import '../telemetry/telemetry.dart';
import '../di/injection.dart';

/// Someone moved to another month on [where] ("home", "account",
/// "transactions"), by [how] ("swipe", "arrow", "pick", "back_to_now"):
/// whether month stepping is found, and which way (DECISIONS #196).
void reportMonthChange(String where, String how) =>
    getIt<Telemetry>().event('month_changed', {'where': where, 'how': how});

/// A card that steps through months (DECISIONS #186, #193): a sideways
/// swipe goes back or forward, dots under it say how far back, and "Back
/// to this month" returns. Nothing is added while there's no history.
class MonthSwipe extends StatelessWidget {
  const MonthSwipe({
    super.key,
    required this.available,
    required this.back,
    required this.onStep,
    required this.onBackToNow,
    required this.where,
    required this.child,
  });

  /// Which screen, for Analytics ("home", "account").
  final String where;

  /// Months before this one that can be shown, and how many back this is.
  final int available;
  final int back;

  /// −1 for the month before, +1 for the one after.
  final ValueChanged<int> onStep;
  final VoidCallback onBackToNow;
  final Widget child;

  static const int _maxDots = 5;

  @override
  Widget build(BuildContext context) {
    if (available == 0) return child;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final dots = math.min(available + 1, _maxDots);
    final on = dots - 1 - math.min(back, dots - 1);
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          key: const Key('monthSwipe'),
          onHorizontalDragEnd: (d) {
            final v = d.primaryVelocity ?? 0;
            if (v.abs() < 200) return;
            final step = (v > 0) != rtl ? -1 : 1;
            // Older months lie towards the start edge.
            if (back - step < 0 || back - step > available) return;
            Haptics.selection();
            reportMonthChange(where, 'swipe');
            onStep(step);
          },
          // No cross-fade: Home's card holds the tour's target; the amounts
          // roll to the new month instead.
          child: child,
        ),
        // Dots in the middle, the button in what's left at the end,
        // shrunk rather than run over the dots at large text.
        SizedBox(
          height: 32,
          child: Row(
            children: [
              const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < dots; i++)
                    AnimatedContainer(
                      duration: AppMotion.fast,
                      margin: const EdgeInsets.symmetric(horizontal: 2.5),
                      width: i == on ? 16 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == on ? c.brand : c.line,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                ],
              ),
              Expanded(
                child: back > 0
                    ? ShrinkToFit(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          key: const Key('backToThisMonth'),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                          ),
                          onPressed: () {
                            reportMonthChange(where, 'back_to_now');
                            onBackToNow();
                          },
                          child: Text(context.l10n.backToThisMonth),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
