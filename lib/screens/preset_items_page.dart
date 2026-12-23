import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/smart_list_controller.dart';
import '../models/preset_item.dart';
import '../widgets/dialogs/item_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/preset_item_row.dart';

/// Ready-made bazaar items (আলু, বেগুন, ...) as a simple list.
/// Tap a row to add it to the list; manual add stays available too.
class PresetItemsPage extends StatefulWidget {
  const PresetItemsPage({super.key, required this.listId});

  final String listId;

  @override
  State<PresetItemsPage> createState() => _PresetItemsPageState();
}

class _PresetItemsPageState extends State<PresetItemsPage> {
  String _query = '';
  String _category = 'all';

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SmartListController>();
    return Scaffold(
      appBar: AppBar(title: Text('preset_items'.tr)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showItemDialog(context, listId: widget.listId),
        icon: const Icon(Icons.edit_outlined),
        label: Text('manual_add'.tr),
      ),
      body: Obx(() {
        // Read observables synchronously for GetX tracking.
        final allItems = controller.items.toList();
        final listItems = allItems
            .where((i) => i.listId == widget.listId)
            .toList();
        final presets = searchPresets(_query, category: _category);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'search_presets_hint'.tr,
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
                  ...presetCategoryKeys.map(
                    (key) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('preset_cat_$key'.tr),
                        selected: _category == key,
                        onSelected: (_) => setState(() => _category = key),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (presets.isEmpty)
              EmptyState(
                icon: Icons.shopping_basket_outlined,
                title: 'no_results'.tr,
                subtitle: 'preset_no_results_sub'.tr,
              )
            else
              Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (var index = 0; index < presets.length; index++) ...[
                      if (index > 0) const Divider(height: 1),
                      Builder(
                        builder: (context) {
                          final preset = presets[index];
                          final existing = listItems
                              .where((i) => preset.matchesName(i.name))
                              .firstOrNull;
                          return PresetItemRow(
                            preset: preset,
                            addedQuantity: existing?.quantity,
                            onTapAdd: () => controller.addPreset(
                              listId: widget.listId,
                              preset: preset,
                            ),
                            onIncrease: () => controller.adjustPresetQuantity(
                              listId: widget.listId,
                              preset: preset,
                              delta: preset.stepQuantity,
                            ),
                            onDecrease: () => controller.adjustPresetQuantity(
                              listId: widget.listId,
                              preset: preset,
                              delta: -preset.stepQuantity,
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      }),
    );
  }
}
