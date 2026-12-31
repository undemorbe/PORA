import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';
import 'package:pora/core/features/lists/domain/list_entry.dart';
import 'package:pora/core/internal/logging/logger.dart';
import 'package:pora/core/internal/notifications/shopping_trip_service.dart';
import 'package:pora/core/internal/router/app_router.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/router/guard/auth_state.dart';
import 'package:url_launcher/url_launcher.dart';

/// Роутит push-payload (`RemoteMessage.data`) и deeplink-строки в auto_route
/// или внешний браузер.
///
/// Payload contract (backend кладёт в data):
///   ```
///   {
///     "type": "urgent",           // тип события (только для UI-эмодзи/цвета)
///     "screen": "notifications",  // куда роутить
///     "deeplink": "week_menu",    // опциональный deeplink или https:// URL
///     "family-id": "...",         // опционально
///     "list-id": "...",           // требуется для screen=list
///     "entry": "add" | "shop",    // только из быстрых действий, см. ListEntry
///     "item-id": "..."            // опционально, будущее (ItemDetail)
///   }
///   ```
/// Supported `screen` / `deeplink` values:
///   - `notifications` → NotificationsRoute
///   - `predictions` / `pora` → PredictionsRoute (tab)
///   - `settings` / `profile` → SettingsRoute (tab)
///   - `families` → GroupsRoute (tab)
///   - `premium` → PremiumRoute
///   - `week_menu` → WeekMenuRoute
///   - `insights` → InsightsRoute
///   - `recipe` → RecipeImportRoute
///   - `help` → HelpRoute
///   - `friends` → FriendsRoute
///   - `list` / `list:<id>` → ListRoute(listId)
///   - `pora://<screen>` → соответствующий экран
///   - `https://...` / `http://...` → внешний браузер
class DeepLinkHandler {
  DeepLinkHandler._();
  static final DeepLinkHandler instance = DeepLinkHandler._();

  Map<String, dynamic>? _pending;
  bool _subscribedToAuth = false;

  /// Однократно подписаться на AuthState, чтобы pending раскрывался
  /// сразу после логина / готовности гвардов.
  void bindToAuth() {
    if (_subscribedToAuth) return;
    final auth = _tryGet<AuthState>();
    if (auth == null) return;
    _subscribedToAuth = true;
    auth.stream.listen((status) {
      if (status == AuthStatus.authenticated) flushPending();
    });
  }

  /// Открывает deeplink-строку (`premium`, `list:<id>`, `pora://...`, `https://...`).
  Future<void> handleDeeplink(String raw) async {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return;

    final lower = trimmed.toLowerCase();
    if (lower.startsWith('https://') || lower.startsWith('http://')) {
      final uri = Uri.tryParse(trimmed);
      if (uri != null) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      return;
    }

    var target = trimmed;
    if (lower.startsWith('pora://')) {
      target = trimmed
          .substring('pora://'.length)
          .replaceAll(RegExp(r'^/+|/+$'), '');
    }

    if (target.toLowerCase().startsWith('list:')) {
      final listId = target.substring('list:'.length).trim();
      await handle({'screen': 'list', 'list-id': listId});
      return;
    }

    await handle({'screen': target.toLowerCase()});
  }

  /// Основная точка. Вызывается из NotificationService.
  Future<void> handle(Map<String, dynamic> data) async {
    if (data.isEmpty) return;

    final rawDeeplink = data['deeplink']?.toString().trim();
    if (rawDeeplink != null &&
        rawDeeplink.isNotEmpty &&
        (rawDeeplink.toLowerCase().startsWith('https://') ||
            rawDeeplink.toLowerCase().startsWith('http://'))) {
      await handleDeeplink(rawDeeplink);
      return;
    }

    final auth = _tryGet<AuthState>();
    final router = _tryGet<AppRouter>();

    if (router == null ||
        auth == null ||
        !auth.isAuthenticated ||
        !router.stackData.any((r) => r.name == MainShellRoute.name)) {
      _pending = data;
      Logger.talker.info('DeepLink pending (router/auth not ready): $data');
      return;
    }

    await _route(router, data);
  }

  /// Вызвать после установки авторизации / готовности роутера
  /// (например из auth_store после setAuthenticated или из splash).
  Future<void> flushPending() async {
    final data = _pending;
    if (data == null) return;
    _pending = null;
    await handle(data);
  }

  Future<void> _route(AppRouter router, Map<String, dynamic> data) async {
    final screen = data['screen']?.toString();
    Logger.talker.info('DeepLink handling screen="$screen" data=$data');

    switch (screen) {
      case 'notifications':
        await router.push(const NotificationsRoute());
        return;
      case 'predictions':
      case 'pora':
        await _openTab(router, const PredictionsRoute());
        return;
      case 'settings':
      case 'profile':
        await _openTab(router, const SettingsRoute());
        return;
      case 'families':
        await _openTab(router, const GroupsRoute());
        return;
      case 'premium':
        await router.push(PremiumRoute());
        return;
      case 'week_menu':
        await router.push(const WeekMenuRoute());
        return;
      case 'insights':
        await router.push(const InsightsRoute());
        return;
      case 'recipe':
        final listId = (data['list-id'] ?? data['listId'])?.toString();
        if (listId != null && listId.isNotEmpty) {
          await router.push(RecipeImportRoute(lid: listId));
        } else {
          await _openTab(router, const GroupsRoute());
        }
        return;
      case 'help':
        await router.push(const HelpRoute());
        return;
      case 'friends':
        await router.push(const FriendsRoute());
        return;
      case 'list':
        // Контракт backend: ключ `list-id` (hyphen).
        final listId = (data['list-id'] ?? data['listId'])?.toString();
        if (listId == null || listId.isEmpty) {
          Logger.talker.warning('DeepLink screen=list without list-id');
          await router.push(const NotificationsRoute());
          return;
        }
        final entry = ListEntry.parse(data['entry']);
        // Поход по этому списку уже на экране — хватит того, что открылось
        // приложение.
        if (entry != ListEntry.add &&
            ShoppingTripService.instance.activeListId == listId) {
          return;
        }
        await router.push(ListRoute(listId: listId, entry: entry));
        return;
      default:
        Logger.talker.warning('DeepLink: unknown screen "$screen"');
        await router.push(const NotificationsRoute());
    }
  }

  /// Вкладки живут внутри MainShell — с корневого роутера их не запушить.
  Future<void> _openTab(AppRouter router, PageRouteInfo tab) =>
      router.navigate(MainShellRoute(children: [tab]));

  T? _tryGet<T extends Object>() {
    try {
      return GetIt.I.isRegistered<T>() ? GetIt.I<T>() : null;
    } catch (_) {
      return null;
    }
  }
}
