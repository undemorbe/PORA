import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/widgets/soft_motion.dart';
import 'package:pora/core/internal/widgets/soft_scroll.dart';

void main() {
  test('the spring overshoots once and stops exactly at the target', () {
    const spring = PoraMotionSpec.spring;
    expect(spring.transform(0), 0);
    expect(spring.transform(1), 1);
    final path = [for (var i = 0; i <= 100; i++) spring.transform(i / 100)];
    final peak = path.reduce((a, b) => a > b ? a : b);
    expect(peak, inInclusiveRange(1.02, 1.2));
    expect((path[90] - 1).abs(), lessThan(0.01));
  });

  testWidgets('reduced motion: size changes at once', (t) async {
    Widget app(double height) => MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: Center(
        child: SoftSize(child: SizedBox(height: height)),
      ),
    );
    await t.pumpWidget(app(10));
    await t.pumpWidget(app(90));
    expect(t.getSize(find.byType(SoftSize)).height, 90);
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('lists bounce at the edge on ${platform.name}', (t) async {
      await t.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: platform),
          scrollBehavior: const SoftScrollBehavior(),
          home: ListView(children: const [SizedBox(height: 3000)]),
        ),
      );
      final position = t
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      await t.drag(find.byType(ListView), const Offset(0, 200));
      expect(position.pixels, lessThan(0));
      await t.pumpAndSettle();
      expect(position.pixels, 0);
    });
  }
}
