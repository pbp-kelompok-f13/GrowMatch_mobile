import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';
import '../models/garden_models.dart';
import 'care_activity_card.dart';

/// Kelompok aktivitas berdasarkan rentang tanggal (`Today`, `Yesterday`, `This Week`, `Earlier`).
class CareActivityGroup {
  const CareActivityGroup({required this.label, required this.items});

  final String label;
  final List<CareActivity> items;
}

/// Mengelompokkan daftar `CareActivity` berdasarkan hari relatif terhadap `now`.
List<CareActivityGroup> groupCareActivitiesByDate(
  List<CareActivity> activities, {
  DateTime? now,
}) {
  final reference = (now ?? DateTime.now()).toLocal();
  final today = DateTime(reference.year, reference.month, reference.day);

  final buckets = <String, List<CareActivity>>{
    'Today': [],
    'Yesterday': [],
    'This Week': [],
    'Earlier': [],
  };

  for (final item in activities) {
    final local = item.activityDate.toLocal();
    final itemDay = DateTime(local.year, local.month, local.day);
    final diff = today.difference(itemDay).inDays;

    if (diff <= 0) {
      buckets['Today']!.add(item);
    } else if (diff == 1) {
      buckets['Yesterday']!.add(item);
    } else if (diff <= 7) {
      buckets['This Week']!.add(item);
    } else {
      buckets['Earlier']!.add(item);
    }
  }

  return buckets.entries
      .where((entry) => entry.value.isNotEmpty)
      .map((entry) => CareActivityGroup(label: entry.key, items: entry.value))
      .toList();
}

/// Filter bar Care Log: dropdown tanaman + chip tipe aktivitas.
class CareLogFilterBar extends StatelessWidget {
  const CareLogFilterBar({
    required this.plants,
    required this.selectedPlantId,
    required this.selectedType,
    required this.onPlantChanged,
    required this.onTypeChanged,
    super.key,
  });

  final List<GardenPlant> plants;
  final int? selectedPlantId;
  final CareActivityType? selectedType;
  final ValueChanged<int?> onPlantChanged;
  final ValueChanged<CareActivityType?> onTypeChanged;

  @override
  Widget build(BuildContext context) {
    final validPlantIds = plants.map((p) => p.id).toSet();
    final effectivePlantId =
        selectedPlantId != null && validPlantIds.contains(selectedPlantId)
        ? selectedPlantId
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (plants.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: GrowMatchColors.primary20),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int?>(
                value: effectivePlantId,
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: GrowMatchColors.primaryBase,
                ),
                style: const TextStyle(
                  fontFamily: GrowMatchTheme.bodyFont,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: GrowMatchColors.primaryBase,
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Plant: All plants'),
                  ),
                  ...plants.map(
                    (p) => DropdownMenuItem<int?>(
                      value: p.id,
                      child: Text(
                        'Plant: ${p.displayName}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                onChanged: onPlantChanged,
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _TypeChip(
                label: 'All',
                selected: selectedType == null,
                onTap: () => onTypeChanged(null),
              ),
              ...CareActivityType.values.map(
                (type) => Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: _TypeChip(
                    label: type.label,
                    selected: selectedType == type,
                    onTap: () => onTypeChanged(type),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: GrowMatchColors.primaryBase,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        fontFamily: GrowMatchTheme.bodyFont,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: selected ? Colors.white : GrowMatchColors.primaryBase,
      ),
      onSelected: (_) => onTap(),
    );
  }
}

/// Daftar Care Log yang dikelompokkan berdasarkan tanggal (`Today`, `Yesterday`, `This Week`, `Earlier`).
class CareLogGroupedList extends StatelessWidget {
  const CareLogGroupedList({
    required this.activities,
    required this.plantNameById,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final List<CareActivity> activities;
  final Map<int, String> plantNameById;
  final ValueChanged<CareActivity> onEdit;
  final ValueChanged<CareActivity> onDelete;

  @override
  Widget build(BuildContext context) {
    final groups = groupCareActivitiesByDate(activities);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: groups.map((group) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  group.label.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: GrowMatchTheme.bodyFont,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.9,
                    color: GrowMatchColors.primary50,
                  ),
                ),
              ),
              ...group.items.map(
                (activity) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: CareActivityCard(
                    activity: activity,
                    fallbackPlantName: plantNameById[activity.gardenPlantId],
                    onEdit: () => onEdit(activity),
                    onDelete: () => onDelete(activity),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
