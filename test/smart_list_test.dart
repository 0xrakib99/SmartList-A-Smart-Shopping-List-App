import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:smart_list/app/smart_list_app.dart';
import 'package:smart_list/controllers/smart_list_controller.dart';
import 'package:smart_list/core/formatters.dart';
import 'package:smart_list/models/item_filter.dart';
import 'package:smart_list/models/list_totals.dart';
import 'package:smart_list/models/monthly_history.dart';
import 'package:smart_list/models/shopping_list_model.dart';
import 'package:smart_list/models/preset_item.dart';
import 'package:smart_list/models/shopping_item_model.dart';
import 'package:smart_list/screens/preset_items_page.dart';
import 'package:smart_list/screens/settings_page.dart';
import 'package:smart_list/translations/app_translations.dart';

ShoppingItemModel item({
  String id = '1',
  String name = 'Rice',
  double quantity = 2,
  double price = 70,
  bool purchased = false,
  String category = 'grocery',
  String listId = 'list1',
  DateTime? purchasedAt,
  DateTime? createdAt,
}) {
  return ShoppingItemModel(
    id: id,
    listId: listId,
    name: name,
    quantity: quantity,
    unit: 'kg',
    pricePerUnit: price,
    category: category,
    purchased: purchased,
    purchasedAt: purchasedAt,
    createdAt: createdAt ?? DateTime(2026, 12, 23),
  );
}

