import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/theme/context_colors.dart';

/// Вкладка системной панели: подпись и имя значка SF Symbols.
@immutable
class GlassTab {
  const GlassTab({required this.label, required this.symbol});

  final String label;
  final String symbol;
}

/// Системная панель вкладок iOS 26 (`GlassTabBar.swift`): Liquid Glass
/// рисует сама система. Содержимое экрана должно проходить под панелью.
class GlassTabBar extends StatefulWidget {
  const GlassTabBar({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelected,
  });

  static const viewType = 'pora/glass_tab_bar';

  /// Высота самой панели без отступа под индикатор «Домой».
  static const height = 62.0;

  final List<GlassTab> tabs;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  State<GlassTabBar> createState() => _GlassTabBarState();
}

class _GlassTabBarState extends State<GlassTabBar> {
  MethodChannel? _channel;
  Map<String, Object?>? _sent;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(GlassTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  Map<String, Object?> _params() => {
    'labels': [for (final tab in widget.tabs) tab.label],
    'symbols': [for (final tab in widget.tabs) tab.symbol],
    'selected': widget.selected,
    'dark': Theme.of(context).brightness == Brightness.dark,
    'tint': context.colors.primary.toARGB32(),
  };

  void _onCreated(int id) {
    _channel = MethodChannel('${GlassTabBar.viewType}/$id')
      ..setMethodCallHandler((call) async {
        final index = call.arguments;
        if (call.method == 'selected' && index is int && mounted) {
          widget.onSelected(index);
        }
      });
    // Пока панель создавалась, вкладка или тема могли смениться.
    _sync();
  }

  void _sync() {
    final channel = _channel;
    final params = _params();
    if (channel == null || _same(params, _sent)) return;
    _sent = params;
    channel.invokeMethod<void>('update', params);
  }

  static bool _same(Map<String, Object?> a, Map<String, Object?>? b) =>
      b != null &&
      a.entries.every(
        (e) => switch (e.value) {
          final List<Object?> list => listEquals(list, b[e.key] as List?),
          final value => value == b[e.key],
        },
      );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: GlassTabBar.height + MediaQuery.viewPaddingOf(context).bottom,
      child: UiKitView(
        viewType: GlassTabBar.viewType,
        layoutDirection: Directionality.of(context),
        creationParams: _params(),
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: _onCreated,
        gestureRecognizers: const {
          Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
        },
      ),
    );
  }
}
