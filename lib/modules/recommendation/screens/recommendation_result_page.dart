import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';
import '../models/recommendation_models.dart';
import '../widgets/recommendation_eyebrow.dart';
import '../widgets/recommended_plant_card.dart';
import '../widgets/stats_band.dart';
import 'recommendation_edit_page.dart';

/// Layar hasil rekomendasi (`06 - Match Result`) lengkap dengan stats band & status Perenual.
class RecommendationResultPage extends StatefulWidget {
  const RecommendationResultPage({
    required this.recommendationId,
    this.initialRecommendation,
    this.onOpenHistory,
    this.onEditPreferences,
    super.key,
  });

  final String recommendationId;
  final RecommendationRequest? initialRecommendation;
  final VoidCallback? onOpenHistory;
  final Future<RecommendationRequest?> Function(RecommendationRequest current)?
      onEditPreferences;

  @override
  State<RecommendationResultPage> createState() =>
      _RecommendationResultPageState();
}

class _RecommendationResultPageState extends State<RecommendationResultPage> {
  RecommendationRequest? _recommendation;
  List<RecommendedPlant> _plants = const [];
  PerenualLookupStatus _lookup = const PerenualLookupStatus();
  RecommendationOptions _options = RecommendationOptions.defaults;

  String _selectedSunlight = '';
  String _selectedDifficulty = '';
  bool _isLoading = true;
  bool _isDeleting = false;
  String? _error;

