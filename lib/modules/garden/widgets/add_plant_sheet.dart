import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';
import '../../catalog/models/plant.dart';
import '../models/garden_models.dart';

/// Membuka modal pencarian cepat untuk menambahkan tanaman ke My Garden.
Future<GardenPlant?> showAddPlantSheet(
  BuildContext context, {
  required Set<String> existingPlantIds,
  VoidCallback? onBrowseCatalog,
}) {
  return showModalBottomSheet<GardenPlant>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => AddPlantSheet(
      existingPlantIds: existingPlantIds,
      onBrowseCatalog: onBrowseCatalog,
    ),
  );
}

/// Bottom sheet pencarian cepat katalog untuk langsung menambah tanaman ke My Garden.
class AddPlantSheet extends StatefulWidget {
  const AddPlantSheet({
    required this.existingPlantIds,
    this.onBrowseCatalog,
    super.key,
  });

  final Set<String> existingPlantIds;
  final VoidCallback? onBrowseCatalog;

  @override
  State<AddPlantSheet> createState() => _AddPlantSheetState();
}

class _AddPlantSheetState extends State<AddPlantSheet> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  List<Plant> _results = const [];
  bool _isLoading = true;
  String? _addingPlantId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _searchPlants('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 280), () {
      if (mounted) _searchPlants(value);
    });
  }

  Future<void> _searchPlants(String query) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final plants = await context.read<ApiClient>().getPlants(
        search: query.trim(),
      );
      if (!mounted) return;
      setState(() => _results = plants);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.readableMessage);
    } on Exception {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load catalog plants. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _addPlant(Plant plant) async {
    if (_addingPlantId != null) return;
    final token = context.read<AuthState>().token;
    if (token == null) return;

    setState(() {
      _addingPlantId = plant.id;
      _error = null;
    });

    try {
      final created = await context.read<ApiClient>().addGardenPlant(
        token: token,
        plantId: plant.id,
      );
      if (!mounted) return;
      Navigator.pop<GardenPlant>(context, created);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.readableMessage);
    } on Exception {
      if (!mounted) return;
      setState(() => _error = 'Failed to add plant to My Garden.');
    } finally {
      if (mounted) {
        setState(() => _addingPlantId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.82,
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      decoration: const BoxDecoration(
        color: GrowMatchColors.paper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: GrowMatchColors.primary30,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Add to My Garden',
                style: TextStyle(
                  fontFamily: GrowMatchTheme.headingFont,
                  fontSize: 26,
                  color: GrowMatchColors.primaryBase,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
                tooltip: 'Close',
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _searchController,
            onChanged: _onQueryChanged,
            onSubmitted: _searchPlants,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search plants by name...',
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: GrowMatchColors.primary50,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();
                        _searchPlants('');
                      },
                      icon: const Icon(Icons.clear_rounded, size: 18),
                    )
                  : null,
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: GrowMatchColors.accent10,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: GrowMatchColors.accent20),
              ),
              child: Text(
                _error!,
                style: const TextStyle(
                  fontFamily: GrowMatchTheme.bodyFont,
                  fontSize: 12,
                  color: GrowMatchColors.accent80,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Flexible(child: _buildResultsList()),
          if (widget.onBrowseCatalog != null) ...[
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  widget.onBrowseCatalog!();
                },
                child: const Text(
                  'Browse full Plant Catalog →',
                  style: TextStyle(
                    fontFamily: GrowMatchTheme.bodyFont,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: GrowMatchColors.primaryBase,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResultsList() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 36),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_results.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 36),
        child: Center(
          child: Text(
            'No plants found. Try another search.',
            style: TextStyle(
              fontFamily: GrowMatchTheme.bodyFont,
              fontSize: 13,
              color: GrowMatchColors.primary50,
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      itemCount: _results.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final plant = _results[index];
        final alreadyInGarden = widget.existingPlantIds.contains(plant.id);
        final isAdding = _addingPlantId == plant.id;

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: GrowMatchColors.primary20),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 52,
                  height: 52,
                  child: plant.imageUrl.isNotEmpty
                      ? Image.network(
                          plant.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const _MiniFallback(),
                        )
                      : const _MiniFallback(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plant.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: GrowMatchTheme.bodyFont,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: GrowMatchColors.primaryBase,
                      ),
                    ),
                    if (plant.scientificName.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        plant.scientificName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: GrowMatchTheme.headingFont,
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                          color: GrowMatchColors.primary50,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              if (alreadyInGarden)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: GrowMatchColors.secondary10,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'In Garden ✓',
                    style: TextStyle(
                      fontFamily: GrowMatchTheme.bodyFont,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: GrowMatchColors.primary50,
                    ),
                  ),
                )
              else
                FilledButton(
                  onPressed: isAdding ? null : () => _addPlant(plant),
                  style: FilledButton.styleFrom(
                    backgroundColor: GrowMatchColors.accentBase,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: const TextStyle(
                      fontFamily: GrowMatchTheme.bodyFont,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: isAdding
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('+ Add'),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _MiniFallback extends StatelessWidget {
  const _MiniFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: GrowMatchColors.secondary10,
      child: const Center(
        child: Icon(
          Icons.local_florist_outlined,
          size: 22,
          color: GrowMatchColors.primary40,
        ),
      ),
    );
  }
}
