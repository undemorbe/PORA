import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/widgets/winter/garland_painter.dart';
import 'package:pora/core/internal/widgets/winter/snow_painter.dart';
import 'package:pora/core/internal/widgets/winter/winter_season.dart';

/// Новогоднее убранство экрана: снег позади [child], гирлянда под строкой
/// состояния. [child] получает увеличенный верхний отступ — его учитывает
/// `SafeArea`. Не зимой возвращает [child] как есть.
class WinterFrame extends StatelessWidget {
  const WinterFrame({super.key, required this.child});

  final Widget child;

  static const _garlandSpace = GarlandPainter.height;

  @override
  Widget build(BuildContext context) {
    if (!WinterSeason.isNow) return child;
    final media = MediaQuery.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        _WinterDecor(top: media.padding.top),
        MediaQuery(
          data: media.copyWith(
            padding: media.padding.copyWith(
              top: media.padding.top + _garlandSpace,
            ),
          ),
          child: child,
        ),
      ],
    );
  }
}

class _WinterDecor extends StatefulWidget {
  const _WinterDecor({required this.top});

  final double top;

  @override
  State<_WinterDecor> createState() => _WinterDecorState();
}

class _WinterDecorState extends State<_WinterDecor>
    with SingleTickerProviderStateMixin {
  static const _snow = 'assets/winter/snow.webp';
  static const _bulbs = [
    'assets/winter/bulb-gold.webp',
    'assets/winter/bulb-red.webp',
    'assets/winter/bulb-mint.webp',
    'assets/winter/bulb-blue.webp',
  ];

  /// 40 кадров в секунду хватает, батарея расходуется меньше.
  static const _frame = Duration(milliseconds: 23);

  final _field = SnowField(areaPerFlake: 40000);
  final _seconds = ValueNotifier<double>(0);
  final _images = <String, ImageInfo>{};
  final _streams = <(ImageStream, ImageStreamListener)>[];
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_streams.isEmpty) [_snow, ..._bulbs].forEach(_load);
    // Скрытая вкладка не рисуется.
    final moving =
        Visibility.of(context) && !MediaQuery.disableAnimationsOf(context);
    if (moving && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!moving) {
      _ticker.stop();
    }
  }

  void _load(String asset) {
    final stream = AssetImage(asset)
        .resolve(createLocalImageConfiguration(context));
    final listener = ImageStreamListener((info, _) {
      if (!mounted) return info.dispose();
      setState(() {
        _images[asset]?.dispose();
        _images[asset] = info;
      });
    });
    stream.addListener(listener);
    _streams.add((stream, listener));
  }

  void _tick(Duration elapsed) {
    final passed = elapsed - _last;
    if (passed < _frame) return;
    _last = elapsed;
    // После паузы снег продолжает с того же места.
    final seconds = (passed.inMicroseconds / 1e6).clamp(0.0, 0.1);
    _field.advance(seconds);
    _seconds.value += seconds;
  }

  @override
  void dispose() {
    _ticker.dispose();
    for (final (stream, listener) in _streams) {
      stream.removeListener(listener);
    }
    for (final info in _images.values) {
      info.dispose();
    }
    _seconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final snow = _images[_snow]?.image;
    final bulbs = [
      for (final asset in _bulbs)
        if (_images[asset]?.image case final ui.Image image) image,
    ];
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (snow != null && !MediaQuery.disableAnimationsOf(context))
            RepaintBoundary(
              child: CustomPaint(
                painter: SnowPainter(
                  field: _field,
                  sheet: snow,
                  // На светлом фоне белый снег не виден — подкрашиваем.
                  tint: dark
                      ? const Color(0xFFFFFFFF)
                      : const Color(0xFF9CCFDC),
                  frame: _seconds,
                ),
              ),
            ),
          if (bulbs.length == _bulbs.length)
            Positioned(
              top: widget.top,
              left: 0,
              right: 0,
              height: GarlandPainter.height,
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: GarlandPainter(
                    bulbs: bulbs,
                    wire: dark
                        ? const Color(0xFF3F7A63)
                        : const Color(0xFF123C33),
                    seconds: _seconds,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
