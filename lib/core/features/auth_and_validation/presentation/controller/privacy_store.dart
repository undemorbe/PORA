import 'package:get_it/get_it.dart';
import 'package:mobx/mobx.dart';
import 'package:pora/core/internal/links/site_links.dart';
import 'package:pora/core/internal/links/uri_launcher.dart';
part 'privacy_store.g.dart';

class PrivacyStore = _PrivacyStoreBase with _$PrivacyStore;

abstract class _PrivacyStoreBase with Store {
  @action
  Future<void> openPrivacy() async {
    await GetIt.I.get<IUriLauncher>().launchUri(uri: SiteLinks.privacy);
  }
}
