import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';
import '../actions/review_actions.dart';
import '../models/review.dart';
import 'review_card.dart';
import 'star_rating.dart';

/// Community reviews for one plant: summary and review cards.
class PlantReviewsSection extends StatefulWidget {
  const PlantReviewsSection({required this.plantId, super.key});

  final String plantId;

  @override
  State<PlantReviewsSection> createState() => PlantReviewsSectionState();
}

/// Public so a page can call [refresh] (e.g. for pull to refresh).
class PlantReviewsSectionState extends State<PlantReviewsSection> {
  late Future<List<Review>> _reviewsFuture = _loadReviews();

  /// Loads the reviews, newest first (like the website).
  Future<List<Review>> _loadReviews() async {
    final reviews = await context.read<ApiClient>().getReviews(widget.plantId);
    reviews.sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
    return reviews;
  }

  void _reloadReviews() {
    setState(() {
      _reviewsFuture = _loadReviews();
    });
  }

  /// Reloads the reviews and finishes when they have loaded.
  Future<void> refresh() async {
    _reloadReviews();
    try {
      await _reviewsFuture;
    } on Object {
      // The FutureBuilder already shows the error, so don't throw it again.
    }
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
    final finished = snapshot.connectionState == ConnectionState.done;

    if (snapshot.hasError && finished) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Couldn't load reviews."),
            TextButton(onPressed: _reloadReviews, child: const Text('Retry')),
          ],
        ),
      );
    }

    // While reloading, keep showing the old reviews instead of a spinner.
    if (!snapshot.hasData) {
      return const Center(child: CircularProgressIndicator());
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
        _buildWriteReviewButton(theme, auth.isLoggedIn),
        const SizedBox(height: 24),
        _buildListHeader(theme),
        const SizedBox(height: 16),
        _buildList(theme, reviews, auth),
      ],
    );
  }

  String _reviewCount(int count) => count == 1 ? '1 review' : '$count reviews';

  Widget _buildTitle(ThemeData theme) {
    return Text(
      'Community reviews',
      style: theme.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildSummary(ThemeData theme, List<Review> reviews) {
    if (reviews.isEmpty) {
      return Text(
        'No ratings yet',
        style: theme.textTheme.displayMedium?.copyWith(
          color: GrowMatchColors.accentBase,
          fontWeight: FontWeight.bold,
        ),
      );
    }

    final average =
        reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;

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
          'Based on ${_reviewCount(reviews.length)}',
          style: theme.textTheme.titleSmall?.copyWith(
            color: GrowMatchColors.accent70,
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

  Widget _buildWriteReviewButton(ThemeData theme, bool isLoggedIn) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.all(16),
          textStyle: theme.textTheme.titleMedium,
        ),
        onPressed: () async {
          if (await writeReview(context, widget.plantId)) _reloadReviews();
        },
        child: Text(isLoggedIn ? 'Write a review' : 'Login to write a review'),
      ),
    );
  }

  Widget _buildListHeader(ThemeData theme) {
    return Text(
      'All reviews',
      style: theme.textTheme.titleMedium?.copyWith(
        color: GrowMatchColors.secondaryBase,
      ),
    );
  }

  Widget _buildList(ThemeData theme, List<Review> reviews, AuthState auth) {
    if (reviews.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 60),
          child: Text(
            'No reviews yet. Be the first to share your experience!',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: reviews.length,
      itemBuilder: (context, index) {
        final review = reviews[index];

        return ReviewCard(
          review: review,
          isOwn: auth.isLoggedIn && review.username == auth.username,
          onChanged: _reloadReviews,
        );
      },
    );
  }
}
