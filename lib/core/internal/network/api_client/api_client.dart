import 'dart:io';

import 'package:dio/dio.dart';
import 'package:pora/core/features/auth_and_validation/data/models/jwt_models/tokens_model.dart';
import 'package:pora/core/features/auth_and_validation/data/models/password_login_model.dart';
import 'package:pora/core/features/auth_and_validation/data/models/social_auth_models.dart';
import 'package:pora/core/features/brief/data/models/brief_product_model_list.dart';
import 'package:pora/core/features/catalog/data/models/product_icon_model.dart';
import 'package:pora/core/features/families/data/models/families_models.dart';
import 'package:pora/core/features/groups/data/models/user_groups_model.dart';
import 'package:pora/core/features/item_detail/data/models/add_item_response.dart';
import 'package:pora/core/features/invitation/data/models/link_code_model.dart';
import 'package:pora/core/features/lists/data/models/lists/list_model.dart';
import 'package:pora/core/features/lists/data/models/lists/lists_array_model.dart';
import 'package:pora/core/features/lists/data/models/products/product_model.dart';
import 'package:pora/core/features/insights/data/models/login_times_model.dart';
import 'package:pora/core/features/insights/data/models/popular_product_model.dart';
import 'package:pora/core/features/insights/data/models/user_products_model.dart';
import 'package:pora/core/features/predictions_ai/data/models/ai_completion_model.dart';
import 'package:pora/core/features/subscription/data/models/plan_details_model.dart';
import 'package:pora/core/features/subscription/data/models/subscription_model.dart';
import 'package:pora/core/features/user/data/models/user/user_model.dart';
import 'package:pora/core/features/user/data/models/user/user_update_model.dart';
import 'package:retrofit/dio.dart' show DioOptions, Extra;
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

part 'api_client.g.dart';

/// Единый HTTP-контракт (Retrofit). Возвращает DTO/void — без Either/Failure
/// (перевод ошибок в репозиториях). Authorization подставляет AuthInterceptor.
@RestApi()
abstract class ApiClient {
  factory ApiClient(Dio dio) = _ApiClient;

  //! Authorization
  /// Токен в теле, а не в query: query-строка попадает в логи прокси
  @POST('/authorize/refresh')
  Future<TokensModel> refreshTokens({
    @Body() required Map<String, dynamic> body,
  });

  @GET('/authorize/check-user')
  Future<void> checkUser({@Query('phone') required String destination});

  @POST('/authorize/send-otp')
  Future<void> sendOtp({@Body() required Map<String, dynamic> destination});

  @POST('/authorize/verify-otp')
  Future<TokensModel> verifyOtp({@Body() required Map<String, dynamic> body});

  @POST('/authorize/login')
  Future<TokensModel> signInWithPassword({
    @Body() required Map<String, dynamic> body,
  });

  @POST('/authorize/register')
  Future<TokensModel> registerWithPassword({
    @Body() required Map<String, dynamic> body,
  });

  @GET('/authorize/password')
  Future<PasswordLoginModel> getPasswordLogin();

  @PUT('/authorize/password')
  Future<void> setPassword({@Body() required Map<String, dynamic> body});

  @GET('/authorize/social/providers')
  Future<SocialProvidersModel> getSocialProviders();

  @POST('/authorize/social/start')
  Future<SocialStartModel> startSocialAuth({
    @Body() required Map<String, dynamic> body,
  });

  @POST('/authorize/social/complete')
  Future<TokensModel> completeSocialAuth({
    @Body() required Map<String, dynamic> body,
  });

  @POST('/authorize/social/recover')
  Future<TokensModel> recoverWithSocialAuth({
    @Body() required Map<String, dynamic> body,
  });

  @GET('/authorize/social/links')
  Future<SocialProvidersModel> getSocialLinks();

  @POST('/authorize/social/link')
  Future<SocialStartModel> startSocialLink({
    @Body() required Map<String, dynamic> body,
  });

  @POST('/authorize/social/link/complete')
  Future<void> completeSocialLink({@Body() required Map<String, dynamic> body});

