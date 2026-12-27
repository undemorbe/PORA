import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/social_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/repository/social_auth_repository.dart';
import 'package:pora/core/internal/local_storage/abstract_local_db.dart';

/// Начатый вход под ключом `pending-social-auth`. Секрет хранится в
/// FlutterSecureStorage (если передан), чтобы не попадать в открытый Hive.
class PendingSocialAuthPrefs implements PendingSocialAuthRepository {
  const PendingSocialAuthPrefs(this._db, {this.secureStorage});

  final ILocalDB<dynamic> _db;
  final FlutterSecureStorage? secureStorage;

  static const _key = 'pending-social-auth';
  static const _secretKey = 'pending-social-auth-secret';

  @override
  Future<PendingSocialAuth?> read() async {
    final raw = await _db.get(key: _key, boxName: LocalDBNames.settings);
    if (raw is! Map) return null;
    final provider = SocialProvider.fromWire('${raw['provider']}');
    final purpose = SocialPurpose.fromWire('${raw['purpose']}');
    final expiresAt = DateTime.tryParse('${raw['expires-at']}');
    final url = raw['url'];
    final secret = secureStorage != null
        ? await secureStorage!.read(key: _secretKey)
        : raw['secret'];
    if (provider == null ||
        purpose == null ||
        expiresAt == null ||
        secret is! String ||
        secret.isEmpty ||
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
  Future<void> save(PendingSocialAuth pending) async {
    final payload = <String, dynamic>{
      'provider': pending.provider.name,
      'purpose': pending.purpose.wire,
      'url': pending.url,
      'expires-at': pending.expiresAt.toIso8601String(),
    };
    if (secureStorage != null) {
      await secureStorage!.write(key: _secretKey, value: pending.secret);
    } else {
      payload['secret'] = pending.secret;
    }
    await _db.set(
      key: _key,
      value: payload,
      boxName: LocalDBNames.settings,
    );
  }

  @override
  Future<void> clear() async {
    await secureStorage?.delete(key: _secretKey);
    await _db.delete(key: _key, boxName: LocalDBNames.settings);
  }
}
