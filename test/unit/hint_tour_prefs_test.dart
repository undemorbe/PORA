import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/onboarding/data/prefs/hint_tour_prefs.dart';
import 'package:pora/core/features/onboarding/domain/hint_tour.dart';

import '../helpers/fake_local_db.dart';

void main() {
  late HintTourPrefs prefs;

  setUp(() => prefs = HintTourPrefs(FakeLocalDB()));

  test('a tour is unseen on first launch', () async {
    expect(await prefs.hasSeen(HintTour.home), isFalse);
    expect(await prefs.hasSeen(HintTour.list), isFalse);
  });

  test('marking one tour seen leaves the other unseen', () async {
    await prefs.markSeen(HintTour.home);
    expect(await prefs.hasSeen(HintTour.home), isTrue);
    expect(await prefs.hasSeen(HintTour.list), isFalse);
  });

  test('reset makes every tour show again', () async {
    await prefs.markSeen(HintTour.home);
    await prefs.markSeen(HintTour.list);
    await prefs.reset();
    expect(await prefs.hasSeen(HintTour.home), isFalse);
    expect(await prefs.hasSeen(HintTour.list), isFalse);
  });
}
