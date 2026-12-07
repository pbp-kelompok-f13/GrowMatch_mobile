import 'package:json_annotation/json_annotation.dart';

part 'recommendation_models.g.dart';

/// Model permintaan rekomendasi tanaman dari endpoint `/recommendation/api/`.
@JsonSerializable(fieldRename: FieldRename.snake)
class RecommendationRequest {
  const RecommendationRequest({
    required this.id,
    this.user = '',
    required this.locationName,
    this.city = '',
    this.latitude,
    this.longitude,
    required this.spaceType,
    this.spaceTypeDisplay = '',
    required this.wateringFrequency,
    this.wateringFrequencyDisplay = '',
    this.wateringLabel = '',
    required this.experienceLevel,
    this.experienceLevelDisplay = '',
    this.temperature,
    this.humidity,
    this.hasWeather = false,
    this.createdAt,
    this.updatedAt,
  });

  factory RecommendationRequest.fromJson(Map<String, dynamic> json) =>
      _$RecommendationRequestFromJson(json);

  final String id;
  final String user;
  final String locationName;
  final String city;
  final double? latitude;
  final double? longitude;
  final String spaceType;
  final String spaceTypeDisplay;
  final String wateringFrequency;
  final String wateringFrequencyDisplay;
  final String wateringLabel;
  final String experienceLevel;
  final String experienceLevelDisplay;
  final double? temperature;
  final double? humidity;
  final bool hasWeather;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Nama kota yang rapi untuk ditampilkan di UI.
  String get displayCity => city.isNotEmpty ? city : locationName;

  /// Label ruang untuk UI (fallback ke nilai mentah bila display kosong).
  String get displaySpace =>
      spaceTypeDisplay.isNotEmpty ? spaceTypeDisplay : spaceType;

  /// Label pengalaman untuk UI (fallback ke nilai mentah bila display kosong).
  String get displayExperience => experienceLevelDisplay.isNotEmpty
      ? experienceLevelDisplay
      : experienceLevel;

  /// Judul singkat frekuensi penyiraman (mis. `Often`, `Sometimes`, `Rarely`).
  String get wateringTitle {
    switch (wateringFrequency) {
      case 'frequent':
        return 'Often';
      case 'average':
        return 'Sometimes';
      case 'minimum':
        return 'Rarely';
      default:
        return wateringLabel.isNotEmpty ? wateringLabel : wateringFrequency;
    }
  }

  /// Catatan frekuensi penyiraman (mis. `2-3 times a week`).
  String get wateringNote {
    switch (wateringFrequency) {
      case 'frequent':
        return 'Almost every day';
      case 'average':
        return '2-3 times a week';
      case 'minimum':
        return 'Once a week or less';
      default:
        return wateringFrequencyDisplay;
    }
  }

  Map<String, dynamic> toJson() => _$RecommendationRequestToJson(this);
}

/// Pasangan value/label dari endpoint `GET /recommendation/api/options/`.
@JsonSerializable(fieldRename: FieldRename.snake)
class RecommendationOptionItem {
  const RecommendationOptionItem({
    required this.value,
    required this.label,
  });

  factory RecommendationOptionItem.fromJson(Map<String, dynamic> json) =>
      _$RecommendationOptionItemFromJson(json);

  final String value;
  final String label;

  Map<String, dynamic> toJson() => _$RecommendationOptionItemToJson(this);
}

/// Opsi form dan filter dari endpoint `GET /recommendation/api/options/`.
@JsonSerializable(fieldRename: FieldRename.snake)
class RecommendationOptions {
  const RecommendationOptions({
    this.spaceType = const [],
    this.wateringFrequency = const [],
    this.experienceLevel = const [],
    this.sunlightFilters = const [],
    this.difficultyFilters = const [],
  });

  factory RecommendationOptions.fromJson(Map<String, dynamic> json) =>
      _$RecommendationOptionsFromJson(json);

  final List<RecommendationOptionItem> spaceType;
  final List<RecommendationOptionItem> wateringFrequency;
  final List<RecommendationOptionItem> experienceLevel;
  final List<RecommendationOptionItem> sunlightFilters;
  final List<RecommendationOptionItem> difficultyFilters;

  /// Opsi bawaan bila endpoint `/options/` belum dimuat atau gagal diakses.
  static const RecommendationOptions defaults = RecommendationOptions(
    spaceType: [
      RecommendationOptionItem(value: 'indoor', label: 'Indoor'),
      RecommendationOptionItem(value: 'outdoor', label: 'Outdoor'),
    ],
    wateringFrequency: [
      RecommendationOptionItem(
        value: 'frequent',
        label: 'Often (almost every day)',
      ),
      RecommendationOptionItem(
        value: 'average',
        label: 'Sometimes (2-3 times a week)',
      ),
      RecommendationOptionItem(
        value: 'minimum',
        label: 'Rarely (once a week or less)',
      ),
    ],
    experienceLevel: [
      RecommendationOptionItem(value: 'beginner', label: 'Beginner'),
      RecommendationOptionItem(value: 'intermediate', label: 'Intermediate'),
      RecommendationOptionItem(value: 'experienced', label: 'Experienced'),
    ],
    sunlightFilters: [
      RecommendationOptionItem(value: 'low', label: 'Low light'),
      RecommendationOptionItem(value: 'part', label: 'Part shade'),
      RecommendationOptionItem(value: 'full', label: 'Full sun'),
    ],
    difficultyFilters: [
      RecommendationOptionItem(value: 'easy', label: 'Easy'),
      RecommendationOptionItem(value: 'medium', label: 'Medium'),
      RecommendationOptionItem(value: 'hard', label: 'Hard'),
    ],
  );

  Map<String, dynamic> toJson() => _$RecommendationOptionsToJson(this);
}
