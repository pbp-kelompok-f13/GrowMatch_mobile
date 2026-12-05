import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../services/api_client.dart';
import '../../catalog/models/plant.dart';
import 'plant_reviews_page.dart';

/// Placeholder plant list until the catalog links to reviews.
class ReviewsPage extends StatelessWidget {
  const ReviewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plant Reviews')),
      body: FutureBuilder<List<Plant>>(
        future: context.read<ApiClient>().getPlants(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Couldn't load plants."));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            children: [
              for (final plant in snapshot.data!)
                ListTile(
                  title: Text(plant.name),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PlantReviewsPage(plant: plant),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
