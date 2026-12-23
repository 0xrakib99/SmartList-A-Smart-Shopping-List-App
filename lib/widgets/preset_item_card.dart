import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/formatters.dart';
import '../models/preset_item.dart';

/// One colorful preset bazaar item card. Tap adds it to the list;
/// when already added, a check badge and quantity stepper are shown.
class PresetItemCard extends StatelessWidget {
  const PresetItemCard({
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
    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: preset.color.withValues(alpha: 0.10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: _added
              ? preset.color
              : preset.color.withValues(alpha: 0.25),
          width: _added ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTapAdd,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          preset.color,
                          preset.color.withValues(alpha: 0.65),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(preset.icon, color: Colors.white, size: 28),
                  ),
                  if (_added)
                    Positioned(
                      right: -6,
                      top: -6,
                      child: Container(
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: scheme.surface, width: 2),
                        ),
                        padding: const EdgeInsets.all(2),
                        child: Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: scheme.onPrimary,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                otherName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
              const Spacer(),
              if (!_added)
                FilledButton.tonalIcon(
                  onPressed: onTapAdd,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(
                    '${formatQuantity(preset.defaultQuantity)} '
                    '${'unit_${preset.unit}'.tr}',
                  ),
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton.filledTonal(
                      onPressed: onDecrease,
                      icon: const Icon(Icons.remove_rounded, size: 18),
                      visualDensity: VisualDensity.compact,
                      tooltip: 'decrease'.tr,
                    ),
                    Expanded(
                      child: Text(
                        '${formatQuantity(addedQuantity!)} '
                        '${'unit_${preset.unit}'.tr}',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton.filledTonal(
                      onPressed: onIncrease,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      visualDensity: VisualDensity.compact,
                      tooltip: 'increase'.tr,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
