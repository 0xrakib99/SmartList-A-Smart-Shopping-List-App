import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/category_style.dart';
import '../core/formatters.dart';
import '../models/list_totals.dart';
import '../models/shopping_list_model.dart';
import '../screens/list_detail_page.dart';
import 'list_menu.dart';

class ListCard extends StatelessWidget {
  const ListCard({super.key,required this.list, required this.totals});

  final ShoppingListModel list;
  final ListTotals totals;

  @override
  Widget build(BuildContext context) {
    final color = listColors[list.colorIndex % listColors.length];
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Get.to(() => ListDetailPage(listId: list.id)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: color.withValues(alpha: 0.15),
                    child: Icon(Icons.shopping_cart_rounded, color: color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          list.name,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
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
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                  ),
                  ListMenu(list: list),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: totals.progress,
                minHeight: 8,
                borderRadius: BorderRadius.circular(8),
                color: color,
              ),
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
