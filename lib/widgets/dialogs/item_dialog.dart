import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/smart_list_controller.dart';
import '../../core/category_style.dart';
import '../../core/formatters.dart';
import '../../models/shopping_item_model.dart';
import '../../models/shopping_options.dart';

Future<void> showItemDialog(
  BuildContext context, {
  required String listId,
  ShoppingItemModel? existing,
}) async {
  final controller = Get.find<SmartListController>();
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController(text: existing?.name ?? '');
  final quantityController = TextEditingController(
    text: formatQuantity(existing?.quantity ?? 1),
  );
  final priceController = TextEditingController(
    text: existing == null || existing.pricePerUnit == 0
        ? ''
        : formatQuantity(existing.pricePerUnit),
  );
  final noteController = TextEditingController(text: existing?.note ?? '');
  var unit = existing?.unit ?? 'pcs';
  var category = existing?.category ?? 'grocery';

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              4,
              20,
              MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      existing == null ? 'add_item'.tr : 'edit_item'.tr,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: nameController,
                      autofocus: existing == null,
                      decoration: InputDecoration(
                        labelText: 'item_name'.tr,
                        hintText: 'item_name_hint'.tr,
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                          ? 'required_name'.tr
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: quantityController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: 'quantity'.tr,
                              border: const OutlineInputBorder(),
                            ),
                            validator: (value) {
                              final number = double.tryParse(
                                normalizeDigits(value ?? ''),
                              );
                              if (number == null) return 'invalid_number'.tr;
                              if (number <= 0) return 'quantity_positive'.tr;
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: unit,
                            decoration: InputDecoration(
                              labelText: 'unit'.tr,
                              border: const OutlineInputBorder(),
                            ),
                            items: unitKeys
                                .map(
                                  (key) => DropdownMenuItem(
                                    value: key,
                                    child: Text('unit_$key'.tr),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setSheetState(() => unit = value ?? 'pcs'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'price_per_unit'.tr,
                        prefixText: '৳ ',
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return null;
                        final number = double.tryParse(normalizeDigits(value));
                        if (number == null) return 'invalid_number'.tr;
                        if (number < 0) return 'price_non_negative'.tr;
                        return null;
                      },
                    ),
                    ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: Text('more_details'.tr),
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: category,
                          decoration: InputDecoration(
                            labelText: 'category'.tr,
                            border: const OutlineInputBorder(),
                          ),
                          items: categoryKeys
                              .map(
                                (key) => DropdownMenuItem(
                                  value: key,
                                  child: Row(
                                    children: [
                                      Icon(categoryIcon(key), size: 20),
                                      const SizedBox(width: 8),
                                      Text('cat_$key'.tr),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) =>
                              setSheetState(() => category = value ?? 'other'),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: noteController,
                          decoration: InputDecoration(
                            labelText: 'note_optional'.tr,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          final quantity = double.parse(
                            normalizeDigits(quantityController.text.trim()),
                          );
                          final price = priceController.text.trim().isEmpty
                              ? 0.0
                              : double.parse(
                                  normalizeDigits(priceController.text.trim()),
                                );
                          if (existing == null) {
                            await controller.addItem(
                              listId: listId,
                              name: nameController.text,
                              quantity: quantity,
                              unit: unit,
                              pricePerUnit: price,
                              category: category,
                              note: noteController.text,
                            );
                          } else {
                            final updated = existing.copy()
                              ..name = nameController.text.trim()
                              ..quantity = quantity
                              ..unit = unit
                              ..pricePerUnit = price
                              ..category = category
                              ..note = noteController.text.trim();
                            await controller.updateItem(updated);
                          }
                          if (!sheetContext.mounted) return;
                          Navigator.pop(sheetContext);
                        },
                        icon: const Icon(Icons.save_rounded),
                        label: Text('save'.tr),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
  nameController.dispose();
  quantityController.dispose();
  priceController.dispose();
  noteController.dispose();
}
