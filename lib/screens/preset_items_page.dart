import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/smart_list_controller.dart';
import '../models/preset_item.dart';
import '../widgets/bazaar_bag_header.dart';
import '../widgets/dialogs/item_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/preset_item_card.dart';

/// Ready-made bazaar items (আলু, বেগুন, ...) in a colorful grid.
/// Tap a card to add it to the list; manual add stays available too.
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
        icon: const Icon(Icons.edit_rounded),
        label: Text('manual_add'.tr),
      ),
      body: Obx(() {
        // Read observables synchronously for GetX tracking.
        final allItems = controller.items.toList();
        final listItems =
            allItems.where((i) => i.listId == widget.listId).toList();
        final presets = searchPresets(_query, category: _category);
        final width = MediaQuery.sizeOf(context).width;
        final columns = width >= 700 ? 5 : (width >= 480 ? 4 : 3);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            const BazaarBagHeader(compact: true),
            const SizedBox(height: 16),
            TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'search_presets_hint'.tr,
                prefixIcon: const Icon(Icons.search_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                filled: true,
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    avatar: const Icon(Icons.shopping_bag_rounded, size: 18),
                    label: Text('all'.tr),
                    selected: _category == 'all',
                    onSelected: (_) => setState(() => _category = 'all'),
                  ),
                  const SizedBox(width: 8),
                  ...presetCategoryKeys.map(
                    (key) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        avatar: Icon(
                          presetCategoryIcon(key),
                          size: 18,
                          color: presetCategoryColor(key),
                        ),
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
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.72,
                ),
                itemCount: presets.length,
                itemBuilder: (context, index) {
                  final preset = presets[index];
                  final existing = listItems
                      .where((i) => preset.matchesName(i.name))
                      .firstOrNull;
                  return PresetItemCard(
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
        );
      }),
    );
  }
}
