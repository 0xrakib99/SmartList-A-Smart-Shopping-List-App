import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/formatters.dart';
import 'stat_tile.dart';

/// Plain summary of active lists, items and estimated total.
class DashboardCard extends StatelessWidget {
  const DashboardCard({
    super.key,
    required this.activeCount,
    required this.itemCount,
    required this.total,
  });

  final int activeCount;
  final int itemCount;
  final double total;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: StatTile(label: 'active_lists'.tr, value: '$activeCount'),
            ),
            Expanded(
              child: StatTile(label: 'total_items'.tr, value: '$itemCount'),
            ),
            Expanded(
              child: StatTile(
                label: 'estimated_total'.tr,
                value: formatBdt(total),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
