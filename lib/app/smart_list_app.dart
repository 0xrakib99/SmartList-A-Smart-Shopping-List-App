import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/smart_list_controller.dart';
import '../screens/home_shell.dart';
import '../translations/app_translations.dart';
import '../widgets/bazaar_background.dart';
import 'app_theme.dart';

class SmartListApp extends StatelessWidget {
  const SmartListApp({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SmartListController>();
    return Obx(() {
      final mode = controller.themeMode.value;
      final locale = controller.localeCode.value;
      final bazaarTheme = controller.bazaarTheme;
      return GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'SmartList',
        translations: AppTranslations(),
        locale: locale == 'bn'
            ? const Locale('bn', 'BD')
            : const Locale('en', 'US'),
        fallbackLocale: const Locale('en', 'US'),
        themeMode: mode,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        builder: (context, child) =>
            BazaarBackground(
                theme: bazaarTheme, child: child ?? const SizedBox.shrink()),
        home: const HomeShell(),
      );
    });
  }
}
