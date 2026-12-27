import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/brief/domain/entity/brief_product.dart';
import 'package:pora/core/features/predictions_ai/domain/prompt/ai_context.dart';
import 'package:pora/core/features/predictions_ai/domain/usecase/generate_tips.dart';
import 'package:pora/core/features/predictions_ai/presentation/store/tip_queue.dart';

import '../helpers/fake_ai.dart';

String _answer(String name) =>
    [for (var i = 1; i <= 5; i++) '$i. Совет $name номер $i'].join('\n');

void main() {
  late FakeAi ai;
  late TipQueue queue;
  late DateTime now;

  setUp(() {
    now = DateTime(2026);
    ai = FakeAi([_answer('А'), _answer('Б')]);
    queue = TipQueue(
      generate: GenerateTipsUseCase(repository: ai),
      now: () => now,
    );
  });

  Future<String?> next({
    String language = 'ru',
    Future<AiContext> Function()? loadContext,
  }) async {
    final result = await queue.next(
      topics: ['Супы', 'Рыба'],
      languageCode: language,
      loadContext: loadContext ?? () async => const AiContext(),
    );
    return result.isRight ? result.right : null;
  }

  test('one request gives five tips, the fourth asks for more', () async {
    for (var i = 1; i <= 3; i++) {
      expect(await next(), 'Совет А номер $i');
    }
    await pumpEventQueue();
    expect(ai.requests, hasLength(1));

    expect(await next(), 'Совет А номер 4');
    await pumpEventQueue();
    expect(ai.requests, hasLength(2));

    expect(await next(), 'Совет А номер 5');
    expect(await next(), 'Совет Б номер 1');
    expect(ai.requests, hasLength(2));
  });

  test('a slow background request is not repeated', () async {
    final context = Completer<AiContext>();
    for (var i = 0; i < 3; i++) {
      await next();
    }
    // Четвёртый и пятый показываем сразу, пока новые ещё грузятся.
    expect(await next(loadContext: () => context.future), 'Совет А номер 4');
    expect(await next(loadContext: () => context.future), 'Совет А номер 5');
    final waiting = next(loadContext: () => context.future);
    context.complete(const AiContext());
    expect(await waiting, 'Совет Б номер 1');
    expect(ai.requests, hasLength(2));
  });

  test('another language, an hour later or another user: new tips', () async {
    await next();
    expect(await next(language: 'en'), 'Совет Б номер 1');

    now = now.add(const Duration(hours: 2));
    expect(await next(language: 'en'), 'Совет А номер 1');

    queue.clear();
    expect(await next(language: 'en'), 'Совет Б номер 1');
  });

  test('tips that arrive after sign-out are dropped', () async {
    final context = Completer<AiContext>();
    final late = next(loadContext: () => context.future);
    queue.clear();
    context.complete(const AiContext());
    await late;
    expect(await next(), 'Совет Б номер 1');
  });

  test('a failure is reported and the next call asks again', () async {
    ai.answers.replaceRange(0, 2, [null, 'мало', _answer('В')]);
    expect(await next(), isNull);
    expect(await next(), isNull);
    expect(await next(), 'Совет В номер 1');
  });

  test('server cache mark: allergens matter, topic order does not', () async {
    Future<void> ask(List<String> topics, List<String> allergens) =>
        GenerateTipsUseCase(repository: ai).call(
          topics: topics,
          languageCode: 'ru',
          context: AiContext(
            briefProducts: [
              for (final title in allergens)
                BriefProductEntity(title: title, leading: kAllergenMarker),
            ],
          ),
        );
    await ask(['а', 'б'], ['Орехи', 'Рыба']);
    await ask(['б', 'а'], ['Рыба', 'Орехи']);
    await ask(['а', 'б'], ['Рыба']);
    expect(ai.features.toSet(), {'tips'});
    expect(ai.cacheKeys[0], ai.cacheKeys[1]);
    expect(ai.cacheKeys[0], isNot(ai.cacheKeys[2]));
  });

  test('parses list markers and skips scraps', () {
    expect(
      parseTips('- **Солите** воду заранее\n\nОк\n2) Храните зелень в воде'),
      ['Солите воду заранее', 'Храните зелень в воде'],
    );
  });
}
