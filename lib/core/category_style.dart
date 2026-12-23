import 'package:flutter/material.dart';

const listColors = <Color>[
  Color(0xFF00897B),
  Color(0xFF5E35B1),
  Color(0xFFEF6C00),
  Color(0xFF1565C0),
  Color(0xFFAD1457),
  Color(0xFF2E7D32),
];

IconData categoryIcon(String key) => switch (key) {
      'grocery' => Icons.shopping_basket_rounded,
      'vegetable' => Icons.eco_rounded,
      'fruit' => Icons.apple_rounded,
      'meat_fish' => Icons.set_meal_rounded,
      'dairy' => Icons.local_drink_rounded,
      'household' => Icons.home_rounded,
      'personal' => Icons.spa_rounded,
      'electronics' => Icons.devices_rounded,
      'clothing' => Icons.checkroom_rounded,
      'medicine' => Icons.medical_services_rounded,
      _ => Icons.category_rounded,
    };

Color categoryColor(String key) => switch (key) {
      'grocery' => const Color(0xFF00897B),
      'vegetable' => const Color(0xFF43A047),
      'fruit' => const Color(0xFFE53935),
      'meat_fish' => const Color(0xFF8E24AA),
      'dairy' => const Color(0xFF1E88E5),
      'household' => const Color(0xFFFB8C00),
      'personal' => const Color(0xFFD81B60),
      'electronics' => const Color(0xFF3949AB),
      'clothing' => const Color(0xFF00ACC1),
      'medicine' => const Color(0xFFC62828),
      _ => const Color(0xFF757575),
    };
