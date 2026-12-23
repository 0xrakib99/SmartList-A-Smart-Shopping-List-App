import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/smart_list_controller.dart';
import '../../models/shopping_list_model.dart';

Future<void> showListDialog(
  BuildContext context, {
  ShoppingListModel? existing,
}) async {
  final controller = Get.find<SmartListController>();
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController(text: existing?.name ?? '');
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(existing == null ? 'new_list'.tr : 'rename'.tr),
      content: Form(
        key: formKey,
        child: TextFormField(
          controller: nameController,
          autofocus: true,
          decoration: InputDecoration(
            labelText: 'list_name'.tr,
            hintText: 'list_name_hint'.tr,
            border: const OutlineInputBorder(),
          ),
          validator: (value) => (value == null || value.trim().isEmpty)
              ? 'required_name'.tr
              : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text('cancel'.tr),
        ),
        FilledButton(
          onPressed: () async {
            if (!formKey.currentState!.validate()) return;
            if (existing == null) {
              await controller.createList(nameController.text);
            } else {
              await controller.renameList(existing.id, nameController.text);
            }
            if (!dialogContext.mounted) return;
            Navigator.pop(dialogContext);
          },
          child: Text(existing == null ? 'create'.tr : 'save'.tr),
        ),
      ],
    ),
  );
  nameController.dispose();
}
