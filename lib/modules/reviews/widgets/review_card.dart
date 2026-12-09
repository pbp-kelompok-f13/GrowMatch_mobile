import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';
import '../../catalog/widgets/catalog_style.dart';
import '../actions/review_actions.dart';
import '../models/review.dart';

const _months = [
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

class ReviewCard extends StatelessWidget {
  const ReviewCard({
    super.key,
    required this.review,
    required this.isOwn,
    required this.onChanged,
  });

  final Review review;
  final bool isOwn;
  final VoidCallback onChanged;

  String _formatReviewDate(DateTime date) =>
      '${_months[date.month - 1]} ${date.day}, ${date.year}';

  /// Both timestamps are set on creation, microseconds apart, so only a
  /// gap of at least a minute counts as a real edit.
  bool get _wasEdited {
    final created = review.createdAt;
    final updated = review.updatedAt;
    if (created == null || updated == null) return false;
    return updated.difference(created).inMinutes >= 1;
  }

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;

    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildAuthor(styles)),
        const SizedBox(width: 12),
        _buildRatingPill(styles),
      ],
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
      decoration: _buildCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          header,
          const SizedBox(height: 14),
          _buildComment(styles),
          if (isOwn) _buildActions(context),
        ],
      ),
    );
  }

  // ---------- Card ----------

  /// Same cream card, border and soft shadow as the plant profile card.
  BoxDecoration _buildCardDecoration() {
    return BoxDecoration(
      // Tint your own reviews so they stand out.
      color: isOwn ? GrowMatchColors.secondary10 : CatalogColors.card,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: CatalogColors.divider),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1206351B),
          blurRadius: 28,
          offset: Offset(0, 10),
        ),
      ],
    );
  }

  // ---------- Header ----------

  /// Username, with the date (and "Edited") underneath.
  Widget _buildAuthor(TextTheme styles) {
    final created = review.createdAt?.toLocal();

    final name = Text(
      review.username,
      style: styles.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: GrowMatchColors.ink,
      ),
    );

    if (created == null) return name;

    final date = Text(
      _wasEdited
          ? '${_formatReviewDate(created)} · Edited'
          : _formatReviewDate(created),
      style: styles.bodySmall?.copyWith(color: CatalogColors.muted),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [name, date],
    );
  }

  /// Pink "4 / 5" pill, like the website's review cards.
  Widget _buildRatingPill(TextTheme styles) {
    final label = Text(
      '${review.rating} / 5',
      style: styles.labelLarge?.copyWith(
        fontWeight: FontWeight.bold,
        color: GrowMatchColors.accent80,
      ),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: GrowMatchColors.accent10,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.star_rounded,
            size: 16,
            color: GrowMatchColors.accent80,
          ),
          const SizedBox(width: 4),
          label,
        ],
      ),
    );
  }

  // ---------- Body ----------

  Widget _buildComment(TextTheme styles) {
    return Text(
      review.comment.isEmpty ? 'No written review.' : review.comment,
      style: styles.bodyLarge?.copyWith(
        height: 1.6,
        color: GrowMatchColors.ink,
      ),
    );
  }

  /// Divider, then Edit and Delete (only on your own reviews).
  Widget _buildActions(BuildContext context) {
    final buttons = Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [_buildEditButton(context), _buildDeleteButton(context)],
    );

    return Column(
      children: [
        const SizedBox(height: 14),
        const Divider(height: 1, color: CatalogColors.divider),
        const SizedBox(height: 6),
        buttons,
      ],
    );
  }

  Widget _buildEditButton(BuildContext context) {
    return TextButton(
      onPressed: () async {
        if (await editReview(context, review)) onChanged();
      },
      style: TextButton.styleFrom(foregroundColor: GrowMatchColors.ink),
      child: const Text('Edit'),
    );
  }

  Widget _buildDeleteButton(BuildContext context) {
    return TextButton(
      onPressed: () async {
        if (await deleteReview(context, review)) onChanged();
      },
      style: TextButton.styleFrom(foregroundColor: GrowMatchColors.accentBase),
      child: const Text('Delete'),
    );
  }
}
