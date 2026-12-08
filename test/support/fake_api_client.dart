import 'package:growmatch_mobile/modules/catalog/models/plant.dart';
import 'package:growmatch_mobile/modules/reviews/models/review.dart';
import 'package:growmatch_mobile/services/api_client.dart';

/// An [ApiClient] that never touches the network, for widget tests.
class FakeApiClient extends ApiClient {
  FakeApiClient({this.plants = const []});

  final List<Plant> plants;

  /// Every catalog query the screen made, newest last.
  final List<Map<String, String>> plantQueries = [];

  @override
  Future<List<Plant>> getPlants({
    String? search,
    String? sunlight,
    String? watering,
    String? difficulty,
  }) async {
    plantQueries.add({
      'search': search ?? '',
      'sunlight': sunlight ?? '',
      'watering': watering ?? '',
      'difficulty': difficulty ?? '',
    });
    final term = (search ?? '').trim().toLowerCase();
    return plants
        .where((p) => term.isEmpty || p.name.toLowerCase().contains(term))
        .toList();
  }

  @override
  Future<PlantFilterOptions> getPlantOptions() async =>
      const PlantFilterOptions(
        sunlight: ['Bright, indirect', 'Filtered light'],
        watering: ['Moderate'],
        difficulty: ['Easy'],
      );

  @override
  Future<List<Review>> getReviews(String plantId) async => const [];
}
