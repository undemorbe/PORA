import 'dart:convert';

import 'package:pora/core/features/predictions_ai/domain/prompt/ai_context.dart';
import 'package:pora/core/features/predictions_ai/domain/prompt/ai_prompt_kind.dart';
import 'package:pora/core/features/predictions_ai/domain/repository/ai_repository.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';

/// Просит у AI сразу несколько советов дня через `AiPromptKind.tip`.
class GenerateTipsUseCase {
  const GenerateTipsUseCase({required this.repository});
  final AiRepository repository;

  /// Сколько тем брать в один запрос: советов в ответе столько же.
  static const _topicsPerRequest = 5;

  /// [topics] — все темы, которые включил пользователь.
  Future<Either<Failure, List<String>>> call({
    required List<String> topics,
    required String languageCode,
    AiContext context = const AiContext(),
  }) async {
    final chosen = ([...topics]..shuffle()).take(_topicsPerRequest);
    final result = await repository.chat(
      messages: AiPromptKind.tip.messagesFor(
        chosen.join('; '),
        languageCode: languageCode,
        contextSummary: context.summary,
      ),
      maxTokens: 2000,
      // По этой отметке сервер Pora хранит советы и иногда отдаёт сохранённые.
      feature: 'tips',
      // С другим языком, темами или аллергенами старые советы не годятся.
      cacheKey: jsonEncode([
        languageCode,
        [...topics]..sort(),
        context.allergens..sort(),
      ]),
    );
    if (result.isLeft) return Left(result.left);
    final tips = parseTips(result.right.content);
    if (tips.isEmpty) return Left(const ServerFailure('AI returned no tips'));
    return Right(tips);
  }
}

/// Номер или маркер списка перед советом.
final _marker = RegExp(r'^(?:\d+[.)]|[-*•—–])\s+');

/// Разбирает ответ модели: один совет в строке. Обрывки и слишком длинные
/// строки отбрасывает.
List<String> parseTips(String content) => [
  for (final line in content.split('\n'))
    line.trim().replaceAll('**', '').replaceFirst(_marker, ''),
].where((tip) => tip.length >= 10 && tip.length <= 500).toList();
