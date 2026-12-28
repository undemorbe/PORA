/// Первая версия iOS, где системная панель вкладок сделана из Liquid Glass.
const _firstGlassVersion = 26;

/// [osVersion] — `Platform.operatingSystemVersion`:
/// `Version 26.1 (Build 23B85)`.
bool supportsLiquidGlass({required bool isIOS, required String osVersion}) {
  if (!isIOS) return false;
  final major = RegExp(r'(\d+)').firstMatch(osVersion)?.group(1);
  return major != null && int.parse(major) >= _firstGlassVersion;
}
