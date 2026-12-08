import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';
import '../models/garden_care_status.dart';
import '../models/garden_models.dart';

/// Kartu tanaman pribadi di tab My Plants (mendukung nickname, catatan, & 3 aksi).
class GardenPlantCard extends StatelessWidget {
  const GardenPlantCard({
    required this.gardenPlant,
    required this.onEdit,
    required this.onLogCare,
    required this.onRemove,
    this.careStatus,
    this.onTap,
    this.onQuickWater,
    this.isWatering = false,
    super.key,
  });

  final GardenPlant gardenPlant;
  final GardenPlantCareStatus? careStatus;
  final VoidCallback? onTap;
  final VoidCallback onEdit;
  final VoidCallback onLogCare;
  final VoidCallback onRemove;
  final VoidCallback? onQuickWater;
  final bool isWatering;

  @override
  Widget build(BuildContext context) {
    final subtitleParts = <String>[
      if (gardenPlant.hasNickname && gardenPlant.plantName.isNotEmpty)
        gardenPlant.plantName,
      if (gardenPlant.scientificName.isNotEmpty) gardenPlant.scientificName,
    ];

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: GrowMatchColors.primary20),
          ),
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PlantThumbnail(imageUrl: gardenPlant.imageUrl),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'MY PLANT',
                      style: TextStyle(
                        fontFamily: GrowMatchTheme.bodyFont,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.9,
                        color: GrowMatchColors.accentBase,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      gardenPlant.displayName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: GrowMatchTheme.bodyFont,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        color: GrowMatchColors.primaryBase,
                      ),
                    ),
                    if (subtitleParts.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitleParts.join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: GrowMatchTheme.headingFont,
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: GrowMatchColors.primary50,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      gardenPlant.notes.trim().isNotEmpty
                          ? gardenPlant.notes.trim()
                          : 'No personal notes yet.',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: GrowMatchTheme.bodyFont,
                        fontSize: 12,
                        height: 1.4,
                        color: gardenPlant.notes.trim().isNotEmpty
                            ? GrowMatchColors.primaryBase
                            : GrowMatchColors.primary40,
                      ),
                    ),
                    if (gardenPlant.dateAdded != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Added ${_formatDate(gardenPlant.dateAdded!)}',
                        style: const TextStyle(
                          fontFamily: GrowMatchTheme.bodyFont,
                          fontSize: 11,
                          color: GrowMatchColors.primary40,
                        ),
                      ),
                    ],
                    if (careStatus != null) ...[
                      const SizedBox(height: 8),
                      _CareStatusPill(status: careStatus!),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              if (onQuickWater != null) ...[
                _ActionPill(
                  label: 'Water',
                  icon: Icons.water_drop_rounded,
                  loading: isWatering,
                  background: GrowMatchColors.secondary20,
                  foreground: GrowMatchColors.primaryBase,
                  onTap: isWatering ? null : onQuickWater,
                ),
                const SizedBox(width: 8),
              ],
              _ActionPill(
                label: 'Edit',
                background: GrowMatchColors.secondary10,
                foreground: GrowMatchColors.primaryBase,
                onTap: onEdit,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionPill(
                  label: 'Log Care',
                  background: GrowMatchColors.primaryBase,
                  foreground: Colors.white,
                  onTap: onLogCare,
                ),
              ),
              const SizedBox(width: 8),
              _ActionPill(
                label: 'Remove',
                background: GrowMatchColors.accent10,
                foreground: GrowMatchColors.accentBase,
                onTap: onRemove,
              ),
            ],
          ),
        ],
      ),
    ),
    ),
    );
  }

  static String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final d = local.day.toString().padLeft(2, '0');
    return '$d ${months[local.month - 1]} ${local.year}';
  }
}

class _CareStatusPill extends StatelessWidget {
  const _CareStatusPill({required this.status});

  final GardenPlantCareStatus status;

  @override
  Widget build(BuildContext context) {
    final bgColor = status.needsWatering
        ? GrowMatchColors.accent10
        : GrowMatchColors.secondary10;
    final fgColor = status.needsWatering
        ? GrowMatchColors.accent80
        : GrowMatchColors.primaryBase;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            status.needsWatering
                ? Icons.water_drop_outlined
                : Icons.check_circle_outline_rounded,
            size: 13,
            color: fgColor,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              status.statusLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: GrowMatchTheme.bodyFont,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: fgColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlantThumbnail extends StatelessWidget {
  const _PlantThumbnail({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: 84,
        height: 84,
        child: imageUrl.isNotEmpty
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const _ThumbnailPlaceholder(),
              )
            : const _ThumbnailPlaceholder(),
      ),
    );
  }
}

class _ThumbnailPlaceholder extends StatelessWidget {
  const _ThumbnailPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: GrowMatchColors.secondary10,
      child: const Center(
        child: Icon(
          Icons.local_florist_outlined,
          size: 30,
          color: GrowMatchColors.primary40,
        ),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
    this.icon,
    this.loading = false,
  });

  final String label;
  final IconData? icon;
  final bool loading;
  final Color background;
  final Color foreground;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (loading) ...[
                SizedBox(
                  width: 13,
                  height: 13,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: foreground,
                  ),
                ),
                const SizedBox(width: 5),
              ] else if (icon != null) ...[
                Icon(icon, size: 14, color: foreground),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: GrowMatchTheme.bodyFont,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
