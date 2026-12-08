import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';
import '../../../widgets/auth_guard.dart';
import '../models/garden_models.dart';
import '../widgets/care_log_filters.dart';
import '../widgets/garden_empty_state.dart';
import 'care_log_form_page.dart';

/// Layar mandiri Care Log untuk navigasi dari Drawer (`/care-log`).
class CareLogPage extends StatefulWidget {
  const CareLogPage({super.key});

  @override
  State<CareLogPage> createState() => _CareLogPageState();
}

class _CareLogPageState extends State<CareLogPage> {
  List<GardenPlant> _plants = const [];
  List<CareActivity> _activities = const [];

  int? _filterPlantId;
  CareActivityType? _filterType;

  bool _isLoading = false;
  String? _error;
  String? _loadedToken;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final token = context.watch<AuthState>().token;
    if (token != _loadedToken) {
      _loadedToken = token;
      if (token == null) {
        _plants = const [];
        _activities = const [];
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
      if (!mounted) return;
      setState(() {
        _plants = results[0] as List<GardenPlant>;
        _activities = results[1] as List<CareActivity>;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.readableMessage);
    } on Exception {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load care logs. Pull down to try again.';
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

  Future<void> _openForm({CareActivity? existing}) async {
    final saved = await Navigator.push<CareActivity>(
      context,
      MaterialPageRoute(
        builder: (_) => CareLogFormPage(
          gardenPlants: _plants,
          existingActivity: existing,
        ),
      ),
    );
    if (saved != null && mounted) {
      await _loadData();
    }
  }

  Future<void> _confirmDelete(CareActivity activity) async {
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

    return Scaffold(
      backgroundColor: GrowMatchColors.paper,
      appBar: AppBar(title: const Text('Care Log')),
      body: RefreshIndicator(
        onRefresh: isLoggedIn ? _loadData : () async {},
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PLANT CARE JOURNAL',
                        style: TextStyle(
                          fontFamily: GrowMatchTheme.bodyFont,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                          color: GrowMatchColors.primary50,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Care Log',
                        style: TextStyle(
                          fontFamily: GrowMatchTheme.headingFont,
                          fontSize: 32,
                          color: GrowMatchColors.primaryBase,
                        ),
                      ),
                    ],
                  ),
                  if (isLoggedIn)
                    FilledButton.icon(
                      onPressed: () => _openForm(),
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
              const SizedBox(height: 18),
              if (!isLoggedIn)
                GardenEmptyState(
                  icon: Icons.lock_outline_rounded,
                  title: 'Log in to view your Care Log',
                  description:
                      'Sign in to record watering, fertilizing, pruning, and other plant care activities.',
                  ctaLabel: 'Log in →',
                  onCtaPressed: _handleLogin,
                )
              else if (_isLoading && _activities.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null)
                Container(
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
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: GrowMatchTheme.bodyFont,
                          fontSize: 14,
                          color: GrowMatchColors.accent80,
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: _loadData,
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                )
              else if (_activities.isEmpty)
                GardenEmptyState(
                  icon: Icons.menu_book_outlined,
                  title: 'No care logs yet',
                  description:
                      'Start logging watering, fertilizing, pruning, and other care activities for plants in your garden.',
                  ctaLabel: 'Create First Log →',
                  onCtaPressed: () => _openForm(),
                  noticeText: _plants.isEmpty
                      ? 'No plants in My Garden yet? Add a plant from the Plant Catalog first before logging care activities.'
                      : null,
                )
              else ...[
                CareLogFilterBar(
                  plants: _plants,
                  selectedPlantId: _filterPlantId,
                  selectedType: _filterType,
                  onPlantChanged: (id) => setState(() => _filterPlantId = id),
                  onTypeChanged: (type) => setState(() => _filterType = type),
                ),
                const SizedBox(height: 16),
                if (filtered.isEmpty && hasActiveFilters)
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
                    onEdit: (activity) => _openForm(existing: activity),
                    onDelete: _confirmDelete,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
