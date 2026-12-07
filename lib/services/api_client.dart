import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../modules/catalog/models/plant.dart';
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

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// HTTP client for the GrowMatch Django REST Framework backend.
class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  // Accounts (PIC: Muhammad Nararya Ardhana)

  Future<({String token, String username})> obtainToken(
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

  // Plant Catalog (PIC: Aisyah Zayyana Hanifah)

  Future<List<Plant>> getPlants({String? search}) async {
    final response = await _client.get(
      ApiConfig.uri(
        ApiConfig.plants,
        search == null || search.isEmpty ? null : {'search': search},
      ),
      headers: _headers(),
    );
    _ensureSuccess(response);

    return (_decode(response) as List<dynamic>)
        .map((item) => Plant.fromJson(item as Map<String, dynamic>))
        .toList();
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
      'space_type': ?spaceType,
      'watering_frequency': ?wateringFrequency,
      'experience_level': ?experienceLevel,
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

  Future<void> deleteRecommendation(
    String id, {
    required String token,
  }) async {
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
