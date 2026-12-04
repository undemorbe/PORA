import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:pora/core/features/predictions_ai/domain/usecase/chat_with_pora.dart';
import 'package:pora/core/features/predictions_ai/domain/prompt/ai_context.dart';
import 'package:pora/core/features/brief/domain/entity/brief_product.dart';
import 'package:pora/core/features/brief/domain/usecases/get_brief.dart';
import 'package:pora/core/features/predictions_ai/presentation/store/ai_chat_store.dart';
import 'package:pora/core/features/groups/presentation/store/groups_store.dart';
import 'package:pora/core/features/predictions_ai/domain/lists/apply_list_actions.dart';
import 'package:pora/core/features/predictions_ai/domain/lists/list_action.dart';
import 'package:pora/core/features/predictions_ai/domain/lists/user_lists.dart';
import 'package:pora/core/features/predictions_ai/presentation/ai_feedback.dart';
import 'package:pora/core/features/predictions_ai/presentation/widgets/list_actions_card.dart';
import 'package:pora/core/features/recipe/presentation/import_recipe.dart';
import 'package:pora/core/features/subscription/presentation/premium_gate.dart';
import 'package:pora/core/internal/network/connectivity/connectivity_guard.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';
import 'package:pora/core/features/predictions_ai/presentation/widgets/chat_message_bubble.dart';
import 'package:pora/core/features/insights/presentation/store/statistics_store.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/features/predictions_ai/presentation/widgets/pora_chat_widgets.dart';
import 'package:pora/core/internal/analytics/analytics_service.dart';

/// Модальный чат с PORA. Никакой persist-памяти — история живёт только пока
/// открыт лист. Каждый запрос идёт с system-prompt'ом из `chat_guard`.
///
/// Открывать через `showModalBottomSheet(isScrollControlled: true, ...)` —
/// see `openPoraChatSheet(context)`.
class PoraChatSheet extends StatefulWidget {
  const PoraChatSheet({super.key});

  @override
  State<PoraChatSheet> createState() => _PoraChatSheetState();
}

class _PoraChatSheetState extends State<PoraChatSheet> {
  late final AiChatStore _store = AiChatStore(
    useCase: GetIt.I<ChatWithPoraUseCase>(),
    loadLists: GetIt.I<LoadUserListsUseCase>(),
    applyActions: GetIt.I<ApplyListActionsUseCase>(),
  );
  final StatisticsStore _statistics = GetIt.I<StatisticsStore>();
  final _input = TextEditingController();
  final _scroll = ScrollController();
  List<String> _sampleQuestions = const [];
  List<BriefProductEntity> _briefProducts = const [];

