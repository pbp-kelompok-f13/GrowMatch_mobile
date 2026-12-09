import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';
import '../models/garden_models.dart';

/// Filter pill ruangan/zona untuk tab My Plants.
class GardenZoneFilterBar extends StatelessWidget {
  const GardenZoneFilterBar({
    required this.plants,
    required this.selectedZone,
    required this.onSelectZone,
    super.key,
  });

  final List<GardenPlant> plants;
  final GardenZone? selectedZone;
  final ValueChanged<GardenZone?> onSelectZone;

  @override
  Widget build(BuildContext context) {
    final counts = <GardenZone, int>{};
    for (final plant in plants) {
      counts[plant.zoneEnum] = (counts[plant.zoneEnum] ?? 0) + 1;
    }

    final activeZones = GardenZone.values
        .where((z) => (counts[z] ?? 0) > 0)
        .toList();

    if (activeZones.length <= 1 && selectedZone == null) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _ZoneChip(
            label: 'All Zones (${plants.length})',
            selected: selectedZone == null,
            onTap: () => onSelectZone(null),
          ),
          ...activeZones.map(
            (zone) => Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _ZoneChip(
                label: '${zone.label} (${counts[zone]})',
                selected: selectedZone == zone,
                onTap: () => onSelectZone(selectedZone == zone ? null : zone),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Header grup zona dengan tombol 1-tap "Water All".
class GardenZoneGroupHeader extends StatelessWidget {
  const GardenZoneGroupHeader({
    required this.zone,
    required this.plantCount,
    required this.onWaterAll,
    this.isWatering = false,
    super.key,
  });

  final GardenZone zone;
  final int plantCount;
  final VoidCallback onWaterAll;
  final bool isWatering;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            '${zone.label} · $plantCount ${plantCount == 1 ? 'plant' : 'plants'}',
            style: const TextStyle(
              fontFamily: GrowMatchTheme.bodyFont,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: GrowMatchColors.primaryBase,
            ),
          ),
        ),
        TextButton.icon(
          onPressed: isWatering ? null : onWaterAll,
          style: TextButton.styleFrom(
            foregroundColor: GrowMatchColors.primaryBase,
            backgroundColor: GrowMatchColors.secondary20,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: isWatering
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.water_drop_rounded, size: 15),
          label: Text(
            'Water All in ${zone.label}',
            style: const TextStyle(
              fontFamily: GrowMatchTheme.bodyFont,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _ZoneChip extends StatelessWidget {
  const _ZoneChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? GrowMatchColors.primaryBase : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? GrowMatchColors.primaryBase
                : GrowMatchColors.primary20,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: GrowMatchTheme.bodyFont,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : GrowMatchColors.primaryBase,
          ),
        ),
      ),
    );
  }
}