void main() {
  group('totals', () {
    test('hand-computed total purchased remaining', () {
      // Rice 2*70=140 purchased, Oil 1*180=180, Egg 12*12.5=150.
      final totals = calculateTotals([
        item(purchased: true),
        item(id: '2', name: 'Oil', quantity: 1, price: 180),
        item(id: '3', name: 'Egg', quantity: 12, price: 12.5),
      ]);
      expect(totals.total, 470);
      expect(totals.purchased, 140);
      expect(totals.remaining, 330);
      expect(totals.itemCount, 3);
      expect(totals.purchasedCount, 1);
      expect(totals.progress, closeTo(1 / 3, 0.001));
    });

    test('empty list totals are zero', () {
      final totals = calculateTotals(const []);
      expect(totals.total, 0);
      expect(totals.progress, 0);
    });

    test('zero price item counts but adds no money', () {
      final totals = calculateTotals([item(price: 0, purchased: true)]);
      expect(totals.total, 0);
      expect(totals.purchasedCount, 1);
    });
  });

  group('monthly history', () {
    ShoppingListModel list(String id, {DateTime? completedAt}) =>
        ShoppingListModel(
          id: id,
          name: id,
          createdAt: DateTime(2026, 11, 20),
          completedAt: completedAt,
        );

    test('hand-computed days, month boundary, unpurchased excluded', () {
      final lists = [
        list('list1', completedAt: DateTime(2026, 12, 10, 18)),
        list('list2'),
      ];
      final items = [
        // 1 Dec: Rice 2*70=140 + Oil 1*180=180 => 320
        item(purchased: true, purchasedAt: DateTime(2026, 12, 1, 9)),
        item(
          id: '2',
          name: 'Oil',
          quantity: 1,
          price: 180,
          purchased: true,
          purchasedAt: DateTime(2026, 12, 1, 20),
        ),
        // 23 Dec, other list: Egg 12*12.5=150
        item(
          id: '3',
          name: 'Egg',
          quantity: 12,
          price: 12.5,
          listId: 'list2',
          purchased: true,
          purchasedAt: DateTime(2026, 12, 23, 8),
        ),
        // Unpurchased in December: never counts.
        item(
          id: '4',
          name: 'Milk',
          quantity: 2,
          price: 90,
          purchasedAt: null,
          createdAt: DateTime(2026, 12, 5),
        ),
        // Month boundaries: 30 Nov and 1 Jan are not December.
        item(
          id: '5',
          name: 'Nov',
          quantity: 1,
          price: 500,
          purchased: true,
          purchasedAt: DateTime(2026, 11, 30, 23, 59),
        ),
        item(
          id: '6',
          name: 'Jan',
          quantity: 1,
          price: 600,
          purchased: true,
          purchasedAt: DateTime(2027, 1, 1, 0, 1),
        ),
        // Old data, no purchasedAt: falls back to list completedAt 10 Dec.
        // Potato 3*50=150
        item(id: '7', name: 'Potato', quantity: 3, price: 50, purchased: true),
        // Old data, list not completed: falls back to createdAt 11 Dec.
        // Onion 1*80=80
        item(
          id: '8',
          name: 'Onion',
          quantity: 1,
          price: 80,
          listId: 'list2',
          purchased: true,
          createdAt: DateTime(2026, 12, 11, 7),
        ),
      ];
      final dec = calculateMonthlyHistory(
        items: items,
        lists: lists,
        year: 2026,
        month: 12,
      );
      // Days newest first: 23, 11, 10, 1 Dec.
      expect(dec.days.map((d) => d.date.day).toList(), [23, 11, 10, 1]);
      expect(dec.days.map((d) => d.total).toList(), [150, 80, 150, 320]);
      expect(dec.days.last.itemCount, 2);
      // 150+80+150+320 = 700, 5 purchased items.
      expect(dec.total, 700);
      expect(dec.itemCount, 5);

      final nov = calculateMonthlyHistory(
        items: items,
        lists: lists,
        year: 2026,
        month: 11,
      );
      expect(nov.total, 500);
      expect(nov.days.single.date, DateTime(2026, 11, 30));
      final jan = calculateMonthlyHistory(
        items: items,
        lists: lists,
        year: 2027,
        month: 1,
      );
      expect(jan.total, 600);
      final empty = calculateMonthlyHistory(
        items: items,
        lists: lists,
        year: 2026,
        month: 10,
      );
      expect(empty.total, 0);
      expect(empty.days, isEmpty);
    });

    test('purchasedAt survives map round trip, old map loads as null', () {
      final bought = item(purchased: true, purchasedAt: DateTime(2026, 12, 2));
      final restored = ShoppingItemModel.fromMap(bought.toMap());
      expect(restored.purchasedAt, DateTime(2026, 12, 2));
      final oldMap = bought.toMap()..remove('purchasedAt');
      expect(ShoppingItemModel.fromMap(oldMap).purchasedAt, isNull);
    });
  });

  group('search and category', () {
    final items = [
      item(name: 'Rice'),
      item(id: '2', name: 'Apple', category: 'fruit'),
      item(id: '3', name: 'Milk', category: 'dairy'),
    ];

    test('search by name case-insensitive', () {
      expect(searchItems(items, 'app').single.name, 'Apple');
      expect(searchItems(items, 'RICE').single.name, 'Rice');
      expect(searchItems(items, 'xyz'), isEmpty);
    });

    test('category filter combined with search', () {
      expect(searchItems(items, '', category: 'fruit').single.name, 'Apple');
      expect(searchItems(items, 'milk', category: 'fruit'), isEmpty);
      expect(searchItems(items, '', category: 'all').length, 3);
    });
  });

  group('preset bazaar catalog', () {
    test('alu begun and every category present, ids unique', () {
      final ids = presetCatalog.map((e) => e.id).toSet();
      expect(ids.length, presetCatalog.length);
      expect(presetCatalog.length, 78);
      for (final category in presetCategoryKeys) {
        expect(
          presetCatalog.where((e) => e.presetCategory == category).length,
          greaterThanOrEqualTo(5),
          reason: category,
        );
      }
      final alu = presetCatalog.firstWhere((e) => e.id == 'alu');
      expect(alu.nameBn, 'আলু');
      expect(alu.nameEn, 'Potato');
      expect(alu.unit, 'kg');
      final begun = presetCatalog.firstWhere((e) => e.id == 'begun');
      expect(begun.nameBn, 'বেগুন');
      expect(begun.presetCategory, 'vegetable');
    });

    test('search presets by Bangla and English, category filter', () {
      expect(searchPresets('আলু').single.id, 'alu');
      expect(searchPresets('brinjal').single.id, 'begun');
      expect(searchPresets('', category: 'fish').length, 10);
      expect(searchPresets('আলু', category: 'fish'), isEmpty);
      expect(searchPresets('xyz'), isEmpty);
    });

    test('fish and meat presets store meat_fish category', () {
      expect(
        presetCatalog.firstWhere((e) => e.id == 'rui').itemCategory,
        'meat_fish',
      );
      expect(
        presetCatalog.firstWhere((e) => e.id == 'goru').itemCategory,
        'meat_fish',
      );
    });
  });

  test('BDT formatting', () {
    expect(formatBdt(0), '৳0');
    expect(formatBdt(1250), '৳1,250');
    expect(formatBdt(99.5), '৳99.50');
  });

  test('Bangla digits normalize for number fields', () {
    expect(normalizeDigits('৫০০'), '500');
    expect(normalizeDigits('১২.৫'), '12.5');
    expect(normalizeDigits('70'), '70');
  });

  group('controller CRUD and history with Hive', () {
    late Directory tempDir;
    late SmartListController controller;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('smart_list_test');
      Hive.init(tempDir.path);
      controller = SmartListController(
        listsBox: await Hive.openBox('lists_test'),
        itemsBox: await Hive.openBox('items_test'),
        settingsBox: await Hive.openBox('settings_test'),
      );
      controller.loadAll();
    });

    tearDown(() async {
      await Hive.close();
      await tempDir.delete(recursive: true);
    });

    test('fresh database starts empty, no demo data', () {
      expect(controller.lists, isEmpty);
      expect(controller.items, isEmpty);
    });

    test('create list, add/edit/delete item, totals update', () async {
      final list = await controller.createList('Weekly');
      final rice = await controller.addItem(
        listId: list.id,
        name: 'Rice',
        quantity: 5,
        unit: 'kg',
        pricePerUnit: 70,
        category: 'grocery',
      );
      await controller.addItem(
        listId: list.id,
        name: 'Oil',
        quantity: 2,
        unit: 'litre',
        pricePerUnit: 180,
      );
      // 5*70 + 2*180 = 710
      expect(controller.totalsForList(list.id).total, 710);

      await controller.togglePurchased(rice.id, true);
      var totals = controller.totalsForList(list.id);
      expect(totals.purchased, 350);
      expect(totals.remaining, 360);

      final edited = controller.items.firstWhere((i) => i.id == rice.id).copy()
        ..quantity = 10;
      await controller.updateItem(edited);
      totals = controller.totalsForList(list.id);
      expect(totals.total, 1060);
      expect(totals.purchased, 700);

      await controller.deleteItem(rice.id);
      expect(controller.totalsForList(list.id).total, 360);
      expect(controller.itemsForList(list.id).length, 1);
    });

    test(
      'complete moves to history, reopen returns, duplicate resets',
      () async {
        final list = await controller.createList('Bazar');
        final egg = await controller.addItem(
          listId: list.id,
          name: 'Egg',
          quantity: 12,
          pricePerUnit: 12,
        );
        await controller.togglePurchased(egg.id, true);

        await controller.completeList(list.id);
        expect(controller.activeLists, isEmpty);
        expect(controller.historyLists.single.name, 'Bazar');
        expect(controller.totalsForList(list.id).total, 144);

        final copy = await controller.duplicateList(list.id, '(copy)');
        expect(copy.name, 'Bazar (copy)');
        expect(controller.itemsForList(copy.id).single.purchased, isFalse);
        expect(controller.activeLists.single.id, copy.id);

        await controller.reopenList(list.id);
        expect(controller.historyLists, isEmpty);
        expect(controller.activeLists.length, 2);
      },
    );

    test('search lists by item name and delete list removes items', () async {
      final list = await controller.createList('Weekly');
      await controller.addItem(listId: list.id, name: 'Potato');
      expect(controller.searchLists('pota', history: false).single.id, list.id);
      expect(controller.searchLists('xyz', history: false), isEmpty);

      await controller.deleteList(list.id);
      expect(controller.lists, isEmpty);
      expect(controller.items, isEmpty);
    });

    test('preset tap-add, repeat tap increments, stepper removes', () async {
      final list = await controller.createList('Bazar');
      final alu = presetCatalog.firstWhere((e) => e.id == 'alu');
      final begun = presetCatalog.firstWhere((e) => e.id == 'begun');

      await controller.addPreset(listId: list.id, preset: alu);
      expect(controller.itemsForList(list.id).single.name, 'আলু');
      expect(controller.itemsForList(list.id).single.quantity, 1);
      expect(controller.itemsForList(list.id).single.category, 'vegetable');

      // Second tap: same row, quantity grows, no duplicate.
      await controller.addPreset(listId: list.id, preset: alu);
      expect(controller.itemsForList(list.id).length, 1);
      expect(controller.itemsForList(list.id).single.quantity, 2);

      await controller.addPreset(listId: list.id, preset: begun);
      expect(controller.itemsForList(list.id).length, 2);
      expect(controller.presetItemInList(list.id, begun)?.name, 'বেগুন');

      // Stepper down by 0.5 kg steps; reaching zero removes the row.
      await controller.adjustPresetQuantity(
        listId: list.id,
        preset: alu,
        delta: -alu.stepQuantity,
      );
      expect(controller.presetItemInList(list.id, alu)?.quantity, 1.5);
      await controller.adjustPresetQuantity(
        listId: list.id,
        preset: begun,
        delta: -1,
      );
      expect(controller.presetItemInList(list.id, begun), isNull);
      expect(controller.itemsForList(list.id).length, 1);

      // Manual add still works alongside presets.
      await controller.addItem(listId: list.id, name: 'Custom item');
      expect(controller.itemsForList(list.id).length, 2);
    });

    test('toggle purchased sets and clears purchasedAt', () async {
      final list = await controller.createList('Bazar');
      final rice = await controller.addItem(
        listId: list.id,
        name: 'Rice',
        quantity: 2,
        pricePerUnit: 70,
      );
      expect(controller.items.single.purchasedAt, isNull);
      await controller.togglePurchased(rice.id, true);
      final boughtAt = controller.items.single.purchasedAt;
      expect(boughtAt, isNotNull);
      final now = DateTime.now();
      final history = controller.monthlyHistory(now.year, now.month);
      expect(history.total, 140);
      expect(history.days.single.date, DateTime(now.year, now.month, now.day));
      await controller.togglePurchased(rice.id, false);
      expect(controller.items.single.purchasedAt, isNull);
      expect(controller.monthlyHistory(now.year, now.month).total, 0);
    });

    test(
      'day/month totals auto-sum, edit recalculates, unmark removes',
      () async {
        // No manual amount entry: totals come only from purchased
        // items' quantity * price (alu + fish bought today).
        final list = await controller.createList('Bazar');
        final alu = await controller.addItem(
          listId: list.id,
          name: 'Alu',
          quantity: 2,
          pricePerUnit: 50,
        );
        final fish = await controller.addItem(
          listId: list.id,
          name: 'Fish',
          quantity: 1,
          pricePerUnit: 400,
        );
        final now = DateTime.now();
        expect(controller.monthlyHistory(now.year, now.month).total, 0);
        await controller.togglePurchased(alu.id, true);
        await controller.togglePurchased(fish.id, true);
        // 2*50 + 1*400 = 500 for today and for the month.
        var history = controller.monthlyHistory(now.year, now.month);
        expect(history.total, 500);
        expect(history.days.single.total, 500);
        expect(history.itemCount, 2);
        // Editing quantity/price of a purchased item recalculates:
        // alu 3*60=180, fish 400 => 580.
        final edited = controller.items.firstWhere((i) => i.id == alu.id).copy()
          ..quantity = 3
          ..pricePerUnit = 60;
        await controller.updateItem(edited);
        history = controller.monthlyHistory(now.year, now.month);
        expect(history.total, 580);
        expect(history.days.single.total, 580);
        // Unmarking purchased removes it from the total: 580-400=180.
        await controller.togglePurchased(fish.id, false);
        history = controller.monthlyHistory(now.year, now.month);
        expect(history.total, 180);
        expect(history.itemCount, 1);
      },
    );

    test('migration fills purchasedAt from completedAt, persists', () async {
      // Seed raw maps exactly like v7 saved them (no purchasedAt key).
      final listsBox = Hive.box('lists_test');
      final itemsBox = Hive.box('items_test');
      await listsBox.put('old1', {
        'id': 'old1',
        'name': 'Old Bazar',
        'createdAt': DateTime(2026, 12, 1).toIso8601String(),
        'completedAt': DateTime(2026, 12, 10, 18).toIso8601String(),
        'colorIndex': 0,
      });
      await itemsBox.put('olditem', {
        'id': 'olditem',
        'listId': 'old1',
        'name': 'Rice',
        'quantity': 2.0,
        'unit': 'kg',
        'pricePerUnit': 70.0,
        'category': 'grocery',
        'purchased': true,
        'createdAt': DateTime(2026, 12, 1).toIso8601String(),
        'note': '',
      });
      controller.loadAll();
      expect(controller.items.single.purchasedAt, DateTime(2026, 12, 10, 18));
      expect(controller.monthlyHistory(2026, 12).total, 140);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      final raw = itemsBox.get('olditem') as Map;
      expect(raw['purchasedAt'], DateTime(2026, 12, 10, 18).toIso8601String());
    });

    test('persistence survives reload from Hive', () async {
      final list = await controller.createList('Saved');
      await controller.addItem(
        listId: list.id,
        name: 'Milk',
        quantity: 2,
        pricePerUnit: 90,
      );
      final reloaded = SmartListController(
        listsBox: Hive.box('lists_test'),
        itemsBox: Hive.box('items_test'),
        settingsBox: Hive.box('settings_test'),
      );
      reloaded.loadAll();
      expect(reloaded.lists.single.name, 'Saved');
      expect(reloaded.totalsForList(list.id).total, 180);
    });
  });

  testWidgets('app pumps home, settings and history in Bangla', (tester) async {
    // Real file IO (temp dir + Hive) must run outside the fake-async zone,
    // otherwise the awaits below can hang inside testWidgets.
    late Directory tempDir;
    late SmartListController controller;
    await tester.runAsync(() async {
      tempDir = await Directory.systemTemp.createTemp('smart_list_widget');
      Hive.init(tempDir.path);
      controller = SmartListController(
        listsBox: await Hive.openBox('lists_widget'),
        itemsBox: await Hive.openBox('items_widget'),
        settingsBox: await Hive.openBox('settings_widget'),
      );
      controller.loadAll();
    });
    Get.put(controller, permanent: true);
    addTearDown(() async {
      await Get.delete<SmartListController>(force: true);
      await tester.runAsync(() async {
        await Hive.close();
        await tempDir.delete(recursive: true);
      });
    });

    await tester.pumpWidget(const SmartListApp());
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('SmartList'), findsWidgets);
    expect(find.text('নতুন তালিকা'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('ইতিহাস'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('এই মাসে কোনো কেনাকাটা নেই'), findsOneWidget);
    expect(find.byKey(const ValueKey('history-month-total')), findsOneWidget);
    expect(find.text('৳0'), findsOneWidget);

    // Settings lives in the home AppBar gear, not the bottom nav.
    expect(find.text('সেটিংস'), findsNothing);
    await tester.tap(find.text('তালিকা'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const ValueKey('home-settings-button')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings only language and appearance, no bazaar theme', (
    tester,
  ) async {
    late SmartListController controller;
    late Box settingsBox;
    await tester.runAsync(() async {
      final tempDir = await Directory.systemTemp.createTemp(
        'smart_list_settings',
      );
      Hive.init(tempDir.path);
      settingsBox = await Hive.openBox('settings_settings');
      // Saved choices from older versions must be cleared/migrated on load.
      await settingsBox.put('bazaar_theme', 'begun');
      await settingsBox.put('theme', 'system');
      controller = SmartListController(
        listsBox: await Hive.openBox('lists_settings'),
        itemsBox: await Hive.openBox('items_settings'),
        settingsBox: settingsBox,
      );
      controller.loadAll();
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    expect(settingsBox.get('bazaar_theme'), isNull);
    // v9: saved System appearance migrates to Light.
    expect(controller.themeMode.value, ThemeMode.light);
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    expect(settingsBox.get('theme'), 'light');
    Get.put(controller, permanent: true);
    addTearDown(() async {
      await Get.delete<SmartListController>(force: true);
    });

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('bn', 'BD'),
        home: const SettingsPage(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('ভাষা'), findsOneWidget);
    expect(find.text('চেহারা'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('System'), findsNothing);
    expect(find.text('বাজারের থিম'), findsNothing);
    expect(find.byKey(const ValueKey('bazaar-theme-alu')), findsNothing);
    expect(find.byType(GridView), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('preset list rows tap adds alu, stepper works, manual stays', (
    tester,
  ) async {
    late Directory tempDir;
    late SmartListController controller;
    late String listId;
    await tester.runAsync(() async {
      tempDir = await Directory.systemTemp.createTemp('smart_list_preset');
      Hive.init(tempDir.path);
      controller = SmartListController(
        listsBox: await Hive.openBox('lists_preset'),
        itemsBox: await Hive.openBox('items_preset'),
        settingsBox: await Hive.openBox('settings_preset'),
      );
      controller.loadAll();
      listId = (await controller.createList('Bazar')).id;
    });
    Get.put(controller, permanent: true);
    addTearDown(() async {
      await Get.delete<SmartListController>(force: true);
    });

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('bn', 'BD'),
        home: PresetItemsPage(listId: listId),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    // Vertical list rows, not a grid; Bangla + English names shown.
    expect(find.byType(GridView), findsNothing);
    expect(find.byType(ListTile), findsWidgets);
    expect(find.byKey(const ValueKey('preset-row-alu')), findsOneWidget);
    expect(find.text('আলু'), findsOneWidget);
    expect(find.textContaining('Potato'), findsOneWidget);
    expect(find.text('নিজে লিখে যোগ করুন'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('preset-row-alu')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    expect(controller.itemsForList(listId).single.name, 'আলু');
    expect(controller.itemsForList(listId).single.quantity, 1);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);

    // Stepper + then - on the row, still one item (no duplicate).
    await tester.tap(find.byKey(const ValueKey('preset-increase-alu')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    expect(controller.itemsForList(listId).length, 1);
    expect(controller.itemsForList(listId).single.quantity, 1.5);
    await tester.tap(find.byKey(const ValueKey('preset-decrease-alu')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    expect(controller.itemsForList(listId).single.quantity, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home preset card visible, tap creates list and opens list', (
    tester,
  ) async {
    late SmartListController controller;
    await tester.runAsync(() async {
      final tempDir = await Directory.systemTemp.createTemp(
        'smart_list_home_preset',
      );
      Hive.init(tempDir.path);
      controller = SmartListController(
        listsBox: await Hive.openBox('lists_home_preset'),
        itemsBox: await Hive.openBox('items_home_preset'),
        settingsBox: await Hive.openBox('settings_home_preset'),
      );
      controller.loadAll();
    });
    Get.put(controller, permanent: true);
    addTearDown(() async {
      await Get.delete<SmartListController>(force: true);
    });
    await tester.pumpWidget(const SmartListApp());
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const ValueKey('home-preset-card')), findsOneWidget);
    expect(find.text('বাজারের পণ্য'), findsOneWidget);
    expect(controller.activeLists, isEmpty);
    await tester.tap(find.byKey(const ValueKey('home-preset-card')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(controller.activeLists.single.name, 'সাপ্তাহিক বাজার');
    expect(find.byType(GridView), findsNothing);
    expect(find.byKey(const ValueKey('preset-row-alu')), findsOneWidget);
    expect(find.text('নিজে লিখে যোগ করুন'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('Bangla and English translation keys match', () {
    final keys = AppTranslations().keys;
    expect(keys['bn_BD']!.keys.toSet(), keys['en_US']!.keys.toSet());
    for (var m = 1; m <= 12; m++) {
      expect(keys['bn_BD']!['month_$m'], isNotNull);
    }
  });

  testWidgets('history shows month total, day expands to items', (
    tester,
  ) async {
    late SmartListController controller;
    await tester.runAsync(() async {
      final tempDir = await Directory.systemTemp.createTemp(
        'smart_list_history',
      );
      Hive.init(tempDir.path);
      controller = SmartListController(
        listsBox: await Hive.openBox('lists_history'),
        itemsBox: await Hive.openBox('items_history'),
        settingsBox: await Hive.openBox('settings_history'),
      );
      controller.loadAll();
      final list = await controller.createList('Bazar');
      final rice = await controller.addItem(
        listId: list.id,
        name: 'Rice',
        quantity: 2,
        pricePerUnit: 70,
      );
      await controller.addItem(
        listId: list.id,
        name: 'Oil',
        quantity: 1,
        pricePerUnit: 180,
      );
      await controller.togglePurchased(rice.id, true);
    });
    Get.put(controller, permanent: true);
    addTearDown(() async {
      await Get.delete<SmartListController>(force: true);
    });
    await tester.pumpWidget(const SmartListApp());
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('ইতিহাস'));
    await tester.pump(const Duration(milliseconds: 600));
    // Only purchased Rice 2*70 counts; unpurchased Oil excluded.
    expect(find.text('এই মাসে মোট কেনা'), findsOneWidget);
    // Totals are automatic: no amount input field in history.
    expect(find.byType(TextField), findsNothing);
    expect(
      (tester.widget<Text>(
        find.byKey(const ValueKey('history-month-total')),
      )).data,
      '৳140',
    );
    final now = DateTime.now();
    expect(find.textContaining(dateText(now)), findsOneWidget);
    // Previous month is empty, then jump back to this month.
    await tester.tap(find.byKey(const ValueKey('history-prev-month')));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('এই মাসে কোনো কেনাকাটা নেই'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('history-this-month')));
    await tester.pump(const Duration(milliseconds: 600));
    // Expand today: list and item with amounts appear.
    await tester.tap(find.textContaining(dateText(now)));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Bazar'), findsOneWidget);
    expect(find.text('Rice'), findsOneWidget);
    expect(find.text('Oil'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
