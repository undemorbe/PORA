import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/onboarding/data/prefs/hint_tour_prefs.dart';
import 'package:pora/core/features/onboarding/domain/hint_tour.dart';
import 'package:pora/core/features/onboarding/presentation/screen/help_screen.dart';

import '../helpers/fake_local_db.dart';
import '../helpers/pora_harness.dart';

void main() {
  late HintTourPrefs prefs;

  setUp(() {
    prefs = HintTourPrefs(FakeLocalDB());
    GetIt.I.registerSingleton<HintTourPrefs>(prefs);
  });

  tearDown(GetIt.I.reset);

  testWidgets('lists the FAQ and expands an answer', (t) async {
    await pumpScreen(t, const HelpPage());
    expect(t.takeException(), isNull);

    final questions = find.byType(ExpansionTile);
    expect(questions, findsWidgets);

    await t.tap(questions.first);
    await t.pumpAndSettle();
    expect(find.byKey(HelpPage.answerKey(0)), findsOneWidget);
  });

  testWidgets('show hints again resets every tour', (t) async {
    for (final tour in HintTour.values) {
      await prefs.markSeen(tour);
    }
    await pumpScreen(t, const HelpPage());

    await t.tap(find.byKey(HelpPage.replayHintsKey));
    await t.pumpAndSettle();

    for (final tour in HintTour.values) {
      expect(await prefs.hasSeen(tour), isFalse, reason: tour.name);
    }
  });

  testWidgets('explains recipe import, Premium and other catches', (t) async {
    await pumpScreen(t, const HelpPage(), size: const Size(390, 1200));
    await shot(t, 'help');
    for (final question in [
      'Как добавить продукты из рецепта?',
      'Что бесплатно, а что входит в Premium?',
      'Куда пропадают купленные товары?',
      'Работает ли Pora без интернета?',
    ]) {
      expect(find.text(question), findsOneWidget, reason: question);
    }
    await t.tap(find.text('Как добавить продукты из рецепта?'));
    await t.pumpAndSettle();
    expect(find.textContaining('входит в Premium.'), findsOneWidget);
  });

  testWidgets('fits a small screen with large text', (t) async {
    await pumpScreen(t, const HelpPage(), textScale: 1.6);
    expect(t.takeException(), isNull);
  });
}
