import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';
import '../models/recommendation_models.dart';
import '../widgets/history_card.dart';
import '../widgets/recommendation_eyebrow.dart';
import 'recommendation_edit_page.dart';
import 'recommendation_result_page.dart';
import 'recommendation_wizard_page.dart';

/// Layar riwayat rekomendasi (`07 - Match History`) dengan filter ruang & aksi hapus.
class RecommendationHistoryPage extends StatefulWidget {
  const RecommendationHistoryPage({
    this.onEditRecommendation,
    super.key,
  });

  final Future<RecommendationRequest?> Function(RecommendationRequest current)?
      onEditRecommendation;

  @override
  State<RecommendationHistoryPage> createState() =>
      _RecommendationHistoryPageState();
}

class _RecommendationHistoryPageState extends State<RecommendationHistoryPage> {
  static const List<(String value, String label)> _spaceFilters = [
    ('', 'All'),
    ('indoor', 'Indoor'),
    ('outdoor', 'Outdoor'),
  ];

  List<RecommendationRequest> _items = const [];
  String _selectedSpace = '';
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final token = context.read<AuthState>().token;
    if (token == null) {
      setState(() {
        _isLoading = false;
        _error = 'Please log in to view your match history.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final results = await context.read<ApiClient>().getRecommendations(
        token: token,
        spaceType: _selectedSpace,
      );
      if (!mounted) return;
      setState(() => _items = results);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.readableMessage);
    } on Exception {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load match history. Pull down to try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _startNewRecommendation() async {
    final created = await Navigator.push<RecommendationRequest>(
      context,
      MaterialPageRoute(builder: (_) => const RecommendationWizardPage()),
    );
    if (created == null || !mounted) return;

    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RecommendationResultPage(
          recommendationId: created.id,
          initialRecommendation: created,
          onEditPreferences: widget.onEditRecommendation,
        ),
      ),
    );
    if (mounted) {
      await _loadHistory();
    }
  }

  Future<void> _openResult(RecommendationRequest item) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RecommendationResultPage(
          recommendationId: item.id,
          initialRecommendation: item,
          onEditPreferences: widget.onEditRecommendation,
        ),
      ),
    );
    if (mounted) {
      await _loadHistory();
    }
  }

  Future<void> _handleEdit(RecommendationRequest item) async {
    final RecommendationRequest? updated;
    if (widget.onEditRecommendation != null) {
      updated = await widget.onEditRecommendation!(item);
    } else {
      updated = await Navigator.push<RecommendationRequest>(
        context,
        MaterialPageRoute(
          builder: (_) => RecommendationEditPage(recommendation: item),
        ),
      );
    }
    if (updated != null && mounted) {
      await _loadHistory();
    }
  }

  Future<void> _confirmDelete(RecommendationRequest item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete recommendation?'),
        content: Text(
          'Remove the match for ${item.displayCity} from your history?',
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

    try {
      await context.read<ApiClient>().deleteRecommendation(
        item.id,
        token: token,
      );
      if (!mounted) return;
      setState(() {
        _items = _items.where((entry) => entry.id != item.id).toList();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Recommendation deleted.')),
      );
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
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GrowMatchColors.paper,
      appBar: AppBar(
        title: const Text(
          'Match History',
          style: TextStyle(
            fontFamily: GrowMatchTheme.bodyFont,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: GrowMatchColors.primaryBase,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadHistory,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RecommendationEyebrow(label: 'Plant Recommendation'),
              const SizedBox(height: 10),
              const RecommendationHeadline(
                prefix: 'Your match ',
                accent: 'history',
                fontSize: 38,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _startNewRecommendation,
                  style: FilledButton.styleFrom(
                    backgroundColor: GrowMatchColors.accentBase,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: const Text('+ New recommendation →'),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Wrap(
                    spacing: 8,
                    children: _spaceFilters.map((filter) {
                      final (value, label) = filter;
                      final selected = _selectedSpace == value;
                      return ChoiceChip(
                        label: Text(label),
                        selected: selected,
                        showCheckmark: false,
                        selectedColor: GrowMatchColors.primaryBase,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          fontFamily: GrowMatchTheme.bodyFont,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? Colors.white
                              : GrowMatchColors.primaryBase,
                        ),
                        onSelected: (_) {
                          if (_selectedSpace == value) return;
                          setState(() => _selectedSpace = value);
                          _loadHistory();
                        },
                      );
                    }).toList(),
                  ),
                  if (!_isLoading && _error == null)
                    Text(
                      '${_items.length} recommendation${_items.length == 1 ? '' : 's'}',
                      style: const TextStyle(
                        fontFamily: GrowMatchTheme.bodyFont,
                        fontSize: 12,
                        color: GrowMatchColors.primary50,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _buildListBody(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildListBody() {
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
              onPressed: _loadHistory,
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    if (_items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: GrowMatchColors.primary20),
        ),
        child: Text(
          _selectedSpace.isNotEmpty
              ? 'No recommendations yet for this filter.'
              : 'No recommendations yet.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: GrowMatchTheme.bodyFont,
            fontSize: 14,
            color: GrowMatchColors.primary50,
          ),
        ),
      );
    }

    return Column(
      children: _items
          .map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: RecommendationHistoryCard(
                recommendation: item,
                onViewResult: () => _openResult(item),
                onEdit: () => _handleEdit(item),
                onDelete: () => _confirmDelete(item),
              ),
            ),
          )
          .toList(),
    );
  }
}
