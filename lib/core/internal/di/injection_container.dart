import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:pora/core/features/predictions_ai/data/datasource/pora_ai_client.dart';
import 'package:pora/core/features/catalog/data/product_icon_service.dart';
import 'package:pora/core/features/catalog/domain/product_icons.dart';
import 'package:pora/core/features/subscription/data/service/subscription_service.dart';
import 'package:pora/core/features/subscription/domain/repository/subscription_repository.dart';
import 'package:pora/core/features/subscription/presentation/store/subscription_store.dart';
import 'package:pora/core/features/brief/data/datasource/brief_remote.dart';
import 'package:pora/core/features/brief/data/services/brief_service.dart';
import 'package:pora/core/features/brief/domain/repository/brief_repository.dart';
import 'package:pora/core/features/brief/domain/usecases/get_brief.dart';
import 'package:pora/core/features/predictions_ai/data/config/ai_config.dart';
import 'package:pora/core/features/predictions_ai/data/prefs/ai_config_prefs.dart';
import 'package:pora/core/internal/cache/list_cache_patcher.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/failure_mapper.dart';
import 'package:pora/core/internal/errors/success.dart';
import 'package:pora/core/internal/extensions/either.dart';
import 'package:pora/core/internal/offline/outbox.dart';
import 'package:pora/core/internal/offline/outbox_kinds.dart';
import 'package:pora/core/internal/offline/outbox_replayer.dart';
import 'package:pora/core/features/notifications/data/notifications_remote.dart';
import 'package:pora/core/features/settings/data/datasource/support_remote.dart';
import 'package:pora/core/features/settings/data/service/support_service.dart';
import 'package:pora/core/features/settings/domain/repository/support_repository.dart';
import 'package:pora/core/features/settings/domain/usecase/send_support_msg.dart';

import 'export.dart';

class InjectionContainer {
  final _getIt = GetIt.instance;
  GetIt get getIt => _getIt;

  Future<void> init() async {
    await dotenv.load();
    _registerCoreDependencies();
    _registerRepositories();
    _registerUsecases();
    await _getIt.allReady();
    await _getIt<AiConfig>().reload();
    try {
      Logger.talker.info('Dependencies initialized successfully');
    } catch (e, stackTrace) {
      Logger.talker.error('Failed to initialize dependencies', e, stackTrace);
      rethrow;
    }
  }

