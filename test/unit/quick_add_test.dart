import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/add_item/domain/quick_add.dart';

void main() {
  (String, int, String) one(String input) {
    final item = QuickAdd.parse(input).single;
    return (item.name, item.quantity, item.unit);
  }

  test('plain name is one piece', () {
    expect(one('хлеб'), ('Хлеб', 1, 'шт'));
  });

  test('quantity and unit, before or after the name', () {
    expect(one('Молоко 2 л'), ('Молоко', 2, 'л'));
    expect(one('2 л молока'), ('Молока', 2, 'л'));
    expect(one('яйца 10шт'), ('Яйца', 10, 'шт'));
    expect(one('milk 2 l'), ('Milk', 2, 'л'));
    expect(one('бананы x3'), ('Бананы', 3, 'шт'));
  });

  test('fractions become smaller whole units', () {
    expect(one('сыр 0,5 кг'), ('Сыр', 500, 'г'));
    expect(one('вода 1.5 л'), ('Вода', 1500, 'мл'));
  });

  test('a comma separates items but not decimals', () {
    final names = QuickAdd.parse('молоко 2 л, сыр 0,5 кг\nхлеб;').map((i) {
      return '${i.name} ${i.quantity} ${i.unit}';
    });
    expect(names, ['Молоко 2 л', 'Сыр 500 г', 'Хлеб 1 шт']);
  });

  test('numbers inside a name stay in the name', () {
    expect(one('7up').$1, '7up');
    expect(one('Молоко 0 л').$2, 1);
  });

  test('empty input and separators give nothing', () {
    expect(QuickAdd.parse(' , ;\n '), isEmpty);
  });

  test('pasted wall of text is limited', () {
    final many = List.generate(100, (i) => 'товар').join('\n');
    expect(QuickAdd.parse(many), hasLength(QuickAdd.maxItems));
    expect(one('я' * 500).$1.length, QuickAdd.maxNameLength);
    expect(one('🥛' * 500).$1.runes.length, QuickAdd.maxNameLength);
  });
}
