import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' as intl;
import 'package:pora/core/internal/analytics/usage/usage_summary.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/theme/themes_colors/light_colors/app_colors.dart';
import 'package:pora/core/features/insights/presentation/widgets/insight_card.dart';

/// Столбики «добавлено / куплено» по дням (или неделям для длинных
/// периодов). Высота нормализуется к максимуму ряда.
class ActivityChart extends StatelessWidget {
  const ActivityChart({super.key, required this.points});

  final List<ActivityPoint> points;

  static const _chartHeight = 120.0;

  /// «Добавлено» — тёплый песочный, читаемый в обеих темах.
  static const _addedColor = PoraColors.sand;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    var maxValue = 0;
    for (final p in points) {
      if (p.added > maxValue) maxValue = p.added;
      if (p.bought > maxValue) maxValue = p.bought;
    }
    final hasData = maxValue > 0;
    final fmt = intl.DateFormat.MMMd(locale);

    final legend = Wrap(
      spacing: PoraSpacing.sm,
      children: [
        _legend(l.insightsKpiAdded, _addedColor, c),
        _legend(l.insightsKpiBought, c.primary, c),
      ],
    );
    // С крупным шрифтом подписи рядом с заголовком сжимают его до буквы.
    final roomy = MediaQuery.textScalerOf(context).scale(1) < 1.3;

    return InsightCard(
      title: l.insightsActivityTitle,
      trailing: roomy ? legend : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _chartHeight + 22),
        child: !hasData
            ? Center(
                heightFactor: 1,
                child: Text(
                  l.insightsActivityEmpty,
                  style: PoraText.small.copyWith(color: c.textSubtle),
                  textAlign: TextAlign.center,
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!roomy) ...[
                    legend,
                    const SizedBox(height: PoraSpacing.sm),
                  ],
                  SizedBox(
                    height: _chartHeight,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final p in points)
                          Expanded(
                            child: _BarPair(
                              point: p,
                              max: maxValue,
                              height: _chartHeight,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        fmt.format(points.first.start),
                        style: _legendStyle(c),
                      ),
                      const Spacer(),
                      Text(
                        fmt.format(points.last.start),
                        style: _legendStyle(c),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }

  static Widget _legend(String label, Color color, AppColors c) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _LegendSwatch(color: color),
      const SizedBox(width: 4),
      Text(label, style: _legendStyle(c)),
    ],
  );

  static TextStyle _legendStyle(AppColors c) =>
      PoraText.micro.copyWith(color: c.textSubtle);
}

class _BarPair extends StatelessWidget {
  const _BarPair({
    required this.point,
    required this.max,
    required this.height,
  });

  final ActivityPoint point;
  final int max;
  final double height;

  @override
  Widget build(BuildContext context) {
    final track = context.colors.surfaceAlt;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(child: _bar(point.added, ActivityChart._addedColor, track)),
          const SizedBox(width: 1),
          Expanded(child: _bar(point.bought, context.colors.primary, track)),
        ],
      ),
    );
  }

  Widget _bar(int value, Color color, Color track) {
    final target = value == 0 ? 2.0 : (value / max * height).clamp(4.0, height);
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0, end: target),
      builder: (_, h, _) => Container(
        height: h,
        decoration: BoxDecoration(
          color: value == 0 ? track : color,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
        ),
      ),
    );
  }
}

class _LegendSwatch extends StatelessWidget {
  const _LegendSwatch({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 8,
    height: 8,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(2),
    ),
  );
}
