import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';
import '../models/garden_models.dart';

/// Banner cuaca adaptif di bagian atas My Garden (berbasis Open-Meteo).
class GardenWeatherBanner extends StatelessWidget {
  const GardenWeatherBanner({
    required this.dueCount,
    this.weather,
    super.key,
  });

  final GardenWeatherInfo? weather;
  final int dueCount;

  @override
  Widget build(BuildContext context) {
    final hasWeather = weather != null && weather!.hasTelemetry;
    if (!hasWeather && dueCount == 0) {
      return const SizedBox.shrink();
    }

    final isHot = weather?.isHotAndDry ?? false;
    final isHumid = weather?.isHumidOrRainy ?? false;

    final String headline;
    if (dueCount > 0) {
      headline = dueCount == 1
          ? '1 plant needs watering today'
          : '$dueCount plants need watering today';
    } else {
      headline = 'All plants are on schedule';
    }

    final String? weatherAdvice = isHot
        ? 'Warm & dry weather — watering schedule accelerated by 1 day.'
        : isHumid
            ? 'High humidity detected — outdoor watering safely delayed.'
            : null;

    final bgColor = isHot
        ? GrowMatchColors.accent10
        : GrowMatchColors.secondary10;
    final borderColor = isHot
        ? GrowMatchColors.accent20
        : GrowMatchColors.primary20;
    final iconColor = isHot
        ? GrowMatchColors.accentBase
        : GrowMatchColors.primaryBase;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isHot
                  ? Icons.wb_sunny_outlined
                  : isHumid
                      ? Icons.water_drop_outlined
                      : Icons.cloud_outlined,
              size: 20,
              color: iconColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasWeather)
                  Text(
                    _weatherSummary(weather!),
                    style: const TextStyle(
                      fontFamily: GrowMatchTheme.bodyFont,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                      color: GrowMatchColors.primary50,
                    ),
                  ),
                const SizedBox(height: 2),
                Text(
                  headline,
                  style: const TextStyle(
                    fontFamily: GrowMatchTheme.bodyFont,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: GrowMatchColors.primaryBase,
                  ),
                ),
                if (weatherAdvice != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    weatherAdvice,
                    style: const TextStyle(
                      fontFamily: GrowMatchTheme.bodyFont,
                      fontSize: 12,
                      height: 1.35,
                      color: GrowMatchColors.primary60,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _weatherSummary(GardenWeatherInfo info) {
    final parts = <String>[
      if (info.city.trim().isNotEmpty) info.city.trim(),
      if (info.temperature != null) '${info.temperature!.toStringAsFixed(0)}°C',
      if (info.humidity != null) '${info.humidity!.toStringAsFixed(0)}% RH',
    ];
    return parts.join(' · ');
  }
}
