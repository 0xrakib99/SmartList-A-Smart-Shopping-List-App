import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'controller.dart';
import 'models.dart';
import 'translations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final controller = SmartListController();
  await controller.init();
  Get.put(controller, permanent: true);
  runApp(const SmartListApp());
}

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

String dateText(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

/// Converts Bangla digits (০-৯) to Latin digits so number fields accept
/// input from a Bangla keyboard.
String normalizeDigits(String input) {
  const banglaDigits = '০১২৩৪৫৬৭৮৯';
  final buffer = StringBuffer();
  for (final char in input.split('')) {
    final index = banglaDigits.indexOf(char);
    buffer.write(index >= 0 ? '$index' : char);
  }
  return buffer.toString();
}

class SmartListApp extends StatelessWidget {
  const SmartListApp({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SmartListController>();
    const seed = Color(0xFF00897B);
    return Obx(() {
      final mode = controller.themeMode.value;
      final locale = controller.localeCode.value;
      return GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'SmartList',
        translations: AppTranslations(),
        locale: locale == 'bn'
            ? const Locale('bn', 'BD')
            : const Locale('en', 'US'),
        fallbackLocale: const Locale('en', 'US'),
        themeMode: mode,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: seed,
            brightness: Brightness.light,
          ),
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: seed,
            brightness: Brightness.dark,
          ),
        ),
        home: const HomeShell(),
      );
    });
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SmartListController>();
    // Obx + locale keys: .tr reads the locale statically, so without this
    // the nav labels and page texts would stay in the old language after
    // switching language in Settings (const pages are not rebuilt).
    return Obx(() {
      final locale = controller.localeCode.value;
      final pages = [
        ListsPage(key: ValueKey('lists-$locale'), history: false),
        ListsPage(key: ValueKey('history-$locale'), history: true),
        SettingsPage(key: ValueKey('settings-$locale')),
      ];
      return Scaffold(
        body: IndexedStack(index: _index, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (value) => setState(() => _index = value),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.shopping_cart_rounded),
              label: 'lists'.tr,
            ),
            NavigationDestination(
              icon: const Icon(Icons.history_rounded),
              label: 'history'.tr,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_rounded),
              label: 'settings'.tr,
            ),
          ],
        ),
      );
    });
  }
}

class ListsPage extends StatefulWidget {
  const ListsPage({super.key, required this.history});

  final bool history;

  @override
  State<ListsPage> createState() => _ListsPageState();
}

