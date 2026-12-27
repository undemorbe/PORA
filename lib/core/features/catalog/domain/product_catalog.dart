import 'package:pora/core/features/add_item/domain/add_item_defaults.dart';

const _produce = 'Овощи и фрукты';
const _dairy = 'Молочное';
const _meat = AddItemDefaults.meatSection;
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
      stems: 'молок|сливк|milk|milch|lait|crème liquide|牛奶|奶|кокосовое молоко|coconut milk|kokosmilch|lait de coco',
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
      stems: 'яйц|яйца|яиц|яичк|egg=|eggs=|eier|ei=|œuf|oeuf|鸡蛋|蛋|куриные яйца|яйца куриные|яйцо куриное|куриных яиц',
    ),
    ProductKind(
      art: 'bread',
      tint: 0xFFF5D9B3,
      section: _bread,
      stems: 'хлеб|батон|лаваш|тост|буханк|bread|toast|brot|pain=|pains=|面包|тортиль|лепешк|tortilla',
    ),
    ProductKind(
      art: 'baguette',
      tint: 0xFFCFE8BD,
      section: _bread,
      stems: 'багет|чиабатт|baguette|ciabatta|法棍',
    ),
    ProductKind(
      art: 'croissant',
      tint: 0xFFFFEC9E,
      section: _bread,
      stems: 'круассан|булочк|булк|выпечк|пирожк|croissant|bun=|buns=|brötchen|brioche|pastry|羊角|burger bun',
    ),
    ProductKind(
      art: 'donut',
      tint: 0xFFBCD9FB,
      section: _bread,
      isForm: true,
      stems:
          'пончик|донат=|донаты=|donut|doughnut|krapfen|berliner=|beignet|甜甜圈',
    ),
    ProductKind(
      art: 'tomato',
      tint: 0xFFFFC9BD,
      section: _produce,
      stems: 'помидор|томат|черри|tomato|tomate|番茄|西红柿|kirschtomate',
    ),
    ProductKind(
      art: 'cucumber',
      tint: 0xFFCFE8BD,
      section: _produce,
      stems: 'огур|cucumber|gurke|concombre|黄瓜',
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
      stems: 'капуст|cabbage|kohl|chou=|choux=|白菜|卷心菜',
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
      stems: 'перец|перц|перчик|pepper|paprika|poivron|青椒|甜椒|彩椒',
    ),
    ProductKind(
      art: 'greens',
      tint: 0xFFFFEC9E,
      section: _produce,
      stems: 'зелень|укроп|петрушк|кинз|салат|шпинат|руккол|базилик|herbs|dill=|parsley|salad|lettuce|spinach|petersilie|salat|spinat|persil|salade|épinard|laitue|生菜|菠菜|香菜|брокколи|broccoli|brokkoli|brocoli|西兰花',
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
      stems: 'клубник|малин|ягод|strawberr|raspberr|berries|beere|erdbeere|himbeere|fraise|framboise|草莓|смородин|ежевик|крыжовник|клюкв|брусник|johannisbeere|brombeere',
    ),
    ProductKind(
      art: 'watermelon',
      tint: 0xFFCFE8BD,
      section: _produce,
      stems: 'арбуз|watermelon|wassermelone|pastèque|西瓜',
    ),
    ProductKind(
      art: 'avocado',
      tint: 0xFFFBE0AD,
      section: _produce,
      stems: 'авокадо|avocado|avocat|牛油果',
    ),
    ProductKind(
      art: 'corn',
      tint: 0xFFCFE8BD,
      section: _produce,
      stems: 'кукуруз|corn=|sweetcorn|mais=|maïs|玉米',
    ),
    ProductKind(
      art: 'eggplant',
      tint: 0xFFFFEC9E,
      section: _produce,
      stems: 'баклажан|eggplant|aubergine|茄子',
    ),
    ProductKind(
      art: 'zucchini',
      tint: 0xFFFFD0DC,
      section: _produce,
      stems: 'кабачк|кабачок|цукини|zucchini|courgette|西葫芦',
    ),
    ProductKind(
      art: 'pumpkin',
      tint: 0xFFBCD9FB,
      section: _produce,
      stems: 'тыкв|pumpkin|kürbis|butternut|potiron|citrouille|courge=|courges=|南瓜',
    ),
    ProductKind(
      art: 'beet',
      tint: 0xFFCFE8BD,
      section: _produce,
      stems: 'свекл|свеколь|beet=|beets=|beetroot|rote bete|rote beete|betterave|甜菜',
    ),
    ProductKind(
      art: 'radish',
      tint: 0xFFCFE8BD,
      section: _produce,
      stems: 'редис|редьк|дайкон|radish|radieschen|rettich|radis=|daikon|萝卜',
    ),
    ProductKind(
      art: 'chili',
      tint: 0xFFFFEC9E,
      section: _produce,
      stems: 'чили=|перец чили|острый перец|перец острый|халапеньо|chili|chilli|chili pepper|chilli pepper|chilischote|jalape|piment|辣椒',
    ),
    ProductKind(
      art: 'pineapple',
      tint: 0xFFBCD9FB,
      section: _produce,
      stems: 'ананас|pineapple|ananas|菠萝|凤梨',
    ),
    ProductKind(
      art: 'peach',
      tint: 0xFFCFE8BD,
      section: _produce,
      stems: 'персик|нектарин|абрикос|peach|nectarin|apricot|pfirsich|nektarine|aprikose|pêche=|pêches=|abricot|桃',
    ),
    ProductKind(
      art: 'mango',
      tint: 0xFFBCD9FB,
      section: _produce,
      stems: 'манго=|манговы|mango=|mangos=|mangoes=|mangue|芒果',
    ),
    ProductKind(
      art: 'kiwi',
      tint: 0xFFFFEC9E,
      section: _produce,
      stems: 'киви=|kiwi|猕猴桃|奇异果',
    ),
    ProductKind(
      art: 'cherry',
      tint: 0xFFCFE8BD,
      section: _produce,
      stems: 'вишн|черешн|cherry|cherries|kirsche|cerise|griotte|樱桃|车厘子',
    ),
    ProductKind(
      art: 'blueberry',
      tint: 0xFFFFEC9E,
      section: _produce,
      stems:
          'черник|голубик|blueberr|bilberr|heidelbeere|blaubeere|myrtille|蓝莓',
    ),
    ProductKind(
      art: 'plum',
      tint: 0xFFFFEC9E,
      section: _produce,
      stems: 'слив=|слива=|сливу=|сливы=|чернослив|алыч|plum|prune|pflaume|zwetschge|李子',
    ),
    ProductKind(
      art: 'melon',
      tint: 0xFFFFC9BD,
      section: _produce,
      stems: 'дын|melon|melone|honigmelone|哈密瓜|甜瓜',
    ),
    ProductKind(
      art: 'pomegranate',
      tint: 0xFFCFE8BD,
      section: _produce,
      stems: 'гранат|pomegranate|granatapfel|granatäpfel|grenade|石榴',
    ),
    ProductKind(
      art: 'coconut',
      tint: 0xFFBCD9FB,
      section: _produce,
      stems: 'кокос|coconut|kokos|noix de coco|coco=|椰子',
    ),
    ProductKind(
      art: 'mince',
      tint: 0xFFCFE8BD,
      section: _meat,
      isForm: true,
      stems: 'фарш|mince=|minced|ground beef|ground pork|ground meat|ground turkey|ground chicken|hackfleisch|gehacktes|viande hachée|steak haché|肉末|肉馅|绞肉',
    ),
    ProductKind(
      art: 'ribs',
      tint: 0xFFBCD9FB,
      section: _meat,
      isForm: true,
      stems: 'ребра=|ребро=|ребер=|ребрышк|ribs=|spareribs|rippchen|travers de porc|排骨',
    ),
    ProductKind(
      art: 'cutlet',
      tint: 0xFFCFE8BD,
      section: _meat,
      stems: 'котлет|тефтел|фрикадел|бургер|cutlet|burger|hamburger|cheeseburger|meatball|patties|frikadelle|boulette|肉丸|汉堡',
    ),
    ProductKind(
      art: 'kebab',
      tint: 0xFFFFEC9E,
      section: _meat,
      stems: 'шашлык|кебаб|шаурм|шаверм|kebab|shashlik|schaschlik|döner|brochette|skewer|肉串',
    ),
    ProductKind(
      art: 'brisket',
      tint: 0xFFCFE8BD,
      section: _meat,
      stems: 'грудинк|brisket|pork belly|schweinebauch|bauchfleisch|poitrine de porc|poitrine fumée|五花肉|牛腩',
    ),
    ProductKind(
      art: 'pancetta',
      tint: 0xFFBCD9FB,
      section: _meat,
      stems: 'панчетт|гуанчал|pancetta|guanciale|意式培根',
    ),
    ProductKind(
      art: 'bacon',
      tint: 0xFFFFEC9E,
      section: _meat,
      stems: 'бекон|bacon|speck|lardon|培根',
    ),
    ProductKind(
      art: 'turkey',
      tint: 0xFFFFD0DC,
      section: _meat,
      stems:
          'индейк|индюш|turkey|pute=|putenbrust|putenfleisch|truthahn|dinde|火鸡',
    ),
    ProductKind(
      art: 'sushi',
      tint: 0xFFFFC9BD,
      section: _misc,
      stems: 'суши=|суши с|роллы=|роллов=|sushi|maki=|寿司',
    ),
    ProductKind(
      art: 'shrimp',
      tint: 0xFFBCD9FB,
      section: _meat,
      stems: 'креветк|креветоч|shrimp|prawn|garnele|scampi|crevette|虾',
    ),
    ProductKind(
      art: 'salmon',
      tint: 0xFFCFE8BD,
      section: _meat,
      stems: 'лосос|семг|форел|salmon|trout|lachs|räucherlachs|forelle|saumon|truite|三文鱼',
    ),
    ProductKind(
      art: 'caviar',
      tint: 0xFFBCD9FB,
      section: _meat,
      stems: 'икра=|икру=|икры=|caviar|kaviar|鱼子酱',
    ),
    ProductKind(
      art: 'meat',
      tint: 0xFFFBE0AD,
      section: _meat,
      stems: 'мяс|говядин|свинин|стейк|баранин|meat|beef|pork|steak|lamb=|fleisch|rind|schwein|viande|boeuf|bœuf|porc|肉|свин|говяж|телятин|печень|печени=|печенк|veal|liver=|rindfleisch|schweinefleisch|kalb|veau=|foie=',
    ),
    ProductKind(
      art: 'chicken',
      tint: 0xFFCFE8BD,
      section: _meat,
      stems: 'куриц|курин|курич|цыплен|крылышк|голен|chicken|hähnchen|huhn|poulet|鸡肉|鸡|грудка=|грудку=|грудки=|утка=|утку=|утин|duck=|ente=|canard|poitrine de poulet|鸭',
    ),
    ProductKind(
      art: 'fish',
      tint: 0xFFFBE0AD,
      section: _meat,
      stems: 'рыб|сельд|селедк|минтай|треск|fish|herring|fisch|poisson|鱼|скумбри|кальмар|краб|мидии=|mackerel|squid|crab=|mussel',
    ),
    ProductKind(
      art: 'sausage',
      tint: 0xFFBCD9FB,
      section: _meat,
      stems: 'колбас|сосиск|сардельк|sausage|wurst|würstchen|saucisse|香肠|bratwurst',
    ),
    ProductKind(
      art: 'ham',
      tint: 0xFFCFE8BD,
      section: _meat,
      stems: 'ветчин|буженин|хамон|прошутто|ham=|prosciutto|schinken|jambon|火腿',
    ),
    ProductKind(
      art: 'salami',
      tint: 0xFFFFEC9E,
      section: _meat,
      stems: 'салями|сервелат|чоризо|пепперони|сырокопченая колбаса|колбаса сырокопченая|salami|chorizo|pepperoni|saucisson|cervelat|萨拉米|腊肠',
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
      stems: 'рис=|риса=|гречк|греч|круп|овсян|хлопь|мюсли|пшен|булгур|манк|геркулес|каш|rice|oat=|oats=|oatmeal|cereal|muesli|buckwheat|reis|haferflocken|müsli|riz=|avoine|céréales|米|燕麦|рис для|кукурузные хлопья|кукурузная крупа|cornflakes|corn flakes',
    ),
    ProductKind(
      art: 'flour',
      tint: 0xFFFFEC9E,
      section: _pantry,
      stems: 'мук=|мука=|муку=|муки=|дрожж|flour|yeast|mehl|hefe|farine|levure|面粉|кукурузная мука|кукурузную муку|кукурузной муки|corn flour|cornflour',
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
      stems: 'соль=|соли=|специ|припра|salt|spice|salz|gewürz|sel=|épice|盐|перец горошком|черный перец|перец черный|молотый перец|перец молотый|black pepper|pfeffer|poivre=',
    ),
    ProductKind(
      art: 'oil',
      tint: 0xFFCFE8BD,
      section: _pantry,
      isForm: true,
      stems: 'подсолнечн|оливков|растительн|oil=|olive oil|olivenöl|sonnenblumenöl|rapsöl|öl=|huile|食用油|кукурузное масло|кокосовое масло|тыквенное масло|kokosöl|橄榄油|植物油|花生油|玉米油|菜籽油|葵花籽油|香油',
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
      stems: 'сок=|сока=|соки=|соков|морс|компот|juice|saft|apfelsaft|orangensaft|jus=|smoothie|смузи|果汁|нектар=|нектара=',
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
      stems: 'вафл|пряник|cookie|biscuit|waffle|keks|gaufre|饼干|печенье|печенья|печеньк',
    ),
    ProductKind(
      art: 'cake',
      tint: 0xFFBCD9FB,
      section: _misc,
      isForm: true,
      stems: 'торт=|торта=|торты=|тортик|кекс|пирожн|чизкейк|маффин|шоколадный торт|шоколадный кекс|cake=|cakes=|cheesecake|cupcake|muffin|chocolate cake|kuchen|apfelkuchen|torte|gâteau|蛋糕',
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
      stems: 'консерв|тушенк|сгущ|фасол|тунец|тунца|шпрот|нут=|чечевиц|canned|beans|tuna|lentil|dose=|bohne|thunfisch|haricot|thon=|罐头|豆类|豆子|红豆|黑豆|绿豆|黄豆|扁豆|芸豆|鹰嘴豆',
    ),
    ProductKind(
      art: 'peas',
      tint: 0xFFFFEC9E,
      section: _pantry,
      stems: 'горошек|горошк|peas=|pea=|erbse|petits pois|豌豆',
    ),
    ProductKind(
      art: 'olives',
      tint: 0xFFFFD0DC,
      section: _pantry,
      stems: 'оливк|маслин|olive=|olives=|oliven=|橄榄',
    ),
    ProductKind(
      art: 'sauce',
      tint: 0xFFFBE0AD,
      section: _pantry,
      isForm: true,
      stems: 'кетчуп|майонез|соус|горчиц|томатная паста|томатную пасту|ketchup|mayo|sauce|mustard|tomato paste|senf=|soße|moutarde|酱油|番茄酱|辣椒酱|沙拉酱|蛋黄酱|芝麻酱|花生酱|豆瓣酱|甜面酱|酱料',
    ),
    ProductKind(
      art: 'honey',
      tint: 0xFFFFEC9E,
      section: _pantry,
      stems: 'мед=|меда=|варень|джем|honey|jam=|honig|marmelade|miel|confiture|蜂蜜|果酱',
    ),
    ProductKind(
      art: 'nuts',
      tint: 0xFFFFD0DC,
      section: _pantry,
      stems: 'орех|орешк|миндал|фисташк|арахис|кешью|семечк|nut=|nuts=|almond|peanut|pistachio|nüsse|mandel|erdnuss|noix|amande|坚果|pumpkin seed|kürbiskern|核桃',
    ),
    ProductKind(
      art: 'chips',
      tint: 0xFFBCD9FB,
      section: _pantry,
      isForm: true,
      stems: 'чипс|попкорн|начос|сухарик|chips=|crisps|popcorn|nachos|薯片|爆米花',
    ),
    ProductKind(
      art: 'frozen',
      tint: 0xFFFBE0AD,
      section: _misc,
      isForm: true,
      stems: 'заморож|лед=|наггетс|frozen|ice=|nugget|tiefkühl|surgelé|冷冻',
    ),
    ProductKind(
      art: 'pizza',
      tint: 0xFFCFE8BD,
      section: _misc,
      isForm: true,
      stems: 'пицц|замороженная пицца|pizza|frozen pizza|tiefkühlpizza|tiefkühl pizza|pizza surgelée|披萨|比萨',
    ),
    ProductKind(
      art: 'dumplings',
      tint: 0xFFBCD9FB,
      section: _misc,
      isForm: true,
      stems: 'пельмен|вареник|хинкал|равиоли|dumpling|gyoza|maultasche|ravioli|tortellini|饺子|馄饨',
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
      stems: 'мыло=|мыла=|шампун|гель=|кондиционер|крем=|дезодорант|soap|shampoo|shower gel|lotion|seife|duschgel|savon|shampoing|肥皂|洗发|沐浴',
    ),
    ProductKind(
      art: 'toothpaste',
      tint: 0xFFCFE8BD,
      section: _misc,
      isForm: true,
      stems: 'зубн|toothpaste|toothbrush|zahnpasta|zahnbürste|dentifrice|brosse à dents|牙膏|牙刷',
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
    ProductKind(
      art: 'battery',
      tint: 0xFFBCD9FB,
      section: _misc,
      isForm: true,
      stems: 'батарейк|аккумулятор|battery|batteries|batterie|pile=|piles=|akku=|akkus=|电池',
    ),
    ProductKind(
      art: 'bulb',
      tint: 0xFFFFD0DC,
      section: _misc,
      isForm: true,
      stems: 'лампочк|лампа=|лампы=|light bulb|lightbulb|bulb=|bulbs=|glühbirne|glühlampe|ampoule|灯泡',
    ),
  ];
}
