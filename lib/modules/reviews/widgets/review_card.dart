import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';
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
    required this.onEdit,
    required this.onDelete,
  });

  final Review review;
  final bool isOwn;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  /// Formats a date like the website: "Nov 12, 2026".
  String formatReviewDate(DateTime date) =>
      '${_months[date.month - 1]} ${date.day}, ${date.year}';

  Widget _buildReviewActions(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(onPressed: onEdit, child: const Text('Edit')),
        TextButton(
          onPressed: onDelete,
          style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
          child: const Text('Delete'),
        ),
      ],
    );
  }

  Widget _buildReviewMetadata(ThemeData theme) {
    final created = review.createdAt?.toLocal();
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(review.username, style: theme.textTheme.titleSmall),
          if (created != null)
            Text(formatReviewDate(created), style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final reviewHeader = Row(
      children: [
        _buildReviewMetadata(theme),
        Text(
          '★ ${review.rating} / 5',
          style: const TextStyle(color: GrowMatchColors.accentBase),
        ),
      ],
    );

    final reviewComment = Text(
      review.comment.isEmpty ? 'No written review.' : review.comment,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            reviewHeader,
            const SizedBox(height: 8),
            reviewComment,
            if (isOwn) _buildReviewActions(theme),
          ],
        ),
      ),
    );
  }
}
