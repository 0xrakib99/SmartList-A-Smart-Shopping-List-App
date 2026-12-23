class ShoppingListModel {
  ShoppingListModel({
    required this.id,
    required this.name,
    required this.createdAt,
    this.completedAt,
    this.colorIndex = 0,
  });

  final String id;
  String name;
  final DateTime createdAt;
  DateTime? completedAt;
  int colorIndex;

  bool get isCompleted => completedAt != null;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'createdAt': createdAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'colorIndex': colorIndex,
      };

  factory ShoppingListModel.fromMap(Map<dynamic, dynamic> map) {
    return ShoppingListModel(
      id: map['id'] as String,
      name: map['name'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      completedAt: map['completedAt'] == null
          ? null
          : DateTime.parse(map['completedAt'] as String),
      colorIndex: (map['colorIndex'] as num?)?.toInt() ?? 0,
    );
  }

  ShoppingListModel copy() => ShoppingListModel(
        id: id,
        name: name,
        createdAt: createdAt,
        completedAt: completedAt,
        colorIndex: colorIndex,
      );
}

class ShoppingItemModel {
  ShoppingItemModel({
    required this.id,
    required this.listId,
    required this.name,
    this.quantity = 1,
    this.unit = 'pcs',
    this.pricePerUnit = 0,
    this.category = 'other',
    this.purchased = false,
    required this.createdAt,
    this.note = '',
  });

  final String id;
  final String listId;
  String name;
  double quantity;
  String unit;
  double pricePerUnit;
  String category;
  bool purchased;
  final DateTime createdAt;
  String note;

  double get totalPrice => quantity * pricePerUnit;

  Map<String, dynamic> toMap() => {
        'id': id,
        'listId': listId,
        'name': name,
        'quantity': quantity,
        'unit': unit,
        'pricePerUnit': pricePerUnit,
        'category': category,
        'purchased': purchased,
        'createdAt': createdAt.toIso8601String(),
        'note': note,
      };

  factory ShoppingItemModel.fromMap(Map<dynamic, dynamic> map) {
    return ShoppingItemModel(
      id: map['id'] as String,
      listId: map['listId'] as String,
      name: map['name'] as String,
      quantity: (map['quantity'] as num?)?.toDouble() ?? 1,
      unit: (map['unit'] as String?) ?? 'pcs',
      pricePerUnit: (map['pricePerUnit'] as num?)?.toDouble() ?? 0,
      category: (map['category'] as String?) ?? 'other',
      purchased: (map['purchased'] as bool?) ?? false,
      createdAt: DateTime.parse(map['createdAt'] as String),
      note: (map['note'] as String?) ?? '',
    );
  }

  ShoppingItemModel copy() => ShoppingItemModel(
        id: id,
        listId: listId,
        name: name,
        quantity: quantity,
        unit: unit,
        pricePerUnit: pricePerUnit,
        category: category,
        purchased: purchased,
        createdAt: createdAt,
        note: note,
      );
}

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

const categoryKeys = <String>[
  'grocery',
  'vegetable',
  'fruit',
  'meat_fish',
  'dairy',
  'household',
  'personal',
  'electronics',
  'clothing',
  'medicine',
  'other',
];

const unitKeys = <String>[
  'pcs',
  'kg',
  'gram',
  'litre',
  'ml',
  'packet',
  'dozen',
  'box',
  'bottle',
  'bag',
];

String formatBdt(double value) {
  final fixed = value.toStringAsFixed(value % 1 == 0 ? 0 : 2);
  final parts = fixed.split('.');
  final digits = parts[0];
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    buffer.write(digits[i]);
    if (remaining > 1 && remaining % 3 == 1) buffer.write(',');
  }
  if (parts.length > 1) buffer.write('.${parts[1]}');
  return '৳$buffer';
}

String formatQuantity(double value) {
  if (value % 1 == 0) return value.toInt().toString();
  return value.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
}
