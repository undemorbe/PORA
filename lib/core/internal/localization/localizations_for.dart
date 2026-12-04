import 'package:flutter/widgets.dart' show Locale;
import 'package:pora/core/internal/localization/l10n/generated/app_localizations.dart';

/// Строки без BuildContext. `lookupAppLocalizations` бросает FlutterError на
/// неподдерживаемой локали (`es`, `zh-Hans` и т.п.) — берём языковой код и
/// откатываемся на `en`.
AppLocalizations localizationsFor(String localeCode) {
  final locale = Locale(localeCode.split(RegExp('[-_]')).first);
  return lookupAppLocalizations(
    AppLocalizations.delegate.isSupported(locale) ? locale : const Locale('en'),
  );
}
