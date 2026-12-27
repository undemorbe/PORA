import 'package:flutter/foundation.dart';

/// Новогодний вид: с 1 декабря до конца февраля по часам устройства.
/// Те же месяцы, что на сайте (`web/src/domain/season.ts`).
abstract final class WinterSeason {
  @visibleForTesting
  static DateTime Function() now = DateTime.now;

  static bool get isNow => includes(now());

  static bool includes(DateTime date) => const {12, 1, 2}.contains(date.month);
}
