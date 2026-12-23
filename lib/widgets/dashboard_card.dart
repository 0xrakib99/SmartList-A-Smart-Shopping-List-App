import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/formatters.dart';
import 'bazaar_bag_header.dart';
import 'stat_tile.dart';

class DashboardCard extends StatelessWidget {
  const DashboardCard({super.key,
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
      elevation: 0,
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const BazaarBagArt(size: 76),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'app_name'.tr,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text('tagline'.tr),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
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
          ],
        ),
      ),
    );
  }
}
