import 'shopping_item_model.dart';

class ListTotals {
  const ListTotals({
    required this.total,
    required this.purchased,
    required this.remaining,
    required this.itemCount,
    required this.purchasedCount,
  });

  final double total;
  final double purchased;
  final double remaining;
  final int itemCount;
  final int purchasedCount;

  double get progress => itemCount == 0 ? 0 : purchasedCount / itemCount;
}

ListTotals calculateTotals(Iterable<ShoppingItemModel> items) {
  var total = 0.0;
  var purchased = 0.0;
  var count = 0;
  var purchasedCount = 0;
  for (final item in items) {
    total += item.totalPrice;
    count++;
    if (item.purchased) {
      purchased += item.totalPrice;
      purchasedCount++;
    }
  }
  return ListTotals(
    total: total,
    purchased: purchased,
    remaining: total - purchased,
    itemCount: count,
    purchasedCount: purchasedCount,
  );
}
