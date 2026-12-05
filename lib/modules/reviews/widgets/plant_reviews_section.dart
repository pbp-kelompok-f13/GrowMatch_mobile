import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';
import '../models/review.dart';
import '../actions/review_actions.dart';
import '../../../config/theme.dart';
import 'review_card.dart';
import 'star_rating.dart';

/// Community reviews for one plant: summary and review cards.
class PlantReviewsSection extends StatefulWidget {
  const PlantReviewsSection({required this.plantId, super.key});

  final String plantId;

  @override
  State<PlantReviewsSection> createState() => _PlantReviewsSectionState();
}

class _PlantReviewsSectionState extends State<PlantReviewsSection> {
  late Future<List<Review>> _reviewsFuture = _loadReviews();

  Future<List<Review>> _loadReviews() =>
      context.read<ApiClient>().getReviews(widget.plantId);

  void _reloadReviews() {
    setState(() {
      _reviewsFuture = _loadReviews();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FutureBuilder<List<Review>>(
            future: _reviewsFuture,
            builder: _buildBody,
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AsyncSnapshot<List<Review>> snapshot,
  ) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const Center(child: CircularProgressIndicator());
    }

    if (snapshot.hasError) {
      return Column(
        children: [
          const Text("Couldn't load reviews."),
          TextButton(onPressed: _reloadReviews, child: const Text('Retry')),
        ],
      );
    }

    return _buildContent(context, snapshot.data!);
  }

  Widget _buildContent(BuildContext context, List<Review> reviews) {
    final auth = context.watch<AuthState>();
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        _buildTitle(theme),
        const SizedBox(height: 24),
        _buildSummary(theme, reviews),
        const SizedBox(height: 48),
        _buildWriteReviewButton(auth.isLoggedIn),
        const SizedBox(height: 24),
        _buildListHeader(reviews.length, theme),
        const SizedBox(height: 16),
        _buildList(reviews, auth.username, auth.isLoggedIn),
      ],
    );
  }

  Widget _buildTitle(ThemeData theme) {
    return Text(
      'Community reviews',
      style: theme.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildSummary(ThemeData theme, List<Review> reviews) {
    final average = reviews.isEmpty
        ? 0.0
        : reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;

    final averageDisplay = Text(
      average.toStringAsFixed(1),
      style: theme.textTheme.displayLarge?.copyWith(
        fontSize: 72,
        color: GrowMatchColors.accentBase,
        fontWeight: FontWeight.bold,
      ),
    );

    final summaryDetails = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StarRating(rating: average, size: 40),
        const SizedBox(height: 4),
        Text(
          'Based on ${reviews.length} reviews',
          style: theme.textTheme.titleSmall?.copyWith(
            color: GrowMatchColors.accent70
          ),
        ),
      ],
    );

    // Wrap: if the stars don't fit beside the number, they move below it.
    return Wrap(
      spacing: 24,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [averageDisplay, summaryDetails],
    );
  }

  Widget _buildWriteReviewButton(bool isLoggedIn) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.all(16),
          textStyle: Theme.of(context).textTheme.titleMedium
        ),
        onPressed: () async {
          if (await writeReview(context, widget.plantId)) _reloadReviews();
        },
        child: Text(
          isLoggedIn ? 'Write a review' : 'Login to write a review',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildListHeader(int reviewCount, ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('All reviews', style: theme.textTheme.titleMedium),
        Text('$reviewCount reviews', style: theme.textTheme.titleMedium),
      ],
    );
  }

  Widget _buildList(List<Review> reviews, String? username, bool isLoggedIn) {
    if (reviews.isEmpty) {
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
          onChanged: _reloadReviews,
        );
      },
    );
  }
}
