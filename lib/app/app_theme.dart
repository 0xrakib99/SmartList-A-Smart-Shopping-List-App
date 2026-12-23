import 'package:flutter/material.dart';

/// App-wide Material 3 theme (light + dark from the same seed color).
abstract final class AppTheme {
  static const seedColor = Color(0xFF00897B);

  static ThemeData get light => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.light,
        ),
      );

  static ThemeData get dark => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.dark,
        ),
      );
}
