import 'package:mobx/mobx.dart';
import 'package:pora/core/features/predictions_ai/domain/entity/ai_message.dart';
import 'package:pora/core/features/predictions_ai/domain/lists/apply_list_actions.dart';
import 'package:pora/core/features/predictions_ai/domain/lists/list_action.dart';
import 'package:pora/core/features/predictions_ai/domain/lists/user_lists.dart';
import 'package:pora/core/features/predictions_ai/domain/usecase/chat_with_pora.dart';
import 'package:pora/core/features/predictions_ai/domain/prompt/ai_context.dart';
import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/analytics/analytics_service.dart';

part 'ai_chat_store.g.dart';

class AiChatStore = _AiChatStoreBase with _$AiChatStore;

abstract class _AiChatStoreBase with Store {
  _AiChatStoreBase({
    required this.useCase,
    required this.loadLists,
    required this.applyActions,
  });
  final ChatWithPoraUseCase useCase;
  final LoadUserListsUseCase loadLists;
  final ApplyListActionsUseCase applyActions;

  /// Списки, которые видит AI. Сбрасываются после изменений.
  UserLists? _lists;

  /// Изменения списков, предложенные в ответе с этим номером в [history].
  /// Пустой список — уже применены.
  @observable
  ObservableMap<int, List<ListAction>> proposals = ObservableMap();

  @observable
  bool isApplying = false;

  @observable
  ObservableList<AiMessage> history = ObservableList<AiMessage>();

  @observable
  bool isBusy = false;

  @observable
  String? errorMessage;

  /// Код ошибки сервера — чтобы показать понятный текст.
  ApiErrorCode? errorCode;

  @computed
  bool get isEmpty => history.isEmpty;

  /// Последний запрос упал — можно повторить без повторного ввода.
  @computed
  bool get canRetry =>
      !isBusy &&
      errorMessage != null &&
      history.isNotEmpty &&
      history.last.role == 'user';

  @action
  Future<void> send({
    required String text,
    required String languageCode,
    String? contextSummary,
    AiContext context = const AiContext(),
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || isBusy) return;
    // Не копим подряд два вопроса без ответа после ошибки.
    if (canRetry) history.removeLast();
    history.add(AiMessage.user(trimmed));
    AnalyticsService.instance.logAiMessageSent();
    await _request(
      languageCode: languageCode,
      contextSummary: contextSummary,
      context: context,
    );
  }

  @action
  Future<void> retry({
    required String languageCode,
    String? contextSummary,
    AiContext context = const AiContext(),
  }) async {
    if (!canRetry) return;
    await _request(
      languageCode: languageCode,
      contextSummary: contextSummary,
      context: context,
    );
  }

  @action
  Future<void> _request({
    required String languageCode,
    String? contextSummary,
    required AiContext context,
  }) async {
    isBusy = true;
    errorMessage = null;
    final watch = Stopwatch()..start();
    final lists = _lists ??= await loadLists();
    final res = await useCase(
      history: List.of(history),
      languageCode: languageCode,
      contextSummary: contextSummary,
      context: context,
      lists: lists,
    );
    final content = res.isRight ? res.right.content.trim() : '';
    if (content.isNotEmpty) {
      final answer = ListActionParser.parse(content, lists);
      if (answer.actions.isNotEmpty) {
        proposals[history.length] = answer.actions;
      }
      // Пустую реплику сервер не примет в следующем запросе.
      history.add(
        AiMessage.assistant(answer.text.isEmpty ? 'OK' : answer.text),
      );
    } else {
      final failure = res.isLeft ? res.left : null;
      errorCode = failure is ApiFailure ? failure.code : null;
      errorMessage = res.isLeft ? res.left.message : null;
      errorMessage ??= 'Empty response';
    }
    AnalyticsService.instance.logAiResponse(
      kind: 'chat',
      success: content.isNotEmpty,
      latencyMs: watch.elapsedMilliseconds,
      error: res.isLeft ? res.left.runtimeType.toString() : null,
    );
    isBusy = false;
  }

  /// Применяет предложенные изменения. `false` — часть не получилась и
  /// осталась в [proposals] для повтора.
  @action
  Future<bool> applyProposal(int index) async {
    final actions = proposals[index];
    if (actions == null || isApplying) return false;
    isApplying = true;
    try {
      final failed = await applyActions(actions);
      proposals[index] = failed;
      return failed.isEmpty;
    } finally {
      _lists = null;
      isApplying = false;
    }
  }

  @action
  void reset() {
    history.clear();
    proposals.clear();
    isBusy = false;
    errorMessage = null;
  }
}
