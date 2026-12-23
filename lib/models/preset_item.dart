import 'package:flutter/material.dart';

/// A ready-made bazaar item the user can add to a list with one tap.
/// Names are kept in both languages; the stored item uses the UI language.
class PresetItem {
  const PresetItem({
    required this.id,
    required this.nameBn,
    required this.nameEn,
    required this.presetCategory,
    required this.unit,
    required this.defaultQuantity,
    required this.icon,
  });

  final String id;
  final String nameBn;
  final String nameEn;

  /// One of [presetCategoryKeys]: vegetable, fish, meat, grocery, fruit,
  /// dairy, household.
  final String presetCategory;
  final String unit;
  final double defaultQuantity;
  final IconData icon;

  /// Category stored on the shopping item (existing app categories).
  String get itemCategory => switch (presetCategory) {
    'fish' || 'meat' => 'meat_fish',
    _ => presetCategory,
  };

  /// How much one + / - tap changes the quantity.
  double get stepQuantity => switch (unit) {
    'kg' || 'litre' || 'dozen' => 0.5,
    'gram' || 'ml' => 100,
    _ => 1,
  };

  String nameFor(String localeCode) => localeCode == 'bn' ? nameBn : nameEn;

  bool matchesName(String name) {
    final q = name.trim().toLowerCase();
    return q == nameBn.toLowerCase() || q == nameEn.toLowerCase();
  }
}

const presetCategoryKeys = <String>[
  'vegetable',
  'fish',
  'meat',
  'grocery',
  'fruit',
  'dairy',
  'household',
];

PresetItem _p(
  String id,
  String bn,
  String en,
  String category,
  String unit,
  double qty,
  IconData icon,
) => PresetItem(
  id: id,
  nameBn: bn,
  nameEn: en,
  presetCategory: category,
  unit: unit,
  defaultQuantity: qty,
  icon: icon,
);