class _ListsPageState extends State<ListsPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SmartListController>();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.history ? 'history'.tr : 'app_name'.tr),
      ),
      floatingActionButton: widget.history
          ? null
          : FloatingActionButton.extended(
              onPressed: () => showListDialog(context),
              icon: const Icon(Icons.add_rounded),
              label: Text('new_list'.tr),
            ),
      body: Obx(() {
        // Read observables synchronously for GetX tracking.
        final allLists = controller.lists.toList();
        final allItems = controller.items.toList();
        final lists = controller.searchLists(_query, history: widget.history);
        final activeTotals = controller.activeTotals;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            if (!widget.history) ...[
              _DashboardCard(
                activeCount: allLists.where((l) => !l.isCompleted).length,
                itemCount: activeTotals.itemCount,
                total: activeTotals.total,
              ),
              const SizedBox(height: 16),
              Text(
                'my_lists'.tr,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'search_lists_hint'.tr,
                prefixIcon: const Icon(Icons.search_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                filled: true,
              ),
            ),
            const SizedBox(height: 16),
            if (lists.isEmpty)
              _EmptyState(
                icon: widget.history
                    ? Icons.history_rounded
                    : Icons.shopping_cart_outlined,
                title: _query.isNotEmpty
                    ? 'no_results'.tr
                    : widget.history
                        ? 'no_history'.tr
                        : 'no_lists'.tr,
                subtitle: _query.isNotEmpty
                    ? ''
                    : widget.history
                        ? 'no_history_sub'.tr
                        : 'no_lists_sub'.tr,
              )
            else
              ...lists.map((list) {
                final totals = calculateTotals(
                  allItems.where((i) => i.listId == list.id),
                );
                return _ListCard(list: list, totals: totals);
              }),
          ],
        );
      }),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  const _DashboardCard({
    required this.activeCount,
    required this.itemCount,
    required this.total,
  });

  final int activeCount;
  final int itemCount;
  final double total;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.shopping_bag_rounded, size: 34),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'app_name'.tr,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text('tagline'.tr),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _Stat(label: 'active_lists'.tr, value: '$activeCount'),
                ),
                Expanded(
                  child: _Stat(label: 'total_items'.tr, value: '$itemCount'),
                ),
                Expanded(
                  child: _Stat(
                    label: 'estimated_total'.tr,
                    value: formatBdt(total),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.list, required this.totals});

  final ShoppingListModel list;
  final ListTotals totals;

  @override
  Widget build(BuildContext context) {
    final color = listColors[list.colorIndex % listColors.length];
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Get.to(() => ListDetailPage(listId: list.id)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: color.withValues(alpha: 0.15),
                    child: Icon(Icons.shopping_cart_rounded, color: color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          list.name,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          list.isCompleted
                              ? '${'completed'.tr}: ${dateText(list.completedAt!)}'
                              : dateText(list.createdAt),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatBdt(totals.total),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                  ),
                  _ListMenu(list: list),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: totals.progress,
                minHeight: 8,
                borderRadius: BorderRadius.circular(8),
                color: color,
              ),
              const SizedBox(height: 8),
              Text(
                '${totals.purchasedCount}/${totals.itemCount} ${'items'.tr} • '
                '${'purchased'.tr} ${formatBdt(totals.purchased)} • '
                '${'remaining'.tr} ${formatBdt(totals.remaining)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListMenu extends StatelessWidget {
  const _ListMenu({required this.list});

  final ShoppingListModel list;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SmartListController>();
    return PopupMenuButton<String>(
      onSelected: (value) async {
        switch (value) {
          case 'rename':
            await showListDialog(context, existing: list);
          case 'duplicate':
            await controller.duplicateList(list.id, 'copy_suffix'.tr);
          case 'complete':
            if (await confirmDialog(
              context,
              title: 'complete_title'.tr,
              subtitle: 'complete_sub'.tr,
              action: 'complete_list'.tr,
            )) {
              await controller.completeList(list.id);
            }
          case 'reopen':
            await controller.reopenList(list.id);
          case 'delete':
            if (await confirmDialog(
              context,
              title: 'delete_list_title'.tr,
              subtitle: 'delete_confirm'.tr,
              action: 'delete'.tr,
              destructive: true,
            )) {
              await controller.deleteList(list.id);
            }
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'rename', child: Text('rename'.tr)),
        PopupMenuItem(value: 'duplicate', child: Text('duplicate'.tr)),
        if (!list.isCompleted)
          PopupMenuItem(value: 'complete', child: Text('complete_list'.tr))
        else
          PopupMenuItem(value: 'reopen', child: Text('reopen'.tr)),
        PopupMenuItem(value: 'delete', child: Text('delete'.tr)),
      ],
    );
  }
}

class ListDetailPage extends StatefulWidget {
  const ListDetailPage({super.key, required this.listId});

  final String listId;

  @override
  State<ListDetailPage> createState() => _ListDetailPageState();
}

