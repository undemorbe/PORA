import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:pora/core/features/subscription/presentation/store/subscription_store.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';

/// Пускает дальше с Premium, иначе показывает экран подписки.
/// `true` — Premium есть (или его только что купили).
/// [source] — откуда пришли, для аналитики.
Future<bool> ensurePremium(
  BuildContext context, {
  required String source,
}) async {
  final store = GetIt.I<SubscriptionStore>();
  if (await store.hasPremium()) return true;
  if (!context.mounted) return false;
  await context.router.push(PremiumRoute(source: source));
  return store.isPremium;
}

/// Пускает дальше, если лимит списков не исчерпан, иначе показывает
/// экран подписки.
Future<bool> ensureCanCreateList(BuildContext context) async {
  final store = GetIt.I<SubscriptionStore>();
  if (await store.canCreateList()) return true;
  if (!context.mounted) return false;
  await context.router.push(PremiumRoute(source: 'list_limit'));
  return store.isPremium;
}
