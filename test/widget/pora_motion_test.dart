import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/catalog/domain/product_catalog.dart';
import 'package:pora/core/features/catalog/presentation/product_art.dart';
import 'package:pora/core/features/lists/presentation/widgets/product_swap.dart';
import 'package:pora/core/features/predictions_ai/presentation/widgets/pora_chat_widgets.dart';
import 'package:pora/core/internal/widgets/pora_message.dart';
import 'package:pora/core/internal/widgets/pora_motion.dart';

import '../helpers/pora_harness.dart';

Widget _app(Widget child, {bool still = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: still),
    child: Scaffold(body: Center(child: child)),
  ),
);

String _asset(WidgetTester t) =>
    (t.widget<Image>(find.byType(Image)).image as AssetImage).assetName;

void main() {
  test('every clip is rendered, with a still for reduced motion', () {
    for (final clip in PoraClip.values) {
      expect(File(clip.animated).existsSync(), isTrue, reason: clip.animated);
      expect(File(clip.still).existsSync(), isTrue, reason: clip.still);
    }
  });

  test('a failure without a network shows the unplugged cord', () {
    expect(PoraClip.failure(online: false), PoraClip.offline);
    expect(PoraClip.failure(online: true), PoraClip.error);
  });

  testWidgets('plays the clip; reduced motion gets a still', (t) async {
    await t.pumpWidget(_app(const PoraMotion(PoraClip.bell)));
    expect(_asset(t), PoraClip.bell.animated);

    await t.pumpWidget(_app(const PoraMotion(PoraClip.bell), still: true));
    expect(_asset(t), PoraClip.bell.still);
  });

  testWidgets('a tap makes the figure hop and land in place', (t) async {
    await t.pumpWidget(_app(const PoraMotion(PoraClip.empty)));
    await t.pumpAndSettle();
    final rest = t.getCenter(find.byType(Image));

    await t.tap(find.byType(PoraMotion));
    await t.pump();
    await t.pump(PoraMotion.hopDuration ~/ 2);
    expect(t.getCenter(find.byType(Image)).dy, lessThan(rest.dy));

    await t.pumpAndSettle();
    expect(t.getCenter(find.byType(Image)), rest);
  });

  testWidgets('reduced motion: a tap moves nothing', (t) async {
    await t.pumpWidget(_app(const PoraMotion(PoraClip.empty), still: true));
    final rest = t.getCenter(find.byType(Image));
    await t.tap(find.byType(PoraMotion));
    await t.pump();
    await t.pump(PoraMotion.hopDuration ~/ 2);
    expect(t.getCenter(find.byType(Image)), rest);
  });

  testWidgets('loader stays hidden while the wait is short', (t) async {
    double opacity() => t
        .widget<FadeTransition>(
          // Внешняя прозрачность — сам загрузчик, внутренняя — картинка.
          find
              .descendant(
                of: find.byType(PoraLoader),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;
    await t.pumpWidget(_app(const PoraLoader()));
    await t.pump(const Duration(milliseconds: 120));
    expect(opacity(), 0);
    await t.pump(const Duration(seconds: 1));
    expect(opacity(), 1);
  });

  testWidgets('chat without messages is opened by the helper', (t) async {
    String? sent;
    await t.pumpWidget(
      _app(
        ChatEmptyState(
          samples: const ['Что приготовить?'],
          onSampleTap: (s) => sent = s,
        ),
      ),
    );
    expect(_asset(t), PoraClip.helper.animated);
    await t.tap(find.text('Что приготовить?'));
    expect(sent, 'Что приготовить?');
  });

  testWidgets('bought product turns grey, the picture stays', (t) async {
    final kind = ProductCatalog.match('Молоко');
    await t.pumpWidget(_app(ProductArt(kind, size: 60)));
    expect(find.byType(ColorFiltered), findsNothing);

    await t.pumpWidget(_app(ProductArt(kind, size: 60, muted: true)));
    expect(find.byType(ColorFiltered), findsOne);
    final image = t.widget<Image>(find.byType(Image)).image as ResizeImage;
    expect(
      (image.imageProvider as AssetImage).assetName,
      'assets/products3d/${kind.art}.webp',
    );
  });

  testWidgets('message shows its own clip', (t) async {
    await t.pumpWidget(
      _app(const PoraMessage(clip: PoraClip.search, title: 'Пусто')),
    );
    expect(_asset(t), PoraClip.search.animated);
  });

  testWidgets('product swap: the old one leaves, only the new one stays', (
    t,
  ) async {
    Widget swap(String id, {bool still = false}) => _app(
      ProductSwap(id: id, child: Text('art-$id')),
      still: still,
    );
    await t.pumpWidget(swap('a'));
    await t.pumpWidget(swap('b'));
    await t.pump(const Duration(milliseconds: 60));
    expect(find.text('art-a'), findsOne);
    expect(find.text('art-b'), findsOne);
    await t.pumpAndSettle();
    expect(find.text('art-a'), findsNothing);
    expect(find.text('art-b'), findsOne);

    await t.pumpWidget(swap('c', still: true));
    await t.pumpAndSettle();
    expect(find.text('art-b'), findsNothing);
  });

  group('state screens fit', () {
    setUpAll(loadPoraFonts);

    for (final clip in PoraClip.values) {
      for (final (mode, scale, dark, size) in [
        ('light', 1.0, false, const Size(390, 844)),
        ('dark', 1.0, true, const Size(390, 844)),
        ('large', 1.6, false, const Size(320, 640)),
      ]) {
        testWidgets('${clip.name}: $mode', (t) async {
          await pumpScreen(
            t,
            Scaffold(
              body: Center(
                child: PoraMessage(
                  clip: clip,
                  title: 'Не удалось загрузить списки',
                  subtitle: 'Проверьте подключение к интернету',
                  actionLabel: 'Повторить',
                  onAction: () {},
                ),
              ),
            ),
            size: size,
            textScale: scale,
            dark: dark,
          );
          await shot(t, 'state-${clip.name}-$mode');
          expect(t.takeException(), isNull);
        });
      }
    }
  });
}