  /// Индексы ответов, на которые уже пожаловались в этой сессии чата.
  final Set<int> _reported = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sampleQuestions.isNotEmpty) return;
    final l = context.l10n;
    _sampleQuestions =
        [
            l.chatSample1,
            l.chatSample2,
            l.chatSample3,
            l.chatSample4,
            l.chatSample5,
            l.chatSample6,
            l.chatSample7,
            l.chatSample8,
            l.chatSample9,
            l.chatSample10,
            l.chatSample11,
            l.chatSample12,
            l.chatSample13,
            l.chatSample14,
          ]
          ..shuffle(math.Random())
          ..length = 4;
    _statistics.loadAll();
    _loadBrief();
  }

  Future<void> _loadBrief() async {
    final brief = await GetIt.I<GetBriefUseCase>().call();
    if (mounted) setState(() => _briefProducts = brief?.products ?? const []);
  }

  @override
  void dispose() {
    _store.reset();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _store.isBusy) return;
    _input.clear();
    await _store.send(
      text: text,
      languageCode: Localizations.localeOf(context).languageCode,
      contextSummary: _shoppingContext,
      context: _aiContext,
    );
    _scrollToBottom();
  }

  Future<void> _retry() async {
    await _store.retry(
      languageCode: Localizations.localeOf(context).languageCode,
      contextSummary: _shoppingContext,
      context: _aiContext,
    );
    _scrollToBottom();
  }

  AiContext get _aiContext => AiContext(
    allProducts: _statistics.allProducts.toList(),
    briefProducts: _briefProducts,
  );

  String? get _shoppingContext {
    final products = _statistics.popularProducts.take(8).toList();
    if (products.isEmpty) return null;
    final often = products.map((product) => product.name).join(', ');
    final soon = products
        .where((product) => product.currentDay >= 0.8)
        .map((product) => product.name)
        .take(4)
        .join(', ');
    return [
      'Frequently bought: $often.',
      if (soon.isNotEmpty) 'Likely running out soon: $soon.',
    ].join(' ');
  }

  Future<void> _applyProposal(int index) async {
    if (!await ConnectivityGuard.checkWrite(context) || !mounted) return;
    final creates = _store.proposals[index]!.any((a) => a is CreateListAction);
    if (creates && (!await ensureCanCreateList(context) || !mounted)) return;
    final ok = await _store.applyProposal(index);
    unawaited(GetIt.I<GroupsStore>().load());
    if (mounted && !ok) {
      PoraSnackbar.show(context, message: context.l10n.commonError);
    }
  }

  /// Жалоба на ответ AI (политика Google Play «AI-Generated Content»):
  /// уходит в поддержку вместе с вопросом пользователя.
  Future<void> _reportAnswer(int index) async {
    final history = _store.history;
    final answer = history[index].content;
    final question = index > 0 ? history[index - 1].content : '';
    setState(() => _reported.add(index));
    final sent = await reportAiContent(
      context,
      question: question,
      answer: answer,
    );
    if (mounted && !sent) setState(() => _reported.remove(index));
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Material(
          color: c.bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: Column(
            children: [
              const ChatSheetHeader(),
              Expanded(
                child: Observer(
                  builder: (_) => _store.isEmpty
                      ? ChatEmptyState(
                          samples: _sampleQuestions,
                          onSampleTap: (s) {
                            _input.text = s;
                            _send();
                          },
                        )
                      : ListView.builder(
                          controller: _scroll,
                          padding: const EdgeInsets.symmetric(
                            horizontal: PoraSpacing.screen,
                            vertical: PoraSpacing.sm,
                          ),
                          itemCount: _store.history.length,
                          itemBuilder: (_, i) {
                            final m = _store.history[i];
                            final bubble = ChatMessageBubble(
                              text: m.content,
                              fromUser: m.role == 'user',
                              onImportRecipe: (recipe) =>
                                  importRecipe(context, recipe),
                              onReport: _reported.contains(i)
                                  ? null
                                  : () => _reportAnswer(i),
                            );
                            return Observer(
                              builder: (_) {
                                final actions = _store.proposals[i];
                                if (actions == null) return bubble;
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    bubble,
                                    ListActionsCard(
                                      actions: actions,
                                      busy: _store.isApplying,
                                      onApply: () => _applyProposal(i),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                        ),
                ),
              ),
              Observer(
                builder: (_) => _store.isBusy
                    ? const Padding(
                        padding: EdgeInsets.only(bottom: 4),
                        child: ChatTypingIndicator(),
                      )
                    : const SizedBox.shrink(),
              ),
              Observer(
                builder: (_) => _store.errorMessage != null
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: PoraSpacing.screen,
                          vertical: 4,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              aiErrorText(context, _store.errorCode) ??
                                  _store.errorMessage!,
                              style: PoraText.small.copyWith(
                                color: context.colors.danger,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            if (_store.canRetry)
                              TextButton.icon(
                                onPressed: _retry,
                                icon: const Icon(Icons.refresh, size: 18),
                                label: Text(context.l10n.retry),
                              ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: PoraSpacing.screen,
                ),
                child: Text(
                  context.l10n.aiDisclaimer,
                  style: PoraText.small.copyWith(color: c.textMuted),
                  textAlign: TextAlign.center,
                ),
              ),
              Observer(
                builder: (_) => ChatInputBar(
                  controller: _input,
                  busy: _store.isBusy,
                  onSend: _send,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Открывает чат с Pora (нужен Premium).
Future<void> openPoraChatSheet(BuildContext context) async {
  if (!await ensurePremium(context, source: 'ai_chat') || !context.mounted) {
    return;
  }
  AnalyticsService.instance.logAiChatOpened();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const PoraChatSheet(),
  );
}
