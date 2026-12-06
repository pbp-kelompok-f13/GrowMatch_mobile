import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../../../config/api_config.dart';
import '../models/plant.dart';

/// Pemanggilan asinkron ke web service Django untuk modul Plant Catalog.
class PlantService {
  PlantService(this._request);

  final CookieRequest _request;

  Future<List<Plant>> fetchPlants({
    String search = '',
    String? sunlight,
    String? watering,
    String? difficulty,
  }) async {
    final params = <String, String>{
      if (search.trim().isNotEmpty) 'search': search.trim(),
      if (sunlight != null && sunlight.isNotEmpty) 'sunlight': sunlight,
      if (watering != null && watering.isNotEmpty) 'watering': watering,
      if (difficulty != null && difficulty.isNotEmpty) 'difficulty': difficulty,
    };
    final response = await _request.get(
      ApiConfig.uri(ApiConfig.plants, params).toString(),
    );
    if (response is! List) {
      throw const FormatException('Respons katalog tidak valid');
    }
    return response
        .map((item) => Plant.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Plant> fetchPlant(String id) async {
    final response = await _request.get(ApiConfig.url(ApiConfig.plantDetail(id)));
    if (response is! Map<String, dynamic> || response['id'] == null) {
      throw const FormatException('Respons detail tanaman tidak valid');
    }
    return Plant.fromJson(response);
  }

  Future<PlantFilterOptions> fetchOptions() async {
    final response = await _request.get(ApiConfig.url(ApiConfig.plantOptions));
    if (response is! Map<String, dynamic>) {
      throw const FormatException('Respons opsi filter tidak valid');
    }
    return PlantFilterOptions.fromJson(response);
  }
}