  bool get _hasActiveFilters =>
      _selectedSunlight.isNotEmpty || _selectedDifficulty.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _recommendation = widget.initialRecommendation;
    _loadOptions();
    _loadResult();
  }

  Future<void> _loadOptions() async {
    try {
      final fetched = await context
          .read<ApiClient>()
          .getRecommendationOptions();
      if (!mounted) return;
      setState(() => _options = fetched);
    } on Exception {
      // Keep RecommendationOptions.defaults when options endpoint is unavailable.
    }
  }

  Future<void> _loadResult() async {
    final token = context.read<AuthState>().token;
    if (token == null) {
      setState(() {
        _isLoading = false;
        _error = 'Please log in to view your plant matches.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await context.read<ApiClient>().getRecommendationPlants(
        widget.recommendationId,
        token: token,
        sunlight: _selectedSunlight,
        difficulty: _selectedDifficulty,
      );
      if (!mounted) return;
      setState(() {
        _recommendation = response.recommendation;
        _plants = response.plants;
        _lookup = response.lookup;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.readableMessage);
    } on Exception {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load plant matches. Pull down to try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete recommendation?'),
        content: const Text(
          'This will permanently remove this recommendation from your history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: GrowMatchColors.accentBase,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final token = context.read<AuthState>().token;
    if (token == null) return;

    setState(() => _isDeleting = true);
    try {
      await context.read<ApiClient>().deleteRecommendation(
        widget.recommendationId,
        token: token,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Recommendation deleted.')),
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
        const SnackBar(content: Text('Failed to delete recommendation.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }

  Future<void> _handleEdit() async {
    final current = _recommendation;
    if (current == null) return;
    final RecommendationRequest? updated;
    if (widget.onEditPreferences != null) {
      updated = await widget.onEditPreferences!(current);
    } else {
      updated = await Navigator.push<RecommendationRequest>(
        context,
        MaterialPageRoute(
          builder: (_) => RecommendationEditPage(recommendation: current),
        ),
      );
    }
    if (updated != null && mounted) {
      setState(() => _recommendation = updated);
      await _loadResult();
    }
  }

  @override
  Widget build(BuildContext context) {
    final rec = _recommendation;

    return Scaffold(
      backgroundColor: GrowMatchColors.paper,
      appBar: AppBar(
        title: const Text(
          'Your Match',
          style: TextStyle(
            fontFamily: GrowMatchTheme.bodyFont,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: GrowMatchColors.primaryBase,
          ),
        ),
        actions: [
          if (widget.onOpenHistory != null)
            TextButton(
              onPressed: widget.onOpenHistory,
              child: const Text(
                'History ↗',
                style: TextStyle(
                  fontFamily: GrowMatchTheme.bodyFont,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: GrowMatchColors.primaryBase,
                ),
              ),
            ),
          IconButton(
            onPressed: _isDeleting ? null : _confirmDelete,
            tooltip: 'Delete recommendation',
            icon: _isDeleting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(
                    Icons.delete_outline_rounded,
                    color: GrowMatchColors.accentBase,
                  ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadResult,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (rec != null) ...[
                const RecommendationEyebrow(label: 'Your Match'),
                const SizedBox(height: 10),
                RecommendationHeadline(
                  prefix: 'For ',
                  accent: rec.displayCity,
                  fontSize: 38,
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: _handleEdit,
                  style: FilledButton.styleFrom(
                    backgroundColor: GrowMatchColors.primaryBase,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 11,
                    ),
                  ),
                  child: const Text('Edit preferences →'),
                ),
                const SizedBox(height: 20),
                RecommendationStatsBand(recommendation: rec),
                const SizedBox(height: 24),
              ],
              const RecommendationHeadline(
                prefix: 'Plants that ',
                accent: 'match',
                fontSize: 30,
              ),
              const SizedBox(height: 6),
              if (!_isLoading && _error == null)
                Text(
                  '${_plants.length} plant${_plants.length == 1 ? '' : 's'} sorted by best match',
                  style: const TextStyle(
                    fontFamily: GrowMatchTheme.bodyFont,
                    fontSize: 13,
                    color: GrowMatchColors.primary50,
                  ),
                ),
              if (!_isLoading &&
                  _error == null &&
                  (_lookup.message.isNotEmpty || _lookup.enabled)) ...[
                const SizedBox(height: 12),
                _PerenualLookupBanner(lookup: _lookup),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _FilterDropdown(
                      label: 'Sunlight',
                      value: _selectedSunlight,
                      options: _options.sunlightFilters,
                      onChanged: (value) {
                        setState(() => _selectedSunlight = value);
                        _loadResult();
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _FilterDropdown(
                      label: 'Care level',
                      value: _selectedDifficulty,
                      options: _options.difficultyFilters,
                      onChanged: (value) {
                        setState(() => _selectedDifficulty = value);
                        _loadResult();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildPlantsBody(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlantsBody() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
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
              onPressed: _loadResult,
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    if (_plants.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: GrowMatchColors.primary20),
        ),
        child: Column(
          children: [
            Text(
              _hasActiveFilters
                  ? 'No matching plants yet for these filters.'
                  : 'No matching plants yet.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: GrowMatchTheme.bodyFont,
                fontSize: 14,
                color: GrowMatchColors.primary50,
              ),
            ),
            if (_hasActiveFilters) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  setState(() {
                    _selectedSunlight = '';
                    _selectedDifficulty = '';
                  });
                  _loadResult();
                },
                child: const Text('Reset filters'),
              ),
            ],
          ],
        ),
      );
    }

    final rows = <Widget>[];
    for (var i = 0; i < _plants.length; i += 2) {
      final first = _plants[i];
      final second = i + 1 < _plants.length ? _plants[i + 1] : null;
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: RecommendedPlantCard(plant: first)),
              const SizedBox(width: 12),
              Expanded(
                child: second != null
                    ? RecommendedPlantCard(plant: second)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<RecommendationOptionItem> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final validValues = {'', ...options.map((o) => o.value)};
    final currentValue = validValues.contains(value) ? value : '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: GrowMatchColors.primary20),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: currentValue,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: GrowMatchColors.primaryBase,
          ),
          style: const TextStyle(
            fontFamily: GrowMatchTheme.bodyFont,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: GrowMatchColors.primaryBase,
          ),
          items: [
            DropdownMenuItem<String>(
              value: '',
              child: Text(
                '$label: All',
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ...options.map(
              (opt) => DropdownMenuItem<String>(
                value: opt.value,
                child: Text(
                  '$label: ${opt.label}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
          onChanged: (selected) {
            if (selected != null && selected != currentValue) {
              onChanged(selected);
            }
          },
        ),
      ),
    );
  }
}

class _PerenualLookupBanner extends StatelessWidget {
  const _PerenualLookupBanner({required this.lookup});

  final PerenualLookupStatus lookup;

  @override
  Widget build(BuildContext context) {
    final parts = <String>[
      if (lookup.message.trim().isNotEmpty) lookup.message.trim(),
      if (lookup.enabled)
        '${lookup.lookupsLeft} extra search${lookup.lookupsLeft == 1 ? '' : 'es'} left today',
    ];
    if (parts.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: GrowMatchColors.secondary10,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: GrowMatchColors.primary20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.auto_awesome_outlined,
              size: 16,
              color: GrowMatchColors.primaryBase,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              parts.join(' · '),
              style: const TextStyle(
                fontFamily: GrowMatchTheme.bodyFont,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 1.4,
                color: GrowMatchColors.primaryBase,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
