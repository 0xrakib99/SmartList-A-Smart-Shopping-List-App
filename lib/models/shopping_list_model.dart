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
