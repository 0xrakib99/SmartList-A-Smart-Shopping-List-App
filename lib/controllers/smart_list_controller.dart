import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';

import '../models/list_totals.dart';
import '../models/monthly_history.dart';
import '../models/preset_item.dart';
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
  final themeMode = ThemeMode.light.obs;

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
      _listsBox!.values.map((e) => ShoppingListModel.fromMap(e as Map)).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
    );
    items.assignAll(
      _itemsBox!.values.map((e) => ShoppingItemModel.fromMap(e as Map)).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
    );
    // v8 migration: purchased items saved before purchasedAt existed get
    // their list's completed date (else their creation date), so monthly
    // history shows old purchases instead of losing them.
    final listsById = {for (final list in lists) list.id: list};
    for (final item in items) {
      if (item.purchased && item.purchasedAt == null) {
        item.purchasedAt =
            listsById[item.listId]?.completedAt ?? item.createdAt;
        unawaited(_itemsBox!.put(item.id, item.toMap()));
      }
    }
    localeCode.value = (_settingsBox!.get('locale') as String?) ?? 'bn';
    final theme = (_settingsBox!.get('theme') as String?) ?? 'light';
    // v7 removed bazaar themes; clear any saved choice from older versions.
    _settingsBox!.delete('bazaar_theme');
    // v9 removed the System appearance; migrate saved choices to Light.
    themeMode.value = theme == 'dark' ? ThemeMode.dark : ThemeMode.light;
    if (theme != 'light' && theme != 'dark') {
      unawaited(_settingsBox!.put('theme', 'light'));
    }
  }

  List<ShoppingListModel> get activeLists =>
      lists.where((l) => !l.isCompleted).toList();

  List<ShoppingListModel> get historyLists =>
      lists.where((l) => l.isCompleted).toList()..sort(
        (a, b) => (b.completedAt ?? b.createdAt).compareTo(
          a.completedAt ?? a.createdAt,
        ),
      );

  List<ShoppingItemModel> itemsForList(String listId) =>
      items.where((i) => i.listId == listId).toList();

  ListTotals totalsForList(String listId) =>
      calculateTotals(itemsForList(listId));

  MonthlyHistory monthlyHistory(int year, int month) => calculateMonthlyHistory(
    items: items,
    lists: lists,
    year: year,
    month: month,
  );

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

  /// Most recent active list, creating a default one when none exists.
  /// Lets Home open preset bazaar items even before any list is made.
  Future<ShoppingListModel> ensureActiveList(String defaultName) async {
    final active = activeLists;
    if (active.isNotEmpty) return active.first;
    return createList(defaultName);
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
    for (final item in itemsForList(id)) {
      if (item.purchased && item.purchasedAt == null) {
        item.purchasedAt = list.completedAt;
        await _itemsBox!.put(item.id, item.toMap());
      }
    }
    items.refresh();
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
    // Update UI first so tap-to-add feels instant; Hive write follows.
    items.add(item);
    await _itemsBox!.put(item.id, item.toMap());
    return item;
  }

  /// The item in [listId] that came from [preset], if already added.
  ShoppingItemModel? presetItemInList(String listId, PresetItem preset) {
    for (final item in itemsForList(listId)) {
      if (preset.matchesName(item.name)) return item;
    }
    return null;
  }

  /// Tap-to-add a preset bazaar item. Tapping again increases quantity
  /// instead of creating a duplicate row.
  Future<ShoppingItemModel> addPreset({
    required String listId,
    required PresetItem preset,
  }) async {
    final existing = presetItemInList(listId, preset);
    if (existing != null) {
      final updated = existing.copy()
        ..quantity = _roundQuantity(existing.quantity + preset.defaultQuantity)
        ..purchased = false
        ..purchasedAt = null;
      await updateItem(updated);
      return updated;
    }
    return addItem(
      listId: listId,
      name: preset.nameFor(localeCode.value),
      quantity: preset.defaultQuantity,
      unit: preset.unit,
      category: preset.itemCategory,
    );
  }

  /// +/- stepper on a preset row. Dropping to zero removes the item.
  Future<void> adjustPresetQuantity({
    required String listId,
    required PresetItem preset,
    required double delta,
  }) async {
    final existing = presetItemInList(listId, preset);
    if (existing == null) {
      if (delta > 0) await addPreset(listId: listId, preset: preset);
      return;
    }
    final quantity = _roundQuantity(existing.quantity + delta);
    if (quantity <= 0) {
      await deleteItem(existing.id);
      return;
    }
    await updateItem(existing.copy()..quantity = quantity);
  }

  double _roundQuantity(double value) => (value * 100).roundToDouble() / 100;

  Future<void> updateItem(ShoppingItemModel updated) async {
    // Keep purchased flag and purchasedAt in step whichever path edits.
    if (!updated.purchased) {
      updated.purchasedAt = null;
    } else {
      updated.purchasedAt ??= DateTime.now();
    }
    final index = items.indexWhere((i) => i.id == updated.id);
    if (index >= 0) items[index] = updated;
    items.refresh();
    await _itemsBox!.put(updated.id, updated.toMap());
  }

  Future<void> deleteItem(String id) async {
    items.removeWhere((i) => i.id == id);
    await _itemsBox!.delete(id);
  }

  Future<void> togglePurchased(String id, bool value) async {
    final index = items.indexWhere((i) => i.id == id);
    if (index < 0) return;
    final item = items[index].copy()
      ..purchased = value
      ..purchasedAt = value ? DateTime.now() : null;
    await updateItem(item);
  }

  List<ShoppingListModel> searchLists(String query, {required bool history}) {
    final source = history ? historyLists : activeLists;
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return source;
    return source.where((list) {
      if (list.name.toLowerCase().contains(q)) return true;
      return itemsForList(list.id).any((i) => i.name.toLowerCase().contains(q));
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
    // Only Light and Dark exist; anything else falls back to Light.
    final effective = mode == ThemeMode.dark ? ThemeMode.dark : ThemeMode.light;
    themeMode.value = effective;
    await _settingsBox!.put('theme', effective.name);
    Get.changeThemeMode(effective);
  }
}
