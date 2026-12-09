import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';
import '../../catalog/widgets/catalog_style.dart';
import '../../catalog/widgets/catalog_widgets.dart';
import '../actions/review_actions.dart';
import '../models/review.dart';
import 'review_card.dart';
import 'star_rating.dart';

/// Community reviews for one plant, styled like the plant detail page.
class PlantReviewsSection extends StatefulWidget {
  const PlantReviewsSection({required this.plantId, super.key});

  final String plantId;

  @override
  State<PlantReviewsSection> createState() => _PlantReviewsSectionState();
}

class _PlantReviewsSectionState extends State<PlantReviewsSection> {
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

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;

    final reviews = FutureBuilder<List<Review>>(
      future: _reviewsFuture,
      builder: _buildBody,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [_buildHeader(styles), const SizedBox(height: 20), reviews],
      ),
    );
  }

  // ---------- States ----------

  Widget _buildBody(
    BuildContext context,
    AsyncSnapshot<List<Review>> snapshot,
  ) {
    final styles = Theme.of(context).textTheme;
    final finished = snapshot.connectionState == ConnectionState.done;

    if (snapshot.hasError && finished) return _buildError(styles);

    // While reloading, keep showing the old reviews instead of a spinner.
    if (!snapshot.hasData) return _buildLoading();

    return _buildContent(context, snapshot.data!);
  }

  Widget _buildError(TextTheme styles) {
    final message = Text(
      "Couldn't load reviews.",
      style: styles.bodyMedium?.copyWith(color: CatalogColors.muted),
    );
    final retryButton = TextButton(
      onPressed: _reloadReviews,
      child: const Text('Retry'),
    );

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [message, retryButton],
      ),
    );
  }

  Widget _buildLoading() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 32),
      child: Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildContent(BuildContext context, List<Review> reviews) {
    final auth = context.watch<AuthState>();
    final styles = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSummary(styles, reviews, auth.isLoggedIn),
        const SizedBox(height: 16),
        _buildList(styles, reviews, auth),
      ],
    );
  }

  // ---------- Header ----------

  /// Eyebrow, serif heading and subtitle, like "Plant profile" / "Care guide".
  Widget _buildHeader(TextTheme styles) {
    final title = Text(
      'What growers say',
      style: styles.displaySmall?.copyWith(
        fontSize: 38,
        height: 1.05,
        letterSpacing: -0.5,
        color: GrowMatchColors.ink,
      ),
    );
    final subtitle = Text(
      'See how this plant is doing in other gardens.',
      style: styles.bodyMedium?.copyWith(
        fontSize: 15,
        color: CatalogColors.muted,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Eyebrow('Community reviews'),
        const SizedBox(height: 14),
        title,
        const SizedBox(height: 8),
        subtitle,
      ],
    );
  }

  // ---------- Summary ----------

  /// Green panel: pink star tile, average and stars, then "Write a review".
  Widget _buildSummary(TextTheme styles, List<Review> reviews, bool loggedIn) {
    final scoreRow = Row(
      children: [
        _buildStarTile(),
        const SizedBox(width: 14),
        Expanded(child: _buildScore(styles, reviews)),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: CatalogColors.panel,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: CatalogColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          scoreRow,
          const SizedBox(height: 18),
          _buildWriteButton(loggedIn),
        ],
      ),
    );
  }

  Widget _buildStarTile() {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: GrowMatchColors.accentBase,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Icon(Icons.star_rounded, color: Colors.white, size: 26),
    );
  }

  /// "4.0 stars" over "2 reviews", or "No ratings yet".
  Widget _buildScore(TextTheme styles, List<Review> reviews) {
    if (reviews.isEmpty) {
      return Text(
        'No ratings yet',
        style: styles.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: GrowMatchColors.ink,
        ),
      );
    }

    final average =
        reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;

    final averageText = Text(
      average.toStringAsFixed(1),
      style: styles.headlineSmall?.copyWith(
        fontWeight: FontWeight.bold,
        color: GrowMatchColors.ink,
      ),
    );
    final countText = Text(
      _reviewCount(reviews.length),
      style: styles.bodySmall?.copyWith(color: CatalogColors.muted),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            averageText,
            const SizedBox(width: 10),
            StarRating(rating: average, size: 18),
          ],
        ),
        countText,
      ],
    );
  }

  Widget _buildWriteButton(bool loggedIn) {
    return PinkButton(
      label: loggedIn ? 'Write a review' : 'Login to write a review',
      trailingIcon: Icons.arrow_forward_rounded,
      onPressed: () async {
        if (await writeReview(context, widget.plantId)) _reloadReviews();
      },
    );
  }

  String _reviewCount(int count) => count == 1 ? '1 review' : '$count reviews';

  // ---------- List ----------

  Widget _buildList(TextTheme styles, List<Review> reviews, AuthState auth) {
    if (reviews.isEmpty) return _buildEmptyList(styles);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final review in reviews)
          ReviewCard(
            review: review,
            isOwn: auth.isLoggedIn && review.username == auth.username,
            onChanged: _reloadReviews,
          ),
      ],
    );
  }

  Widget _buildEmptyList(TextTheme styles) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Text(
        'No reviews yet. Be the first to share your experience!',
        textAlign: TextAlign.center,
        style: styles.bodyLarge?.copyWith(color: CatalogColors.muted),
      ),
    );
  }
}
