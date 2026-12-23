import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/smart_list_controller.dart';
import '../models/shopping_list_model.dart';
import 'dialogs/confirm_dialog.dart';
import 'dialogs/list_dialog.dart';

class ListMenu extends StatelessWidget {
  const ListMenu({super.key, required this.list});

  final ShoppingListModel list;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SmartListController>();
    return PopupMenuButton<String>(
      onSelected: (value) async {
        switch (value) {
          case 'rename':
            await showListDialog(context, existing: list);
          case 'duplicate':
            await controller.duplicateList(list.id, 'copy_suffix'.tr);
          case 'complete':
            if (await confirmDialog(
              context,
              title: 'complete_title'.tr,
              subtitle: 'complete_sub'.tr,
              action: 'complete_list'.tr,
            )) {
              await controller.completeList(list.id);
            }
          case 'reopen':
            await controller.reopenList(list.id);
          case 'delete':
            if (await confirmDialog(
              context,
              title: 'delete_list_title'.tr,
              subtitle: 'delete_confirm'.tr,
              action: 'delete'.tr,
              destructive: true,
            )) {
              await controller.deleteList(list.id);
            }
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'rename', child: Text('rename'.tr)),
        PopupMenuItem(value: 'duplicate', child: Text('duplicate'.tr)),
        if (!list.isCompleted)
          PopupMenuItem(value: 'complete', child: Text('complete_list'.tr))
        else
          PopupMenuItem(value: 'reopen', child: Text('reopen'.tr)),
        PopupMenuItem(value: 'delete', child: Text('delete'.tr)),
      ],
    );
  }
}
