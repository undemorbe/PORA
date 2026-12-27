// Тяжёлая логика приложения: импорт рецептов, промпты Pora AI, меню на неделю,
// статистика.
// Собирается в src/generated/assistant.js и загружается по требованию.
import 'dart:convert';
import 'dart:js_interop';

import 'package:http/http.dart' as http;
import 'package:pora/core/features/brief/domain/entity/brief_product.dart';
import 'package:pora/core/features/lists/domain/entity/products/product.dart';
import 'package:pora/core/features/predictions_ai/domain/entity/ai_completion.dart';
import 'package:pora/core/features/predictions_ai/domain/entity/ai_message.dart';
import 'package:pora/core/features/predictions_ai/domain/prompt/ai_context.dart';
import 'package:pora/core/features/predictions_ai/domain/repository/ai_repository.dart';
import 'package:pora/core/features/predictions_ai/domain/usecase/chat_with_pora.dart';
import 'package:pora/core/features/predictions_ai/domain/usecase/generate_tips.dart';
import 'package:pora/core/features/recipe/data/datasource/ai_recipe_parser.dart';
import 'package:pora/core/features/recipe/data/datasource/recipe_scraper.dart';
import 'package:pora/core/features/recipe/domain/chat_recipe_extractor.dart';
import 'package:pora/core/features/recipe/domain/entity/recipe.dart';
import 'package:pora/core/features/recipe/domain/recipe_units.dart';
import 'package:pora/core/features/week_menu/domain/generate_week_menu.dart';
import 'package:pora/core/features/week_menu/domain/week_menu.dart';
import 'package:pora/core/internal/analytics/usage/usage_day.dart';
import 'package:pora/core/internal/analytics/usage/usage_summary.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';

extension type PoraAssistant._(JSObject _) implements JSObject {
  external PoraAssistant({
    JSFunction scrapeRecipe,
    JSFunction extractRecipe,
    JSFunction chat,
    JSFunction tips,
    JSFunction weekMenu,
    JSFunction parseMenu,
    JSFunction menuPurchases,
    JSFunction usageSummary,
  });
}

@JS('poraAssistant')
external set _poraAssistant(PoraAssistant value);

/// Вызывает функцию сайта: JSON → Promise<JSON>.
Future<Map<String, dynamic>> _callJson(JSFunction fn, Object body) async {
  final promise =
      fn.callAsFunction(null, jsonEncode(body).toJS)! as JSPromise<JSString>;
  final result = (await promise.toDart).toDart;
  return Map<String, dynamic>.from(jsonDecode(result) as Map);
}

/// HTTP-клиент поверх загрузчика страниц бэкенда: браузеру мешает CORS.
class _PageClient extends http.BaseClient {
  _PageClient(this._loadPage);

  final JSFunction _loadPage;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    String? header(String name) => request.headers.entries
        .where((e) => e.key.toLowerCase() == name)
        .map((e) => e.value)
        .firstOrNull;
    final page = await _callJson(_loadPage, {
      'url': request.url.toString(),
      'user-agent': ?header('user-agent'),
      'accept': ?header('accept'),
      'accept-language': ?header('accept-language'),
      if (request is http.Request && request.body.isNotEmpty)
        'body': request.body,
    });
    final bytes = base64Decode((page['body'] as String?) ?? '');
    final contentType = (page['content-type'] as String?) ?? '';
    return http.StreamedResponse(
      Stream.value(bytes),
      (page['status'] as num).toInt(),
      // Адрес после перенаправлений: от него считаются относительные ссылки.
      request: http.Request(
        'GET',
        Uri.tryParse((page['url'] as String?) ?? '') ?? request.url,
      ),
      headers: {if (contentType.isNotEmpty) 'content-type': contentType},
    );
  }
}

/// AI поверх функции сайта; `null` в ответе — запрос не удался.
class _JsAi implements AiRepository {
  _JsAi(this._ask);

  final JSFunction _ask;

  @override
  Future<Either<Failure, AiCompletionEntity>> chat({
    required List<AiMessage> messages,
    int maxTokens = 600,
    double temperature = 0.7,
    String? feature,
    String? cacheKey,
  }) async {
    final answer = await _callJson(_ask, {
      'messages': [for (final m in messages) m.toJson()],
      'max_tokens': maxTokens,
      'temperature': temperature,
      'feature': ?feature,
      'cache-key': ?cacheKey,
    });
    final content = answer['content'] as String?;
    if (content == null) return Left(const ServerFailure('AI unavailable'));
    return Right(AiCompletionEntity(content: content));
  }
}

