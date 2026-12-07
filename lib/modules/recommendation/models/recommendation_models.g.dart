// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recommendation_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecommendationRequest _$RecommendationRequestFromJson(
  Map<String, dynamic> json,
) => RecommendationRequest(
  id: json['id'] as String,
  user: json['user'] as String? ?? '',
  locationName: json['location_name'] as String,
  city: json['city'] as String? ?? '',
  latitude: (json['latitude'] as num?)?.toDouble(),
  longitude: (json['longitude'] as num?)?.toDouble(),
  spaceType: json['space_type'] as String,
  spaceTypeDisplay: json['space_type_display'] as String? ?? '',
  wateringFrequency: json['watering_frequency'] as String,
  wateringFrequencyDisplay: json['watering_frequency_display'] as String? ?? '',
  wateringLabel: json['watering_label'] as String? ?? '',
  experienceLevel: json['experience_level'] as String,
  experienceLevelDisplay: json['experience_level_display'] as String? ?? '',
  temperature: (json['temperature'] as num?)?.toDouble(),
  humidity: (json['humidity'] as num?)?.toDouble(),
  hasWeather: json['has_weather'] as bool? ?? false,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$RecommendationRequestToJson(
  RecommendationRequest instance,
) => <String, dynamic>{
  'id': instance.id,
  'user': instance.user,
  'location_name': instance.locationName,
  'city': instance.city,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'space_type': instance.spaceType,
  'space_type_display': instance.spaceTypeDisplay,
  'watering_frequency': instance.wateringFrequency,
  'watering_frequency_display': instance.wateringFrequencyDisplay,
  'watering_label': instance.wateringLabel,
  'experience_level': instance.experienceLevel,
  'experience_level_display': instance.experienceLevelDisplay,
  'temperature': instance.temperature,
  'humidity': instance.humidity,
  'has_weather': instance.hasWeather,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};

RecommendationOptionItem _$RecommendationOptionItemFromJson(
  Map<String, dynamic> json,
) => RecommendationOptionItem(
  value: json['value'] as String,
  label: json['label'] as String,
);

Map<String, dynamic> _$RecommendationOptionItemToJson(
  RecommendationOptionItem instance,
) => <String, dynamic>{'value': instance.value, 'label': instance.label};

RecommendationOptions _$RecommendationOptionsFromJson(
  Map<String, dynamic> json,
) => RecommendationOptions(
  spaceType:
      (json['space_type'] as List<dynamic>?)
          ?.map(
            (e) => RecommendationOptionItem.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
  wateringFrequency:
      (json['watering_frequency'] as List<dynamic>?)
          ?.map(
            (e) => RecommendationOptionItem.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
  experienceLevel:
      (json['experience_level'] as List<dynamic>?)
          ?.map(
            (e) => RecommendationOptionItem.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
  sunlightFilters:
      (json['sunlight_filters'] as List<dynamic>?)
          ?.map(
            (e) => RecommendationOptionItem.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
  difficultyFilters:
      (json['difficulty_filters'] as List<dynamic>?)
          ?.map(
            (e) => RecommendationOptionItem.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
);

Map<String, dynamic> _$RecommendationOptionsToJson(
  RecommendationOptions instance,
) => <String, dynamic>{
  'space_type': instance.spaceType,
  'watering_frequency': instance.wateringFrequency,
  'experience_level': instance.experienceLevel,
  'sunlight_filters': instance.sunlightFilters,
  'difficulty_filters': instance.difficultyFilters,
};

RecommendedPlant _$RecommendedPlantFromJson(Map<String, dynamic> json) =>
    RecommendedPlant(
      id: json['id'] as String,
      detailUrl: json['detail_url'] as String? ?? '',
      name: json['name'] as String,
      scientificName: json['scientific_name'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      indoor: json['indoor'] as bool?,
      sunlight: json['sunlight'] as String? ?? '',
      watering: json['watering'] as String? ?? '',
      difficulty: json['difficulty'] as String? ?? '',
      score: (json['score'] as num?)?.toDouble() ?? 0,
      matchPercent: (json['match_percent'] as num?)?.toInt() ?? 0,
      reasons:
          (json['reasons'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$RecommendedPlantToJson(RecommendedPlant instance) =>
    <String, dynamic>{
      'id': instance.id,
      'detail_url': instance.detailUrl,
      'name': instance.name,
      'scientific_name': instance.scientificName,
      'image_url': instance.imageUrl,
      'indoor': instance.indoor,
      'sunlight': instance.sunlight,
      'watering': instance.watering,
      'difficulty': instance.difficulty,
      'score': instance.score,
      'match_percent': instance.matchPercent,
      'reasons': instance.reasons,
    };

PerenualLookupStatus _$PerenualLookupStatusFromJson(
  Map<String, dynamic> json,
) => PerenualLookupStatus(
  enabled: json['enabled'] as bool? ?? false,
  lookupsLeft: (json['lookups_left'] as num?)?.toInt() ?? 0,
  added: (json['added'] as num?)?.toInt() ?? 0,
  message: json['message'] as String? ?? '',
);

Map<String, dynamic> _$PerenualLookupStatusToJson(
  PerenualLookupStatus instance,
) => <String, dynamic>{
  'enabled': instance.enabled,
  'lookups_left': instance.lookupsLeft,
  'added': instance.added,
  'message': instance.message,
};

RecommendationPlantsResponse _$RecommendationPlantsResponseFromJson(
  Map<String, dynamic> json,
) => RecommendationPlantsResponse(
  recommendation: RecommendationRequest.fromJson(
    json['recommendation'] as Map<String, dynamic>,
  ),
  plants:
      (json['plants'] as List<dynamic>?)
          ?.map((e) => RecommendedPlant.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  lookup: json['lookup'] == null
      ? const PerenualLookupStatus()
      : PerenualLookupStatus.fromJson(json['lookup'] as Map<String, dynamic>),
);

Map<String, dynamic> _$RecommendationPlantsResponseToJson(
  RecommendationPlantsResponse instance,
) => <String, dynamic>{
  'recommendation': instance.recommendation,
  'plants': instance.plants,
  'lookup': instance.lookup,
};
