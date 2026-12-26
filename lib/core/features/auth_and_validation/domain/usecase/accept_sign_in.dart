import 'package:pora/core/features/auth_and_validation/domain/entity/tokens_entity.dart';
import 'package:pora/core/features/auth_and_validation/domain/repository/quick_sign_in_repository.dart';
import 'package:pora/core/features/auth_and_validation/domain/repository/tokens_repository.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';

/// Принимает сессию после обычного входа (код или пароль). Быстрый вход
/// прошлого владельца забывается: сейчас мог войти другой человек.
class AcceptSignInUseCase {
  const AcceptSignInUseCase({required this.tokens, required this.quickSignIn});

  final TokensRepository tokens;
  final QuickSignInRepository quickSignIn;

  Future<Either<Failure, void>> call(TokensEntity session) async {
    await quickSignIn.clear();
    return tokens.saveTokens(tokens: session);
  }
}
