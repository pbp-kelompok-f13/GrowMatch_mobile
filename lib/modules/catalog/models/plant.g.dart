// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plant.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Plant _$PlantFromJson(Map<String, dynamic> json) => Plant(
  id: json['id'] as String,
  name: json['name'] as String,
  perenualId: (json['perenual_id'] as num?)?.toInt(),
  scientificName: json['scientific_name'] as String? ?? '',
  description: json['description'] as String? ?? '',
  imageUrl: json['image_url'] as String? ?? '',
  imageAttribution: json['image_attribution'] as String? ?? '',
  indoor: json['indoor'] as bool?,
  sunlight: json['sunlight'] as String? ?? '',
  watering: json['watering'] as String? ?? '',
  wateringInterval: json['watering_interval'] as String? ?? '',
  difficulty: json['difficulty'] as String? ?? '',
  soil:
      (json['soil'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  propagation:
      (json['propagation'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  pruningMonth:
      (json['pruning_month'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  growthRate: json['growth_rate'] as String? ?? '',
  maintenance: json['maintenance'] as String? ?? '',
  averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0,
);

Map<String, dynamic> _$PlantToJson(Plant instance) => <String, dynamic>{
  'id': instance.id,
  'perenual_id': instance.perenualId,
  'name': instance.name,
  'scientific_name': instance.scientificName,
  'description': instance.description,
  'image_url': instance.imageUrl,
  'image_attribution': instance.imageAttribution,
  'indoor': instance.indoor,
  'sunlight': instance.sunlight,
  'watering': instance.watering,
  'watering_interval': instance.wateringInterval,
  'difficulty': instance.difficulty,
  'soil': instance.soil,
  'propagation': instance.propagation,
  'pruning_month': instance.pruningMonth,
  'growth_rate': instance.growthRate,
  'maintenance': instance.maintenance,
  'average_rating': instance.averageRating,
};

PlantFilterOptions _$PlantFilterOptionsFromJson(
  Map<String, dynamic> json,
) => PlantFilterOptions(
  sunlight:
      (json['sunlight'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  watering:
      (json['watering'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  difficulty:
      (json['difficulty'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
);

Map<String, dynamic> _$PlantFilterOptionsToJson(PlantFilterOptions instance) =>
    <String, dynamic>{
      'sunlight': instance.sunlight,
      'watering': instance.watering,
      'difficulty': instance.difficulty,
    };
