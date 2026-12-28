import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/errors/failure_text.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';

/// Кнопка, которая помогает с этой ошибкой, или `null`, если помочь нечем.
({String label, VoidCallback onPressed})? failureAction(
  BuildContext context,
  FailureText text, {
  VoidCallback? onRetry,
}) {
  switch (text.remedy) {
    case FailureRemedy.retry:
      return onRetry == null
          ? null
          : (label: context.l10n.retry, onPressed: onRetry);
    case FailureRemedy.plans:
      // Снекбар живёт дольше экрана, поэтому роутер берём заранее.
      final router = StackRouterScope.of(context)?.controller;
      return router == null
          ? null
          : (
              label: context.l10n.errorSeePlans,
              onPressed: () => router.push(PremiumRoute(source: 'error')),
            );
    case FailureRemedy.none:
      return null;
  }
}
