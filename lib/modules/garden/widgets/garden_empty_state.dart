import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';

/// Kartu empty state editorial untuk My Plants dan Care Log.
class GardenEmptyState extends StatelessWidget {
  const GardenEmptyState({
    required this.icon,
    required this.title,
    required this.description,
    required this.ctaLabel,
    required this.onCtaPressed,
    this.noticeText,
    super.key,
  });

  final IconData icon;
  final String title;
  final String description;
  final String ctaLabel;
  final VoidCallback onCtaPressed;
  final String? noticeText;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
          decoration: BoxDecoration(
            color: GrowMatchColors.secondary10,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: GrowMatchColors.primary20),
          ),
          child: Column(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: Icon(
                  icon,
                  size: 28,
                  color: GrowMatchColors.primaryBase,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: GrowMatchTheme.headingFont,
                  fontSize: 24,
                  height: 1.2,
                  color: GrowMatchColors.primaryBase,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: GrowMatchTheme.bodyFont,
                  fontSize: 13,
                  height: 1.5,
                  color: GrowMatchColors.primary50,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: onCtaPressed,
                style: FilledButton.styleFrom(
                  backgroundColor: GrowMatchColors.accentBase,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 13,
                  ),
                ),
                child: Text(ctaLabel),
              ),
            ],
          ),
        ),
        if (noticeText != null && noticeText!.isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: GrowMatchColors.primary20),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: GrowMatchColors.primaryBase,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    noticeText!,
                    style: const TextStyle(
                      fontFamily: GrowMatchTheme.bodyFont,
                      fontSize: 12,
                      height: 1.45,
                      color: GrowMatchColors.primary50,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Dialog konfirmasi hapus tanaman dari My Garden atau hapus Care Log.
Future<bool> showGardenConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Remove',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: GrowMatchColors.primary20),
      ),
      title: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: GrowMatchColors.accent10,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.delete_outline_rounded,
              size: 20,
              color: GrowMatchColors.accentBase,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: GrowMatchTheme.bodyFont,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: GrowMatchColors.primaryBase,
              ),
            ),
          ),
        ],
      ),
      content: Text(
        message,
        style: const TextStyle(
          fontFamily: GrowMatchTheme.bodyFont,
          fontSize: 13,
          height: 1.5,
          color: GrowMatchColors.primary50,
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          style: FilledButton.styleFrom(
            backgroundColor: GrowMatchColors.accentBase,
            foregroundColor: Colors.white,
          ),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
