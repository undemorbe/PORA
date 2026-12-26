import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/auth_and_validation/data/datasource/remote/password_auth_remote.dart';
import 'package:pora/core/features/auth_and_validation/data/service/password_auth_service.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/password_auth.dart';
import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/network/api_client/api_client.dart';

class _Server implements HttpClientAdapter {
  int status = 200;
  Object? body = {
    'access-token': 'a',
    'refresh-token': 'r',
    'status': 'notRegistered',
  };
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
  late _Server server;
  late PasswordAuthService service;

  setUp(() {
    server = _Server();
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'))
      ..httpClientAdapter = server;
    service = PasswordAuthService(remote: PasswordAuthRemote(ApiClient(dio)));
  });

  test('sign-in sends the normalized login and returns tokens', () async {
    final result = await SignInWithPasswordUseCase(repository: service).call(
      login: ' Anya ',
      password: 'x' * 8,
      deviceToken: null,
      deviceType: 'ios',
    );
    expect(server.request.method, 'POST');
    expect(server.request.uri.path, endsWith('/authorize/login'));
    expect(server.request.data, {
      'login': 'anya',
      'password': 'x' * 8,
      'device-type': 'ios',
    });
    expect(result.right.refreshToken, 'r');
  });

  test('registration reports a user without a profile', () async {
    final result = await RegisterWithPasswordUseCase(repository: service).call(
      login: 'anya',
      password: 'x' * 8,
      deviceToken: 'push',
      deviceType: 'android',
    );
    expect(server.request.uri.path, endsWith('/authorize/register'));
    expect((server.request.data as Map)['device-token'], 'push');
    expect(result.right.isRegistered, isFalse);
  });

  test('login can be read; empty means no password yet', () async {
    server.body = {'login': ''};
    final result = await service.currentLogin();
    expect(server.request.method, 'GET');
    expect(server.request.uri.path, endsWith('/authorize/password'));
    expect(result.right, '');
  });

  test('current password is sent only when there is one', () async {
    server.body = {'message': 'ok'};
    final result = await service.setPassword(login: 'anya', password: 'x' * 8);
    expect(result.isRight, isTrue);
    expect(server.request.method, 'PUT');
    expect(server.request.data, {'login': 'anya', 'password': 'x' * 8});

    await service.setPassword(
      login: 'anya',
      password: 'x' * 8,
      currentPassword: 'y' * 8,
    );
    expect((server.request.data as Map)['current-password'], 'y' * 8);
  });

  test('server errors keep their meaning', () async {
    Future<Failure> failWith(int status, String code) async {
      server
        ..status = status
        ..body = {
          'error': {'code': code, 'message': code},
        };
      return (await service.currentLogin()).left;
    }

    Matcher code(ApiErrorCode c) =>
        isA<ApiFailure>().having((f) => f.code, 'code', c);
    expect(await failWith(409, 'LOGIN_TAKEN'), code(ApiErrorCode.loginTaken));
    expect(
      await failWith(400, 'INVALID_CREDENTIALS'),
      code(ApiErrorCode.invalidCredentials),
    );
    expect(await failWith(429, 'TOO_MANY_REQUESTS'), isA<RateLimitFailure>());
  });
}
