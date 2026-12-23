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
    this.purchasedAt,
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
  DateTime? purchasedAt;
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
    'purchasedAt': purchasedAt?.toIso8601String(),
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
      purchasedAt: map['purchasedAt'] == null
          ? null
          : DateTime.parse(map['purchasedAt'] as String),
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
    purchasedAt: purchasedAt,
    createdAt: createdAt,
    note: note,
  );
}
