import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/formatters.dart';
import '../models/list_totals.dart';
import '../models/shopping_list_model.dart';
import '../screens/list_detail_page.dart';
import 'list_menu.dart';

class ListCard extends StatelessWidget {
  const ListCard({super.key, required this.list, required this.totals});

  final ShoppingListModel list;
  final ListTotals totals;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => Get.to(() => ListDetailPage(listId: list.id)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.shopping_cart_outlined),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          list.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          list.isCompleted
                              ? '${'completed'.tr}: ${dateText(list.completedAt!)}'
                              : dateText(list.createdAt),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatBdt(totals.total),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  ListMenu(list: list),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(value: totals.progress, minHeight: 4),
              const SizedBox(height: 8),
              Text(
                '${totals.purchasedCount}/${totals.itemCount} ${'items'.tr} • '
                '${'purchased'.tr} ${formatBdt(totals.purchased)} • '
                '${'remaining'.tr} ${formatBdt(totals.remaining)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
