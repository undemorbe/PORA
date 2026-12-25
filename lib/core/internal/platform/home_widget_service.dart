import 'dart:convert';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb, visibleForTesting;
import 'package:home_widget/home_widget.dart';
import 'package:pora/core/features/groups/domain/entity/group.dart';
import 'package:pora/core/internal/logging/logger.dart';

/// Виджеты домашнего экрана (Android AppWidget + iOS WidgetKit). Dart отдаёт
/// готовый снапшот с локализованными строками, натив только рисует.
class HomeWidgetService {
  HomeWidgetService._();
  static final HomeWidgetService instance = HomeWidgetService._();

  /// App Group: общее хранилище Runner и widget-extension на iOS.
  static const appGroupId = 'group.com.boris.pora';

  /// Ключ снапшота, который читают PoraWidgetProvider.kt и PoraHomeWidget.swift.
  static const storageKey = 'pora_widget';
  static const _androidProvider = 'PoraWidgetProvider';
  static const _iosKind = 'PoraHomeWidget';
  static const _maxLists = 4;

  /// С запасом: отмеченное в виджете натив убирает сам, без приложения.
  static const _maxItems = 12;

  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// [emptyLabel] — локализованный текст виджета без списков.
  Future<void> update({
    required List<GroupEntity> groups,
    required String emptyLabel,
  }) => _push(encode(groups: groups, emptyLabel: emptyLabel));

  /// Стирает данные (logout): чужие списки не остаются на домашнем экране.
  Future<void> clear() => _push(null);

  @visibleForTesting
  static String encode({
    required List<GroupEntity> groups,
    required String emptyLabel,
  }) => jsonEncode({
    'empty': emptyLabel,
    'lists': [for (final g in groups.take(_maxLists)) _list(g)],
  });

  /// Некупленные товары, срочные — первыми; `left` — сколько их всего.
  static Map<String, dynamic> _list(GroupEntity g) {
    final items = [
      for (final s in g.list.sections) ...s.items.where((i) => !i.checked),
    ];
    final urgentFirst = [
      ...items.where((i) => i.urgent),
      ...items.where((i) => !i.urgent),
    ];
    return {
      'id': g.list.id,
      'name': g.list.name,
      'left': items.length,
      'products': [
        for (final i in urgentFirst.take(_maxItems))
          {'id': i.id, 'name': i.name},
      ],
    };
  }

  Future<void> _push(String? data) async {
    if (!isSupported) return;
    try {
      await HomeWidget.setAppGroupId(appGroupId);
      await HomeWidget.saveWidgetData<String>(storageKey, data);
      await HomeWidget.updateWidget(
        androidName: _androidProvider,
        iOSName: _iosKind,
      );
    } catch (e, s) {
      Logger.talker.warning('HomeWidget update failed', e, s);
    }
  }
}
