import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';
import '../../../widgets/auth_guard.dart';
import '../../reviews/widgets/plant_reviews_section.dart';
import '../models/plant.dart';
import '../widgets/catalog_style.dart';
import '../widgets/catalog_widgets.dart';
import 'plant_delete_page.dart';
import 'plant_form_page.dart';

/// One plant: profile, care guide and community reviews.
class PlantDetailPage extends StatefulWidget {
  const PlantDetailPage({required this.plant, super.key});

  /// Shown immediately; the page then refreshes it from the server.
  final Plant plant;

  @override
  State<PlantDetailPage> createState() => _PlantDetailPageState();
}

class _PlantDetailPageState extends State<PlantDetailPage> {
  late Plant _plant = widget.plant;
  bool _addingToGarden = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      final fresh = await context.read<ApiClient>().getPlant(widget.plant.id);
      if (mounted) setState(() => _plant = fresh);
    } on Object {
      // Keep showing what we already have.
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _addToGarden() async {
    if (!await ensureLoggedIn(context) || !mounted) return;

    final auth = context.read<AuthState>();
    final token = auth.token;
    if (token == null) return;

    setState(() => _addingToGarden = true);

    try {
      await context.read<ApiClient>().addGardenPlant(
        token: token,
        plantId: _plant.id,
      );

      if (mounted) {
        _toast('${_plant.name} was added to My Garden.');
      }
    } on ApiException catch (e) {
      if (!mounted) return;

      if (e.statusCode == 401) {
        await auth.logout();
        if (mounted) _toast('Please log in again.');
      } else if (e.statusCode == 404 || e.statusCode == 405) {
        _toast('My Garden is not available on the server yet.');
      } else if (e.statusCode == 409) {
        _toast('${_plant.name} is already in My Garden.');
      } else {
        _toast(e.readableMessage);
      }
    } on Exception {
      if (mounted) {
        _toast('Could not reach the server. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() => _addingToGarden = false);
      }
    }
  }

  Future<void> _edit() async {
    final updated = await Navigator.push<Plant>(
      context,
      MaterialPageRoute(builder: (_) => PlantFormPage(plant: _plant)),
    );
    if (!mounted || updated == null) return;
    setState(() => _plant = updated);
  }

  Future<void> _delete() async {
    final deleted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => PlantDeletePage(plant: _plant)),
    );
    if (!mounted || deleted != true) return;
    final name = _plant.name;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$name was removed from the catalog.')));
  }

  @override
  Widget build(BuildContext context) {
    final isStaff = context.watch<AuthState>().isStaff;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Plant Detail'),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.only(top: 16),
          children: [
            _buildProfile(isStaff),
            if (_hasCareDetails) _buildCareGuide(),
            const SizedBox(height: 24),
            PlantReviewsSection(plantId: _plant.id),
          ],
        ),
      ),
    );
  }

  Widget _buildProfile(bool isStaff) {
    final plant = _plant;

    return Column(
      children: [
        Align(
          alignment: Alignment.topCenter,
          heightFactor: 0.92,
          child: _buildPicture(plant),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
          decoration: BoxDecoration(
            color: CatalogColors.card,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: CatalogColors.divider),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1206351B),
                blurRadius: 28,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Eyebrow('Plant profile'),
              const SizedBox(height: 14),
              Text(plant.name, style: CatalogText.display(46)),
              if (plant.scientificName.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  plant.scientificName,
                  style: CatalogText.display(
                    17,
                    color: CatalogColors.muted,
                    italic: true,
                  ).copyWith(letterSpacing: 0),
                ),
              ],
              if (plant.description.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(
                  plant.description,
                  style: CatalogText.body(16, height: 1.6),
                ),
              ],
              const SizedBox(height: 20),
              _buildFacts(plant),
              const SizedBox(height: 20),
              PinkButton(
                label: 'Add to My Garden',
                icon: Icons.add_rounded,
                busy: _addingToGarden,
                onPressed: _addToGarden,
              ),
              if (isStaff) ...[
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: _edit,
                      child: Text(
                        'Edit plant',
                        style: CatalogText.body(14).copyWith(decoration: TextDecoration.underline),
                      ),
                    ),
                    Text('·', style: CatalogText.body(14)),
                    TextButton(
                      onPressed: _delete,
                      child: Text(
                        'Delete',
                        style: CatalogText.body(14, color: GrowMatchColors.accentBase)
                            .copyWith(decoration: TextDecoration.underline),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPicture(Plant plant) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: 440,
        child: Stack(
          children: [
            Positioned(
              left: 14,
              right: -2,
              top: 14,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: GrowMatchColors.secondary20,
                  borderRadius: BorderRadius.circular(34),
                ),
              ),
            ),
            Positioned.fill(
              right: 8,
              bottom: 10,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(34),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PlantImage(url: plant.imageUrl),
                    if (plant.scientificName.isNotEmpty)
                      Positioned(
                        left: 10,
                        bottom: 70,
                        child: RotatedBox(
                          quarterTurns: 3,
                          child: Text(
                            plant.scientificName,
                            style: CatalogText.body(
                              11,
                              color: const Color(0xB3FFFFFF),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFacts(Plant plant) {
    final facts = <(IconData, String, String)>[
      if (plant.sunlight.isNotEmpty)
        (Icons.wb_sunny_outlined, 'Light', plant.sunlight),
      if (plant.watering.isNotEmpty)
        (Icons.water_drop_outlined, 'Watering', plant.watering),
      if (plant.difficulty.isNotEmpty)
        (Icons.spa_outlined, 'Difficulty', plant.difficulty),
    ];

    if (facts.isEmpty) return const SizedBox.shrink();

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < facts.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: _FactTile(
                icon: facts[i].$1,
                label: facts[i].$2,
                value: facts[i].$3,
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<(String, String)> get _careRows => [
        if (_plant.soil.isNotEmpty)
          ('Soil', _plant.soil.join(', ')),
        if (_plant.wateringInterval.isNotEmpty)
          ('Watering interval', _plant.wateringInterval),
        if (_plant.propagation.isNotEmpty)
          ('Propagation', _plant.propagation.join(', ')),
        if (_plant.pruningMonth.isNotEmpty)
          ('Pruning months', _plant.pruningMonth.join(', ')),
        if (_plant.growthRate.isNotEmpty)
          ('Growth rate', _plant.growthRate),
        if (_plant.maintenance.isNotEmpty)
          ('Maintenance', _plant.maintenance),
      ];

  bool get _hasCareDetails => _careRows.isNotEmpty;

  Widget _buildCareGuide() {
    final rows = _careRows;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
      decoration: BoxDecoration(
        color: CatalogColors.careDark,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Eyebrow('Care guide', color: CatalogColors.lime),
          const SizedBox(height: 14),
          Text(
            'Keep it thriving',
            style: CatalogText.display(38, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            'Simple details for a confident care routine.',
            style: CatalogText.body(
              15,
              color: const Color(0xCCFFFFFF),
            ),
          ),
          const SizedBox(height: 22),
          for (final row in rows) ...[
            const Divider(
              height: 1,
              color: Color(0x24FFFFFF),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.$1.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: GrowMatchTheme.subheadingFont,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                      color: CatalogColors.lime,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    row.$2,
                    style: CatalogText.body(
                      16,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FactTile extends StatelessWidget {
  const _FactTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFFEF8),
            Color(0xFFEDF3E8),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: CatalogColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: GrowMatchColors.secondary20,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              size: 18,
              color: GrowMatchColors.primaryBase,
            ),
          ),
          const SizedBox(height: 14),
          Text(label, style: CatalogText.body(11)),
          const SizedBox(height: 2),
          Text(
            value,
            style: CatalogText.body(
              13,
              color: GrowMatchColors.ink,
              weight: FontWeight.w700,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
