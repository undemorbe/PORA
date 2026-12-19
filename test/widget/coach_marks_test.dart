import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/onboarding/data/prefs/hint_tour_prefs.dart';
import 'package:pora/core/features/onboarding/domain/hint_tour.dart';
import 'package:pora/core/features/onboarding/presentation/hint_tour_runner.dart';
import 'package:pora/core/features/onboarding/presentation/widgets/coach_marks.dart';

import '../helpers/fake_local_db.dart';
import '../helpers/pora_harness.dart';

void main() {
  late GlobalKey first;
  late GlobalKey second;
  late GlobalKey detached;
  late BuildContext screenContext;

  setUp(() {
    first = GlobalKey();
    second = GlobalKey();
    detached = GlobalKey();
  });

  Future<void> pumpTargets(WidgetTester t) => pumpScreen(
    t,
    Scaffold(
      body: Builder(
        builder: (context) {
          screenContext = context;
          return Column(
            children: [
              SizedBox(key: first, width: 100, height: 60),
              const SizedBox(height: 200),
              SizedBox(key: second, width: 100, height: 60),
            ],
          );
        },
      ),
    ),
  );

  List<CoachMarkStep> steps() => [
    CoachMarkStep(target: first, title: 'First title', body: 'First body'),
    CoachMarkStep(target: detached, title: 'Ghost', body: 'Not on screen'),
    CoachMarkStep(target: second, title: 'Second title', body: 'Second body'),
  ];

  testWidgets('walks through visible steps and skips detached ones', (t) async {
    await pumpTargets(t);
    bool? shown;
    showCoachMarks(screenContext, steps()).then((v) => shown = v);
    await t.pumpAndSettle();

    expect(find.text('First title'), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);

    await t.tap(find.byKey(CoachMarks.nextKey));
    await t.pumpAndSettle();
    expect(find.text('Ghost'), findsNothing);
    expect(find.text('Second title'), findsOneWidget);
    expect(find.text('2 / 2'), findsOneWidget);

    await t.tap(find.byKey(CoachMarks.nextKey));
    await t.pumpAndSettle();
    expect(find.text('Second title'), findsNothing);
    expect(shown, isTrue);
  });

  testWidgets('skip closes the hints at once', (t) async {
    await pumpTargets(t);
    bool? shown;
    showCoachMarks(screenContext, steps()).then((v) => shown = v);
    await t.pumpAndSettle();

    await t.tap(find.byKey(CoachMarks.skipKey));
    await t.pumpAndSettle();
    expect(find.text('First title'), findsNothing);
    expect(find.text('Second title'), findsNothing);
    expect(shown, isTrue);
  });

  testWidgets('nothing is shown when no target is on screen', (t) async {
    await pumpTargets(t);
    bool? shown;
    showCoachMarks(screenContext, [
      CoachMarkStep(target: detached, title: 'Ghost', body: 'Not on screen'),
    ]).then((v) => shown = v);
    await t.pumpAndSettle();

    expect(find.text('Ghost'), findsNothing);
    expect(shown, isFalse);
  });

  testWidgets('a tour runs once, then stays hidden until reset', (t) async {
    final prefs = HintTourPrefs(FakeLocalDB());
    await pumpTargets(t);

    runHintTour(screenContext, HintTour.home, steps(), prefs: prefs);
    await t.pumpAndSettle();
    expect(find.text('First title'), findsOneWidget);
    await t.tap(find.byKey(CoachMarks.skipKey));
    await t.pumpAndSettle();
    expect(await prefs.hasSeen(HintTour.home), isTrue);

    runHintTour(screenContext, HintTour.home, steps(), prefs: prefs);
    await t.pumpAndSettle();
    expect(find.text('First title'), findsNothing);

    await prefs.reset();
    runHintTour(screenContext, HintTour.home, steps(), prefs: prefs);
    await t.pumpAndSettle();
    expect(find.text('First title'), findsOneWidget);
  });

  testWidgets('a tour with nothing on screen is not marked seen', (t) async {
    final prefs = HintTourPrefs(FakeLocalDB());
    await pumpTargets(t);

    runHintTour(screenContext, HintTour.list, [
      CoachMarkStep(target: detached, title: 'Ghost', body: 'Not on screen'),
    ], prefs: prefs);
    await t.pumpAndSettle();
    expect(await prefs.hasSeen(HintTour.list), isFalse);
  });
}
