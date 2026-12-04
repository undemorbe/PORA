import 'package:home_widget/home_widget.dart';
import 'package:pora/core/internal/logging/logger.dart';
import 'package:pora/core/internal/platform/home_widget_service.dart';

/// Товары, отмеченные «Куплено» вне приложения: кнопка уведомления (фоновый
/// изолят) или iOS Live Activity (`MarkBoughtIntent.swift`). DI и токенов там
/// нет, поэтому id копятся в общем нативном хранилище, а приложение разбирает
/// очередь на старте и при возврате из фона.
class PendingBoughtQueue {
  PendingBoughtQueue._();
  static final PendingBoughtQueue instance = PendingBoughtQueue._();

  /// Ключ и формат (id через `\n`) общие с `MarkBoughtIntent.swift`.
  static const storageKey = 'pora_pending_bought';

  bool _draining = false;

  Future<void> add(String itemId) async {
    final ids = await _read();
    if (!ids.contains(itemId)) await _write([...ids, itemId]);
  }

  /// [markBought] возвращает `true`, если отметка принята (или окончательно
  /// отклонена) и id можно убрать; `false` — повторить в следующий раз.
  Future<void> drain(Future<bool> Function(String itemId) markBought) async {
    if (_draining || !HomeWidgetService.isSupported) return;
    _draining = true;
    try {
      for (final id in await _read()) {
        if (!await markBought(id)) continue;
        // Перечитываем: за время запроса натив мог добавить новые id.
        await _write((await _read())..remove(id));
      }
    } catch (e, s) {
      Logger.talker.warning('Pending bought drain failed', e, s);
    } finally {
      _draining = false;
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
