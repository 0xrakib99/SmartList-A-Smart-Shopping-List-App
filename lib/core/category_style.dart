import 'package:flutter/material.dart';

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
