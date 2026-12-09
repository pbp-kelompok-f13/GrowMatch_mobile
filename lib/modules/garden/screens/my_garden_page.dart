import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';
import '../../../widgets/auth_guard.dart';
import '../models/garden_care_status.dart';
import '../models/garden_models.dart';
import '../widgets/add_plant_sheet.dart';
import '../widgets/care_log_filters.dart';
import '../widgets/garden_empty_state.dart';
import '../widgets/garden_hero_header.dart';
import '../widgets/garden_plant_card.dart';
import '../widgets/garden_summary_strip.dart';
import '../widgets/garden_weather_banner.dart';
import '../widgets/garden_zone_bar.dart';
import 'care_log_form_page.dart';
import 'edit_plant_page.dart';
import 'garden_plant_detail_page.dart';

/// Halaman utama tab Garden (`01` My Plants, `02` Care Log, `07`–`08` Empty States).
class MyGardenPage extends StatefulWidget {
  const MyGardenPage({
    this.onExploreCatalog,
    this.initialTabIndex = 0,
    super.key,
  });

  final VoidCallback? onExploreCatalog;
  final int initialTabIndex;

  @override
  State<MyGardenPage> createState() => _MyGardenPageState();
}

class _MyGardenPageState extends State<MyGardenPage> {
  late int _activeTab;
  List<GardenPlant> _plants = const [];
  List<CareActivity> _activities = const [];
  GardenWeatherInfo? _weather;

  int? _filterPlantId;
  CareActivityType? _filterType;
  GardenZone? _selectedZone;