class _ListDetailPageState extends State<ListDetailPage> {
  String _query = '';
  String _category = 'all';

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SmartListController>();
    return Obx(() {
      final allLists = controller.lists.toList();
      final allItems = controller.items.toList();
      final list = allLists.where((l) => l.id == widget.listId).firstOrNull;
      if (list == null) {
        return Scaffold(
          appBar: AppBar(title: Text('app_name'.tr)),
          body: Center(child: Text('no_results'.tr)),
        );
      }
      final listItems = allItems.where((i) => i.listId == list.id).toList();
      final totals = calculateTotals(listItems);
      final visible = searchItems(listItems, _query, category: _category)
        ..sort((a, b) {
          if (a.purchased != b.purchased) return a.purchased ? 1 : -1;
          return a.createdAt.compareTo(b.createdAt);
        });
      return Scaffold(
        appBar: AppBar(
          title: Text(list.name),
          actions: [_ListMenu(list: list)],
        ),
        floatingActionButton: list.isCompleted
            ? null
            : FloatingActionButton.extended(
                onPressed: () => showItemDialog(context, listId: list.id),
                icon: const Icon(Icons.add_rounded),
                label: Text('add_item'.tr),
              ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: _Stat(
                        label: 'estimated_total'.tr,
                        value: formatBdt(totals.total),
                      ),
                    ),
                    Expanded(
                      child: _Stat(
                        label: 'purchased_amount'.tr,
                        value: formatBdt(totals.purchased),
                      ),
                    ),
                    Expanded(
                      child: _Stat(
                        label: 'remaining_amount'.tr,
                        value: formatBdt(totals.remaining),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: totals.progress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 8),
            Text(
              '${totals.purchasedCount}/${totals.itemCount} ${'items'.tr} ${'purchased'.tr}',
            ),
            const SizedBox(height: 16),
            TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'search_hint'.tr,
                prefixIcon: const Icon(Icons.search_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                filled: true,
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text('all'.tr),
                    selected: _category == 'all',
                    onSelected: (_) => setState(() => _category = 'all'),
                  ),
                  const SizedBox(width: 8),
                  ...categoryKeys.map(
                    (key) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        avatar: Icon(categoryIcon(key), size: 18),
                        label: Text('cat_$key'.tr),
                        selected: _category == key,
                        onSelected: (_) => setState(() => _category = key),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (visible.isEmpty)
              _EmptyState(
                icon: Icons.shopping_basket_outlined,
                title: listItems.isEmpty ? 'no_items'.tr : 'no_results'.tr,
                subtitle: listItems.isEmpty && !list.isCompleted
                    ? 'no_items_sub'.tr
                    : '',
              )
            else
              ...visible.map(
                (item) => _ItemCard(item: item, readOnly: list.isCompleted),
              ),
          ],
        ),
      );
    });
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.item, required this.readOnly});

  final ShoppingItemModel item;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SmartListController>();
    final color = categoryColor(item.category);
    final card = Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Checkbox(
          value: item.purchased,
          onChanged: readOnly
              ? null
              : (value) => controller.togglePurchased(item.id, value ?? false),
        ),
        title: Text(
          item.name,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: item.purchased ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                Chip(
                  avatar: Icon(categoryIcon(item.category), size: 16, color: color),
                  label: Text('cat_${item.category}'.tr),
                  visualDensity: VisualDensity.compact,
                ),
                Chip(
                  label: Text(
                    '${formatQuantity(item.quantity)} ${'unit_${item.unit}'.tr}',
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${formatBdt(item.pricePerUnit)} ${'per'.tr} ${'unit_${item.unit}'.tr}'
              '${item.note.isEmpty ? '' : ' • ${item.note}'}',
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              formatBdt(item.totalPrice),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            if (!readOnly)
              PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'edit') {
                    await showItemDialog(
                      context,
                      listId: item.listId,
                      existing: item,
                    );
                  } else if (value == 'delete') {
                    if (await confirmDialog(
                      context,
                      title: 'delete_item_title'.tr,
                      subtitle: 'delete_confirm'.tr,
                      action: 'delete'.tr,
                      destructive: true,
                    )) {
                      await controller.deleteItem(item.id);
                    }
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'edit', child: Text('edit'.tr)),
                  PopupMenuItem(value: 'delete', child: Text('delete'.tr)),
                ],
              ),
          ],
        ),
        onTap: readOnly
            ? null
            : () => showItemDialog(context, listId: item.listId, existing: item),
      ),
    );
    if (readOnly) return card;
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_rounded),
      ),
      confirmDismiss: (_) => confirmDialog(
        context,
        title: 'delete_item_title'.tr,
        subtitle: 'delete_confirm'.tr,
        action: 'delete'.tr,
        destructive: true,
      ),
      onDismissed: (_) => controller.deleteItem(item.id),
      child: card,
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SmartListController>();
    return Scaffold(
      appBar: AppBar(title: Text('settings'.tr)),
      body: Obx(() {
        final locale = controller.localeCode.value;
        final mode = controller.themeMode.value;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'language'.tr,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<String>(
                      segments: [
                        ButtonSegment(value: 'bn', label: Text('bangla'.tr)),
                        ButtonSegment(value: 'en', label: Text('english'.tr)),
                      ],
                      selected: {locale},
                      onSelectionChanged: (value) =>
                          controller.setLocale(value.first),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'theme'.tr,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<ThemeMode>(
                      segments: [
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: const Icon(Icons.light_mode_rounded),
                          label: Text('light'.tr),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: const Icon(Icons.dark_mode_rounded),
                          label: Text('dark'.tr),
                        ),
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: const Icon(Icons.brightness_auto_rounded),
                          label: Text('system'.tr),
                        ),
                      ],
                      selected: {mode},
                      onSelectionChanged: (value) =>
                          controller.setThemeMode(value.first),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.shopping_bag_rounded),
                title: Text('about'.tr),
                subtitle: Text('about_text'.tr),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(icon, size: 72, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 16),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(subtitle, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String subtitle,
  required String action,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(subtitle),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text('cancel'.tr),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: Theme.of(dialogContext).colorScheme.error,
                )
              : null,
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return result ?? false;
}

Future<void> showListDialog(
  BuildContext context, {
  ShoppingListModel? existing,
}) async {
  final controller = Get.find<SmartListController>();
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController(text: existing?.name ?? '');
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(existing == null ? 'new_list'.tr : 'rename'.tr),
      content: Form(
        key: formKey,
        child: TextFormField(
          controller: nameController,
          autofocus: true,
          decoration: InputDecoration(
            labelText: 'list_name'.tr,
            hintText: 'list_name_hint'.tr,
            border: const OutlineInputBorder(),
          ),
          validator: (value) =>
              (value == null || value.trim().isEmpty) ? 'required_name'.tr : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text('cancel'.tr),
        ),
        FilledButton(
          onPressed: () async {
            if (!formKey.currentState!.validate()) return;
            if (existing == null) {
              await controller.createList(nameController.text);
            } else {
              await controller.renameList(existing.id, nameController.text);
            }
            if (!dialogContext.mounted) return;
            Navigator.pop(dialogContext);
          },
          child: Text(existing == null ? 'create'.tr : 'save'.tr),
        ),
      ],
    ),
  );
  nameController.dispose();
}

