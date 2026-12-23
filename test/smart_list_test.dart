import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:smart_list/app/smart_list_app.dart';
import 'package:smart_list/controllers/smart_list_controller.dart';
import 'package:smart_list/core/formatters.dart';
import 'package:smart_list/models/item_filter.dart';
import 'package:smart_list/models/list_totals.dart';
import 'package:smart_list/models/shopping_item_model.dart';

ShoppingItemModel item({
  String id = '1',
  String name = 'Rice',
  double quantity = 2,
  double price = 70,
  bool purchased = false,
  String category = 'grocery',
}) {
  return ShoppingItemModel(
    id: id,
    listId: 'list1',
    name: name,
    quantity: quantity,
    unit: 'kg',
    pricePerUnit: price,
    category: category,
    purchased: purchased,
    createdAt: DateTime(2026, 12, 23),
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

    test('complete moves to history, reopen returns, duplicate resets', () async {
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
    });

    test('search lists by item name and delete list removes items', () async {
      final list = await controller.createList('Weekly');
      await controller.addItem(listId: list.id, name: 'Potato');
      expect(controller.searchLists('pota', history: false).single.id, list.id);
      expect(controller.searchLists('xyz', history: false), isEmpty);

      await controller.deleteList(list.id);
      expect(controller.lists, isEmpty);
      expect(controller.items, isEmpty);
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
    await tester.pumpAndSettle();
    expect(find.text('SmartList'), findsWidgets);
    expect(find.text('নতুন তালিকা'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('ইতিহাস'));
    await tester.pumpAndSettle();
    expect(find.text('এখনো কোনো সম্পন্ন কেনাকাটা নেই'), findsOneWidget);

    await tester.tap(find.text('সেটিংস'));
    await tester.pumpAndSettle();
    expect(find.text('ভাষা'), findsOneWidget);
    expect(find.text('থিম'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
