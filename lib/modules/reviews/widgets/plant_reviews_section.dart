import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';
import '../models/review.dart';
import '../actions/review_actions.dart';
import 'review_card.dart';

/// Community reviews for one plant: summary and review cards.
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

  Widget _buildReviewList(List<Review> reviews, String? username, bool isLoggedIn){

    if (reviews.isEmpty){
      return Text('No reviews yet. Be the first to share your experience!');
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: reviews.length,
      itemBuilder: (context, index) {
        final review = reviews[index];

        return ReviewCard(
          review: review,
          isOwn: isLoggedIn && review.username == username,
          onEdit: () async {
            if (await editReview(context, review)) _reload();
          },
          onDelete: () async {
            if (await deleteReview(context, review)) _reload();
          },
        );
      },
    );
  }

  Widget _buildReviews(BuildContext context, List<Review> reviews) {

    final auth = context.watch<AuthState>();
    final theme = Theme.of(context);
    final average = reviews.isEmpty
        ? 0.0
        : reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;

    final title = Text('Community reviews', style: theme.textTheme.titleLarge);

    final summary = Row(
      children: [
        Text('★ ${average.toStringAsFixed(1)}'),
        const SizedBox(width: 12),
        Text('${reviews.length} reviews'),
      ],
    );

    final addReviewButton = FilledButton(
      onPressed: () async {
        if (await writeReview(context, widget.plantId)) _reload();
      },
      child: Text(
        auth.isLoggedIn ? 'Write a review' : 'Login to write a review',
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        title,
        const SizedBox(height: 8),
        summary,
        const SizedBox(height: 12),
        addReviewButton,
        const SizedBox(height: 16),
       _buildReviewList(reviews, auth.username, auth.isLoggedIn),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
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
          return _buildReviews(context, snapshot.data!);
        },
      ),
    );
  }
}
