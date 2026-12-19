import 'package:pora/core/features/onboarding/domain/hint_tour.dart';
import 'package:pora/core/internal/local_storage/abstract_local_db.dart';

/// Какие подсказки пользователь уже видел: `hint-tour-seen-<tour>`.
class HintTourPrefs {
  HintTourPrefs(this._db);

  final ILocalDB<dynamic> _db;

  static String _key(HintTour tour) => 'hint-tour-seen-${tour.name}';

  Future<bool> hasSeen(HintTour tour) async =>
      await _db.get(key: _key(tour), boxName: LocalDBNames.settings) == true;

  Future<void> markSeen(HintTour tour) =>
      _db.set(key: _key(tour), value: true, boxName: LocalDBNames.settings);

  Future<void> reset() async {
    for (final tour in HintTour.values) {
      await _db.delete(key: _key(tour), boxName: LocalDBNames.settings);
    }
  }
}
