import 'package:json_annotation/json_annotation.dart';

part 'garden_models.g.dart';

/// Pilihan ruangan / zona penempatan tanaman di My Garden (sesuai `GardenPlant.Zone` di backend).
enum GardenZone {
  livingRoom('living_room', 'Living Room'),
  balcony('balcony', 'Balcony'),
  bedroom('bedroom', 'Bedroom'),
  studyDesk('study_desk', 'Study Desk'),
  terrace('terrace', 'Terrace'),
  outdoor('outdoor', 'Outdoor Yard'),
  other('other', 'Other');

  const GardenZone(this.value, this.label);

  final String value;
  final String label;

  static GardenZone fromValue(String raw) {
    final normalized = raw.trim().toLowerCase();
    for (final z in GardenZone.values) {
      if (z.value == normalized) return z;
    }
    return GardenZone.livingRoom;
  }
}

/// Respons endpoint `POST /api/my-garden/water-zone/`.
@JsonSerializable(fieldRename: FieldRename.snake)
class BulkWaterZoneResponse {
  const BulkWaterZoneResponse({
    this.zone = '',
    this.wateredCount = 0,
    this.activities = const [],
  });

  factory BulkWaterZoneResponse.fromJson(Map<String, dynamic> json) =>
      _$BulkWaterZoneResponseFromJson(json);

  final String zone;
  final int wateredCount;
  final List<CareActivity> activities;

  Map<String, dynamic> toJson() => _$BulkWaterZoneResponseToJson(this);
}

/// Jenis aktivitas perawatan tanaman (sesuai `CareActivity.ActivityType` di backend).
enum CareActivityType {
  watering('watering', 'Watering'),
  fertilizing('fertilizing', 'Fertilizing'),
  pruning('pruning', 'Pruning'),
  repotting('repotting', 'Repotting'),
  pestControl('pest_control', 'Pest Control'),
  other('other', 'Other');

  const CareActivityType(this.value, this.label);

  final String value;
  final String label;

  static CareActivityType fromValue(String raw) {
    final normalized = raw.trim().toLowerCase();
    for (final type in CareActivityType.values) {
      if (type.value == normalized) return type;
    }
    return CareActivityType.other;
  }
}

/// Informasi cuaca lokal dari Open-Meteo untuk pengingat penyiraman adaptif.
@JsonSerializable(fieldRename: FieldRename.snake)
class GardenWeatherInfo {
  const GardenWeatherInfo({
    this.city = '',
    this.temperature,
    this.humidity,
  });

  factory GardenWeatherInfo.fromJson(Map<String, dynamic> json) =>
      _$GardenWeatherInfoFromJson(json);

  final String city;
  final double? temperature;
  final double? humidity;

  bool get hasTelemetry => temperature != null || humidity != null;

  bool get isHotAndDry =>
      temperature != null &&
      temperature! >= 32.0 &&
      (humidity == null || humidity! <= 55.0);

  bool get isHumidOrRainy => humidity != null && humidity! >= 85.0;

  Map<String, dynamic> toJson() => _$GardenWeatherInfoToJson(this);
}

/// Detail jadwal penyiraman adaptif untuk satu tanaman dari backend.
@JsonSerializable(fieldRename: FieldRename.snake)
class WateringReminder {
  const WateringReminder({
    this.gardenPlantId,
    this.status = 'upcoming',
    this.daysUntilDue,
    this.nextDueDate,
    this.reason = '',
  });

  /// Mendukung format flat maupun wrapper nested `{"garden_plant_id": ..., "watering_reminder": {...}}`.
  factory WateringReminder.fromJson(Map<String, dynamic> json) {
    final nested = json['watering_reminder'];
    if (nested is Map<String, dynamic>) {
      final normalized = Map<String, dynamic>.from(nested);
      normalized['garden_plant_id'] ??= json['garden_plant_id'];
      return _$WateringReminderFromJson(normalized);
    }
    return _$WateringReminderFromJson(json);
  }

  final int? gardenPlantId;

  /// Nilai standar: `overdue`, `due_today`, `upcoming`, atau `weather_delayed`.
  final String status;
  final int? daysUntilDue;
  final DateTime? nextDueDate;
  final String reason;

  bool get isDueNow => status == 'overdue' || status == 'due_today';
  bool get isWeatherDelayed => status == 'weather_delayed';

  Map<String, dynamic> toJson() => _$WateringReminderToJson(this);
}

