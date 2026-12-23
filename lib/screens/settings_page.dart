import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/smart_list_controller.dart';

/// Settings: language and light/dark/system appearance only.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SmartListController>();
    return Scaffold(
      appBar: AppBar(title: Text('settings'.tr)),
      body: Obx(() {
        final locale = controller.localeCode.value;
        final mode = controller.themeMode.value;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('language'.tr, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'bn', label: Text('bangla'.tr)),
                ButtonSegment(value: 'en', label: Text('english'.tr)),
              ],
              selected: {locale},
              onSelectionChanged: (value) => controller.setLocale(value.first),
            ),
            const SizedBox(height: 24),
            Text(
              'appearance'.tr,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: const Icon(Icons.light_mode_outlined),
                  label: Text('light'.tr),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: const Icon(Icons.dark_mode_outlined),
                  label: Text('dark'.tr),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: const Icon(Icons.brightness_auto_outlined),
                  label: Text('system'.tr),
                ),
              ],
              selected: {mode},
              onSelectionChanged: (value) =>
                  controller.setThemeMode(value.first),
            ),
          ],
        );
      }),
    );
  }
}
