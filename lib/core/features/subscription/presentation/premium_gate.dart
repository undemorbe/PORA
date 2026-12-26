import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:pora/core/features/subscription/domain/entity/premium_feature.dart';
import 'package:pora/core/features/subscription/presentation/store/subscription_store.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';

/// Пускает дальше с Premium, иначе показывает экран подписки. Если нужна
/// [feature], тариф должен её включать.
/// `true` — доступ есть (или его только что купили).
/// [source] — откуда пришли, для аналитики.
Future<bool> ensurePremium(
  BuildContext context, {
  required String source,
  PremiumFeature? feature,
}) async {
  final store = GetIt.I<SubscriptionStore>();
  if (await store.hasPremium(feature)) return true;
  if (!context.mounted) return false;
  await context.router.push(PremiumRoute(source: source, feature: feature));
  return store.status?.allows(feature) ?? false;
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
