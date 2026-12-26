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
    await prefs.markSeen(HintTour.home);
    await prefs.markSeen(HintTour.list);
    await pumpScreen(t, const HelpPage());

    await t.tap(find.byKey(HelpPage.replayHintsKey));
    await t.pumpAndSettle();

    expect(await prefs.hasSeen(HintTour.home), isFalse);
    expect(await prefs.hasSeen(HintTour.list), isFalse);
  });

  testWidgets('fits a small screen with large text', (t) async {
    await pumpScreen(t, const HelpPage(), textScale: 1.6);
    expect(t.takeException(), isNull);
  });
}
