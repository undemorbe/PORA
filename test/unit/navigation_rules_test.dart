import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/invitation/domain/invite_code.dart';
import 'package:pora/core/features/splash/domain/start_route.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/router/guard/auth_state.dart';

void main() {
  test('start screen: lists when signed in, login and password otherwise', () {
    final auth = AuthState();
    expect(startRoute(auth), isA<PasswordAuthRoute>());
    auth.setAuthenticated();
    expect(startRoute(auth), isA<MainShellRoute>());
    auth.setUnauthenticated();
    expect(startRoute(auth), isA<PasswordAuthRoute>());
    auth.dispose();
  });

  test('invite code: raw code or the whole link', () {
    expect(parseInviteCode('  aB3dEf9K '), 'aB3dEf9K');
    expect(parseInviteCode('https://x.app/invite/aB3dEf9K?a=1'), 'aB3dEf9K');
    expect(parseInviteCode('https://x.app/invite/aB3dEf9K/'), 'aB3dEf9K');
  });

  test('invite code: nothing that could change the request path', () {
    for (final bad in [
      '',
      'ab',
      '..',
      'ab cd ef',
      'код1234',
      'a%2Fb1234',
      '/',
    ]) {
      expect(parseInviteCode(bad), isNull, reason: bad);
    }
  });
}
