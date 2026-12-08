import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';
import '../models/plant.dart';
import '../widgets/catalog_style.dart';
import '../widgets/catalog_widgets.dart';
import '../widgets/plant_card.dart';
import 'plant_detail_page.dart';
import 'plant_form_page.dart';

/// The Plant Catalog tab: search, filters and the list of plants.
class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  List<Plant> _plants = const [];
  PlantFilterOptions _options = const PlantFilterOptions();

  bool _loading = true;
  bool _failed = false;
  bool _filtersOpen = false;

  String _sunlight = '';
  String _watering = '';
  String _difficulty = '';

  // Only the newest request may update the screen.
  int _requestId = 0;

  bool get _hasFilters =>
      _sunlight.isNotEmpty ||
      _watering.isNotEmpty ||
      _difficulty.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _loadOptions();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadOptions() async {
    try {
      final options =
          await context.read<ApiClient>().getPlantOptions();

      if (mounted) {
        setState(() => _options = options);
      }
    } on Object {
      // Filters simply stay empty; the list still works.
    }
  }

  /// Loads plants for the current search and filters.
  /// [quiet] keeps the current list on screen instead of showing a spinner.
  Future<void> _load({bool quiet = false}) async {
    final requestId = ++_requestId;

    if (!quiet) {
      setState(() {
        _loading = true;
        _failed = false;
      });
    }

    try {
      final plants = await context.read<ApiClient>().getPlants(
            search: _searchController.text,
            sunlight: _sunlight,
            watering: _watering,
            difficulty: _difficulty,
          );

      if (!mounted || requestId != _requestId) return;

      setState(() {
        _plants = plants;
        _loading = false;
        _failed = false;
      });
    } on Object {
      if (!mounted || requestId != _requestId) return;

      setState(() {
        _loading = false;
        _failed = !quiet || _plants.isEmpty;
      });
    }
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 400),
      _load,
    );
  }

  void _resetFilters() {
    setState(() {
      _sunlight = '';
      _watering = '';
      _difficulty = '';
    });

    _load();
  }

  /// Opens the selected plant detail page.
  Future<void> _openDetail(Plant plant) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => PlantDetailPage(plant: plant),
      ),
    );

    // Refresh the catalog when returning from the detail page.
    if (mounted) {
      _load(quiet: true);
    }
  }

  Future<void> _addPlant() async {
    final created = await Navigator.push<Plant>(
      context,
      MaterialPageRoute(
        builder: (_) => const PlantFormPage(),
      ),
    );

    if (!mounted || created == null) return;

    await _load(quiet: true);

    if (mounted) {
      _openDetail(created);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isStaff = context.watch<AuthState>().isStaff;

    return RefreshIndicator(
      onRefresh: () async {
        await _loadOptions();
        await _load(quiet: true);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          _buildHero(isStaff),
          _buildSearchRow(),
          if (_filtersOpen) _buildFilters(),
          _buildResults(),
        ],
      ),
    );
  }

  Widget _buildHero(bool isStaff) {
    return Container(
      width: double.infinity,
      color: CatalogColors.hero,
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Eyebrow('The GrowMatch plant library'),
          const SizedBox(height: 20),
          Text(
            'Grow what',
            style: CatalogText.display(50),
          ),
          Text(
            'fits your life.',
            style: CatalogText.display(
              50,
              color: GrowMatchColors.accentBase,
              italic: true,
            ),
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(
              'Match your space, light, and care routine with something worth growing.',
              style: CatalogText.body(16, height: 1.55),
            ),
          ),
          if (isStaff) ...[
            const SizedBox(height: 24),
            PinkButton(
              label: 'Add plant',
              icon: Icons.add_rounded,
              expanded: false,
              onPressed: _addPlant,
            ),
          ],
        ],
      ),
    );
  }

  /// Search field and filter button.
  Widget _buildSearchRow() {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.5, 0.5],
          colors: [
            CatalogColors.hero,
            GrowMatchColors.paper,
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFFBFAEE),
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1406351B),
                blurRadius: 24,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _load(),
                  style: CatalogText.body(
                    16,
                    color: GrowMatchColors.ink,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search plants by name...',
                    hintStyle: CatalogText.body(
                      16,
                      color: const Color(0xFF8FA096),
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: GrowMatchColors.primaryBase,
                    ),
                    fillColor: CatalogColors.card,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: CatalogColors.inputBorder,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: CatalogColors.inputBorder,
                      ),
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 18),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: _filtersOpen ? 'Hide filters' : 'Show filters',
                child: Material(
                  color: GrowMatchColors.accentBase,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      setState(() {
                        _filtersOpen = !_filtersOpen;
                      });
                    },
                    child: SizedBox(
                      width: 60,
                      height: 60,
                      child: Icon(
                        _hasFilters
                            ? Icons.filter_alt_rounded
                            : Icons.tune_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Filter controls for sunlight, watering, and difficulty.
  Widget _buildFilters() {
    Widget field(String label, Widget select) {
      return Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: CatalogText.body(
                14,
                color: GrowMatchColors.ink,
                weight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            select,
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
      decoration: BoxDecoration(
        color: CatalogColors.panel,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: CatalogColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filters',
                style: CatalogText.body(
                  17,
                  color: GrowMatchColors.ink,
                  weight: FontWeight.w700,
                ),
              ),
              TextButton(
                onPressed: _hasFilters ? _resetFilters : null,
                style: TextButton.styleFrom(
                  foregroundColor: GrowMatchColors.accentBase,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(48, 32),
                ),
                child: const Text(
                  'Reset',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          field(
            'Light',
            SelectField(
              value: _sunlight,
              hint: 'All light levels',
              allowEmptyLabel: 'All light levels',
              options: _options.sunlight,
              onChanged: (value) {
                setState(() => _sunlight = value);
                _load();
              },
            ),
          ),
          field(
            'Watering',
            SelectField(
              value: _watering,
              hint: 'All watering needs',
              allowEmptyLabel: 'All watering needs',
              options: _options.watering,
              onChanged: (value) {
                setState(() => _watering = value);
                _load();
              },
            ),
          ),
          field(
            'Difficulty',
            SelectField(
              value: _difficulty,
              hint: 'All difficulty levels',
              allowEmptyLabel: 'All difficulty levels',
              options: _options.difficulty,
              onChanged: (value) {
                setState(() => _difficulty = value);
                _load();
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Displays loading, error, empty, or plant list states.
  Widget _buildResults() {
    final Widget body;

    if (_loading && _plants.isEmpty) {
      body = const Padding(
        padding: EdgeInsets.symmetric(vertical: 80),
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    } else if (_failed) {
      body = _Message(
        icon: Icons.cloud_off_rounded,
        title: "Couldn't load the catalog.",
        action: 'Try again',
        onAction: _load,
      );
    } else if (_plants.isEmpty) {
      body = _Message(
        icon: Icons.search_off_rounded,
        title: 'No plants found.',
        action: _hasFilters || _searchController.text.isNotEmpty
            ? 'Clear filters'
            : null,
        onAction: () {
          _searchController.clear();
          _resetFilters();
        },
      );
    } else {
      body = Column(
        children: [
          for (var i = 0; i < _plants.length; i++)
            PlantCard(
              plant: _plants[i],
              index: i,
              onTap: () => _openDetail(_plants[i]),
            ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${_plants.length}',
                        style: CatalogText.body(
                          22,
                          color: GrowMatchColors.ink,
                          weight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(
                        text: _plants.length == 1
                            ? ' plant to explore'
                            : ' plants to explore',
                        style: CatalogText.body(15),
                      ),
                    ],
                  ),
                ),
                Text(
                  'Browse and find your match',
                  style: CatalogText.body(13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          body,
        ],
      ),
    );
  }
}

/// Displays an informational message for loading errors or empty results.
class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    this.action,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 40,
              color: GrowMatchColors.primary40,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: CatalogText.display(24),
            ),
            if (action != null) ...[
              const SizedBox(height: 12),
              TextButton(
                onPressed: onAction,
                child: Text(
                  action!,
                  style: const TextStyle(
                    color: GrowMatchColors.accentBase,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
