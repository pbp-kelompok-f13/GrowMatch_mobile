import 'plant.dart';
import 'dart:convert';

/// What the add/edit form sends to the API (not part of the JSON model).
///
/// Care lists (soil, propagation, pruning months) are typed as one
/// comma-separated line, exactly like on the website, and become real lists
/// when sent.
class PlantDraft {
  const PlantDraft({
    required this.name,
    this.scientificName = '',
    this.description = '',
    this.sunlight = '',
    this.watering = '',
    this.difficulty = '',
    this.soil = '',
    this.wateringInterval = '',
    this.propagation = '',
    this.pruningMonth = '',
    this.growthRate = '',
    this.maintenance = '',
  });

  /// Starts an edit form from an existing plant.
  factory PlantDraft.fromPlant(Plant plant) => PlantDraft(
    name: plant.name,
    scientificName: plant.scientificName,
    description: plant.description,
    sunlight: plant.sunlight,
    watering: plant.watering,
    difficulty: plant.difficulty,
    soil: joinList(plant.soil),
    wateringInterval: plant.wateringInterval,
    propagation: joinList(plant.propagation),
    pruningMonth: joinList(plant.pruningMonth),
    growthRate: plant.growthRate,
    maintenance: plant.maintenance,
  );

  final String name;
  final String scientificName;
  final String description;
  final String sunlight;
  final String watering;
  final String difficulty;
  final String soil;
  final String wateringInterval;
  final String propagation;
  final String pruningMonth;
  final String growthRate;
  final String maintenance;

  /// `"a, b ,, c"` becomes `['a', 'b', 'c']`.
  static List<String> splitList(String value) => value
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList();

  static String joinList(List<String> values) => values.join(', ');

  /// JSON body for create (POST) and edit (PATCH).
  ///
  /// Every field is sent, so a field the user emptied is cleared on the
  /// server. `image_url` is not sent: uploads use the separate multipart `image` field.
  Map<String, dynamic> toJson() => {
    'name': name.trim(),
    'scientific_name': scientificName.trim(),
    'description': description.trim(),
    'sunlight': sunlight.trim(),
    'watering': watering.trim(),
    'difficulty': difficulty.trim(),
    'soil': splitList(soil),
    'watering_interval': wateringInterval.trim(),
    'propagation': splitList(propagation),
    'pruning_month': splitList(pruningMonth),
    'growth_rate': growthRate.trim(),
    'maintenance': maintenance.trim(),
  };

  /// Fields for multipart/form-data.
  Map<String, String> toMultipartFields() {
    final fields = <String, String>{
      'name': name.trim(),
      'scientific_name': scientificName.trim(),
      'description': description.trim(),
      'sunlight': sunlight.trim(),
      'watering': watering.trim(),
      'difficulty': difficulty.trim(),
      'watering_interval': wateringInterval.trim(),
      'growth_rate': growthRate.trim(),
      'maintenance': maintenance.trim(),
      'soil': jsonEncode(splitList(soil)),
      'propagation': jsonEncode(splitList(propagation)),
      'pruning_month': jsonEncode(splitList(pruningMonth)),
    };

    return fields;
  }
}
