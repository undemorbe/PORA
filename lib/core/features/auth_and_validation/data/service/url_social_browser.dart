import 'package:flutter/foundation.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/social_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/service/social_browser.dart';
import 'package:pora/core/internal/logging/logger.dart';
import 'package:url_launcher/url_launcher.dart';

/// На iOS Google и Apple открываются поверх приложения. На Android — в
/// обычном браузере: встроенная вкладка живёт в задаче приложения, и возврат
/// по `pora://` создал бы второй экземпляр `MainActivity`.
class UrlSocialBrowser implements SocialBrowser {
  const UrlSocialBrowser();

  static bool get _isIOS => defaultTargetPlatform == TargetPlatform.iOS;

  static const _allowedSchemes = {'https', 'tg'};

  @override
  Future<bool> open(PendingSocialAuth pending) async {
    final uri = Uri.tryParse(pending.url.trim());
    if (uri == null || !_allowedSchemes.contains(uri.scheme.toLowerCase())) {
      Logger.talker.warning('Blocked social auth URL with unsupported scheme');
      return false;
    }
    final inApp = _isIOS && pending.provider != SocialProvider.telegram;
    try {
      return await launchUrl(
        uri,
        mode: inApp
            ? LaunchMode.inAppBrowserView
            : LaunchMode.externalApplication,
      );
    } catch (e, s) {
      Logger.talker.handle(e, s);
      return false;
    }
  }

  @override
  Future<void> close() async {
    if (_isIOS) await closeInAppWebView();
  }
}
