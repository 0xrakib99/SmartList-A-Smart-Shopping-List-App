import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/smart_list_controller.dart';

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
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'language'.tr,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<String>(
                      segments: [
                        ButtonSegment(value: 'bn', label: Text('bangla'.tr)),
                        ButtonSegment(value: 'en', label: Text('english'.tr)),
                      ],
                      selected: {locale},
                      onSelectionChanged: (value) =>
                          controller.setLocale(value.first),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'theme'.tr,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<ThemeMode>(
                      segments: [
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: const Icon(Icons.light_mode_rounded),
                          label: Text('light'.tr),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: const Icon(Icons.dark_mode_rounded),
                          label: Text('dark'.tr),
                        ),
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: const Icon(Icons.brightness_auto_rounded),
                          label: Text('system'.tr),
                        ),
                      ],
                      selected: {mode},
                      onSelectionChanged: (value) =>
                          controller.setThemeMode(value.first),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.shopping_bag_rounded),
                title: Text('about'.tr),
                subtitle: Text('about_text'.tr),
              ),
            ),
          ],
        );
      }),
    );
  }
}
