import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/catalog/domain/product_catalog.dart';
import 'package:pora/core/features/catalog/presentation/product_art.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/themes_colors/light_colors/app_colors.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';

/// QR приглашения: круглые точки, фирменные «глаза», сумка в центре и продукты
/// по углам.
///
/// Подложка белая, а точки тёмные в обеих темах — иначе камера код не считает.
/// Уровень коррекции Q с запасом покрывает модули, спрятанные под сумкой.
class InviteQr extends StatelessWidget {
  const InviteQr({super.key, required this.data});

  final String data;

  static const _size = 264.0;
  static const _plate = 228.0;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Center(
      child: SizedBox.square(
        dimension: _size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                color: context.colors.primaryTint,
                borderRadius: PoraRadii.tile,
              ),
            ),
            Container(
              width: _plate,
              height: _plate,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: PoraRadii.tile,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _QrPainter(data)),
                  ),
                  ProductArt(ProductCatalog.fallback, size: 46),
                ],
              ),
            ),
            for (final (i, corner) in _corners.indexed)
              Positioned.fill(
                child: Align(
                  alignment: corner.at,
                  child: _PopIn(
                    delay: still ? null : i,
                    child: Transform.rotate(
                      angle: corner.angle,
                      child: ProductArt(
                        ProductCatalog.match(corner.product),
                        size: 48,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Продукты заходят только на пустое поле вокруг кода.
  static const _corners = [
    (at: Alignment(-1.12, -1.12), product: 'banana', angle: -0.2),
    (at: Alignment(1.12, -1.12), product: 'milk', angle: 0.2),
    (at: Alignment(-1.12, 1.12), product: 'bread', angle: 0.15),
    (at: Alignment(1.12, 1.12), product: 'tomato', angle: -0.15),
  ];
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.data)
    : _image = QrImage(
        QrCode.fromData(data: data, errorCorrectLevel: QrErrorCorrectLevel.Q),
      );

  final String data;
  final QrImage _image;

  /// Пустое поле вокруг кода, в модулях — по стандарту.
  static const _quiet = 4;

  /// Сторона «глаза», в модулях.
  static const _eye = 7;

  /// Доля стороны кода, оставленная пустой под картинку.
  static const _hole = 0.24;

  @override
  void paint(Canvas canvas, Size size) {
    final count = _image.moduleCount;
    final module = size.width / (count + _quiet * 2);
    final mid = (count - 1) / 2;
    final dot = Paint()..color = PoraColors.ink;
    canvas.translate(_quiet * module, _quiet * module);

    for (var y = 0; y < count; y++) {
      for (var x = 0; x < count; x++) {
        final inHole =
            math.max((x - mid).abs(), (y - mid).abs()) < count * _hole / 2;
        if (inHole || _isEye(x, y, count) || !_image.isDark(y, x)) continue;
        canvas.drawCircle(
          Offset((x + 0.5) * module, (y + 0.5) * module),
          module * 0.48,
          dot,
        );
      }
    }
    final far = (count - _eye) * module;
    for (final at in [Offset.zero, Offset(far, 0), Offset(0, far)]) {
      _paintEye(canvas, at, module);
    }
  }

  bool _isEye(int x, int y, int count) {
    final left = x < _eye, top = y < _eye;
    return left && top || left && y >= count - _eye || top && x >= count - _eye;
  }

  /// Кольцо толщиной в модуль и сердцевина 3×3 — пропорции по стандарту.
  void _paintEye(Canvas canvas, Offset at, double module) {
    final paint = Paint()..color = PoraColors.primary;
    RRect ring(double inset, double radius) => RRect.fromRectAndRadius(
      (at & Size.square(_eye * module)).deflate(inset * module),
      Radius.circular(radius * module),
    );
    canvas
      ..drawDRRect(ring(0, 2.2), ring(1, 1.2), paint)
      ..drawRRect(ring(2, 1), paint);
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.data != data;
}

/// Появление по очереди. `delay == null` — сразу на месте.
class _PopIn extends StatelessWidget {
  const _PopIn({required this.delay, required this.child});

  final int? delay;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final delay = this.delay;
    if (delay == null) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 360 + 90 * delay),
      curve: Interval(
        90 * delay / (360 + 90 * delay),
        1,
        curve: Curves.easeOutBack,
      ),
      builder: (_, t, child) => Transform.scale(scale: t, child: child),
      child: child,
    );
  }
}
