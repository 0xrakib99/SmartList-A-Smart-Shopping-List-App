import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/smart_list_controller.dart';
import '../core/formatters.dart';
import '../models/list_totals.dart';
import '../models/monthly_history.dart';
import '../models/shopping_item_model.dart';
import '../widgets/empty_state.dart';
import '../widgets/list_card.dart';
import 'list_detail_page.dart';

/// Monthly history: pick a month, see which day how much was spent,
/// tap a day to see that day's lists and items with amounts.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  bool get _isCurrentMonth {
    final now = DateTime.now();
    return _month.year == now.year && _month.month == now.month;
  }

  void _shiftMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SmartListController>();
    return Scaffold(
      appBar: AppBar(title: Text('history'.tr)),
      body: Obx(() {
        // Read observables synchronously for GetX tracking.
        final allItems = controller.items.toList();
        final allLists = controller.lists.toList();
        final history = controller.monthlyHistory(_month.year, _month.month);
        final completed = controller.historyLists;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Row(
              children: [
                IconButton(
                  key: const ValueKey('history-prev-month'),
                  tooltip: 'previous_month'.tr,
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: () => _shiftMonth(-1),
                ),
                Expanded(
                  child: Text(
                    '${'month_${_month.month}'.tr} ${_month.year}',
                    key: const ValueKey('history-month-label'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  key: const ValueKey('history-next-month'),
                  tooltip: 'next_month'.tr,
                  icon: const Icon(Icons.chevron_right_rounded),
                  onPressed: _isCurrentMonth ? null : () => _shiftMonth(1),
                ),
              ],
            ),
            if (!_isCurrentMonth)
              Center(
                child: TextButton(
                  key: const ValueKey('history-this-month'),
                  onPressed: () => setState(() {
                    final now = DateTime.now();
                    _month = DateTime(now.year, now.month);
                  }),
                  child: Text('this_month'.tr),
                ),
              ),
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'month_total'.tr,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatBdt(history.total),
                      key: const ValueKey('history-month-total'),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${history.itemCount} ${'items'.tr} • '
                      '${history.days.length} ${'shopping_days'.tr}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (history.days.isEmpty)
              EmptyState(
                icon: Icons.history_rounded,
                title: 'no_history_month'.tr,
                subtitle: 'no_history_month_sub'.tr,
              )
            else
              ...history.days.map((day) => _DayCard(day: day)),
            if (completed.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(
                'completed_lists'.tr,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              ...completed.map((list) {
                final totals = calculateTotals(
                  allItems.where((i) => i.listId == list.id),
                );
                return ListCard(list: list, totals: totals);
              }),
            ],
            // Keep the lists observable read above meaningful for rebuilds
            // when a list is renamed or completed.
            if (allLists.isEmpty) const SizedBox.shrink(),
          ],
        );
      }),
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.day});

  final DayPurchases day;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SmartListController>();
    // Group the day's items by their list, keeping purchase order.
    final byList = <String, List<ShoppingItemModel>>{};
    for (final item in day.items) {
      byList.putIfAbsent(item.listId, () => []).add(item);
    }
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        key: ValueKey(
          'history-day-${day.date.year}-${day.date.month}-${day.date.day}',
        ),
        title: Text(
          '${dateText(day.date)} • ${'weekday_${day.date.weekday}'.tr}',
        ),
        subtitle: Text('${day.itemCount} ${'items'.tr}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              formatBdt(day.total),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Icon(Icons.expand_more_rounded),
          ],
        ),
        children: [
          for (final entry in byList.entries) ...[
            ListTile(
              dense: true,
              leading: const Icon(Icons.shopping_cart_outlined),
              title: Text(
                controller.listById(entry.key)?.name ?? 'app_name'.tr,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              trailing: Text(
                formatBdt(
                  entry.value.fold(0.0, (sum, i) => sum + i.totalPrice),
                ),
              ),
              onTap: () => Get.to(() => ListDetailPage(listId: entry.key)),
            ),
            for (final item in entry.value)
              ListTile(
                dense: true,
                contentPadding: const EdgeInsets.only(left: 56, right: 16),
                title: Text(item.name),
                subtitle: Text(
                  '${formatQuantity(item.quantity)} '
                  '${'unit_${item.unit}'.tr} × ${formatBdt(item.pricePerUnit)}',
                ),
                trailing: Text(formatBdt(item.totalPrice)),
                onTap: () => Get.to(() => ListDetailPage(listId: entry.key)),
              ),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
