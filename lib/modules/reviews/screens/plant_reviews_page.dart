import 'package:material_ui/material_ui.dart';

import '../../catalog/models/plant.dart';
import '../widgets/plant_reviews_section.dart';

class PlantReviewsPage extends StatelessWidget {
  const PlantReviewsPage({required this.plant, super.key});

  final Plant plant;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(plant.name)),
      body: SingleChildScrollView(
        child: PlantReviewsSection(plantId: plant.id),
      ),
    );
  }
}
