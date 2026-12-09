import 'garden_models.dart';

/// Status perawatan terkini untuk satu tanaman di My Garden.
class GardenPlantCareStatus {
  const GardenPlantCareStatus({
    required this.lastWateredAt,
    required this.daysSinceWatered,
    required this.needsWatering,
    required this.statusLabel,
    this.weatherNote,
    this.isWeatherDelayed = false,
  });

  /// Ambang default hari sebelum tanaman ditandai perlu disiram lagi.
  static const int defaultWateringIntervalDays = 4;

  final DateTime? lastWateredAt;
  final int? daysSinceWatered;
  final bool needsWatering;
  final String statusLabel;
  final String? weatherNote;
  final bool isWeatherDelayed;

  /// Menghitung status penyiraman adaptif memakai data tanaman + cuaca Open-Meteo
  /// (atau langsung memakai `plant.wateringReminder` bila tersedia dari backend).
  factory GardenPlantCareStatus.fromPlantAndActivities({
    required GardenPlant plant,
    required List<CareActivity> activities,
    GardenWeatherInfo? weather,
    DateTime? now,
  }) {
    final base = GardenPlantCareStatus.fromActivities(
      gardenPlantId: plant.id,
      activities: activities,
      now: now,
      intervalDays: plant.wateringIntervalDays > 0
          ? plant.wateringIntervalDays
          : defaultWateringIntervalDays,
    );

    final serverReminder = plant.wateringReminder;
    if (serverReminder != null) {
      final label = _labelFromServerReminder(serverReminder, base);
      return GardenPlantCareStatus(
        lastWateredAt: base.lastWateredAt,
        daysSinceWatered: base.daysSinceWatered,
        needsWatering: serverReminder.isDueNow,
        statusLabel: label,
        weatherNote: serverReminder.reason.trim().isNotEmpty
            ? serverReminder.reason.trim()
            : null,
        isWeatherDelayed: serverReminder.isWeatherDelayed,
      );
    }

    if (weather == null || !weather.hasTelemetry) {
      return base;
    }

    var effectiveInterval = plant.wateringIntervalDays > 0
        ? plant.wateringIntervalDays
        : defaultWateringIntervalDays;
    String? weatherNote;
    var delayed = false;

    if (weather.isHotAndDry) {
      effectiveInterval = (effectiveInterval - 1).clamp(1, 30);
      weatherNote = 'Hot & dry — water sooner';
    } else if (plant.isOutdoor && weather.isHumidOrRainy) {
      effectiveInterval += 1;
      delayed = true;
      weatherNote = 'Humid outdoor — safe to delay';
    }

    final adjusted = GardenPlantCareStatus.fromActivities(
      gardenPlantId: plant.id,
      activities: activities,
      now: now,
      intervalDays: effectiveInterval,
    );

    final label = delayed && !adjusted.needsWatering
        ? 'Delayed · Humid weather'
        : (weather.isHotAndDry && adjusted.needsWatering
            ? 'Due today · Hot weather'
            : adjusted.statusLabel);

    return GardenPlantCareStatus(
      lastWateredAt: adjusted.lastWateredAt,
      daysSinceWatered: adjusted.daysSinceWatered,
      needsWatering: adjusted.needsWatering,
      statusLabel: label,
      weatherNote: weatherNote,
      isWeatherDelayed: delayed && !adjusted.needsWatering,
    );
  }

  static String _labelFromServerReminder(
    WateringReminder reminder,
    GardenPlantCareStatus fallback,
  ) {
    switch (reminder.status) {
      case 'overdue':
        final d = reminder.daysUntilDue?.abs();
        return d != null && d > 0 ? 'Overdue ${d}d' : 'Overdue for watering';
      case 'due_today':
        return reminder.reason.isNotEmpty
            ? 'Due today · ${reminder.reason}'
            : 'Due today';
      case 'weather_delayed':
        return 'Delayed · Humid weather';
      default:
        final d = reminder.daysUntilDue;
        if (d != null && d > 0) return 'Next in ${d}d';
        return fallback.statusLabel;
    }
  }

  /// Menghitung status penyiraman terakhir dari daftar `CareActivity` milik user.
  factory GardenPlantCareStatus.fromActivities({
    required int gardenPlantId,
    required List<CareActivity> activities,
    DateTime? now,
    int intervalDays = defaultWateringIntervalDays,
  }) {
    final reference = (now ?? DateTime.now()).toLocal();
    DateTime? latestWatering;

    for (final act in activities) {
      if (act.gardenPlantId != gardenPlantId) continue;
      if (act.typeEnum != CareActivityType.watering) continue;
      final localDate = act.activityDate.toLocal();
      if (latestWatering == null || localDate.isAfter(latestWatering)) {
        latestWatering = localDate;
      }
    }

    if (latestWatering == null) {
      return const GardenPlantCareStatus(
        lastWateredAt: null,
        daysSinceWatered: null,
        needsWatering: true,
        statusLabel: 'Not watered yet',
      );
    }

    final refDay = DateTime(reference.year, reference.month, reference.day);
    final wateredDay = DateTime(
      latestWatering.year,
      latestWatering.month,
      latestWatering.day,
    );
    final diffDays = refDay.difference(wateredDay).inDays;
    final clampedDays = diffDays < 0 ? 0 : diffDays;
    final due = clampedDays >= intervalDays;

    final String label;
    if (clampedDays == 0) {
      label = 'Watered today';
    } else if (clampedDays == 1) {
      label = 'Watered yesterday';
    } else if (due) {
      label = 'Needs watering · ${clampedDays}d ago';
    } else {
      label = 'Last watered ${clampedDays}d ago';
    }

    return GardenPlantCareStatus(
      lastWateredAt: latestWatering,
      daysSinceWatered: clampedDays,
      needsWatering: due,
      statusLabel: label,
    );
  }
}