class _Product extends ProductEntity {
  _Product(Map<dynamic, dynamic> json)
    : super(
        id: '${json['id']}',
        name: '${json['name']}',
        section: (json['section'] as String?) ?? '',
        quantity: (json['quantity'] as num?)?.toInt() ?? 0,
        unit: (json['unit'] as String?) ?? '',
        priority: (json['priority'] as num?)?.toInt() ?? 0,
        urgent: json['urgent'] == true,
        checked: json['checked'] == true,
        remindEveryDay: null,
      );
}

List<ProductEntity> _products(Map<dynamic, dynamic> json) => [
  for (final p in json['products'] as List) _Product(p as Map),
];

List<BriefProductEntity> _brief(Map<dynamic, dynamic> json) => [
  for (final p in (json['brief'] as List?) ?? const [])
    if (p is Map)
      BriefProductEntity(
        title: '${p['title']}',
        leading: p['leading'] as String?,
      ),
];

AiContext _context(Map<dynamic, dynamic> json) =>
    AiContext(allProducts: _products(json), briefProducts: _brief(json));

Map<String, Object?> _recipeJson(RecipeEntity recipe) => {
  'title': recipe.title,
  'image': recipe.imageUrl,
  'servings': recipe.servings,
  'ingredients': [
    for (final i in recipe.ingredients)
      {
        'name': i.name,
        'quantity': i.quantity,
        'unit': i.unit,
        'note': i.note,
        'shopping': () {
          final s = RecipeUnits.toShopping(i.quantity, i.unit);
          return {'quantity': s.quantity, 'unit': s.unit};
        }(),
      },
  ],
};

HttpRecipeScraper? _scraper;

JSPromise<JSString> _scrapeRecipe(
  String url,
  String language,
  JSFunction loadPage,
  JSFunction ask,
) {
  Future<JSString> run() async {
    final scraper = _scraper ??= HttpRecipeScraper(
      client: _PageClient(loadPage),
      aiParser: AiRecipeParser(ai: _JsAi(ask)),
    );
    try {
      final recipe = await scraper.scrape(url, languageCode: language);
      return jsonEncode({'recipe': _recipeJson(recipe)}).toJS;
    } on RecipeScrapeException catch (e) {
      return jsonEncode({'error': e.kind.name}).toJS;
    }
  }

  return run().toJS;
}

String _extractRecipe(String text) {
  final result = ChatRecipeExtractor.extract(text);
  final recipe = result.recipe;
  return jsonEncode({
    'text': result.cleanText,
    'recipe': recipe == null ? null : _recipeJson(recipe),
  });
}

Future<JSString> _answer(
  Future<Either<Failure, AiCompletionEntity>> request,
) async {
  final result = await request;
  return jsonEncode({'content': result.isRight ? result.right.content : null})
      .toJS;
}

JSPromise<JSString> _chat(String request, JSFunction ask) {
  final json = jsonDecode(request) as Map;
  return _answer(
    ChatWithPoraUseCase(repository: _JsAi(ask)).call(
      history: [
        for (final m in json['history'] as List)
          (m as Map)['role'] == 'user'
              ? AiMessage.user('${m['content']}')
              : AiMessage.assistant('${m['content']}'),
      ],
      languageCode: json['language'] as String,
      contextSummary: json['summary'] as String?,
      context: _context(json),
    ),
  ).toJS;
}

/// Ответ: `{tips: string[]}`; при сбое список пуст.
JSPromise<JSString> _tips(String request, JSFunction ask) {
  Future<JSString> run() async {
    final json = jsonDecode(request) as Map;
    final result = await GenerateTipsUseCase(repository: _JsAi(ask)).call(
      topics: (json['topics'] as List).cast<String>(),
      languageCode: json['language'] as String,
      context: _context(json),
    );
    return jsonEncode({
      'tips': result.isRight ? result.right : const <String>[],
    }).toJS;
  }

  return run().toJS;
}

List<MenuMeal> _meals(Map<dynamic, dynamic> json) => [
  for (final line in json['meals'] as List) ?MenuMeal.parse('$line'),
];

