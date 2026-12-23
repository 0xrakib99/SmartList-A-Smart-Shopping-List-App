import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/smart_list_controller.dart';
import '../core/category_style.dart';
import '../core/formatters.dart';
import '../models/shopping_item_model.dart';
import 'dialogs/confirm_dialog.dart';
import 'dialogs/item_dialog.dart';

class ItemCard extends StatelessWidget {
  const ItemCard({super.key,required this.item, required this.readOnly});

  final ShoppingItemModel item;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SmartListController>();
    final color = categoryColor(item.category);
    final card = Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Checkbox(
          value: item.purchased,
          onChanged: readOnly
              ? null
              : (value) => controller.togglePurchased(item.id, value ?? false),
        ),
        title: Text(
          item.name,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: item.purchased ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                Chip(
                  avatar: Icon(categoryIcon(item.category), size: 16, color: color),
                  label: Text('cat_${item.category}'.tr),
                  visualDensity: VisualDensity.compact,
                ),
                Chip(
                  label: Text(
                    '${formatQuantity(item.quantity)} ${'unit_${item.unit}'.tr}',
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${formatBdt(item.pricePerUnit)} ${'per'.tr} ${'unit_${item.unit}'.tr}'
              '${item.note.isEmpty ? '' : ' • ${item.note}'}',
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              formatBdt(item.totalPrice),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            if (!readOnly)
              PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'edit') {
                    await showItemDialog(
                      context,
                      listId: item.listId,
                      existing: item,
                    );
                  } else if (value == 'delete') {
                    if (await confirmDialog(
                      context,
                      title: 'delete_item_title'.tr,
                      subtitle: 'delete_confirm'.tr,
                      action: 'delete'.tr,
                      destructive: true,
                    )) {
                      await controller.deleteItem(item.id);
                    }
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'edit', child: Text('edit'.tr)),
                  PopupMenuItem(value: 'delete', child: Text('delete'.tr)),
                ],
              ),
          ],
        ),
        onTap: readOnly
            ? null
            : () => showItemDialog(context, listId: item.listId, existing: item),
      ),
    );
    if (readOnly) return card;
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_rounded),
      ),
      confirmDismiss: (_) => confirmDialog(
        context,
        title: 'delete_item_title'.tr,
        subtitle: 'delete_confirm'.tr,
        action: 'delete'.tr,
        destructive: true,
      ),
      onDismissed: (_) => controller.deleteItem(item.id),
      child: card,
    );
  }
}
