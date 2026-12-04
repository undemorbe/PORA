import 'dart:async';

import 'package:home_widget/home_widget.dart';
import 'package:pora/core/internal/notifications/deep_link_handler.dart';
import 'package:pora/core/internal/platform/home_widget_service.dart';

/// Тапы по виджету домашнего экрана → навигация.
/// `pora://widget?list-id=<uuid>` — список, без id — экран списков.
class HomeWidgetLinks {
  HomeWidgetLinks._();
  static final HomeWidgetLinks instance = HomeWidgetLinks._();

  static final _uuid = RegExp(
    r'^[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}$',
  );

  // Живёт весь lifecycle приложения.
  // ignore: cancel_subscriptions
  StreamSubscription<Uri?>? _sub;

  Future<void> init() async {
    if (!HomeWidgetService.isSupported) return;
    await HomeWidget.setAppGroupId(HomeWidgetService.appGroupId);
    _sub ??= HomeWidget.widgetClicked.listen(_open);
    _open(await HomeWidget.initiallyLaunchedFromHomeWidget());
  }

  void _open(Uri? uri) {
    final link = parse(uri);
    if (link != null) unawaited(DeepLinkHandler.instance.handle(link));
  }

  /// Схему `pora://` может открыть любое приложение или сайт, а id попадает в
  /// путь API-запроса — принимаем только UUID.
  static Map<String, dynamic>? parse(Uri? uri) {
    if (uri == null || uri.scheme != 'pora' || uri.host != 'widget') {
      return null;
    }
    final id = uri.queryParameters['list-id'];
    return id != null && _uuid.hasMatch(id)
        ? {'screen': 'list', 'list-id': id}
        : {'screen': 'families'};
  }
}
