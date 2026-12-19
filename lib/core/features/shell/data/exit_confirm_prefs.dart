import 'package:hive/hive.dart';
import 'package:pora/core/internal/local_storage/abstract_local_db.dart';

/// Спрашивать ли «Выйти из приложения?» по системной кнопке «Назад».
/// По умолчанию включено; пользователь выключает в настройках.
class ExitConfirmPrefs {
  ExitConfirmPrefs(this._db);

  final ILocalDB<dynamic> _db;

  static const _key = 'confirm-exit';

  Future<bool> isEnabled() async {
    try {
      final v = await _db.get(key: _key, boxName: LocalDBNames.settings);
      return v != false;
    } on HiveError {
      return true;
    }
  }

  Future<void> setEnabled(bool value) =>
      _db.set(key: _key, value: value, boxName: LocalDBNames.settings);
}
