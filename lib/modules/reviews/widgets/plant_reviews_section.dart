import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';
import '../../../widgets/auth_guard.dart';
import '../models/review.dart';
import 'review_dialog.dart';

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

/// Formats a date like the website: "Nov 12, 2026".
String formatReviewDate(DateTime date) =>
    '${_months[date.month - 1]} ${date.day}, ${date.year}';

/// Community reviews for one plant: summary, review cards, add/edit/delete.
class PlantReviewsSection extends StatefulWidget {
  const PlantReviewsSection({required this.plantId, super.key});

  final String plantId;

  @override
  State<PlantReviewsSection> createState() => _PlantReviewsSectionState();
}

class _PlantReviewsSectionState extends State<PlantReviewsSection> {
  late Future<List<Review>> _reviews = _load();

  Future<List<Review>> _load() =>
      context.read<ApiClient>().getReviews(widget.plantId);

  void _reload() {
    setState(() {
      _reviews = _load();
    });
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Runs [action] with the current token; logs out locally on 401.
  Future<void> _withToken(Future<void> Function(String token) action) async {
    const loggedOut = ApiException(401, '{"message":"Please log in again."}');
    final auth = context.read<AuthState>();
    final token = auth.token;
    if (token == null) throw loggedOut;
    try {
      await action(token);
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await auth.logout();
        throw loggedOut;
      }
      rethrow;
    }
  }

  Future<void> _write() async {
    if (!await ensureLoggedIn(context) || !mounted) return;
    final api = context.read<ApiClient>();
    final saved = await showReviewDialog(
      context,
      onSubmit: (draft) => _withToken(
        (token) => api.createReview(widget.plantId, draft, token: token),
      ),
    );
    if (saved == true && mounted) {
      _reload();
      _toast('Review submitted.');
    }
  }

  Future<void> _edit(Review review) async {
    final api = context.read<ApiClient>();
    final saved = await showReviewDialog(
      context,
      existing: review,
      onSubmit: (draft) => _withToken(
        (token) => api.updateReview(review.id!, draft, token: token),
      ),
    );
    if (saved == true && mounted) {
      _reload();
      _toast('Review updated.');
    }
  }

  Future<void> _delete(Review review) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this review?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final api = context.read<ApiClient>();
    try {
      await _withToken((token) => api.deleteReview(review.id!, token: token));
      if (!mounted) return;
      _reload();
      _toast('Review deleted.');
    } on ApiException catch (e) {
      _toast(e.readableMessage);
    } on Exception {
      _toast('Could not reach the server. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: FutureBuilder<List<Review>>(
        future: _reviews,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Column(
              children: [
                const Text("Couldn't load reviews."),
                TextButton(onPressed: _reload, child: const Text('Retry')),
              ],
            );
          }

          final reviews = snapshot.data!;
          final average = reviews.isEmpty
              ? 0.0
              : reviews.map((r) => r.rating).reduce((a, b) => a + b) /
                    reviews.length;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Community reviews', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text('★ ${average.toStringAsFixed(1)}'),
                  const SizedBox(width: 12),
                  Text('${reviews.length} reviews'),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _write,
                child: Text(
                  auth.isLoggedIn
                      ? 'Write a review'
                      : 'Login to write a review',
                ),
              ),
              const SizedBox(height: 16),
              if (reviews.isEmpty)
                const Text(
                  'No reviews yet. Be the first to share your experience!',
                ),
              for (final review in reviews)
                _ReviewCard(
                  review: review,
                  isOwn: auth.isLoggedIn && review.username == auth.username,
                  onEdit: () => _edit(review),
                  onDelete: () => _delete(review),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.review,
    required this.isOwn,
    required this.onEdit,
    required this.onDelete,
  });

  final Review review;
  final bool isOwn;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final created = review.createdAt?.toLocal();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(review.username, style: theme.textTheme.titleSmall),
                      if (created != null)
                        Text(
                          formatReviewDate(created),
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                Text(
                  '★ ${review.rating} / 5',
                  style: const TextStyle(color: GrowMatchColors.accentBase),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              review.comment.isEmpty ? 'No written review.' : review.comment,
            ),
            if (isOwn)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: onEdit, child: const Text('Edit')),
                  TextButton(
                    onPressed: onDelete,
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                    ),
                    child: const Text('Delete'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
