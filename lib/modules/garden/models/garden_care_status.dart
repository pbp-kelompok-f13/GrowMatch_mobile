import 'garden_models.dart';

/// Status perawatan terkini untuk satu tanaman di My Garden.
class GardenPlantCareStatus {
  const GardenPlantCareStatus({
    required this.lastWateredAt,
    required this.daysSinceWatered,
    required this.needsWatering,
    required this.statusLabel,
  });

  /// Ambang default hari sebelum tanaman ditandai perlu disiram lagi.
  static const int defaultWateringIntervalDays = 4;

  final DateTime? lastWateredAt;
  final int? daysSinceWatered;
  final bool needsWatering;
  final String statusLabel;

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
