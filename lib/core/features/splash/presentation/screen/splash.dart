import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/catalog/domain/product_catalog.dart';
import 'package:pora/core/features/catalog/presentation/product_art.dart';
import 'package:pora/core/features/splash/domain/start_route.dart';
import 'package:pora/core/internal/bootstrap/app_bootstrap.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';

/// Показывается, только пока приложение загружается. Своей задержки нет.
@RoutePage()
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  Timer? _slowTimer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _slowTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _slow = true);
    });
    _open();
  }

  Future<void> _open() async {
    await AppBootstrap.instance.ready;
    if (!mounted) return;
    await context.router.replaceAll([startRoute()]);
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ProductArt(ProductCatalog.fallback, size: 96),
            const SizedBox(height: PoraSpacing.md),
            const Text(
              'Pora',
              style: TextStyle(fontSize: 40, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: PoraSpacing.sm),
            SizedBox(
              height: 48,
              child: _slow
                  ? Text(
                      context.l10n.splashLoadingSlow,
                      textAlign: TextAlign.center,
                      style: PoraText.body.copyWith(
                        color: context.colors.textMuted,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
