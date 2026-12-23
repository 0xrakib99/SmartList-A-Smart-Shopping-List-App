import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'preset_items_page.dart';
import 'settings_page.dart';

import '../controllers/smart_list_controller.dart';
import '../models/list_totals.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/dialogs/list_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/list_card.dart';

class ListsPage extends StatefulWidget {
  const ListsPage({super.key, required this.history});

  final bool history;

  @override
  State<ListsPage> createState() => _ListsPageState();
}

class _ListsPageState extends State<ListsPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SmartListController>();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.history ? 'history'.tr : 'app_name'.tr),
        actions: [
          if (!widget.history)
            IconButton(
              key: const ValueKey('home-settings-button'),
              tooltip: 'settings'.tr,
              icon: const Icon(Icons.settings_rounded),
              onPressed: () => Get.to(() => const SettingsPage()),
            ),
        ],
      ),
      floatingActionButton: widget.history
          ? null
          : FloatingActionButton.extended(
              onPressed: () => showListDialog(context),
              icon: const Icon(Icons.add_rounded),
              label: Text('new_list'.tr),
            ),
      body: Obx(() {
        // Read observables synchronously for GetX tracking.
        final allLists = controller.lists.toList();
        final allItems = controller.items.toList();
        final lists = controller.searchLists(_query, history: widget.history);
        final activeTotals = controller.activeTotals;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            if (!widget.history) ...[
              DashboardCard(
                activeCount: allLists.where((l) => !l.isCompleted).length,
                itemCount: activeTotals.itemCount,
                total: activeTotals.total,
              ),
              const SizedBox(height: 16),
              Card(
                key: const ValueKey('home-preset-card'),
                color: Theme.of(context).colorScheme.primaryContainer,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  leading: const CircleAvatar(
                    child: Icon(Icons.shopping_basket_rounded),
                  ),
                  title: Text(
                    'preset_items'.tr,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text('preset_sub'.tr),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded),
                  onTap: () async {
                    final list = await controller.ensureActiveList(
                      'default_list_name'.tr,
                    );
                    Get.to(() => PresetItemsPage(listId: list.id));
                  },
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'my_lists'.tr,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'search_lists_hint'.tr,
                prefixIcon: const Icon(Icons.search_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                filled: true,
              ),
            ),
            const SizedBox(height: 16),
            if (lists.isEmpty)
              EmptyState(
                icon: widget.history
                    ? Icons.history_rounded
                    : Icons.shopping_cart_outlined,
                title: _query.isNotEmpty
                    ? 'no_results'.tr
                    : widget.history
                        ? 'no_history'.tr
                        : 'no_lists'.tr,
                subtitle: _query.isNotEmpty
                    ? ''
                    : widget.history
                        ? 'no_history_sub'.tr
                        : 'no_lists_sub'.tr,
              )
            else
              ...lists.map((list) {
                final totals = calculateTotals(
                  allItems.where((i) => i.listId == list.id),
                );
                return ListCard(list: list, totals: totals);
              }),
          ],
        );
      }),
    );
  }
}
