import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/predictions_ai/data/config/ai_config.dart';
import 'package:pora/core/features/predictions_ai/data/datasource/ai_remote_impl.dart';
import 'package:pora/core/features/predictions_ai/data/datasource/openrouter_api_client.dart';
import 'package:pora/core/features/predictions_ai/data/datasource/pora_ai_client.dart';
import 'package:pora/core/features/predictions_ai/data/models/ai_completion_model.dart';
import 'package:pora/core/features/predictions_ai/data/prefs/ai_config_prefs.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/network/api_client/api_client.dart';

import '../helpers/fake_local_db.dart';

class _FakeDirect implements OpenRouterApiClient {
  final models = <Object?>[];
  final features = <Object?>[];
  final cacheKeys = <Object?>[];

  @override
  Future<AiCompletionModel> chatCompletions(Map<String, dynamic> body) async {
    models.add(body['model']);
    features.add(body['feature']);
    cacheKeys.add(body['cache-key']);
    return const AiCompletionModel(content: 'direct');
  }
}

class _FakeApi implements ApiClient {
  final models = <Object?>[];
  final features = <Object?>[];
  final cacheKeys = <Object?>[];

  @override
  Future<AiCompletionModel> aiChat({
    required Map<String, dynamic> body,
    Options? options,
  }) async {
    models.add(body['model']);
    features.add(body['feature']);
    cacheKeys.add(body['cache-key']);
    return const AiCompletionModel(content: 'server');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late AiConfigPrefs prefs;
  late AiConfig config;
  late _FakeDirect direct;
  late _FakeApi api;
  var premium = true;

  setUp(() {
    dotenv.loadFromString(envString: 'AI_CHAT_MODEL=ENV_CHAT\n');
    prefs = AiConfigPrefs(db: FakeLocalDB());
    config = AiConfig(prefs);
    direct = _FakeDirect();
    api = _FakeApi();
    premium = true;
  });

  AiRemoteImpl remote() => AiRemoteImpl(
    client: PoraAiClient(config: config, api: api, direct: direct),
    modelResolver: () => config.poraModel,
    hasAccess: () async => premium,
  );

  Future<dynamic> ask() =>
      remote().chat(messages: const [], maxTokens: 10, temperature: 0);

  test('without own key requests go through the Pora server', () async {
    final res = await ask();
    expect(res.right.content, 'server');
    expect(api.models, ['pora-chat']);
    expect(direct.models, isEmpty);
  });

  test('own key goes directly to the provider', () async {
    await prefs.save(apiKey: 'K', poraModel: '', tipsModel: '');
    await config.reload();
    await ask();
    expect(direct.models, ['ENV_CHAT']);
    expect(api.models, isEmpty);
  });

  test('no Premium → no request, even with own key', () async {
    premium = false;
    await prefs.save(apiKey: 'K', poraModel: '', tipsModel: '');
    await config.reload();
    final res = await ask();
    expect(res.left, isA<PremiumRequiredFailure>());
    expect(direct.models, isEmpty);
    expect(api.models, isEmpty);
  });

  test('only the Pora server gets the feature and the cache mark', () async {
    Future<dynamic> menu() => remote().chat(
      messages: const [],
      maxTokens: 10,
      temperature: 0,
      feature: 'week-menu',
      cacheKey: 'ru',
    );
    await ask();
    await menu();
    expect(api.features, [null, 'week-menu']);
    expect(api.cacheKeys, [null, 'ru']);

    await prefs.save(apiKey: 'K', poraModel: '', tipsModel: '');
    await config.reload();
    await menu();
    expect(direct.features, [null]);
    expect(direct.cacheKeys, [null]);
  });
}
