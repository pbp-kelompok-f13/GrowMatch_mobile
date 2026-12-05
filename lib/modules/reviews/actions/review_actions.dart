import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';
import '../../../widgets/auth_guard.dart';
import '../models/review.dart';
import '../widgets/review_dialog.dart';

// Write, edit and delete a review.
// Each returns true if something changed, so the caller can reload the list.

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<bool> writeReview(BuildContext context, String plantId) async {
  if (!await ensureLoggedIn(context) || !context.mounted) return false;
  final saved = await showReviewDialog(context, plantId: plantId);
  if (saved != true || !context.mounted) return false;
  _toast(context, 'Review submitted.');
  return true;
}

Future<bool> editReview(BuildContext context, Review review) async {
  final saved = await showReviewDialog(
    context,
    plantId: review.plant!,
    existing: review,
  );
  if (saved != true || !context.mounted) return false;
  _toast(context, 'Review updated.');
  return true;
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

Future<bool> deleteReview(BuildContext context, Review review) async {
  final confirmed = await confirmDelete(context);
  if (confirmed != true || !context.mounted) return false;

  final api = context.read<ApiClient>();
  final auth = context.read<AuthState>();
  final token = auth.token;
  if (token == null) {
    _toast(context, 'Please log in again.');
    return false;
  }

  try {
    await api.deleteReview(review.id!, token: token);
    if (context.mounted) _toast(context, 'Review deleted.');
    return true;
  } on ApiException catch (e) {
    // An expired or invalid token: log out and ask the user to log in again
    if (e.statusCode == 401) await auth.logout();
    if (context.mounted) {
      _toast(
        context,
        e.statusCode == 401 ? 'Please log in again.' : e.readableMessage,
      );
    }
  } on Exception {
    if (context.mounted) {
      _toast(context, 'Could not reach the server. Please try again.');
    }
  }
  return false;
}

Future<bool?> confirmDelete(BuildContext context) async {
  return await showDialog<bool>(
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
}