Future<void> showItemDialog(
  BuildContext context, {
  required String listId,
  ShoppingItemModel? existing,
}) async {
  final controller = Get.find<SmartListController>();
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController(text: existing?.name ?? '');
  final quantityController = TextEditingController(
    text: formatQuantity(existing?.quantity ?? 1),
  );
  final priceController = TextEditingController(
    text: existing == null || existing.pricePerUnit == 0
        ? ''
        : formatQuantity(existing.pricePerUnit),
  );
  final noteController = TextEditingController(text: existing?.note ?? '');
  var unit = existing?.unit ?? 'pcs';
  var category = existing?.category ?? 'grocery';

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              4,
              20,
              MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      existing == null ? 'add_item'.tr : 'edit_item'.tr,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: nameController,
                      autofocus: existing == null,
                      decoration: InputDecoration(
                        labelText: 'item_name'.tr,
                        hintText: 'item_name_hint'.tr,
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) => (value == null || value.trim().isEmpty)
                          ? 'required_name'.tr
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: quantityController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: 'quantity'.tr,
                              border: const OutlineInputBorder(),
                            ),
                            validator: (value) {
                              final number =
                                  double.tryParse(normalizeDigits(value ?? ''));
                              if (number == null) return 'invalid_number'.tr;
                              if (number <= 0) return 'quantity_positive'.tr;
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: unit,
                            decoration: InputDecoration(
                              labelText: 'unit'.tr,
                              border: const OutlineInputBorder(),
                            ),
                            items: unitKeys
                                .map(
                                  (key) => DropdownMenuItem(
                                    value: key,
                                    child: Text('unit_$key'.tr),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setSheetState(() => unit = value ?? 'pcs'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'price_per_unit'.tr,
                        prefixText: '৳ ',
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return null;
                        final number = double.tryParse(normalizeDigits(value));
                        if (number == null) return 'invalid_number'.tr;
                        if (number < 0) return 'price_non_negative'.tr;
                        return null;
                      },
                    ),
                    ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: Text('more_details'.tr),
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: category,
                          decoration: InputDecoration(
                            labelText: 'category'.tr,
                            border: const OutlineInputBorder(),
                          ),
                          items: categoryKeys
                              .map(
                                (key) => DropdownMenuItem(
                                  value: key,
                                  child: Row(
                                    children: [
                                      Icon(categoryIcon(key), size: 20),
                                      const SizedBox(width: 8),
                                      Text('cat_$key'.tr),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) =>
                              setSheetState(() => category = value ?? 'other'),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: noteController,
                          decoration: InputDecoration(
                            labelText: 'note_optional'.tr,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          final quantity = double.parse(
                            normalizeDigits(quantityController.text.trim()),
                          );
                          final price = priceController.text.trim().isEmpty
                              ? 0.0
                              : double.parse(
                                  normalizeDigits(priceController.text.trim()),
                                );
                          if (existing == null) {
                            await controller.addItem(
                              listId: listId,
                              name: nameController.text,
                              quantity: quantity,
                              unit: unit,
                              pricePerUnit: price,
                              category: category,
                              note: noteController.text,
                            );
                          } else {
                            final updated = existing.copy()
                              ..name = nameController.text.trim()
                              ..quantity = quantity
                              ..unit = unit
                              ..pricePerUnit = price
                              ..category = category
                              ..note = noteController.text.trim();
                            await controller.updateItem(updated);
                          }
                          if (!sheetContext.mounted) return;
                          Navigator.pop(sheetContext);
                        },
                        icon: const Icon(Icons.save_rounded),
                        label: Text('save'.tr),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
  nameController.dispose();
  quantityController.dispose();
  priceController.dispose();
  noteController.dispose();
}
