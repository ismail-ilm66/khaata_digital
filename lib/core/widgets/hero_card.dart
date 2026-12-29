import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/context_x.dart';

/// The one bold surface on a page: a brand-green gradient card for the
/// headline figure (net worth on Home). In dark mode it is a plain card.
///
/// Everything inside is re-themed for the green: ink and muted text turn
/// white, income turns a pale mint, and inputs/lines become translucent
/// white — so ordinary widgets ([AmountText], [StatTile], icon buttons)
/// work on it unchanged.
///
/// [deep] is the darker green with a soft inner edge (Settings → Home
/// card, #226); a choice the user made, so dark mode draws it too.
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.xl),
    this.deep = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool deep;

  static const _deep = [
    Color(0xFF1C6B48),
    Color(0xFF0F4A31),
    Color(0xFF0B3424),
  ];

  /// On near-black: darker and evener, so the green sits in the page
  /// instead of glowing out of it.
  static const _deepOnDark = [
    Color(0xFF14513A),
    Color(0xFF0D3826),
    Color(0xFF0A2B1D),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(AppRadii.l);
    // Dark: a flat card in the ordinary theme. A green block on near-black
    // shouts; the headline figure carries the emphasis on its own. Same
    // tree either way, so switching theme keeps the card's state.
    final flat = !deep && theme.brightness == Brightness.dark;

    const white = Colors.white;
    final muted = white.withValues(alpha: 0.72);
    final on = c.copyWith(
      ink: white,
      inkMuted: muted,
      income: const Color(0xFFB4F2CF),
      // Clear on the green without washing out (Home's budget ring near
      // or over the limit, #206).
      warning: const Color(0xFFFFD166),
      danger: const Color(0xFFFF8A7A),
      brand: white,
      line: white.withValues(alpha: 0.18),
      surfaceMuted: white.withValues(alpha: 0.12),
      surface: white.withValues(alpha: 0.12),
    );

    final Widget content = Theme(
      data: flat
          ? theme
          : theme.copyWith(
              extensions: [on],
              textTheme: AppTypography.textTheme(white, muted),
              iconTheme: theme.iconTheme.copyWith(color: white),
              highlightColor: white.withValues(alpha: 0.08),
              colorScheme: theme.colorScheme.copyWith(
                onSurface: white,
                onSurfaceVariant: muted,
              ),
            ),
      child: Padding(padding: padding, child: child),
    );

    if (deep) {
      final dark = theme.brightness == Brightness.dark;
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: RadialGradient(
            center: const AlignmentDirectional(0.7, -0.8),
            radius: 1.4,
            colors: dark ? _deepOnDark : _deep,
            stops: const [0, 0.45, 1],
          ),
          // A shadow shows nothing on near-black (and drew a slab).
          boxShadow: dark
              ? null
              : const [
                  BoxShadow(
                    color: Color(0x400B2A1C),
                    blurRadius: 30,
                    offset: Offset(0, 14),
                  ),
                ],
        ),
        // Light: a soft inner edge, inset from the card's own. Dark keeps
        // the green plain; any edge reads as a grey line on near-black.
        child: dark
            ? content
            : Stack(
                children: [
                  content,
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.s),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              AppRadii.l - AppSpacing.s,
                            ),
                            border: Border.all(
                              color: white.withValues(alpha: 0.13),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      );
    }

    return DecoratedBox(
      decoration: flat
          ? BoxDecoration(color: c.surface, borderRadius: radius)
          : BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [c.heroStart, c.heroEnd],
              ),
              boxShadow: [
                BoxShadow(
                  color: c.heroEnd.withValues(alpha: 0.28),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
      child: ClipRRect(
        borderRadius: radius,
        child: DecoratedBox(
          // A soft light falling from the top corner, and a hairline edge,
          // so the green has depth rather than reading as a flat block.
          decoration: flat
              ? BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: c.line),
                )
              : BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: white.withValues(alpha: 0.10)),
                  gradient: RadialGradient(
                    center: const Alignment(0.9, -1.2),
                    radius: 1.3,
                    colors: [
                      white.withValues(alpha: 0.16),
                      white.withValues(alpha: 0),
                    ],
                  ),
                ),
          child: content,
        ),
      ),
    );
  }
}
