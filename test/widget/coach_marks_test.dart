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

  testWidgets('tours of one screen run together, without the seen ones', (
    t,
  ) async {
    final prefs = HintTourPrefs(FakeLocalDB());
    await pumpTargets(t);
    Map<HintTour, List<CoachMarkStep>> tours() => {
      HintTour.list: [
        CoachMarkStep(target: first, title: 'Old', body: 'Old body'),
      ],
      HintTour.recipe: [
        CoachMarkStep(target: second, title: 'New', body: 'New body'),
      ],
      HintTour.shop: [
        CoachMarkStep(target: detached, title: 'Ghost', body: 'Not on screen'),
      ],
    };

    runHintTours(screenContext, tours(), prefs: prefs);
    await t.pumpAndSettle();
    expect(find.text('1 / 2'), findsOneWidget);
    await t.tap(find.byKey(CoachMarks.skipKey));
    await t.pumpAndSettle();
    expect(await prefs.hasSeen(HintTour.list), isTrue);
    expect(await prefs.hasSeen(HintTour.recipe), isTrue);
    expect(await prefs.hasSeen(HintTour.shop), isFalse);

    await prefs.reset();
    await prefs.markSeen(HintTour.list);
    runHintTours(screenContext, tours(), prefs: prefs);
    await t.pumpAndSettle();
    expect(find.text('New'), findsOneWidget);
    expect(find.text('1 / 1'), findsOneWidget);
    await t.tap(find.byKey(CoachMarks.nextKey));
    await t.pumpAndSettle();
  });

  testWidgets('a dialog over the page keeps the hints away', (t) async {
    final prefs = HintTourPrefs(FakeLocalDB());
    await pumpTargets(t);
    showDialog<void>(
      context: screenContext,
      builder: (_) => const Text('dialog'),
    );
    await t.pumpAndSettle();
    runHintTour(screenContext, HintTour.home, steps(), prefs: prefs);
    await t.pumpAndSettle();
    expect(find.text('First title'), findsNothing);
    expect(await prefs.hasSeen(HintTour.home), isFalse);
  });

  testWidgets('the frame follows a target that moves', (t) async {
    final target = GlobalKey();
    final gap = ValueNotifier(0.0);
    addTearDown(gap.dispose);
    await pumpScreen(
      t,
      Scaffold(
        body: ValueListenableBuilder(
          valueListenable: gap,
          builder: (context, value, _) {
            screenContext = context;
            return Column(
              children: [
                SizedBox(height: value),
                SizedBox(key: target, width: 100, height: 60),
              ],
            );
          },
        ),
      ),
    );
    showCoachMarks(screenContext, [
      CoachMarkStep(target: target, title: 'Tile', body: 'Tile body'),
    ]);
    await t.pumpAndSettle();
    gap.value = 120;
    await t.pumpAndSettle();
    expect(
      find
          .descendant(
            of: find.byType(CoachMarks),
            matching: find.byType(CustomPaint),
          )
          .first,
      paints..rrect(
        rrect: RRect.fromRectAndRadius(
          t.getRect(find.byKey(target)).inflate(6),
          const Radius.circular(16),
        ),
      ),
    );
    await t.tap(find.byKey(CoachMarks.nextKey));
    await t.pumpAndSettle();
  });

  group('while the page is still sliding in', () {
    /// Открывает экран с целью и запускает тур посреди перехода.
    Future<void> openPage(WidgetTester t, HintTourPrefs prefs) async {
      await pumpTargets(t);
      Navigator.of(screenContext).push(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            body: Builder(
              builder: (context) {
                screenContext = context;
                return Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(key: detached, width: 100, height: 60),
                );
              },
            ),
          ),
        ),
      );
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      runHintTour(screenContext, HintTour.list, [
        CoachMarkStep(target: detached, title: 'Tile', body: 'Tile body'),
      ], prefs: prefs);
      await t.pump();
    }

    testWidgets('the frame lands on the settled target', (t) async {
      await openPage(t, HintTourPrefs(FakeLocalDB()));
      await t.pumpAndSettle();

      expect(find.text('Tile'), findsOneWidget);
      expect(
        find
            .descendant(
              of: find.byType(CoachMarks),
              matching: find.byType(CustomPaint),
            )
            .first,
        paints..rrect(
          rrect: RRect.fromRectAndRadius(
            t.getRect(find.byKey(detached)).inflate(6),
            const Radius.circular(16),
          ),
        ),
      );

      await t.tap(find.byKey(CoachMarks.nextKey));
      await t.pumpAndSettle();
    }, variant: TargetPlatformVariant.mobile());

    testWidgets('leaving before it settles shows nothing', (t) async {
      final prefs = HintTourPrefs(FakeLocalDB());
      await openPage(t, prefs);
      Navigator.of(screenContext).pop();
      await t.pumpAndSettle();

      expect(find.text('Tile'), findsNothing);
      expect(await prefs.hasSeen(HintTour.list), isFalse);
    });

    testWidgets('a page removed at once does not block the tour', (t) async {
      final prefs = HintTourPrefs(FakeLocalDB());
      await openPage(t, prefs);
      final navigator = Navigator.of(screenContext);
      navigator.removeRoute(ModalRoute.of(screenContext)!);
      await t.pumpAndSettle();

      await openPage(t, prefs);
      await t.pumpAndSettle();
      expect(find.text('Tile'), findsOneWidget);
      await t.tap(find.byKey(CoachMarks.nextKey));
      await t.pumpAndSettle();
    });
  });
}
