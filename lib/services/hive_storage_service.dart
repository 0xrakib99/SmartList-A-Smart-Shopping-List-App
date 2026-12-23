import 'package:hive/hive.dart';

/// Opens the app's Hive boxes. Box names are part of the stored data
/// format and must not change, or existing user data would be lost.
abstract final class HiveStorageService {
  static Future<Box> openListsBox() => Hive.openBox('smart_lists');

  static Future<Box> openItemsBox() => Hive.openBox('smart_items');

  static Future<Box> openSettingsBox() => Hive.openBox('smart_settings');
}
