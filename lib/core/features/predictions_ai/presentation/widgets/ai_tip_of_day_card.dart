import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/predictions_ai/domain/tip/fallback_tips.dart';
import 'package:pora/core/features/predictions_ai/domain/prompt/ai_context.dart';
import 'package:pora/core/features/brief/domain/usecases/get_brief.dart';
import 'package:pora/core/features/insights/presentation/store/statistics_store.dart';
import 'package:pora/core/features/predictions_ai/presentation/store/ai_tip_store.dart';
import 'package:pora/core/features/predictions_ai/presentation/store/tip_queue.dart';
import 'package:pora/core/features/predictions_ai/presentation/store/tip_topics_store.dart';
import 'package:pora/core/features/predictions_ai/presentation/topic_resolver.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_card.dart';
import 'package:pora/core/internal/widgets/pora_motion.dart';
import 'package:pora/core/internal/widgets/soft_motion.dart';

class AiTipOfDayCard extends StatefulWidget {
  const AiTipOfDayCard({super.key, this.topicKey});

  final String? topicKey;

  @override
  State<AiTipOfDayCard> createState() => _AiTipOfDayCardState();
}

class _AiTipOfDayCardState extends State<AiTipOfDayCard> {
  final AiTipStore _store = AiTipStore(queue: GetIt.I<TipQueue>());
  final TipTopicsStore _topics = GetIt.I<TipTopicsStore>();
  final StatisticsStore _statistics = GetIt.I<StatisticsStore>();

  bool _bootstrapped = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_bootstrapped) return;
    _bootstrapped = true;
    _fetch();
  }

  /// Включённые темы — если их нет, дефолтная `aiTipOfDayTopic`.
  List<String> _pickTopics() {
    if (widget.topicKey != null) return [widget.topicKey!];
    final l = context.l10n;
    final active = _topics.activeTopics;
    if (active.isEmpty) return [l.aiTipOfDayTopic];
    return [for (final topic in active) TopicResolver.resolve(topic, l)];
  }

  Future<void> _fetch() async {
    final l = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    await _store.load(
      topics: _pickTopics(),
      languageCode: locale,
      fallbackList: FallbackTips.all(l),
      loadContext: _loadAiContext,
    );
  }

  Future<AiContext> _loadAiContext() async {
    final brief = await GetIt.I<GetBriefUseCase>().call();
    return AiContext(
      allProducts: _statistics.allProducts.toList(),
      briefProducts: brief?.products ?? const [],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = context.l10n;
    return PoraCard(
      padding: const EdgeInsets.fromLTRB(
        PoraSpacing.lg,
        PoraSpacing.xs,
        PoraSpacing.xs,
        PoraSpacing.lg,
      ),
      child: Observer(
        builder: (_) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const PoraMotion(PoraClip.helper, size: 72),
                const SizedBox(width: PoraSpacing.sm),
                Expanded(
                  child: Text(l.aiTipOfDayLabel, style: PoraText.bodyLarge),
                ),
                IconButton(
                  onPressed: _store.isLoading ? null : _fetch,
                  tooltip: l.retry,
                  icon: const Icon(
                    PhosphorIconsRegular.arrowClockwise,
                    size: 20,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: PoraSpacing.md),
              child: SoftSize(
                child: _store.isLoading
                    ? const LinearProgressIndicator()
                    : Text(
                        _store.tip ?? '',
                        style: PoraText.body.copyWith(color: c.textMuted),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
