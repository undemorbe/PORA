import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:pora/core/internal/app/app.dart';
import 'package:pora/core/internal/bootstrap/app_bootstrap.dart';
import 'package:pora/core/internal/di/injection_container.dart';
import 'package:pora/core/internal/errors/error_zone.dart';
import 'package:pora/core/internal/feedback/pora_binding.dart';

void main() {
  ErrorZone.run(() async {
    PoraBinding.ensureInitialized();
    final injectionContainer = InjectionContainer();
    await injectionContainer.init();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
      ),
    );
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    AppBootstrap.instance.start(injectionContainer);
    runApp(MainApp(injectionContainer: injectionContainer));
  });
}
