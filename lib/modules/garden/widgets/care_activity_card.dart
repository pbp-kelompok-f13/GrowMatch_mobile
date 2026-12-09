import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';
import '../models/garden_models.dart';

/// Mengembalikan ikon Material yang sesuai untuk 6 tipe aktivitas perawatan.
IconData careActivityIcon(CareActivityType type) {
  switch (type) {
    case CareActivityType.watering:
      return Icons.water_drop_outlined;
    case CareActivityType.fertilizing:
      return Icons.spa_outlined;
    case CareActivityType.pruning:
      return Icons.content_cut_rounded;
    case CareActivityType.repotting:
      return Icons.yard_outlined;
    case CareActivityType.pestControl:
      return Icons.bug_report_outlined;
    case CareActivityType.other:
      return Icons.eco_outlined;
  }
}

/// Kartu catatan aktivitas perawatan pada tab Care Log.
class CareActivityCard extends StatelessWidget {
  const CareActivityCard({
    required this.activity,
    required this.onEdit,
    required this.onDelete,
    this.fallbackPlantName,
    super.key,
  });

  final CareActivity activity;
  final String? fallbackPlantName;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final plantLabel = activity.gardenPlantName.trim().isNotEmpty
        ? activity.gardenPlantName.trim()
        : (fallbackPlantName ?? 'Garden Plant');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: GrowMatchColors.primary20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: GrowMatchColors.secondary10,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              careActivityIcon(activity.typeEnum),
              size: 22,
              color: GrowMatchColors.primaryBase,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.displayType.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: GrowMatchTheme.bodyFont,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: GrowMatchColors.primary50,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  plantLabel,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: GrowMatchTheme.bodyFont,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: GrowMatchColors.primaryBase,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _formatDateTime(activity.activityDate),
                  style: const TextStyle(
                    fontFamily: GrowMatchTheme.bodyFont,
                    fontSize: 11,
                    color: GrowMatchColors.primary40,
                  ),
                ),
                if (activity.notes.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    activity.notes.trim(),
                    style: const TextStyle(
                      fontFamily: GrowMatchTheme.bodyFont,
                      fontSize: 12,
                      height: 1.45,
                      color: GrowMatchColors.primaryBase,
                    ),
                  ),
                ],
                if (activity.hasPhoto) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.network(
                        activity.photoUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          color: GrowMatchColors.secondary10,
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.photo_outlined,
                            color: GrowMatchColors.primary40,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    InkWell(
                      onTap: onEdit,
                      borderRadius: BorderRadius.circular(6),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'Edit',
                          style: TextStyle(
                            fontFamily: GrowMatchTheme.bodyFont,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: GrowMatchColors.primaryBase,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    InkWell(
                      onTap: onDelete,
                      borderRadius: BorderRadius.circular(6),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'Delete',
                          style: TextStyle(
                            fontFamily: GrowMatchTheme.bodyFont,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: GrowMatchColors.accentBase,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDateTime(DateTime dt) {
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
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$d ${months[local.month - 1]} ${local.year}, $hh:$mm';
  }
}