  @POST('/authorize/logout')
  Future<void> logout();

  //! User
  @PATCH('/user/update')
  Future<void> updateUser({@Body() required UserUpdateModel userData});

  @GET('/user/me')
  Future<UserModel> getUser();

  /// Семьи (участники + превью списков) и личные списки одним запросом.
  @GET('/user/groups')
  Future<UserGroupsModel> getUserGroups();

  @POST('/user/save-image')
  @MultiPart()
  Future<String> saveUserImage({@Part(name: 'image') required File file});

  @PUT('/user/device')
  Future<void> updateUserDevice({@Body() required Map<String, dynamic> body});

  /// Безвозвратное удаление аккаунта (требование Google Play).
  @DELETE('/user/me')
  Future<void> deleteAccount();

  //! Brief
  @POST('/user/statistics/brief')
  Future<void> setUserBrief({
    @Body() required Map<String, dynamic> productsList,
  });

  @GET('/user/statistics/get_brief')
  Future<BriefProductModelList?> getUserBrief();

  //! Insights / Statistics
  @GET('/user/statistics/login_times')
  Future<LoginTimesModel> getUserLoginTimes();

  @GET('/user/statistics/products')
  Future<UserProductsModel> getUserAllProducts();

  @GET('/user/statistics/popular-products')
  Future<PopularProductsModel> getUserPopularProducts();

  //! Families
  @POST('/families/create-family')
  Future<String> createFamily({
    @Body() required Map<String, dynamic> nameOfFamilyBody,
  });

  @GET('/families')
  Future<FamiliesModels> getFamilies();

  @GET('/families/link-code')
  Future<LinkCodeModel> getLinkCodeOfConcreteFamily({
    @Query('family-id') required String familyId,
  });

  @POST('/families/join/{link_code}')
  Future<void> joinFamily({@Path('link_code') required String code});

  @GET('/families/{fid}/lists')
  Future<ListsArrayModel> getFamilyPreviewShoppingList({
    @Path('fid') required String familyId,
  });

  @DELETE('/families/{fid}')
  Future<void> deleteFamily({@Path('fid') required String familyId});

  /// Выйти из семьи (только не-владелец; владельцу backend отвечает 403).
  @POST('/families/{fid}/leave')
  Future<void> leaveFamily({@Path('fid') required String familyId});

  //! Lists
  /// Ответ: `{"id": "<list-id>"}`. `dynamic`, а не `Map<String, dynamic>`:
  /// retrofit_generator генерирует для Map невалидный `dynamic.fromJson`.
  @POST('/lists/create-list')
  Future<dynamic> createList({@Body() required Map<String, dynamic> body});

  @GET('/lists/{lid}')
  Future<ListModel> getList({@Path('lid') required String listId});

  @POST('/lists/{lid}/item')
  Future<AddItemResponse> addItem({
    @Path('lid') required String listId,
    @Body() required Map<String, dynamic> body,
  });

  /// Несколько товаров одним запросом; сервер принимает от 1 до 100.
  @POST('/lists/{lid}/items')
  Future<void> addItems({
    @Path('lid') required String listId,
    @Body() required Map<String, dynamic> body,
  });

  @PATCH('/lists/{lid}')
  Future<void> renameList({
    @Path('lid') required String listId,
    @Body() required Map<String, dynamic> body,
  });

  @DELETE('/lists/{lid}')
  Future<void> deleteList({@Path('lid') required String listId});

  /// Ответ: `{"notified": 2}`. `dynamic` — по той же причине, что у [createList].
  @POST('/lists/{lid}/shopping-trip')
  Future<dynamic> startShoppingTrip({@Path('lid') required String listId});

  //! Friends
  @GET('/friends')
  Future<dynamic> getFriends();

  @PUT('/friends/settings')
  Future<void> updateFriendSettings({
    @Body() required Map<String, dynamic> body,
  });

