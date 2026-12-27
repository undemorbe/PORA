import 'package:pora/core/features/auth_and_validation/data/models/jwt_models/tokens_model.dart';
import 'package:pora/core/features/auth_and_validation/data/models/social_auth_models.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/social_auth.dart';
import 'package:pora/core/internal/network/api_client/api_client.dart';

/// Запросы входа через сторонние аккаунты; ошибки переводит
/// `SocialAuthService`.
class SocialAuthRemote {
  const SocialAuthRemote(this._api);

  final ApiClient _api;

  Future<List<SocialProvider>> providers() async =>
      (await _api.getSocialProviders()).toEntities();

  Future<List<SocialProvider>> links() async =>
      (await _api.getSocialLinks()).toEntities();

  Future<SocialStartModel> start(Map<String, dynamic> body) =>
      _api.startSocialAuth(body: body);

  Future<TokensModel> complete(Map<String, dynamic> body) =>
      _api.completeSocialAuth(body: body);

  Future<TokensModel> recover(Map<String, dynamic> body) =>
      _api.recoverWithSocialAuth(body: body);

  Future<SocialStartModel> startLink(Map<String, dynamic> body) =>
      _api.startSocialLink(body: body);

  Future<void> completeLink(Map<String, dynamic> body) =>
      _api.completeSocialLink(body: body);
}
