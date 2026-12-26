import 'package:pora/core/features/auth_and_validation/data/models/jwt_models/tokens_model.dart';
import 'package:pora/core/internal/network/api_client/api_client.dart';

/// Запросы входа по логину и паролю; ошибки переводит `PasswordAuthService`.
class PasswordAuthRemote {
  const PasswordAuthRemote(this._api);

  final ApiClient _api;

  Future<TokensModel> signIn(Map<String, dynamic> body) =>
      _api.signInWithPassword(body: body);

  Future<TokensModel> register(Map<String, dynamic> body) =>
      _api.registerWithPassword(body: body);

  Future<String> currentLogin() async => (await _api.getPasswordLogin()).login;

  Future<void> setPassword(Map<String, dynamic> body) =>
      _api.setPassword(body: body);
}
