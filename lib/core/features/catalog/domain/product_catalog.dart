import 'package:pora/core/features/add_item/domain/add_item_defaults.dart';

const _produce = 'Овощи и фрукты';
const _dairy = 'Молочное';
const _pantry = 'Бакалея';
const _drinks = 'Напитки';
const _bread = 'Хлеб';
const _misc = AddItemDefaults.defaultSection;

/// Вид продукта: картинка, цвет плитки и раздел магазина.
class ProductKind {
  const ProductKind({
    required this.art,
    required this.tint,
    required this.section,
    this.isForm = false,
    this.stems = '',
  });

  /// Имя файла в `assets/products3d/` без расширения.
  final String art;

  /// ARGB фона плитки.
  final int tint;

  /// Каноническое название раздела из [AddItemDefaults.sections].
  final String section;

  /// Слово называет форму продукта и важнее сырья: «томатный сок» — сок,
  /// а не помидор.
  final bool isForm;

  /// Основы слов через `|`. `=` в конце — только точное совпадение слова,
  /// пробел внутри — фраза, иероглифы ищутся как подстрока.
  final String stems;
}

/// Узнаёт продукт по названию на ru/en/de/fr/zh. Незнакомому — пакет.
abstract class ProductCatalog {
  static const fallback = ProductKind(
    art: 'bag',
    tint: 0xFFFBE0AD,
    section: _misc,
  );

  /// Сколько букв окончания допускаем после основы.
  static const _maxSuffix = 4;
  static const _cacheLimit = 500;

  static final _notLetter = RegExp(r'[^\p{L}]+', unicode: true);
  static final _han = RegExp(r'\p{Script=Han}', unicode: true);
  static final _cache = <String, ProductKind>{};

  /// Картинки и разделы, которые для незнакомых названий выбрал AI.
  static final _learned = <String, ProductKind>{};
  static final _byArt = {
    for (final kind in [...kinds, fallback]) kind.art: kind,
  };
  static final _index = <(String, ProductKind)>[
    for (final kind in kinds)
      for (final stem in kind.stems.split('|')) (stem, kind),
  ];

  static ProductKind match(String name) {
    final key = keyOf(name);
    final cached = _cache[key];
    if (cached != null) return cached;
    if (_cache.length >= _cacheLimit) _cache.clear();
    return _cache[key] = _find(key);
  }

  static String keyOf(String name) =>
      name.trim().toLowerCase().replaceAll('ё', 'е');

  /// Каталог узнаёт название сам, без подсказок сервера.
  static bool knows(String name) => _recognize(keyOf(name)) != null;

  /// Запоминает картинку и раздел для названия, которое каталог не узнаёт
  /// сам. Без известного раздела берётся раздел картинки.
  /// `false` — такой картинки в этой версии приложения нет.
  static bool learn(String key, String art, String section) {
    final kind = _byArt[art];
    if (kind == null) return false;
    final keepSection =
        section == kind.section || !AddItemDefaults.sections.contains(section);
    _learned[key] = keepSection
        ? kind
        : ProductKind(art: art, tint: kind.tint, section: section);
    _cache.remove(key);
    return true;
  }

  static ProductKind _find(String name) =>
      _recognize(name) ?? _learned[name] ?? fallback;

  static ProductKind? _recognize(String name) {
    final words = name.split(_notLetter).where((w) => w.isNotEmpty).toList();
    ProductKind? best;
    var bestScore = 0;
    for (final (stem, kind) in _index) {
      if (!_matches(stem, name, words)) continue;
      final score = stem.length + (kind.isForm ? 100 : 0);
      if (score > bestScore) {
        best = kind;
        bestScore = score;
      }
    }
    return best;
  }

  static bool _matches(String stem, String name, List<String> words) {
    if (stem.contains(' ') || _han.hasMatch(stem)) return name.contains(stem);
    if (stem.endsWith('=')) {
      return words.contains(stem.substring(0, stem.length - 1));
    }
    return words.any(
      (w) => w.startsWith(stem) && w.length - stem.length <= _maxSuffix,
    );
  }

