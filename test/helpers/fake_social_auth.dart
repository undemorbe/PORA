import 'package:get_it/get_it.dart';
import 'package:pora/core/features/auth_and_validation/data/models/jwt_models/tokens_model.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/social_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/tokens_entity.dart';
import 'package:pora/core/features/auth_and_validation/domain/repository/social_auth_repository.dart';
import 'package:pora/core/features/auth_and_validation/domain/service/social_browser.dart';
import 'package:pora/core/features/auth_and_validation/domain/service/social_returns.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/social_auth.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';

PendingSocialAuth pendingSocial(
  SocialProvider provider, [
  SocialPurpose purpose = SocialPurpose.signIn,
  Duration left = const Duration(minutes: 10),
]) => PendingSocialAuth(
  provider: provider,
  purpose: purpose,
  secret: 'stored-secret',
  url: 'https://example.com/start',
  expiresAt: DateTime.now().add(left),
);

/// Сервер, хранилище и браузер входа через сторонние аккаунты.
class FakeSocialAuth
    implements
        SocialAuthRepository,
        PendingSocialAuthRepository,
        SocialBrowser {
  FakeSocialAuth({this.available = const [], this.linked = const []});

  List<SocialProvider> available;
  List<SocialProvider> linked;
  Failure? failure;
  String status = 'user';
  bool opens = true;

  final returns = SocialReturns();
  final calls = <Map<String, Object?>>[];
  final opened = <PendingSocialAuth>[];
  PendingSocialAuth? stored;

  void register() => GetIt.I
    ..registerSingleton<SocialReturns>(returns)
    ..registerSingleton<SocialBrowser>(this)
    ..registerFactory(
      () => SocialAuth(
        repository: this,
        pending: this,
        returns: returns,
        browser: this,
      ),
    );

  Future<Either<Failure, T>> _answer<T>(
    T value, [
    Map<String, Object?>? call,
  ]) async {
    if (call != null) calls.add(call);
    final f = failure;
    return f == null ? Right(value) : Left(f);
  }

  static const _start = SocialStart(
    secret: 's',
    url: 'https://example.com/start',
    expiresIn: 600,
  );

  TokensEntity get _tokens => TokensModel(
    accessToken: 'new-access',
    refreshToken: 'new-refresh',
    status: status,
  );

  @override
  Future<Either<Failure, List<SocialProvider>>> providers() async =>
      Right(available);

  @override
  Future<Either<Failure, List<SocialProvider>>> links() async => Right(linked);

  @override
  Future<Either<Failure, SocialStart>> start({
    required SocialProvider provider,
    required SocialPurpose purpose,
  }) => _answer(_start, {'start': provider, 'purpose': purpose});

  @override
  Future<Either<Failure, TokensEntity>> complete({
    required String secret,
    required String code,
    required String? deviceToken,
    required String deviceType,
  }) => _answer(_tokens, {'complete': secret, 'code': code});

  @override
  Future<Either<Failure, TokensEntity>> recover({
    required String secret,
    required String code,
    required String password,
    required String? deviceToken,
    required String deviceType,
  }) =>
      _answer(_tokens, {'recover': secret, 'code': code, 'password': password});

  @override
  Future<Either<Failure, SocialStart>> startLink({
    required SocialProvider provider,
    String? currentPassword,
  }) => _answer(_start, {'link': provider, 'current': currentPassword});

  @override
  Future<Either<Failure, void>> completeLink({
    required String secret,
    required String code,
  }) => _answer(null, {'complete-link': secret, 'code': code});

  @override
  Future<PendingSocialAuth?> read() async => stored;

  @override
  Future<void> save(PendingSocialAuth pending) async => stored = pending;

  @override
  Future<void> clear() async => stored = null;

  @override
  Future<bool> open(PendingSocialAuth pending) async {
    opened.add(pending);
    return opens;
  }

  @override
  Future<void> close() async {}
}
