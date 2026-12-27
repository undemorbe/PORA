import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/settings/presentation/widgets/delete_account_dialog.dart';

import '../helpers/pora_harness.dart';

void main() {
  setUpAll(loadPoraFonts);

  bool? answer;

  Future<void> ask(WidgetTester tester) async {
    answer = null;
    await pumpScreen(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => answer = await confirmDeleteAccount(context),
          child: const Text('open'),
        ),
      ),
      size: const Size(390, 844),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('explains the seven days and asks twice', (tester) async {
    await ask(tester);
    expect(find.textContaining('7 дней'), findsOne);
    await tap(tester, 'Продолжить');
    expect(answer, isNull);
    expect(find.text('Точно удалить аккаунт?'), findsOne);
    await tap(tester, 'Удалить аккаунт');
    expect(answer, isTrue);
  });

  testWidgets('cancelling the first question keeps the account', (
    tester,
  ) async {
    await ask(tester);
    await tap(tester, 'Отмена');
    expect(answer, isFalse);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('cancelling the second question keeps the account', (
    tester,
  ) async {
    await ask(tester);
    await tap(tester, 'Продолжить');
    await tap(tester, 'Отмена');
    expect(answer, isFalse);
  });
}
