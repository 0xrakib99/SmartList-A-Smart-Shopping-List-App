import 'package:flutter/material.dart';

/// One selectable bazaar background theme: a common market item drawn
/// large and recognisable across every screen.
class BazaarTheme {
  const BazaarTheme({
    required this.id,
    required this.nameBn,
    required this.nameEn,
    required this.icon,
    required this.color,
    required this.accent,
    required this.lightTop,
    required this.lightBottom,
    required this.darkTop,
    required this.darkBottom,
  });

  final String id;
  final String nameBn;
  final String nameEn;
  final IconData icon;
  final Color color;
  final Color accent;
  final Color lightTop;
  final Color lightBottom;
  final Color darkTop;
  final Color darkBottom;

  String nameFor(String locale) => locale == 'bn' ? nameBn : nameEn;
}

const bazaarThemes = <BazaarTheme>[
  BazaarTheme(id: 'alu', nameBn: 'আলু', nameEn: 'Potato', icon: Icons.circle_rounded, color: Color(0xFFB07D3C), accent: Color(0xFF8D5A24), lightTop: Color(0xFFFFF6E8), lightBottom: Color(0xFFFFE9C9), darkTop: Color(0xFF1D150B), darkBottom: Color(0xFF2A1D0F)),
  BazaarTheme(id: 'begun', nameBn: 'বেগুন', nameEn: 'Brinjal', icon: Icons.egg_alt_rounded, color: Color(0xFF6A1B9A), accent: Color(0xFF2E7D32), lightTop: Color(0xFFF6EEFF), lightBottom: Color(0xFFE9DAFF), darkTop: Color(0xFF170D26), darkBottom: Color(0xFF241238)),
  BazaarTheme(id: 'tomato', nameBn: 'টমেটো', nameEn: 'Tomato', icon: Icons.circle_rounded, color: Color(0xFFE53935), accent: Color(0xFF2E7D32), lightTop: Color(0xFFFFF0EE), lightBottom: Color(0xFFFFDAD4), darkTop: Color(0xFF260E0C), darkBottom: Color(0xFF381310)),
  BazaarTheme(id: 'gajor', nameBn: 'গাজর', nameEn: 'Carrot', icon: Icons.change_history_rounded, color: Color(0xFFEF6C00), accent: Color(0xFF43A047), lightTop: Color(0xFFFFF3E6), lightBottom: Color(0xFFFFE0BC), darkTop: Color(0xFF241305), darkBottom: Color(0xFF351B07)),
  BazaarTheme(id: 'morich', nameBn: 'মরিচ', nameEn: 'Chili', icon: Icons.local_fire_department_rounded, color: Color(0xFFC62828), accent: Color(0xFF2E7D32), lightTop: Color(0xFFFFF1F1), lightBottom: Color(0xFFFFD9D9), darkTop: Color(0xFF260909), darkBottom: Color(0xFF380D0D)),
  BazaarTheme(id: 'peyaj', nameBn: 'পেঁয়াজ', nameEn: 'Onion', icon: Icons.bubble_chart_rounded, color: Color(0xFFAD5A8C), accent: Color(0xFF7B3F63), lightTop: Color(0xFFFFF0F7), lightBottom: Color(0xFFFFDCEC), darkTop: Color(0xFF22101B), darkBottom: Color(0xFF321627)),
  BazaarTheme(id: 'mach', nameBn: 'মাছ', nameEn: 'Fish', icon: Icons.set_meal_rounded, color: Color(0xFF0277BD), accent: Color(0xFF4FC3F7), lightTop: Color(0xFFEAF6FF), lightBottom: Color(0xFFCFEAFF), darkTop: Color(0xFF071A28), darkBottom: Color(0xFF0B273C)),
  BazaarTheme(id: 'dim', nameBn: 'ডিম', nameEn: 'Egg', icon: Icons.egg_rounded, color: Color(0xFFF2A93B), accent: Color(0xFFFFF3D6), lightTop: Color(0xFFFFF9EA), lightBottom: Color(0xFFFFEDC2), darkTop: Color(0xFF211806), darkBottom: Color(0xFF30220A)),
  BazaarTheme(id: 'dudh', nameBn: 'দুধ', nameEn: 'Milk', icon: Icons.local_drink_rounded, color: Color(0xFF5B8DEF), accent: Color(0xFFFFFFFF), lightTop: Color(0xFFF0F6FF), lightBottom: Color(0xFFDCEBFF), darkTop: Color(0xFF0B1626), darkBottom: Color(0xFF12233A)),
  BazaarTheme(id: 'fol', nameBn: 'ফল', nameEn: 'Fruit', icon: Icons.apple_rounded, color: Color(0xFFD81B60), accent: Color(0xFF43A047), lightTop: Color(0xFFFFF0F5), lightBottom: Color(0xFFFFD6E4), darkTop: Color(0xFF260B16), darkBottom: Color(0xFF381020)),
  BazaarTheme(id: 'bag', nameBn: 'বাজারের ব্যাগ', nameEn: 'Bazaar Bag', icon: Icons.shopping_bag_rounded, color: Color(0xFF00897B), accent: Color(0xFFE53935), lightTop: Color(0xFFEFFAF5), lightBottom: Color(0xFFD6F2E4), darkTop: Color(0xFF0A1B16), darkBottom: Color(0xFF10281F)),
  BazaarTheme(id: 'shak', nameBn: 'শাক', nameEn: 'Leafy Greens', icon: Icons.eco_rounded, color: Color(0xFF2E9E4F), accent: Color(0xFF1B6B34), lightTop: Color(0xFFF0FBF0), lightBottom: Color(0xFFD8F3D8), darkTop: Color(0xFF0A1F10), darkBottom: Color(0xFF102E18)),
  BazaarTheme(id: 'lebu', nameBn: 'লেবু', nameEn: 'Lemon', icon: Icons.lens_rounded, color: Color(0xFFF2C618), accent: Color(0xFF7CB342), lightTop: Color(0xFFFFFBEA), lightBottom: Color(0xFFFFF2B8), darkTop: Color(0xFF221D05), darkBottom: Color(0xFF332B08)),
  BazaarTheme(id: 'ruti', nameBn: 'রুটি', nameEn: 'Bread', icon: Icons.bakery_dining_rounded, color: Color(0xFFC68642), accent: Color(0xFF9A5F28), lightTop: Color(0xFFFFF6EC), lightBottom: Color(0xFFFFE4C4), darkTop: Color(0xFF211407), darkBottom: Color(0xFF301D0A)),
  BazaarTheme(id: 'cha', nameBn: 'চা', nameEn: 'Tea', icon: Icons.coffee_rounded, color: Color(0xFF8D5A2B), accent: Color(0xFFD7A86E), lightTop: Color(0xFFFFF5EA), lightBottom: Color(0xFFFFE3C2), darkTop: Color(0xFF201207), darkBottom: Color(0xFF2F1B0A)),
];

BazaarTheme bazaarThemeById(String id) =>
    bazaarThemes.firstWhere((t) => t.id == id, orElse: () => bazaarThemes[10]);
