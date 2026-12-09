import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';
import '../models/garden_models.dart';
import '../widgets/garden_empty_state.dart';

/// Galeri pertumbuhan foto (Before vs Latest + timeline kronologis) per tanaman.
class GrowthJournalPage extends StatefulWidget {
  const GrowthJournalPage({
    required this.gardenPlant,
    this.initialActivities = const [],
    super.key,
  });

  final GardenPlant gardenPlant;
  final List<CareActivity> initialActivities;

  @override
  State<GrowthJournalPage> createState() => _GrowthJournalPageState();
}

class _GrowthJournalPageState extends State<GrowthJournalPage> {
  late GrowthJournalResponse _journal;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _journal = GrowthJournalResponse.fromActivities(
      plant: widget.gardenPlant,
      activities: widget.initialActivities,
    );
    _loadJournal();
  }

  Future<void> _loadJournal() async {
    final token = context.read<AuthState>().token;
    if (token == null) return;

    setState(() => _isLoading = true);
    try {
      final fetched = await context.read<ApiClient>().getGrowthJournal(
        widget.gardenPlant.id,
        token: token,
      );
      if (!mounted) return;
      setState(() => _journal = fetched);
    } on Object {
      // Fallback to local CareActivity photos if endpoint isn't deployed yet.
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GrowMatchColors.paper,
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Growth Journal',
          style: TextStyle(
            fontFamily: GrowMatchTheme.bodyFont,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: GrowMatchColors.primaryBase,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadJournal,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PHOTO PROGRESS',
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
                widget.gardenPlant.displayName,
                style: const TextStyle(
                  fontFamily: GrowMatchTheme.headingFont,
                  fontSize: 30,
                  color: GrowMatchColors.primaryBase,
                ),
              ),
              const SizedBox(height: 16),
              if (_isLoading && _journal.entries.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_journal.entries.isEmpty)
                GardenEmptyState(
                  icon: Icons.photo_library_outlined,
                  title: 'No growth photos yet',
                  description:
                      'Attach a photo when logging care activities to compare how your plant grows over time.',
                  ctaLabel: 'Back to Plant Detail',
                  onCtaPressed: () => Navigator.pop(context),
                )
              else ...[
                if (_journal.hasComparison) ...[
                  _BeforeAfterCard(
                    first: _journal.firstPhoto!,
                    latest: _journal.latestPhoto!,
                  ),
                  const SizedBox(height: 20),
                ],
                Text(
                  'Timeline (${_journal.entries.length} ${_journal.entries.length == 1 ? 'photo' : 'photos'})',
                  style: const TextStyle(
                    fontFamily: GrowMatchTheme.headingFont,
                    fontSize: 22,
                    color: GrowMatchColors.primaryBase,
                  ),
                ),
                const SizedBox(height: 12),
                ..._journal.entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _GrowthEntryCard(entry: entry),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BeforeAfterCard extends StatelessWidget {
  const _BeforeAfterCard({required this.first, required this.latest});

  final CareActivity first;
  final CareActivity latest;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: GrowMatchColors.primary20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'BEFORE VS LATEST',
            style: TextStyle(
              fontFamily: GrowMatchTheme.bodyFont,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: GrowMatchColors.accentBase,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ComparisonTile(label: 'Before', entry: first),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ComparisonTile(label: 'Latest', entry: latest),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ComparisonTile extends StatelessWidget {
  const _ComparisonTile({required this.label, required this.entry});

  final String label;
  final CareActivity entry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 1,
            child: Image.network(
              entry.photoUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: GrowMatchColors.secondary10,
                alignment: Alignment.center,
                child: const Icon(
                  Icons.photo_outlined,
                  color: GrowMatchColors.primary40,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            fontFamily: GrowMatchTheme.bodyFont,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: GrowMatchColors.primaryBase,
          ),
        ),
        Text(
          _shortDate(entry.activityDate),
          style: const TextStyle(
            fontFamily: GrowMatchTheme.bodyFont,
            fontSize: 11,
            color: GrowMatchColors.primary50,
          ),
        ),
      ],
    );
  }
}

class _GrowthEntryCard extends StatelessWidget {
  const _GrowthEntryCard({required this.entry});

  final CareActivity entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: GrowMatchColors.primary20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Image.network(
              entry.photoUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: GrowMatchColors.secondary10,
                alignment: Alignment.center,
                child: const Icon(
                  Icons.photo_outlined,
                  size: 36,
                  color: GrowMatchColors.primary40,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      entry.displayType.toUpperCase(),
                      style: const TextStyle(
                        fontFamily: GrowMatchTheme.bodyFont,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: GrowMatchColors.accentBase,
                      ),
                    ),
                    Text(
                      _shortDate(entry.activityDate),
                      style: const TextStyle(
                        fontFamily: GrowMatchTheme.bodyFont,
                        fontSize: 11,
                        color: GrowMatchColors.primary50,
                      ),
                    ),
                  ],
                ),
                if (entry.notes.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    entry.notes.trim(),
                    style: const TextStyle(
                      fontFamily: GrowMatchTheme.bodyFont,
                      fontSize: 13,
                      height: 1.4,
                      color: GrowMatchColors.primaryBase,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _shortDate(DateTime date) {
  final local = date.toLocal();
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${local.day.toString().padLeft(2, '0')} ${months[local.month - 1]} ${local.year}';
}
