import 'package:flutter/material.dart';

import '../theme/context_x.dart';

/// A logo on a white tile with a hairline edge (DECISIONS #199, option B):
/// the same size and corner as [TintedBadge], white in dark mode too, so
/// every logo reads whatever its own background.
class LogoBadge extends StatelessWidget {
  const LogoBadge({
    super.key,
    required this.asset,
    required this.fallback,
    this.size = 40,
  });

  final String asset;

  /// Shown if the image can't be read.
  final Widget fallback;
  final double size;

  @override
  Widget build(BuildContext context) {
    final inner = size * 0.72;
    final px = (inner * MediaQuery.devicePixelRatioOf(context)).round();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.32),
        border: Border.all(color: context.colors.line),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(inner * 0.24),
        child: Image.asset(
          asset,
          width: inner,
          height: inner,
          cacheWidth: px,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
          excludeFromSemantics: true,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => fallback,
        ),
      ),
    );
  }
}