  bool _isLoading = false;
  final Set<int> _wateringPlantIds = {};
  final Set<GardenZone> _wateringZones = {};
  String? _error;
  String? _loadedToken;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTabIndex;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final token = context.watch<AuthState>().token;
    if (token != _loadedToken) {
      _loadedToken = token;
      if (token == null) {
        _plants = const [];
        _activities = const [];
        _weather = null;
        _error = null;
        _isLoading = false;
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _loadData();
        });
      }
    }
  }

  Future<void> _loadData() async {
    final token = context.read<AuthState>().token;
    if (token == null) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final api = context.read<ApiClient>();
      final results = await Future.wait<dynamic>([
        api.getGardenPlants(token: token),
        api.getCareLogs(token: token),
      ]);
      GardenWeatherInfo? weather;
      try {
        final reminders = await api.getGardenReminders(token: token);
        weather = reminders.weather;
      } on Object {
        // Endpoint optional on older backends; keep local fallback.
      }
      if (!mounted) return;
      setState(() {
        _plants = results[0] as List<GardenPlant>;
        _activities = results[1] as List<CareActivity>;
        _weather = weather;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.readableMessage);
    } on Exception {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load your garden. Pull down to try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleLogin() async {
    final loggedIn = await ensureLoggedIn(context);
    if (loggedIn && mounted) {
      await _loadData();
    }
  }

  void _openCatalog() {
    if (widget.onExploreCatalog != null) {
      widget.onExploreCatalog!();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Switch to Catalog tab to add a plant.')),
    );
  }

  Future<void> _openAddPlantSheet() async {
    final added = await showAddPlantSheet(
      context,
      existingPlantIds: _plants.map((p) => p.plantId).toSet(),
      onBrowseCatalog: _openCatalog,
    );
    if (added == null || !mounted) return;
    setState(() {
      _plants = [added, ..._plants];
      _activeTab = 0;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${added.displayName} added to My Garden!')),
    );
  }

  Future<void> _openEditPlant(GardenPlant plant) async {
    final updated = await Navigator.push<GardenPlant>(
      context,
      MaterialPageRoute(builder: (_) => EditPlantPage(gardenPlant: plant)),
    );
    if (updated == null || !mounted) return;
    setState(() {
      _plants = _plants.map((p) => p.id == updated.id ? updated : p).toList();
    });
  }

  Future<void> _openPlantDetail(GardenPlant plant) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => GardenPlantDetailPage(
          gardenPlant: plant,
          initialActivities: _activities,
        ),
      ),
    );
    if (changed == true && mounted) {
      await _loadData();
    }
  }

  Future<void> _openCareLogForm({
    CareActivity? existing,
    int? initialGardenPlantId,
  }) async {
    final saved = await Navigator.push<CareActivity>(
      context,
      MaterialPageRoute(
        builder: (_) => CareLogFormPage(
          gardenPlants: _plants,
          existingActivity: existing,
          initialGardenPlantId: initialGardenPlantId,
          onExploreCatalog: _openCatalog,
        ),
      ),
    );
    if (saved == null || !mounted) return;
    await _loadData();
  }

  Future<void> _quickWater(GardenPlant plant) async {
    if (_wateringPlantIds.contains(plant.id)) return;
    final token = context.read<AuthState>().token;
    if (token == null) return;

    setState(() => _wateringPlantIds.add(plant.id));
    try {
      final created = await context.read<ApiClient>().createCareLog(
        token: token,
        gardenPlantId: plant.id,
        activityType: CareActivityType.watering.value,
        activityDate: DateTime.now(),
        notes: 'Quick watering logged.',
      );
      if (!mounted) return;
      setState(() {
        _activities = [created, ..._activities];
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Watered ${plant.displayName}!'),
            action: SnackBarAction(
              label: 'Undo',
              textColor: GrowMatchColors.secondary30,
              onPressed: () => _undoQuickWater(created),
            ),
          ),
        );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.readableMessage)),
      );
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to log watering.')),
      );
    } finally {
      if (mounted) {
        setState(() => _wateringPlantIds.remove(plant.id));
      }
    }
  }

  Future<void> _undoQuickWater(CareActivity activity) async {
    final token = context.read<AuthState>().token;
    if (token == null) return;
    try {
      await context.read<ApiClient>().deleteCareLog(activity.id, token: token);
      if (!mounted) return;
      setState(() {
        _activities = _activities.where((a) => a.id != activity.id).toList();
      });
    } on Exception {
      // Ignore undo failures silently; user can still delete from Care Log tab.
    }
  }

  Future<void> _confirmRemovePlant(GardenPlant plant) async {
    final confirmed = await showGardenConfirmDialog(
      context,
      title: 'Remove from My Garden?',
      message:
          'Are you sure you want to remove ${plant.displayName} from My Garden? Its care logs will also be deleted.',
      confirmLabel: 'Remove',
    );
    if (!confirmed || !mounted) return;

    final token = context.read<AuthState>().token;
    if (token == null) return;

    try {
      await context.read<ApiClient>().removeGardenPlant(plant.id, token: token);
      if (!mounted) return;
      setState(() {
        _plants = _plants.where((p) => p.id != plant.id).toList();
        _activities = _activities
            .where((a) => a.gardenPlantId != plant.id)
            .toList();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${plant.displayName} removed from My Garden.')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.readableMessage)),
      );
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to remove plant.')),
      );
    }
  }

  Future<void> _confirmDeleteActivity(CareActivity activity) async {
    final confirmed = await showGardenConfirmDialog(
      context,
      title: 'Delete care log?',
      message:
          'Remove this ${activity.displayType.toLowerCase()} entry from your care journal?',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    final token = context.read<AuthState>().token;
    if (token == null) return;

    try {
      await context.read<ApiClient>().deleteCareLog(activity.id, token: token);
      if (!mounted) return;
      setState(() {
        _activities = _activities.where((a) => a.id != activity.id).toList();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Care log deleted.')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.readableMessage)),
      );
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to delete care log.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthState>().isLoggedIn;

    return RefreshIndicator(
      onRefresh: isLoggedIn ? _loadData : () async {},
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GardenHeroHeader(
              activeTabIndex: _activeTab,
              onSelectTab: (index) => setState(() => _activeTab = index),
              onAddPlant: isLoggedIn ? _openAddPlantSheet : _handleLogin,
            ),
            if (isLoggedIn && !_isLoading && _error == null) ...[
              const SizedBox(height: 14),
              GardenSummaryStrip(
                plantCount: _plants.length,
                needsWaterCount: _plants
                    .where(
                      (p) => GardenPlantCareStatus.fromPlantAndActivities(
                        plant: p,
                        activities: _activities,
                        weather: _weather,
                      ).needsWatering,
                    )
                    .length,
                recentLogsCount: _countRecentLogs(),
              ),
              if (_weather != null && _weather!.hasTelemetry) ...[
                const SizedBox(height: 12),
                GardenWeatherBanner(
                  weather: _weather,
                  dueCount: _plants
                      .where(
                        (p) => GardenPlantCareStatus.fromPlantAndActivities(
                          plant: p,
                          activities: _activities,
                          weather: _weather,
                        ).needsWatering,
                      )
                      .length,
                ),
              ],
            ],
            const SizedBox(height: 20),
            if (!isLoggedIn)
              GardenEmptyState(
                icon: Icons.lock_outline_rounded,
                title: 'Log in to manage your garden',
                description:
                    'Sign in to save plants from the catalog, add personal notes, and track watering or fertilizing logs.',
                ctaLabel: 'Log in →',
                onCtaPressed: _handleLogin,
              )
            else if (_isLoading && _plants.isEmpty && _activities.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              _ErrorCard(message: _error!, onRetry: _loadData)
            else if (_activeTab == 0)
              _buildPlantsTab()
            else
              _buildCareLogTab(),
          ],
        ),
      ),
    );
  }

  int _countRecentLogs() {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    return _activities
        .where((a) => a.activityDate.toLocal().isAfter(cutoff))
        .length;
  }

  Future<void> _bulkWaterZone(GardenZone zone) async {
    if (_wateringZones.contains(zone)) return;
    final token = context.read<AuthState>().token;
    if (token == null) return;

    final zonePlants = _plants.where((p) => p.zoneEnum == zone).toList();
    if (zonePlants.isEmpty) return;

    setState(() => _wateringZones.add(zone));
    try {
      final api = context.read<ApiClient>();
      List<CareActivity> createdLogs;
      int wateredCount;
      try {
        final result = await api.bulkWaterZone(token: token, zone: zone.value);
        createdLogs = result.activities;
        wateredCount = result.wateredCount > 0
            ? result.wateredCount
            : createdLogs.length;
      } on ApiException catch (e) {
        if (e.statusCode != 404 && e.statusCode != 405) rethrow;
        // Graceful fallback for older backends without /api/my-garden/water-zone/
        createdLogs = await Future.wait(
          zonePlants.map(
            (p) => api.createCareLog(
              token: token,
              gardenPlantId: p.id,
              activityType: CareActivityType.watering.value,
              activityDate: DateTime.now(),
              notes: 'Bulk watered (${zone.label}).',
            ),
          ),
        );
        wateredCount = createdLogs.length;
      }

      if (!mounted) return;
      setState(() {
        _activities = [...createdLogs, ..._activities];
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Watered $wateredCount ${wateredCount == 1 ? 'plant' : 'plants'} in ${zone.label}!',
            ),
          ),
        );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.readableMessage)),
      );
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to bulk water zone.')),
      );
    } finally {
      if (mounted) {
        setState(() => _wateringZones.remove(zone));
      }
    }
  }

  Widget _buildPlantsTab() {
    if (_plants.isEmpty) {
      return GardenEmptyState(
        icon: Icons.spa_outlined,
        title: 'Your garden is still empty',
        description:
            'Add plants from the GrowMatch catalog to start managing your personal collection and care routine.',
        ctaLabel: 'Explore Plant Catalog →',
        onCtaPressed: _openCatalog,
      );
    }

    final visiblePlants = _selectedZone == null
        ? _plants
        : _plants.where((p) => p.zoneEnum == _selectedZone).toList();

    final grouped = <GardenZone, List<GardenPlant>>{};
    for (final plant in visiblePlants) {
      grouped.putIfAbsent(plant.zoneEnum, () => []).add(plant);
    }
    final showZoneHeaders = grouped.length > 1 || _selectedZone != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GardenZoneFilterBar(
          plants: _plants,
          selectedZone: _selectedZone,
          onSelectZone: (zone) => setState(() => _selectedZone = zone),
        ),
        if (grouped.length > 1 || _selectedZone != null)
          const SizedBox(height: 12),
        ...grouped.entries.expand((entry) {
          final zone = entry.key;
          final zonePlants = entry.value;
          return [
            if (showZoneHeaders) ...[
              GardenZoneGroupHeader(
                zone: zone,
                plantCount: zonePlants.length,
                isWatering: _wateringZones.contains(zone),
                onWaterAll: () => _bulkWaterZone(zone),
              ),
              const SizedBox(height: 10),
            ],
            ...zonePlants.map(
              (plant) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GardenPlantCard(
                  gardenPlant: plant,
                  careStatus: GardenPlantCareStatus.fromPlantAndActivities(
                    plant: plant,
                    activities: _activities,
                    weather: _weather,
                  ),
                  onTap: () => _openPlantDetail(plant),
                  onQuickWater: () => _quickWater(plant),
                  isWatering: _wateringPlantIds.contains(plant.id),
                  onEdit: () => _openEditPlant(plant),
                  onLogCare: () =>
                      _openCareLogForm(initialGardenPlantId: plant.id),
                  onRemove: () => _confirmRemovePlant(plant),
                ),
              ),
            ),
          ];
        }),
      ],
    );
  }

  Widget _buildCareLogTab() {
    final plantNameById = {
      for (final p in _plants) p.id: p.displayName,
    };
    final hasActiveFilters = _filterPlantId != null || _filterType != null;
    final filtered = _activities.where((activity) {
      if (_filterPlantId != null && activity.gardenPlantId != _filterPlantId) {
        return false;
      }
      if (_filterType != null && activity.typeEnum != _filterType) {
        return false;
      }
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Plant Care Journal',
                  style: TextStyle(
                    fontFamily: GrowMatchTheme.bodyFont,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: GrowMatchColors.primary50,
                  ),
                ),
                Text(
                  'Care Log',
                  style: TextStyle(
                    fontFamily: GrowMatchTheme.headingFont,
                    fontSize: 24,
                    color: GrowMatchColors.primaryBase,
                  ),
                ),
              ],
            ),
            FilledButton.icon(
              onPressed: () => _openCareLogForm(),
              style: FilledButton.styleFrom(
                backgroundColor: GrowMatchColors.accentBase,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                textStyle: const TextStyle(
                  fontFamily: GrowMatchTheme.bodyFont,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text('Log Care'),
            ),
          ],
        ),
        if (_activities.isNotEmpty) ...[
          const SizedBox(height: 14),
          CareLogFilterBar(
            plants: _plants,
            selectedPlantId: _filterPlantId,
            selectedType: _filterType,
            onPlantChanged: (id) => setState(() => _filterPlantId = id),
            onTypeChanged: (type) => setState(() => _filterType = type),
          ),
        ],
        const SizedBox(height: 14),
        if (_activities.isEmpty)
          GardenEmptyState(
            icon: Icons.menu_book_outlined,
            title: 'No care logs yet',
            description:
                'Start logging watering, fertilizing, pruning, and other care activities for plants in your garden.',
            ctaLabel: 'Create First Log →',
            onCtaPressed: () => _openCareLogForm(),
            noticeText: _plants.isEmpty
                ? 'No plants in My Garden yet? Add a plant from the Plant Catalog first before logging care activities.'
                : null,
          )
        else if (filtered.isEmpty && hasActiveFilters)
          GardenEmptyState(
            icon: Icons.filter_list_off_rounded,
            title: 'No logs match these filters',
            description:
                'Try selecting another plant or activity type to view your care history.',
            ctaLabel: 'Reset filters',
            onCtaPressed: () {
              setState(() {
                _filterPlantId = null;
                _filterType = null;
              });
            },
          )
        else
          CareLogGroupedList(
            activities: filtered,
            plantNameById: plantNameById,
            onEdit: (activity) => _openCareLogForm(existing: activity),
            onDelete: _confirmDeleteActivity,
          ),
      ],
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: GrowMatchColors.primary20),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: GrowMatchTheme.bodyFont,
              fontSize: 14,
              color: GrowMatchColors.accent80,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: onRetry,
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}
