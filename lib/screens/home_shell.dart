import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/smart_list_controller.dart';
import 'lists_page.dart';
import 'settings_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SmartListController>();
    // Obx + locale keys: .tr reads the locale statically, so without this
    // the nav labels and page texts would stay in the old language after
    // switching language in Settings (const pages are not rebuilt).
    return Obx(() {
      final locale = controller.localeCode.value;
      final pages = [
        ListsPage(key: ValueKey('lists-$locale'), history: false),
        ListsPage(key: ValueKey('history-$locale'), history: true),
        SettingsPage(key: ValueKey('settings-$locale')),
      ];
      return Scaffold(
        body: IndexedStack(index: _index, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (value) => setState(() => _index = value),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.shopping_cart_rounded),
              label: 'lists'.tr,
            ),
            NavigationDestination(
              icon: const Icon(Icons.history_rounded),
              label: 'history'.tr,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_rounded),
              label: 'settings'.tr,
            ),
          ],
        ),
      );
    });
  }
}
