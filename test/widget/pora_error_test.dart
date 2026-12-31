import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/failure_text.dart';
import 'package:pora/core/internal/localization/l10n/generated/app_localizations.dart';
import 'package:pora/core/internal/widgets/pora_error.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';

import '../helpers/pora_harness.dart';

final _l = lookupAppLocalizations(const Locale('ru'));

Widget _app(
  Widget child, {
  double textScale = 1,
  Brightness brightness = Brightness.light,
}) => MaterialApp(
  locale: const Locale('ru'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: ThemeData(brightness: brightness),
  builder: (context, app) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(textScale)),
    child: app!,
  ),
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

Widget _button(void Function(BuildContext) onPressed) => Builder(
  builder: (context) =>
      TextButton(onPressed: () => onPressed(context), child: const Text('go')),
);

void main() {
  // Не внутри теста: уведомление о смене шрифтов приходит позже загрузки и
  // оставляло бы запланированный кадр после конца теста.
  setUpAll(loadPoraFonts);

  testWidgets('блок ошибки: причина, совет и повтор', (t) async {
    var retries = 0;
    await t.pumpWidget(
      _app(
        PoraErrorCard(
          FailureText.of(_l, const NetworkFailure('raw')),
          onRetry: () => retries++,
        ),
      ),
    );
    expect(find.text(_l.errorNetwork), findsOneWidget);
    expect(find.text(_l.errorNetworkHint), findsOneWidget);
    await t.tap(find.text(_l.retry));
    expect(retries, 1);
  });

  testWidgets('если повтор не поможет, кнопки нет', (t) async {
    const limit = ApiFailure(code: ApiErrorCode.aiLimitReached, message: 'raw');
    await t.pumpWidget(
      _app(PoraErrorCard(FailureText.of(_l, limit), onRetry: () {})),
    );
    expect(find.text(_l.errorAiLimit), findsOneWidget);
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('блок появляется плавно, а не скачком', (t) async {
    final text = FailureText.of(_l, const TimeoutFailure());
    double height() => t.getSize(find.byType(PoraErrorSlot)).height;
    await t.pumpWidget(_app(const PoraErrorSlot(null)));
    expect(height(), 0);
    await t.pumpWidget(_app(PoraErrorSlot(text)));
    await t.pump(const Duration(milliseconds: 60));
    final middle = height();
    await t.pumpAndSettle();
    expect(middle, lessThan(height()));
  });

  for (final brightness in Brightness.values) {
    testWidgets('снекбар с крупным шрифтом помещается, $brightness', (t) async {
      t.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      var retries = 0;
      await t.pumpWidget(
        _app(
          _button(
            (context) => PoraSnackbar.failure(
              context,
              const UnexpectedFailure('raw'),
              title: _l.changeFailed,
              onRetry: () => retries++,
            ),
          ),
          textScale: 2,
          brightness: brightness,
        ),
      );
      await t.tap(find.text('go'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(
        find.text(_l.errorLine(_l.changeFailed, _l.errorUnknownHint)),
        findsOneWidget,
      );
      await t.tap(find.text(_l.retry));
      await t.pumpAndSettle();
      expect(retries, 1);
      expect(find.byType(SnackBar), findsNothing);
    });
  }

  testWidgets('новый снекбар заменяет прежний', (t) async {
    var n = 0;
    await t.pumpWidget(
      _app(
        _button(
          (context) => PoraSnackbar.show(
            context,
            message: 'сообщение ${++n}',
            type: PoraSnackType.success,
          ),
        ),
      ),
    );
    await t.tap(find.text('go'));
    await t.pumpAndSettle();
    await t.tap(find.text('go'));
    await t.pumpAndSettle();
    expect(find.text('сообщение 1'), findsNothing);
    expect(find.text('сообщение 2'), findsOneWidget);
  });

  testWidgets('в шторке сообщение видно поверх неё и само уходит', (t) async {
    await t.pumpWidget(
      _app(
        _button(
          (context) => showModalBottomSheet<void>(
            context: context,
            builder: (_) => SizedBox(
              height: 300,
              child: _button(
                (sheet) =>
                    PoraSnackbar.failure(sheet, const NetworkFailure('raw')),
              ),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('go'));
    await t.pumpAndSettle();
    await t.tap(find.text('go').last);
    await t.pumpAndSettle();

    final message = FailureText.of(_l, const NetworkFailure('raw')).line(_l);
    expect(find.text(message).hitTestable(), findsOneWidget);
    await t.pump(const Duration(seconds: 7));
    await t.pumpAndSettle();
    expect(find.text(message), findsNothing);
  });

  for (final (mode, dark, scale) in [
    ('light', false, 1.0),
    ('dark', true, 1.0),
    ('large', false, 2.0),
  ]) {
    testWidgets('ошибки умещаются на маленьком экране: $mode', (t) async {
      await pumpScreen(
        t,
        Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                PoraErrorCard(
                  FailureText(
                    _l.errorRecipePage,
                    _l.errorRecipePageHint,
                    FailureRemedy.retry,
                  ),
                  onRetry: () {},
                ),
                const SizedBox(height: 12),
                PoraErrorCard(
                  FailureText(_l.errorAiLimit, _l.errorAiLimitHint),
                ),
                _button(
                  (c) => PoraSnackbar.failure(
                    c,
                    const NetworkFailure('raw'),
                    onRetry: () {},
                  ),
                ),
              ],
            ),
          ),
        ),
        dark: dark,
        textScale: scale,
      );
      await t.scrollUntilVisible(find.text('go'), 100);
      await t.tap(find.text('go'));
      await t.pumpAndSettle();
      expect(find.text(_l.retry).hitTestable(), findsWidgets);
      await shot(t, 'errors-$mode');
      expect(t.takeException(), isNull);
      await t.pumpAndSettle(const Duration(seconds: 8));
    });

    testWidgets('экран не загрузился: $mode', (t) async {
      await pumpScreen(
        t,
        Scaffold(
          body: PoraFailureMessage(const NetworkFailure('raw'), onRetry: () {}),
        ),
        dark: dark,
        textScale: scale,
      );
      expect(find.text(_l.errorNetwork), findsOneWidget);
      await shot(t, 'failure-$mode');
      expect(t.takeException(), isNull);
    });
  }
}
