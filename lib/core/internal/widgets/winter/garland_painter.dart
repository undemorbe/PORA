import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Гирлянда: провод провисает волнами, лампочки мигают и покачиваются.
class GarlandPainter extends CustomPainter {
  GarlandPainter({
    required this.bulbs,
    required this.wire,
    required this.seconds,
  }) : super(repaint: seconds);

  static const _perSwag = 5;
  static const _sag = 18.0;
  static const _bulb = 24.0;
  static const _period = 3.4;

  /// Высота вместе с лампочками.
  static const height = _sag + _bulb;

  final List<ui.Image> bulbs;
  final Color wire;
  final ValueListenable<double> seconds;

  @override
  void paint(Canvas canvas, Size size) {
    // На телефоне хватает двух волн: лампочки не теснятся.
    final swags = size.width < 700 ? 2 : 4;
    final width = size.width / swags;
    final path = Path();
    for (var i = 0; i < swags; i++) {
      // Контрольная точка вдвое ниже: кривая проходит ровно через провис.
      path
        ..moveTo(i * width, 0)
        ..quadraticBezierTo((i + 0.5) * width, _sag * 2, (i + 1) * width, 0);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = wire,
    );
    for (var i = 0; i < swags * _perSwag; i++) {
      final u = (i % _perSwag + 0.5) / _perSwag;
      _paintBulb(
        canvas,
        bulbs[i % bulbs.length],
        Offset((i ~/ _perSwag + u) * width, 4 * u * (1 - u) * _sag),
        lean: (u - 0.5) * -pi / 5,
        // Лампочки мигают вразнобой.
        wave: sin((seconds.value + (i * 7 % 11) * 0.43) * pi / _period),
      );
    }
  }

  void _paintBulb(
    Canvas canvas,
    ui.Image image,
    Offset at, {
    required double lean,
    required double wave,
  }) {
    final light = 0.81 + 0.19 * wave;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(lean + wave * 7 * pi / 180)
      ..drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        const Rect.fromLTWH(-_bulb / 2, -3, _bulb, _bulb),
        Paint()
          ..filterQuality = FilterQuality.medium
          ..colorFilter = ColorFilter.mode(
            Color.from(alpha: 1, red: light, green: light, blue: light),
            BlendMode.modulate,
          ),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(GarlandPainter old) =>
      !listEquals(old.bulbs, bulbs) || old.wire != wire;
}
