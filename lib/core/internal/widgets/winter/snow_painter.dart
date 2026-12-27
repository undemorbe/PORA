import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

class _Flake {
  _Flake(Random random, double width, this.y)
    : x = random.nextDouble() * width,
      kind = random.nextInt(SnowField.kinds),
      phase = random.nextDouble() * 2 * pi,
      spin = (3 + random.nextDouble() * 5) * (random.nextBool() ? 1 : -1),
      // Квадрат — чтобы крупных ближних снежинок было мало.
      near = pow(random.nextDouble(), 2).toDouble();

  double x;
  double y;
  final int kind;
  final double phase;
  final double spin;

  /// Глубина 0…1: ближние крупнее, быстрее и ярче.
  final double near;

  double get size => 9 + near * 27;
  double get speed => 20 + near * 44;
  double get alpha => 0.72 + near * 0.26;
}

/// Снежинки: где они сейчас и как падают.
class SnowField {
  SnowField({required this.areaPerFlake, Random? random})
    : _random = random ?? Random();

  /// Лист `snow.webp`: строка — вид, столбец — поворот вокруг вертикали.
  static const kinds = 2;
  static const turns = 16;
  static const cell = 96.0;
  static const _maxFlakes = 54;

  /// Одна снежинка на столько точек экрана.
  final double areaPerFlake;
  final Random _random;
  final _flakes = <_Flake>[];
  Size _size = Size.zero;
  double _time = 0;

  int get count => _flakes.length;

  void resize(Size size) {
    if (size == _size) return;
    _size = size;
    final wanted = min(
      _maxFlakes,
      (size.width * size.height / areaPerFlake).round(),
    );
    if (_flakes.length > wanted) _flakes.length = wanted;
    while (_flakes.length < wanted) {
      _flakes.add(
        _Flake(_random, size.width, _random.nextDouble() * size.height),
      );
    }
  }

  void advance(double seconds) {
    _time += seconds;
    for (var i = 0; i < _flakes.length; i++) {
      final f = _flakes[i];
      f.y += f.speed * seconds;
      f.x += _sway(f) * 14 * seconds;
      if (f.y > _size.height + f.size) {
        _flakes[i] = _Flake(_random, _size.width, -40);
      }
    }
  }

  double _sway(_Flake f) => sin(_time / 1.4 + f.phase);

  void paint(Canvas canvas, ui.Image sheet, Color tint) {
    canvas.drawAtlas(
      sheet,
      [
        for (final f in _flakes)
          RSTransform.fromComponents(
            rotation: f.phase + _sway(f) * 0.5,
            scale: f.size / cell,
            anchorX: cell / 2,
            anchorY: cell / 2,
            translateX: f.x,
            translateY: f.y,
          ),
      ],
      [
        for (final f in _flakes)
          Rect.fromLTWH(
            ((_time * f.spin + f.phase * turns) % turns).floor() * cell,
            f.kind * cell,
            cell,
            cell,
          ),
      ],
      [for (final f in _flakes) tint.withValues(alpha: f.alpha)],
      BlendMode.modulate,
      null,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }
}

class SnowPainter extends CustomPainter {
  SnowPainter({
    required this.field,
    required this.sheet,
    required this.tint,
    required Listenable frame,
  }) : super(repaint: frame);

  final SnowField field;
  final ui.Image sheet;
  final Color tint;

  @override
  void paint(Canvas canvas, Size size) {
    field.resize(size);
    canvas.clipRect(Offset.zero & size);
    field.paint(canvas, sheet, tint);
  }

  @override
  bool shouldRepaint(SnowPainter old) =>
      old.sheet != sheet || old.tint != tint || old.field != field;
}
