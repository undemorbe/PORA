import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/lists/data/models/lists/list_model.dart';
import 'package:pora/core/internal/app/app.dart';

void main() {
  const urgent = {'id': '1', 'name': 'Сыр', 'urgent': true, 'checked': false};
  const plain = {'id': '2', 'name': 'Хлеб', 'urgent': false, 'checked': false};
  const overview = {
    'id': 'l',
    'name': 'Продукты',
    'sections': [
      {
        'name': 'Молочка',
        'items': [urgent],
      },
    ],
  };

  List<String> names(ListModel list) => [
    for (final s in list.sections)
      for (final p in s.items) p.name,
  ];

  test('overview uses all items, not only urgent sections', () {
    final list = ListModel.fromJson({
      ...overview,
      'items': [urgent, plain],
    });
    expect(names(list), ['Сыр', 'Хлеб']);
    // Снапшот для офлайна хранит то же самое.
    expect(names(ListModel.fromJson(list.toJson())), ['Сыр', 'Хлеб']);
  });

  test('full list and old server: sections', () {
    expect(names(ListModel.fromJson(overview)), ['Сыр']);
  });

  test('status bar icons contrast with the theme', () {
    final light = statusBarStyle(Brightness.light);
    final dark = statusBarStyle(Brightness.dark);

    expect(light.statusBarIconBrightness, Brightness.dark);
    expect(light.systemNavigationBarIconBrightness, Brightness.dark);
    expect(light.statusBarColor, isNull);
    expect(light.systemNavigationBarColor, isNull);
    expect(light.systemNavigationBarContrastEnforced, isFalse);

    expect(dark.statusBarIconBrightness, Brightness.light);
    expect(dark.systemNavigationBarIconBrightness, Brightness.light);
    expect(dark.statusBarColor, isNull);
    expect(dark.systemNavigationBarColor, isNull);
    expect(dark.systemNavigationBarContrastEnforced, isFalse);
  });
}