  static const kinds = <ProductKind>[
    ProductKind(
      art: 'milk',
      tint: 0xFFBCD9FB,
      section: _dairy,
      stems: 'молок|сливк|milk|milch|lait|crème liquide|牛奶|奶',
    ),
    ProductKind(
      art: 'bottle_milk',
      tint: 0xFFCFE8BD,
      section: _dairy,
      stems: 'кефир|ряженк|айран|тан=|простокваш|buttermilk|kefir|酸牛奶',
    ),
    ProductKind(
      art: 'yogurt',
      tint: 0xFFFFD0DC,
      section: _dairy,
      isForm: true,
      stems: 'йогурт|творог|творож|сметан|сырок|yogurt|yoghurt|joghurt|quark|yaourt|yogourt|curd|sour cream|crème fraîche|酸奶',
    ),
    ProductKind(
      art: 'cheese',
      tint: 0xFFFFEC9E,
      section: _dairy,
      stems: 'сыр=|сыра=|сыру=|сыры|моцарелл|пармезан|cheese|käse|fromage|mozzarella|parmesan|feta=|фета=|奶酪|芝士',
    ),
    ProductKind(
      art: 'butter',
      tint: 0xFFBCD9FB,
      section: _dairy,
      stems: 'масло|сливочн|маргарин|butter|beurre|margarine|黄油',
    ),
    ProductKind(
      art: 'egg',
      tint: 0xFFBCD9FB,
      section: _dairy,
      stems: 'яйц|яйца|яиц|яичк|egg=|eggs=|eier|ei=|œuf|oeuf|鸡蛋|蛋',
    ),
    ProductKind(
      art: 'bread',
      tint: 0xFFF5D9B3,
      section: _bread,
      stems: 'хлеб|батон|багет|лаваш|тост|буханк|bread|baguette|toast|brot|pain=|pains=|面包',
    ),
    ProductKind(
      art: 'croissant',
      tint: 0xFFFFEC9E,
      section: _bread,
      stems: 'круассан|булочк|булк|выпечк|пирожк|croissant|bun=|buns=|brötchen|brioche|pastry|羊角',
    ),
    ProductKind(
      art: 'tomato',
      tint: 0xFFFFC9BD,
      section: _produce,
      stems: 'помидор|томат|черри|tomato|tomate|番茄|西红柿',
    ),
    ProductKind(
      art: 'cucumber',
      tint: 0xFFCFE8BD,
      section: _produce,
      stems:
          'огур|кабачк|цукини|cucumber|zucchini|gurke|concombre|courgette|黄瓜',
    ),
    ProductKind(
      art: 'potato',
      tint: 0xFFF5D9B3,
      section: _produce,
      stems: 'картофел|картош|картоф|potato|kartoffel|pomme de terre|pommes de terre|patate|土豆',
    ),
    ProductKind(
      art: 'onion',
      tint: 0xFFFBE0AD,
      section: _produce,
      stems: 'лук=|лука=|лучок|onion|zwiebel|oignon|洋葱',
    ),
    ProductKind(
      art: 'carrot',
      tint: 0xFFFBE0AD,
      section: _produce,
      stems: 'морков|carrot|karotte|möhre|carotte|胡萝卜',
    ),
    ProductKind(
      art: 'cabbage',
      tint: 0xFFCFE8BD,
      section: _produce,
      stems: 'капуст|брокколи|cabbage|broccoli|kohl|brokkoli|chou=|choux=|brocoli|白菜|卷心菜|西兰花',
    ),
    ProductKind(
      art: 'garlic',
      tint: 0xFFFFD0DC,
      section: _produce,
      stems: 'чеснок|чесноч|garlic|knoblauch|ail=|大蒜|蒜',
    ),
    ProductKind(
      art: 'pepper',
      tint: 0xFFFFC9BD,
      section: _produce,
      stems: 'перец|перц|перчик|pepper|paprika|poivron|辣椒|青椒',
    ),
    ProductKind(
      art: 'greens',
      tint: 0xFFFFEC9E,
      section: _produce,
      stems: 'зелень|укроп|петрушк|кинз|салат|шпинат|руккол|базилик|herbs|dill=|parsley|salad|lettuce|spinach|petersilie|salat|spinat|persil|salade|épinard|laitue|生菜|菠菜|香菜',
    ),
    ProductKind(
      art: 'mushroom',
      tint: 0xFFF5D9B3,
      section: _produce,
      stems: 'гриб|шампиньон|mushroom|pilz|champignon|蘑菇',
    ),
    ProductKind(
      art: 'banana',
      tint: 0xFFFFEC9E,
      section: _produce,
      stems: 'банан|banana|banane|香蕉',
    ),
    ProductKind(
      art: 'apple',
      tint: 0xFFFFD0DC,
      section: _produce,
      stems: 'яблок|яблоч|apple|apfel|äpfel|pomme|fruit|фрукт|苹果|水果',
    ),
    ProductKind(
      art: 'pear',
      tint: 0xFFFBE0AD,
      section: _produce,
      stems: 'груш|pear=|pears=|birne|poire|梨',
    ),
    ProductKind(
      art: 'orange',
      tint: 0xFFBCD9FB,
      section: _produce,
      stems: 'апельсин|мандарин|грейпфрут|orange|mandarin|tangerine|grapefruit|orangen|橙|橘',
    ),
    ProductKind(
      art: 'lemon',
      tint: 0xFFBCD9FB,
      section: _produce,
      stems: 'лимон|лайм|lemon|lime=|limes=|zitrone|limette|citron|柠檬',
    ),
    ProductKind(
      art: 'grape',
      tint: 0xFFFFD0DC,
      section: _produce,
      stems: 'виноград|изюм|grape|traube|raisin|葡萄',
    ),
    ProductKind(
      art: 'berry',
      tint: 0xFFFFC9BD,
      section: _produce,
      stems: 'клубник|малин|ягод|черник|вишн|черешн|strawberr|raspberr|berries|blueberr|cherry|cherries|beere|erdbeere|himbeere|kirsche|fraise|framboise|cerise|草莓',
    ),
    ProductKind(
      art: 'watermelon',
      tint: 0xFFCFE8BD,
      section: _produce,
      stems: 'арбуз|дын|watermelon|melon|melone|wassermelone|pastèque|西瓜',
    ),
    ProductKind(
      art: 'avocado',
      tint: 0xFFFBE0AD,
      section: _produce,
      stems: 'авокадо|avocado|avocat|牛油果',
    ),
    ProductKind(
      art: 'meat',
      tint: 0xFFFBE0AD,
      section: _misc,
      stems: 'мяс|говядин|свинин|фарш|стейк|баранин|шашлык|meat|beef|pork|steak|mince|lamb=|fleisch|hackfleisch|rind|schwein|viande|boeuf|bœuf|porc|肉',
    ),
    ProductKind(
      art: 'chicken',
      tint: 0xFFCFE8BD,
      section: _misc,
      stems: 'куриц|курин|курич|цыплен|индейк|крылышк|голен|chicken|turkey|hähnchen|huhn|pute=|poulet|dinde|鸡肉|鸡',
    ),
    ProductKind(
      art: 'fish',
      tint: 0xFFFBE0AD,
      section: _misc,
      stems: 'рыб|лосос|семг|форел|сельд|селедк|креветк|минтай|треск|fish|salmon|trout|herring|shrimp|fisch|lachs|garnele|poisson|saumon|crevette|鱼|虾',
    ),
    ProductKind(
      art: 'sausage',
      tint: 0xFFBCD9FB,
      section: _misc,
      stems: 'колбас|сосиск|сардельк|ветчин|бекон|салями|sausage|ham=|bacon|salami|wurst|würstchen|schinken|speck|saucisse|jambon|lardon|香肠|火腿',
    ),
    ProductKind(
      art: 'pasta',
      tint: 0xFFFFD0DC,
      section: _pantry,
      stems: 'макарон|паста=|пасту=|спагетти|лапш|вермишел|pasta=|spaghetti|noodle|macaroni|nudel|pâtes|pates|nouille|面条|意面',
    ),
    ProductKind(
      art: 'grain',
      tint: 0xFFFFC9BD,
      section: _pantry,
      stems: 'рис=|риса=|гречк|греч|круп|овсян|хлопь|мюсли|пшен|булгур|манк|геркулес|каш|rice|oat=|oats=|oatmeal|cereal|muesli|buckwheat|reis|haferflocken|müsli|riz=|avoine|céréales|米|燕麦',
    ),
    ProductKind(
      art: 'flour',
      tint: 0xFFFFEC9E,
      section: _pantry,
      stems:
          'мук=|мука=|муку=|муки=|дрожж|flour|yeast|mehl|hefe|farine|levure|面粉',
    ),
    ProductKind(
      art: 'sugar',
      tint: 0xFFF5D9B3,
      section: _pantry,
      stems: 'сахар|sugar|zucker|sucre|糖',
    ),
    ProductKind(
      art: 'salt',
      tint: 0xFFE0CABB,
      section: _pantry,
      stems: 'соль=|соли=|специ|припра|salt|spice|salz|gewürz|sel=|épice|盐',
    ),
    ProductKind(
      art: 'oil',
      tint: 0xFFCFE8BD,
      section: _pantry,
      isForm: true,
      stems: 'подсолнечн|оливков|растительн|oil=|olive oil|olivenöl|sonnenblumenöl|rapsöl|öl=|huile|食用油|油',
    ),
    ProductKind(
      art: 'water',
      tint: 0xFFFBE0AD,
      section: _drinks,
      stems: 'вод=|вода=|воду=|воды=|минералк|water=|wasser|mineralwasser|eau=|eaux=|水',
    ),
    ProductKind(
      art: 'juice',
      tint: 0xFFBCD9FB,
      section: _drinks,
      isForm: true,
      stems: 'сок=|сока=|соки=|соков|морс|компот|нектар|juice|saft|apfelsaft|orangensaft|jus=|smoothie|смузи|果汁',
    ),
    ProductKind(
      art: 'soda',
      tint: 0xFFFFD0DC,
      section: _drinks,
      isForm: true,
      stems: 'кола=|колу=|лимонад|газировк|пепси|спрайт|фант=|фанта=|энергетик|cola|coke|soda=|pepsi|sprite|lemonade|limonade|fanta|可乐|汽水',
    ),
    ProductKind(
      art: 'beer',
      tint: 0xFFFFC9BD,
      section: _drinks,
      stems: 'пив=|пиво=|пива=|сидр|квас|beer|cider|bier=|bière|biere|啤酒',
    ),
    ProductKind(
      art: 'wine',
      tint: 0xFFFFEC9E,
      section: _drinks,
      stems: 'вино=|вина=|шампанск|водк|коньяк|виски|wine|vodka|whisky|champagne|prosecco|wein|sekt=|vin=|vins=|葡萄酒|酒',
    ),
    ProductKind(
      art: 'tea',
      tint: 0xFFFFD0DC,
      section: _drinks,
      isForm: true,
      stems: 'чай=|чая=|чаи=|каркаде|tea=|tee=|thé=|thés=|茶',
    ),
    ProductKind(
      art: 'coffee',
      tint: 0xFFE0CABB,
      section: _drinks,
      stems: 'кофе|капучино|coffee|espresso|kaffee|café|咖啡',
    ),
    ProductKind(
      art: 'chocolate',
      tint: 0xFFE0CABB,
      section: _misc,
      isForm: true,
      stems: 'шоколад|какао|нутелл|chocolate|cocoa|schokolade|kakao|nutella|chocolat|巧克力',
    ),
    ProductKind(
      art: 'cookie',
      tint: 0xFFCFE8BD,
      section: _misc,
      isForm: true,
      stems: 'печень|вафл|пряник|торт|кекс|пирожн|cookie|biscuit|cake=|waffle|keks|kuchen|torte|gâteau|gaufre|饼干|蛋糕',
    ),
    ProductKind(
      art: 'candy',
      tint: 0xFFFBE0AD,
      section: _misc,
      isForm: true,
      stems: 'конфет|леденц|мармелад|зефир|жвачк|candy|candies|sweets|marshmallow|gum=|bonbon|süßigkeit|糖果',
    ),
    ProductKind(
      art: 'icecream',
      tint: 0xFFBCD9FB,
      section: _misc,
      isForm: true,
      stems: 'морожен|пломбир|эскимо|ice cream|icecream|eis=|eiscreme|glace=|glaces=|冰淇淋',
    ),
    ProductKind(
      art: 'can',
      tint: 0xFFFFD0DC,
      section: _pantry,
      isForm: true,
      stems: 'консерв|тушенк|сгущ|кукуруз|горошек|фасол|оливк|маслин|тунец|тунца|шпрот|нут=|чечевиц|canned|beans|corn=|peas=|tuna|olives|lentil|dose=|bohne|mais=|erbse|thunfisch|oliven|haricot|maïs|thon=|petits pois|罐头|豆',
    ),
    ProductKind(
      art: 'sauce',
      tint: 0xFFFBE0AD,
      section: _pantry,
      isForm: true,
      stems: 'кетчуп|майонез|соус|горчиц|томатная паста|томатную пасту|ketchup|mayo|sauce|mustard|tomato paste|senf=|soße|moutarde|酱',
    ),
    ProductKind(
      art: 'honey',
      tint: 0xFFFFEC9E,
      section: _pantry,
      stems:
          'мед=|меда=|варень|джем|honey|jam=|honig|marmelade|miel|confiture|蜂蜜',
    ),
    ProductKind(
      art: 'nuts',
      tint: 0xFFFFD0DC,
      section: _pantry,
      stems: 'орех|орешк|миндал|фисташк|арахис|кешью|семечк|чипс|сухарик|nut=|nuts=|almond|peanut|pistachio|chips|crisps|nüsse|mandel|erdnuss|noix|amande|坚果|薯片',
    ),
    ProductKind(
      art: 'frozen',
      tint: 0xFFFBE0AD,
      section: _misc,
      isForm: true,
      stems: 'заморож|пельмен|вареник|лед=|пицц|наггетс|frozen|dumpling|ice=|pizza|nugget|tiefkühl|surgelé|饺子|冷冻',
    ),
    ProductKind(
      art: 'paper',
      tint: 0xFFFBE0AD,
      section: _misc,
      isForm: true,
      stems: 'туалетн|салфетк|бумаг|полотенц|пакеты|подгузник|памперс|paper|napkin|tissue|diaper|papier|toilettenpapier|taschentücher|windel|serviette|mouchoir|couche|纸',
    ),
    ProductKind(
      art: 'soap',
      tint: 0xFFE0CABB,
      section: _misc,
      isForm: true,
      stems: 'мыло=|мыла=|шампун|гель=|зубн|кондиционер|крем=|дезодорант|soap|shampoo|toothpaste|shower gel|lotion|seife|duschgel|zahnpasta|savon|shampoing|dentifrice|肥皂|洗发|牙膏|沐浴',
    ),
    ProductKind(
      art: 'detergent',
      tint: 0xFFCFE8BD,
      section: _misc,
      isForm: true,
      stems: 'порошок|стиральн|отбеливател|доместос|фейри|моющ|средство|губк|detergent|cleaner|bleach|sponge|waschmittel|spülmittel|lessive|nettoyant|éponge|洗衣|洗洁',
    ),
    ProductKind(
      art: 'pet',
      tint: 0xFFFFEC9E,
      section: _misc,
      isForm: true,
      stems: 'корм=|корма=|кошач|собач|наполнител|pet food|dog food|cat food|litter|katzenfutter|hundefutter|katzenstreu|croquettes|litière|猫粮|狗粮',
    ),
  ];
}
