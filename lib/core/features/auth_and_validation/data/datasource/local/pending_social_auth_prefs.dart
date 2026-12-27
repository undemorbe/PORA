import 'package:pora/core/features/auth_and_validation/domain/entity/social_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/repository/social_auth_repository.dart';
import 'package:pora/core/internal/local_storage/abstract_local_db.dart';

/// Начатый вход под ключом `pending-social-auth`. Секрет живёт 10 минут,
/// одноразовый и без кода из бота или браузера бесполезен.
class PendingSocialAuthPrefs implements PendingSocialAuthRepository {
  const PendingSocialAuthPrefs(this._db);

  final ILocalDB<dynamic> _db;

  static const _key = 'pending-social-auth';

  @override
  Future<PendingSocialAuth?> read() async {
    final raw = await _db.get(key: _key, boxName: LocalDBNames.settings);
    if (raw is! Map) return null;
    final provider = SocialProvider.fromWire('${raw['provider']}');
    final purpose = SocialPurpose.fromWire('${raw['purpose']}');
    final expiresAt = DateTime.tryParse('${raw['expires-at']}');
    final secret = raw['secret'];
    final url = raw['url'];
    if (provider == null ||
        purpose == null ||
        expiresAt == null ||
        secret is! String ||
        url is! String) {
      return null;
    }
    return PendingSocialAuth(
      provider: provider,
      purpose: purpose,
      secret: secret,
      url: url,
      expiresAt: expiresAt,
    );
  }

  @override
  Future<void> save(PendingSocialAuth pending) => _db.set(
    key: _key,
    value: {
      'provider': pending.provider.name,
      'purpose': pending.purpose.wire,
      'secret': pending.secret,
      'url': pending.url,
      'expires-at': pending.expiresAt.toIso8601String(),
    },
    boxName: LocalDBNames.settings,
  );

  @override
  Future<void> clear() => _db.delete(key: _key, boxName: LocalDBNames.settings);
}
