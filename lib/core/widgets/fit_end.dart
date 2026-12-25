import 'dart:math' as math;

import 'package:flutter/material.dart';

/// One line (a big amount) that shrinks rather than gets cut off when it's
/// wider than its space: narrow phones, large text, big balances.
class ShrinkToFit extends StatelessWidget {
  const ShrinkToFit({
    super.key,
    required this.child,
    this.alignment = AlignmentDirectional.center,
  });

  final Widget child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, alignment: alignment, child: child);
}

/// What closes a row, usually an amount: never wider than [fraction] of
/// the screen, shrinking to fit instead of pushing the row past the edge,
/// where it would be cut off (it showed in landscape, not portrait).
class FitEnd extends StatelessWidget {
  const FitEnd({super.key, required this.child, this.fraction = 0.45});

  final Widget child;
  final double fraction;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: MediaQuery.sizeOf(context).width * fraction,
    ),
    child: ShrinkToFit(alignment: AlignmentDirectional.centerEnd, child: child),
  );
}

/// Text that wraps between words as usual, but shrinks when a single word
/// is wider than the space, instead of breaking it ("Recurrin / g").
class WordSafeText extends StatelessWidget {
  const WordSafeText(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scaler = MediaQuery.textScalerOf(context);
      final direction = Directionality.of(context);
      var widest = 0.0;
      for (final word in text.split(RegExp(r'\s+'))) {
        final painter = TextPainter(
          text: TextSpan(text: word, style: style),
          textDirection: direction,
          textScaler: scaler,
          maxLines: 1,
        )..layout();
        widest = math.max(widest, painter.width);
        painter.dispose();
      }
      final shrink = box.maxWidth.isFinite && widest > box.maxWidth
          ? box.maxWidth / widest * 0.98
          : 1.0;
      return Text(
        text,
        style: shrink < 1
            ? style.copyWith(fontSize: (style.fontSize ?? 14) * shrink)
            : style,
      );
    },
  );
}
