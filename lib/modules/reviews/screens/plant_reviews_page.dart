import 'package:material_ui/material_ui.dart';

import '../../catalog/models/plant.dart';
import '../widgets/plant_reviews_section.dart';

class PlantReviewsPage extends StatefulWidget {
  const PlantReviewsPage({required this.plant, super.key});

  final Plant plant;

  @override
  State<PlantReviewsPage> createState() => _PlantReviewsPageState();
}

class _PlantReviewsPageState extends State<PlantReviewsPage> {
  // Lets pull to refresh call the section's refresh().
  final _sectionKey = GlobalKey<PlantReviewsSectionState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.plant.name)),
      body: RefreshIndicator(
        onRefresh: () => _sectionKey.currentState!.refresh(),
        child: SingleChildScrollView(
          // Allow pulling even when the content is shorter than the screen.
          physics: const AlwaysScrollableScrollPhysics(),
          child: PlantReviewsSection(
            key: _sectionKey,
            plantId: widget.plant.id,
          ),
        ),
      ),
    );
  }
}