  void _registerCoreDependencies() {
    _getIt.registerSingleton<LocalizationStore>(LocalizationStore());
    _getIt.registerSingleton<AuthState>(AuthState());
    _getIt.registerSingleton<AppRouter>(AppRouter(_getIt<AuthState>()));
    _getIt.registerSingleton<ThemeStore>(ThemeStore());
    _getIt.registerSingleton<ConnectivityStore>(ConnectivityStore());
    _getIt.registerLazySingleton<TokensSecureStore>(() => TokensSecureStore());

    //! NETWORK
    _getIt.registerLazySingleton<Dio>(() => DioClient.instance);
    _getIt.registerLazySingleton<ApiClient>(() => ApiClient(_getIt<Dio>()));
    _getIt.registerLazySingleton<IUriLauncher>(() => UriLauncherImpl());

    //! AI: через сервер Pora либо со своим ключом OpenRouter (AiConfig)
    _getIt.registerLazySingleton<AiConfigPrefs>(
      () => AiConfigPrefs(
        db: _getIt<ILocalDB<dynamic>>(),
        secureStorage: const FlutterSecureStorage(),
      ),
    );
    _getIt.registerLazySingleton<AiConfig>(
      () => AiConfig(_getIt<AiConfigPrefs>()),
    );
    _getIt.registerLazySingleton<OpenRouterApiClient>(() {
      final config = _getIt<AiConfig>();
      final envUrl = dotenv.maybeGet('AI_API_URL')?.trim() ?? '';
      final baseUrl = envUrl.isEmpty ? 'https://openrouter.ai/api/v1' : envUrl;
      final dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 30),
          headers: {
            'Content-Type': 'application/json',
            'HTTP-Referer': 'https://pora.milo-studio.org',
            'X-Title': 'PORA',
          },
        ),
      );
      // Bearer проставляется динамически на каждый запрос — смена ключа в
      // настройках вступает в силу без рестарта и пересоздания Dio.
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            options.headers['Authorization'] = 'Bearer ${config.apiKey}';
            handler.next(options);
          },
        ),
      );
      return PoraAiClient(
        config: config,
        api: _getIt<ApiClient>(),
        direct: OpenRouterApiClient(dio),
      );
    });
    _getIt.registerLazySingleton<AiRemote>(
      () => AiRemoteImpl(
        client: _getIt<OpenRouterApiClient>(),
        modelResolver: () => _getIt<AiConfig>().poraModel,
        hasAccess: () => _getIt<SubscriptionStore>().hasPremium(),
      ),
    );
    _getIt.registerLazySingleton<AiRemote>(
      () => AiRemoteImpl(
        client: _getIt<OpenRouterApiClient>(),
        modelResolver: () => _getIt<AiConfig>().tipsModel,
        hasAccess: () => _getIt<SubscriptionStore>().hasPremium(),
      ),
      instanceName: 'tips',
    );
    _getIt.registerLazySingleton<AiRepository>(
      () => AiService(remote: _getIt<AiRemote>()),
    );
    _getIt.registerLazySingleton<AiRepository>(
      () => AiService(remote: _getIt<AiRemote>(instanceName: 'tips')),
      instanceName: 'tips',
    );
    _getIt.registerLazySingleton<TipQueue>(
      () => TipQueue(
        generate: GenerateTipsUseCase(
          repository: _getIt<AiRepository>(instanceName: 'tips'),
        ),
      ),
    );
    _getIt.registerFactory<ChatWithPoraUseCase>(
      () => ChatWithPoraUseCase(repository: _getIt<AiRepository>()),
    );
    _getIt.registerFactory<LoadUserListsUseCase>(
      () => LoadUserListsUseCase(
        groups: _getIt<GetUserGroupsUseCase>(),
        list: _getIt<GetConcreteListUseCase>(),
      ),
    );
    _getIt.registerFactory<ApplyListActionsUseCase>(
      () => ApplyListActionsUseCase(
        createList: _getIt<CreateListUseCase>(),
        addItem: _getIt<AddItemUseCase>(),
        getItem: _getIt<GetItemUseCase>(),
        updateItem: _getIt<UpdateItemUseCase>(),
        markBought: _getIt<MarkItemBoughtUseCase>(),
        deleteItem: _getIt<DeleteItemUseCase>(),
      ),
    );
    _getIt.registerFactory<WeekMenuStore>(
      () => WeekMenuStore(
        generateMenu: GenerateWeekMenuUseCase(
          repository: _getIt<AiRepository>(),
        ),
        loadLists: _getIt<LoadUserListsUseCase>(),
        getBrief: _getIt<GetBriefUseCase>(),
      ),
    );
    _getIt.registerLazySingleton<TipTopicsPrefs>(
      () => TipTopicsPrefs(_getIt<ILocalDB<dynamic>>()),
    );
    _getIt.registerLazySingleton<TipTopicsStore>(
      () => TipTopicsStore(prefs: _getIt<TipTopicsPrefs>()),
    );

    //! Statistics (insights)
    _getIt.registerLazySingleton<StatisticsRemote>(
      () => StatisticsRemoteImpl(apiClient: _getIt<ApiClient>()),
    );
    _getIt.registerLazySingleton<StatisticsRepository>(
      () => StatisticsService(remote: _getIt<StatisticsRemote>()),
    );
    _getIt.registerFactory<GetLoginTimesUseCase>(
      () => GetLoginTimesUseCase(repository: _getIt<StatisticsRepository>()),
    );
    _getIt.registerFactory<GetAllUserProductsUseCase>(
      () =>
          GetAllUserProductsUseCase(repository: _getIt<StatisticsRepository>()),
    );
    _getIt.registerFactory<GetPopularProductsUseCase>(
      () =>
          GetPopularProductsUseCase(repository: _getIt<StatisticsRepository>()),
    );
    _getIt.registerLazySingleton<StatisticsStore>(
      () => StatisticsStore(
        loginTimesUseCase: _getIt<GetLoginTimesUseCase>(),
        allProductsUseCase: _getIt<GetAllUserProductsUseCase>(),
        popularProductsUseCase: _getIt<GetPopularProductsUseCase>(),
      ),
    );

    //! STORAGE
    _getIt.registerSingletonAsync<ILocalDB<dynamic>>(() async {
      final localDb = HiveLocalDB<dynamic>();
      await localDb.init();
      return localDb;
    });

    //! Notifications
    _getIt.registerSingleton<NotificationService>(NotificationService.instance);

    //! Image
    _getIt.registerLazySingleton<ImagePicker>(() => ImagePicker());

    _getIt.registerLazySingleton<ImageProcessingService>(
      () => ImageProcessingService(),
    );
  }

  void _registerUsecases() {
    //! JWT (tokens) feature
    _getIt.registerFactory<RefreshTokenUseCase>(
      () => RefreshTokenUseCase(tokensRepository: _getIt<TokensRepository>()),
    );
    _getIt.registerFactory<SaveTokensUseCase>(
      () => SaveTokensUseCase(tokensRepository: _getIt<TokensRepository>()),
    );

    //! USER feature
    _getIt.registerFactory<GetUserUseCase>(
      () => GetUserUseCase(_getIt<UserRepository>()),
    );
    _getIt.registerFactory<UpdateUserUseCase>(
      () => UpdateUserUseCase(_getIt<UserRepository>()),
    );
    _getIt.registerFactory<LogoutUseCase>(
      () => LogoutUseCase(repository: _getIt<UserRepository>()),
    );
    _getIt.registerFactory<DeleteAccountUseCase>(
      () => DeleteAccountUseCase(repository: _getIt<UserRepository>()),
    );
    _getIt.registerFactory<UpdateDeviceTokenUseCase>(
      () => UpdateDeviceTokenUseCase(repository: _getIt<UserRepository>()),
    );

    //! Brief
    _getIt.registerFactory<GetBriefUseCase>(
      () => GetBriefUseCase(briefRepository: _getIt<BriefRepository>()),
    );

    //! Auth(otp) feature
    _getIt.registerFactory<SendOtpUseCase>(
      () => SendOtpUseCase(authRepository: _getIt<AuthRepository>()),
    );
    _getIt.registerFactory<VerifyOtpUseCase>(
      () => VerifyOtpUseCase(authRepository: _getIt<AuthRepository>()),
    );
    _getIt.registerFactory<AcceptSignInUseCase>(
      () => AcceptSignInUseCase(
        tokens: _getIt<TokensRepository>(),
        quickSignIn: _getIt<QuickSignInRepository>(),
      ),
    );

    //! Auth(social) feature
    _getIt.registerFactory<SocialAuth>(
      () => SocialAuth(
        repository: _getIt<SocialAuthRepository>(),
        pending: _getIt<PendingSocialAuthRepository>(),
        returns: _getIt<SocialReturns>(),
        browser: _getIt<SocialBrowser>(),
      ),
    );

    //! Auth(password) feature
    _getIt.registerFactory<SignInWithPasswordUseCase>(
      () => SignInWithPasswordUseCase(
        repository: _getIt<PasswordAuthRepository>(),
      ),
    );
    _getIt.registerFactory<RegisterWithPasswordUseCase>(
      () => RegisterWithPasswordUseCase(
        repository: _getIt<PasswordAuthRepository>(),
      ),
    );
    _getIt.registerFactory<GetPasswordLoginUseCase>(
      () =>
          GetPasswordLoginUseCase(repository: _getIt<PasswordAuthRepository>()),
    );
    _getIt.registerFactory<SetPasswordUseCase>(
      () => SetPasswordUseCase(repository: _getIt<PasswordAuthRepository>()),
    );

    //! Auth(social) feature
    _getIt.registerLazySingleton<SocialAuthRepository>(
      () => SocialAuthService(remote: SocialAuthRemote(_getIt<ApiClient>())),
    );
    _getIt.registerLazySingleton<PendingSocialAuthRepository>(
      () => PendingSocialAuthPrefs(
        _getIt<ILocalDB<dynamic>>(),
        secureStorage: const FlutterSecureStorage(),
      ),
    );
    _getIt.registerLazySingleton<SocialReturns>(SocialReturns.new);
    _getIt.registerLazySingleton<SocialBrowser>(() => const UrlSocialBrowser());

    //! Auth(biometrics) feature
    _getIt.registerFactory<QuickSignIn>(
      () => QuickSignIn(
        sessions: _getIt<QuickSignInRepository>(),
        device: _getIt<DeviceAuth>(),
        tokens: _getIt<TokensRepository>(),
      ),
    );

    //! Families
    _getIt.registerFactory<GetFamiliesUseCase>(
      () => GetFamiliesUseCase(familyRepository: _getIt<FamilyRepository>()),
    );
    _getIt.registerFactory<CreateFamilyUseCase>(
      () => CreateFamilyUseCase(familyRepository: _getIt<FamilyRepository>()),
    );
    _getIt.registerFactory<DeleteFamilyUseCase>(
      () => DeleteFamilyUseCase(familyRepository: _getIt<FamilyRepository>()),
    );
    _getIt.registerFactory<LeaveFamilyUseCase>(
      () => LeaveFamilyUseCase(familyRepository: _getIt<FamilyRepository>()),
    );

    //! Groups
    _getIt.registerFactory<GetUserGroupsUseCase>(
      () => GetUserGroupsUseCase(groupsRepository: _getIt<GroupsRepository>()),
    );

    //! Invitations (linkCodes for families)
    _getIt.registerFactory<GetInviteCodeUseCase>(
      () => GetInviteCodeUseCase(
        invitationsRepository: _getIt<InvitationsRepository>(),
      ),
    );
    _getIt.registerFactory<ConnectWithInviteCodeUseCase>(
      () => ConnectWithInviteCodeUseCase(
        invitationsRepository: _getIt<InvitationsRepository>(),
      ),
    );

    //! Lists
    _getIt.registerFactory<CreateListUseCase>(
      () => CreateListUseCase(listsRepository: _getIt<ListsRepository>()),
    );
    _getIt.registerFactory<RenameListUseCase>(
      () => RenameListUseCase(listsRepository: _getIt<ListsRepository>()),
    );
    _getIt.registerFactory<DeleteListUseCase>(
      () => DeleteListUseCase(listsRepository: _getIt<ListsRepository>()),
    );
    _getIt.registerFactory<GetFamiliesListsUseCase>(
      () => GetFamiliesListsUseCase(listsRepository: _getIt<ListsRepository>()),
    );
    _getIt.registerFactory<GetConcreteListUseCase>(
      () => GetConcreteListUseCase(listsRepository: _getIt<ListsRepository>()),
    );
    _getIt.registerFactory<StartShoppingTripUseCase>(
      () =>
          StartShoppingTripUseCase(listsRepository: _getIt<ListsRepository>()),
    );

    //! Items
    _getIt.registerFactory<GetItemUseCase>(
      () => GetItemUseCase(repository: _getIt<ItemsRepository>()),
    );
    _getIt.registerFactory<AddItemUseCase>(
      () => AddItemUseCase(repository: _getIt<ItemsRepository>()),
    );
    _getIt.registerFactory<UpdateItemUseCase>(
      () => UpdateItemUseCase(repository: _getIt<ItemsRepository>()),
    );
    _getIt.registerFactory<DeleteItemUseCase>(
      () => DeleteItemUseCase(repository: _getIt<ItemsRepository>()),
    );
    _getIt.registerFactory<NotifyAboutItemUseCase>(
      () => NotifyAboutItemUseCase(repository: _getIt<ItemsRepository>()),
    );
    _getIt.registerFactory<MarkItemBoughtUseCase>(
      () => MarkItemBoughtUseCase(repository: _getIt<ItemsRepository>()),
    );
    //! Friends
    _getIt.registerLazySingleton<FriendsRemote>(
      () => FriendsRemoteImpl(apiClient: _getIt<ApiClient>()),
    );
    _getIt.registerLazySingleton<FriendsStore>(
      () => FriendsStore(remote: _getIt<FriendsRemote>()),
    );

    //! Recipe
    _getIt.registerFactory<ParseRecipeFromUrlUseCase>(
      () => ParseRecipeFromUrlUseCase(repository: _getIt<RecipeRepository>()),
    );
    //! Support
    _getIt.registerFactory<SendSupportMsgUseCase>(
      () => SendSupportMsgUseCase(repository: _getIt<SupportRepository>()),
    );
  }

  void _registerRepositories() {
    //! USER feature
    _getIt.registerLazySingleton<UserRemoteDataSource>(
      () => UserRemoteDataSourceImpl(_getIt<ApiClient>()),
    );
    _getIt.registerLazySingleton<UserRepository>(
      () => UserService(_getIt<UserRemoteDataSource>()),
    );

    //! Brief
    _getIt.registerLazySingleton<BriefRemote>(
      () => BriefRemoteImpl(apiClient: _getIt<ApiClient>()),
    );
    _getIt.registerLazySingleton<BriefRepository>(
      () => BriefService(briefRemote: _getIt<BriefRemote>()),
    );

    //! JWT (tokens) feature
    _getIt.registerLazySingleton<TokensRemoteDataSource>(
      () => TokensRemoteDataSourceImpl(apiClient: _getIt<ApiClient>()),
    );
    //? Might be good to Fix secure store to clean architecture, impl, abstract etc
    _getIt.registerLazySingleton<TokensRepository>(
      () => TokensService(
        tokensRemoteDataSource: _getIt<TokensRemoteDataSource>(),
        tokensSecureStore: _getIt<TokensSecureStore>(),
      ),
    );

    //! Auth(otp) feature
    _getIt.registerLazySingleton<AuthRemote>(
      () => AuthRemoteImpl(apiClient: _getIt<ApiClient>()),
    );
    _getIt.registerLazySingleton<AuthRepository>(
      () => AuthService(authRemote: _getIt<AuthRemote>()),
    );

    //! Auth(password) feature
    _getIt.registerLazySingleton<PasswordAuthRepository>(
      () =>
          PasswordAuthService(remote: PasswordAuthRemote(_getIt<ApiClient>())),
    );

    //! Auth(biometrics) feature
    _getIt.registerLazySingleton<QuickSignInRepository>(
      () => const QuickSignInStore(),
    );
    _getIt.registerLazySingleton<DeviceAuth>(() => LocalDeviceAuth());

    //! Families
    _getIt.registerLazySingleton<FamilyRemoteDataSource>(
      () => FamilyRemoteDataSourceImpl(apiClient: _getIt<ApiClient>()),
    );
    _getIt.registerLazySingleton<FamilyRepository>(
      () => FamilyService(
        familyRemoteDataSource: _getIt<FamilyRemoteDataSource>(),
      ),
    );

    //! Groups
    _getIt.registerLazySingleton<GroupsRemote>(
      () => GroupsRemoteImpl(apiClient: _getIt<ApiClient>()),
    );
    _getIt.registerLazySingleton<GroupsRepository>(
      () => GroupsService(groupsRemote: _getIt<GroupsRemote>()),
    );

    //! Invitations (linkCodes to families)
    _getIt.registerLazySingleton<RemoteInvitations>(
      () => RemoteInvitationsImpl(apiClient: _getIt<ApiClient>()),
    );
    _getIt.registerLazySingleton<InvitationsRepository>(
      () => InvitationsService(remoteInvitations: _getIt<RemoteInvitations>()),
    );

    //! Sharing
    _getIt.registerLazySingleton<SharingRepository>(
      () => SharingRepositoryImpl(),
    );

    //! Lists
    _getIt.registerLazySingleton<ListsRemote>(
      () => ListsRemoteImpl(apiClient: _getIt<ApiClient>()),
    );
    _getIt.registerLazySingleton<ListsRepository>(
      () => ListsService(listsRemote: _getIt<ListsRemote>()),
    );

    //! Item sets
    _getIt.registerLazySingleton<ItemSetsRemote>(
      () => ItemSetsRemoteImpl(apiClient: _getIt<ApiClient>()),
    );
    _getIt.registerLazySingleton<ItemSetsStore>(
      () => ItemSetsStore(remote: _getIt<ItemSetsRemote>()),
    );

    //! Recipe
    _getIt.registerLazySingleton<AiRecipeParser>(
      () => AiRecipeParser(ai: _getIt<AiRepository>()),
    );
    _getIt.registerLazySingleton<RecipeScraper>(
      () => HttpRecipeScraper(
        aiParser: _getIt<AiRecipeParser>(),
        recipeStripper: RecipeStripperClient(
          host:
              dotenv.maybeGet('AI_RECIPE_SCRAPPER_URL') ??
              RecipeStripperClient.defaultHost,
        ),
      ),
    );
    _getIt.registerLazySingleton<RecipeRepository>(
      () => RecipeService(scraper: _getIt<RecipeScraper>()),
    );

    //! Offline outbox
    _getIt.registerLazySingleton<Outbox>(Outbox.new);
    _getIt.registerLazySingleton<ListCachePatcher>(
      () => const ListCachePatcher(),
    );
    _getIt.registerLazySingleton<OutboxReplayer>(
      () => OutboxReplayer(
        outbox: _getIt<Outbox>(),
        isOnline: () => _getIt<ConnectivityStore>().online,
      ),
    );

    //! Items
    _getIt.registerLazySingleton<ItemsRemote>(
      () => ItemsRemoteImpl(apiClient: _getIt<ApiClient>()),
    );
    _getIt.registerLazySingleton<ItemsRepository>(
      () => ItemsService(
        remote: _getIt<ItemsRemote>(),
        outbox: _getIt<Outbox>(),
        listCache: _getIt<ListCachePatcher>(),
      ),
    );
    _registerOutboxHandlers();
    _getIt.registerLazySingleton<ItemDetailsPrefs>(
      () => ItemDetailsPrefs(db: _getIt<ILocalDB<dynamic>>()),
    );
    _getIt.registerLazySingleton<HintTourPrefs>(
      () => HintTourPrefs(_getIt<ILocalDB<dynamic>>()),
    );
    _getIt.registerLazySingleton<ExitConfirmPrefs>(
      () => ExitConfirmPrefs(_getIt<ILocalDB<dynamic>>()),
    );
    _getIt.registerLazySingleton<LastListPrefs>(
      () => LastListPrefs(_getIt<ILocalDB<dynamic>>()),
    );

    //! Notifications store — singleton, чтобы bell на groups и NotificationsPage
    //! видели один и тот же live-стейт unreadCount.
    _getIt.registerLazySingleton<NotificationsStore>(
      () =>
          NotificationsStore(remote: NotificationsRemote(_getIt<Dio>()))
            ..load(),
    );

    //! Groups store — singleton чтобы recipe-import и другие фичи могли
    //! читать список групп/личных списков без пересоздания store'а.
    _getIt.registerLazySingleton<GroupsStore>(() => GroupsStore()..load());

    //! Subscription — singleton: покупки приходят в течение всего запуска.
    _getIt.registerLazySingleton<SubscriptionRepository>(
      () => SubscriptionService(apiClient: _getIt<ApiClient>()),
    );
    _getIt.registerLazySingleton<SubscriptionStore>(
      () => SubscriptionStore(
        repository: _getIt<SubscriptionRepository>(),
        // Подписка продаётся только в Google Play.
        billing: defaultTargetPlatform == TargetPlatform.android
            ? InAppPurchase.instance
            : null,
      ),
    );

    //! Картинки незнакомых товаров — одна очередь запросов на приложение.
    _getIt.registerLazySingleton<ProductIcons>(
      () => ProductIcons(
        repository: ProductIconService(apiClient: _getIt<ApiClient>()),
      ),
    );

    //! Support messaging
    _getIt.registerLazySingleton<SupportRemote>(
      () => SupportRemoteImpl(apiClient: _getIt<ApiClient>()),
    );
    _getIt.registerLazySingleton<SupportRepository>(
      () => SupportService(remoteDataSource: _getIt<SupportRemote>()),
    );
  }

  /// Обработчики offline-очереди: бьют по `ItemsRemote` НАПРЯМУЮ (минуя
  /// `ItemsService`), чтобы повторный офлайн не ставил операцию в очередь
  /// снова. Маппинг ошибок — через [FailureMapper] (connectivity → пауза,
  /// 4xx → дроп).
  void _registerOutboxHandlers() {
    final replayer = _getIt<OutboxReplayer>();
    final remote = _getIt<ItemsRemote>();

    Future<Either<Failure, Object?>> guard(Future<void> Function() op) async {
      try {
        await op();
        return Right(const ServerSuccess());
      } catch (e, s) {
        return Left(FailureMapper.map(e, s));
      }
    }

    replayer.register(
      OutboxKinds.itemMarkBought,
      (a) => guard(
        () => remote.markBought(
          itemId: a['item-id'] as String,
          checked: a['checked'] as bool,
        ),
      ),
    );
    replayer.register(OutboxKinds.itemDelete, (a) async {
      final res = await guard(
        () => remote.deleteItem(itemId: a['item-id'] as String),
      );
      // 404 — товар уже удалён (например, другим участником семьи): цель
      // операции достигнута, это не ошибка синхронизации.
      if (res.isLeft && res.left is NotFoundFailure) {
        return Right(const ServerSuccess());
      }
      return res;
    });
    replayer.register(
      OutboxKinds.itemUpdate,
      (a) => guard(
        () => remote.updateItem(
          itemId: a['item-id'] as String,
          body: Map<String, dynamic>.from(a['body'] as Map),
        ),
      ),
    );
    replayer.register(
      OutboxKinds.itemNotify,
      (a) => guard(
        () => remote.notify(
          itemId: a['item-id'] as String,
          body: {
            'to': (a['to'] as List?)?.cast<String>(),
            'message': a['message'] as String,
          },
        ),
      ),
    );
  }
}
