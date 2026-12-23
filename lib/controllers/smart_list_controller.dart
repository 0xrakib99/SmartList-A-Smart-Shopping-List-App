import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';

import '../models/list_totals.dart';
import '../models/shopping_item_model.dart';
import '../models/shopping_list_model.dart';
import '../services/hive_storage_service.dart';

class SmartListController extends GetxController {
  SmartListController({this._listsBox, this._itemsBox, this._settingsBox});

  Box? _listsBox;
  Box? _itemsBox;
  Box? _settingsBox;

  final lists = <ShoppingListModel>[].obs;
  final items = <ShoppingItemModel>[].obs;
  final localeCode = 'bn'.obs;
  final themeMode = ThemeMode.system.obs;

  int _counter = 0;

  String _newId() {
    _counter++;
    return '${DateTime.now().microsecondsSinceEpoch}-$_counter';
  }

  Future<void> init() async {
    _listsBox ??= await HiveStorageService.openListsBox();
    _itemsBox ??= await HiveStorageService.openItemsBox();
    _settingsBox ??= await HiveStorageService.openSettingsBox();
    loadAll();
  }

  void loadAll() {
    lists.assignAll(
      _listsBox!.values
          .map((e) => ShoppingListModel.fromMap(e as Map))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
    );
    items.assignAll(
      _itemsBox!.values
          .map((e) => ShoppingItemModel.fromMap(e as Map))
          .toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
    );
    localeCode.value = (_settingsBox!.get('locale') as String?) ?? 'bn';
    final theme = (_settingsBox!.get('theme') as String?) ?? 'system';
    themeMode.value = switch (theme) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  List<ShoppingListModel> get activeLists =>
      lists.where((l) => !l.isCompleted).toList();

  List<ShoppingListModel> get historyLists =>
      lists.where((l) => l.isCompleted).toList()
        ..sort((a, b) =>
            (b.completedAt ?? b.createdAt).compareTo(a.completedAt ?? a.createdAt));

  List<ShoppingItemModel> itemsForList(String listId) =>
      items.where((i) => i.listId == listId).toList();

  ListTotals totalsForList(String listId) =>
      calculateTotals(itemsForList(listId));

  ListTotals get activeTotals {
    final activeIds = activeLists.map((l) => l.id).toSet();
    return calculateTotals(items.where((i) => activeIds.contains(i.listId)));
  }

  ShoppingListModel? listById(String id) {
    for (final list in lists) {
      if (list.id == id) return list;
    }
    return null;
  }

  Future<ShoppingListModel> createList(String name) async {
    final list = ShoppingListModel(
      id: _newId(),
      name: name.trim(),
      createdAt: DateTime.now(),
      colorIndex: lists.length % 6,
    );
    await _listsBox!.put(list.id, list.toMap());
    lists.insert(0, list);
    return list;
  }

  Future<void> renameList(String id, String name) async {
    final list = listById(id);
    if (list == null) return;
    list.name = name.trim();
    await _listsBox!.put(id, list.toMap());
    lists.refresh();
  }

  Future<void> deleteList(String id) async {
    final itemIds = itemsForList(id).map((i) => i.id).toList();
    for (final itemId in itemIds) {
      await _itemsBox!.delete(itemId);
    }
    await _listsBox!.delete(id);
    items.removeWhere((i) => i.listId == id);
    lists.removeWhere((l) => l.id == id);
  }

  Future<ShoppingListModel> duplicateList(String id, String copySuffix) async {
    final source = listById(id)!;
    final copy = await createList('${source.name} $copySuffix');
    for (final item in itemsForList(id)) {
      final cloned = ShoppingItemModel(
        id: _newId(),
        listId: copy.id,
        name: item.name,
        quantity: item.quantity,
        unit: item.unit,
        pricePerUnit: item.pricePerUnit,
        category: item.category,
        purchased: false,
        createdAt: DateTime.now(),
        note: item.note,
      );
      await _itemsBox!.put(cloned.id, cloned.toMap());
      items.add(cloned);
    }
    return copy;
  }

  Future<void> completeList(String id) async {
    final list = listById(id);
    if (list == null) return;
    list.completedAt = DateTime.now();
    await _listsBox!.put(id, list.toMap());
    lists.refresh();
  }

  Future<void> reopenList(String id) async {
    final list = listById(id);
    if (list == null) return;
    list.completedAt = null;
    await _listsBox!.put(id, list.toMap());
    lists.refresh();
  }

  Future<ShoppingItemModel> addItem({
    required String listId,
    required String name,
    double quantity = 1,
    String unit = 'pcs',
    double pricePerUnit = 0,
    String category = 'other',
    String note = '',
  }) async {
    final item = ShoppingItemModel(
      id: _newId(),
      listId: listId,
      name: name.trim(),
      quantity: quantity,
      unit: unit,
      pricePerUnit: pricePerUnit,
      category: category,
      createdAt: DateTime.now(),
      note: note.trim(),
    );
    await _itemsBox!.put(item.id, item.toMap());
    items.add(item);
    return item;
  }

  Future<void> updateItem(ShoppingItemModel updated) async {
    await _itemsBox!.put(updated.id, updated.toMap());
    final index = items.indexWhere((i) => i.id == updated.id);
    if (index >= 0) items[index] = updated;
    items.refresh();
  }

  Future<void> deleteItem(String id) async {
    await _itemsBox!.delete(id);
    items.removeWhere((i) => i.id == id);
  }

  Future<void> togglePurchased(String id, bool value) async {
    final index = items.indexWhere((i) => i.id == id);
    if (index < 0) return;
    final item = items[index].copy()..purchased = value;
    await updateItem(item);
  }

  List<ShoppingListModel> searchLists(String query, {required bool history}) {
    final source = history ? historyLists : activeLists;
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return source;
    return source.where((list) {
      if (list.name.toLowerCase().contains(q)) return true;
      return itemsForList(list.id)
          .any((i) => i.name.toLowerCase().contains(q));
    }).toList();
  }

  Future<void> setLocale(String code) async {
    localeCode.value = code;
    await _settingsBox!.put('locale', code);
    Get.updateLocale(
      code == 'bn' ? const Locale('bn', 'BD') : const Locale('en', 'US'),
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    await _settingsBox!.put('theme', mode.name);
    Get.changeThemeMode(mode);
  }
}
