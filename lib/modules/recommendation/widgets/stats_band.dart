import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';
import '../models/recommendation_models.dart';

/// Band ringkasan preferensi + kondisi cuaca lokal dari Open-Meteo.
class RecommendationStatsBand extends StatelessWidget {
  const RecommendationStatsBand({required this.recommendation, super.key});

  final RecommendationRequest recommendation;

  @override
  Widget build(BuildContext context) {
    final tempText = recommendation.temperature != null
        ? '${_formatNumber(recommendation.temperature!)}°C'
        : '–';
    final humidityText = recommendation.humidity != null
        ? '${_formatNumber(recommendation.humidity!)}%'
        : '–';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: GrowMatchColors.secondary20,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _StatItem(
                  label: 'SPACE',
                  value: recommendation.displaySpace,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatItem(
                  label: 'WATERING',
                  value: recommendation.wateringTitle,
                  note: recommendation.wateringNote,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatItem(
                  label: 'EXPERIENCE',
                  value: recommendation.displayExperience,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: GrowMatchColors.secondary30),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _StatItem(label: 'TEMPERATURE', value: tempText),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatItem(label: 'HUMIDITY', value: humidityText),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            recommendation.hasWeather
                ? _weatherSourceText(recommendation.updatedAt)
                : 'Weather data is not available yet. Edit and save again to fetch the latest data.',
            style: const TextStyle(
              fontFamily: GrowMatchTheme.bodyFont,
              fontSize: 11,
              height: 1.4,
              color: GrowMatchColors.primary50,
            ),
          ),
        ],
      ),
    );
  }

  static String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  static String _weatherSourceText(DateTime? updatedAt) {
    if (updatedAt == null) return 'Weather source: Open-Meteo';
    final local = updatedAt.toLocal();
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
    return 'Weather source: Open-Meteo · updated $d $m $y, $hh:$mm';
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
    this.note,
  });

  final String label;
  final String value;
  final String? note;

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
            letterSpacing: 0.7,
            color: GrowMatchColors.primary50,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: GrowMatchTheme.bodyFont,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: GrowMatchColors.primaryBase,
          ),
        ),
        if (note != null && note!.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            note!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: GrowMatchTheme.bodyFont,
              fontSize: 11,
              color: GrowMatchColors.primary50,
            ),
          ),
        ],
      ],
    );
  }
}
