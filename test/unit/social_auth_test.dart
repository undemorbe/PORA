import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/auth_and_validation/data/datasource/local/pending_social_auth_prefs.dart';
import 'package:pora/core/features/auth_and_validation/data/datasource/remote/social_auth_remote.dart';
import 'package:pora/core/features/auth_and_validation/data/service/social_auth_service.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/social_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/service/social_returns.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/social_auth.dart';
import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/network/api_client/api_client.dart';

import '../helpers/fake_local_db.dart';
import '../helpers/fake_social_auth.dart';

class _Server implements HttpClientAdapter {
  int status = 200;
  Object? body;
  late RequestOptions request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('service', () {
    late _Server server;
    late SocialAuthService service;

    setUp(() {
      server = _Server();
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost'))
        ..httpClientAdapter = server;
      service = SocialAuthService(remote: SocialAuthRemote(ApiClient(dio)));
    });

    test('unknown providers of a newer server are skipped', () async {
      server.body = {
        'providers': ['telegram', 'vk', 'apple'],
      };
      final result = await service.providers();
      expect(server.request.uri.path, '/authorize/social/providers');
      expect(result.right, [SocialProvider.telegram, SocialProvider.apple]);
    });

    test('start names the provider, the purpose and the app', () async {
      server.body = {'secret': 's', 'url': 'https://x.y', 'expires-in': 600};
      final result = await service.start(
        provider: SocialProvider.google,
        purpose: SocialPurpose.signIn,
      );
      expect(server.request.uri.path, '/authorize/social/start');
      expect(server.request.data, {
        'provider': 'google',
        'purpose': 'sign-in',
        'client': 'app',
      });
      expect(result.right.expiresIn, 600);
    });

    test('recovery sends the new password', () async {
      server.body = {
        'access-token': 'a',
        'refresh-token': 'r',
        'status': 'user',
      };
      final result = await service.recover(
        secret: 's',
        code: '123456',
        password: 'x' * 8,
        deviceToken: null,
        deviceType: 'ios',
      );
      expect(server.request.uri.path, '/authorize/social/recover');
      expect(server.request.data, {
        'secret': 's',
        'code': '123456',
        'password': 'x' * 8,
        'device-type': 'ios',
      });
      expect(result.right.refreshToken, 'r');
    });

    test('a wrong code keeps its server code', () async {
      server
        ..status = 400
        ..body = {
          'error': {'code': 'SOCIAL_CODE_INVALID', 'message': ''},
        };
      final result = await service.completeLink(secret: 's', code: '1');
      expect((result.left as ApiFailure).code, ApiErrorCode.socialCodeInvalid);
    });
  });

  test('only pora://auth links are taken, once', () {
    final returns = SocialReturns();
    expect(returns.accept(Uri.parse('pora://widget?code=1')), isFalse);
    expect(returns.accept(Uri.parse('https://auth?code=1')), isFalse);
    expect(returns.take(), isNull);

    expect(returns.accept(Uri.parse('pora://auth?code=123456')), isTrue);
    expect(returns.take()?.code, '123456');
    expect(returns.take(), isNull);

    for (final bad in ['?error=cancelled', '?code=', '?code=a%20b', '']) {
      returns.accept(Uri.parse('pora://auth$bad'));
      expect(returns.take()?.code, isNull, reason: bad);
    }
  });

  test('a started sign-in survives a restart', () async {
    final prefs = PendingSocialAuthPrefs(FakeLocalDB());
    expect(await prefs.read(), isNull);
    final pending = pendingSocial(
      SocialProvider.telegram,
      SocialPurpose.recover,
    );
    await prefs.save(pending);
    final read = await prefs.read();
    expect(read?.provider, SocialProvider.telegram);
    expect(read?.purpose, SocialPurpose.recover);
    expect(read?.secret, pending.secret);
    expect(read?.expiresAt, pending.expiresAt);
    await prefs.clear();
    expect(await prefs.read(), isNull);
  });

  group('interrupted sign-in', () {
    late FakeSocialAuth fake;
    late SocialAuth social;

    setUp(() {
      fake = FakeSocialAuth();
      social = SocialAuth(
        repository: fake,
        pending: fake,
        returns: fake.returns,
        browser: fake,
      );
    });

    test('resumes only when the user has come back', () async {
      fake.stored = pendingSocial(SocialProvider.google);
      expect(await social.interrupted(), isNull);
      fake.returns.accept(Uri.parse('pora://auth?code=abc'));
      expect(await social.interrupted(), same(fake.stored));
      expect(fake.returns.isEmpty, isFalse);
    });

    test('expired and linking ones are dropped', () async {
      for (final pending in [
        pendingSocial(
          SocialProvider.google,
          SocialPurpose.signIn,
          const Duration(seconds: -1),
        ),
        pendingSocial(SocialProvider.telegram, SocialPurpose.link),
      ]) {
        fake
          ..stored = pending
          ..returns.accept(Uri.parse('pora://auth?code=abc'));
        expect(await social.interrupted(), isNull);
        expect(fake.returns.isEmpty, isTrue);
      }
    });

    test('a page that did not open leaves nothing behind', () async {
      fake.opens = false;
      final result = await social.begin(
        provider: SocialProvider.apple,
        purpose: SocialPurpose.signIn,
      );
      expect(result.isLeft, isTrue);
      expect(fake.stored, isNull);
    });
  });
}
