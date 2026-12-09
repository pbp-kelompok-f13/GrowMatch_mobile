import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';
import '../models/garden_care_status.dart';
import '../models/garden_models.dart';
import '../widgets/care_log_filters.dart';
import '../widgets/garden_empty_state.dart';
import 'care_log_form_page.dart';
import 'edit_plant_page.dart';
import 'growth_journal_page.dart';

/// Halaman detail tanaman pribadi dengan catatan & timeline Care Log khusus tanaman ini.
class GardenPlantDetailPage extends StatefulWidget {
  const GardenPlantDetailPage({
    required this.gardenPlant,
    this.initialActivities = const [],
    super.key,
  });

  final GardenPlant gardenPlant;
  final List<CareActivity> initialActivities;

  @override
  State<GardenPlantDetailPage> createState() => _GardenPlantDetailPageState();
}

class _GardenPlantDetailPageState extends State<GardenPlantDetailPage> {
  late GardenPlant _plant;
  late List<CareActivity> _activities;
  bool _isLoading = false;
  bool _isWatering = false;
  bool _hasChanges = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _plant = widget.gardenPlant;
    _activities = widget.initialActivities
        .where((a) => a.gardenPlantId == _plant.id)
        .toList();
    _loadTimeline();
  }

  Future<void> _loadTimeline() async {
    final token = context.read<AuthState>().token;
    if (token == null) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final fetched = await context.read<ApiClient>().getCareLogs(
        token: token,
        gardenPlantId: _plant.id,
      );
      if (!mounted) return;
      setState(() {
        _activities = fetched
            .where((a) => a.gardenPlantId == _plant.id)
            .toList();
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.readableMessage);
    } on Exception {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to refresh care timeline.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _quickWater() async {
    if (_isWatering) return;
    final token = context.read<AuthState>().token;
    if (token == null) return;

    setState(() => _isWatering = true);
    try {
      final created = await context.read<ApiClient>().createCareLog(
        token: token,
        gardenPlantId: _plant.id,
        activityType: CareActivityType.watering.value,
        activityDate: DateTime.now(),
        notes: 'Quick watering logged.',
      );
      if (!mounted) return;
      setState(() {
        _activities = [created, ..._activities];
        _hasChanges = true;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Watered ${_plant.displayName}!')),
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
        setState(() => _isWatering = false);
      }
    }
  }

  void _openGrowthJournal() {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => GrowthJournalPage(
          gardenPlant: _plant,
          initialActivities: _activities,
        ),
      ),
    );
  }

  Future<void> _openEdit() async {
    final updated = await Navigator.push<GardenPlant>(
      context,
      MaterialPageRoute(builder: (_) => EditPlantPage(gardenPlant: _plant)),
    );
    if (updated != null && mounted) {
      setState(() {
        _plant = updated;
        _hasChanges = true;
      });
    }
  }

  Future<void> _openCareLogForm({CareActivity? existing}) async {
    final saved = await Navigator.push<CareActivity>(
      context,
      MaterialPageRoute(
        builder: (_) => CareLogFormPage(
          gardenPlants: [_plant],
          existingActivity: existing,
          initialGardenPlantId: _plant.id,
        ),
      ),
    );
    if (saved != null && mounted) {
      _hasChanges = true;
      await _loadTimeline();
    }
  }

  Future<void> _confirmRemovePlant() async {
    final confirmed = await showGardenConfirmDialog(
      context,
      title: 'Remove from My Garden?',
      message:
          'Are you sure you want to remove ${_plant.displayName} from My Garden? Its care logs will also be deleted.',
      confirmLabel: 'Remove',
    );
    if (!confirmed || !mounted) return;

    final token = context.read<AuthState>().token;
    if (token == null) return;

    try {
      await context.read<ApiClient>().removeGardenPlant(_plant.id, token: token);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${_plant.displayName} removed from My Garden.')),
      );
      Navigator.pop<bool>(context, true);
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
          'Remove this ${activity.displayType.toLowerCase()} entry from ${_plant.displayName}?',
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
        _hasChanges = true;
      });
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
    final careStatus = GardenPlantCareStatus.fromActivities(
      gardenPlantId: _plant.id,
      activities: _activities,
    );
    final subtitleParts = <String>[
      if (_plant.hasNickname && _plant.plantName.isNotEmpty) _plant.plantName,
      if (_plant.scientificName.isNotEmpty) _plant.scientificName,
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.pop<bool>(context, _hasChanges);
        }
      },
      child: Scaffold(
        backgroundColor: GrowMatchColors.paper,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.pop<bool>(context, _hasChanges),
          ),
          title: Text(
            _plant.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            IconButton(
              onPressed: _openGrowthJournal,
              tooltip: 'Growth Journal',
              icon: const Icon(Icons.photo_library_outlined),
            ),
            IconButton(
              onPressed: _openEdit,
              tooltip: 'Edit plant',
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              onPressed: _confirmRemovePlant,
              tooltip: 'Remove from My Garden',
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: GrowMatchColors.accentBase,
              ),
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: _loadTimeline,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: _plant.imageUrl.isNotEmpty
                        ? Image.network(
                            _plant.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const _HeroFallback(),
                          )
                        : const _HeroFallback(),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'MY PLANT',
                  style: TextStyle(
                    fontFamily: GrowMatchTheme.bodyFont,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: GrowMatchColors.accentBase,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _plant.displayName,
                  style: const TextStyle(
                    fontFamily: GrowMatchTheme.headingFont,
                    fontSize: 32,
                    height: 1.15,
                    color: GrowMatchColors.primaryBase,
                  ),
                ),
                if (subtitleParts.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitleParts.join(' · '),
                    style: const TextStyle(
                      fontFamily: GrowMatchTheme.headingFont,
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      color: GrowMatchColors.primary50,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: careStatus.needsWatering
                        ? GrowMatchColors.accent10
                        : GrowMatchColors.secondary10,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        careStatus.needsWatering
                            ? Icons.water_drop_outlined
                            : Icons.check_circle_outline_rounded,
                        size: 15,
                        color: careStatus.needsWatering
                            ? GrowMatchColors.accent80
                            : GrowMatchColors.primaryBase,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        careStatus.statusLabel,
                        style: TextStyle(
                          fontFamily: GrowMatchTheme.bodyFont,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: careStatus.needsWatering
                              ? GrowMatchColors.accent80
                              : GrowMatchColors.primaryBase,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _isWatering ? null : _quickWater,
                        style: FilledButton.styleFrom(
                          backgroundColor: GrowMatchColors.secondary20,
                          foregroundColor: GrowMatchColors.primaryBase,
                        ),
                        icon: _isWatering
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.water_drop_rounded, size: 18),
                        label: const Text('Quick Water'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _openCareLogForm(),
                        style: FilledButton.styleFrom(
                          backgroundColor: GrowMatchColors.accentBase,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Log Care'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: GrowMatchColors.primary20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PERSONAL NOTES',
                        style: TextStyle(
                          fontFamily: GrowMatchTheme.bodyFont,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: GrowMatchColors.primary50,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _plant.notes.trim().isNotEmpty
                            ? _plant.notes.trim()
                            : 'No personal notes yet. Tap the edit icon to add care reminders.',
                        style: TextStyle(
                          fontFamily: GrowMatchTheme.bodyFont,
                          fontSize: 13,
                          height: 1.5,
                          color: _plant.notes.trim().isNotEmpty
                              ? GrowMatchColors.primaryBase
                              : GrowMatchColors.primary40,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Care Timeline',
                  style: TextStyle(
                    fontFamily: GrowMatchTheme.headingFont,
                    fontSize: 24,
                    color: GrowMatchColors.primaryBase,
                  ),
                ),
                const SizedBox(height: 12),
                if (_isLoading && _activities.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_error != null && _activities.isEmpty)
                  Text(
                    _error!,
                    style: const TextStyle(
                      fontFamily: GrowMatchTheme.bodyFont,
                      fontSize: 13,
                      color: GrowMatchColors.accent80,
                    ),
                  )
                else if (_activities.isEmpty)
                  GardenEmptyState(
                    icon: Icons.menu_book_outlined,
                    title: 'No care logs for this plant yet',
                    description:
                        'Tap Quick Water above or create a detailed care log to start tracking this plant.',
                    ctaLabel: 'Log First Activity →',
                    onCtaPressed: () => _openCareLogForm(),
                  )
                else
                  CareLogGroupedList(
                    activities: _activities,
                    plantNameById: {_plant.id: _plant.displayName},
                    onEdit: (activity) => _openCareLogForm(existing: activity),
                    onDelete: _confirmDeleteActivity,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroFallback extends StatelessWidget {
  const _HeroFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: GrowMatchColors.secondary10,
      child: const Center(
        child: Icon(
          Icons.local_florist_outlined,
          size: 48,
          color: GrowMatchColors.primary40,
        ),
      ),
    );
  }
}
