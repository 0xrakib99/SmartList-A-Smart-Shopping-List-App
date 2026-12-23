import 'shopping_item_model.dart';

List<ShoppingItemModel> searchItems(
  Iterable<ShoppingItemModel> items,
  String query, {
  String? category,
}) {
  final q = query.trim().toLowerCase();
  return items.where((item) {
    if (category != null && category != 'all' && item.category != category) {
      return false;
    }
    if (q.isEmpty) return true;
    return item.name.toLowerCase().contains(q) ||
        item.category.toLowerCase().contains(q) ||
        item.note.toLowerCase().contains(q);
  }).toList();
}
