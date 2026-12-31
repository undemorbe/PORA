import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/auth_and_validation/data/service/url_social_browser.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/social_auth.dart';
import 'package:pora/core/internal/links/uri_launcher.dart';

void main() {
  group('UriLauncherImpl scheme allowlist', () {
    final launcher = UriLauncherImpl();

    test('blocks javascript, file, and custom schemes', () async {
      for (final uri in [
        'javascript:alert(1)',
        'file:///etc/passwd',
        'tel:+1234567890',
        'data:text/html,<script>alert(1)</script>',
      ]) {
        await expectLater(
          launcher.launchUri(uri: uri),
          throwsA(isA<ArgumentError>()),
        );
      }
    });
  });

  group('UrlSocialBrowser scheme allowlist', () {
    const browser = UrlSocialBrowser();

    test('returns false for non-https/tg schemes', () async {
      final pending = PendingSocialAuth(
        provider: SocialProvider.google,
        purpose: SocialPurpose.signIn,
        secret: 's',
        url: 'javascript:alert(1)',
        expiresAt: DateTime.now().add(const Duration(minutes: 5)),
      );
      expect(await browser.open(pending), isFalse);
    });
  });
}
