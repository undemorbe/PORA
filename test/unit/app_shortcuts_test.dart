import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/lists/domain/list_entry.dart';
import 'package:pora/core/internal/localization/localizations_for.dart';
import 'package:pora/core/internal/platform/app_shortcuts_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Map<String, dynamic> link(String? last, List<String> ids) =>
      AppShortcutsService.linkToList(
        ListEntry.add,
        lastListId: last,
        listIds: ids,
      );

  test('opens the last used list', () {
    expect(link('b', ['a', 'b']), {
      'screen': 'list',
      'list-id': 'b',
      'entry': 'add',
    });
  });

  test('a deleted last list falls back to the first one', () {
    expect(link('gone', ['a', 'b'])['list-id'], 'a');
    expect(link(null, ['a'])['list-id'], 'a');
  });

  test('before lists are loaded the last one is trusted', () {
    expect(link('b', [])['list-id'], 'b');
    expect(link(null, []), {'screen': 'families'});
  });

  test('entry names round-trip, garbage is ignored', () {
    for (final e in ListEntry.values) {
      expect(ListEntry.parse(e.name), e);
    }
    expect(ListEntry.parse('x'), isNull);
    expect(ListEntry.parse(null), isNull);
    expect(ListEntry.parse(1), isNull);
  });

  test('every locale labels the shortcuts, a missing plugin is survived', () {
    for (final code in ['de', 'en', 'fr', 'ru', 'zh']) {
      final l = localizationsFor(code);
      expect(
        [
          l.shortcutAddItem,
          l.shopMode,
          l.shortcutOpenLists,
          l.shortcutOpenPora,
        ],
        everyElement(isNotEmpty),
        reason: code,
      );
    }
    // Нет нативной стороны — сервис не должен ронять приложение.
    expect(
      AppShortcutsService.instance.setLabels(localizationsFor('en')),
      completes,
    );
  });
}
