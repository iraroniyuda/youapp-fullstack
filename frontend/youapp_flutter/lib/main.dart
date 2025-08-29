import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app_routes.dart';
import 'core/navigation/route_observer.dart';
import 'core/theme/app_theme.dart';
import 'modules/app_binding.dart';

void main() => runApp(const YouApp());

class YouApp extends StatelessWidget {
  const YouApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      initialRoute: AppRoutes.login,
      getPages: AppRoutes.pages,
      initialBinding: AppBinding(),

      navigatorObservers: [routeObserver],

      builder: (context, child) => Container(
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: child,
      ),
    );
  }
}
