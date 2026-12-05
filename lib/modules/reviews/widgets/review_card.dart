import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';
import '../actions/review_actions.dart';
import '../models/review.dart';
import 'star_rating.dart';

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

  String formatReviewDate(DateTime date) =>
      '${_months[date.month - 1]} ${date.day}, ${date.year}';

  Widget _buildReviewActions(BuildContext context, ThemeData theme) {
    final editButton = TextButton.icon(
      onPressed: () async {
        if (await editReview(context, review)) onChanged();
      },
      icon: const Icon(Icons.edit_outlined, size: 16),
      label: const Text('Edit'),
    );

    final deleteButton = TextButton.icon(
      onPressed: () async {
        if (await deleteReview(context, review)) onChanged();
      },
      style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
      icon: const Icon(Icons.delete_outline, size: 16),
      label: const Text('Delete'),
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [editButton, deleteButton],
    );
  }

  Widget _buildReviewMetadata(ThemeData theme) {
    final created = review.createdAt?.toLocal();
    final updated = review.updatedAt?.toLocal();
    // Both timestamps are set on creation, microseconds apart, so only a
    // gap of at least a minute counts as a real edit.
    final edited =
        created != null &&
        updated != null &&
        updated.difference(created).inMinutes >= 1;

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            review.username,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          if (created != null)
            Text(
              edited
                  ? '${formatReviewDate(created)} · Edited'
                  : formatReviewDate(created),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final reviewHeader = Row(
      children: [
        const CircleAvatar(child: Icon(Icons.person_outline)),
        const SizedBox(width: 12),
        _buildReviewMetadata(theme),
        StarRating(rating: review.rating.toDouble()),
      ],
    );

    final reviewComment = Text(
      review.comment.isEmpty ? 'No written review.' : review.comment,
      style: theme.textTheme.bodyLarge,
    );

    return Card.outlined(
      // Tint your own reviews so they stand out.
      color: isOwn ? GrowMatchColors.secondary10 : null,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            reviewHeader,
            const SizedBox(height: 16),
            reviewComment,
            if (isOwn) _buildReviewActions(context, theme),
          ],
        ),
      ),
    );
  }
}
