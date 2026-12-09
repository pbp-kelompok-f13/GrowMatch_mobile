// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'garden_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BulkWaterZoneResponse _$BulkWaterZoneResponseFromJson(
  Map<String, dynamic> json,
) => BulkWaterZoneResponse(
  zone: json['zone'] as String? ?? '',
  wateredCount: (json['watered_count'] as num?)?.toInt() ?? 0,
  activities:
      (json['activities'] as List<dynamic>?)
          ?.map((e) => CareActivity.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$BulkWaterZoneResponseToJson(
  BulkWaterZoneResponse instance,
) => <String, dynamic>{
  'zone': instance.zone,
  'watered_count': instance.wateredCount,
  'activities': instance.activities,
};

GardenWeatherInfo _$GardenWeatherInfoFromJson(Map<String, dynamic> json) =>
    GardenWeatherInfo(
      city: json['city'] as String? ?? '',
      temperature: (json['temperature'] as num?)?.toDouble(),
      humidity: (json['humidity'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$GardenWeatherInfoToJson(GardenWeatherInfo instance) =>
    <String, dynamic>{
      'city': instance.city,
      'temperature': instance.temperature,
      'humidity': instance.humidity,
    };

WateringReminder _$WateringReminderFromJson(Map<String, dynamic> json) =>
    WateringReminder(
      gardenPlantId: (json['garden_plant_id'] as num?)?.toInt(),
      status: json['status'] as String? ?? 'upcoming',
      daysUntilDue: (json['days_until_due'] as num?)?.toInt(),
      nextDueDate: json['next_due_date'] == null
          ? null
          : DateTime.parse(json['next_due_date'] as String),
      reason: json['reason'] as String? ?? '',
    );

Map<String, dynamic> _$WateringReminderToJson(WateringReminder instance) =>
    <String, dynamic>{
      'garden_plant_id': instance.gardenPlantId,
      'status': instance.status,
      'days_until_due': instance.daysUntilDue,
      'next_due_date': instance.nextDueDate?.toIso8601String(),
      'reason': instance.reason,
    };

GardenRemindersResponse _$GardenRemindersResponseFromJson(
  Map<String, dynamic> json,
) => GardenRemindersResponse(
  weather: json['weather'] == null
      ? null
      : GardenWeatherInfo.fromJson(json['weather'] as Map<String, dynamic>),
  dueCount: (json['due_count'] as num?)?.toInt() ?? 0,
  reminders:
      (json['reminders'] as List<dynamic>?)
          ?.map((e) => WateringReminder.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$GardenRemindersResponseToJson(
  GardenRemindersResponse instance,
) => <String, dynamic>{
  'weather': instance.weather,
  'due_count': instance.dueCount,
  'reminders': instance.reminders,
};

GardenPlant _$GardenPlantFromJson(Map<String, dynamic> json) => GardenPlant(
  id: (json['id'] as num).toInt(),
  plantId: json['plant_id'] as String,
  plantName: json['plant_name'] as String,
  scientificName: json['scientific_name'] as String? ?? '',
  imageUrl: json['image_url'] as String? ?? '',
  nickname: json['nickname'] as String? ?? '',
  notes: json['notes'] as String? ?? '',
  dateAdded: json['date_added'] == null
      ? null
      : DateTime.parse(json['date_added'] as String),
  wateringIntervalDays: (json['watering_interval_days'] as num?)?.toInt() ?? 3,
  isOutdoor: json['is_outdoor'] as bool? ?? false,
  wateringReminder: json['watering_reminder'] == null
      ? null
      : WateringReminder.fromJson(
          json['watering_reminder'] as Map<String, dynamic>,
        ),
  zone: json['zone'] as String? ?? 'living_room',
  zoneDisplay: json['zone_display'] as String? ?? '',
);

Map<String, dynamic> _$GardenPlantToJson(GardenPlant instance) =>
    <String, dynamic>{
      'id': instance.id,
      'plant_id': instance.plantId,
      'plant_name': instance.plantName,
      'scientific_name': instance.scientificName,
      'image_url': instance.imageUrl,
      'nickname': instance.nickname,
      'notes': instance.notes,
      'date_added': instance.dateAdded?.toIso8601String(),
      'watering_interval_days': instance.wateringIntervalDays,
      'is_outdoor': instance.isOutdoor,
      'watering_reminder': instance.wateringReminder,
      'zone': instance.zone,
      'zone_display': instance.zoneDisplay,
    };

CareActivity _$CareActivityFromJson(Map<String, dynamic> json) => CareActivity(
  id: (json['id'] as num).toInt(),
  gardenPlantId: (json['garden_plant_id'] as num).toInt(),
  gardenPlantName: json['garden_plant_name'] as String? ?? '',
  activityType: json['activity_type'] as String,
  activityTypeDisplay: json['activity_type_display'] as String? ?? '',
  activityDate: DateTime.parse(json['activity_date'] as String),
  notes: json['notes'] as String? ?? '',
  photoUrl: json['photo_url'] as String? ?? '',
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$CareActivityToJson(CareActivity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'garden_plant_id': instance.gardenPlantId,
      'garden_plant_name': instance.gardenPlantName,
      'activity_type': instance.activityType,
      'activity_type_display': instance.activityTypeDisplay,
      'activity_date': instance.activityDate.toIso8601String(),
      'notes': instance.notes,
      'photo_url': instance.photoUrl,
      'created_at': instance.createdAt?.toIso8601String(),
    };

GrowthJournalResponse _$GrowthJournalResponseFromJson(
  Map<String, dynamic> json,
) => GrowthJournalResponse(
  gardenPlantId: (json['garden_plant_id'] as num).toInt(),
  plantName: json['plant_name'] as String? ?? '',
  firstPhoto: json['first_photo'] == null
      ? null
      : CareActivity.fromJson(json['first_photo'] as Map<String, dynamic>),
  latestPhoto: json['latest_photo'] == null
      ? null
      : CareActivity.fromJson(json['latest_photo'] as Map<String, dynamic>),
  entries:
      (json['entries'] as List<dynamic>?)
          ?.map((e) => CareActivity.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$GrowthJournalResponseToJson(
  GrowthJournalResponse instance,
) => <String, dynamic>{
  'garden_plant_id': instance.gardenPlantId,
  'plant_name': instance.plantName,
  'first_photo': instance.firstPhoto,
  'latest_photo': instance.latestPhoto,
  'entries': instance.entries,
};
