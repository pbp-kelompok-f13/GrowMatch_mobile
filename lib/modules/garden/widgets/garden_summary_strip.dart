import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';

/// Strip ringkasan kondisi kebun (total tanaman, perlu disiram, & log 7 hari terakhir).
class GardenSummaryStrip extends StatelessWidget {
  const GardenSummaryStrip({
    required this.plantCount,
    required this.needsWaterCount,
    required this.recentLogsCount,
    super.key,
  });

  final int plantCount;
  final int needsWaterCount;
  final int recentLogsCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryTile(
            icon: Icons.yard_outlined,
            label: 'PLANTS',
            value: '$plantCount',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryTile(
            icon: Icons.water_drop_outlined,
            label: 'NEED WATER',
            value: '$needsWaterCount',
            highlight: needsWaterCount > 0,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryTile(
            icon: Icons.event_note_outlined,
            label: 'LOGS (7D)',
            value: '$recentLogsCount',
          ),
        ),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.icon,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final bgColor = highlight ? GrowMatchColors.accent10 : Colors.white;
    final borderColor = highlight
        ? GrowMatchColors.accent20
        : GrowMatchColors.primary20;
    final accentColor = highlight
        ? GrowMatchColors.accentBase
        : GrowMatchColors.primaryBase;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: accentColor),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: GrowMatchTheme.bodyFont,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: GrowMatchColors.primary50,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontFamily: GrowMatchTheme.headingFont,
              fontSize: 22,
              height: 1.0,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }
}
