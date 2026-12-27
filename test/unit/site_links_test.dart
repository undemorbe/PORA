import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:pora/core/features/auth_and_validation/presentation/controller/privacy_store.dart';
import 'package:pora/core/internal/links/site_links.dart';
import 'package:pora/core/internal/links/uri_launcher.dart';

class _RecordingLauncher implements IUriLauncher {
  final List<String> opened = [];

  @override
  Future<void> launchUri({required String uri}) async => opened.add(uri);
}

void main() {
  test('политика открывается на сайте Pora', () async {
    final launcher = _RecordingLauncher();
    GetIt.I.registerSingleton<IUriLauncher>(launcher);
    addTearDown(GetIt.I.reset);

    await PrivacyStore().openPrivacy();

    expect(launcher.opened, [SiteLinks.privacy]);
    expect(SiteLinks.privacy, 'https://pora.milo-studio.org/privacy');
  });

  test('условия и права открываются на сайте Pora', () async {
    final launcher = _RecordingLauncher();
    GetIt.I.registerSingleton<IUriLauncher>(launcher);
    addTearDown(GetIt.I.reset);

    await PrivacyStore().openTerms();
    await PrivacyStore().openRights();

    expect(launcher.opened, [
      'https://pora.milo-studio.org/terms',
      'https://pora.milo-studio.org/rights',
    ]);
  });
}
