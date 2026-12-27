import 'dart:async';

import 'package:pora/core/internal/widgets/winter/winter_season.dart';

/// Вид экранов в тестах не зависит от даты запуска: по умолчанию лето.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  WinterSeason.now = () => DateTime(2026, 7);
  await testMain();
}
