import 'shopping_item_model.dart';
import 'shopping_list_model.dart';

/// One day of purchases inside a month.
class DayPurchases {
  const DayPurchases({
    required this.date,
    required this.items,
    required this.total,
  });

  /// Calendar day only (time stripped).
  final DateTime date;

  /// Purchased items that day, oldest first.
  final List<ShoppingItemModel> items;

  /// Sum of quantity * pricePerUnit over [items].
  final double total;

  int get itemCount => items.length;
}

/// All purchases in one calendar month, grouped by day (newest day first).
class MonthlyHistory {
  const MonthlyHistory({
    required this.year,
    required this.month,
    required this.days,
    required this.total,
    required this.itemCount,
  });

  final int year;
  final int month;
  final List<DayPurchases> days;

  /// Month total: purchased items only, quantity * pricePerUnit.
  final double total;
  final int itemCount;
}

/// The date a purchased item counts toward in history.
///
/// Items bought since v8 carry [ShoppingItemModel.purchasedAt]. Older
/// purchased items have none, so they fall back to their list's
/// completed date, then to the item's creation date — history is never
/// empty or lost for data saved by earlier versions.
DateTime effectivePurchasedDate(
  ShoppingItemModel item,
  ShoppingListModel? list,
) => item.purchasedAt ?? list?.completedAt ?? item.createdAt;

/// Groups purchased items of [year]/[month] by day. Unpurchased items
/// never count, and other months (including month-boundary days such
/// as 30 Nov / 1 Jan around December) are excluded.
MonthlyHistory calculateMonthlyHistory({
  required Iterable<ShoppingItemModel> items,
  required Iterable<ShoppingListModel> lists,
  required int year,
  required int month,
}) {
  final listsById = {for (final list in lists) list.id: list};
  final byDay = <DateTime, List<ShoppingItemModel>>{};
  for (final item in items) {
    if (!item.purchased) continue;
    final when = effectivePurchasedDate(item, listsById[item.listId]);
    if (when.year != year || when.month != month) continue;
    final day = DateTime(when.year, when.month, when.day);
    byDay.putIfAbsent(day, () => []).add(item);
  }
  final days = byDay.entries.map((entry) {
    final dayItems = entry.value
      ..sort(
        (a, b) => effectivePurchasedDate(
          a,
          listsById[a.listId],
        ).compareTo(effectivePurchasedDate(b, listsById[b.listId])),
      );
    var total = 0.0;
    for (final item in dayItems) {
      total += item.totalPrice;
    }
    return DayPurchases(date: entry.key, items: dayItems, total: total);
  }).toList()..sort((a, b) => b.date.compareTo(a.date));
  var total = 0.0;
  var count = 0;
  for (final day in days) {
    total += day.total;
    count += day.itemCount;
  }
  return MonthlyHistory(
    year: year,
    month: month,
    days: days,
    total: total,
    itemCount: count,
  );
}
