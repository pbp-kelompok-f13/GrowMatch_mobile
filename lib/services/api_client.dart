import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../config/api_config.dart';
import '../modules/catalog/models/plant.dart';
import '../modules/catalog/models/plant_draft.dart';
import '../modules/garden/models/garden_models.dart';
import '../modules/recommendation/models/recommendation_models.dart';
import '../modules/reviews/models/review.dart';

/// Exception thrown when an API request returns a non-2xx status code.
class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  /// The backend's error text, suitable for showing to the user.
  String get readableMessage {
    try {
      final body = jsonDecode(message);
      final extracted = _extractErrorMessage(body);
      if (extracted != null && extracted.isNotEmpty) {
        return extracted;
      }
    } on FormatException {
      // Not JSON, fall through.
    }
    return 'Something went wrong. Please try again.';
  }

  static String? _extractErrorMessage(dynamic body) {
    if (body is String && body.trim().isNotEmpty) {
      return body.trim();
    }
    if (body is List && body.isNotEmpty) {
      return _extractErrorMessage(body.first);
    }
    if (body is Map) {
      for (final key in ['message', 'detail']) {
        if (body[key] is String && (body[key] as String).trim().isNotEmpty) {
          return (body[key] as String).trim();
        }
      }
      if (body['errors'] != null) {
        final nested = _extractErrorMessage(body['errors']);
        if (nested != null && nested.isNotEmpty) {
          return nested;
        }
      }
      for (final entry in body.entries) {
        if (entry.key == 'status') continue;
        final nested = _extractErrorMessage(entry.value);
        if (nested != null && nested.isNotEmpty) {
          return nested;
        }
      }
    }
    return null;
  }

  /// Per-field messages from a 400 response.
  Map<String, String> get fieldErrors {
    try {
      final body = jsonDecode(message);
      if (body is Map) {
        return {
          for (final entry in body.entries)
            if (entry.value is List && (entry.value as List).isNotEmpty)
              entry.key.toString(): (entry.value as List).first.toString(),
        };
      }
    } on FormatException {
      // Not JSON, fall through.
    }
    return const {};
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// HTTP client for the GrowMatch Django REST Framework backend.
class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  // Accounts (PIC: Muhammad Nararya Ardhana)

  Future<({String token, String username, bool isStaff})> obtainToken(
    String username,
    String password,
  ) async {
    final response = await _client.post(
      ApiConfig.uri(ApiConfig.authLogin),
      headers: _headers(json: true),
      body: jsonEncode({'username': username, 'password': password}),
    );
    _ensureSuccess(response);

    final body = _decode(response) as Map<String, dynamic>;
    return (
      token: body['token'] as String,
      username: body['username'] as String? ?? username,
      isStaff: body['is_staff'] as bool? ?? false,
    );
  }

  /// Creates a new account.
  Future<void> register(
    String username,
    String password,
    String passwordConfirmation,
  ) async {
    final response = await _client.post(
      ApiConfig.uri(ApiConfig.authRegister),
      headers: _headers(json: true),
      body: jsonEncode({
        'username': username,
        'password1': password,
        'password2': passwordConfirmation,
      }),
    );
    _ensureSuccess(response);
  }

  Future<void> logout({required String token}) async {
    final response = await _client.post(
      ApiConfig.uri(ApiConfig.authLogout),
      headers: _headers(token: token),
    );
    _ensureSuccess(response);
  }

  /// Retrieves the signed-in user's profile.
  Future<Map<String, dynamic>> getProfile({required String token}) async {
    final response = await _client.get(
      ApiConfig.uri(ApiConfig.profile),
      headers: _headers(token: token),
    );

    _ensureSuccess(response);
    return _decode(response) as Map<String, dynamic>;
  }

  /// Updates the signed-in user's profile.
  Future<Map<String, dynamic>> updateProfile({
    required String token,
    String? username,
    String? email,
    String? location,
    String? bio,
  }) async {
    final payload = <String, dynamic>{
      if (username != null) 'username': username.trim(),
      if (email != null) 'email': email.trim(),
      if (location != null) 'location': location.trim(),
      if (bio != null) 'bio': bio.trim(),
    };

    final response = await _client.patch(
      ApiConfig.uri(ApiConfig.profile),
      headers: _headers(token: token, json: true),
      body: jsonEncode(payload),
    );

    _ensureSuccess(response);
    return _decode(response) as Map<String, dynamic>;
  }

  /// Changes the signed-in user's password.
  Future<void> changePassword({
    required String token,
    required String oldPassword,
    required String newPassword,
  }) async {
    final response = await _client.post(
      ApiConfig.uri(ApiConfig.changePassword),
      headers: _headers(token: token, json: true),
      body: jsonEncode({
        'old_password': oldPassword,
        'new_password': newPassword,
      }),
    );

    _ensureSuccess(response);
  }

  // Plant Catalog (PIC: Aisyah Zayyana Hanifah)

  Future<List<Plant>> getPlants({
    String? search,
    String? sunlight,
    String? watering,
    String? difficulty,
  }) async {
    final params = <String, String>{
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (sunlight != null && sunlight.isNotEmpty) 'sunlight': sunlight,
      if (watering != null && watering.isNotEmpty) 'watering': watering,
      if (difficulty != null && difficulty.isNotEmpty) 'difficulty': difficulty,
    };

    final response = await _client.get(
      ApiConfig.uri(ApiConfig.plants, params),
      headers: _headers(),
    );
    _ensureSuccess(response);

    return (_decode(response) as List<dynamic>)
        .map((item) => Plant.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Retrieves one plant by its ID.
  Future<Plant> getPlant(String id) async {
    final response = await _client.get(
      ApiConfig.uri(ApiConfig.plantDetail(id)),
      headers: _headers(),
    );
    _ensureSuccess(response);

    return Plant.fromJson(_decode(response) as Map<String, dynamic>);
  }

  /// Retrieves distinct light / watering / difficulty values for filter dropdowns.
  Future<PlantFilterOptions> getPlantOptions() async {
    final response = await _client.get(
      ApiConfig.uri(ApiConfig.plantOptions),
      headers: _headers(),
    );
    _ensureSuccess(response);

    return PlantFilterOptions.fromJson(
      _decode(response) as Map<String, dynamic>,
    );
  }

  /// Staff only. Creates a new plant in the catalog.
  Future<Plant> createPlant(
    PlantDraft draft, {
    required String token,
    XFile? image,
  }) async {
    if (image != null) {
      final request = http.MultipartRequest(
        'POST',
        ApiConfig.uri(ApiConfig.plants),
      )
        ..headers.addAll(_headers(token: token))
        ..fields.addAll(draft.toMultipartFields())
        ..files.add(
          http.MultipartFile.fromBytes(
            'image',
            await image.readAsBytes(),
            filename: image.name,
          ),
        );

      final streamed = await _client.send(request);
      final response = await http.Response.fromStream(streamed);
      _ensureSuccess(response);

      return Plant.fromJson(_decode(response) as Map<String, dynamic>);
    }

    final response = await _client.post(
      ApiConfig.uri(ApiConfig.plants),
      headers: _headers(token: token, json: true),
      body: jsonEncode(draft.toJson()),
    );
    _ensureSuccess(response);

    return Plant.fromJson(_decode(response) as Map<String, dynamic>);
  }

  /// Staff only. Fields left empty are cleared; the image is left untouched.
  Future<Plant> updatePlant(
    String id,
    PlantDraft draft, {
    required String token,
    XFile? image,
  }) async {
    if (image != null) {
      final request = http.MultipartRequest(
        'PATCH',
        ApiConfig.uri(ApiConfig.plantDetail(id)),
      )
        ..headers.addAll(_headers(token: token))
        ..fields.addAll(draft.toMultipartFields())
        ..files.add(
          http.MultipartFile.fromBytes(
            'image',
            await image.readAsBytes(),
            filename: image.name,
          ),
        );

      final streamed = await _client.send(request);
      final response = await http.Response.fromStream(streamed);
      _ensureSuccess(response);

      return Plant.fromJson(_decode(response) as Map<String, dynamic>);
    }

    final response = await _client.patch(
      ApiConfig.uri(ApiConfig.plantDetail(id)),
      headers: _headers(token: token, json: true),
      body: jsonEncode(draft.toJson()),
    );
    _ensureSuccess(response);

    return Plant.fromJson(_decode(response) as Map<String, dynamic>);
  }

  /// Staff only. Deletes a plant from the catalog.
  Future<void> deletePlant(String id, {required String token}) async {
    final response = await _client.delete(
      ApiConfig.uri(ApiConfig.plantDetail(id)),
      headers: _headers(token: token),
    );
    _ensureSuccess(response);
  }

  // My Garden (PIC: Kaysan Salman Ali Kusumah)

  /// Adds a catalog plant to the signed-in user's garden.
  ///
  /// Expects POST /api/my-garden/ with {"plant": "<uuid>"}.
  Future<void> addToGarden(String plantId, {required String token}) async {
    final response = await _client.post(
      ApiConfig.uri(ApiConfig.myGarden),
      headers: _headers(token: token, json: true),
      body: jsonEncode({'plant': plantId}),
    );
    _ensureSuccess(response);
  }

  // Plant Reviews (PIC: Leow Vincent Vintizel)

  Future<List<Review>> getReviews(String plantId) async {
    final response = await _client.get(
      ApiConfig.uri(ApiConfig.plantReviews(plantId)),
      headers: _headers(),
    );
    _ensureSuccess(response);

    return (_decode(response) as List<dynamic>)
        .map((item) => Review.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Review> createReview(
    String plantId,
    Review review, {
    required String token,
  }) async {
    final response = await _client.post(
      ApiConfig.uri(ApiConfig.plantReviews(plantId)),
      headers: _headers(token: token, json: true),
      body: jsonEncode(review.toJson()),
    );
    _ensureSuccess(response);

    return Review.fromJson(_decode(response) as Map<String, dynamic>);
  }

  Future<Review> updateReview(
    int id,
    Review review, {
    required String token,
  }) async {
    final response = await _client.patch(
      ApiConfig.uri(ApiConfig.reviewDetail(id)),
      headers: _headers(token: token, json: true),
      body: jsonEncode(review.toJson()),
    );
    _ensureSuccess(response);

    return Review.fromJson(_decode(response) as Map<String, dynamic>);
  }

  Future<void> deleteReview(int id, {required String token}) async {
    final response = await _client.delete(
      ApiConfig.uri(ApiConfig.reviewDetail(id)),
      headers: _headers(token: token),
    );
    _ensureSuccess(response);
  }

  // Plant Recommendation (PIC: Deodatus Kevin Sihaloho)

  Future<RecommendationOptions> getRecommendationOptions() async {
    final response = await _client.get(
      ApiConfig.uri(ApiConfig.recommendationOptions),
      headers: _headers(),
    );
    _ensureSuccess(response);

    return RecommendationOptions.fromJson(
      _decode(response) as Map<String, dynamic>,
    );
  }

  Future<List<RecommendationRequest>> getRecommendations({
    required String token,
    String? spaceType,
  }) async {
    final response = await _client.get(
      ApiConfig.uri(
        ApiConfig.recommendations,
        spaceType == null || spaceType.isEmpty
            ? null
            : {'space_type': spaceType},
      ),
      headers: _headers(token: token),
    );
    _ensureSuccess(response);

    return (_decode(response) as List<dynamic>)
        .map(
          (item) =>
              RecommendationRequest.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<RecommendationRequest> createRecommendation({
    required String token,
    required String locationName,
    required String spaceType,
    required String wateringFrequency,
    required String experienceLevel,
  }) async {
    final response = await _client.post(
      ApiConfig.uri(ApiConfig.recommendations),
      headers: _headers(token: token, json: true),
      body: jsonEncode({
        'location_name': locationName.trim(),
        'space_type': spaceType,
        'watering_frequency': wateringFrequency,
        'experience_level': experienceLevel,
      }),
    );
    _ensureSuccess(response);

    return RecommendationRequest.fromJson(
      _decode(response) as Map<String, dynamic>,
    );
  }

  Future<RecommendationRequest> getRecommendationDetail(
    String id, {
    required String token,
  }) async {
    final response = await _client.get(
      ApiConfig.uri(ApiConfig.recommendationDetail(id)),
      headers: _headers(token: token),
    );
    _ensureSuccess(response);

    return RecommendationRequest.fromJson(
      _decode(response) as Map<String, dynamic>,
    );
  }

  Future<RecommendationRequest> updateRecommendation(
    String id, {
    required String token,
    String? locationName,
    String? spaceType,
    String? wateringFrequency,
    String? experienceLevel,
  }) async {
    final payload = <String, dynamic>{
      if (locationName != null) 'location_name': locationName.trim(),
      if (spaceType != null) 'space_type': spaceType,
      if (wateringFrequency != null) 'watering_frequency': wateringFrequency,
      if (experienceLevel != null) 'experience_level': experienceLevel,
    };

    final response = await _client.patch(
      ApiConfig.uri(ApiConfig.recommendationDetail(id)),
      headers: _headers(token: token, json: true),
      body: jsonEncode(payload),
    );
    _ensureSuccess(response);

    return RecommendationRequest.fromJson(
      _decode(response) as Map<String, dynamic>,
    );
  }

  Future<void> deleteRecommendation(String id, {required String token}) async {
    final response = await _client.delete(
      ApiConfig.uri(ApiConfig.recommendationDetail(id)),
      headers: _headers(token: token),
    );
    _ensureSuccess(response);
  }

  Future<RecommendationPlantsResponse> getRecommendationPlants(
    String id, {
    required String token,
    String? sunlight,
    String? difficulty,
  }) async {
    final params = <String, dynamic>{
      if (sunlight != null && sunlight.isNotEmpty) 'sunlight': sunlight,
      if (difficulty != null && difficulty.isNotEmpty) 'difficulty': difficulty,
    };

    final response = await _client.get(
      ApiConfig.uri(
        ApiConfig.recommendationPlants(id),
        params.isEmpty ? null : params,
      ),
      headers: _headers(token: token),
    );
    _ensureSuccess(response);

    return RecommendationPlantsResponse.fromJson(
      _decode(response) as Map<String, dynamic>,
    );
  }

  // My Garden & Care Log (PIC: Kaysan Salman Ali Kusumah)

  Future<List<GardenPlant>> getGardenPlants({
    required String token,
    String? zone,
  }) async {
    final response = await _client.get(
      ApiConfig.uri(
        ApiConfig.myGarden,
        zone == null || zone.isEmpty ? null : {'zone': zone},
      ),
      headers: _headers(token: token),
    );
    _ensureSuccess(response);

    return (_decode(response) as List<dynamic>)
        .map((item) => GardenPlant.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<GardenPlant> addGardenPlant({
    required String token,
    required String plantId,
    String nickname = '',
    String notes = '',
    int? wateringIntervalDays,
    bool? isOutdoor,
    String? zone,
  }) async {
    final payload = <String, dynamic>{
      'plant_id': plantId,
      'nickname': nickname.trim(),
      'notes': notes.trim(),
      'watering_interval_days': ?wateringIntervalDays,
      'is_outdoor': ?isOutdoor,
      'zone': ?zone,
    };
    final response = await _client.post(
      ApiConfig.uri(ApiConfig.myGarden),
      headers: _headers(token: token, json: true),
      body: jsonEncode(payload),
    );
    _ensureSuccess(response);

    return GardenPlant.fromJson(_decode(response) as Map<String, dynamic>);
  }

  Future<GardenPlant> updateGardenPlant(
    int id, {
    required String token,
    String? nickname,
    String? notes,
    int? wateringIntervalDays,
    bool? isOutdoor,
    String? zone,
  }) async {
    final payload = <String, dynamic>{
      if (nickname != null) 'nickname': nickname.trim(),
      if (notes != null) 'notes': notes.trim(),
      'watering_interval_days': ?wateringIntervalDays,
      'is_outdoor': ?isOutdoor,
      'zone': ?zone,
    };

    final response = await _client.patch(
      ApiConfig.uri(ApiConfig.myGardenDetail(id)),
      headers: _headers(token: token, json: true),
      body: jsonEncode(payload),
    );
    _ensureSuccess(response);

    return GardenPlant.fromJson(_decode(response) as Map<String, dynamic>);
  }

  /// Menyiram semua tanaman di satu zona secara massal (`POST /api/my-garden/water-zone/`).
  Future<BulkWaterZoneResponse> bulkWaterZone({
    required String token,
    required String zone,
    bool skipAlreadyWateredToday = false,
  }) async {
    final response = await _client.post(
      ApiConfig.uri(ApiConfig.myGardenWaterZone),
      headers: _headers(token: token, json: true),
      body: jsonEncode({
        'zone': zone,
        'skip_already_watered_today': skipAlreadyWateredToday,
      }),
    );
    _ensureSuccess(response);

    return BulkWaterZoneResponse.fromJson(
      _decode(response) as Map<String, dynamic>,
    );
  }

  /// Mengambil ringkasan cuaca & pengingat penyiraman adaptif.
  Future<GardenRemindersResponse> getGardenReminders({
    required String token,
  }) async {
    final response = await _client.get(
      ApiConfig.uri(ApiConfig.myGardenReminders),
      headers: _headers(token: token),
    );
    _ensureSuccess(response);

    final decoded = _decode(response);
    if (decoded is! Map<String, dynamic>) {
      return const GardenRemindersResponse();
    }
    return GardenRemindersResponse.fromJson(decoded);
  }

  Future<void> removeGardenPlant(int id, {required String token}) async {
    final response = await _client.delete(
      ApiConfig.uri(ApiConfig.myGardenDetail(id)),
      headers: _headers(token: token),
    );
    _ensureSuccess(response);
  }

  Future<List<CareActivity>> getCareLogs({
    required String token,
    int? gardenPlantId,
  }) async {
    final response = await _client.get(
      ApiConfig.uri(
        ApiConfig.careLogs,
        gardenPlantId == null ? null : {'garden_plant': gardenPlantId},
      ),
      headers: _headers(token: token),
    );
    _ensureSuccess(response);

    return (_decode(response) as List<dynamic>)
        .map((item) => CareActivity.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<CareActivity> createCareLog({
    required String token,
    required int gardenPlantId,
    required String activityType,
    required DateTime activityDate,
    String notes = '',
    Uint8List? photoBytes,
    String? photoFilename,
  }) async {
    if (photoBytes != null && photoBytes.isNotEmpty) {
      final request = http.MultipartRequest(
        'POST',
        ApiConfig.uri(ApiConfig.careLogs),
      )
        ..headers.addAll(_headers(token: token))
        ..fields['garden_plant'] = gardenPlantId.toString()
        ..fields['activity_type'] = activityType
        ..fields['activity_date'] = activityDate.toUtc().toIso8601String()
        ..fields['notes'] = notes.trim()
        ..files.add(
          http.MultipartFile.fromBytes(
            'photo',
            photoBytes,
            filename: photoFilename ?? 'growth_photo.jpg',
          ),
        );
      final streamed = await _client.send(request);
      final response = await http.Response.fromStream(streamed);
      _ensureSuccess(response);
      return CareActivity.fromJson(_decode(response) as Map<String, dynamic>);
    }

    final response = await _client.post(
      ApiConfig.uri(ApiConfig.careLogs),
      headers: _headers(token: token, json: true),
      body: jsonEncode({
        'garden_plant': gardenPlantId,
        'activity_type': activityType,
        'activity_date': activityDate.toUtc().toIso8601String(),
        'notes': notes.trim(),
      }),
    );
    _ensureSuccess(response);

    return CareActivity.fromJson(_decode(response) as Map<String, dynamic>);
  }

  /// Mengambil galeri pertumbuhan foto (Before–After) untuk satu tanaman.
  Future<GrowthJournalResponse> getGrowthJournal(
    int gardenPlantId, {
    required String token,
  }) async {
    final response = await _client.get(
      ApiConfig.uri(ApiConfig.careLogGrowth(gardenPlantId)),
      headers: _headers(token: token),
    );
    _ensureSuccess(response);

    return GrowthJournalResponse.fromJson(
      _decode(response) as Map<String, dynamic>,
    );
  }

  Future<CareActivity> updateCareLog(
    int id, {
    required String token,
    int? gardenPlantId,
    String? activityType,
    DateTime? activityDate,
    String? notes,
  }) async {
    final payload = <String, dynamic>{
      if (gardenPlantId != null) 'garden_plant': gardenPlantId,
      if (activityType != null) 'activity_type': activityType,
      if (activityDate != null)
        'activity_date': activityDate.toUtc().toIso8601String(),
      if (notes != null) 'notes': notes.trim(),
    };

    final response = await _client.patch(
      ApiConfig.uri(ApiConfig.careLogDetail(id)),
      headers: _headers(token: token, json: true),
      body: jsonEncode(payload),
    );
    _ensureSuccess(response);

    return CareActivity.fromJson(_decode(response) as Map<String, dynamic>);
  }

  Future<void> deleteCareLog(int id, {required String token}) async {
    final response = await _client.delete(
      ApiConfig.uri(ApiConfig.careLogDetail(id)),
      headers: _headers(token: token),
    );
    _ensureSuccess(response);
  }

  Map<String, String> _headers({String? token, bool json = false}) {
    return {
      'Accept': 'application/json',
      if (json) 'Content-Type': 'application/json; charset=UTF-8',
      if (token != null) 'Authorization': 'Token $token',
    };
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    throw ApiException(response.statusCode, utf8.decode(response.bodyBytes));
  }

  dynamic _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    return jsonDecode(utf8.decode(response.bodyBytes));
  }
}
