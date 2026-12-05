import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';
import '../models/review.dart';
import '../actions/review_actions.dart';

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
    // While saving, block Cancel, the close button, back and tapping outside.
    return PopScope(
      canPop: !_busy,
      child: Dialog(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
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
            ],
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

    final title = Text(
      _editing ? 'Edit your review' : 'Write a review',
      style: theme.textTheme.titleLarge,
    );

    final eyebrow = Text(
      'Grow together',
      style: theme.textTheme.labelMedium?.copyWith(
        color: GrowMatchColors.secondaryBase,
      ),
    );

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [eyebrow, title],
          ),
        ),
        closeButton,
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
    return Row(
      children: [
        for (var value = 1; value <= 5; value++)
          IconButton(
            tooltip: '$value out of 5 stars',
            icon: Icon(
              value <= _rating ? Icons.star : Icons.star_border,
              color: GrowMatchColors.accentBase,
            ),
            onPressed: () => setState(() {
              _rating = value;
              _missingRating = false;
            }),
          ),
      ],
    );
  }

  Widget _buildRatingInput(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
          child: Text(_editing ? 'Save Changes' : 'Submit Review'),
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
}
