import 'package:get_it/get_it.dart';
import 'package:pora/core/features/groups/presentation/store/groups_store.dart';
import 'package:pora/core/features/lists/data/prefs/last_list_prefs.dart';
import 'package:pora/core/features/lists/domain/list_entry.dart';
import 'package:pora/core/internal/localization/l10n/generated/app_localizations.dart';
import 'package:pora/core/internal/logging/logger.dart';
import 'package:pora/core/internal/notifications/deep_link_handler.dart';
import 'package:pora/core/internal/router/guard/auth_state.dart';
import 'package:quick_actions/quick_actions.dart';

/// Быстрые действия по долгому нажатию на иконку (Android App Shortcuts и iOS
/// Home Screen Quick Actions): добавить товар, в магазин, списки, Pora-AI.
class AppShortcutsService {
  AppShortcutsService._();
  static final AppShortcutsService instance = AppShortcutsService._();

  final QuickActions _quickActions = const QuickActions();

  static const _addItem = 'action_add_item';
  static const _shop = 'action_shop';
  static const _openLists = 'action_open_lists';
  static const _openPora = 'action_open_pora';

  Future<void> init(AppLocalizations l) async {
    try {
      _quickActions.initialize(_handle);
    } catch (e, s) {
      Logger.talker.warning('AppShortcuts init failed', e, s);
    }
    await setLabels(l);
  }

  /// icon — имя ресурса: Android `res/drawable/ic_shortcut_*`, iOS —
  /// одноимённый image set в Assets.xcassets.
  Future<void> setLabels(AppLocalizations l) async {
    try {
      await _quickActions.setShortcutItems(<ShortcutItem>[
        ShortcutItem(
          type: _addItem,
          localizedTitle: l.shortcutAddItem,
          icon: 'ic_shortcut_add',
        ),
        ShortcutItem(
          type: _shop,
          localizedTitle: l.shopMode,
          icon: 'ic_shortcut_shop',
        ),
        ShortcutItem(
          type: _openLists,
          localizedTitle: l.shortcutOpenLists,
          icon: 'ic_shortcut_lists',
        ),
        ShortcutItem(
          type: _openPora,
          localizedTitle: l.shortcutOpenPora,
          icon: 'ic_shortcut_pora',
        ),
      ]);
    } catch (e, s) {
      Logger.talker.warning('AppShortcuts update failed', e, s);
    }
  }

  Future<void> _handle(String type) async {
    try {
      await DeepLinkHandler.instance.handle(await _link(type));
    } catch (e, s) {
      Logger.talker.warning('AppShortcuts action failed', e, s);
    }
  }

  static Future<Map<String, dynamic>> _link(String type) async {
    final entry = switch (type) {
      _addItem => ListEntry.add,
      _shop => ListEntry.shop,
      _ => null,
    };
    if (entry == null) {
      return {'screen': type == _openPora ? 'pora' : 'families'};
    }
    // До входа список неизвестен, а GroupsStore начал бы загрузку без токена.
    if (!GetIt.I<AuthState>().isAuthenticated) return {'screen': 'families'};
    return linkToList(
      entry,
      lastListId: await GetIt.I<LastListPrefs>().get(),
      listIds: [for (final g in GetIt.I<GroupsStore>().groups) g.list.id],
    );
  }

  /// Последний открытый список, если он ещё есть среди [listIds], иначе
  /// первый. Пустые [listIds] — списки ещё не загружены: верим последнему.
  static Map<String, dynamic> linkToList(
    ListEntry entry, {
    required String? lastListId,
    required List<String> listIds,
  }) {
    final id = listIds.isEmpty || listIds.contains(lastListId)
        ? lastListId
        : listIds.first;
    return id == null
        ? {'screen': 'families'}
        : {'screen': 'list', 'list-id': id, 'entry': entry.name};
  }
}