/// Common Bangladeshi bazaar items, ready to tap-add.
final presetCatalog = <PresetItem>[
  // ---- Vegetables (সবজি) ----
  _p('alu', 'আলু', 'Potato', 'vegetable', 'kg', 1, Icons.circle_rounded),
  _p('begun', 'বেগুন', 'Brinjal', 'vegetable', 'kg', 1, Icons.eco_rounded),
  _p('peyaj', 'পেঁয়াজ', 'Onion', 'vegetable', 'kg', 1, Icons.circle_rounded),
  _p('roshun', 'রসুন', 'Garlic', 'vegetable', 'gram', 250, Icons.spa_rounded),
  _p('ada', 'আদা', 'Ginger', 'vegetable', 'gram', 250, Icons.spa_rounded),
  _p(
    'kacha_morich',
    'কাঁচা মরিচ',
    'Green Chilli',
    'vegetable',
    'gram',
    250,
    Icons.whatshot_rounded,
  ),
  _p('tomato', 'টমেটো', 'Tomato', 'vegetable', 'kg', 1, Icons.circle_rounded),
  _p('shosha', 'শসা', 'Cucumber', 'vegetable', 'kg', 1, Icons.eco_rounded),
  _p('gajor', 'গাজর', 'Carrot', 'vegetable', 'kg', 1, Icons.eco_rounded),
  _p(
    'fulkopi',
    'ফুলকপি',
    'Cauliflower',
    'vegetable',
    'pcs',
    1,
    Icons.local_florist_rounded,
  ),
  _p(
    'badhakopi',
    'বাঁধাকপি',
    'Cabbage',
    'vegetable',
    'pcs',
    1,
    Icons.eco_rounded,
  ),
  _p('lau', 'লাউ', 'Bottle Gourd', 'vegetable', 'pcs', 1, Icons.eco_rounded),
  _p('kumra', 'কুমড়া', 'Pumpkin', 'vegetable', 'pcs', 1, Icons.circle_rounded),
  _p('potol', 'পটল', 'Pointed Gourd', 'vegetable', 'kg', 1, Icons.eco_rounded),
  _p('dherosh', 'ঢেঁড়স', 'Okra', 'vegetable', 'kg', 1, Icons.eco_rounded),
  _p('shim', 'শিম', 'Hyacinth Bean', 'vegetable', 'kg', 1, Icons.eco_rounded),
  _p(
    'palong_shak',
    'পালং শাক',
    'Spinach',
    'vegetable',
    'bag',
    1,
    Icons.grass_rounded,
  ),
  _p(
    'lal_shak',
    'লাল শাক',
    'Red Amaranth',
    'vegetable',
    'bag',
    1,
    Icons.grass_rounded,
  ),
  _p(
    'dhone_pata',
    'ধনেপাতা',
    'Coriander Leaves',
    'vegetable',
    'bag',
    1,
    Icons.grass_rounded,
  ),
  _p('lebu', 'লেবু', 'Lemon', 'vegetable', 'pcs', 4, Icons.circle_rounded),

  // ---- Fish (মাছ) ----
  _p('rui', 'রুই মাছ', 'Rui Fish', 'fish', 'kg', 1, Icons.set_meal_rounded),
  _p(
    'katla',
    'কাতলা মাছ',
    'Katla Fish',
    'fish',
    'kg',
    1,
    Icons.set_meal_rounded,
  ),
  _p(
    'ilish',
    'ইলিশ মাছ',
    'Hilsa Fish',
    'fish',
    'pcs',
    1,
    Icons.set_meal_rounded,
  ),
  _p(
    'pangash',
    'পাঙ্গাস মাছ',
    'Pangas Fish',
    'fish',
    'kg',
    1,
    Icons.set_meal_rounded,
  ),
  _p(
    'tilapia',
    'তেলাপিয়া মাছ',
    'Tilapia Fish',
    'fish',
    'kg',
    1,
    Icons.set_meal_rounded,
  ),
  _p('koi', 'কই মাছ', 'Koi Fish', 'fish', 'kg', 1, Icons.set_meal_rounded),
  _p('shing', 'শিং মাছ', 'Shing Fish', 'fish', 'kg', 1, Icons.set_meal_rounded),
  _p('chingri', 'চিংড়ি', 'Prawn', 'fish', 'kg', 1, Icons.set_meal_rounded),
  _p('puti', 'পুঁটি মাছ', 'Puti Fish', 'fish', 'kg', 1, Icons.set_meal_rounded),
  _p(
    'tengra',
    'টেংরা মাছ',
    'Tengra Fish',
    'fish',
    'kg',
    1,
    Icons.set_meal_rounded,
  ),

  // ---- Meat (মাংস) ----
  _p('goru', 'গরুর মাংস', 'Beef', 'meat', 'kg', 1, Icons.restaurant_rounded),
  _p(
    'khashi',
    'খাসির মাংস',
    'Mutton',
    'meat',
    'kg',
    1,
    Icons.restaurant_rounded,
  ),
  _p('murgi', 'মুরগি', 'Chicken', 'meat', 'kg', 1, Icons.egg_rounded),
  _p(
    'deshi_murgi',
    'দেশি মুরগি',
    'Deshi Chicken',
    'meat',
    'pcs',
    1,
    Icons.egg_rounded,
  ),
  _p('hash', 'হাঁস', 'Duck', 'meat', 'pcs', 1, Icons.egg_rounded),
  _p('dim', 'ডিম', 'Egg', 'meat', 'dozen', 1, Icons.egg_rounded),

  // ---- Grocery (মুদি) ----
  _p('chal', 'চাল', 'Rice', 'grocery', 'kg', 5, Icons.rice_bowl_rounded),
  _p(
    'mosur_dal',
    'মসুর ডাল',
    'Red Lentil',
    'grocery',
    'kg',
    1,
    Icons.circle_rounded,
  ),
  _p(
    'ata',
    'আটা',
    'Flour (Atta)',
    'grocery',
    'kg',
    2,
    Icons.shopping_bag_rounded,
  ),
  _p(
    'moyda',
    'ময়দা',
    'Flour (Maida)',
    'grocery',
    'kg',
    1,
    Icons.shopping_bag_rounded,
  ),
  _p('chini', 'চিনি', 'Sugar', 'grocery', 'kg', 1, Icons.circle_rounded),
  _p('lobon', 'লবণ', 'Salt', 'grocery', 'packet', 1, Icons.circle_rounded),
  _p(
    'soyabean_tel',
    'সয়াবিন তেল',
    'Soybean Oil',
    'grocery',
    'litre',
    1,
    Icons.local_drink_rounded,
  ),
  _p(
    'shorisha_tel',
    'সরিষার তেল',
    'Mustard Oil',
    'grocery',
    'litre',
    1,
    Icons.local_drink_rounded,
  ),
  _p(
    'holud',
    'হলুদ গুঁড়া',
    'Turmeric Powder',
    'grocery',
    'packet',
    1,
    Icons.circle_rounded,
  ),
  _p(
    'morich_gura',
    'মরিচ গুঁড়া',
    'Chilli Powder',
    'grocery',
    'packet',
    1,
    Icons.whatshot_rounded,
  ),
  _p('jeera', 'জিরা', 'Cumin', 'grocery', 'packet', 1, Icons.circle_rounded),
  _p(
    'cha_pata',
    'চা পাতা',
    'Tea Leaves',
    'grocery',
    'packet',
    1,
    Icons.emoji_food_beverage_rounded,
  ),
  _p(
    'biscuit',
    'বিস্কুট',
    'Biscuit',
    'grocery',
    'packet',
    1,
    Icons.cookie_rounded,
  ),
  _p(
    'muri',
    'মুড়ি',
    'Puffed Rice',
    'grocery',
    'bag',
    1,
    Icons.rice_bowl_rounded,
  ),
  _p(
    'suji',
    'সুজি',
    'Semolina',
    'grocery',
    'packet',
    1,
    Icons.shopping_bag_rounded,
  ),
  _p('ghee', 'ঘি', 'Ghee', 'grocery', 'packet', 1, Icons.local_drink_rounded),

  // ---- Fruit (ফল) ----
  _p('kola', 'কলা', 'Banana', 'fruit', 'dozen', 1, Icons.eco_rounded),
  _p('apel', 'আপেল', 'Apple', 'fruit', 'kg', 1, Icons.apple_rounded),
  _p('komla', 'কমলা', 'Orange', 'fruit', 'kg', 1, Icons.circle_rounded),
  _p('aam', 'আম', 'Mango', 'fruit', 'kg', 1, Icons.circle_rounded),
  _p('anaros', 'আনারস', 'Pineapple', 'fruit', 'pcs', 1, Icons.eco_rounded),
  _p('pepe', 'পেঁপে', 'Papaya', 'fruit', 'pcs', 1, Icons.circle_rounded),
  _p('tormuj', 'তরমুজ', 'Watermelon', 'fruit', 'pcs', 1, Icons.circle_rounded),
  _p('angur', 'আঙুর', 'Grapes', 'fruit', 'kg', 1, Icons.circle_rounded),
  _p('peyara', 'পেয়ারা', 'Guava', 'fruit', 'kg', 1, Icons.circle_rounded),
  _p('khejur', 'খেজুর', 'Dates', 'fruit', 'packet', 1, Icons.circle_rounded),

  // ---- Dairy (দুগ্ধজাত) ----
  _p('dudh', 'দুধ', 'Milk', 'dairy', 'litre', 1, Icons.local_drink_rounded),
  _p('doi', 'দই', 'Yogurt', 'dairy', 'pcs', 1, Icons.local_drink_rounded),
  _p('paneer', 'পনির', 'Paneer', 'dairy', 'packet', 1, Icons.circle_rounded),
  _p('cheese', 'চিজ', 'Cheese', 'dairy', 'packet', 1, Icons.circle_rounded),
  _p('butter', 'মাখন', 'Butter', 'dairy', 'packet', 1, Icons.circle_rounded),
  _p(
    'powder_dudh',
    'গুঁড়া দুধ',
    'Powder Milk',
    'dairy',
    'packet',
    1,
    Icons.shopping_bag_rounded,
  ),

  // ---- Household (গৃহস্থালি) ----
  _p(
    'saban',
    'সাবান',
    'Soap',
    'household',
    'pcs',
    1,
    Icons.clean_hands_rounded,
  ),
  _p(
    'detergent',
    'ডিটারজেন্ট',
    'Detergent',
    'household',
    'packet',
    1,
    Icons.local_laundry_service_rounded,
  ),
  _p(
    'dishwash',
    'ডিশওয়াশ',
    'Dishwash',
    'household',
    'bottle',
    1,
    Icons.cleaning_services_rounded,
  ),
  _p(
    'tissue',
    'টিস্যু',
    'Tissue',
    'household',
    'packet',
    1,
    Icons.layers_rounded,
  ),
  _p(
    'toothpaste',
    'টুথপেস্ট',
    'Toothpaste',
    'household',
    'pcs',
    1,
    Icons.clean_hands_rounded,
  ),
  _p(
    'shampoo',
    'শ্যাম্পু',
    'Shampoo',
    'household',
    'bottle',
    1,
    Icons.local_drink_rounded,
  ),
  _p(
    'cleaner',
    'ফ্লোর ক্লিনার',
    'Floor Cleaner',
    'household',
    'bottle',
    1,
    Icons.cleaning_services_rounded,
  ),
  _p(
    'mosquito_coil',
    'মশার কয়েল',
    'Mosquito Coil',
    'household',
    'packet',
    1,
    Icons.circle_rounded,
  ),
  _p(
    'match',
    'ম্যাচ',
    'Matchbox',
    'household',
    'packet',
    1,
    Icons.whatshot_rounded,
  ),
  _p(
    'jharu',
    'ঝাড়ু',
    'Broom',
    'household',
    'pcs',
    1,
    Icons.cleaning_services_rounded,
  ),
];

/// Search presets by Bangla or English name, optionally within a category.
List<PresetItem> searchPresets(String query, {String category = 'all'}) {
  final q = query.trim().toLowerCase();
  return presetCatalog.where((preset) {
    if (category != 'all' && preset.presetCategory != category) return false;
    if (q.isEmpty) return true;
    return preset.nameBn.toLowerCase().contains(q) ||
        preset.nameEn.toLowerCase().contains(q);
  }).toList();
}
