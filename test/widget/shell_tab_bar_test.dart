import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/shell/domain/liquid_glass.dart';
import 'package:pora/core/features/shell/presentation/widgets/glass_tab_bar.dart';
import 'package:pora/core/features/shell/presentation/widgets/shell_tab_bar.dart';
import 'package:pora/core/internal/widgets/under_bar_inset.dart';

import '../helpers/pora_harness.dart';

void main() {
  test('liquid glass only on iOS 26 and newer', () {
    bool glass(String version, {bool isIOS = true}) =>
        supportsLiquidGlass(isIOS: isIOS, osVersion: version);

    expect(glass('Version 26.0 (Build 23A341)'), isTrue);
    expect(glass('Version 27.2 (Build 24C50)'), isTrue);
    expect(glass('Version 18.6 (Build 22G86)'), isFalse);
    expect(glass(''), isFalse);
    expect(glass('Version 27.2 (Build 24C50)', isIOS: false), isFalse);
  });

  Widget screen({
    required bool glass,
    int selected = 0,
    ValueChanged<int>? onSelected,
    void Function(BuildContext)? onBody,
  }) => Scaffold(
    extendBody: glass,
    body: Builder(
      builder: (context) {
        onBody?.call(context);
        return const SizedBox.expand();
      },
    ),
    bottomNavigationBar: ShellTabBar(
      glass: glass,
      selected: selected,
      onSelected: onSelected ?? (_) {},
    ),
  );

  testWidgets('without glass: the usual bar, nothing passes under it', (
    t,
  ) async {
    var tapped = -1;
    var inset = -1.0;
    await pumpScreen(
      t,
      screen(
        glass: false,
        onSelected: (i) => tapped = i,
        onBody: (context) => inset = underBarInset(context),
      ),
    );
    expect(find.byType(NavigationBar), findsOne);
    expect(inset, 0);
    await t.tap(find.text('Профиль'));
    expect(tapped, 2);
  });

  testWidgets('glass: content passes under, taps and changes go both ways', (
    t,
  ) async {
    final messenger = t.binding.defaultBinaryMessenger;
    final updates = <Map<Object?, Object?>>[];
    late MethodChannel bar;
    messenger.setMockMethodCallHandler(SystemChannels.platform_views, (
      call,
    ) async {
      if (call.method != 'create') return null;
      final id = (call.arguments as Map)['id'];
      bar = MethodChannel('${GlassTabBar.viewType}/$id');
      messenger.setMockMethodCallHandler(bar, (call) async {
        updates.add(call.arguments as Map<Object?, Object?>);
        return null;
      });
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(
        SystemChannels.platform_views,
        null,
      ),
    );

    final selected = ValueNotifier(0);
    addTearDown(selected.dispose);
    var inset = 0.0;
    await pumpScreen(
      t,
      ValueListenableBuilder(
        valueListenable: selected,
        builder: (_, value, _) => screen(
          glass: true,
          selected: value,
          onSelected: (i) => selected.value = i,
          onBody: (context) => inset = underBarInset(context),
        ),
      ),
    );
    expect(find.byType(NavigationBar), findsNothing);
    expect(inset, GlassTabBar.height);
    expect(updates.last['selected'], 0);
    expect(updates.last['labels'], hasLength(3));

    await messenger.handlePlatformMessage(
      bar.name,
      const StandardMethodCodec().encodeMethodCall(
        const MethodCall('selected', 2),
      ),
      (_) {},
    );
    await t.pump();
    expect(selected.value, 2);
    expect(updates.last['selected'], 2);
    final sent = updates.length;
    await t.pump();
    expect(updates, hasLength(sent));
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