String _mealsJson(List<MenuMeal> meals) => jsonEncode([
  for (final meal in meals)
    {
      // Строка — то, что хранится и возвращается обратно в запросах.
      'line': meal.toLine(),
      'day': meal.slot.day,
      'type': meal.slot.type.name,
      'title': meal.title,
      'portion': meal.portion,
      'ingredients': [
        for (final i in meal.ingredients)
          {'name': i.name, 'amount': i.amount.value, 'unit': i.amount.unit},
      ],
    },
]);

/// Составляет меню или дополняет `meals`; готовое отдаёт в [onProgress].
/// Ответ: `{complete}`.
JSPromise<JSString> _weekMenu(
  String request,
  JSFunction ask,
  JSFunction onProgress,
) {
  Future<JSString> run() async {
    final json = jsonDecode(request) as Map;
    final failure = await GenerateWeekMenuUseCase(repository: _JsAi(ask)).call(
      languageCode: json['language'] as String,
      cuisine: json['cuisine'] as String,
      wishes: json['wishes'] as String,
      products: _products(json),
      context: AiContext(briefProducts: _brief(json)),
      meals: _meals(json),
      onProgress: (meals) =>
          onProgress.callAsFunction(null, _mealsJson(meals).toJS),
    );
    return jsonEncode({'complete': failure == null}).toJS;
  }

  return run().toJS;
}

String _parseMenu(String request) =>
    _mealsJson(_meals(jsonDecode(request) as Map));

String _menuPurchases(String request) {
  final json = jsonDecode(request) as Map;
  return jsonEncode([
    for (final p in menuPurchases(
      meals: _meals(json),
      servings: (json['servings'] as num).toInt(),
      products: _products(json),
    ))
      {
        'key': p.key,
        'name': p.name,
        'quantity': p.quantity,
        'unit': p.unit,
        'dishes': p.dishes,
        'available': p.available,
      },
  ]);
}

/// [request]: `{days: UsageDay[], period, now: ISO, logins: ISO[]}`.
String _usageSummary(String request) {
  final json = jsonDecode(request) as Map;
  final s = UsageSummary.compute(
    days: (json['days'] as List)
        .whereType<Map<dynamic, dynamic>>()
        .map(UsageDay.fromJson)
        .nonNulls,
    periodDays: (json['period'] as num).toInt(),
    now: DateTime.parse(json['now'] as String).toLocal(),
    extraActiveDays: (json['logins'] as List).cast<String>().map(
      DateTime.parse,
    ),
  );
  List<Object> counts(List<CountEntry> items) => [
    for (final e in items) {'name': e.name, 'count': e.count},
  ];
  return jsonEncode({
    'periodDays': s.periodDays,
    'opens': s.opens,
    'minutes': s.minutes,
    'avgSessionMinutes': s.avgSessionMinutes,
    'added': s.added,
    'bought': s.bought,
    'deleted': s.deleted,
    'listsOpened': s.listsOpened,
    'listsCreated': s.listsCreated,
    'recipes': s.recipes,
    'aiMessages': s.aiMessages,
    'activeDays': s.activeDays,
    'completionRate': s.completionRate,
    'addedDelta': UsageSummary.deltaPercent(s.added, s.prevAdded),
    'boughtDelta': UsageSummary.deltaPercent(s.bought, s.prevBought),
    'activeDaysDelta': UsageSummary.deltaPercent(
      s.activeDays,
      s.prevActiveDays,
    ),
    'currentStreak': s.currentStreak,
    'bestStreak': s.bestStreak,
    'series': [
      for (final p in s.series)
        {
          'start': UsageDay.keyOf(p.start),
          'added': p.added,
          'bought': p.bought,
        },
    ],
    'dayParts': {for (final e in s.dayParts.entries) e.key.name: e.value},
    'peakDayPart': s.peakDayPart?.name,
    'peakWeekday': s.peakWeekday,
    'topBought': counts(s.topBought),
    'topSections': counts(s.topSections),
    'heatmap': {
      for (final e in s.activityByDay.entries) UsageDay.keyOf(e.key): e.value,
    },
  });
}

void main() {
  _poraAssistant = PoraAssistant(
    scrapeRecipe: _scrapeRecipe.toJS,
    extractRecipe: _extractRecipe.toJS,
    chat: _chat.toJS,
    tips: _tips.toJS,
    weekMenu: _weekMenu.toJS,
    parseMenu: _parseMenu.toJS,
    menuPurchases: _menuPurchases.toJS,
    usageSummary: _usageSummary.toJS,
  );
}
