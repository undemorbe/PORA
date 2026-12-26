import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/shell/data/exit_confirm_prefs.dart';
import 'package:pora/core/features/shell/presentation/widgets/exit_confirm_scope.dart';
import 'package:pora/core/internal/localization/l10n/generated/app_localizations.dart';

import '../helpers/fake_local_db.dart';

void main() {
  late ExitConfirmPrefs prefs;
  late int exits;

  setUp(() {
    prefs = ExitConfirmPrefs(FakeLocalDB());
    exits = 0;
  });

  Future<AppLocalizations> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: ExitConfirmScope(
          prefs: prefs,
          onExit: () async => exits++,
          child: const Scaffold(body: Text('home')),
        ),
      ),
    );
    return AppLocalizations.of(tester.element(find.text('home')))!;
  }

  Future<void> pressBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  testWidgets('back asks before closing the app', (tester) async {
    final l = await pump(tester);
    await pressBack(tester);

    expect(find.text(l.exitConfirmTitle), findsOneWidget);
    expect(exits, 0);
  });

  testWidgets('cancel keeps the app open', (tester) async {
    final l = await pump(tester);
    await pressBack(tester);
    await tester.tap(find.text(l.cancel));
    await tester.pumpAndSettle();

    expect(find.text(l.exitConfirmTitle), findsNothing);
    expect(find.text('home'), findsOneWidget);
    expect(exits, 0);
  });

  testWidgets('confirm closes the app', (tester) async {
    final l = await pump(tester);
    await pressBack(tester);
    await tester.tap(find.text(l.exitConfirmAction));
    await tester.pumpAndSettle();

    expect(exits, 1);
  });

  testWidgets('back on the open dialog only closes the dialog', (tester) async {
    final l = await pump(tester);
    await pressBack(tester);
    await pressBack(tester);

    expect(find.text(l.exitConfirmTitle), findsNothing);
    expect(exits, 0);
  });

  testWidgets('with the setting off, back closes the app at once', (
    tester,
  ) async {
    await prefs.setEnabled(false);
    final l = await pump(tester);
    await pressBack(tester);

    expect(find.text(l.exitConfirmTitle), findsNothing);
    expect(exits, 1);
  });
}
