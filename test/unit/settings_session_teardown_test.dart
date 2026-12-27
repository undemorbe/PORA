import 'dart:async';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:pora/core/features/auth_and_validation/data/datasource/local/secure_tokens.dart';
import 'package:pora/core/features/auth_and_validation/data/datasource/remote/remote_tokens.dart';
import 'package:pora/core/features/auth_and_validation/data/service/tokens_service.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/tokens_entity.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/quick_sign_in.dart';
import 'package:pora/core/features/lists/data/prefs/last_list_prefs.dart';
import 'package:pora/core/features/predictions_ai/domain/prompt/ai_context.dart';
import 'package:pora/core/features/predictions_ai/domain/usecase/generate_tips.dart';
import 'package:pora/core/features/predictions_ai/presentation/store/tip_queue.dart';
import 'package:pora/core/features/settings/presentation/store/settings_store.dart';
import 'package:pora/core/features/user/domain/repository/user/user_repository.dart';
import 'package:pora/core/features/user/domain/usecase/user/delete_account.dart';
import 'package:pora/core/features/user/domain/usecase/user/logout.dart';
import 'package:pora/core/internal/analytics/backend/backend_event_sink.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/success.dart';
import 'package:pora/core/internal/extensions/either.dart';
import 'package:pora/core/internal/local_storage/abstract_local_db.dart';
import 'package:pora/core/internal/offline/outbox.dart';
import 'package:pora/core/internal/platform/home_widget_service.dart';
import 'package:pora/core/internal/platform/pending_bought_queue.dart';
import 'package:pora/core/internal/router/guard/auth_state.dart';

import '../helpers/fake_ai.dart';
import '../helpers/fake_local_db.dart';
import '../helpers/fake_quick_sign_in.dart';

/// Порядок шагов выхода/удаления фиксируем общим журналом.
final _log = <String>[];

class _FakeUserRepository implements UserRepository {
  bool deleteFails = false;

  @override
  Future<Either<Failure, Success>> logout() async {
    _log.add('logout');
    return Right(const ServerSuccess());
  }

  @override
  Future<Either<Failure, Success>> deleteAccount() async {
    _log.add('delete');
    if (deleteFails) return Left(const NetworkFailure());
    return Right(const ServerSuccess());
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Журналирует удаление очереди sink'а (clear() стирает её ключ).
class _LoggingDB extends FakeLocalDB {
  @override
  Future<void> delete({
    required String key,
    required LocalDBNames boxName,
  }) async {
    if (key == BackendEventSink.storageKey) _log.add('sink-clear');
    return super.delete(key: key, boxName: boxName);
  }
}

class _LoggingTokens extends TokensSecureStore {
  @override
  Future<void> clearTokens() async {
    _log.add('clearTokens');
    return super.clearTokens();
  }
}

class _NoRemote implements TokensRemoteDataSource {
  @override
  Future<TokensEntity> refreshTokens({required String? refreshToken}) =>
      throw UnimplementedError();
}

void main() {
  late Directory tmp;
  late _LoggingDB db;
  late _FakeUserRepository repo;
  late AuthState auth;
  late FakeQuickSignInRepository quickSessions;
  var canSend = true;
  Future<SendOutcome> Function(List<Map<String, dynamic>>) send = (_) async =>
      SendOutcome.sent;

  final sink = BackendEventSink.instance;

  setUpAll(() async {
    tmp = Directory.systemTemp.createTempSync('pora_settings_teardown');
    Hive.init(tmp.path);
    db = _LoggingDB();
    await sink.attach(
      db: db,
      sender: (events) => send(events),
      canSend: () => canSend,
      platform: 'android',
      appVersion: '1.0.0',
    );
  });

  tearDownAll(() async {
    sink.dispose();
    await Hive.deleteFromDisk();
    await Hive.close();
    tmp.deleteSync(recursive: true);
  });

  setUp(() async {
    canSend = true;
    send = (events) async {
      _log.add('send:${events.length}');
      return SendOutcome.sent;
    };
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'a',
      'refresh_token': 'r',
    });
    repo = _FakeUserRepository();
    quickSessions = FakeQuickSignInRepository();
    auth = AuthState()..setAuthenticated();
    GetIt.I
      ..registerFactory<LogoutUseCase>(() => LogoutUseCase(repository: repo))
      ..registerFactory<DeleteAccountUseCase>(
        () => DeleteAccountUseCase(repository: repo),
      )
      ..registerSingleton<Outbox>(Outbox())
      ..registerSingleton<LastListPrefs>(LastListPrefs(db))
      ..registerSingleton<TokensSecureStore>(_LoggingTokens())
      ..registerSingleton<AuthState>(auth)
      ..registerFactory<QuickSignIn>(
        () => QuickSignIn(
          sessions: quickSessions,
          device: FakeDeviceAuth(),
          tokens: TokensService(
            tokensRemoteDataSource: _NoRemote(),
            tokensSecureStore: GetIt.I<TokensSecureStore>(),
          ),
        ),
      );
    await sink.clear();
    _log.clear();
  });

  tearDown(() async {
    await GetIt.I.reset();
  });

  Future<Object?> stored() =>
      db.get(key: BackendEventSink.storageKey, boxName: LocalDBNames.settings);

