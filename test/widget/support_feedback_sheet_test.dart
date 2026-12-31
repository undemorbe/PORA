import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/settings/domain/entity/feedback_kind.dart';
import 'package:pora/core/features/settings/presentation/widgets/support_message_bottom_bar.dart';
import 'package:pora/core/internal/errors/failure.dart';

import '../helpers/pora_harness.dart';

void main() {
  FeedbackKind? sentKind;
  String? sentText;

  Future<void> openSheet(WidgetTester tester, {Failure? failure}) async {
    sentKind = null;
    sentText = null;
    await pumpScreen(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => showSupportMessageSheet(
                context,
                onSend: (kind, text) async {
                  sentKind = kind;
                  sentText = text;
                  return failure;
                },
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      size: const Size(400, 900),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('defaults to the problem kind', (tester) async {
    await openSheet(tester);
    await tester.enterText(find.byType(TextField), 'broken');
    await tester.pump();
    await tester.tap(find.text('Отправить').last);
    await tester.pump();
    expect(sentKind, FeedbackKind.problem);
    expect(sentText, 'broken');
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('sends the selected idea kind', (tester) async {
    await openSheet(tester);
    await tester.tap(find.byKey(const Key('feedback-kind-idea')));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'dark mode');
    await tester.pump();
    await tester.tap(find.text('Отправить').last);
    await tester.pump();
    expect(sentKind, FeedbackKind.idea);
    expect(sentText, 'dark mode');
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('ошибка видна в шторке, текст письма остаётся', (tester) async {
    await openSheet(tester, failure: const NetworkFailure('raw text'));
    await tester.enterText(find.byType(TextField), 'broken');
    await tester.pump();
    await tester.tap(find.text('Отправить').last);
    await tester.pumpAndSettle();
    expect(find.text('Нет интернета').hitTestable(), findsOneWidget);
    expect(find.textContaining('raw text'), findsNothing);
    expect(find.text('broken'), findsOneWidget);
    sentText = null;
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(sentText, 'broken');
  });
}
