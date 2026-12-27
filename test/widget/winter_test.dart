import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/widgets/winter/garland_painter.dart';
import 'package:pora/core/internal/widgets/winter/snow_painter.dart';
import 'package:pora/core/internal/widgets/winter/winter_frame.dart';
import 'package:pora/core/internal/widgets/winter/winter_season.dart';

Finder _painted<T extends CustomPainter>() =>
    find.byWidgetPredicate((w) => w is CustomPaint && w.painter is T);

Future<void> _pump(
  WidgetTester t, {
  bool still = false,
  bool visible = true,
}) async {
  await t.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
          padding: const EdgeInsets.only(top: 20),
          disableAnimations: still,
        ),
        child: Visibility.maintain(
          visible: visible,
          child: const WinterFrame(child: SafeArea(child: Text('content'))),
        ),
      ),
    ),
  );
  await t.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 300)),
  );
  await t.pump();
}

void main() {
  void setMonth(int month) {
    final before = WinterSeason.now;
    WinterSeason.now = () => DateTime(2026, month);
    addTearDown(() => WinterSeason.now = before);
  }

  test('зима — декабрь, январь и февраль', () {
    expect(
      [
        for (var m = 1; m <= 12; m++)
          if (WinterSeason.includes(DateTime(2026, m))) m,
      ],
      [1, 2, 12],
    );
  });

  testWidgets('летом экран без убранства и лишнего отступа', (t) async {
    setMonth(7);
    await _pump(t);
    expect(_painted<GarlandPainter>(), findsNothing);
    expect(_painted<SnowPainter>(), findsNothing);
    expect(t.getTopLeft(find.text('content')).dy, 20);
  });

  testWidgets('зимой есть снег и гирлянда, содержимое ниже неё', (t) async {
    setMonth(12);
    await _pump(t);
    expect(_painted<SnowPainter>(), findsOne);
    expect(
      t.getTopLeft(find.text('content')).dy,
      greaterThanOrEqualTo(t.getBottomLeft(_painted<GarlandPainter>()).dy),
    );
    expect(t.hasRunningAnimations, isTrue);
  });

  testWidgets('без анимаций: гирлянда стоит, снега нет', (t) async {
    setMonth(12);
    await _pump(t, still: true);
    expect(_painted<SnowPainter>(), findsNothing);
    expect(_painted<GarlandPainter>(), findsOne);
    expect(t.hasRunningAnimations, isFalse);
  });

  testWidgets('скрытая вкладка не рисует кадры', (t) async {
    setMonth(12);
    await _pump(t, visible: false);
    expect(t.hasRunningAnimations, isFalse);
  });

  test('число снежинок зависит от площади и не растёт со временем', () {
    final field = SnowField(areaPerFlake: 10000, random: Random(1))
      ..resize(const Size(400, 800));
    expect(field.count, 32);
    for (var i = 0; i < 2000; i++) {
      field.advance(0.05);
    }
    expect(field.count, 32);
    field.resize(const Size(200, 200));
    expect(field.count, 4);
  });
}
