import 'package:json_annotation/json_annotation.dart';

part 'plant.g.dart';

/// Model tanaman dari endpoint GET /plants/api/.
@JsonSerializable(fieldRename: FieldRename.snake)
class Plant {
  const Plant({
    required this.id,
    required this.name,
    this.perenualId,
    this.scientificName = '',
    this.description = '',
    this.imageUrl = '',
    this.imageAttribution = '',
    this.indoor,
    this.sunlight = '',
    this.watering = '',
    this.wateringInterval = '',
    this.difficulty = '',
    this.soil = const [],
    this.propagation = const [],
    this.pruningMonth = const [],
    this.growthRate = '',
    this.maintenance = '',
    this.averageRating = 0,
  });

  factory Plant.fromJson(Map<String, dynamic> json) =>
      _$PlantFromJson(json);

  final String id;
  final int? perenualId;
  final String name;
  final String scientificName;
  final String description;
  final String imageUrl;
  final String imageAttribution;
  final bool? indoor;
  final String sunlight;
  final String watering;
  final String wateringInterval;
  final String difficulty;
  final List<String> soil;
  final List<String> propagation;
  final List<String> pruningMonth;
  final String growthRate;
  final String maintenance;
  final double averageRating;

  Map<String, dynamic> toJson() => _$PlantToJson(this);
}

/// Pilihan filter dari endpoint GET /plants/api/options/.
@JsonSerializable(fieldRename: FieldRename.snake)
class PlantFilterOptions {
  const PlantFilterOptions({
    this.sunlight = const [],
    this.watering = const [],
    this.difficulty = const [],
  });

  factory PlantFilterOptions.fromJson(Map<String, dynamic> json) =>
      _$PlantFilterOptionsFromJson(json);

  final List<String> sunlight;
  final List<String> watering;
  final List<String> difficulty;

  Map<String, dynamic> toJson() => _$PlantFilterOptionsToJson(this);
}
