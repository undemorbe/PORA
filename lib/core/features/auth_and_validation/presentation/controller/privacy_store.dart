import 'package:get_it/get_it.dart';
import 'package:mobx/mobx.dart';
import 'package:pora/core/internal/links/site_links.dart';
import 'package:pora/core/internal/links/uri_launcher.dart';
part 'privacy_store.g.dart';

class PrivacyStore = _PrivacyStoreBase with _$PrivacyStore;

abstract class _PrivacyStoreBase with Store {
  @action
  Future<void> openPrivacy() => _open(SiteLinks.privacy);

  @action
  Future<void> openTerms() => _open(SiteLinks.terms);

  @action
  Future<void> openRights() => _open(SiteLinks.rights);

  Future<void> _open(String uri) =>
      GetIt.I.get<IUriLauncher>().launchUri(uri: uri);
}
