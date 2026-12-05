import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../models/review.dart';

import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';

/// Shows the write/edit review form. Returns `true` once the review is saved.
Future<bool?> showReviewDialog(
  BuildContext context, {
  required String plantId,
  Review? existing,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _ReviewDialog(plantId: plantId, existing: existing),
  );
}

class _ReviewDialog extends StatefulWidget {
  const _ReviewDialog({required this.plantId, this.existing});

  final String plantId;
  final Review? existing;

  @override
  State<_ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<_ReviewDialog> {
  late int _rating = widget.existing?.rating ?? 0;
  late final _comment = TextEditingController(
    text: widget.existing?.comment ?? '',
  );
  bool _busy = false;
  bool _missingRating = false;
  String? _error;

  bool get _editing => widget.existing != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final modalContent = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildModalHeader(theme),
        const SizedBox(height: 8),
        _buildModalDescription(),
        const SizedBox(height: 16),
        _buildRatingInput(theme),
        const SizedBox(height: 16),
        _buildCommentInput(),
        _buildError(),
        const SizedBox(height: 20),
        _buildModalExitButtons(),
        const SizedBox(height: 20),
      ],
    );

    // While saving, block actions.
    return PopScope(
      canPop: !_busy,
      child: Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: modalContent,
          ),
        ),
      ),
    );
  }

  Widget _buildModalHeader(ThemeData theme) {
    final closeButton = IconButton(
      tooltip: 'Close review form',
      icon: const Icon(Icons.close),
      onPressed: _busy ? null : () => Navigator.pop(context),
    );

    final title = Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Text(
        _editing ? 'Edit your review' : 'Write a review',
        style: theme.textTheme.headlineLarge?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );

    final eyebrow = Text(
      'Grow together',
      style: theme.textTheme.labelLarge?.copyWith(
        color: GrowMatchColors.secondaryBase,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: eyebrow),
            closeButton,
          ],
        ),
        title,
      ],
    );
  }

  Widget _buildModalDescription() {
    return const Text(
      'How has this plant treated you? '
      'Your experience could help someone else grow.',
    );
  }

  Widget _buildModalStars() {
    return Padding(
      padding: EdgeInsets.all(10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // About 1/8 of the available width, but never below 28 or above 44.
          final starSize = (constraints.maxWidth / 8).clamp(
            28.0,
            double.infinity,
          );

          return Row(
            spacing: starSize / 10,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var value = 1; value <= 5; value++)
                IconButton(
                  tooltip: '$value out of 5 stars',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: Icon(
                    value <= _rating ? Icons.star : Icons.star_border,
                    color: GrowMatchColors.accentBase,
                    size: starSize,
                  ),
                  onPressed: () => setState(() {
                    _rating = value;
                    _missingRating = false;
                  }),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRatingInput(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildModalStars(),
        Text(
          _missingRating ? 'Please choose a rating' : 'Choose 1 to 5 stars',
          style: theme.textTheme.bodySmall?.copyWith(
            color: _missingRating ? theme.colorScheme.error : null,
          ),
        ),
      ],
    );
  }

  Widget _buildCommentInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Your thoughts (optional)'),
        const SizedBox(height: 8),
        TextField(controller: _comment, maxLines: 4),
      ],
    );
  }

  Widget _buildError() {
    if (_error == null) return const SizedBox.shrink();

    return Text(_error!, style: const TextStyle(color: Colors.red));
  }

  Widget _buildModalExitButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        OutlinedButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        const SizedBox(width: 12),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(_editing ? 'Save' : 'Submit'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (_rating == 0) {
      setState(() => _missingRating = true);
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    final error = await saveReview(
      context,
      plantId: widget.plantId,
      existing: widget.existing,
      review: Review(rating: _rating, comment: _comment.text.trim()),
    );
    if (!mounted) return;

    if (error == null) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  /// Sends a new review, or an edit of [existing], to the server.
  /// Returns an error message, or null if saved.
  Future<String?> saveReview(
    BuildContext context, {
    required String plantId,
    Review? existing,
    required Review review,
  }) async {
    final api = context.read<ApiClient>();
    final auth = context.read<AuthState>();
    final token = auth.token;
    if (token == null) return 'Please log in again.';

    try {
      if (existing != null) {
        await api.updateReview(existing.id!, review, token: token);
      } else {
        await api.createReview(plantId, review, token: token);
      }
      return null;
    } on ApiException catch (e) {
      // An expired or invalid token: log out and ask the user to log in again
      if (e.statusCode == 401) {
        await auth.logout();
        return 'Please log in again.';
      }
      return e.readableMessage;
    } on Exception {
      return 'Could not reach the server. Please try again.';
    }
  }
}
