import 'package:pora/core/internal/local_storage/abstract_local_db.dart';

/// Последний открытый список: его открывают быстрые действия с иконки.
class LastListPrefs {
  LastListPrefs(this._db);

  final ILocalDB<dynamic> _db;

  static const _key = 'last-list-id';

  Future<String?> get() async =>
      await _db.get(key: _key, boxName: LocalDBNames.settings) as String?;

  Future<void> set(String listId) =>
      _db.set(key: _key, value: listId, boxName: LocalDBNames.settings);

  Future<void> clear() => _db.delete(key: _key, boxName: LocalDBNames.settings);
}
