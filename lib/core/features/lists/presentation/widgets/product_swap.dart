import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Смена товара в магазине: прежний улетает вниз, в пакет, новый
/// разворачивается к покупателю.
class ProductSwap extends StatelessWidget {
  const ProductSwap({super.key, required this.id, required this.child});

  /// Меняется id — играет переход.
  final String id;
  final Widget child;

  static const _perspective = 0.0018;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 420),
      transitionBuilder: (child, animation) => AnimatedBuilder(
        animation: animation,
        builder: (_, child) => animation.status == AnimationStatus.reverse
            ? _leaving(1 - animation.value, child!)
            : _entering(animation.value, child!),
        child: child,
      ),
      child: KeyedSubtree(key: ValueKey(id), child: child),
    );
  }

  Widget _entering(double t, Widget child) {
    final turn = 1 - Curves.easeOutBack.transform(t);
    return Opacity(
      opacity: Curves.easeOut.transform(math.min(1, t * 2)),
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, _perspective)
          ..rotateY(turn * math.pi / 2)
          ..rotateZ(turn * -0.12),
        child: child,
      ),
    );
  }

  Widget _leaving(double t, Widget child) {
    final fall = Curves.easeInCubic.transform(t);
    final scale = 1 - fall * 0.7;
    return Opacity(
      opacity: 1 - Curves.easeIn.transform(t),
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, _perspective)
          ..translateByDouble(0, fall * 180, 0, 1)
          ..rotateX(fall * -1.1)
          ..rotateZ(fall * 0.35)
          ..scaleByDouble(scale, scale, 1, 1),
        child: child,
      ),
    );
  }
}
