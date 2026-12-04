import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/internal/localization/localizations_for.dart';

void main() {
  test('unsupported or regional locales never throw', () {
    expect(localizationsFor('es').localeName, 'en');
    expect(localizationsFor('zh-Hans').localeName, 'zh');
    expect(localizationsFor('ru_RU').localeName, 'ru');
  });
}
