import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../models/review.dart';

/// Shows the write/edit review form. Returns `true` once [onSubmit] succeeds.
Future<bool?> showReviewDialog(
  BuildContext context, {
  Review? existing,
  required Future<void> Function(Review draft) onSubmit,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _ReviewDialog(existing: existing, onSubmit: onSubmit),
  );
}

class _ReviewDialog extends StatefulWidget {
  const _ReviewDialog({this.existing, required this.onSubmit});

  final Review? existing;
  final Future<void> Function(Review draft) onSubmit;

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
    try {
      await widget.onSubmit(
        Review(rating: _rating, comment: _comment.text.trim()),
      );
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.readableMessage);
    } on Exception {
      if (mounted) {
        setState(
          () => _error = 'Could not reach the server. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _buildModalHeader(BuildContext context) {
    final theme = Theme.of(context);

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
              _buildModalHeader(context),
              const SizedBox(height: 8),
              const Text(
                'How has this plant treated you? '
                'Your experience could help someone else grow.',
              ),
              const SizedBox(height: 16),
              _buildModalStars(),
              Text(
                _missingRating
                    ? 'Please choose a rating'
                    : 'Choose 1 to 5 stars',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: _missingRating ? theme.colorScheme.error : null,
                ),
              ),
              const SizedBox(height: 16),
              const Text('Your thoughts (optional)'),
              const SizedBox(height: 8),
              TextField(controller: _comment, maxLines: 4),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 20),
              _buildModalExitButtons(),
            ],
          ),
        ),
      ),
    );
  }
}
