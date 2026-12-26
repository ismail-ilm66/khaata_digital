import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/core/widgets/pressable.dart';

/// Crashlytics, 1.1.0+20: a finger lifting after the press removed the
/// widget (a tap that closed its screen) called setState on a dead state.
void main() {
  testWidgets('a finger lifting after the widget is gone is ignored', (
    t,
  ) async {
    final show = ValueNotifier(true);
    await t.pumpWidget(
      MaterialApp(
        home: ValueListenableBuilder<bool>(
          valueListenable: show,
          builder: (_, on, _) => on
              ? const Center(
                  child: Pressable(child: SizedBox.square(dimension: 80)),
                )
              : const SizedBox(),
        ),
      ),
    );
    final gesture = await t.startGesture(t.getCenter(find.byType(Pressable)));
    await t.pump();
    show.value = false;
    await t.pump();
    await gesture.up();
    await t.pump();
    expect(t.takeException(), isNull);
  });
}
