import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/shell/data/exit_confirm_prefs.dart';

import '../helpers/fake_local_db.dart';

void main() {
  test('exit confirmation is on until the user turns it off', () async {
    final prefs = ExitConfirmPrefs(FakeLocalDB());
    expect(await prefs.isEnabled(), isTrue);

    await prefs.setEnabled(false);
    expect(await prefs.isEnabled(), isFalse);

    await prefs.setEnabled(true);
    expect(await prefs.isEnabled(), isTrue);
  });
}
