// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'garden_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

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
    };

CareActivity _$CareActivityFromJson(Map<String, dynamic> json) => CareActivity(
  id: (json['id'] as num).toInt(),
  gardenPlantId: (json['garden_plant_id'] as num).toInt(),
  gardenPlantName: json['garden_plant_name'] as String? ?? '',
  activityType: json['activity_type'] as String,
  activityTypeDisplay: json['activity_type_display'] as String? ?? '',
  activityDate: DateTime.parse(json['activity_date'] as String),
  notes: json['notes'] as String? ?? '',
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
      'created_at': instance.createdAt?.toIso8601String(),
    };
