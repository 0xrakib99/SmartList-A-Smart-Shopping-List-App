import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/smart_list_controller.dart';
import '../core/formatters.dart';
import '../models/item_filter.dart';
import '../models/list_totals.dart';
import '../models/shopping_options.dart';
import '../widgets/dialogs/item_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/item_card.dart';
import '../widgets/list_menu.dart';
import '../widgets/stat_tile.dart';
import 'preset_items_page.dart';

class ListDetailPage extends StatefulWidget {
  const ListDetailPage({super.key, required this.listId});

  final String listId;

  @override
  State<ListDetailPage> createState() => _ListDetailPageState();
}

class _ListDetailPageState extends State<ListDetailPage> {
  String _query = '';
  String _category = 'all';

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SmartListController>();
    return Obx(() {
      final allLists = controller.lists.toList();
      final allItems = controller.items.toList();
      final list = allLists.where((l) => l.id == widget.listId).firstOrNull;
      if (list == null) {
        return Scaffold(
          appBar: AppBar(title: Text('app_name'.tr)),
          body: Center(child: Text('no_results'.tr)),
        );
      }
      final listItems = allItems.where((i) => i.listId == list.id).toList();
      final totals = calculateTotals(listItems);
      final visible = searchItems(listItems, _query, category: _category)
        ..sort((a, b) {
          if (a.purchased != b.purchased) return a.purchased ? 1 : -1;
          return a.createdAt.compareTo(b.createdAt);
        });
      return Scaffold(
        appBar: AppBar(
          title: Text(list.name),
          actions: [ListMenu(list: list)],
        ),
        floatingActionButton: list.isCompleted
            ? null
            : FloatingActionButton.extended(
                onPressed: () => showItemDialog(context, listId: list.id),
                icon: const Icon(Icons.add_rounded),
                label: Text('add_item'.tr),
              ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: StatTile(
                        label: 'estimated_total'.tr,
                        value: formatBdt(totals.total),
                      ),
                    ),
                    Expanded(
                      child: StatTile(
                        label: 'purchased_amount'.tr,
                        value: formatBdt(totals.purchased),
                      ),
                    ),
                    Expanded(
                      child: StatTile(
                        label: 'remaining_amount'.tr,
                        value: formatBdt(totals.remaining),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: totals.progress, minHeight: 4),
            const SizedBox(height: 8),
            Text(
              '${totals.purchasedCount}/${totals.itemCount} ${'items'.tr} ${'purchased'.tr}',
            ),
            if (!list.isCompleted) ...[
              const SizedBox(height: 16),
              Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  leading: const Icon(Icons.shopping_basket_outlined),
                  title: Text('preset_items'.tr),
                  subtitle: Text('preset_sub'.tr),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Get.to(() => PresetItemsPage(listId: list.id)),
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'search_hint'.tr,
                prefixIcon: const Icon(Icons.search_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text('all'.tr),
                    selected: _category == 'all',
                    onSelected: (_) => setState(() => _category = 'all'),
                  ),
                  const SizedBox(width: 8),
                  ...categoryKeys.map(
                    (key) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('cat_$key'.tr),
                        selected: _category == key,
                        onSelected: (_) => setState(() => _category = key),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (visible.isEmpty)
              EmptyState(
                icon: Icons.shopping_basket_outlined,
                title: listItems.isEmpty ? 'no_items'.tr : 'no_results'.tr,
                subtitle: listItems.isEmpty && !list.isCompleted
                    ? 'no_items_sub'.tr
                    : '',
              )
            else
              ...visible.map(
                (item) => ItemCard(item: item, readOnly: list.isCompleted),
              ),
          ],
        ),
      );
    });
  }
}
