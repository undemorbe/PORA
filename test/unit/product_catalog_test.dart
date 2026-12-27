import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/add_item/domain/add_item_defaults.dart';
import 'package:pora/core/features/catalog/domain/product_catalog.dart';

void main() {
  String art(String name) => ProductCatalog.match(name).art;

  test('same product is recognised in every app language and word form', () {
    final milk = art('Молоко');
    for (final name in [
      'молока',
      'МОЛОКО 3,2%',
      'Milk',
      'Milch',
      'Lait',
      '牛奶',
    ]) {
      expect(art(name), milk, reason: name);
    }
  });

  test('product form wins over the raw ingredient', () {
    expect(art('Томатный сок'), art('Сок'));
    expect(art('Томатный сок'), isNot(art('Помидоры')));
  });

  test('unknown, empty and emoji-only names get the fallback', () {
    for (final name in ['Штуковина', '', '   ', '🎉', '123']) {
      expect(ProductCatalog.match(name), ProductCatalog.fallback, reason: name);
    }
  });

  test('every kind has a picture and a known section', () {
    for (final kind in [...ProductCatalog.kinds, ProductCatalog.fallback]) {
      expect(
        File('assets/products3d/${kind.art}.webp').existsSync(),
        isTrue,
        reason: kind.art,
      );
      expect(AddItemDefaults.sections, contains(kind.section));
    }
  });

  // ru, en, de, fr, zh
  const names = <String, List<String>>{
    'bacon': ['Бекон', 'Bacon', 'Speck', 'Lardons', '培根'],
    'brisket': [
      'Грудинка',
      'Pork belly',
      'Schweinebauch',
      'Poitrine de porc',
      '五花肉',
    ],
    'pancetta': ['Панчетта', 'Pancetta', 'Guanciale', 'Гуанчале', '意式培根'],
    'ham': ['Ветчина', 'Ham', 'Schinken', 'Jambon', '火腿'],
    'salami': ['Салями', 'Salami', 'Chorizo', 'Saucisson', '萨拉米'],
    'mince': ['Фарш', 'Ground beef', 'Hackfleisch', 'Viande hachée', '肉末'],
    'ribs': ['Рёбрышки', 'Pork ribs', 'Rippchen', 'Travers de porc', '排骨'],
    'cutlet': ['Котлеты', 'Burger', 'Frikadellen', 'Boulettes', '肉丸'],
    'kebab': ['Шашлык', 'Kebab', 'Schaschlik', 'Brochettes', '羊肉串'],
    'turkey': ['Индейка', 'Turkey', 'Putenbrust', 'Dinde', '火鸡'],
    'shrimp': ['Креветки', 'Shrimps', 'Garnelen', 'Crevettes', '虾'],
    'salmon': ['Сёмга', 'Salmon', 'Lachs', 'Saumon', '三文鱼'],
    'caviar': ['Икра', 'Caviar', 'Kaviar', 'Икру красную', '鱼子酱'],
    'corn': ['Кукуруза', 'Corn', 'Mais', 'Maïs', '玉米'],
    'eggplant': ['Баклажаны', 'Eggplant', 'Auberginen', 'Aubergine', '茄子'],
    'pumpkin': ['Тыква', 'Pumpkin', 'Kürbis', 'Potiron', '南瓜'],
    'beet': ['Свёкла', 'Beetroot', 'Rote Bete', 'Betterave', '甜菜'],
    'zucchini': ['Кабачок', 'Zucchini', 'Цукини', 'Courgettes', '西葫芦'],
    'radish': ['Редиска', 'Radish', 'Radieschen', 'Radis', '萝卜'],
    'chili': ['Перец чили', 'Chili pepper', 'Chilischoten', 'Piment', '辣椒'],
    'peas': ['Зелёный горошек', 'Peas', 'Erbsen', 'Petits pois', '豌豆'],
    'pineapple': ['Ананас', 'Pineapple', 'Ananas', 'Ананасы', '菠萝'],
    'peach': ['Персики', 'Peaches', 'Pfirsiche', 'Pêches', '桃子'],
    'mango': ['Манго', 'Mango', 'Mangos', 'Mangue', '芒果'],
    'kiwi': ['Киви', 'Kiwi', 'Kiwis', 'Kiwi vert', '猕猴桃'],
    'cherry': ['Черешня', 'Cherries', 'Kirschen', 'Cerises', '樱桃'],
    'blueberry': ['Голубика', 'Blueberries', 'Heidelbeeren', 'Myrtilles', '蓝莓'],
    'plum': ['Сливы', 'Plums', 'Pflaumen', 'Prunes', '李子'],
    'melon': ['Дыня', 'Melon', 'Honigmelone', 'Melons', '哈密瓜'],
    'pomegranate': ['Гранат', 'Pomegranate', 'Granatapfel', 'Grenade', '石榴'],
    'coconut': ['Кокос', 'Coconut', 'Kokosnuss', 'Noix de coco', '椰子'],
    'pizza': ['Пицца', 'Pizza', 'Tiefkühl Pizza', 'Pizzas', '披萨'],
    'sushi': ['Суши', 'Sushi', 'Роллы', 'Maki', '寿司'],
    'dumplings': ['Пельмени', 'Dumplings', 'Maultaschen', 'Ravioli', '饺子'],
    'cake': ['Торт', 'Cake', 'Kuchen', 'Gâteau', '蛋糕'],
    'donut': ['Пончики', 'Donuts', 'Krapfen', 'Beignets', '甜甜圈'],
    'chips': ['Чипсы', 'Crisps', 'Chips', 'Popcorn', '薯片'],
    'baguette': ['Багет', 'Baguette', 'Ciabatta', 'Чиабатта', '法棍'],
    'olives': ['Оливки', 'Olives', 'Oliven', 'Маслины', '橄榄'],
    'toothpaste': [
      'Зубная паста',
      'Toothpaste',
      'Zahnpasta',
      'Dentifrice',
      '牙膏',
    ],
    'battery': ['Батарейки', 'Batteries', 'Batterien', 'Piles', '电池'],
    'bulb': ['Лампочка', 'Light bulb', 'Glühbirne', 'Ampoule', '灯泡'],
  };
  for (final MapEntry(key: kind, value: examples) in names.entries) {
    test('$kind is recognised in every app language', () {
      expect(
        {for (final name in examples) name: art(name)},
        {for (final name in examples) name: kind},
      );
    });
  }

  test('meat, poultry and fish go to their own section', () {
    for (final name in [
      'Говядина',
      'Куриная грудка',
      'Грудинка',
      'Панчетта',
      'Сосиски',
      'Печень говяжья',
      'Рыба',
      'Креветки',
      'Rindfleisch',
    ]) {
      expect(
        ProductCatalog.match(name).section,
        AddItemDefaults.meatSection,
        reason: name,
      );
    }
  });

  test('similar words and mixed names keep the right picture', () {
    const cases = {
      // Форма важнее состава.
      'Пицца с беконом': 'pizza',
      'Чипсы с беконом': 'chips',
      'Гранатовый сок': 'juice',
      'Ананасовый сок': 'juice',
      'Оливковое масло': 'oil',
      'Olive oil': 'oil',
      'Соус чили': 'sauce',
      'Соус для шашлыка': 'sauce',
      'Фарш куриный': 'mince',
      'Шашлык из свинины': 'kebab',
      'Свиные рёбра': 'ribs',
      'Булочки для бургеров': 'croissant',
      'Burger buns': 'croissant',
      // Похожие слова.
      'Печенье': 'cookie',
      'Печень': 'meat',
      'Сливки': 'milk',
      'Нектарины': 'peach',
      'Нектар': 'juice',
      'Помидоры черри': 'tomato',
      'Cherry tomatoes': 'tomato',
      'Болгарский перец': 'pepper',
      'Кабачковая икра': 'zucchini',
      'Кукурузные хлопья': 'grain',
      'Кукурузная мука': 'flour',
      'Арбуз': 'watermelon',
      'Wassermelone': 'watermelon',
      'Куриные яйца': 'egg',
      'Тортилья': 'bread',
      'Сырокопчёная колбаса': 'salami',
      'Куриные окорочка': 'chicken',
      'Консервированная фасоль': 'can',
      // Иероглиф внутри чужого слова.
      '土豆': 'potato',
      '黄油': 'butter',
      '牛油果': 'avocado',
      '胡萝卜': 'carrot',
      '核桃': 'nuts',
      '酱油': 'sauce',
      '橄榄油': 'oil',
    };
    expect({for (final name in cases.keys) name: art(name)}, cases);
  });

  test('every picture has a Live Activity copy', () {
    for (final kind in [...ProductCatalog.kinds, ProductCatalog.fallback]) {
      final set = Directory(
        'ios/PoraLiveActivityWidget/ProductArt.xcassets/'
        'product_${kind.art}.imageset',
      );
      expect(set.existsSync(), isTrue, reason: kind.art);
    }
  });
}
