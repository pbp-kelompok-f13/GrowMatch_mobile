import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';
import '../models/recommendation_models.dart';

/// Kartu riwayat rekomendasi pada layar Match History.
class RecommendationHistoryCard extends StatelessWidget {
  const RecommendationHistoryCard({
    required this.recommendation,
    required this.onViewResult,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final RecommendationRequest recommendation;
  final VoidCallback onViewResult;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: GrowMatchColors.primary20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (recommendation.createdAt != null)
            Text(
              _formatDate(recommendation.createdAt!),
              style: const TextStyle(
                fontFamily: GrowMatchTheme.bodyFont,
                fontSize: 11,
                color: GrowMatchColors.primary40,
              ),
            ),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: onViewResult,
            child: Text(
              recommendation.displayCity,
              style: const TextStyle(
                fontFamily: GrowMatchTheme.headingFont,
                fontSize: 24,
                height: 1.15,
                color: GrowMatchColors.primaryBase,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _TagPill(recommendation.displaySpace),
              _TagPill(recommendation.wateringTitle),
              _TagPill(recommendation.displayExperience),
            ],
          ),
          const SizedBox(height: 12),
          if (recommendation.hasWeather)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: GrowMatchColors.paper,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _MiniWeatherMetric(
                    label: 'TEMP',
                    value: '${recommendation.temperature!.round()}°C',
                  ),
                  const SizedBox(width: 28),
                  _MiniWeatherMetric(
                    label: 'HUMIDITY',
                    value: '${recommendation.humidity!.round()}%',
                  ),
                ],
              ),
            )
          else
            const Text(
              "Weather data isn't available yet. Edit and save again to fetch the latest data.",
              style: TextStyle(
                fontFamily: GrowMatchTheme.bodyFont,
                fontSize: 12,
                height: 1.4,
                color: GrowMatchColors.primary50,
              ),
            ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: onViewResult,
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                  child: Text(
                    'View result →',
                    style: TextStyle(
                      fontFamily: GrowMatchTheme.bodyFont,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: GrowMatchColors.primaryBase,
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  InkWell(
                    onTap: onEdit,
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                      child: Text(
                        'Edit',
                        style: TextStyle(
                          fontFamily: GrowMatchTheme.bodyFont,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: GrowMatchColors.primary50,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: onDelete,
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                      child: Text(
                        'Delete',
                        style: TextStyle(
                          fontFamily: GrowMatchTheme.bodyFont,
                          fontSize: 13,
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
        ],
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
    final m = months[local.month - 1];
    final y = local.year;
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$d $m $y, $hh:$mm';
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: GrowMatchColors.secondary10,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: GrowMatchTheme.bodyFont,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: GrowMatchColors.primaryBase,
        ),
      ),
    );
  }
}

class _MiniWeatherMetric extends StatelessWidget {
  const _MiniWeatherMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: GrowMatchTheme.bodyFont,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: GrowMatchColors.primary50,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontFamily: GrowMatchTheme.bodyFont,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: GrowMatchColors.primaryBase,
          ),
        ),
      ],
    );
  }
}
