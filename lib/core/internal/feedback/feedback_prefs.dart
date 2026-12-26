import 'package:hive/hive.dart';
import 'package:pora/core/internal/local_storage/abstract_local_db.dart';

/// Звуки и вибрация интерфейса. По умолчанию включены.
class FeedbackPrefs {
  FeedbackPrefs(this._db);

  final ILocalDB<dynamic> _db;

  static const _soundKey = 'feedback-sound';
  static const _hapticsKey = 'feedback-haptics';

  Future<bool> isSoundEnabled() => _read(_soundKey);
  Future<bool> isHapticsEnabled() => _read(_hapticsKey);

  Future<void> setSoundEnabled(bool value) => _write(_soundKey, value);
  Future<void> setHapticsEnabled(bool value) => _write(_hapticsKey, value);

  Future<bool> _read(String key) async {
    try {
      final v = await _db.get(key: key, boxName: LocalDBNames.settings);
      return v != false;
    } on HiveError {
      return true;
    }
  }

  Future<void> _write(String key, bool value) =>
      _db.set(key: key, value: value, boxName: LocalDBNames.settings);
}