/// Respons endpoint `GET /api/my-garden/reminders/`.
@JsonSerializable(fieldRename: FieldRename.snake)
class GardenRemindersResponse {
  const GardenRemindersResponse({
    this.weather,
    this.dueCount = 0,
    this.reminders = const [],
  });

  factory GardenRemindersResponse.fromJson(Map<String, dynamic> json) =>
      _$GardenRemindersResponseFromJson(json);

  final GardenWeatherInfo? weather;
  final int dueCount;
  final List<WateringReminder> reminders;

  Map<String, dynamic> toJson() => _$GardenRemindersResponseToJson(this);
}

/// Model tanaman pribadi pengguna dari endpoint `/api/my-garden/`.
@JsonSerializable(fieldRename: FieldRename.snake)
class GardenPlant {
  const GardenPlant({
    required this.id,
    required this.plantId,
    required this.plantName,
    this.scientificName = '',
    this.imageUrl = '',
    this.nickname = '',
    this.notes = '',
    this.dateAdded,
    this.wateringIntervalDays = 3,
    this.isOutdoor = false,
    this.wateringReminder,
    this.zone = 'living_room',
    this.zoneDisplay = '',
  });

  /// Mendukung respons DRF flat (`plant_id`, `plant_name`, ...) maupun nested `plant: {...}`.
  factory GardenPlant.fromJson(Map<String, dynamic> json) {
    final normalized = Map<String, dynamic>.from(json);
    final nestedPlant = json['plant'];
    if (nestedPlant is Map<String, dynamic>) {
      normalized['plant_id'] ??= nestedPlant['id']?.toString() ?? '';
      normalized['plant_name'] ??= nestedPlant['name']?.toString() ?? '';
      normalized['scientific_name'] ??=
          nestedPlant['scientific_name']?.toString() ?? '';
      normalized['image_url'] ??= nestedPlant['image_url']?.toString() ?? '';
    } else if (nestedPlant is String && normalized['plant_id'] == null) {
      normalized['plant_id'] = nestedPlant;
    }
    normalized['plant_id'] ??= '';
    normalized['plant_name'] ??= '';
    return _$GardenPlantFromJson(normalized);
  }

  final int id;
  final String plantId;
  final String plantName;
  final String scientificName;
  final String imageUrl;
  final String nickname;
  final String notes;
  final DateTime? dateAdded;
  final int wateringIntervalDays;
  final bool isOutdoor;
  final WateringReminder? wateringReminder;
  final String zone;
  final String zoneDisplay;

  GardenZone get zoneEnum => GardenZone.fromValue(zone);

  String get displayZone =>
      zoneDisplay.trim().isNotEmpty ? zoneDisplay.trim() : zoneEnum.label;

  bool get hasNickname => nickname.trim().isNotEmpty;

  /// Judul utama kartu: pakai nickname bila ada, selain itu nama tanaman asli.
  String get displayName => hasNickname ? nickname.trim() : plantName;

  GardenPlant copyWith({
    int? id,
    String? plantId,
    String? plantName,
    String? scientificName,
    String? imageUrl,
    String? nickname,
    String? notes,
    DateTime? dateAdded,
    int? wateringIntervalDays,
    bool? isOutdoor,
    WateringReminder? wateringReminder,
    String? zone,
    String? zoneDisplay,
  }) {
    return GardenPlant(
      id: id ?? this.id,
      plantId: plantId ?? this.plantId,
      plantName: plantName ?? this.plantName,
      scientificName: scientificName ?? this.scientificName,
      imageUrl: imageUrl ?? this.imageUrl,
      nickname: nickname ?? this.nickname,
      notes: notes ?? this.notes,
      dateAdded: dateAdded ?? this.dateAdded,
      wateringIntervalDays: wateringIntervalDays ?? this.wateringIntervalDays,
      isOutdoor: isOutdoor ?? this.isOutdoor,
      wateringReminder: wateringReminder ?? this.wateringReminder,
      zone: zone ?? this.zone,
      zoneDisplay: zoneDisplay ?? this.zoneDisplay,
    );
  }

  Map<String, dynamic> toJson() => _$GardenPlantToJson(this);
}

/// Model catatan aktivitas perawatan tanaman dari endpoint `/api/care-logs/`.
@JsonSerializable(fieldRename: FieldRename.snake)
class CareActivity {
  const CareActivity({
    required this.id,
    required this.gardenPlantId,
    this.gardenPlantName = '',
    required this.activityType,
    this.activityTypeDisplay = '',
    required this.activityDate,
    this.notes = '',
    this.photoUrl = '',
    this.createdAt,
  });

