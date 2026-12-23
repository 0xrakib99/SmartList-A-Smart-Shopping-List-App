import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/formatters.dart';
import '../models/preset_item.dart';

/// One preset bazaar item as a plain list row. Tap adds it to the list;
/// when already added, a check and quantity stepper are shown.
class PresetItemRow extends StatelessWidget {
  const PresetItemRow({
    super.key,
    required this.preset,
    required this.addedQuantity,
    required this.onTapAdd,
    required this.onIncrease,
    required this.onDecrease,
  });

  final PresetItem preset;

  /// Quantity already in the list, or null when not added yet.
  final double? addedQuantity;
  final VoidCallback onTapAdd;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;

  bool get _added => addedQuantity != null;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isBn = Get.locale?.languageCode != 'en';
    final name = preset.nameFor(isBn ? 'bn' : 'en');
    final otherName = preset.nameFor(isBn ? 'en' : 'bn');
    final defaultQty =
        '${formatQuantity(preset.defaultQuantity)} ${'unit_${preset.unit}'.tr}';
    return ListTile(
      key: ValueKey('preset-row-${preset.id}'),
      leading: Icon(
        _added ? Icons.check_circle : preset.icon,
        color: _added ? scheme.primary : scheme.onSurfaceVariant,
      ),
      title: Text(name),
      subtitle: Text(_added ? otherName : '$otherName • $defaultQty'),
      trailing: _added
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  key: ValueKey('preset-decrease-${preset.id}'),
                  onPressed: onDecrease,
                  icon: const Icon(Icons.remove),
                  tooltip: 'decrease'.tr,
                  visualDensity: VisualDensity.compact,
                ),
                Text(
                  '${formatQuantity(addedQuantity!)} '
                  '${'unit_${preset.unit}'.tr}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                IconButton(
                  key: ValueKey('preset-increase-${preset.id}'),
                  onPressed: onIncrease,
                  icon: const Icon(Icons.add),
                  tooltip: 'increase'.tr,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            )
          : IconButton(
              key: ValueKey('preset-add-${preset.id}'),
              onPressed: onTapAdd,
              icon: const Icon(Icons.add_circle_outline),
              tooltip: 'add_item'.tr,
            ),
      onTap: onTapAdd,
    );
  }
}
