import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/feedback/app_feedback.dart';
import 'package:pora/core/internal/feedback/feedback_cue.dart';
import 'package:pora/core/internal/feedback/tap_feedback.dart';
import 'package:pora/core/internal/widgets/press_scale.dart';

import '../helpers/fake_sound_player.dart';

void main() {
  late FakeSoundPlayer player;
  const target = Key('target');

  setUp(() => player = FakeSoundPlayer());

  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      home: TapFeedback(
        feedback: AppFeedback(player: player),
        child: Scaffold(
          body: ListView(
            children: [
              KeyedSubtree(key: target, child: child),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      ),
    ),
  );

  const box = SizedBox(height: 60, width: 200, child: Text('x'));
  final tappable = <String, Widget>{
    'button': ElevatedButton(onPressed: () {}, child: box),
    'switch': Switch(value: true, onChanged: (_) {}),
    'ink well': InkWell(onTap: () {}, child: box),
    'gesture detector': GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: box,
    ),
    'press scale': PressScale(onTap: () {}, child: box),
  };
  for (final MapEntry(key: name, value: widget) in tappable.entries) {
    testWidgets('$name clicks once', (tester) async {
      await pump(tester, Align(child: widget));
      await tester.tap(find.byWidget(widget));
      await tester.pumpAndSettle();
      expect(player.played, [FeedbackCue.tap]);
    });
  }

  final silent = <String, Widget>{
    'disabled button': const ElevatedButton(onPressed: null, child: box),
    'plain text': box,
    'text field': const TextField(),
  };
  for (final MapEntry(key: name, value: widget) in silent.entries) {
    testWidgets('$name is silent', (tester) async {
      await pump(tester, widget);
      await tester.tap(find.byKey(target));
      await tester.pump(const Duration(seconds: 1));
      expect(player.played, isEmpty);
    });
  }

  testWidgets('scrolling from a button is silent', (tester) async {
    await pump(tester, tappable['button']!);
    await tester.drag(find.byKey(target), const Offset(0, -40));
    await tester.pumpAndSettle();
    expect(player.played, isEmpty);
  });

  testWidgets('long press is not a click', (tester) async {
    var held = 0;
    await pump(
      tester,
      InkWell(onTap: () {}, onLongPress: () => held++, child: box),
    );
    // tester.longPress не проставляет время событий, а отклик смотрит на него.
    const hold = Duration(seconds: 1);
    final finger = await tester.startGesture(
      tester.getCenter(find.byKey(target)),
    );
    await tester.pump(hold);
    await finger.up(timeStamp: hold);
    await tester.pumpAndSettle();
    expect(held, 1);
    expect(player.played, isEmpty);
  });

  group('PressBounce', () {
    double scale(WidgetTester tester) =>
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;

    testWidgets('shrinks under the finger and lets the tap through', (
      tester,
    ) async {
      var taps = 0;
      await pump(
        tester,
        PressBounce(
          child: ElevatedButton(onPressed: () => taps++, child: box),
        ),
      );
      final finger = await tester.startGesture(
        tester.getCenter(find.byKey(target)),
      );
      await tester.pump();
      expect(scale(tester), lessThan(1));
      await finger.up();
      await tester.pumpAndSettle();
      expect(scale(tester), 1);
      expect(taps, 1);
    });

    testWidgets('releases when scrolling starts', (tester) async {
      await pump(tester, const PressBounce(child: box));
      final finger = await tester.startGesture(
        tester.getCenter(find.text('x')),
      );
      await finger.moveBy(const Offset(0, -40));
      await tester.pump();
      expect(scale(tester), 1);
      await finger.up();
    });

    testWidgets('stays still when animations are off or it is disabled', (
      tester,
    ) async {
      for (final (off, enabled) in [(true, true), (false, false)]) {
        await pump(
          tester,
          MediaQuery(
            data: MediaQueryData(disableAnimations: off),
            child: PressBounce(enabled: enabled, child: box),
          ),
        );
        final finger = await tester.startGesture(
          tester.getCenter(find.text('x')),
        );
        await tester.pump();
        expect(scale(tester), 1);
        await finger.up();
        await tester.pumpAndSettle();
      }
    });
  });
}
