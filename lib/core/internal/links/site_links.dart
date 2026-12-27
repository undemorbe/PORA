/// Страницы сайта Pora, на которые ссылается приложение. Адреса публичные и
/// одинаковы для всех сборок, поэтому лежат в коде, а не в `.env`.
abstract final class SiteLinks {
  static const String _root = 'https://pora.milo-studio.org';

  static const String privacy = '$_root/privacy';
  static const String terms = '$_root/terms';
  static const String rights = '$_root/rights';
}