  /// `{"code"}` или `{"user-id"}`. Ответ: `{"status", "user"}`.
  @POST('/friends/requests')
  Future<dynamic> requestFriend({@Body() required Map<String, dynamic> body});

  /// [answer] — `accept` или `decline`.
  @POST('/friends/requests/{id}/{answer}')
  Future<void> answerFriendRequest({
    @Path('id') required String id,
    @Path('answer') required String answer,
  });

  @DELETE('/friends/requests/{id}')
  Future<void> cancelFriendRequest({@Path('id') required String id});

  /// [answer] — `accept` или `decline`.
  @POST('/friends/invitations/{id}/{answer}')
  Future<void> answerListInvitation({
    @Path('id') required String id,
    @Path('answer') required String answer,
  });

  @POST('/friends/{id}/invitations')
  Future<void> inviteFriend({
    @Path('id') required String userId,
    @Body() required Map<String, dynamic> body,
  });

  @DELETE('/friends/{id}')
  Future<void> removeFriend({@Path('id') required String userId});

  @GET('/friends/{id}/activity')
  Future<dynamic> getFriendActivity({
    @Path('id') required String userId,
    @Query('days') required int days,
    @Query('tz-offset') required int tzOffset,
  });

  //! Item sets
  /// Ответ: `{"sets": [...]}`.
  @GET('/item-sets')
  Future<dynamic> getItemSets();

  /// Ответ: `{"id": "..."}`.
  @POST('/item-sets')
  Future<dynamic> createItemSet({@Body() required Map<String, dynamic> body});

  @PUT('/item-sets/{id}')
  Future<void> updateItemSet({
    @Path('id') required String id,
    @Body() required Map<String, dynamic> body,
  });

  @DELETE('/item-sets/{id}')
  Future<void> deleteItemSet({@Path('id') required String id});

  //! Items
  @GET('/items/{iid}')
  Future<ProductModel> getItem({@Path('iid') required String itemId});

  @PUT('/items/{iid}')
  Future<void> updateItem({
    @Path('iid') required String itemId,
    @Body() required Map<String, dynamic> body,
  });

  @DELETE('/items/{iid}')
  Future<void> deleteItem({@Path('iid') required String itemId});

  @POST('/items/{iid}/notify')
  Future<void> notifyAboutItem({
    @Path('iid') required String itemId,
    @Body() required Map<String, dynamic> body,
  });

  @PATCH('/items/{iid}/bought')
  Future<void> markItemBought({
    @Path('iid') required String itemId,
    @Body() required Map<String, dynamic> body,
  });

  //! Subscription
  @GET('/subscription')
  Future<SubscriptionModel> getSubscription();

  @GET('/subscription/plans')
  Future<PlanDetailsListModel> getSubscriptionPlans();

  @POST('/subscription/google/verify')
  Future<SubscriptionModel> verifyGooglePurchase({
    @Body() required Map<String, dynamic> body,
  });

  //! AI
  /// Запрос к модели через сервер: ключ провайдера в приложение не попадает.
  @POST('/ai/chat/completions')
  Future<AiCompletionModel> aiChat({
    @Body() required Map<String, dynamic> body,
    @DioOptions() Options? options,
  });

  /// Картинка товара, который не узнал каталог.
  @POST('/ai/icon')
  Future<ProductIconModel> getProductIcon({
    @Body() required Map<String, dynamic> body,
  });

  @POST('/help/message')
  Future<void> sendSupportMessage({@Body() required Map<String, dynamic> body});

  //! Analytics
  /// Батч клиентских событий. Ответ `202 {"accepted": n, "rejected": m}`
  /// не нужен клиенту — отбрасываем.
  /// `skip-auth-refresh`: 401 не обновляет токен и не повторяет запрос —
  /// батч старого юзера не должен уйти с токеном нового; sink ретраит сам.
  @POST('/analytics/events')
  // Аналитика никогда не запускает refresh токена — так задумано.
  @Extra({'skip-auth-refresh': true})
  Future<void> sendAnalyticsEvents({
    @Body() required Map<String, dynamic> body,
  });
}