  test('logout flushes queued events before the server logout, then clears '
      'the queue', () async {
    sink
      ..track('screen_view', {'screen': 'HomeRoute'})
      ..track('ai_chat_opened');

    await SettingsStore().logout();

    expect(_log, ['send:2', 'logout', 'sink-clear', 'clearTokens']);
    expect(sink.pending, isEmpty);
    expect(await stored(), isNull);
    expect(await GetIt.I<TokensSecureStore>().getAccessToken(), isNull);
    expect(auth.isAuthenticated, isFalse);
  });

  test('logout with quick sign-in kept leaves the server session and stores '
      'its token', () async {
    quickSessions.enabled = true;

    await SettingsStore().logout(keepQuickSignIn: true);

    expect(_log, ['sink-clear', 'clearTokens']);
    expect(quickSessions.session, 'r');
    expect(quickSessions.enabled, isTrue);
    expect(await GetIt.I<TokensSecureStore>().getRefreshToken(), isNull);
    expect(auth.isAuthenticated, isFalse);
  });

  test('logout is full when quick sign-in is off', () async {
    await SettingsStore().logout(keepQuickSignIn: true);

    expect(_log, ['logout', 'sink-clear', 'clearTokens']);
    expect(quickSessions.session, isNull);
  });

  test('logout without keeping forgets quick sign-in', () async {
    quickSessions.enabled = true;

    await SettingsStore().logout();

    expect(_log, ['logout', 'sink-clear', 'clearTokens']);
    expect(quickSessions.enabled, isFalse);
    expect(quickSessions.session, isNull);
  });

  test('deleteAccount forgets quick sign-in', () async {
    quickSessions.enabled = true;

    await SettingsStore().deleteAccount();

    expect(quickSessions.enabled, isFalse);
  });

  test('logout forgets the last opened list', () async {
    final lastList = GetIt.I<LastListPrefs>();
    await lastList.set('l-1');

    await SettingsStore().logout();

    expect(await lastList.get(), isNull);
  });

  test('logout forgets tips made for the previous user', () async {
    final ai = FakeAi(['Совет первого\nСовет первого 2\nСовет первого 3']);
    final queue = TipQueue(generate: GenerateTipsUseCase(repository: ai));
    GetIt.I.registerSingleton<TipQueue>(queue);
    Future<void> next() => queue.next(
      topics: const ['Супы'],
      languageCode: 'ru',
      loadContext: () async => const AiContext(),
    );
    await next();

    await SettingsStore().logout();
    await next();

    expect(ai.requests, hasLength(2));
  });

  test('logout wipes the home widget and queued purchases', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    const channel = MethodChannel('home_widget');
    final storage = <String, Object?>{
      HomeWidgetService.storageKey: 'lists',
      PendingBoughtQueue.storageKey: 'item',
    };
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'saveWidgetData') {
        storage[call.arguments['id'] as String] = call.arguments['data'];
      }
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await SettingsStore().logout();

    expect(storage.values, everyElement(isNull));
  });

  test('logout clears unsent events when the flush fails', () async {
    send = (events) async {
      _log.add('send:${events.length}');
      return SendOutcome.retry;
    };
    sink.track('ai_chat_opened');

    await SettingsStore().logout();

    expect(_log, ['send:1', 'logout', 'sink-clear', 'clearTokens']);
    expect(sink.pending, isEmpty, reason: 'next user must not inherit them');
    expect(await stored(), isNull);
  });

  test('logout is not blocked by a hanging analytics request', () async {
    final previous = logoutAnalyticsFlushTimeout;
    logoutAnalyticsFlushTimeout = const Duration(milliseconds: 50);
    addTearDown(() => logoutAnalyticsFlushTimeout = previous);
    final hang = Completer<SendOutcome>();
    addTearDown(() async {
      hang.complete(SendOutcome.sent);
      await sink.flush();
    });
    send = (events) {
      _log.add('send:${events.length}');
      return hang.future;
    };
    sink.track('ai_chat_opened');

    await SettingsStore().logout().timeout(const Duration(seconds: 2));

    expect(_log, ['send:1', 'logout', 'sink-clear', 'clearTokens']);
    expect(sink.pending, isEmpty);
    expect(auth.isAuthenticated, isFalse);
  });

  test('deleteAccount never sends events of the deleted account, only '
      'clears them', () async {
    sink
      ..track('screen_view', {'screen': 'SettingsRoute'})
      ..track('support_message_sent');

    final ok = await SettingsStore().deleteAccount();

    expect(ok, isTrue);
    expect(_log, ['delete', 'sink-clear', 'clearTokens']);
    expect(sink.pending, isEmpty);
    expect(await stored(), isNull);
    expect(auth.isAuthenticated, isFalse);
  });

  test('failed deleteAccount keeps the session and its queue', () async {
    repo.deleteFails = true;
    canSend = false; // не даём периодическому flush'у вмешаться
    sink.track('ai_chat_opened');

    final ok = await SettingsStore().deleteAccount();

    expect(ok, isFalse);
    expect(_log, ['delete']);
    expect([for (final e in sink.pending) e.name], ['ai_chat_opened']);
    expect(auth.isAuthenticated, isTrue);
  });
}