  /// Mendukung respons DRF flat maupun nested `garden_plant: {...}`.
  factory CareActivity.fromJson(Map<String, dynamic> json) {
    final normalized = Map<String, dynamic>.from(json);
    final nested = json['garden_plant'];
    if (nested is Map<String, dynamic>) {
      normalized['garden_plant_id'] ??= nested['id'];
      final nickname = nested['nickname']?.toString().trim() ?? '';
      final nestedPlant = nested['plant'];
      final plantName = nestedPlant is Map<String, dynamic>
          ? (nestedPlant['name']?.toString().trim() ?? '')
          : (nested['plant_name']?.toString().trim() ?? '');
      normalized['garden_plant_name'] ??=
          nickname.isNotEmpty ? nickname : plantName;
    } else if (nested is int && normalized['garden_plant_id'] == null) {
      normalized['garden_plant_id'] = nested;
    }
    normalized['garden_plant_id'] ??= 0;
    normalized['garden_plant_name'] ??= '';
    final rawPhotoUrl = normalized['photo_url']?.toString().trim() ?? '';
    final rawPhoto = normalized['photo']?.toString().trim() ?? '';
    normalized['photo_url'] = rawPhotoUrl.isNotEmpty ? rawPhotoUrl : rawPhoto;
    return _$CareActivityFromJson(normalized);
  }

  final int id;
  final int gardenPlantId;
  final String gardenPlantName;
  final String activityType;
  final String activityTypeDisplay;
  final DateTime activityDate;
  final String notes;
  final String photoUrl;
  final DateTime? createdAt;

  bool get hasPhoto => photoUrl.trim().isNotEmpty;

  CareActivityType get typeEnum => CareActivityType.fromValue(activityType);

  /// Label aktivitas dalam Bahasa Inggris untuk konsistensi UI mobile.
  String get displayType {
    final mapped = typeEnum;
    if (mapped != CareActivityType.other ||
        activityType.trim().toLowerCase() == 'other') {
      return mapped.label;
    }
    return activityTypeDisplay.isNotEmpty ? activityTypeDisplay : activityType;
  }

  CareActivity copyWith({
    int? id,
    int? gardenPlantId,
    String? gardenPlantName,
    String? activityType,
    String? activityTypeDisplay,
    DateTime? activityDate,
    String? notes,
    String? photoUrl,
    DateTime? createdAt,
  }) {
    return CareActivity(
      id: id ?? this.id,
      gardenPlantId: gardenPlantId ?? this.gardenPlantId,
      gardenPlantName: gardenPlantName ?? this.gardenPlantName,
      activityType: activityType ?? this.activityType,
      activityTypeDisplay: activityTypeDisplay ?? this.activityTypeDisplay,
      activityDate: activityDate ?? this.activityDate,
      notes: notes ?? this.notes,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => _$CareActivityToJson(this);
}

/// Respons endpoint `GET /api/care-logs/growth/<garden_plant_id>/`.
@JsonSerializable(fieldRename: FieldRename.snake)
class GrowthJournalResponse {
  const GrowthJournalResponse({
    required this.gardenPlantId,
    this.plantName = '',
    this.firstPhoto,
    this.latestPhoto,
    this.entries = const [],
  });

  factory GrowthJournalResponse.fromJson(Map<String, dynamic> json) =>
      _$GrowthJournalResponseFromJson(json);

  /// Fallback lokal dari daftar `CareActivity` yang sudah memiliki foto.
  factory GrowthJournalResponse.fromActivities({
    required GardenPlant plant,
    required List<CareActivity> activities,
  }) {
    final withPhotos =
        activities
            .where((a) => a.gardenPlantId == plant.id && a.hasPhoto)
            .toList()
          ..sort((a, b) => a.activityDate.compareTo(b.activityDate));

    return GrowthJournalResponse(
      gardenPlantId: plant.id,
      plantName: plant.displayName,
      firstPhoto: withPhotos.isNotEmpty ? withPhotos.first : null,
      latestPhoto: withPhotos.length >= 2 ? withPhotos.last : null,
      entries: withPhotos.reversed.toList(),
    );
  }

  final int gardenPlantId;
  final String plantName;
  final CareActivity? firstPhoto;
  final CareActivity? latestPhoto;
  final List<CareActivity> entries;

  bool get hasComparison =>
      firstPhoto != null &&
      latestPhoto != null &&
      firstPhoto!.id != latestPhoto!.id;

  Map<String, dynamic> toJson() => _$GrowthJournalResponseToJson(this);
}
