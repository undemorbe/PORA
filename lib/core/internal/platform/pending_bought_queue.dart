import 'dart:async';

import 'package:flutter/services.dart' show MethodChannel;
import 'package:home_widget/home_widget.dart';
import 'package:pora/core/internal/logging/logger.dart';
import 'package:pora/core/internal/platform/home_widget_service.dart';

/// Товары, отмеченные «Куплено» вне приложения: виджет, кнопка уведомления
/// (фоновый изолят) или iOS Live Activity. DI и токенов там нет, поэтому id
/// копятся в общем нативном хранилище, а приложение разбирает очередь на
/// старте, при возврате из фона и по сигналу натива, если ещё работает.
class PendingBoughtQueue {
  PendingBoughtQueue._();
  static final PendingBoughtQueue instance = PendingBoughtQueue._();

  /// Ключ и формат (id через `\n`) общие с `PendingBought.swift` и `PendingBought.kt`.
  static const storageKey = 'pora_pending_bought';

  /// Натив зовёт `changed`, когда в очереди что-то появилось.
  static const _channel = MethodChannel('pora/pending_bought');

  bool _draining = false;

  /// Сигнал пришёл посреди разбора: пройти очередь ещё раз.
  bool _again = false;
  final _applied = StreamController<String>.broadcast();

  /// Id товаров, отметка которых принята: открытым экранам пора обновиться.
  Stream<String> get applied => _applied.stream;

  void onNativeChange(Future<void> Function() drain) =>
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'changed') await drain();
      });

  Future<void> add(String itemId) async {
    final ids = await _read();
    if (!ids.contains(itemId)) await _write([...ids, itemId]);
  }

  /// [markBought] возвращает `true`, если отметка принята (или окончательно
  /// отклонена) и id можно убрать; `false` — повторить в следующий раз.
  Future<void> drain(Future<bool> Function(String itemId) markBought) async {
    if (!HomeWidgetService.isSupported) return;
    if (_draining) {
      _again = true;
      return;
    }
    _draining = true;
    try {
      do {
        _again = false;
        await _drainOnce(markBought);
      } while (_again);
    } catch (e, s) {
      Logger.talker.warning('Pending bought drain failed', e, s);
    } finally {
      _draining = false;
    }
  }

  Future<void> _drainOnce(Future<bool> Function(String) markBought) async {
    for (final id in await _read()) {
      if (!await markBought(id)) continue;
      // Перечитываем: за время запроса натив мог добавить новые id.
      await _write((await _read())..remove(id));
      _applied.add(id);
    }
  }

  Future<void> clear() async {
    if (!HomeWidgetService.isSupported) return;
    try {
      await _write(const []);
    } catch (e, s) {
      Logger.talker.warning('Pending bought clear failed', e, s);
    }
  }

  Future<List<String>> _read() async {
    await HomeWidget.setAppGroupId(HomeWidgetService.appGroupId);
    final raw = await HomeWidget.getWidgetData<String>(storageKey);
    return (raw ?? '').split('\n').where((id) => id.isNotEmpty).toList();
  }

  Future<void> _write(List<String> ids) async {
    await HomeWidget.setAppGroupId(HomeWidgetService.appGroupId);
    await HomeWidget.saveWidgetData<String>(
      storageKey,
      ids.isEmpty ? null : ids.join('\n'),
    );
  }
}
