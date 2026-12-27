import 'package:dio/dio.dart';
import 'package:pora/core/features/predictions_ai/data/config/ai_config.dart';
import 'package:pora/core/features/predictions_ai/data/datasource/openrouter_api_client.dart';
import 'package:pora/core/features/predictions_ai/data/models/ai_completion_model.dart';
import 'package:pora/core/internal/network/api_client/api_client.dart';

/// Выбирает путь запроса: со своим ключом пользователя — прямо к провайдеру,
/// иначе — через сервер Pora.
class PoraAiClient implements OpenRouterApiClient {
  const PoraAiClient({
    required this.config,
    required this.api,
    required this.direct,
  });

  final AiConfig config;
  final ApiClient api;
  final OpenRouterApiClient direct;

  /// Модель отвечает дольше обычного запроса.
  static const _timeout = Duration(seconds: 90);

  @override
  Future<AiCompletionModel> chatCompletions(Map<String, dynamic> body) =>
      config.hasCustomKey
      ? // Провайдер не знает о функциях Pora.
        direct.chatCompletions(
          {...body}
            ..remove('feature')
            ..remove('cache-key'),
        )
      : api.aiChat(
          body: body,
          options: Options(receiveTimeout: _timeout),
        );
}
